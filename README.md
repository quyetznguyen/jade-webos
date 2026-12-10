# Jade WebOS Alpha 0.3

Lightweight Debian 13 amd64, Openbox, Firefox ESR, PipeWire and CUPS. Intended for web/video and basic printing on legacy PCs.

## Boot and install
Write the ISO in Rufus DD mode. Disable Secure Boot if firmware requires it (Secure Boot is not validated). Select the Live entry to try without installing; the temporary user is jade (fallback password live). Launch Install Jade WebOS from the desktop or right-click menu for the Debian Calamares graphical installer. The standard Debian live installer is also included as a fallback. Back up data first, disconnect unrelated disks if possible, and select the target carefully. Never use a production disk for the first installation test. Create your own password in the installer. No fixed installed-account password is configured.

## Upgrade Alpha 0.2 without reinstalling
Download the .deb and SHA256SUMS.txt from the same tested release. Verify the package before installing (no ISO download required):
```sh
sha256sum --ignore-missing -c SHA256SUMS.txt
sudo apt update
sudo apt install ./jade-webos-maintenance_0.3_all.deb
```
Only proceed if the .deb reports OK. Log out and back in (or reboot) for the desktop migration. It backs up changed configuration files as *.pre-jade-0.3 and does not format, repartition or repair data disks. Future Jade-specific updates are installed from reviewed release packages, not arbitrary remote scripts. Debian package dependencies and security updates come from signed Debian repositories. The release checksum detects corruption; it is not an independent signature.

## Maintenance
```sh
jade-maintenance status
sudo jade-maintenance update
sudo jade-maintenance repair
```
Repair fixes package configuration and dependency issues only. It refuses Live sessions, does not remove packages automatically or bypass signature checks, and never repairs NTFS automatically. For dirty NTFS, back up and use Windows chkdsk; do not force mount. Ctrl+Alt+T opens Terminal; Win+E opens Files. Existing customized keybindings take precedence. Standard Debian unattended-upgrades is enabled via its APT periodic configuration, with no automatic reboot. Check `systemctl list-timers 'apt-daily*'` on installed machines.

## Updates
On an installed system use Debian's signed repositories: open Synaptic or run:
```sh
sudo apt update
sudo apt upgrade
```
To update only the browser: `sudo apt install --only-upgrade firefox-esr`.
Keep the browser sandbox and TLS verification enabled. Live changes are temporary. Debian security updates do not require rebuilding the ISO. For audio click the speaker launcher, select the analog or HDMI output. CUPS is localhost-only.

## Release quality
CI checks shell/XML syntax, checksum and size, and boots the actual ISO in both BIOS and UEFI VMs with a virtual HDA card and no writable hard disk. Checks account, desktop, browser startup, PipeWire sink and CUPS, and installer files. It does not complete an installation, test Internet/video, real printer or physical audio. See tests/checklist.md. Releases remain prereleases until manual acceptance. Uses official Debian packages and Debian installer configuration; upstream sources at https://sources.debian.org/.
