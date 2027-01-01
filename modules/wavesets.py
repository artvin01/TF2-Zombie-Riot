# Parse all NPCs & Wavesets
import util
import os
import pathlib
import json
import time
import modules.shared
import vdf
from subprocess import check_output
from datetime import datetime
from typing import Any
from copy import deepcopy

"""
TODO
[ ] Complete const2 support
[ ] Include main music parts somehow
"""

# General ================================
PROPERTY_MAPPINGS = {
    "is_boss": {
        "0": "", # used in rogue??? why..
        "1": "Boss",
        "2": "RaidWithPrepare",
        "3": "RaidNoPrepare",
        "4": "" # unknown, used in bossrush
    },
    "is_outlined": "Outline",
    "force_scaling": "ForceScaling",
    "is_health_scaling": "HealthScaling",
    "is_immune_to_nuke": "" # deprecated => hidden
}

MULTIPLIER_MAPPINGS = {
    "extra_melee_res": "☛",
    "extra_ranged_res": "➶",
    "extra_speed": "↗",
    "extra_damage": "⚔",
    "extra_size": "⤡",
}

waveset_cache: dict[str,dict[str,Any]] = {}
def parse_all_npcs() -> tuple[dict[str, modules.shared.BaseNPC], dict[str, list[modules.shared.BaseNPC]]]:#, dict[str,modules.shared.BaseNPC]]:
    npc_by_file: dict[str,modules.shared.BaseNPC] = {}
    npc_by_category: dict[str,list[modules.shared.BaseNPC]] = {}
    #npc_by_id: dict[str,modules.shared.BaseNPC] = {}

    def map_to_dummy(key, dummy, npc_obj):
        # ty doesn't play well with this
        ref = getattr(npc_obj, key)
        setattr(dummy,key,ref[min(len(ref)-1,i)])

    for file in pathlib.Path(PATH_NPC).glob('**/*'):
        if os.path.isfile(file.absolute()):
            npc_obj = modules.shared.BaseNPC(str(file.absolute()))
            if not npc_obj.HIDDEN:
                plugin_name = npc_obj.plugin
                if isinstance(plugin_name, list):
                    # Unpack filetype: multi / shared
                    for i,pn in enumerate(plugin_name):
                        dummy = deepcopy(npc_obj)

                        if npc_obj.filetype == "shared":
                            map_to_dummy("health", dummy, npc_obj)

                        [map_to_dummy(k, dummy, npc_obj) for k in [
                            "plugin",
                            "category",
                            "flags"
                        ]]

                        assert isinstance(dummy.plugin, str)
                        assert isinstance(dummy.name, str)
                        dummy.id = util.id_from_str(dummy.plugin + dummy.name + dummy.description + dummy.PATH, 3)

                        npc_by_file[pn] = dummy
                        if dummy.category not in npc_by_category:
                            npc_by_category[dummy.category] = [] # ty: ignore

                        npc_by_category[dummy.category].append(dummy) # ty: ignore
                        """
                        if dummy.id in npc_by_id:
                            print("[parse_all_npcs] filetype:multi/shared - Oops! id",dummy.id,"already exists")
                            exit()
                        npc_by_id[dummy.id] = dummy
                        """
                else:
                    # filetype: single
                    npc_by_file[plugin_name] = npc_obj
                    if npc_obj.category not in npc_by_category:
                        npc_by_category[npc_obj.category]=[] # ty: ignore
                    npc_by_category[npc_obj.category].append(npc_obj) # ty: ignore
                    """
                    if npc_obj.id in npc_by_id:
                        print("[parse_all_npcs] filetype:single - Oops! id",npc_obj.id,"already exists")
                        exit()
                    npc_by_id[npc_obj.id] = npc_obj
                    """

    if "npcs" in util.DEBUG:
        util.write("npc_data.json",json.dumps(npc_by_file,indent=2))

    return npc_by_file, npc_by_category #, npc_by_id

def parse_default_cash():
    return util.normalize_whitespace(util.read("TF2-Zombie-Riot/addons/sourcemod/scripting/zombie_riot/zr_core.sp").split("public const int DefaultWaveCash[] =\n{\n")[1].split("\n};")[0]).split(", ")

def parse_default_mission_client(): # Default for 'character_hired_by' entry
    return util.read("TF2-Zombie-Riot/addons/sourcemod/scripting/zombie_riot/zr_core.sp").split('#define DEFAULT_MISSION_CLIENT "')[1].split('"')[0]

def unique_enemy_delays(w: str) -> str:
    # Make each wave delay unique as not to lose out on info (for example if 2 enemies have same wave delay)
    # https://stackoverflow.com/questions/41941116/replace-each-occurrence-of-sub-strings-in-the-string-with-randomly-generated-val
    space = "		"

    def bl(n_w,n_dstr):
        n_dstr_ct = n_w.count(n_dstr)
        if n_dstr_ct == 1: return n_w
        n_w = n_w.replace("{","{{").replace("}","}}") # double curly brackets get ignored by .format
        n_w = n_w.replace(f'{space}"{n_dstr}"', space+'"{}"')
        return n_w.format(*(" "*i + n_dstr for i in range(n_dstr_ct)))


    for d in range(0,31): # most delays start with 0-5, with exceptions like 20,23,30 (see: classic_blitz.cfg)
        if f"{d}." in w:
            for d2 in range(0,10):
                if (dstr:=f"{d}.{d2}") in w:
                    w = bl(w,dstr)
                    for d3 in range(0,10):
                        if (dstr2:=f"{d}.{d2}{d3}") in w: w = bl(w,dstr2)

    return w

def get_npc(plugin: str) -> dict[str, str]:
    npc_data = NPCS_BY_FILENAME[plugin]
    assert all(isinstance(flag, str) for flag in npc_data.flags) # list[str]
    if "0" not in npc_data.flags and "-1" not in npc_data.flags:
        npc_flags = "Flags: "
        dflags = ", ".join([modules.shared.FLAG_MAPPINGS[item] for item in npc_data.flags]) # ty: ignore[invalid-argument-type]
        npc_flags += dflags + "  \n"
    else:
        npc_flags = ""
    return {
        "plugin": plugin,
        "flags": npc_flags,
        "description": npc_data.description
    }

def add_music(title, modal: dict[str,str | bool | list[str]], src: str):
    if not title:
        title = modal["filename"]
    if title not in MUSIC_BY_TITLE:
        modal["src"] = [src]
        MUSIC_BY_TITLE[title] = modal
    else:
        if src not in MUSIC_BY_TITLE[title]["src"]:
            MUSIC_BY_TITLE[title]["src"].append(src)

