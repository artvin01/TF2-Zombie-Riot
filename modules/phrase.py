import util
import vdf
from requests.structures import CaseInsensitiveDict

if "decompile" not in util.DEBUG:
    PHRASES = util.load_yaml("./config/phrases.yml")
    util.log("Parsing phrases...")
    for p in PHRASES:
        util.log(f"> {p}")
        raw_phrase = util.read(f"./TF2-Zombie-Riot/addons/sourcemod/translations/{p}")
        util.PHRASES.append(CaseInsensitiveDict(vdf.loads(raw_phrase)["Phrases"]))
        util.RAW_PHRASE[p] = raw_phrase.splitlines()
else:
    util.log("DEBUG=decompile; Skipping phrase parsing!")
