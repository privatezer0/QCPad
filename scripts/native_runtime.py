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
