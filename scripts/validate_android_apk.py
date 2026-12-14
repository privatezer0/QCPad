"""Check the actual Android APK's source closure; run with the build Python 3.13.

Signature verification is separate: apksigner verify --print-certs <apk>.
This does not establish physical USB/Bluetooth qualification.
"""
from pathlib import Path
import io, json, marshal, sys, zipfile

root = Path(__file__).resolve().parents[1]
apk = Path(sys.argv[1])
with zipfile.ZipFile(apk) as package:
    web_count = 0
    for source in (root / 'web').iterdir():
        if not source.is_file():
            continue
        expected = source.read_bytes()
        if source.name == 'index.html':
            expected = expected.decode().replace(
                '<title>QCPad</title>',
                '<title>QCPad</title><script>window.QCPadPhone=window.QCPadAndroid.phoneLayout();</script>'
            ).replace(
                '<script defer src="app.js"></script>',
                '<script defer src="app.js"></script><script defer src="android.js"></script>'
            ).encode()
        assert package.read('assets/web/' + source.name) == expected, source.name
        web_count += 1
    assert package.read('assets/web/android.js') == (root / 'Android/presentation.js').read_bytes()
    with zipfile.ZipFile(io.BytesIO(package.read('assets/chaquopy/app.imy'))) as python:
        source_count = 0
        for directory, prefix in [(root / 'companion', 'companion/'),
                                  (root / 'Android/app/src/main/python', '')]:
            for source in directory.glob('*.py'):
                if source.name in ('app.py', 'service.py'):
                    continue
                actual = marshal.loads(python.read(prefix + source.stem + '.pyc')[16:])
                expected = compile(source.read_bytes(), actual.co_filename, 'exec', dont_inherit=True)
                assert actual == expected, str(source.relative_to(root))
                source_count += 1
    for abi in ('arm64-v8a', 'x86_64'):
        assert 'lib/' + abi + '/libpython3.13.so' in package.namelist(), abi
    assert 'assets/Licenses/pyquadcortex.txt' in package.namelist()
    assert not any('phone-pairing' in name or 'phone-fixture' in name for name in package.namelist())
print(json.dumps({'webAssetsVerified': web_count, 'androidAdapterVerified': True,
                  'compiledPythonModulesVerified': source_count, 'abis': ['arm64-v8a', 'x86_64'],
                  'testFixtureAndPairingAbsent': True}))
