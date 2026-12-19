/*
Entry types:
weapon
weaponpap
weaponkit
upgrade
trophy
perk
barrack
*/

let item_data = [];
let hidden_item_list = [];
let item_by_id = {};
let item_by_contents = {};
let isParsing = true;
let highestPrice = 0;
let allowSliderUpdates = false;
let priceRange = [0, Infinity];
let activeTags = [];
let showHiddenItems = false;
let weaponArchetypes = [];
let weaponArchetypeFilter = "";
let weaponFactions = [];
let weaponFactionFilter = "";
const ATTRIBUTE_TYPES = ["positive", "negative", "neutral"] // order important

// Mobile UI
// usage: mobile_state.matches
let mobile_state = window.matchMedia("(max-width: 700px)"); // bit smaller than the css compact mode cause it is assumed that the device isn't quite in portrait mode yet
let last_switch_state = mobile_state;

async function update_mobile_state() {
    if (mobile_state.matches !== last_switch_state) {
        last_switch_state = mobile_state.matches;
        console.log("[update_mobile_state] Switching UI state!");
        update_items();
    }
}
window.onresize = update_mobile_state;

async function parse_items(goto = true) {
    async function item_block(parent_element,parent_data) {
        let hide_parent_block = true;
        for (const [category, data] of Object.entries(parent_data)) {
            if (isUppercase(category)) { // nest
                block = document.createElement("div");
                block.classList.add("block");
                block.innerHTML = `<h1>${category}</h1>`
                let new_block = parent_element.appendChild(block)
                hide = await item_block(new_block, data);
                if (hide) {
                    new_block.classList.add("hidden");
                } else {
                    hide_parent_block = false;
                }
            }

            if (category==="$items") {
                hide = await parse_item_list(parent_element, data);
                if (hide) {
                    parent_element.classList.add("hidden");
                } else {
                    hide_parent_block = false;
                }
            }

            if (category==="$description") {
                container = block.appendChild(create_element("div","block-desc_container"))
                data.forEach(element => {
                    desc_el = document.createElement("div");desc_el.innerHTML=element;
                    desc_el.classList.add("block-desc");
                    container.appendChild(desc_el);
                });
            }
        };
        return hide_parent_block;
    }

    isParsing = true;
    await item_block(document.body, item_data);
    isParsing = false;

    if (goto) { open_item_modal(...check_url_params()) }
}

async function update_items() {
    let blocks = document.body.getElementsByClassName("block");
    while (blocks.length) {
        blocks[0].remove();
    }
    item_by_id = {};
    item_by_contents = {};
    await parse_items(false);
}

async function parse_item_list(parent_element, item_data) {
    item_grid = document.createElement("div")
    item_grid.classList.add("item_grid")
    item_grid = parent_element.appendChild(item_grid);
    itm_hide_parent_block = true;
    for (const item of item_data) {
        rawcost = Number(item.rawcost || 0);
        const isInPriceRange = (rawcost>=priceRange[0] && rawcost<=priceRange[1]);
        const hasActiveTag = (activeTags.every(tag => item.tags.includes(tag))) || (activeTags.length===0);
        const hasWeaponArchetype = (weaponArchetypeFilter==="" || item.archetype === weaponArchetypeFilter);
        const hasWeaponFaction = (weaponFactionFilter==="" || item.faction === weaponFactionFilter);
        if (item.is_hidden) {
            hidden_item_list.push(item.wid);
        }
        if (isInPriceRange && hasActiveTag && (!item.is_hidden || showHiddenItems) && hasWeaponArchetype && hasWeaponFaction) {
            itm_hide_parent_block = false;
            iter_item(item_grid, item, true);
        }
    };
    return itm_hide_parent_block;
}

