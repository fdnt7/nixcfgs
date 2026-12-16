{
  # Hibernate to the swap file inside the encrypted volume. The offset is
  # from `btrfs inspect-internal map-swapfile -r /swap/swapfile` and changes
  # if the swap file is recreated.
  #
  # KNOWN ISSUES (last checked 2026-12-16 on Linux 7.3.9, BIOS 04.02):
  # resume works only when the memory map matches (1); the hang (2) is
  # fixed. On 7.3.6 one resume succeeded and the next was refused for (1);
  # on 04.02 the first try was refused for (1). On 7.3.8 one resume
  # succeeded (2026-12-12, log at 0x69eb6018), but the log still moves
  # every boot (0x69eba018, 0x64245018, 0x69eb6018 on the last three), so
  # that was a lucky match, not a fix. On 7.3.9 one resume succeeded too
  # (2026-12-16, first boot on 7.3.9, log low at 0x6428e018); the boots
  # before it were 0x69eb6018 and 0x69eb8018, so again no sign the log
  # stays put. 7.3.9 is not expected to matter: the address is the
  # firmware's choice. After both resumes the XM6 stayed
  # unconnected: the Bluetooth controller came back as a new adapter
  # (hci0 -> hci1, firmware reloaded), so BlueZ's ResumeDelay reconnect
  # did not apply, and bluetooth-reconnect only runs at login. Left as is
  # while resume itself is unreliable.
  #
  # 1. Memory map. The kernel refuses the image with "Hibernate inconsistent
  #    memory map detected!" and cold boots, losing the session, whenever
  #    the TPM event log moved between the hibernating and the resuming
  #    boot. The EFI stub asks the firmware to allocate the log (as ACPI
  #    reclaim memory, so it shows in the memory map) before it loads the
  #    initrd, and the firmware's choice varies: either just below the
  #    initrd (0x642...) or higher up (0x69eb... to 0x69f0...). The
  #    resume check in arch/x86/power/hibernate.c needs the whole map to be
  #    identical. The low address held through 7.3.1 (0x642b8018), for no
  #    cause found: not the BIOS, bootloader, kernel, initrd or USB devices.
  #    From 2026-11-10 it was mostly high, and different from one boot to
  #    the next: only 2 of 17 consecutive pairs up to 2026-12-04 matched.
  #    BIOS 04.02 (2026-12-08) did not fix it: the log was at 0x642b2018
  #    when hibernating and 0x69eb5018, a new high address, on resuming.
  #    https://community.frame.work/t/fw16-hibernation-fails-to-resume-firmware-presenting-different-memory-map-every-boot/83015
  #
  # 2. Wi-Fi driver (fixed in 7.3.2 by "wifi: mt76: mt7925: fix reset panic
  #    caused by the WM2 rx irq mask"; 7.3.6 adds the drv_pmctrl check
  #    below). Up to 7.3.1, with the memory map matching, the resumed
  #    kernel hung:
  #    mt7925e's reset work (mt7925_mac_reset_work -> mt7925e_mac_reset ->
  #    napi_disable) oopses on a NULL pointer right after wiphy_resume
  #    starts, and wiphy_resume never returns, so userspace stays frozen
  #    (black screen, no network). amdgpu and nvidia restore fine. Found
  #    with pm_print_times=1, kernel.sysrq=1 and a forced crash (on
  #    Framework keyboards SysRq is a Fn chord, not Alt+SysRq+C) whose
  #    dmesg tail went to EFI pstore. No upstream report of this exact
  #    crash found at the time.
  #
  # To retest (1) on a newer kernel or BIOS: compare the TPMEventLog=
  # address across boots in `journalctl -k | grep 'efi: ACPI='`. Drop this
  # note once resume works across boots. Workarounds for (1), neither
  # taken: hide the TPM in the BIOS (breaks ./tpm-unlock.nix), or patch
  # drivers/firmware/efi/libstub/tpm.c to allocate the log as
  # EFI_LOADER_DATA (a kernel rebuild on every update).
  boot.resumeDevice = "/dev/mapper/enc";
  boot.kernelParams = [ "resume_offset=533760" ];
}
