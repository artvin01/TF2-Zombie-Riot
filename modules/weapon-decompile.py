# Parse all items, weapons and their paps.
import vdf
import os
import json
from subprocess import run as sp_run
from gamedata import modelmapping
from typing import Any
from dotenv import load_dotenv

type WeaponData = dict[str,str]

def read(filename:str) -> str:
    # Windows-specific fix to: https://stackoverflow.com/questions/9233027/unicodedecodeerror-charmap-codec-cant-decode-byte-x-in-position-y-character
    # No idea if applying encoding="utf-8" everywhere changes anything, better be safe
    if os.name == 'nt':
        with open(filename, 'r', encoding="utf-8") as f:
            return f.read()
    else:
        with open(filename, 'r') as f:
            return f.read()

def write(filename:str, val:str):
    with open(filename, 'w+') as f:
        f.write(str(val))
    return True

CFG_WEAPONS: dict[str,Any] = vdf.loads(read("./TF2-Zombie-Riot/addons/sourcemod/configs/zombie_riot/weapons.cfg"))["Weapons"]
DECOMPILED_MDLS:list[str]=[]
load_dotenv()

def decompile_model(path:str):
    pure_filename = path.split("/")[-1].split(".")[0]
    if (path not in DECOMPILED_MDLS):
        # Decompile model
        DECOMPILED_MDLS.append(path)
        prefix = ""
        if "zombie_riot" in path:
            path = f"TF2-Zombie-Riot/{path}"
        elif os.path.isdir("models"): # NOTE: https://tf2content.loadout.tf/
            path = f"models/{path}"
            prefix = "tf_"
        else:
            return

        #os.environ["WINEDEBUG"] = "-all" # Cleaner logs when decompiling on linux
        print(f"Attempting decompile: {path}")
        sp_run(["wine", "./bin/CrowbarDecompiler(1.1).exe", path, f"{prefix}decompiled/"])

        # Generate bodygroup mappings for model
        qcdata = read(f"{prefix}decompiled/{pure_filename}.qc")
        bodygroup_idx = 1
        bodygroup_map = {}
        for line in qcdata.splitlines():
            if line.strip().startswith("studio"):
                bodygroup_map[2**(bodygroup_idx-1)]=line.split(" ")[-1].strip('"')
                bodygroup_idx += 1
        write(f"{prefix}decompiled/{pure_filename}.json", json.dumps(bodygroup_map,indent=2))

class Weapon:
    def __init__(self, weapon_name: str, weapon_data: WeaponData):
        if weapon_name == "Wrench":
            decompile_model("models/weapons/c_models/c_wrench/c_wrench.mdl")
        elif "model_weapon_override" in weapon_data:
            decompile_model(weapon_data["model_weapon_override"])
        elif "classname" in weapon_data:
            decompile_model(modelmapping[weapon_data["classname"]])

        # Flat traversal since structure isn't needed in the decompilation process
        pap_idx = 1
        while pap_idx > 0:
            pap_key = f"pap_{pap_idx}_"
            if f"{pap_key}desc" not in weapon_data:
                if f"{pap_key}model_weapon_override" in weapon_data:
                    if weapon_data[f"{pap_key}model_weapon_override"] != "models/empty.mdl":
                        raise Exception(f"Weapon has model override but no description! {weapon_name} -> {pap_key}")
                pap_idx = -1
            else:
                if f"{pap_key}model_weapon_override" in weapon_data:
                    decompile_model(weapon_data[f"{pap_key}model_weapon_override"])
                elif f"{pap_key}classname" in weapon_data:
                    decompile_model(modelmapping[weapon_data[f"{pap_key}classname"]])
                pap_idx += 1

class GenericItem:
    def __init__(self, item_data: dict[str,Any]):
        self.is_item_category:bool="enhanceweapon_click" not in item_data and "cost" not in item_data
        self.is_weapon:bool=(("desc" in item_data) or ("author" in item_data)) and "weaponkit" not in item_data
        self.is_weapon_kit:bool="weaponkit" in item_data
        self.is_category:bool="author" not in item_data and "filter" in item_data and "whiteout" not in item_data

print("Parsing Weapon List...")

def item_block(data:dict[str,Any]):
    if "hidden" not in data:
        for item in data:
            item_data = data[item]
            itm = GenericItem(item_data)
            if itm.is_weapon:
                Weapon(item,item_data)
            elif itm.is_weapon_kit:
                Weapon(item,item_data)
                for k,v in item_data.items():
                    if GenericItem(v).is_weapon:
                        Weapon(k,v)
            elif item[0].isupper() and itm.is_category: # unneeded data is always lowercase...
                item_block(item_data)

for item_category in CFG_WEAPONS:
    if GenericItem(CFG_WEAPONS[item_category]).is_item_category:
        item_block(CFG_WEAPONS[item_category])