function iter_item(parent_element, item, sw_opt) {
    item_el = parent_element.appendChild(create_element("div", "item_instance"));
    //console.log(`Load item ${item["name"]}`);

    /* Add icon to item instance */
    if (Boolean(item["icon"])) {
        item_icon = create_element("img", "item_icon")
        item_icon.src = item["icon"];
        item_el.appendChild(item_icon);
    } else if (item["type"]=="weaponkit") { // weapons (depth 1) of kit are stacked together
        kit_container = item_el.appendChild(create_element("div", "kit_icon_container"));
        const max = item["subweapons"]["items"].length;

        // Detect if there is at least one existing icon
        let has_existing_icons = item["subweapons"]["items"].some(function(subweapon){return Boolean(subweapon.icon)});

        item["subweapons"]["items"].forEach((subweapon, idx) => {
            if (Boolean(subweapon["icon"])) { // Insert rendered icon
                item_icon = create_element("img", "item_icon kit_icon");
                item_icon.src = subweapon["icon"]
                kit_container.appendChild(item_icon);
            } else if ((max==1) || !has_existing_icons) { // Insert missing icon
                insert_svg("static/img/missing_item.svg", "#b2b2b2", "item_icon kit_icon", kit_container);
            }
        });
    } else {
        switch (item["type"]) {
            case "trophy":
                icon_path = "static/img/award.svg";
                break;
            case "barrack":
                icon_path = "static/img/users.svg";
                break;
            case "perk":
                icon_path = "static/img/arrow-up-circle.svg";
                break;
            case "upgrade":
                icon_path = "static/img/chevrons-up.svg";
                break;
            default:
                icon_path = "static/img/missing_item.svg";
        }
        insert_svg(icon_path, "#b2b2b2", "item_icon", item_el);
    }

    /* Add price tag */
    item_el.appendChild(create_element("div", "item_price", price_tag(item["cost"], item["lvl"])))
    if (Number.isInteger(Number(item.rawcost))) {
        highestPrice = Math.max(highestPrice,Number(item.rawcost));
    }

    /* Add item tooltip */
    let item_tooltip;
    if (!mobile_state.matches) {
        item_tooltip = item_el.appendChild(create_element("div", "item_tooltip"));

        /* Item name */
        item_tooltip.appendChild(create_element("h2", "", item["name"]));

        /* Tags */
        if ("tags" in item) {
            item_tooltip.appendChild(create_element("div", "secondary", item["tags"].map(tag => `#${tag}`).join(" ")));
        }

        /* Author */
        if (Boolean(item["author"])) {
            item["author"].split("\n").forEach(line => {
                item_tooltip.appendChild(create_element("div", "secondary", apply_morecolors(line)));
            });
        };

        if (Boolean(item["faction"])) {
            item_tooltip.appendChild(create_element("div", "secondary", `Faction: ${item["faction"]}`));
        };

        if (Boolean(item["archetype"])) {
            item_tooltip.appendChild(create_element("div", "secondary", `Archetype: ${item["archetype"]}`));
        };

        if (item["is_hidden"]) {
            item_tooltip.appendChild(create_element("div", "secondary", "Hidden"));
        }


        /* Add description */
        item["description"].split("\n").forEach(line => {
            item_tooltip.appendChild(create_element("div", "", line));
        });

        /* Add attributes */
        if ("attributes" in item && item["type"] !== "perk") {
            if (Object.keys(item["attributes"]).length>0) {
                attribute_container = item_tooltip.appendChild(create_element("div", "attribute_container"));
                ATTRIBUTE_TYPES.forEach(attr_type => {
                    if (attr_type in item["attributes"]) {
                        item["attributes"][attr_type].forEach(attribute => {
                            attribute.split("\n").forEach(line => {
                                attribute_container.appendChild(create_element("div",`attribute_line ${attr_type}`,line));
                            });
                        });
                    };
                });
            };
        };
    }

    /* Subweapon viewing functionality */
    /* Map item to an id (Viewing subweapons, Weapon selectors) */
    item_el.dataset.id = item.wid;
    if (sw_opt) { // popup on click || trophy waveset obtain link 
        item_by_id[item.wid] = item
        contents = [
            item.name,
            item.faction,
            item.archetype,
        //    item.description
        ]
        if (item.tags!==undefined) {
            contents.push(item.tags.join(" "));
        }
        if (!weaponArchetypes.includes(item.archetype) && Boolean(item.archetype)) {
            weaponArchetypes.push(item.archetype);
        } 
        if (!weaponFactions.includes(item.faction) && Boolean(item.faction)) {
            weaponFactions.push(item.faction);
        } 
        item_by_contents[contents.join(" ")] = item
        if ("subweapons" in item) {
            if ("items" in item["subweapons"]) {

                function _swexplore(parentsubwep,swpath) {
                    let arr = parentsubwep.subweapons.items || [];
                    arr.forEach((childsubwep, idx) => {
                        _swexplore(childsubwep, swpath + "abcd".slice(idx,idx+1));
                    });

                    if ("subweapons" in parentsubwep) {
                        delete parentsubwep.subweapons
                        parentsubwep.subweapons = {"items":[]}; // make item modal think that theres subweapons
                    };

                    if (parentsubwep.name !== item.name) { // no "duplicates" as in you can just search for the main wep and check paps
                        contents = [
                            parentsubwep.name,
                        //    parentsubwep.description
                        ]
                        parentsubwep.id = item.wid;
                        parentsubwep.swid = swpath;
                        parentsubwep.parent_is_kit = item.type === "weaponkit" && swpath.length===2;
                        item_by_contents[contents.join(" ")] = parentsubwep
                    }

                    item_by_id[`${item.wid}+${swpath}`] = parentsubwep
                }

                item.subweapons.items.forEach((subwep, idx) => {
                    _swexplore(subwep,"a"+"abcd".slice(idx,idx+1));
                });
            }
        }

        // temp disabled
        /*if ("to_obtain" in item) {
            item_el.style["cursor"] = "pointer";

            item_el.addEventListener("click", (event) => {
                item = item_by_id[event.target.dataset.id];
                let url = `waveset_viewer${(location.protocol !== "https:" ? ".html" : "")}?w=${item.to_obtain.file}` // local: http ci: https
                window.open(url, "_blank");
            });
        }*/

        /* Item selector clipboard shortcut (disable if in search modal) */
        item_el.addEventListener("contextmenu", (event) => {
            event.preventDefault();
            
            let source_url = window.location.origin + "/" + window.location.pathname.split("/")[1];
            navigator.clipboard.writeText(`${source_url}/embed/${event.target.dataset.id}${(location.protocol !== "https:" ? ".html" : "")}`);

            let notification = create_element("div","notify_copied","Link copied!");
            notification.style.setProperty("--top",`${event.clientY + window.scrollY - 32}px`);
            notification = document.body.appendChild(notification);
            notification.style["left"] = `${event.clientX - (notification.getBoundingClientRect().width/2)}px`;
            setTimeout(function(notification){
                notification.remove();
            }, 1000, notification)
        });
    }

    /* Prevent tooltips from going outside of viewport */
    if (item_tooltip) {
        item_el.addEventListener("mouseover", event => {
            let item_tooltip = event.target.getElementsByClassName("item_tooltip")[0];

            /* do not switch sides every time */
            item_tooltip.classList.remove("item_tooltip_toright");
            item_tooltip.classList.remove("item_tooltip_toleft");
            item_tooltip.offsetHeight;

            tooltip_bbox = item_tooltip.getBoundingClientRect();

            // absolute jank
            if (tooltip_bbox.left < 0) {
                item_tooltip.classList.add("notr-right");item_tooltip.offsetHeight;item_tooltip.classList.remove("notr-right");
                item_tooltip.classList.add("item_tooltip_toright");
            } else if (tooltip_bbox.right > window.innerWidth) {
                item_tooltip.classList.add("notr-left");item_tooltip.offsetHeight;item_tooltip.classList.remove("notr-left");
                item_tooltip.classList.add("item_tooltip_toleft");
            } else {
                item_tooltip.classList.add("notr-default");item_tooltip.offsetHeight;item_tooltip.classList.remove("notr-default");
                item_tooltip.classList.remove("item_tooltip_toright");
                item_tooltip.classList.remove("item_tooltip_toleft");
            }
            item_tooltip.offsetHeight;
        })
    }

    item_el.style["cursor"] = "pointer";
    item_el.addEventListener("click", (event) => {
        open_item_modal(event.target.dataset.id);
    });

    return item_el;
}

