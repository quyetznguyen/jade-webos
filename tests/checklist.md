# Alpha 0.2 acceptance
Automated gates: syntax; ISO SHA256; ISO <2 GiB; actual BIOS and UEFI live boot; automatic jade graphical session; panel; virtual HDA sink; Firefox headless screenshot; local CUPS; Calamares config and launcher present.
Manual gates (not implied by CI):
- Boot from USB on OptiPlex 990/3010 and ProDesk 400 G2; ensure no internal disk is modified.
- Calamares: install to an empty spare disk, both Legacy and UEFI; remove USB, reboot, sign in with chosen credentials, verify APT repositories and Firefox update; repeat offline if needed.
- LAN/DHCP, Firefox 1080p, dropped frames, TLS, audio output and volume, HDMI/analog, USB/IPP printing to paper, PDF.
- Shutdown/restart, idle and video RAM/CPU. Record results, no claims for untested hardware.

## Alpha 0.3 maintenance acceptance (manual)
- Upgrade an installed Alpha 0.2 via .deb; preserve accounts and DATA, reboot, verify version and desktop backups.
- Verify right-click menu, Ctrl+Alt+T, Win+E, panel launchers, and persistence after logout.
- Test clean NTFS and exFAT removable media: copy/read/write, eject, reboot; verify checksums. Dirty NTFS must not be force-mounted or repaired automatically.
- Complete a fresh BIOS and UEFI disk installation with a strong password, not only Live boot.
- Check signed Debian APT sources, package repair, security timers, no automatic reboot. Test real video/audio/printing.