def parse_wave(wave_idx: int, wave_data: dict[str, Any], auto_wave_cash: bool, context: dict[str,str], return_obtainables=False):
    output:list[dict[str,Any]] = []
    output_hashes: dict[str,int] = {}
    has_cash_entry = False
    obtainables = []

    for wave_entry, wave_entry_data in wave_data.items():
        try:
            float(wave_entry)
        except ValueError:
            if wave_entry.startswith("music_"):
                if (modal := util.music_modal(wave_entry_data)):
                    add_music(modal["musictitle"], modal, src=f"waveset_viewer{util.FILEEND}?w={context["waveset"]}&wv={wave_idx}")
                    output.append(modal)

            if wave_entry == "xp":
                output.append({
                    "type": "info",
                    "text": f"Wave XP: {int(wave_entry_data)*5}"
                })

            if wave_entry == "cash":
                has_cash_entry = True
                output.append({
                    "type": "info",
                    "text": f"Wave cash: <span class=\"money\">{wave_entry_data}</span>"
                })

            if wave_entry == "setup":
                output.append({
                    "type": "info",
                    "text": f"Setup time: {util.as_duration(int(wave_entry_data))}"
                })
            continue

        """
        ? - use unknown
        // comment from TF2-Zombie-Riot code
        ( ) own comment

        Builtin - accounted for on its own
        Flag - self explanatory
        Special Flag - in flag list but accounted for on its own
        Mult - multipliers (melee res, ranged res, speed, dmg), after flag

        # Wave
        Int count => Builtin //how many of that npc spawns. note: on max player counts this number is multiplied by 4. on 4 playercount, its just this number.
        Float delay => Hidden //setting this to "0.0" will make it wait for this npc group to die before spawning the next npc group.

        # NPC
        Int health => Hidden
        Bool is_boss => Flag //if a npc has this, they will get outlined, bonus damage, and their health scales. (1: boss 2: raid w/prepare :3 raid w/o prepare 4: ?)
        Bool force_scaling => Flag
        Float waiting_time_give ?
        Bool does_not_scale (true if count <= 0) => Flag ?
        Bool ignore_max_cap (ignore npc count and spawn forever => Support Type)
        Bool is_outlined => Flag //if the npc is outlined.
        Bool is_health_scaling => Flag //if the npc's health should scale.
        Bool is_immune_to_nuke => Flag //if immune to the nuke powerup drop.
        Bool is_static ?
        Int team_npc (default 3) => Support Type (not in PROPERTY_MAPPINGS) //the team the npc is on. 999 = free for all. 2 = red team, aka ally. (NOTE: red team shown in support section of wave)
        Float cash => Hidden //how much cash this npc drops when it dies, note: this is now mostly redundant since raidmode can automatically calculate this. (thank god). full cash gotten = this*count.

        ％
        Float extra_melee_res => ☛ Mult //dmg is multiplied by this. 1.0 = 0% dmg resistance, 2.0 = npc takes 2x damage. 0.5 = npc takes half dmg.
        Float extra_ranged_res => ➶ Mult
        Float extra_speed => ↗ Mult [Value not shown in-game] (unsure about this icon) //multiplies the base speed of the npc by this much.
        Float extra_damage => ⚔ Mult
        Float extra_size => ⤡ Mult [Value not shown in-game] //size multi.
        Float extra_thinkspeed => ≫ Mult affects f_AttackSpeedNpcIncrease
            attackspeed = attackspeed * extra_thinkspeed
            default of attackspeed is 1.0 but npc code can change that so shown value is only speculative
            displayed with (1.0 / Attackspeed) * 100.0

        Int danger_level ? (Only used in challenges/freeplay/advanced.cfg)
        String custom_name => Builtin (replaces NPC name)
        (
        String data => Builtin (variations of the same NPC)
        String spawn ?
        )
        """

        # NOTE count is no longer bold when not scaled!!
        count = "1" if wave_entry_data["count"] == "0" else wave_entry_data["count"]

        if wave_entry_data["plugin"] in NPCS_BY_FILENAME:
            npc_data = NPCS_BY_FILENAME[wave_entry_data["plugin"]]
            if (npc_data.category=="Type_Hidden") and (wave_entry_data["plugin"] not in modules.shared.NPC_WHITELIST):
                continue
        else:
            raise FileNotFoundError(f"Plugin name {wave_entry_data["plugin"]} missing!")

        try:
            npc_name = npc_data.name
        except AttributeError:
            npc_name = wave_entry_data["plugin"]

        if "custom_name" in wave_entry_data:
            npc_name = wave_entry_data["custom_name"]

        if npc_data.obtain_item:
            obtainables.append({
                "item": npc_data.obtain_item,
                "npc_name": npc_name,
            })

        npc_name_prefix = ""
        # Health data
        """
        bool carrier = data[0] == 'R';
        bool elite = !carrier && data[0];
        """
        extra_info:str = ""
        if "health" in wave_entry_data:
            extra_info += f" {util.format_num(wave_entry_data["health"])}HP"
        elif npc_data:
            if isinstance(npc_data.health, dict):
                if len(wave_entry_data.get("data",""))>0 and npc_data.has_prefix_logic:
                    """
                    prefix logic:
                        bool carrier = data[0] == 'R';
                        bool elite = !carrier && data[0];

                    usually accompanied with data like:
                        "Regressed"
                        "Elite"
                    """
                    data_key = wave_entry_data["data"]

                    # prefixes (logic carried over from zr code)
                    carrier = data_key[0] == "R"
                    elite = (not carrier) and data_key[0] # If first char isn't R but data exists

                    data_key = "carrier" if carrier else ("elite" if elite else ("default" if (npc_name_prefix:="!c") else None))

                    if data_key not in npc_data.health and "any" in npc_data.health:
                        data_key = "any"
                    elif data_key not in npc_data.health:
                        data_key = "default"

                    npc_name_prefix += wave_entry_data["data"].capitalize()
                    util.debug(f"Parsing HP Value {npc_data.health} DATA value {wave_entry_data["data"]} CHOSEN value {data_key}", "npcs", "OKCYAN")
                    h = f" {npc_data.health[data_key.lower()]}"
                else:
                    h = npc_data.health["default"]

                extra_info += f" {util.format_num(h)}HP"
            else:
                extra_info += f" {npc_data.health}"
        else:
            extra_info += " ?HP"

        # (by property in waveset) Auto NPC flags (SetupFlags logic in waves.sp)
        """
        Miniboss
        if(data.Is_Boss || data.Is_Outlined)
            flags |= MVM_CLASS_FLAG_MINIBOSS;

        Alwayscrit
        if(data.ExtraMeleeRes < 1.0 ||
        data.ExtraRangedRes < 1.0 ||
        data.ExtraSpeed > 1.0 ||
        data.ExtraDamage > 1.0 ||
        data.ExtraThinkSpeed > 1.0 ||
        data.Is_Boss > 1)
            flags |= MVM_CLASS_FLAG_ALWAYSCRIT;
        """
        npc_css_class = ""
        npc_extra_flags: list[str] = []

        c_is_boss = float(wave_entry_data.get("is_boss",0)) # int
        c_is_outlined = float(wave_entry_data.get("is_outlined" ,0)) # int
        c_extra_melee_res = float(wave_entry_data.get("extra_melee_res", 1.0))
        c_extra_ranged_res = float(wave_entry_data.get("extra_ranged_res", 1.0))
        c_extra_speed = float(wave_entry_data.get("extra_speed", 1.0))
        c_extra_damage = float(wave_entry_data.get("extra_damage", 1.0))
        c_extra_thinkspeed = float(wave_entry_data.get("extra_thinkspeed", 1.0))
        cases = {
            "MVM_CLASS_FLAG_SUPPORT": c_is_boss < 2 and (wave_entry_data.get("ignore_max_cap")=="1" or wave_entry_data.get("team_npc")=="2" or wave_entry_data.get("is_static")=="1"),
            "MVM_CLASS_FLAG_MINIBOSS": (c_is_boss or c_is_outlined),
            "MVM_CLASS_FLAG_ALWAYSCRIT": c_extra_melee_res<1.0 or \
                        c_extra_ranged_res<1.0 or \
                        c_extra_speed>1.0 or \
                        c_extra_damage>1.0 or \
                        c_extra_thinkspeed>1.0 or \
                        c_is_boss>1
        }
        if npc_data:
            for flag,case_ in cases.items():
                if case_ and (flag not in npc_data.flags):
                    extra_info += f" {modules.shared.FLAG_MAPPINGS[flag]}"
                    npc_css_class += f" {modules.shared.FLAG_CSS[flag]}"
                    npc_extra_flags.append(flag)
        else:
            for flag,case_ in cases.items():
                if case_:
                    extra_info += f" {modules.shared.FLAG_MAPPINGS[flag]}"
                    npc_css_class += f" {modules.shared.FLAG_CSS[flag]}"
                    npc_extra_flags.append(flag)

        # (in code) Predefined NPC flags (plugin_name.sp data.Flags=<x>)
        desc = ""
        if npc_data:
            for flag in npc_data.flags:
                if isinstance(flag, str) and flag != "0" and flag != "-1":
                    extra_info += f" {modules.shared.FLAG_MAPPINGS[flag]}"
                    npc_css_class += f" {modules.shared.FLAG_CSS[flag]}"
                    npc_extra_flags.append(flag)

            # Get icon
            image = modules.shared.get_npc_icon(npc_data.icon)

            if npc_data.category != "Type_Hidden":
                desc = util.divfornewline(npc_data.description)
        else:
            # temporarily an actual missing image
            image = "missing.png" # npc not found at all. this only happens when parse_wave has force=true

        for property_, val in PROPERTY_MAPPINGS.items():
            if property_ in wave_entry_data:
                if isinstance(val, dict):
                    extra_info += f" {val[wave_entry_data[property_]]}"
                else:
                    if wave_entry_data[property_] == "1":
                        extra_info += f" {val}"

        for multiplier, char in MULTIPLIER_MAPPINGS.items():
            if multiplier in wave_entry_data:
                percent = float(wave_entry_data[multiplier])*100

                # NOTE in npcs.sp, <10% has .2f and >10% has .0f
                percent_text = f"{percent:.2f}"
                if float(percent_text).is_integer():
                    percent_text = int(percent)

                extra_info += f" {char} {percent_text}％"

        if "extra_thinkspeed" in wave_entry_data:
            percent = (1.0 / float(wave_entry_data["extra_thinkspeed"])) * 100.0 # use extra_thinkspeed since attackspeed=1.0 is assumed
            percent_text = f"{percent:.2f}"
            if float(percent_text).is_integer():
                percent_text = int(percent)
            extra_info += f" ≫≈{percent_text}％" # rough estimate!!


        # Turn NPC music entries into simple text.
        music = ""
        for entry in npc_data.music_entries:
            add_music(entry["musictitle"], entry, f"npcs{util.FILEEND}?id={npc_data.id}")
            music += util.musicmodal_to_html(entry)

        # Add npc to wave data output for waves.js to be parsed
        npc_output = {
            "type": "npc",
            "img": image if image else "",
            "prefix": npc_name_prefix,
            "display_name": npc_name,
            "plugin_name": wave_entry_data["plugin"], # used in npc preview html template?
            "extra_info": extra_info + desc + music,
            # waves.sp line 4165 if(data.Is_Boss < 2 && (support || data.ignore_max_cap || data.Is_Static || data.Team == TFTeam_Red))
            "css_class": npc_css_class,
        }
        npc_hash = util.id_from_str(json.dumps(npc_output)) # same NPC data will output same hash
        npc_output["count"] = count
        npc_output["delay"] = float(wave_entry) # Budget in betting wars
        if "danger_level" in wave_entry_data: # Freeplay
            npc_output["danger_level"] = wave_entry_data["danger_level"]
        if npc_hash not in output_hashes:
            output.append(
                npc_output
            )
            output_hashes[npc_hash] = len(output)-1
        else:
            output[output_hashes[npc_hash]]["count"] = str(int(output[output_hashes[npc_hash]]["count"]) + int(npc_output["count"]))


    if (not has_cash_entry) and len(DEFAULT_CASH_BY_WAVE)>=wave_idx and auto_wave_cash:
        output.append({
            "type": "info",
            "text": f"Wave cash: <span class=\"money\">{DEFAULT_CASH_BY_WAVE[wave_idx-1]}</span>"
        })

    if return_obtainables:
        return output,obtainables
    else:
        return output