function price_tag(cost, lvl) {
    if (cost === "Free" && Boolean(lvl)) {
        return `LVL${lvl}`
    } else {
        return cost
    }
}

async function setup_filters() {
    if (isParsing) {
        fa = setTimeout(setup_filters, 100); // Wait until parse_items is done
    } else {
        clearTimeout(fa);
        // # Setup cost slider filter
        var slider = document.getElementById('cost_slider');
        noUiSlider.create(slider, {
            start: [0, highestPrice],
            step: 100,
            connect: true,
            range: {
                'min': 0,
                'max': highestPrice
            },
            tooltips: {
                to: function(numericValue) {
                    return `$${numericValue.toFixed(0)}`;
                }
            }
        });

        // - Restrict slider updates since this is called 2 times on initiation for whatever reasonnnnnnnnnn
        slider.noUiSlider.on('update', function (values) {
            if (allowSliderUpdates) {
                priceRange = values;
                document.querySelectorAll("[data-sliderid='0']")[0].value = Number(priceRange[0]);
                document.querySelectorAll("[data-sliderid='1']")[0].value = Number(priceRange[1]);
                update_items();
            };
        });
        priceRange = [0,highestPrice];
        document.querySelectorAll("[data-sliderid='0']")[0].value = Number(priceRange[0]);
        document.querySelectorAll("[data-sliderid='1']")[0].value = Number(priceRange[1]);
        allowSliderUpdates = true;

        // # Setup weapon tags
        const tagbody = document.getElementById('gtags');
        item_data["$gtags"].forEach(tag => {
            let tag_el = create_element("div", "gtag", `#${tag}`);
            tag_el.addEventListener("click", event => {
                let raw_tag = event.target.innerHTML.slice(1);
                if ((idx = activeTags.indexOf(raw_tag)) !== -1) {
                    activeTags.splice(idx,1);
                    event.target.classList.remove("active");
                } else {
                    activeTags.push(raw_tag);
                    event.target.classList.add("active");
                }
                update_items();
            });
            tagbody.appendChild(tag_el);
        })

        // - Add hidden item toggle
        let tag_el = create_element("div", "gtag", "Hidden items");
        tag_el.addEventListener("click", event => {
            if (showHiddenItems) {
                showHiddenItems = false;
                event.target.classList.remove("active");
            } else {
                showHiddenItems = true;
                event.target.classList.add("active");
            }
            update_items();
        });
        if (showHiddenItems) {tag_el.classList.add("active")} // if link params have hidden weapon already show as active
        tagbody.appendChild(tag_el);

        // # Archetype filter
        let archetype_selector = document.getElementById("archetype_filter");
        weaponArchetypes.forEach(archetype => {
            let el = create_element("option", "", archetype);
            el.value = archetype;
            archetype_selector.appendChild(el);
        });
        archetype_selector.addEventListener("input", event => {
            weaponArchetypeFilter = event.target.value;
            update_items();
        })

        // # Faction filter
        let faction_selector = document.getElementById("faction_filter");
        weaponFactions.forEach(archetype => {
            let el = create_element("option", "", archetype);
            el.value = archetype;
            faction_selector.appendChild(el);
        });
        faction_selector.addEventListener("input", event => {
            weaponFactionFilter = event.target.value;
            update_items();
        })
    }
}

