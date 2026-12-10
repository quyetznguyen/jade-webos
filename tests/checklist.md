# Alpha 0.2 acceptance
Automated gates: syntax; ISO SHA256; ISO <2 GiB; actual BIOS and UEFI live boot; automatic jade graphical session; panel; virtual HDA sink; Firefox headless screenshot; local CUPS; Calamares config and launcher present.
Manual gates (not implied by CI):
- Boot from USB on OptiPlex 990/3010 and ProDesk 400 G2; ensure no internal disk is modified.
- Calamares: install to an empty spare disk, both Legacy and UEFI; remove USB, reboot, sign in with chosen credentials, verify APT repositories and Firefox update; repeat offline if needed.
- LAN/DHCP, Firefox 1080p, dropped frames, TLS, audio output and volume, HDMI/analog, USB/IPP printing to paper, PDF.
- Shutdown/restart, idle and video RAM/CPU. Record results, no claims for untested hardware.

## Alpha 0.3 physical acceptance
- Complete BIOS/MBR and UEFI/GPT installs, password validation and boot without USB.
- Verify the actual right-click menu and both keyboard shortcuts, plus panel icons.
- Preserve an existing DATA partition and test clean NTFS/exFAT USB read/write; do not force dirty volumes.
- Check security timers, maintenance status and package repair on an installed machine.
- Measure idle RAM, boot time, and test real audio, web video and printing.
