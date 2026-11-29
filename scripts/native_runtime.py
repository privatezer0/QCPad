"""Check the shipped direct-runtime dependency closure without opening hardware."""
import ast
from pathlib import Path

def validate_companion_runtime(package):
 package=Path(package)
 for source in package.glob("*.py"):
  for node in ast.walk(ast.parse(source.read_text(),filename=str(source))):
   modules=[]
   if isinstance(node,ast.Import):modules=[v.name for v in node.names]
   elif isinstance(node,ast.ImportFrom):
    if node.module=="companion":modules=["companion."+v.name for v in node.names]
    elif node.module:modules=[node.module]
   for module in modules:
    if module.startswith("companion."):
     required=module.split(".")[1]
     if not (package/(required+".py")).is_file():
      raise RuntimeError(f"Direct runtime missing {required}.py required by {source.name}")
 return True


def validate_current_sources(engine, source_root):
 """Reject a stale staged engine even when its modules are otherwise complete."""
 engine=Path(engine);source_root=Path(source_root)
 sources=[(source_root/'ios/python'/name,engine/name) for name in ['entry.py','qualification.py','regression.py']]
 sources += [(p,engine/'companion'/p.name) for p in (source_root/'companion').glob('*.py') if p.name not in ['app.py','service.py']]
 for source,bundled in sources:
  if not source.is_file() or not bundled.is_file() or source.read_bytes()!=bundled.read_bytes():
   raise RuntimeError(f'Stale direct runtime source: {bundled.name}. Run scripts/prepare_native_python.py before building.')
 return True