def parse_waveset(file: str, data: dict[str, Any], abslink: str, name: str, desc: str) -> dict[str, Any]:
    global waveset_cache
    if file in waveset_cache:
        util.debug(f"    -> Returning cache for {file}", "wavesets", "OKCYAN")
        return waveset_cache[file]

    output: dict[str,Any] = {
        "waves": {},
        "music": {}, # base waveset music, not the per wave one
        "authors": {
            "npc": data.get("author_npcs", ""),
            "format": data.get("author_format",""),
            "raid": data.get("author_raid","")
        },
        "desc": desc,
        "item_on_win": data.get("complete_item", ""),
        "fakemaxwaves": data.get("fakemaxwaves", ""),
        "character_hired_by": data.get("character_hired_by", DEFAULT_MISSION_CLIENT)
    }

    if output["item_on_win"]:
        COMPLETE_ITEM_MAP[output["item_on_win"]] = {
            "name": util.abslink_to_display(abslink,name),
            "file": f"{abslink}.json"
        }

    wave_idx = 0
    pw_context = { # hi rust port
        "waveset": abslink
    }
    for wave, wave_data in data.items():
        try:
            int(wave)
        except ValueError:
            if wave.startswith("music_"):
                if (modal := util.music_modal(wave_data)):
                    add_music(modal["musictitle"], modal, f"waveset_viewer{util.FILEEND}?w={abslink}")
                    output["music"][wave] = modal
            continue

        if len(wave_data)==0 or sum([int(util.is_float(entry)) for entry in wave_data]) == 0: # second condition checks for npc amount
            continue
        wave_idx += 1
        output["waves"][wave_idx], obtainables = parse_wave(wave_idx, wave_data, bool(data.get("auto_wave_cash",False)), pw_context, return_obtainables=True)
        if not (abslink.startswith("zr_bossrush") or abslink.startswith("zr_summercamp")): # TODO does bossrush give items for bosses?
            for obt in obtainables:
                if obt["item"] not in COMPLETE_ITEM_MAP:
                    COMPLETE_ITEM_MAP[obt["item"]] = {
                        "name": f"{util.abslink_to_display(abslink,name)}|{obt["npc_name"]}",
                        "file": f"{abslink}&wv={wave_idx}",
                        "context": {
                            "match": abslink+obt["npc_name"],
                            "wave_idx": wave_idx
                        }
                    }
                else:
                    item_context = COMPLETE_ITEM_MAP[obt["item"]]["context"] # may error if prior item is given for completing a waveset instead of beating a boss
                    if item_context["match"]==(abslink+obt["npc_name"]) and item_context["wave_idx"] < wave_idx:
                        COMPLETE_ITEM_MAP[obt["item"]] = {
                            "name": f"{util.abslink_to_display(abslink,name)}|{obt["npc_name"]}",
                            "file": f"{abslink}&wv={wave_idx}",
                            "context": {
                                "match": abslink+obt["npc_name"],
                                "wave_idx": wave_idx
                            }
                        }
                    else:
                        util.log(f"Duplicate {obt["item"]} in w:{abslink}|wv:{wave_idx}|npc:{obt["npc_name"]}", "WARNING")

    waveset_cache[file] = output
    return output