// INTERFACE ===================================================
async function interface_goto(wid,swid) {
    if (wid===null) {return}; // no params given
    console.log("Showing item",wid,swid)
    const query = `[data-id='${wid}']:not(.search_result)`;
    if (hidden_item_list.includes(wid)) {
        showHiddenItems = true;
        await update_items();
    }
    const search_query = document.querySelectorAll(query)
    if (search_query.length===1) {
        // remove all existing highlights first & clear their timeouts
        let highlights = document.body.getElementsByClassName("highlight");
        while (highlights.length) {
            clearTimeout(highlights[0].dataset.timeout_id);
            delete highlights[0].dataset.timeout_id;
            highlights[0].classList.remove("highlight");
        }
        // highlight/open sw modal
        const welement = search_query[0];
        welement.scrollIntoView({"behavior": "smooth", "block": "center"});
        if (swid===null) { // No swid: Scroll item into view and highlight for 3s
            welement.classList.add("highlight");
            welement.dataset.timeout_id = setTimeout(function(welement){
                welement.classList.remove("highlight");
            }, 3000, welement);
        } else { // Swid: Scroll to item, open swmodal and highlight
            open_subweapon_modal(item_by_id[wid]);
            swr_highlight = {"id":swid,"time":Date.now()+3000,"valid":false};
        }
    } else if (search_query.length>1) {
        notif_container = document.body.appendChild(create_element("div","notify_container"));
        notification = notif_container.appendChild(create_element("div","notify_notfound","Found multiple item matches!"));
        notification.style.padding = "4px"; // no red dot before load
        setTimeout(function(notification){
            notification.remove();
        }, 2000, notif_container)
        console.warn("[interface_goto] Found multiple matches for wid!");
    } else {
        notif_container = document.body.appendChild(create_element("div","notify_container"));
        notification = notif_container.appendChild(create_element("div","notify_notfound","Item not found!"));
        notification.style.padding = "4px"; // no red dot before load
        setTimeout(function(notification){
            notification.remove();
        }, 2000, notif_container);
    }
}

