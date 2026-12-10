#!/usr/bin/python3
# Run at ISO build time, before any live or installed user is created.
from pathlib import Path
import xml.etree.ElementTree as ET
NS = "http://openbox.org/3.4/rc"
ET.register_namespace("", NS)
q = lambda n: "{" + NS + "}" + n
src = Path("/etc/xdg/openbox/rc.xml")
tree = ET.parse(src)
root = tree.getroot()
keyboard = root.find(q("keyboard"))
assert keyboard is not None
for key, command in (("C-A-t", "xterm"), ("W-e", "pcmanfm")):
    for parent in list(keyboard.iter()):
        for child in list(parent):
            if child.tag == q("keybind") and key.lower() in child.get("key", "").lower().split():
                parent.remove(child)
    binding = ET.SubElement(keyboard, q("keybind"), {"key": key})
    action = ET.SubElement(binding, q("action"), {"name": "Execute"})
    ET.SubElement(action, q("command")).text = command
menu = root.find(q("menu"))
if menu is not None:
    for f in list(menu.findall(q("file"))):
        if f.text and "debian-menu.xml" in f.text:
            menu.remove(f)
    if not any(f.text == "menu.xml" for f in menu.findall(q("file"))):
        ET.SubElement(menu, q("file")).text = "menu.xml"
dst = Path("/etc/skel/.config/openbox/rc.xml")
dst.parent.mkdir(parents=True, exist_ok=True)
tree.write(dst, encoding="utf-8", xml_declaration=True)