# Core ================================
def parse_waveset_list_cfg(filename: str, html_mapsets: str, html_otherset: dict[str, str], filename_md: str | None = None) -> tuple[str, dict[str, str]]:
    if (filename not in util.WAVESETS_FILESCOPE) and len(util.WAVESETS_FILESCOPE)>0:
        util.log(f"{filename} not in FILESCOPE", "OKBLUE")
        return html_mapsets, html_otherset
    WAVESETLIST_RAW = util.read(f"./TF2-Zombie-Riot/addons/sourcemod/configs/zombie_riot/{filename}")
    WAVESETLIST_DATA: dict[str,Any] = vdf.loads(WAVESETLIST_RAW) # type:ignore[w]
    WAVESETLIST_TYPE = list(WAVESETLIST_DATA.keys())[0]

    if (WAVESETLIST_TYPE not in util.WAVESETS_TYPESCOPE) or "maps/zr_holdout.cfg" == filename or (filename.endswith("_.cfg") and filename != "maps/vsh_.cfg"): # Unsupported waveset cfg (Bunker, etc.)
        util.log(f"Unsupported waveset cfg {filename}!","WARNING")
        return html_mapsets, html_otherset

    if filename == "challenges/freeplay/vote.cfg":
        WAVESETLIST_TYPE = "Freeplay"

    util.log(f"Parsing waveset list cfg: {filename}")

    """
    maps/zr_bunker_old_fish.cfg - currently disabled in zr? and has missing files
    maps/zr_beastrooms.cfg - empty
    maps/zr_holdout.cfg - scrapped

    maps/zr_construction.cfg - const1
    maps/zr_const2_headquarters.cfg - const2 (codename dungeon)

    maps/zr_bettingwars.cfg - betting: delay defines budget/describes how powerful the NPCs are

    maps/zr_integratedstrategies.cfg - rogue1
    maps/zr_deepforest.cfg - rogue2
    maps/zr_rift_between_fates.cfg - rogue3
    """

    if WAVESETLIST_TYPE in ["Setup", "Custom"]:
        html_waveset, html_mapsets = parse_common(WAVESETLIST_DATA, filename, html_mapsets)
    elif WAVESETLIST_TYPE == "Betting":
        html_waveset, html_mapsets = parse_betting(filename, WAVESETLIST_RAW, html_mapsets)
    elif WAVESETLIST_TYPE == "Freeplay":
        html_waveset = parse_freeplay(WAVESETLIST_DATA, filename)
    else:
        if WAVESETLIST_TYPE not in html_otherset:
            html_otherset[WAVESETLIST_TYPE] = ""
        if WAVESETLIST_TYPE == "Rogue":
            html_waveset, html_otherset[WAVESETLIST_TYPE] = parse_rogue(filename, WAVESETLIST_DATA, html_otherset[WAVESETLIST_TYPE])
        elif WAVESETLIST_TYPE == "Construction":
            html_waveset, html_otherset[WAVESETLIST_TYPE] = parse_const(filename, WAVESETLIST_DATA, html_otherset[WAVESETLIST_TYPE])
        else:
            util.log(f"UNSUPPORTED WAVESETLIST_TYPE: {WAVESETLIST_TYPE}", "FAIL")
            exit()

    if not filename_md:
        if "maps" in filename:
            filename_md = f"gh-pages/{filename.split("/")[-1].replace(".cfg","")}.html"
        else:
            raise NotImplementedError("UNTESTED")
    name = filename_md.split("/")[-1].replace(".html","")
    if "maps" not in filename:
        name=name.title()
    util.write(filename_md, util.fill_template(html_waveset,{"wavesetlistname":name}))
    return html_mapsets, html_otherset

# Parsing code for each waveset type ================================
### Common ###
def parse_common(cfg: dict[str, Any], filename: str, html_mapsets: str):
    map_mode = "maps" in filename # Is map specific config?
    waveset_list: dict[str,Any] = cfg[list(cfg.keys())[0]] # data of cfg file
    [(waveset_list := waveset_list["Setup"]) for _ in range(2) if "Setup" in waveset_list] # map-specific configs start with custom instead of setup, requiring an extra step to get to waveset/wave data

    wavesetlist_html = ""
    wavesets_json: dict[str,dict[str,Any]] = {}

    if "Waves" in waveset_list: # list of wavesets
        wavesets = waveset_list["Waves"]
        # Outline
        wavesetlist_html += "<ul>"
        for waveset_name in wavesets:
            wavesetlist_html += f'<li><a href="waveset_viewer{util.FILEEND}?w={util.absolute_link(filename,waveset_name)}">{waveset_name}</a></li>'
        wavesetlist_html += "</ul>"
        if map_mode:
            n = filename.split("/")[-1].replace(".cfg","")
            html_mapsets += f"<li><a href=\"{n}{util.FILEEND}\">{n}</a></li>"

        # Modifier outline
        if "Modifiers" in waveset_list:
            wavesetlist_html += "<h2>Modifiers</h2>"
            for modifier in waveset_list["Modifiers"]:
                data = waveset_list["Modifiers"][modifier]
                desc = util.get_key(data["desc"]).replace("\\n","\n")
                # no idea what the levels here mean
                lvl = round(float(data["level"])*1000) # waves.sp line 1018: vote.Level = RoundFloat(kv.GetFloat("level", 1.0) * 1000.0);
                context = {
                    "name": modifier,
                    "data_modifier": f"<div>Level: {lvl}</div>{util.divfornewline(desc)}"
                }
                wavesetlist_html += util.fill_template(util.read("templates/waveset/modifier_preview.html"), context)

        # Data
        for waveset_name in wavesets:
            waveset_file = wavesets[waveset_name]["file"]
            util.log(f"    {waveset_name}{" "*(35-len(waveset_name))}| {waveset_file}")
            wave_cfg = util.read(f"./TF2-Zombie-Riot/addons/sourcemod/configs/zombie_riot/{waveset_file}.cfg")

            WAVESET_DATA: dict[str,Any] = vdf.loads(unique_enemy_delays(wave_cfg), mapper=vdf.VDFDict)["Waves"]

            if "desc" in wavesets[waveset_name]:
                waveset_desc_key = wavesets[waveset_name]["desc"]
                desc = util.get_key(waveset_desc_key).replace("\\n","  \n")
            else:
                desc = ""
            util.debug(f"Adding waveset {waveset_name} to {filename}","wavesets","OKCYAN")
            mn = parse_waveset(waveset_file, WAVESET_DATA, util.absolute_link(filename,waveset_name), waveset_name, desc)
            mn["name"] = waveset_name
            util.index("Waveset", waveset_name, f"waveset_viewer{util.FILEEND}?w={util.absolute_link(filename,waveset_name)}", desc=mn["desc"])
            wavesets_json[waveset_name] = mn
    else:
        util.log(f"{filename} - No 'Waves' key found!","FAIL")
        raise Exception

    for f_waveset, f_data in wavesets_json.items():
        util.write(f"gh-pages/wavesets/{util.absolute_link(filename,f_waveset)}.json", json.dumps(f_data,indent=2))

    context = { # startcash, wavesetlistdata
        "startcash": waveset_list["cash"],
        "wavesetlistdata": wavesetlist_html,
        ".html": util.FILEEND
    }
    HTML_WAVESET_LIST = util.fill_template(util.read(f"templates/waveset/{"mapset_overview" if map_mode else "waveset_list"}.html"),context)
    return HTML_WAVESET_LIST, html_mapsets


#### ZR: Special Maps ####
def parse_betting(name: str, data_raw: str, html_mapsets:str) -> tuple[str, str]: # zr_bettingwars
    data: dict[str,Any] = vdf.loads(unique_enemy_delays(data_raw), mapper=vdf.VDFDict)
    h_filename:str = name.split("/")[-1].replace(".cfg","")
    src = f"{h_filename}{util.FILEEND}"

    # Generate a table out of data
    output = parse_wave(0, data["Betting"]["Waves"]["Freeplay"], False, {"waveset": src})
    bettingdata = util.freeplay_to_html(output, "Budget")

    util.write(f"gh-pages/wavesets/{h_filename}.json",json.dumps(output)) # NOTE: unused, but will stay here as a resource if anyone needs it
    html_mapsets += f"<li><a href=\"{src}\">{h_filename}</a></li>"

    mm = util.music_modal(data["Betting"]["BetWars"]["music_background"])
    assert mm is not None
    add_music(mm["musictitle"], mm, "zr_bettingwars")
    betting_music = util.musicmodal_to_html(mm)
    desc_md = "Gamble for the winning NPC group. Higher budget means more powerful NPC group. Enemies are randomized." # could put this in bettindata.html but this is used in search indexing aswell
    desc = f'<div style="margin-bottom: 1em;margin-top:1em;">{desc_md}</div>'
    context = {
        "wavesetlist_data": betting_music + desc + bettingdata,
    }
    util.index("Waveset", "Betting Wars", f"{n}{util.FILEEND}", desc=desc_md)
    return util.fill_template(util.read("templates/betting/bettingdata.html"),context), html_mapsets


