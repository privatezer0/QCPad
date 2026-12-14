"""Regression for Apple's ITMS-91061 rejection of full USB build 64."""
from pathlib import Path
import plistlib
import shutil
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
from python_privacy import MANIFEST, MODULES, stage, validate


class PythonPrivacyTests(unittest.TestCase):
    def test_sidecars_follow_upstream_framework_conversion(self):
        with tempfile.TemporaryDirectory() as temporary:
            app = Path(temporary)
            lib = app / 'python/lib/python3.13/lib-dynload'
            lib.mkdir(parents=True)
            for name in MODULES:
                (lib / (name + '.cpython-313-iphoneos.so')).write_bytes(b'fixture')
            stage(app / 'python/lib')
            for name in MODULES:
                framework = app / 'Frameworks' / (name + '.framework')
                framework.mkdir(parents=True)
                shutil.move(lib / (name + '.cpython-313-iphoneos.so'), framework / name)
                shutil.move(lib / (name + '.xcprivacy'), framework / 'PrivacyInfo.xcprivacy')
            validate(app)
            missing = app / 'Frameworks/_ssl.framework/PrivacyInfo.xcprivacy'
            missing.unlink()
            with self.assertRaisesRegex(RuntimeError, 'Missing privacy manifest: _ssl'):
                validate(app)
            shutil.copy2(MANIFEST, missing)
            missing.write_text('<?xml version="1.0"?><plist version="1.0"><dict/></plist>')
            with self.assertRaisesRegex(RuntimeError, 'Unexpected Python security privacy'):
                validate(app)

    def test_openssl_declares_upstream_file_metadata_reason(self):
        manifest = plistlib.loads(MANIFEST.read_bytes())
        self.assertEqual(manifest['NSPrivacyAccessedAPITypes'], [{
            'NSPrivacyAccessedAPIType': 'NSPrivacyAccessedAPICategoryFileTimestamp',
            'NSPrivacyAccessedAPITypeReasons': ['C617.1'],
        }])
        self.assertFalse(manifest['NSPrivacyTracking'])
        self.assertEqual(manifest['NSPrivacyCollectedDataTypes'], [])

    def test_incomplete_runtime_is_rejected(self):
        with tempfile.TemporaryDirectory() as temporary:
            with self.assertRaisesRegex(RuntimeError, 'Expected one _ssl'):
                stage(temporary)
            with self.assertRaisesRegex(RuntimeError, 'Missing Python security extension'):
                validate(temporary)


if __name__ == '__main__':
    unittest.main()
