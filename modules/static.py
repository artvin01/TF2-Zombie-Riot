from shutil import copytree
from pathlib import Path
import lib.rjsmin
copytree('docs', 'gh-pages', dirs_exist_ok=True)

def read(file:str):
    with open(file, "r") as f: return f.read() 

def write(file:str,val:str):
    with open(file,"w") as f: f.write(val)

for jsfile in Path("gh-pages/").glob("**/*.js"):
    print("Minifying",jsfile)
    write(jsfile, lib.rjsmin.jsmin(read(jsfile),False).replace("\n",";"))