#### ZR: Rogue ####
def parse_rogue(name: str, data: dict[str, Any], html_mapsets: str) -> tuple[str, str]:
    data=data["Rogue"]
    """
    if(RogueTheme == BlueParadox || RogueTheme == ReilaRift)
	    s_MissionClient = "{black}Izan";
    # Rogue 1 overview
    - Artifacts
    - Curses
    - Floors
        - i. one
            a -> encounter, no enemies. preparsed tooltip
            b -> link to rogue/waveset viewer with floor_encounter.json as data
            c -> encounter, absolutely no info. just text
        - ii. two
            d
            e
            f

    """
    info_html: str = ""
    h_filename: str = name.split("/")[-1].replace(".cfg","")
    src: str = f"{h_filename}{util.FILEEND}"

    info_html += "<h2>Starting artifacts</h2>"
    for artifact in data["Setup"]["Starting"].keys():
        info_html += rogue_item_modal(artifact)

    # All Artifacts
    rogue_num = int(data["Rogue"]["roguestyle"])+1
    info_html += "<h2>Artifacts</h2>"
    for artifact, a_data in data["Rogue"]["Artifacts"].items():
        if a_data.get("hidden","")=="1":
            continue
        info_html += rogue_item_modal(artifact,a_data)
        add_artifact(artifact, a_data, f"Rogue {rogue_num}")

    # Curses
    info_html += "<h2>Curses</h2>"
    for curse in data["Rogue"]["Curses"].keys():
        info_html += rogue_item_modal(curse)

    # Floors
    info_html += "<h2>Floors</h2>"
    for idx, (floor_name, floor_data) in enumerate(data["Rogue"]["Floors"].items()):
        rooms = floor_data["rooms"]
        key_text = f"<div>Only with{"out"*int(floor_data.get("keyinverse","")=="1")} key: {floor_data["key"]}</div>" if "key" in floor_data else ""
        info_html += f"<h3>{idx+1}. {floor_name}</h3>{key_text}<div>{rooms} room{"s"*int(int(rooms)>1)}</div>"

        for entry, val in floor_data.items():
            if "music" in entry:
                modal = util.music_modal(val)
                assert modal is not None
                add_music(modal["musictitle"], modal, src)
                info_html += f"{entry.split("_")[0].title()}: {util.musicmodal_to_html(modal)}"

        info_html += "<ul>"
        for sname, sdata in floor_data["Stages"].items():
            info_html = parse_rogue_stage(info_html,sname,sdata,name,floor_name,rogue_num)
        info_html += "</ul><h4>Final</h4><ul>"
        for sname, sdata in floor_data["Final"].items():
            info_html = parse_rogue_stage(info_html,sname,sdata,name,floor_name,rogue_num)
        info_html += "</ul>"

    # List in rogue.html
    html_link = f"<li><a href=\"{src}\">{h_filename} - Rogue {rogue_num}</a></li>"
    if rogue_num == 1:
        html_mapsets = html_link + html_mapsets
    else:
        html_mapsets += html_link


    context = { # startcash, wavesetlistdata
        "startcash": data["Setup"]["cash"],
        "wavesetlistname": f"Rogue {rogue_num}",
        "wavesetlistdata": info_html,
        "character_hired_by": f"{util.apply_morecolors(DEFAULT_MISSION_CLIENT) if rogue_num == 1 else util.apply_morecolors("{black}Izan")}"
    }
    HTML_WAVESET_LIST = util.fill_template(util.read("templates/rogue/roguedata.html"),context)
    # HTML_WAVESET_LIST -> what will be linked to on the ZR: rogue page
    # html_mapsets ->
    return HTML_WAVESET_LIST, html_mapsets

def rogue_item_modal(name: str, obj: dict[str, str] | str | None = None):
    desc = util.divfornewline(util.apply_morecolors(util.get_key(f"{name} Desc")))
    if isinstance(obj, str): # keyonwin in const
        desc += f"\n<div>{obj}</div>"
    elif obj is None:
        obj = {}
    context = {
        "shopcost": "",
        "dropchance": "",
        "name": util.get_key(name),
        "desc": desc
    }
    if isinstance(obj, dict):
        if "shopcost" in obj: context["shopcost"] = f"△ {obj["shopcost"]}"
        if "dropchance" in obj: context["dropchance"] = f"dropchance {obj["dropchance"]}"
    return util.fill_template(util.read("templates/rogue/rogue_item.html"),context)

def add_artifact(name: str, obj: dict[str,str], a_from: str):
    a_id = util.id_from_str(name) # no need to add desc as a differing factor since "{name} Desc" = desc
    if a_id in ARTIFACTS:
        ARTIFACTS[a_id]["from"] += f", {a_from}"
    else:
        ARTIFACTS[a_id] = obj | {
            "name": util.get_key(name),
            "description": util.get_key(f"{name} Desc"),
            "from": a_from,
            "id": a_id
        }

def parse_rogue_stage(info_html: str, snameraw: str, sdata: dict[str, Any], name: str, floor_name: str, rogue_num: int) -> str:
    sdesc=util.get_key(snameraw + " Desc",empty_on_fail=True,silent=True)
    if len(sdesc)>0:
        sdesc=f"<div>{sdesc}</div>"
    sname=util.get_key(snameraw)
    util.log(f"    {sname}{" "*(35-len(sname))}| {sdata["wave"] if "wave" in sdata else "-"}")
    key_text = f"<div>Only with{"out"*int(sdata.get("keyinverse","")=="1")} key: {sdata["key"]}</div>" if "key" in sdata else ""
    if "wave" in sdata:
        # waveset viewer link
        wave_cfg = util.read(f"./TF2-Zombie-Riot/addons/sourcemod/configs/zombie_riot/{sdata["wave"]}.cfg")
        WAVESET_DATA: dict[str,Any] = vdf.loads(unique_enemy_delays(wave_cfg), mapper=vdf.VDFDict)["Waves"]
        absl = util.absolute_link(name,(floor_name+snameraw).replace("?","_q").replace("!","_x"))
        fullname = f"Rogue {rogue_num} - {floor_name} - {sname}"
        output = parse_waveset(sdata["wave"], WAVESET_DATA, absl, fullname, "")
        output["name"]=fullname
        util.write(f"gh-pages/wavesets/{absl}.json",json.dumps(output,indent=2))
        context = {
            "name": f'<a href="waveset_viewer{util.FILEEND}?w={absl}">{sname}</a>',
            "desc": f'{key_text}\n{sdesc}'
        }
    else:
        # tooltip with info
        context = {
            "name": sname,
            "desc": f'{key_text}\n{sdesc}'
        }

    if len(context["desc"])>1:
        info_html += util.fill_template(util.read("templates/rogue/rogue_encounter.html"),context)
    else:
        info_html += util.fill_template(util.read("templates/rogue/rogue_encounter_nodesc.html"),context)

    return info_html

### ZR: Construction ###
def parse_const(name: str, data: dict[str, Any], html_mapsets: str) -> tuple[str, str]:
    data=data["Construction"]
    if "dungeon" in data["Setup"]: # Const 2
        return parse_const2(name,data,html_mapsets)
    elif "construction" in data["Setup"]: # Const 1
        return parse_const1(name,data,html_mapsets)
    raise NotImplementedError