const sw_modal = document.getElementById("modal_subweapon");
async function open_subweapon_modal(item) {
    modal_content = sw_modal.getElementsByClassName("modal_subweapon_content")[0]; // TODO id

    // title
    let title = modal_content.getElementsByTagName("h1")[0]; // TODO id
    title.innerHTML = `${item["name"]}: ${item["subweapons"]["name"]}`;

    // draggable container for subweapons
    swr_canvas = sw_modal.getElementsByClassName("subweapon_container")[0]; // TODO id
    swr_item = item;
    swr_highlight = {"id": -1, "time":0};
    swr_setup();
    reset_cam = true;
    window.requestAnimationFrame(swr_draw);
    sw_modal.showModal();
}
async function close_subweapon_modal() {
    sw_modal.close()
    swr_item = undefined;
    swr_canvas = undefined;
}

/*
https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/dialog
*/
const item_modal = document.getElementById("modal_item");
const ITEM_TYPEMAP = {
    "weapon": "Weapon",
    "weaponkit": "Weapon Kit",
    "weapon_sub": "Weapon Kit Item",
    "weaponpap": "Weapon Enhancement",
    "weaponpap_sub": "Weapon Kit Enhancement",
    "upgrade": "Upgrade",
    "perk": "Level Perk",
    "barrack": "Barrack",
    "trophy": "Trophy"
};
async function open_item_modal(wid, swid, hide_cost) {
    if (!wid) {return;}
    let item_url = (swid) ? `${wid}+${swid}` : wid;
    let item = item_by_id[item_url];
    if (!item) {console.log("[open_item_modal] Bad data!"); return};
    hide_cost = hide_cost || false;
    
    document.getElementById("modal_item_title").innerHTML = item["name"];

    // query item in main page and yoink its icon (doesnt work with weapon enhancements (unless you render its subweaon view once))
    const item_modal_icon = document.getElementById("modal_item_icon");
    empty_element(item_modal_icon);
    if (!swid) {
        let m_item = document.querySelector(`[data-id='${wid}']`); // no search-results exclusion because weaponpaps can be opened thru search
        // TODO this can be a oneliner
        if ((res = m_item.getElementsByClassName("kit_icon_container")).length > 0) {
            item_modal_icon.appendChild(res[0].cloneNode(true));
        } else if ((res = m_item.getElementsByClassName("item_icon")).length > 0) {
            // <img> or <svg>
            item_modal_icon.appendChild(res[0].cloneNode(true));
        }
    } else {
        let img_url = item.icon.length>0 ? item.icon : "static/img/missing_item_gray.svg";
        if (IMG_CACHE[img_url]===undefined) { // utilise swr cache
            IMG_CACHE[img_url] = new Image();
            IMG_CACHE[img_url].src = img_url;
        };
        let res = IMG_CACHE[img_url].cloneNode(true);
        res.classList.add("item_icon");
        item_modal_icon.appendChild(res);
    }

    // see iter_item ---
    // title sub
    const item_modal_sub = document.getElementById("modal_item_sub");
    empty_element(item_modal_sub);
    if ("tags" in item) {
        item_modal_sub.appendChild(create_element("div", "secondary", item["tags"].map(tag => `#${tag}`).join(" ")));
    }

    /* Author */
    if (Boolean(item["author"])) {
        item["author"].split("\n").forEach(line => {
            item_modal_sub.appendChild(create_element("div", "secondary", apply_morecolors(line)));
        });
    };
    // ---

    // extra
    const item_modal_extra = document.getElementById("modal_item_extra");
    let extra_info = "";
    if (Boolean(item["lvl"])) { extra_info += `Level ${item["lvl"]} |` };
    if (Boolean(item["faction"])) { extra_info += `Faction: ${item["faction"]} |` };
    if (Boolean(item["archetype"])) { extra_info += `Archetype: ${item["archetype"]} |` };

    if (extra_info.endsWith(" |")) { extra_info = extra_info.slice(0, extra_info.length-2) }
    item_modal_extra.innerHTML = `${ITEM_TYPEMAP[item["type"]]}${Boolean(extra_info) ? " | " : ""}${extra_info}`;

    // desc
    const item_modal_desc = document.getElementById("modal_item_description");
    empty_element(item_modal_desc);
    let desc_md = item["description"].replaceAll("\-(?=[A-z])", "- ");
    let parent_list;
    if (desc_md.startsWith("- ")) {desc_md=" "+desc_md}; //desc patch for e.g. The Blitzkrieg Desc
    desc_md.split("\n").forEach(line => {
        if (line.startsWith(" - ")) {
            if (!parent_list) {
                parent_list = create_element("ul");
            };
            parent_list.appendChild(create_element("li", "", line.slice(3)));
        } else {
            if (parent_list) {
                item_modal_desc.appendChild(parent_list);
                parent_list = undefined;
            };
            item_modal_desc.appendChild(create_element("div", "", line));
        }
    });

    if (parent_list) {
        item_modal_desc.appendChild(parent_list);
        parent_list = undefined;
    };
    
    // links
    const item_modal_links = document.getElementById("modal_item_links");
    empty_element(item_modal_links)

    let copy_btn = create_element("div", "modal_item_btn", "Copy Item Link");
    copy_btn.addEventListener("click", (event)=>{
        let source_url = window.location.origin + "/" + window.location.pathname.split("/")[1];
        navigator.clipboard.writeText(`${source_url}/embed/${item_url}${(location.protocol !== "https:" ? ".html" : "")}`);

        let notification = create_element("div","notify_copied","Link copied!");
        notification.style.setProperty("--top",`${event.clientY + window.scrollY - 32}px`);
        notification = item_modal.appendChild(notification);
        notification.style["left"] = `${event.clientX - (notification.getBoundingClientRect().width/2)}px`;
        setTimeout(function(notification){
            notification.remove();
        }, 1000, notification)
    })
    item_modal_links.appendChild(copy_btn);

    if (item["type"] == "weaponpap") {
        let sw_btn = create_element("div", "modal_item_btn", "View Item In Enhancement Tree");
        sw_btn.addEventListener("click", ()=>{
            interface_goto(wid, swid);
        })
        item_modal_links.appendChild(sw_btn);
    }
    
    if ("subweapons" in item) {
        if ("items" in item["subweapons"]) {
            let swv_btn = create_element("div", "modal_item_btn", "View Weapon Enhancements");
            swv_btn.addEventListener("click", ()=>{
                open_subweapon_modal(item_by_id[wid]); // map back to base item
            })
            item_modal_links.appendChild(swv_btn);
        }
    }

    const item_modal_obtain_sep = document.getElementById("modal_item_obtain_sep");
    const item_modal_obtain = document.getElementById("modal_item_obtain");
    empty_element(item_modal_obtain)
    if ("to_obtain" in item) {
        let obtain_str;
        let obtain_parts = item["to_obtain"]["name"].split("|");
        let source_url = window.location.origin + "/" + window.location.pathname.split("/")[1];
        let url = `${source_url}/waveset_viewer${(location.protocol !== "https:" ? ".html" : "")}?w=${item.to_obtain.file}` // local: http ci: https
        if (obtain_parts.length === 3) {
            obtain_str = `beating ${obtain_parts[2]} in the waveset <a target="_blank" href="${url}">${obtain_parts[1]}</a>. <i>${obtain_parts[0]}</i>`;
        } else if (obtain_parts.length === 2) {
            obtain_str = `beating the waveset <a target="_blank" href="${url}">${obtain_parts[1]}</a>. <i>${obtain_parts[0]}</i>`;
        } else if (obtain_parts.length === 1) {
            obtain_str = `beating ${item["to_obtain"]["name"]}.`;
        } else {
            console.log("[open_item_modal] obtain_parts should always be of length 1-3!");
        }

        item_modal_obtain.innerHTML = `Obtained by <span class="spoiler" onclick="unspoiler(this)" tabindex="0">${obtain_str}</span>`;
        item_modal_obtain_sep.classList.remove("hidden");
    } else {
        item_modal_obtain_sep.classList.add("hidden");
    }

    const item_modal_link_sep = document.getElementById("modal_item_link_sep");
    if (item_modal_links.childElementCount > 0) {
        item_modal_link_sep.classList.remove("hidden");
    } else {
        item_modal_link_sep.classList.add("hidden");
    };

    const item_modal_cost = document.getElementById("modal_item_cost");
    if (hide_cost || !item["cost"]) {
        item_modal_cost.classList.add("hidden");
    } else {
        item_modal_cost.innerHTML = price_tag(item["cost"], item["lvl"]);
        item_modal_cost.classList.remove("hidden");
    }

    item_modal.showModal();
    item_modal.focus()
}

