"""Reproducible Android staging; SDK, caches, secrets and outputs stay external."""
from pathlib import Path
import os,shutil,subprocess,hashlib,urllib.request
root=Path(__file__).resolve().parents[1];os.chdir(root)
icons=root/'Android/app/src/main/res/drawable-nodpi';icons.mkdir(parents=True,exist_ok=True)
shutil.copy2(root/'resources/brand/qcpad-icon.png',icons/'qcpad_icon.png')
for source,destination in [('companion','build/AndroidPython/companion'),('third_party/pyquadcortex/pyquadcortex','build/AndroidPython/pyquadcortex'),('web','web-assets/web')]:
 destination=Path(destination)
 if destination.exists():shutil.rmtree(destination)
 shutil.copytree(source,destination,ignore=shutil.ignore_patterns('__pycache__','*.pyc','app.py','service.py'))
# Android alone chooses the compact presentation from the native smallest width.
# Keep shared web/iOS bytes unchanged; the final deferred adapter restores Android
# USB choices after phone.js applies its iPhone-only connection presentation.
index=root/'web-assets/web/index.html'
html=index.read_text()
html=html.replace('<title>QCPad</title>', '<title>QCPad</title><script>window.QCPadPhone=window.QCPadAndroid.phoneLayout();</script>')
html=html.replace('<script defer src="app.js"></script>', '<script defer src="app.js"></script><script defer src="android.js"></script>')
index.write_text(html)
shutil.copy2(root/'Android/presentation.js',root/'web-assets/web/android.js')
notices=root/'web-assets/Licenses';notices.mkdir(parents=True,exist_ok=True)
for source in ['LICENSE','ACKNOWLEDGEMENTS.md','third_party/pyquadcortex/LICENSE','third_party/Chaquopy-LICENSE.txt','third_party/Apache-2.0.txt']:
 path=root/source
 if path.exists():shutil.copy2(path,notices/('QCPad.txt' if source=='LICENSE' else 'pyquadcortex.txt' if source=='third_party/pyquadcortex/LICENSE' else path.name))
wrapper=root/'Android/gradle/wrapper/gradle-wrapper.jar'
# The Gradle wrapper is fetched from its official source; no third-party JAR in Git.
if not wrapper.exists():subprocess.run(['curl','--fail','--location','https://raw.githubusercontent.com/gradle/gradle/v8.11.1/gradle/wrapper/gradle-wrapper.jar','--output',str(wrapper)],check=True)
expected='2db75c40782f5e8ba1fc278a5574bab070adccb2d21ca5a6e5ed840888448046'
if hashlib.sha256(wrapper.read_bytes()).hexdigest()!=expected:raise RuntimeError('Gradle wrapper checksum mismatch')
env=dict(os.environ);env.setdefault('GRADLE_USER_HOME',str(root/'work/gradle'));env.setdefault('TMPDIR',str(root/'work/tmp'));Path(env['TMPDIR']).mkdir(parents=True,exist_ok=True)
if not env.get('ANDROID_SDK_ROOT') and not (root/'Android/local.properties').exists():raise RuntimeError('Set ANDROID_SDK_ROOT to your installed Android SDK')
subprocess.run(['bash','Android/gradlew','-p','Android','--no-daemon','--max-workers=1','-Dorg.gradle.jvmargs=-Xmx1024m -Dfile.encoding=UTF-8 -Djava.io.tmpdir='+env['TMPDIR'],'assembleRelease'],env=env,check=True)
print(root/'Android/app/build/outputs/apk/release/app-release.apk')