def parse_const_stage(info_html: str, cfgfile: str, keyonwin: str, attacknum: str, constnum: int) -> str:
    util.log(f"    Attack {attacknum}{" "*(35-len(f"Attack {attacknum}"))}| {cfgfile}")

    key_text = f"<div>Key on win: {keyonwin}</div>" if keyonwin!="" else ""

    # waveset viewer link
    wave_cfg = util.read(f"./TF2-Zombie-Riot/addons/sourcemod/configs/zombie_riot/{cfgfile}.cfg")
    WAVESET_DATA: dict[str,Any] = vdf.loads(unique_enemy_delays(wave_cfg), mapper=vdf.VDFDict)["Waves"]
    absl = util.absolute_link(f"const{constnum}",attacknum+cfgfile)
    fullname = f"Construction {constnum} - Attack {cfgfile.replace("construction/","").replace("construction_rift/","")}" # first part of cfgfile name is attack num itself
    output = parse_waveset(cfgfile, WAVESET_DATA, absl, fullname, "")
    output["name"]=fullname
    util.write(f"gh-pages/wavesets/{absl}.json",json.dumps(output,indent=2))
    context = {
        "name": f'<a href="waveset_viewer{util.FILEEND}?w={absl}">{cfgfile.replace("construction/","").replace("construction_rift/","")}</a>',
        "desc": f'{key_text}'
    }

    info_html += util.fill_template(util.read(f"templates/rogue/rogue_encounter{"_nodesc"*int(len(key_text)==0)}.html"),context)

    return info_html

def parse_random_music(obj: dict[str, Any], src: str):
    """
    "0"
    {
        "file"		"#zombiesurvival/construct/wilderness_1.mp3" [1]
        "time"		"183"
        "download"	"1"
        "name"		"The Wilderness"
        "author"	"Kenneth Young & Mat Clark"

        "interactive" (NOTE show as e.g. 'ByRandom: The Wilderness - Kenneth Young & Mat Clark') [2]
        {
            "#zombiesurvival/construct/wilderness_2.mp3"	"InterMusic_ConstructIntencity"
            "#zombiesurvival/construct/wilderness_3.mp3"	"InterMusic_ConstructBase"
            "#zombiesurvival/construct/wilderness_4.mp3"	"InterMusic_ByRandom"
            "#zombiesurvival/construct/wilderness_5.mp3"	"InterMusic_ConstructRisk"
            "#zombiesurvival/construct/wilderness_6.mp3"	"InterMusic_ByAlone"
        }
    }
    """
    out = ""

    # Base music [1]
    modal = util.music_modal(obj)
    assert modal is not None
    add_music(modal["musictitle"], modal, src)
    out += util.musicmodal_to_html(modal)

    if "interactive" in obj:
        for file, case in obj["interactive"].items():
            objc=obj.copy()
            objc["file"] = file
            modal = util.music_modal(objc)
            assert modal
            out += f'<div style="margin:1em;"><span class="secondary">{case.split("_")[1]}:</span> {util.musicmodal_to_html(modal)}</div>'

    return out


### CONST 1 ###
def parse_const1(name: str, data: dict[str, Any], html_mapsets: str) -> tuple[str, str]:
    """
    # Const1 Structure
    Construction
        Setup
            cash [int] ✓
            Starting [rogue_item_modal arr] ✓
                Pickaxes and a Map => name+desc keys
        Construction
            Artifacts [rogue_item_modal arr] ✓
            Research [parse_const_research arr]
                "Tranquilizer Turret"
                {
                    "key"	"Base Level I"
                    "time"	"40.0"

                    "cost"
                    {
                        "water"	"40"
                        "wizuh"	"10"
                    }
                }
            Attacks ✓ same as rogue
                "0"	// Wave ~1
                {
                    "construction/0_1"	""
                    "construction/0_2"	""
                    "construction/0_3"	""
                }
            FinalAttack ✓ same as rogue
                "construction/ending1_final"	"Expidonsa Tech Chip Install" (possibly the item you get on win?)
            resourcecount	"50"	// Max amount of resources ✓
            Resources [parse_const_resource arr]	// Randomly Spawning Resources ✓
                "npc_material_wood"
                {
                    "distance"	"500.0"	// Min distance away from base
                    "common"	"1"		// How more likely compared to other resources
                    "health"	"3000"	// Base health (gets scaled with players and risk)
                    "defense"	"-100"	// Min damage needed (does not get scaled)
                }
            AttackDrops	// Loot from Attacks (too much to document?) ✗
            RandomMusic ✓
                "0"
                {
                    "file"		"#zombiesurvival/construct/wilderness_1.mp3"
                    "time"		"183"
                    "download"	"1"
                    "name"		"The Wilderness"
                    "author"	"Kenneth Young & Mat Clark"

                    "interactive" (NOTE show as e.g. 'ByRandom: The Wilderness - Kenneth Young & Mat Clark')
                    {
                        "#zombiesurvival/construct/wilderness_2.mp3"	"InterMusic_ConstructIntencity"
                        "#zombiesurvival/construct/wilderness_3.mp3"	"InterMusic_ConstructBase"
                        "#zombiesurvival/construct/wilderness_4.mp3"	"InterMusic_ByRandom"
                        "#zombiesurvival/construct/wilderness_5.mp3"	"InterMusic_ConstructRisk"
                        "#zombiesurvival/construct/wilderness_6.mp3"	"InterMusic_ByAlone"
                    }
                }
    """
    info_html = ""
    h_filename = name.split("/")[-1].replace(".cfg","")
    src = f"{h_filename}{util.FILEEND}"

    # Starting Artifacts
    info_html += "<h2>Starting Artifacts</h2>"
    for artifact in data["Setup"]["Starting"].keys():
        info_html += rogue_item_modal(artifact)

    # All Artifacts
    info_html += "<h2>Artifacts</h2>"
    info_html += "<ul>"
    for artifact, a_data in data["Construction"]["Artifacts"].items():
        if a_data.get("hidden","")=="1":
            continue
        info_html += rogue_item_modal(artifact,a_data)
        add_artifact(artifact, a_data, "Construction 1")
    info_html += "</ul>"

    # All Research
    info_html += "<h2>Research</h2>"
    info_html += "<ul>"
    for research, r_data in data["Construction"]["Research"].items():
        if r_data.get("hidden", "")=="1":
            continue
        info_html += parse_const_research(research,r_data)
    info_html += "</ul>"

    # All Resources
    info_html += f"<h2>Resources</h2><div>Max resources: {data["Construction"]["resourcecount"]}"
    info_html += "<ul>"
    for resource in data["Construction"]["Resources"]:
        info_html += parse_const_resource(resource,data["Construction"]["Resources"][resource])
    info_html += "</ul>"

    # Random music
    info_html += "<h2>Music</h2><div>Different cases have different parts of a song.</div>"
    info_html += "<ul>"
    for music in data["Construction"]["RandomMusic"]:
        info_html += parse_random_music(data["Construction"]["RandomMusic"][music], src)
    info_html += "</ul>"

    # Attacks
    info_html += "<h2>Attacks</h2>"
    attacknum = "?"
    for attacknum, waves in data["Construction"]["Attacks"].items():
        info_html += f"<h3>Attack {attacknum}</h3>"

        info_html += "<ul>"
        for file,keyonwin in waves.items():
            info_html = parse_const_stage(info_html,file,keyonwin,attacknum,1)
        info_html += "</ul>"

    info_html += "<h2>Final Attack</h2>"
    info_html += "<ul>"
    for file, keyonwin in data["Construction"]["FinalAttack"].items():
        info_html = parse_const_stage(info_html, file, keyonwin, attacknum, 1)
    info_html += "</ul>"

    # List in construction.html
    html_link = f"<li><a href=\"{src}\">{h_filename} - Construction 1</a></li>"
    if "Construction 2" not in html_mapsets:
        html_mapsets += html_link
    else:
        html_mapsets = html_link + html_mapsets


    context = { # startcash, wavesetlistdata
        "startcash": data["Setup"]["cash"],
        "wavesetlistname": "Construction 1",
        "wavesetlistdata": info_html,
        "character_hired_by": util.apply_morecolors(DEFAULT_MISSION_CLIENT)
    }
    HTML_WAVESET_LIST = util.fill_template(util.read("templates/rogue/roguedata.html"),context)
    # HTML_WAVESET_LIST -> what will be linked to on the ZR: const page
    # html_mapsets -> link list
    return HTML_WAVESET_LIST, html_mapsets