async function unspoiler(el) {
    el.classList.add("open");
}

async function close_item_modal() {
    item_modal.close()
}

// reference: https://unixpapa.com/js/key.html
document.addEventListener("keydown", (event) => {
    if (event.code==="KeyK" && event.ctrlKey) {
        event.preventDefault();  // Prevent Ctrl+K browser search keybind
        if (search_modal.open) {
            close_search();
        } else {
            open_search();
        }
    };
    if (event.code==="Escape") {
        if (search_modal.open) {
            close_search();
        }
    }
    if (event.code==="Enter") {
        if ((search_results = document.getElementById("search_results")) !== null) {
            if (search_results.innerHTML.length > 0) {
                open_item_modal(search_results.getElementsByClassName("item_instance")[0].dataset.id,null); // get first item (best match) and open it
                close_search();
            }
        }
    }
})

const search_modal = document.getElementById("modal_search");
async function open_search() {
    search_modal.querySelector("input").value = "";
    search_modal.showModal();
}

async function close_search() {
    search_modal.close()
    if ((sr = search_modal.querySelector("#search_results")) !== undefined) {
        sr.innerHTML = "";
    }
}

async function search(event) {
    // get results container and create if not present
    let results_container = document.getElementById("search_results");
    if (results_container===null) {
        results_container = create_element("div","search_modal_results");
        results_container.id = "search_results";
        results_container.addEventListener("click", (event)=>{event.stopPropagation()});
        results_container = event.target.parentElement.appendChild(results_container);
    }
    results_container.innerHTML="";
    // From the uFuzzy example: https://github.com/leeoniya/uFuzzy
    let haystack = Object.keys(item_by_contents);
    let needle = event.target.value;
    let opts = {};
    let uf = new uFuzzy(opts);

    // pre-filter
    let idxs = uf.filter(haystack, needle);

    // idxs can be null when the needle is non-searchable (has no alpha-numeric chars)
    if (idxs != null && idxs.length > 0) {
        let info = uf.info(idxs, haystack, needle);

        // order is a double-indirection array (a re-order of the passed-in idxs)
        // this allows corresponding info to be grabbed directly by idx, if needed
        let order = uf.sort(info, haystack, needle).slice(0,30);

        // render post-filtered & ordered matches
        // (element, element_index)
        order.forEach((element, _) => {
            // using info.idx here instead of idxs because uf.info() may have
            // further reduced the initial idxs based on prefix/suffix rules
            let idx = info.idx[element];
            let item = item_by_contents[haystack[idx]];
            const item_el = iter_item(results_container, item, false); // note for future this cannot grab from the main page cause it includes subweapons
            item_el.classList.add("search_result");
            if (item.type==="weaponpap" || item.parent_is_kit) {
                item_el.dataset.id=item.id;
                item_el.dataset.swid=item.swid;
            };
            if (item.parent_is_kit) {
                item_el.getElementsByClassName("item_price")[0].remove();
            }
            // tooltip text
            item_el.style["cursor"] = "pointer";
            const item_tooltip = item_el.getElementsByClassName("item_tooltip")
            if (item_tooltip.length > 0) {
                item_tooltip[0].appendChild(create_element("div", "secondary item_notice", `Click to go to ${item.type}`));
            }
            item_el.addEventListener("click", (event) => {
                close_search();
                open_item_modal(event.target.dataset.id,event.target.dataset.swid || null);
            });
        });
    }
}

