# Discord component embed generation for items on the wiki
# https://docs.discord.com/developers/link-previews/component-embeds
# This is written as a separate module to keep the code clean.

import util
import json
import re


EMBED_HEADER = "✧ TF2 Zombie Riot Wiki"

ITEMS = json.loads(util.read("gh-pages/data/items.json"))
ITEM_LIST = [] # Flat item list

# see file://./../docs/static/js/items.js impl
def modwep_item_block(block_item_list, parent_data):
    # str, dict
    for category, data in parent_data.items():
        if category[0].isupper():
            block_item_list = modwep_item_block(block_item_list, data)
        
        if category == "$items":
            for item in data:
                if "subweapons" in item: # Trophies have no subweapons key
                    if "items" in item["subweapons"]:
                        block_item_list.extend(modwep_swexplore(item["subweapons"]["items"], item["wid"]+"+", [], int(item["rawcost"]), item["type"]=="weaponkit"))
                    del item["subweapons"]
                item["embed_path"] = item["wid"]
                block_item_list.append(item)
    
    return block_item_list

def modwep_swexplore(item_data, swpath, sw_flat, cumulative_cost, iskit): # flattens subweapon list
    for idx, subwep in enumerate(item_data):
        new_path = swpath + "abcd"[idx]
        new_cumulative_cost = cumulative_cost + int(subwep["rawcost"])
        if "items" in subwep["subweapons"]:
            sw_flat = modwep_swexplore(subwep["subweapons"]["items"], new_path, sw_flat, new_cumulative_cost, iskit)
        del subwep["subweapons"]
        subwep["embed_path"] = new_path
        subwep["cost_total"] = cumulative_cost # will be shown as: Additional enhancement path cost: 
        if iskit: subwep["type"] += "_sub"
        sw_flat.append(subwep)
    return sw_flat

ITEM_LIST = modwep_item_block([], ITEMS)
del ITEMS

# TODO move into cfg
typemap = {
    "weapon": "Weapon",
    "weaponkit": "Weapon Kit",
    "weapon_sub": "Weapon Kit Item",
    "weaponpap": "Weapon Enhancement",
    "weaponpap_sub": "Weapon Kit Enhancement",
    "upgrade": "Upgrade",
    "perk": "Level Perk",
    "barrack": "Barrack",
    "trophy": "Trophy",
}

util.log("Creating embed links...")

for item in ITEM_LIST:
    filename = item["embed_path"] + ".html"

    embed_parts = item["embed_path"].split("+")
    item_url = f"items{util.FILEEND}?wid={embed_parts[0]}"
    if len(embed_parts)>1:
        item_url += f"&swid={embed_parts[1]}"
    
    # General weapon info
    # TODO add "part of the "..." kit"

    tags = f"\n*{" ".join([f"#{tag}" for tag in item["tags"]])}*"
    if tags=="\n**": tags=""

    author = ""
    if "author" in item and item["author"]:
        author = f"\n*{util.remove_morecolors(item["author"])}*"

    extra_info = ""
    if "lvl" in item and item["lvl"]:
        extra_info += f"Level {item["lvl"]} | "
    if "cost" in item and item["cost"]:
        extra_info += f"{item["cost"]} | "
    if "cost_total" in item:
        extra_info += f"Enhancement Path: ${item["cost_total"]} | "
    if "faction" in item and item["faction"]:
        extra_info += f"Faction: {item["faction"]} | "
    if "archetype" in item and item["archetype"]:
        extra_info += f"Archetype: {item["archetype"]} | "
    extra_info = extra_info.strip(" |")

    desc_md = re.sub(r"\-(?=[A-z])", "- ", item["description"]) # "-Does thing" -> "- Does thing"
    
    item_actions = []
    if item["type"] == "weapon_sub" or item["type"] == "weaponpap_sub":
        item_actions.append(util.embed_url(item_url.split("&")[0], "Weapon Kit"))
    if item["type"] == "weaponpap":
        item_actions.append(util.embed_url(item_url.split("&")[0], "Base Weapon"))
    
    # Trophy obtain info
    trophy_obtain_components = []
    if "to_obtain" in item:
        obtain_parts = item["to_obtain"]["name"].split("|")
        if len(obtain_parts) == 3:
            obtain_str = f"beating {obtain_parts[2]} in the waveset [{obtain_parts[1]}]({util.HOSTNAME}waveset_viewer?w={item["to_obtain"]["file"]}). *[{obtain_parts[0]}]*"
        elif len(obtain_parts) == 2:
            obtain_str = f"beating the waveset [{obtain_parts[1]}]({util.HOSTNAME}waveset_viewer?w={item["to_obtain"]["file"]}). *[{obtain_parts[0]}]*"
        elif len(obtain_parts) == 1:
            obtain_str = f"beating ${item["to_obtain"]["name"]}."
        else: 
            print(item["to_obtain"]["name"])
            raise NotImplementedError("obtain_parts should always be of length 1-3")

        trophy_obtain_components.append({"type": 14})
        trophy_obtain_components.append({
            "type": 10,
            "content": f"Obtained by ||{obtain_str}||"
        })
    
    if ("icon" not in item) or ("icon" in item and not item["icon"]):
        match item["type"]:
            case "trophy":
                icon_path = "static/img/award.png"
            case "barrack":
                icon_path = "static/img/users.png"
            case "perk":
                icon_path = "static/img/arrow-up-circle.png"
            case "upgrade":
                icon_path = "static/img/chevrons-up.png"
            case _:
                icon_path = "static/img/missing_item.png"
    else:
        icon_path = item["icon"]

    component = {
      "component": {
        "type": 17,
        "accent_color": int("CCC8C1",16), # website accent color
        "components": [
          {
            "type": 9,
            "components": [
                {
                    "type": 10,
                    "content": f"-# {EMBED_HEADER} - Items"
                },
                {
                "type": 10,
                "content": f"# [{item["name"]}]({util.HOSTNAME}{item_url}){tags}{author}"
                }
            ],
            "accessory": {
                "type": 11,
                "media": {"url": f"{util.HOSTNAME}{icon_path}"},
            }
          }, 
          {
            "type": 10,
            "content": f"{typemap[item["type"]]}{" | " if extra_info else ""}{extra_info}\n{desc_md}"
          },
          *trophy_obtain_components,
        ]
      }
    }

    if item_actions:
        component["component"]["components"] += [
            {"type": 14}, # divider
            {
                "type": 1,
                "components": [util.embed_url(item_url, "Item")] + item_actions
            }
        ]

    context = {
        "WEAPON_NAME": item["name"],
        "METADATA": json.dumps(component),
        "SRCURL": f"{util.HOSTNAME}{item_url}",
    }
    util.index(typemap[item["type"]], item["name"], item_url, desc=desc_md, icon=icon_path)
    util.write(f"gh-pages/embed/{filename}", util.fill_template(util.read("templates/embed/item.html"), context))    