def parse_const_research(name: str, obj: dict[str, Any]):
    key_text = f"<div>Required research: {obj["key"]}</div>" if "key" in obj else ""
    fulldesc = key_text + util.get_key(f"{name} Desc")

    cost_text = ""
    for item,amt in obj["cost"].items():
        cost_text += f"<div>{amt} {util.html_img(modules.shared.get_npc_icon(f"material_{item}"))} {item.title()}</div>"
    context = {
        "cost": cost_text,
        "name": util.get_key(name),
        "desc": util.divfornewline(util.apply_morecolors(fulldesc))
    }
    return util.fill_template(util.read("templates/const/const_item.html"),context)

def parse_const_resource(name: str, obj: dict[str, str]):
    """
    "npc_material_wood"
    {
        "distance"	"500.0"	// Min distance away from base
        "common"	"1"		// How more likely compared to other resources
        "health"	"3000"	// Base health (gets scaled with players and risk)
        "defense"	"-100"	// Min damage needed (does not get scaled)
    }
    """
    # materials have no description, npc data only used for icons
    npcinfo = NPCS_BY_FILENAME[name]
    context = {
        "name": util.html_img(modules.shared.get_npc_icon(npcinfo.icon)) + util.get_key(npcinfo.name),
        "cost": "",
        "desc": f"""<div>Min. distance away from base: {obj["distance"]}hu</div>
                <div>Appearance rate: {obj["common"]}</div>
                <div>Health: {obj["health"]}HP <sup>(scaled)</sup></div>
                <div>Min. damage required: {obj["defense"]}HP <sup>(not scaled)</sup></div>
                """
    }
    return util.fill_template(util.read("templates/const/const_item.html"),context)


### CONST 2 ###
def parse_const2(name: str, data: dict[str, Any], html_mapsets: str) -> tuple[str, str]:
    """
    # Const 2 Structure
    not fully supported yet
    Construction
        Setup
            cash ✓
            Starting [rogue_item_modal arr] ✓
                level                item on win
                "Dungeon Level 3"	"Foreign Expidonsan Chip"
        Dungeon
            music_setup
            Artifacts (same as rogue) ✓
            Raids (same as rogue) ✓
                "4"
                {
                    "dungeon/final_expidonsa"	""
                    "dungeon/final_space"		"Expidonsa Space Beacon"
                }
            Bases
                "Normal Base 1"
                {
                    "common"		"4"				// How common is this room
                    "victory"		"2"				// How many loot upon winning
                    "wavechance"	"0.5"			// Chance of gaining a loot after passing a wave
                    "waveamount"	"1"				// Max loot rolls per wave pass
                    "lootscale"		"0.0"			// Battle wave scaling increase per loot obtained
                    "spawn"			"enemy_base_main"	// Player spawn
                    "cooldown"		"0.0"		// Room cooldown from appearing in vote
                    "minwave"		"0"			// Min wave scaling to appear in vote
                    "maxwave"		"999"		// Max wave scaling to appear in vote
                    "minattack"		"0"			// Min raid attacks to appear in vote
                    "maxattack"		"0"			// Max raid attacks to appear in vote
                    "key"			""			// Required artifact/function call
                    "func_start"	""

                    "Fights"
                    {
                        // Rated by wave number scaling
                        "dungeon/base_1_1"	"10"
                    }
                    "Loots"
                    {
                        // Rated by how common
                        "Wooden Crate"			"120"
                        "Jalan Crate"			"19"
                        "Wizuh Crate"			"19"
                        "Ossunia Crate"			"19"
                        "Sealed Jalan Crate"	"1"
                        "Sealed Wizuh Crate"	"1"
                        "Sealed Ossunia Crate"	"1"
                    }
                }
            Rooms (dungeon rooms?)
                "Common Dungeon 1"
                {
                    "common"		"4"
                    "victory"		"2"
                    "wavechance"	"1.0"
                    "waveamount"	"2"
                    "lootscale"		"0.31"
                    "spawn"			"dungeon_1_start"

                    "Fights"
                    {
                        "dungeon/spawners/difficulty_1/fight_1/dungeon_1_1"	"15"
                        "dungeon/spawners/difficulty_3/fight_1/dungeon_1_1"	"30"
                    }
                    "Loots"
                    {
                        "Wooden Crate"			"120"
                        "Jalan Crate"			"19"
                        "Wizuh Crate"			"19"
                        "Ossunia Crate"			"19"
                        "Sealed Jalan Crate"	"1"
                        "Sealed Wizuh Crate"	"1"
                        "Sealed Ossunia Crate"	"1"
                    }
                }
                "Shop"
                {
                    "common"		"2"
                    "spawn"			"dungeon_3_start"
                    "cooldown"		"300.0"
                    "key"			""
                    "func_start"	"Dungeon_Encounter_Shop"
                }
            Loots
                "Wooden Pack"
                {
                    "count"	"1"	// Items gained
                    "bonus"	"0.0"	// Chance for a bonus item
                    "color"	"255 255 255 255"	// Entity color

                    "Items"
                    {
                        // Rated by how common
                        "Dungeon_Crate_Ammo"	"1"
                        "Dungeon_Crate_Wood"	"3"
                    }
                }
            RandomMusic w/o interactive ✓
    """
    info_html = ""
    h_filename = name.split("/")[-1].replace(".cfg","")
    src = f"{h_filename}{util.FILEEND}"

    # Starting Artifacts
    info_html += "<h2>Starting Artifacts</h2>"
    for artifact,keyonwin in data["Setup"]["Starting"].items():
        info_html += rogue_item_modal(artifact,keyonwin)

    # All Artifacts
    info_html += "<h2>Artifacts</h2>"
    info_html += "<ul>"
    for artifact, a_data in data["Dungeon"]["Artifacts"].items():
        if a_data.get("hidden", "")=="1":
            continue
        info_html += rogue_item_modal(artifact,a_data)
        add_artifact(artifact, a_data, "Construction 2")
    info_html += "</ul>"

    # Random music
    info_html += "<h2>Music</h2>"
    info_html += "<ul>"
    # Setup Music
    modal = util.music_modal(data["Dungeon"]["music_setup"])
    assert modal is not None
    add_music(modal["musictitle"], modal, src)
    info_html += f"Setup: {util.musicmodal_to_html(modal)}"
    for music in data["Dungeon"]["RandomMusic"]:
        info_html += parse_random_music(data["Dungeon"]["RandomMusic"][music], src)
    info_html += "</ul>"

    # Raids
    info_html += "<h2>Raids</h2>"
    for attacknum, waves in data["Dungeon"]["Raids"].items():
        try:
            int(attacknum)
        except ValueError:
            continue

        info_html += f"<h3>Attack {attacknum}</h3>"

        info_html += "<ul>"
        for file,keyonwin in waves.items():
            info_html = parse_const_stage(info_html,file,keyonwin,attacknum,2)
        info_html += "</ul>"

    # List in construction.html
    html_link = f"<li><a href=\"{src}\">{h_filename} - Construction 2</a></li>"
    if "Construction 1" in html_mapsets: # Ordering
        html_mapsets += html_link
    else:
        html_mapsets = html_link + html_mapsets

    context = {
        "startcash": data["Setup"]["cash"],
        "wavesetlistname": "Construction 2",
        "wavesetlistdata": info_html,
        "character_hired_by": util.apply_morecolors("{white}Bob the First") # Hardcoding :D
    }
    HTML_WAVESET_LIST = util.fill_template(util.read("templates/rogue/roguedata.html"),context)

    return HTML_WAVESET_LIST,html_mapsets