// REQUEST ===================================================
async function fetch_items() {
    data_file = `data/items.json`;
    try {
        const response = await fetch(data_file);
        if (!response.ok) {
            throw new Error(`[fetch_items] Response status: ${response.status}`);
        }

        item_data = await response.json();
    } catch (error) {
        console.error(`[fetch_items] ${error.message}`);
    }

    console.log(`[fetch_items] Fetched ${data_file}`);
    parse_items();
}

// LIB ===================================================
function has_matching_elements(a,b) {
    return a.some(el => b.includes(el))
}
function isUppercase(word){
  return /^\p{Lu}/u.test( word );
}
function create_element(tag, classes, content = "") {
    el = document.createElement(tag);
    if (classes!=="" && classes!==undefined) { el.classList.add(...classes.split(" ")); }
    el.innerHTML = content;
    return el
}
let SVG_LIST = {};
async function load_svg(url) {
    try {
        const response = await fetch(url);
        if (!response.ok) throw new Error(`HTTP error! Status: ${response.status}`);

        const svgText = await response.text();
        const parser = new DOMParser();
        const svgDoc = parser.parseFromString(svgText, 'image/svg+xml');
        const svgElement = svgDoc.documentElement;

        if (svgElement.tagName !== 'svg') {
            throw new Error('Parsed content is not an SVG');
        }

        console.log(`[load_svg] Success: ${url}`)
        return svgElement;
    } catch (error) {
        console.log(`[load_svg] Error: ${error}`)
    }
}
async function insert_svg(url, color, classes, parent, onload) {
    if (SVG_LIST[url]===undefined) {
        SVG_LIST[url] = load_svg(url);
    };
    const cached = await SVG_LIST[url];
    const svgElement = cached.cloneNode(true);
    svgElement.style.color = color;
    if (classes!="") { svgElement.classList.add(...classes.split(" ")) };
    new_el = parent.appendChild(svgElement);
    if (onload!==undefined) {
        onload["func"](new_el, ...onload["args"]);
    }
}
function check_url_params() {
    let queryString = new URLSearchParams(window.location.href.split('?')[1]);
    return [queryString.get("wid"), queryString.get("swid")] // null if empty
}
function validate_numeric(event) {
    var key = event.key;
    if (event.key === "Enter") {
        slider_oninput(event);
    }
    var regex = /^[0-9\.]$/; // Check if the key is a number or a dot
    if (!regex.test(key)) {
        event.preventDefault(); // Block unwanted characters
    }
}
function slider_oninput(event) {
    let newval = [event.target.value,null];
    if (event.target.dataset.sliderid==="1") {
        newval = [null,event.target.value];
    }
    document.getElementById("cost_slider").noUiSlider.set(newval);
}
function empty_element(el) {
    while (el.firstChild) { el.removeChild(el.firstChild) };
}


fetch_items();
setup_filters();
