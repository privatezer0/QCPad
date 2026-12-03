"""Package the signed iPhone host separately from existing iPad installers."""
import argparse,hashlib,pathlib,subprocess,sys,tempfile,zipfile
p=argparse.ArgumentParser();p.add_argument('--app',type=pathlib.Path,required=True);p.add_argument('--output-dir',type=pathlib.Path,required=True);a=p.parse_args();app=a.app.resolve();out=a.output_dir.resolve();out.mkdir(parents=True,exist_ok=True)
subprocess.run([sys.executable,str(pathlib.Path(__file__).with_name('validate_phone_bundle.py')),str(app)],check=True)
ipa=out/'QCPad-iPhone-1.1-build62-development.ipa'
with tempfile.TemporaryDirectory(dir=out) as td:
 payload=pathlib.Path(td)/'Payload';payload.mkdir();subprocess.run(['ditto',str(app),str(payload/app.name)],check=True)
 subprocess.run(['ditto','-c','-k','--norsrc','--keepParent',str(payload),str(ipa)],check=True)
with zipfile.ZipFile(ipa) as archive:
 assert archive.testzip() is None
 for path in app.rglob('*'):
  if path.is_file():assert archive.read('Payload/'+app.name+'/'+path.relative_to(app).as_posix())==path.read_bytes()
digest=hashlib.sha256(ipa.read_bytes()).hexdigest();(out/'SHA256SUMS.txt').write_text(digest+'  '+ipa.name+'\n');print(ipa.name,ipa.stat().st_size,digest)
