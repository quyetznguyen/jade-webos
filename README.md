# Jade WebOS Alpha 0.2

Lightweight Debian 13 amd64, Openbox, Firefox ESR, PipeWire and CUPS. Intended for web/video and basic printing on legacy PCs.

## Boot and install
Write the ISO in Rufus DD mode. Disable Secure Boot if firmware requires it (Secure Boot is not validated). Select the Live entry to try without installing; the temporary user is jade (fallback password live). Launch Install Jade WebOS from the desktop or right-click menu for the Debian Calamares graphical installer. The standard Debian live installer is also included as a fallback. Back up data first, disconnect unrelated disks if possible, and select the target carefully. Never use a production disk for the first installation test. Create your own password in the installer. No fixed installed-account password is configured.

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
