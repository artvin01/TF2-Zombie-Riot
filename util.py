import hashlib
import os
import datetime
import json
import vtf2img
from collections import defaultdict
from re import compile as re_compile
from ruamel.yaml import YAML
from dotenv import load_dotenv
from functools import lru_cache
type TypeSourceObject = list[list[int] | str | int ]

# https://stackoverflow.com/questions/3768895/how-to-make-a-class-json-serializable
# Allow classes to define __json__ to be JSON serializable
from json import JSONEncoder # noqa: E402
def wrapped_default(self, obj): # type: ignore[all]
    return getattr(obj.__class__, "__json__", wrapped_default.default)(obj) # type: ignore[all]
wrapped_default.default = JSONEncoder().default # type: ignore[all]
JSONEncoder.original_default = JSONEncoder.default # type: ignore[all]
JSONEncoder.default = wrapped_default # type: ignore[all]

# --------------------------- ENV ---------------------------
load_dotenv()

DEBUG = [x.lower() for x in os.environ["DEBUG"].split(",")] if "DEBUG" in os.environ else []
WAVESETS_FILESCOPE = [x.lower() for x in os.environ["FILESCOPE"].split(",")] if "FILESCOPE" in os.environ else []
WAVESETS_TYPESCOPE = [x.title() for x in os.environ["TYPESCOPE"].split(",")] if "TYPESCOPE" in os.environ else ["Setup", "Custom", "Rogue", "Betting", "Construction"]
FILEEND = ".html" if "LOCAL" in os.environ else ""
#assert "HOSTNAME" in os.environ
HOSTNAME = "https://artvin01.github.io/TF2-Zombie-Riot/" if "HOSTNAME" not in os.environ else os.environ["HOSTNAME"] # temp default, this should not be hardcoded here!
assert HOSTNAME.endswith("/")

REPO_URL = "https://github.com/artvin01/TF2-Zombie-Riot"
PROJECT_URL = "https://github.com/artvin01/TF2-Zombie-Riot/tree/wiki_gen"

multithread = False # Experimental, doesn't work in Github Actions!

print("DEBUG",DEBUG)
print("wavesets:FILESCOPE",WAVESETS_FILESCOPE)
print("wavesets:TYPESCOPE",WAVESETS_TYPESCOPE)

# --------------------------- UTILITY ---------------------------

def music_modal(wave_entry_data: str | dict[str,str]) -> dict[str,str|bool] | None:
    """
    Turn config data into music modal data.
    """
    if type(wave_entry_data) is str:
        music_filename = wave_entry_data.replace("#","")
        title = music_filename
        artist = "?"
        try:
            int(wave_entry_data)
            return None # skip if not actual music entry e.g. "music_outro_duration"	"65"
        except ValueError:
            pass
    else:
        wave_entry_data = defaultdict(str,wave_entry_data)

        title = wave_entry_data["file"].replace("#","")
        if wave_entry_data["name"] != "":
            title = wave_entry_data["name"]

        artist = ""
        if wave_entry_data["author"] != "":
            artist = wave_entry_data["author"]

        music_filename = wave_entry_data["file"].replace("#","")

    file = f"https://raw.githubusercontent.com/artvin01/TF2-Zombie-Riot/refs/heads/master/sound/{music_filename}"
    filepath = f"./TF2-Zombie-Riot/sound/{music_filename}"
    file_exists = os.path.isfile(filepath)
    return {
        "type": "music",
        "musicpre": "",
        "musictitle": title,
        "musicartist": artist,
        "filepath": file,
        "filename": music_filename,
        "file_exists": file_exists,
    }

def musicmodal_to_html(modal: dict[str,str]) -> str:
    """
    Turn music modal data into HTML.
    """
    context=modal.copy()
    file_exists = context.pop("file_exists")
    # only display morecolors in frontend. audioplayer.js removes morecolors formatting so it should be fine to leave it in element data components
    context["d_title"] = apply_morecolors(context["musictitle"])
    context["d_artist"] = apply_morecolors(context["musicartist"])
    return fill_template(read(f"templates/music/music_modal{"_missing"*int(not file_exists)}.html"),context)

def cfgtoint(val: str, default: int=0) -> int:
    """
    Turn a config value into an int, returns default on fail.
    ```
    npc_hp = cfgtoint(defaultdict(str, entry_data)["hp"])
    ' ' -> [default]
    '200' -> 200
    ```
    """
    try:
        return int(val)
    except ValueError:
        return default


