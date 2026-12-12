# Discord component embed generation based on data available through items.json
# https://docs.discord.com/developers/link-previews/component-embeds
# This is written as a separate module to weapon.py to keep the code clean.

import util
import json


ITEMS = json.loads(util.read("gh-pages/data/items.json"))
ITEM_LIST = [] # Flat item list

# see file://./../docs/static/js/items.js impl
def item_block(block_item_list, parent_data):
    # str, dict
    for category, data in parent_data.items():
        if category[0].isupper():
            block_item_list = item_block(block_item_list, data)
        
        if category == "$items":
            for item in data:
                if "subweapons" in item: # Trophies have no subweapons key
                    if "items" in item["subweapons"]:
                        block_item_list.extend(_swexplore(item["subweapons"]["items"], item["wid"]+">", []))
                    del item["subweapons"]
                item["embed_path"] = item["wid"]
                block_item_list.append(item)
    
    return block_item_list

def _swexplore(item_data, swpath, sw_flat): # flattens subweapon list
    for idx, subwep in enumerate(item_data):
        new_path = swpath + "abcd"[idx]
        if "items" in subwep["subweapons"]:
            sw_flat = _swexplore(subwep["subweapons"]["items"], new_path, sw_flat)
        del subwep["subweapons"]
        subwep["embed_path"] = new_path
        sw_flat.append(subwep)
    return sw_flat

ITEM_LIST = item_block([], ITEMS)
del ITEMS

for item in ITEM_LIST:
    pass
    filename = item["embed_path"] + ".html"
    item_url = f"{util.HOSTNAME}items{util.FILEEND}"
    embed_parts = item["embed_path"].split(">")
    item_url += f"?wid={embed_parts[0]}"
    if len(embed_parts)>1:
        item_url += f"&swid={embed_parts[1]}"
    component = {
      "component": {
        "type": 17,
        #"spoiler": False,
        "accent_color": 16054761, # F4F9E9, website accent color
        "components": [
          {
            "type": 9,
            "components": [
              {
                "type": 10,
                "content": f"# {item["name"]}\n{item["description"]}"
              }
            ],
            "accessory": {
              "type": 2,
              "style": 5,
              "url": item_url,
              "label": "Open"
            }
          }
        ]
      }
    }
    context = {
        "WEAPON_NAME": item["name"],
        "METADATA": json.dumps(component),
        "SRCURL": item_url,
    }
    util.write(f"gh-pages/embed/{filename}", util.fill_template(util.read("templates/embed/item.html"), context))    