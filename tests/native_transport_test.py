"""Native transport framing adapter and driver boundary source checks (no pedal)."""
import pathlib,unittest,struct,sys
root=pathlib.Path(__file__).resolve().parents[1];sys.path.insert(0,str(root/'third_party/pyquadcortex'))
from pyquadcortex.protocol.framing import encode_message,decode_reports
class NativeReportTest(unittest.TestCase):
 def test_report_boundary_matches_driver(self):
  for n in [0,1,118,119,126,127,1024,4096]:
   payload=bytes(i%251 for i in range(n));reports=encode_message(19,payload)
   self.assertTrue(all(len(r)==129 and r[0]==2 and r[1]<=126 for r in reports));self.assertEqual(decode_reports(reports).payload,payload)
 def test_driver_scopes_only_hid_interface(self):
  import plistlib
  p=plistlib.loads((root/'driver/Info.plist').read_bytes())['IOKitPersonalities']['CortexUSBDriver'];self.assertEqual((p['idVendor'],p['idProduct'],p['bInterfaceNumber'],p['bInterfaceClass']),(5418,34826,5,3))
  e=plistlib.loads((root/'driver/CortexUSBDriver.entitlements').read_bytes());self.assertNotIn('com.apple.developer.driverkit.allow-third-party-userclients',e)
 def test_no_network_server_in_native_entry(self):
  text=(root/'ios/python/entry.py').read_text();self.assertNotIn('Service(',text);self.assertNotIn('serve_forever(',text);self.assertIn('session.open_device=NativeHID',text)
if __name__=='__main__':unittest.main()