### Freeplay ###
def parse_freeplay(cfg: dict[str, Any], filename: str):
    # written in such a way that more freeplay configs can be added. there probably won't be, but hardcoding this isn't the way either.
    waveset_list: dict[str,Any] = cfg[list(cfg.keys())[0]] # data of cfg file
    wavesetlist_html = ""
    wavesets_json: dict[str,dict[str,Any]] = {}

    if "Waves" in waveset_list: # list of wavesets
        wavesets = waveset_list["Waves"]
        # Outline
        wavesetlist_html += "<ul>"
        for waveset_name in wavesets:
            wavesetlist_html += f'<li><a href="{util.absolute_link("freeplay", waveset_name)}{util.FILEEND}">{waveset_name}</a></li>'
        wavesetlist_html += "</ul>"

        # Modifier outline
        if "Modifiers" in waveset_list:
            wavesetlist_html += "<h2>Modifiers</h2>"
            for modifier in waveset_list["Modifiers"]:
                data = waveset_list["Modifiers"][modifier]
                desc = util.get_key(data["desc"]).replace("\\n","\n")
                # no idea what the levels here mean
                lvl = round(float(data["level"])*1000) # waves.sp: vote.Level = RoundFloat(kv.GetFloat("level", 1.0) * 1000.0);
                context = {
                    "name": modifier,
                    "data_modifier": f"<div>Level: {lvl}</div>{util.divfornewline(desc)}"
                }
                wavesetlist_html += util.fill_template(util.read("templates/waveset/modifier_preview.html"), context)

        # Data
        for waveset_name in wavesets:
            waveset_file = wavesets[waveset_name]["file"]
            util.log(f"    {waveset_name}{" "*(35-len(waveset_name))}| {waveset_file}")
            wave_cfg = util.read(f"./TF2-Zombie-Riot/addons/sourcemod/configs/zombie_riot/{waveset_file}.cfg")

            WAVESET_DATA: dict[str,Any] = vdf.loads(unique_enemy_delays(wave_cfg), mapper=vdf.VDFDict)["Waves"]

            if "desc" in wavesets[waveset_name]:
                waveset_desc_key = wavesets[waveset_name]["desc"]
                desc = util.get_key(waveset_desc_key).replace("\\n","  \n")
            else:
                desc = ""
            util.debug(f"[freeplay] Adding waveset {waveset_name} to {filename}","wavesets","OKCYAN")
            abslink = util.absolute_link(filename,waveset_name)
            mn = parse_waveset(waveset_file, WAVESET_DATA, abslink, waveset_name, desc)
            mn["name"] = waveset_name
            util.index("Waveset", waveset_name, f"{util.absolute_link("freeplay", waveset_name)}{util.FILEEND}", desc=mn["desc"])
            pw_context = { # hi rust port
                "waveset": abslink
            }
            mn["freeplay"] = parse_wave(0, WAVESET_DATA["Freeplay"], False, pw_context)
            wavesets_json[waveset_name] = mn
    else:
        util.log(f"[freeplay] {filename} - No 'Waves' key found!","FAIL")
        raise Exception

    for f_waveset, f_data in wavesets_json.items():
        absl = util.absolute_link("freeplay",f_waveset)
        util.write(f"gh-pages/wavesets/{absl}.json", json.dumps(f_data,indent=2))

        context = {
            "wavesetlist_name": f_waveset,
            "wavesetlist_info": util.waveset_json_info_to_html(f_data),
            "embed_wavenum": str(len(f_data["waves"])),
            "waveset_embed": f'<iframe src="waveset_viewer{util.FILEEND}?w={absl}&embed=1" id="waveset_embed"></iframe>',
            "wavesetlist_data": util.freeplay_to_html(f_data["freeplay"], "Danger Level"),
            ".html": util.FILEEND
        }
        util.write(f"gh-pages/{absl}.html", util.fill_template(util.read("templates/freeplay/freeplaydata.html"), context))

    context = { # startcash, wavesetlistdata
        "startcash": waveset_list["cash"],
        "wavesetlistdata": wavesetlist_html,
        ".html": util.FILEEND
    }
    HTML_WAVESET_LIST = util.fill_template(util.read(f"templates/waveset/waveset_list.html"),context)
    return HTML_WAVESET_LIST
########

PATH_NPC = "./TF2-Zombie-Riot/addons/sourcemod/scripting/zombie_riot/npc/"

util.log("Fetching base data...")
NPCS_BY_FILENAME, NPCS_BY_CATEGORY = parse_all_npcs()
DEFAULT_CASH_BY_WAVE = parse_default_cash()
DEFAULT_MISSION_CLIENT = parse_default_mission_client()
MUSIC_BY_TITLE = {}
ARTIFACTS = {}
COMPLETE_ITEM_MAP = {}

cfg_files = {
    "classic.cfg": "gh-pages/survival.html",
    "fastmode.cfg": "gh-pages/raidrush.html",
    "challenges/freeplay/vote.cfg": "gh-pages/freeplay.html",
}
for file in sorted(os.listdir("./TF2-Zombie-Riot/addons/sourcemod/configs/zombie_riot/maps/")):
    if ".cfg" in file:
        cfg_files[f"maps/{file}"] = None

html_specialmaps = ""
html_otherset = {}
for f,n in cfg_files.items():
    html_specialmaps, html_otherset = parse_waveset_list_cfg(f, html_specialmaps, html_otherset, filename_md=n)

util.write("gh-pages/data/npcs_by_category.json", json.dumps(NPCS_BY_CATEGORY,indent=2))
util.write("gh-pages/data/music_by_title.json", json.dumps(MUSIC_BY_TITLE,indent=2))
for artifact in list(ARTIFACTS.values()):
    util.index("Artifact", artifact["name"], f"artifacts{util.FILEEND}?id={artifact["id"]}", desc=util.remove_morecolors(artifact["description"]))
util.write("gh-pages/data/artifacts.json", json.dumps(list(ARTIFACTS.values()),indent=2))
util.write("gh-pages/data/complete_item_map.json", json.dumps(COMPLETE_ITEM_MAP,indent=2))

# Get current commit SHA for TF2-Zombie-Riot
COMMIT_SHA = check_output(["git", "rev-parse", "HEAD"], cwd="TF2-Zombie-Riot").strip().decode("utf-8")
COMMIT_SHA_SHORT = check_output(["git", "rev-parse", "--short", "HEAD"], cwd="TF2-Zombie-Riot").strip().decode("utf-8")

context = {
    "wavesetlistdata": html_specialmaps, # list of mapset_overview templates
    "wavesetlistname": "Special Maps"
}
util.write("gh-pages/special.html", util.fill_template(util.read("templates/waveset/mapset_list.html"), context))

for name, html in html_otherset.items():
    context = {
        "wavesetlistdata": html,
        "wavesetlistname": name
    }
    util.write(f"gh-pages/{name.lower()}.html", util.fill_template(util.read("templates/waveset/mapset_list.html"),context))

context = {
    # should be moved into a separate file at some point..
    "parse_run": f"Code parsed at {datetime.now().strftime('%H:%M:%S %d.%m.%Y')} H:M:S D.M.Y {time.tzname[time.daylight]}</sub><br><sub>Source repository commit <a href=\"https://github.com/artvin01/TF2-Zombie-Riot/commit/{COMMIT_SHA}\">artvin01/TF2-Zombie-Riot@{COMMIT_SHA_SHORT}</a><br>",
    ".html": util.FILEEND # remove .html ending in links if parsing in CI
}
util.write("gh-pages/index.html", util.fill_template(util.read("templates/index.html"),context))
