"""Run real client lifecycle code against a CoreBluetooth test double, no radios."""
from pathlib import Path
import os,subprocess
root=Path(__file__).resolve().parents[1];os.chdir(root)
build=root/'work/BluetoothLifecycle';build.mkdir(parents=True,exist_ok=True)
subprocess.run(['xcrun','swiftc','-swift-version','5','-emit-module','-emit-library','-module-name','CoreBluetooth','tests/bluetooth-lifecycle/CoreBluetooth.swift','-emit-module-path',str(build/'CoreBluetooth.swiftmodule'),'-o',str(build/'libCoreBluetooth.dylib')],check=True)
subprocess.run(['xcrun','swiftc','-swift-version','5','-parse-as-library','-I',str(build),'-L',str(build),'-lCoreBluetooth','-Xlinker','-rpath','-Xlinker',str(build),'ios/BluetoothEditor.swift','ios/BridgeClient.swift','tests/bluetooth-lifecycle/LifecycleTests.swift','-o',str(build/'lifecycle-tests')],check=True)
subprocess.run([str(build/'lifecycle-tests')],check=True)
