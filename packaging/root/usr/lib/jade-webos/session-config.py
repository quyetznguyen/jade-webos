#!/usr/bin/python3
"""One-time, unprivileged migration; never edit another user's files."""
import configparser
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import xml.etree.ElementTree as ET

NS = "http://openbox.org/3.4/rc"
ET.register_namespace("", NS)
q = lambda name: "{" + NS + "}" + name
home = Path.home()
cfg = Path(os.environ.get("XDG_CONFIG_HOME", home / ".config"))
marker = cfg / "jade-webos" / "migration-0.3"
if os.getuid() == 0:
    raise SystemExit("Run as the desktop user, not root")
if marker.exists():
    raise SystemExit(0)

def save(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    backup = path.with_name(path.name + ".pre-jade-0.3")
    if path.exists() and not backup.exists():
        shutil.copy2(path, backup)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as fp:
        tmp = Path(fp.name)
        fp.write(data)
    try:
        tmp.replace(path)
    finally:
        tmp.unlink(missing_ok=True)

# PCManFM desktop configuration (one screen by default).
pc = cfg / "pcmanfm" / "default"
for path in sorted(pc.glob("desktop-items-*.conf")) or [pc / "desktop-items-0.conf"]:
    ini = configparser.ConfigParser(interpolation=None, strict=False)
    ini.optionxform = str
    if path.exists():
        ini.read(path, encoding="utf-8")
    if not ini.has_section("*"):
        ini.add_section("*")
    ini.set("*", "show_wm_menu", "1")
    import io
    buf = io.StringIO()
    ini.write(buf, space_around_delimiters=False)
    save(path, buf.getvalue().encode())

rc = cfg / "openbox" / "rc.xml"
source = rc if rc.exists() else Path("/etc/xdg/openbox/rc.xml")
root = ET.parse(source).getroot()
keyboard = root.find(q("keyboard"))
if keyboard is None:
    keyboard = ET.SubElement(root, q("keyboard"))
for key, command in (("C-A-t", "xterm"), ("W-e", "pcmanfm")):
    if not any(key.lower() in b.get("key", "").lower().split() for b in keyboard.iter(q("keybind"))):
        bind = ET.SubElement(keyboard, q("keybind"), {"key": key})
        action = ET.SubElement(bind, q("action"), {"name": "Execute"})
        ET.SubElement(action, q("command")).text = command
save(rc, ET.tostring(root, encoding="utf-8", xml_declaration=True))
# Keep existing panel options and append only missing launchers.
panel = cfg / "tint2" / "tint2rc"
if panel.exists():
    text = panel.read_text()
    additions = ["/usr/share/applications/jade-files.desktop", "/usr/share/applications/jade-terminal.desktop"]
    for app in additions:
        if app not in text:
            text += "\nlauncher_item_app = " + app + "\n"
    save(panel, text.encode())
# Older menu may not have the new maintenance action. Preserve any custom entries.
menu = cfg / "openbox" / "menu.xml"
if menu.exists():
    text = menu.read_text()
    if "jade-maintenance status" not in text and "</menu>" in text:
        idx = text.rfind("</menu>")
        entry = '<item label="System maintenance"><action name="Execute"><command>xterm -hold -e jade-maintenance status</command></action></item>\n'
        text = text[:idx] + entry + text[idx:]
        ET.fromstring(text)
        save(menu, text.encode())
marker.parent.mkdir(parents=True, exist_ok=True)
marker.touch()
