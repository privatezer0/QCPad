"""Only the measured QC editor HID interface; no audio/driver changes."""
def open_editor(hid):
 candidates=[d for d in hid.enumerate(0x152a,0x880a) if d.get('interface_number') in (-1,5) and d.get('usage_page')==1 and d.get('usage')==0]
 if len(candidates)!=1:raise OSError('Connect exactly one Quad Cortex editor USB interface; close Cortex Control or the local PedalBridge using it.')
 device=hid.device();device.open_path(candidates[0]['path']);return device


def usb_present(hid):
 """Read only the exact QC USB identity; do not open an editor or claim interfaces."""
 return bool(hid.enumerate(0x152a,0x880a))
