"""One serialized USB session, authenticated pinned-TLS LAN interface."""
import dataclasses,json,math,os,secrets,ssl,sys,threading,time,hashlib,subprocess,pathlib,hmac,socket
from http.server import ThreadingHTTPServer,BaseHTTPRequestHandler
ROOT=pathlib.Path(getattr(sys,'_MEIPASS',pathlib.Path(__file__).resolve().parents[1]))
sys.path.insert(0,str(ROOT/'third_party/pyquadcortex'))
from pyquadcortex import protocol
from pyquadcortex.protocol import profiles,targets,values
from pyquadcortex.protocol.support import Support
from pyquadcortex.protocol.proto import ProductionAutomation_pb2 as pa
from companion.model import normalize,catalog_view

from companion.backend import Backend

class Service:
 def __init__(self,config_dir=None,port=17869):
  self.dir=pathlib.Path(config_dir or pathlib.Path.home()/'Library/Application Support/CortexPadBridge');self.dir.mkdir(parents=True,exist_ok=True);os.chmod(self.dir,0o700)
  self.config=self.dir/'connection.json'
  if self.config.exists():self.settings=json.loads(self.config.read_text())
  else:self.settings={'token':secrets.token_urlsafe(32),'port':port};self.config.write_text(json.dumps(self.settings));os.chmod(self.config,0o600)
  self.cert=self.dir/'bridge.crt';self.key=self.dir/'bridge.key'
  if not self.cert.exists():subprocess.run(['/usr/bin/openssl','req','-x509','-newkey','rsa:2048','-nodes','-keyout',str(self.key),'-out',str(self.cert),'-days','3650','-subj','/CN=CortexPad Bridge'],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL);os.chmod(self.key,0o600)
  der=ssl.PEM_cert_to_DER_cert(self.cert.read_text());self.pin=hashlib.sha256(der).hexdigest();outer=self
  class Handler(BaseHTTPRequestHandler):
   def log_message(self,*args):pass
   def send_json(self,value,status=200):
    data=json.dumps(value,allow_nan=False).encode();self.send_response(status);self.send_header('Content-Type','application/json');self.send_header('Cache-Control','no-store');self.send_header('Content-Length',str(len(data)));self.end_headers();self.wfile.write(data)
   def do_GET(self):
    if not self.authorized():return
    if self.path=='/state':self.send_json(outer.backend.snapshot)
    elif self.path=='/catalog':self.send_json(outer.backend.catalog)
    elif self.path=='/captures':
     try:self.send_json(outer.backend.captures())
     except Exception as e:self.send_json({'error':str(e)},400)
    else:self.send_json({'error':'Not found'},404)
   def authorized(self):
    if not hmac.compare_digest(self.headers.get('X-CortexPad-Token',''),outer.settings['token']):self.send_json({'error':'Pair this iPad with the bridge.'},401);return False
    return True
   def do_POST(self):
    if not self.authorized():return
    try:
     n=int(self.headers.get('Content-Length','0'))
     if self.path!='/command' or not 0<n<=65536:raise ValueError('Invalid request.')
     self.send_json(outer.backend.command(json.loads(self.rfile.read(n))))
    except Exception as e:self.send_json({'error':str(e)},400)
  self.http=ThreadingHTTPServer(('0.0.0.0',int(self.settings['port'])),Handler);context=ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER);context.minimum_version=ssl.TLSVersion.TLSv1_2;context.load_cert_chain(self.cert,self.key);self.http.socket=context.wrap_socket(self.http.socket,server_side=True);self.backend=Backend(self.dir/'Backups')
 def serve(self):self.http.serve_forever(poll_interval=.25)
 def stop(self):self.backend.stop();self.http.shutdown();self.http.server_close()

if __name__=='__main__':
 s=Service(os.environ.get('CORTEXPAD_CONFIG'))
 try:s.serve()
 finally:s.backend.stop()