def cfgtofloat(val: str, default: float=0.0) -> float:
    """
    Turn a config value into an float, returns default on fail.
    ```
    npc_delay = cfgtoint(entry)
    'music_setup' -> [default]
    '1.0' -> 1.0
    ```
    """
    try:
        return float(val)
    except ValueError:
        return default


def id_from_str(string: str, hexdigest: int=2) -> str:
    # https://stackoverflow.com/questions/49808639/generate-a-variable-length-hash
    """
    Generate a length 4 hash given a string.
    """
    return hashlib.shake_256(string.encode("utf-8")).hexdigest(hexdigest)


def html_img(url: str, src: TypeSourceObject = ("?",-1)) -> str:
    """
    -> <img src="{url}"/>
    """
    return f'<img src="{url}"/>'


def vtftoimg(vtf_path: str, png_path: str) -> str:
    """
    Converts `vtf` format to `png` format.
    -> <img src="{url}" alt="{alt}"/>
    """
    if not os.path.isfile((savepath:=f"gh-pages/{png_path}")): # if file already made
        vtf2img.Parser(vtf_path).get_image().save(savepath) 
    return f"./{png_path}"


def normalize_whitespace(string: str) -> str:
    return " ".join(string.split())


def absolute_link(filename: str, waveset: str) -> str:
    """
    Generates a name for a filename+waveset.
    absolute_link("…/classic.cfg", "Blitzkrieg's Army") -> "classic_blitzkriegsarmy"
    """
    return f"{filename.split("/")[-1].replace(".cfg","")}{"_"*int(waveset!="")}{to_section_link(waveset)}"


def format_num(num: str) -> str:
    """
    "100000000" -> 100.000.000
    "2ß00" -> f"<span style="color:red;">2ß00</span>"
    """
    try:
        return format(int(num), ",").replace(",", ".")
    except ValueError:
        # raise ValueError(f"Invalid input '{num}'!")
        log(f"[format_num] Invalid input '{num}'!", "FAIL")
        return f"<span style=\"color:red;\">{num}</span>"

_section_link_pattern = re_compile(r'\W+')
def to_section_link(string: str) -> str:
    """
    Removes everything outside of A-Z a-z 0-9 _
    "Blitzkrieg's Army" -> "blitzkriegsarmy"
    """
    return _section_link_pattern.sub('', string.lower())


def remove_multiline_comments(code: str, newline:bool=False) -> str:
    """
    Fixes the script interpreting the comment in npc_headcrabzombie.sp as actual data.
    (removes lines from /* to */)
    """
    # NOTE: faster than regex alternatives
    new_str = ""
    reading_comment = False
    for line in code.splitlines():
        if line == "/*":
            reading_comment=True
        if line == "*/":
            reading_comment=False
        if not reading_comment:
            new_str = f"{new_str}{line}"
            if newline:
                new_str = f"{new_str}\n"
    return new_str


def is_float(string: str) -> bool:
    try:
        float(string)
        return True
    except ValueError:
        return False


def as_duration(seconds: int) -> str:
    """
    30s -> "30s"
    60s -> "1m"
    90s -> "1m 30s"
    """
    m, s = divmod(seconds, 60)
    dm = "" if m == 0 else f"{m}m "
    ds = "" if s == 0 else f"{s}s "
    return f'{dm}{ds}'


def fill_template(template: str, context: dict[str,str]) -> str:
    """
    Replaces each context:key with its equivalent context:value in a template.
    For example:
    template = "Hello, name!"
    context = {"name": "Foobar"}
    -> "Hello, Foobar!"
    """
    for k,v in context.items():
        try:
            template=template.replace(k,v)
        except TypeError:
            raise TypeError(f"[fill_template] Wrong key or value type!\nKey: {k} | {type(k)}\nValue: {v} | {type(v)}")
            exit()
    return template

def abslink_to_display(abslink: str, name: str) -> str:
    if abslink.startswith("classic_"):
        return f"ZR: Survival|{name}"
    if abslink.startswith("fastmode_"):
        return f"ZR: Raidrush|{name}"
    if not (abslink.startswith("zr_deepforest") \
            or abslink.startswith("zr_integratedstrategies") \
            or abslink.startswith("zr_rift_between_fates") \
            or abslink.startswith("zr_const")): # const 1&2
        return f"ZR: Special Maps|{name}"
    return name

def dict_path(dict_:dict, path:str):
    """
    Get a value in a dict by path.
    dict_path([dict], "a.b.c") -> ... 
    """
    spl = path.split(".")
    branches=[dict_ for key in spl if (dict_ is not None) and (dict_:=dict_.get(key, None))]
    len_ = 0
    last = next((d for d in reversed(branches) if (d is not None) and (len_:=len_+1)), None) # Last item that is not None
    return None if len_ != len(spl) else last # return None if path is only partially valid

