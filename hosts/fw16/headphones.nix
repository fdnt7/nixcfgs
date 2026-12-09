# WH-1000XM6: keep the same loudness over Bluetooth and over the 3.5 mm
# cable on the Audio Expansion Card.
#
# Measured through the ear cup (2026-12-09): wired is ~5.7 dB louder at
# the same volume, at every level, because both follow the same curve
# (PipeWire's hardware volume on the card, the headphones' own curve over
# AVRCP). So equal loudness is a fixed linear factor between the two, and
# Bluetooth tops out where wired is at ~80 %.
#
# The volume never changes at the moment of switching. Whenever one of the
# two routes changes, the other follows at once (Bluetooth clamped to its
# maximum, so it is never louder than wired). While the XM6 is not
# connected, the level is kept and substituted into WirePlumber's route
# restore, before the Bluetooth output exists.
#
# The XM6 remembers its own Bluetooth volume and may report it right after
# reconnecting, and PipeWire then adopts it over the restored level (seen
# 2026-12-09; not every time). So the XM6's first report after a connect
# (or within 10 s) is checked: if it is louder than the synced level, it is
# lowered at once and a notification says so; if quieter and a stream is
# playing, it is raised in even dB steps over 3 s so the sound does not
# jump up (with nothing playing it is set at once). PipeWire only sends the
# volume to the headphones when playback
# starts, ~180 ms before the first sound, so with playback paused the
# corrected level is what gets used. This can't be made atomic: apps that
# keep a stream open while switching (games) may still hear the old level
# briefly, though six test reconnects never did.
#
# Hooks into WirePlumber 0.5's route restore (device/apply-route-props,
# device/apply-routes); check it still works after WirePlumber updates.
# If it breaks, both outputs just keep their own volumes again.
{
  services.pipewire.wireplumber = {
    extraScripts."xm6-volume-sync.lua" = ''
      log = Log.open_topic ("s-xm6-volume-sync")

      local WIRED_DEVICE = "alsa_card.usb-Framework_Audio_Expansion_Card-00"
      local WIRED_ROUTE = "analog-output"
      local BT_DESCRIPTION = "WH-1000XM6"
      local BT_ROUTE = "headset-output"
      -- wired linear volume = Bluetooth linear volume * GAIN
      local GAIN = 10 ^ (-5.7 / 20)

      local state = State ("xm6-volume-sync")
      local state_table = state:load ()
      -- loudness as a Bluetooth linear volume; above 1 when wired is
      -- louder than Bluetooth can go
      local level = tonumber (state_table ["level"])

      local function kind (props)
        if props ["device.name"] == WIRED_DEVICE then
          return "wired"
        elseif props ["device.api"] == "bluez5" and
            props ["device.description"] == BT_DESCRIPTION then
          return "bt"
        end
        return nil
      end

      local function route_name (k)
        return k == "wired" and WIRED_ROUTE or BT_ROUTE
      end

      local function target (k)
        if k == "wired" then
          return math.min (level * GAIN, 1.0)
        end
        return math.min (level, 1.0)
      end

      -- volume in the units the XM6 uses (AVRCP, 0-127)
      local function avrcp (v)
        return (v > 0 and v ^ (1 / 3) or 0) * 127
      end

      local function percent (v)
        return math.floor ((v > 0 and v ^ (1 / 3) or 0) * 100 + 0.5)
      end

      -- v is what k should be at the current level; Bluetooth is only as
      -- precise as the XM6's own steps (~30, so ~4.2 AVRCP steps each),
      -- and it reports volumes back rounded to them (95 came back as 93)
      local function in_sync (k, v)
        local t = target (k)
        if k == "bt" then
          return math.abs (avrcp (v) - avrcp (t)) < 2.5
        end
        return math.abs (v - t) <= 1e-4 * math.max (v, t) + 1e-9
      end

      local function parse (param, id)
        local t = param:parse ()
        if t.pod_type == "Object" and t.object_id == id then
          return t.properties
        end
        return nil
      end

      local function output_route (device, k)
        for p in device:iterate_params ("Route") do
          local r = parse (p, "Route")
          if r and r.direction == "Output" and r.name == route_name (k) then
            return r
          end
        end
        return nil
      end

      local function route_volume (r)
        local vols = r.props and r.props.properties and
            r.props.properties.channelVolumes
        if not vols or #vols == 0 then
          return nil
        end
        local v = 0
        for _, c in ipairs (vols) do
          v = math.max (v, c)
        end
        return v, #vols
      end

      local function set_route_volume (device, r, v, n)
        local vols = { "Spa:Float" }
        for i = 1, n do
          vols [i + 1] = v
        end
        device:set_param ("Route", Pod.Object {
          "Spa:Pod:Object:Param:Route", "Route",
          index = r.index,
          device = r.device,
          props = Pod.Object {
            "Spa:Pod:Object:Param:Props", "Route",
            channelVolumes = Pod.Array (vols),
          },
          save = true,
        })
      end

      local function notify (summary, body)
        local n = Plugin.find ("notifications-api")
        if n then
          n:call ("send", summary, body)
        else
          log:warning ("no notifications-api: " .. summary .. ": " .. body)
        end
      end

      -- set when the XM6's routes are restored, until its first volume
      -- report (or 10 s)
      local bt_reconnecting = false
      local bt_connects = 0

      -- raising the XM6 back up after a quieter report, in even dB steps
      local RAMP_STEPS = 15
      local RAMP_STEP_MS = 200
      local ramp = nil
      local ramps = 0

      local function bound (device)
        return (device:get_active_features () & Feature.Proxy.BOUND) ~= 0
      end

      local function start_ramp (device, r, from, to)
        local _, n = route_volume (r)
        from = math.max (from, to * 1e-3)
        ramps = ramps + 1
        local this_ramp = ramps
        ramp = { step = 0, last = from }
        Core.timeout_add (RAMP_STEP_MS, function ()
          if not ramp or ramps ~= this_ramp or not bound (device) then
            return false
          end
          ramp.step = ramp.step + 1
          local f = ramp.step / RAMP_STEPS
          local v = ramp.step >= RAMP_STEPS and to or
              math.exp (math.log (from) + f * (math.log (to) - math.log (from)))
          ramp.last = v
          set_route_volume (device, r, v, n)
          if ramp.step >= RAMP_STEPS then
            ramp = nil
            return false
          end
          return true
        end)
      end

      local devices_om = nil
      local function devices ()
        devices_om = devices_om or Plugin.find ("standard-event-source")
            :call ("get-object-manager", "device")
        return devices_om
      end

      local nodes_om = nil
      -- whether a stream is playing through the device's output right now
      local function playing (device)
        nodes_om = nodes_om or Plugin.find ("standard-event-source")
            :call ("get-object-manager", "node")
        local node = nodes_om:lookup {
          Constraint { "device.id", "=", tostring (device ["bound-id"]) },
          Constraint { "media.class", "=", "Audio/Sink" },
        }
        return node ~= nil and node ["state"] == "running"
      end

      -- a volume change on one route: remember it, move the other along
      SimpleEventHook {
        name = "custom/xm6-volume-sync/follow",
        interests = {
          EventInterest {
            Constraint { "event.type", "=", "device-params-changed" },
            Constraint { "event.subject.param-id", "=", "Route" },
            Constraint { "device.name", "=", WIRED_DEVICE },
          },
          EventInterest {
            Constraint { "event.type", "=", "device-params-changed" },
            Constraint { "event.subject.param-id", "=", "Route" },
            Constraint { "device.api", "=", "bluez5" },
            Constraint { "device.description", "=", BT_DESCRIPTION },
          },
        },
        execute = function (event)
          local device = event:get_subject ()
          local k = kind (device.properties)
          local r = k and output_route (device, k)
          local v = r and route_volume (r)
          -- in sync already, including the echo of our own change
          if not v then
            return
          end

          -- a ramp step coming back from the XM6; anything else stops the
          -- ramp and counts as a change of its own
          if k == "bt" and ramp then
            if math.abs (avrcp (v) - avrcp (ramp.last)) < 2.5 then
              return
            end
            log:info ("ramp stopped by another change")
            ramp = nil
          end

          if level and in_sync (k, v) then
            return
          end

          -- the XM6 reporting its own remembered volume after connecting:
          -- put the synced level back instead of following it
          if k == "bt" and bt_reconnecting then
            bt_reconnecting = false
            local t = target (k)
            if v > t then
              local _, n = route_volume (r)
              log:info (string.format ("XM6 reported %.4f, lowered to %.4f", v, t))
              set_route_volume (device, r, t, n)
              notify ("WH-1000XM6 volume lowered",
                  string.format ("It reconnected at %d %%, louder than wired; set back to %d %%.",
                      percent (v), percent (t)))
            elseif playing (device) then
              log:info (string.format ("XM6 reported %.4f, ramping to %.4f", v, t))
              start_ramp (device, r, v, t)
            else
              -- nothing plays, so nothing reaches the headphones until
              -- playback starts; no need to ramp
              local _, n = route_volume (r)
              log:info (string.format ("XM6 reported %.4f, idle, set to %.4f", v, t))
              set_route_volume (device, r, t, n)
            end
            return
          end

          level = k == "wired" and v / GAIN or v
          state_table ["level"] = tostring (level)
          state:save_after_timeout (state_table)
          log:info (string.format ("%s set to %.4f, level %.4f", k, v, level))

          local other = k == "wired" and "bt" or "wired"
          for d in devices ():iterate () do
            if kind (d.properties) == other then
              local o = output_route (d, other)
              local ov, n = nil, nil
              if o then
                ov, n = route_volume (o)
              end
              if ov and not in_sync (other, ov) then
                log:info (string.format ("%s follows at %.4f", other, target (other)))
                set_route_volume (d, o, target (other), n)
              end
            end
          end
        end
      }:register ()

      -- a route being restored (Bluetooth connecting, WirePlumber
      -- starting): put in the synced level before it is applied
      SimpleEventHook {
        name = "custom/xm6-volume-sync/restore",
        after = { "device/apply-route-props" },
        before = { "device/apply-routes" },
        interests = {
          EventInterest {
            Constraint { "event.type", "=", "select-routes" },
          },
        },
        execute = function (event)
          local device = event:get_subject ()
          local k = kind (device.properties)
          local selected = event:get_data ("selected-routes")
          if not level or not k or not selected then
            return
          end

          local enum = {}
          for p in device:iterate_params ("EnumRoute") do
            local r = parse (p, "EnumRoute")
            if r then
              enum [r.index] = r
            end
          end

          local new_selected = {}
          for device_id, json in pairs (selected) do
            local route = Json.Raw (json):parse ()
            local info = enum [route.index]
            if info and info.direction == "Output" and info.name == route_name (k) then
              local props = route.props or {}
              local n = (props.channelVolumes and #props.channelVolumes) or
                  (props.channelMap and #props.channelMap) or 2
              local vols = {}
              for i = 1, n do
                vols [i] = target (k)
              end
              props.channelVolumes = vols
              for key, val in pairs (props) do
                if type (val) == "table" then
                  props [key] = Json.Array (val)
                end
              end
              log:info (string.format ("restoring %s at %.4f", k, target (k)))
              if k == "bt" and not bt_reconnecting then
                bt_reconnecting = true
                bt_connects = bt_connects + 1
                local this_connect = bt_connects
                Core.timeout_add (10000, function ()
                  if bt_connects == this_connect then
                    bt_reconnecting = false
                  end
                  return false
                end)
              end
              json = Json.Object {
                index = route.index,
                props = Json.Object (props),
              }:to_string ()
            end
            new_selected [device_id] = json
          end
          event:set_data ("selected-routes", new_selected)
        end
      }:register ()
    '';

    # No `requires`: WirePlumber 0.5.19 keeps the quotes of JSON strings
    # there and then fails to start. The script looks its plugins up
    # lazily instead.
    extraConfig."60-xm6-volume-sync" = {
      "wireplumber.components" = [
        {
          name = "xm6-volume-sync.lua";
          type = "script/lua";
          provides = "custom.xm6-volume-sync";
        }
      ];
      "wireplumber.profiles".main."custom.xm6-volume-sync" = "required";
    };
  };
}
