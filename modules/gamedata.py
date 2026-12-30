import requests
import vdf
from typing import Any

# https://github.com/dixon2004/python-tf2-utilities/
def fetch_game_file(file: str) -> dict[Any,Any]:
    response = requests.get(f'https://raw.githubusercontent.com/SteamDatabase/GameTracking-TF2/master/{file}', timeout=10)
    if response.status_code == 200:
        return vdf.loads(response.text.replace('\x00', ''))
    else:
        raise Exception(f"Failed to get {file}.")
items_game=fetch_game_file("tf/scripts/items/items_game.txt")["items_game"]
strings_english=fetch_game_file("tf/resource/tf_english.txt")["lang"]["Tokens"]

modelmapping: dict[str,str] = {}
for key, data in items_game["items"].items():
    if (model_player:=data.get("model_player")):
        if (item_class:=data.get("item_class")): modelmapping[item_class] = model_player
        if (item_type_name:=data.get("item_type_name")): modelmapping[item_type_name.strip("#").lower()] = model_player # Three-Rune Sword fix because it is named tf_weapon_bat instead of tf_weapon_sword in items_game.txt:items
    if (prefab:=data.get("prefab")) and prefab != "valve":
        prefab_data = items_game["prefabs"][prefab.split(" ")[-1]]
        if (model_player:=prefab_data.get("model_player")):
            modelmapping[data["name"].lower()] = model_player
    if (model_player_per_class:=data.get("model_player_per_class")):
        if (item_class:=data.get("item_class")): modelmapping[item_class] = model_player_per_class[list(model_player_per_class.keys())[0]]


for key, data in items_game["prefabs"].items():
    if (model_player:=data.get("model_player")) and (item_class:=data.get("item_class")):
        modelmapping[item_class] = model_player