def waveset_json_info_to_html(waveset_data):
    """
    See parse_waveset in waves.js
    """
    waveset_info_container = ""
    wd_template = {
        "authors.npc": "NPCs by: %s",
        "authors.format": "Format by: %s",
        "authors.raid": "Raidboss by: %s",
        "item_on_win": "Item on win: %s",
        "character_hired_by": "Mercenaries hired by %m in lore", # Not usually shown in chat but rather in revive messages
        "desc": "%s"
    }
    for key, entry in wd_template.items():
        if (val:=dict_path(waveset_data, key)) is not None:
            waveset_info_container += f'<div>{entry.replace("%s", val).replace("%m", apply_morecolors(val))}</div>'
    
    for key, entry in waveset_data["music"].items():
        entry["musictitle"] = entry["musictitle"].replace("'","&apos;").replace(" | ","")
        entry["musicartist"] = entry["musicartist"].replace("'","&apos;")
        waveset_info_container += musicmodal_to_html(entry)

    return waveset_info_container

def freeplay_to_html(data, delay_as:str):
    html = f'<table><tr><th class="td_1">{delay_as}</th><th class="td_2">Count</th><th>NPC</th></tr>'
    if delay_as == "Danger Level":
        last_d = None
        last_is_boss = None
        data = sorted(data, key=lambda entry: -1 if "danger_level" not in entry else int(entry["danger_level"]))
        # Make bosses the last in the list of each danger level
        data_new = []
        boss_buf = []
        for entry_ in data:
            if entry_["type"] == "npc":
                d = entry_["danger_level"]
                is_boss = "Boss" in entry_["extra_info"]

                if d != last_d and last_d is not None:
                    data_new.extend(boss_buf)
                    boss_buf = []
                
                if is_boss:
                    boss_buf.append(entry_)
                else:
                    data_new.append(entry_)
                
                last_d = d
            else:
                data_new.append(entry_)
        data_new.extend(boss_buf)
        data = data_new
        last_d = None
    for entry in data:
        if entry["type"] == "info":
            html = f'<div>{entry["text"]}</div>'+html
        if entry["type"] == "npc":
            context = {
                "music": "", # basic words get replaced first such that npc desc is unaffected
                "li": "div",
                "plugin_name": "",
                "flags": "",
                "npc_name": f"{entry["prefix"]} {entry["display_name"]}",
                "npc_icon": html_img(entry["img"]),
                "desc": entry["extra_info"]
            }
            npcdata = fill_template(read("templates/npc/npc_preview.html"),context)
            d = entry["delay"]
            if delay_as == "Danger Level":
                d = entry["danger_level"]
                is_boss = "Boss" in entry["extra_info"]
                if d != last_d and last_d is not None:
                    html += '</table><hr class="hr-decorated"><table>'
                    last_is_boss = None
                if is_boss != last_is_boss and last_is_boss is not None:
                    html += '</table><h3>Bosses</h3><table class="sep">'
                last_d = d
                last_is_boss = is_boss
            html += f'<tr><td class="td_1">{d}</td><td class="td_2">{entry["count"]}</td><td>{npcdata}</td></tr>'
    html += "</table>"
    return html

# --------------------------- LOGGING ---------------------------
bcolors = {
    "HEADER": '\033[95m',
    "OKBLUE": '\033[94m',
    "OKCYAN": '\033[96m',
    "OKGREEN": '\033[92m',
    "WARNING": '\033[93m',
    "FAIL": '\033[91m',
    "ENDC": '\033[0m',
    "BOLD": '\033[1m',
    "UNDERLINE": '\033[4m',
    "FAINT": '\033[2m',
}


"""pcolors = {
    "HEADER": (255,255,255),
    "OKBLUE": (12,109,240),
    "OKCYAN": (12,240,196),
    "OKGREEN": (53,240,12),
    "WARNING": (239,203,12),
    "FAIL": (255,0,0),
    "BOLD": (230,230,230),
    "UNDERLINE": (200,200,200)
}"""


def debug(string:str, category:str, color:str="OKGREEN"):
    """
    Logs on the condition that category is included in the DEBUG envvar.

    Categories: npcs, wavesets, weaponpap, weaponicon
    Colors: HEADER, OKBLUE, OKCYAN, OKGREEN, WARNING, FAIL, BOLD, UNDERLINE, FAINT
    """
    if category in DEBUG:
        log(string,color)


