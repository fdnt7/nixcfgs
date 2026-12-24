{
  # Lets Waydroid's Android reach the internet with Mullvad connected, through
  # its tunnel.
  #
  # Mullvad already forwards Android's traffic into the tunnel, and nowhere
  # else. What it drops, unless it shares the local network, is Android asking
  # this host for an address and for names, both answered by Waydroid's dnsmasq.
  # Sharing would let through every private network the machine joins, so only
  # those two are let through here, with the mark Mullvad's firewall accepts on
  # a connection (./tailscale.nix), before its filter chains (0).
  #
  # Only those two: the mark on a connection Mullvad forwards would take it
  # around the tunnel.
  networking.nftables = {
    enable = true;
    tables.waydroid-mullvad = {
      family = "inet";
      content = ''
        chain input {
          type filter hook input priority -10; policy accept;
          iifname "waydroid0" meta l4proto { tcp, udp } th dport { 53, 67 } ct mark set 0x00000f41
        }

        chain output {
          type filter hook output priority -10; policy accept;
          oifname "waydroid0" meta l4proto { tcp, udp } th sport { 53, 67 } ct mark set 0x00000f41
        }

        # The tunnel takes smaller packets than waydroid0, and Mullvad drops
        # the errors that would tell Android so: fit TCP to the smaller of
        # the two from the start
        chain forward {
          type filter hook forward priority -10; policy accept;
          iifname "waydroid0" tcp flags syn tcp option maxseg size set rt mtu
          oifname "waydroid0" tcp flags syn tcp option maxseg size set rt mtu
        }
      '';
    };
  };
}
