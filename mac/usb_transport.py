"""Only the measured QC editor HID interface; no audio/driver changes."""
class USBEditorUnavailable(OSError):
 def __init__(self,message):super().__init__(message);self.user_message=message

def open_editor(hid):
 candidates=[d for d in hid.enumerate(0x152a,0x880a) if d.get('interface_number') in (-1,5) and d.get('usage_page')==1 and d.get('usage')==0]
 if len(candidates)!=1:raise OSError('Connect exactly one Quad Cortex by USB. Close any other editors using this pedal, then reconnect.')
 device=hid.device()
 try:device.open_path(candidates[0]['path'])
 except OSError:
  try:device.close()
  except Exception:pass
  raise USBEditorUnavailable('Quad Cortex USB is busy or unavailable. Close any other editors on this system or other devices connected to the pedal, then tap OK to reconnect. If Mac PedalBridge cannot release it, update PedalBridge and try again.') from None
 return device


def usb_present(hid):
 """Read only the exact QC USB identity; do not open an editor or claim interfaces."""
 return bool(hid.enumerate(0x152a,0x880a))