LOGS = ""
def log(message:str, color:str="OKGREEN"):
    """
    Log a message.
    Colors: HEADER, OKBLUE, OKCYAN, OKGREEN, WARNING, FAIL, BOLD, UNDERLINE, FAINT
    """
    global LOGS
    time = f"[{datetime.datetime.now().strftime('%H:%M:%S')}] "
    pre = "[INFO] "
    if color == "WARNING":
        pre="[WARN] "
    elif color == "FAIL":
        pre="[ERR] "
    elif "OK" in color:
        pre="[LOG] "
    print(f"{bcolors["FAINT"]}{time}{bcolors["ENDC"]}{bcolors[color]}{pre}{message}{bcolors["ENDC"]}")

# --------------------------- CORE ---------------------------
@lru_cache
def read(filename:str) -> str:
    """Read ./filename"""
    # NOTE no filecache needed, only files read more than once are templates
    # Windows-specific fix to: https://stackoverflow.com/questions/9233027/unicodedecodeerror-charmap-codec-cant-decode-byte-x-in-position-y-character
    # no idea if applying encoding="utf-8" everywhere changes anything, better be safe
    if os.name == 'nt':
        with open(filename, 'r', encoding="utf-8") as f:
            return f.read()
    else:
        with open(filename, 'r') as f:
            return f.read()

@lru_cache
def readlines(filename:str) -> str:
    """Read ./filename (readlines method)"""
    if os.name == 'nt':
        with open(filename, 'r', encoding="utf-8") as f:
            return "".join(f.readlines())
    else:
        with open(filename, 'r') as f:
            return "".join(f.readlines())


def write(filename:str, val:str):
    """Write val to ./filename"""
    with open(filename, 'w+') as f:
        f.write(val)
    
yaml=YAML(typ='safe')
def load_yaml(filename: str) -> dict[Any] | list[Any]:
    with open(filename, 'r') as file:
        return yaml.load(file)

# --------------------------- PHRASES ---------------------------

RAW_PHRASE: dict[str,str] = {}
PHRASES: list[dict[str,str]] = []

PHRASES_FILES = load_yaml("./config/phrases.yml")

@lru_cache
def get_key(key:str,silent:bool=False,empty_on_fail:bool=False) -> str:
    """
    Find specified key in any loaded phrase file. (phrase.py)
    silent: warn of missing keys
    empty_on_fail: return empty string if key not found, else return key itself 
    """
    silent = silent or "decompile" in DEBUG
    for phrase in PHRASES:
        if key in phrase:
            return phrase[key]["en"]
    if not silent:
        log(f"'{key}' has no english translation!", "WARNING")
    if empty_on_fail:
        return ""
    else:
        return key

# --------------------------- MORECOLORS SUPPORT ---------------------------

MORECOLORS_JSON = json.loads(read("gh-pages/static/data/morecolors.json"))

@lru_cache
def apply_morecolors(string:str):
    """
    Applies CSS MoreColors classes to a given string.
    e.g. {white}foobar -> <span class="mc_white">foobar</span>
    """
    new=f"<span>{normalize_whitespace(string)}</span>"
    for colorname in MORECOLORS_JSON.keys():
        new=new.replace(f"{{{colorname}}}", f'</span><span class="mc_{colorname}">')
    new=new.replace("<span></span>","") # remove empty divs
    return new

@lru_cache
def remove_morecolors(string:str):
    for colorname in MORECOLORS_JSON.keys():
        string = string.replace(f"{{{colorname}}}","")
    return string

@lru_cache
def divfornewline(string:str):
    """
    Separates strings into divs by line.
    NOTE: Doesn't take \\\\n
    """
    return f"<div>{"</div><div>".join(string.splitlines())}</div>"


# --------------------------- EMBEDS ---------------------------
# https://docs.discord.com/developers/link-previews/component-embeds
# Used in: embeds.py, wavesets.py(main page)

def embed_url(url:str, label:str=""):
    """
    Returns a Discord component embed for a button. HOSTNAME is prepended to the url.
    """
    return {
        "type": 2,
        "style": 5,
        "url": f"{HOSTNAME}{url}",
        "label": label
    }

# --------------------------- GLOBAL SEARCH ---------------------------

SEARCH_INDEX = {}
def _save_search_index():
    write("gh-pages/data/search_index.json", json.dumps(SEARCH_INDEX, indent=2))

def index(type_:str, name:str, url:str, content:str|None=None, desc:str="", icon:str|None=None):
    content = content or f"{name}{desc}"
    global SEARCH_INDEX
    SEARCH_INDEX[content.replace(" ","").lower()] = {
        "name": name,
        "url": url,
        "desc": desc,
        "icon": icon,
        "type": type_
    }