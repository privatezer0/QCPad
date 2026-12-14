"""Package privacy declarations for CPython's bundled OpenSSL extensions.

These libraries implement local hashing and caller-directed TLS, with no
independent collection or tracking. File metadata access is scoped to the
app container (OpenSSL configuration/certificate files). App-level network
and storage behavior is declared separately in the host manifest.
"""
from pathlib import Path
import plistlib
import shutil
import sys

MODULES = ('_ssl', '_hashlib')
MANIFEST = Path(__file__).resolve().parents[1] / 'resources/privacy/python-openssl/PrivacyInfo.xcprivacy'


def validate(app):
    for name in MODULES:
        framework = Path(app) / 'Frameworks' / (name + '.framework')
        if not (framework / name).is_file():
            raise RuntimeError(f'Missing Python security extension: {name}')
        path = framework / 'PrivacyInfo.xcprivacy'
        if not path.is_file():
            raise RuntimeError(f'Missing privacy manifest: {name}')
        manifest = plistlib.loads(path.read_bytes())
        if manifest != plistlib.loads(MANIFEST.read_bytes()):
            raise RuntimeError(f'Unexpected Python security privacy declaration: {name}')


def stage(stdlib):
    """Use the runtime's supported sidecar hook, before framework signing."""
    for name in MODULES:
        modules = list(Path(stdlib).glob(f'python*/lib-dynload/{name}.*.so'))
        if len(modules) != 1:
            raise RuntimeError(f'Expected one {name} extension, found {len(modules)}')
        shutil.copy2(MANIFEST, modules[0].parent / (name + '.xcprivacy'))


if __name__ == '__main__':
    {'stage': stage, 'validate': validate}[sys.argv[1]](sys.argv[2])
