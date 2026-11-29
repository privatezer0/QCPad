import unittest
from mac.usb_transport import usb_present

class PresenceTests(unittest.TestCase):
 def test_presence_never_opens_editor(self):
  class HID:
   def enumerate(self,vendor,product):
    self.identity=(vendor,product)
    return [{'interface_number':5}]
   def device(self):raise AssertionError('Presence must not claim a USB interface')
  hid=HID()
  self.assertTrue(usb_present(hid))
  self.assertEqual(hid.identity,(0x152a,0x880a))
 def test_absent_and_multiple_devices(self):
  class HID:
   def enumerate(self,*identity):return self.devices
  hid=HID()
  hid.devices=[];self.assertFalse(usb_present(hid))
  # Multiple attached QCs still means USB is deliberate; the editor explains ambiguity.
  hid.devices=[{},{}];self.assertTrue(usb_present(hid))
