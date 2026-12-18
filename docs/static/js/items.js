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

    if (goto) { interface_goto(...check_url_params()) }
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
    } else if (item["type"]=="weaponkit") { // weaponkit subweapon icon carousel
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
    tag = item["cost"]
    if (Number.isInteger(Number(item.rawcost))) {
        highestPrice = Math.max(highestPrice,Number(item.rawcost));
    }
    if (tag === "Free" && Boolean(item["lvl"])) {
        tag = `LVL${item["lvl"]}`
    }
    item_el.appendChild(create_element("div", "item_price", tag))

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
                item_el.style["cursor"] = "pointer";
                
                if (item_tooltip) {
                    // Desktop mode
                    item_tooltip.appendChild(create_element("div", "secondary item_notice", `Click to view ${item["subweapons"]["name"]}`)); // Show "Click to view Weapon Enhancements/Kit Items" in tooltip
                    
                    item_el.addEventListener("click", (event) => {
                        item = item_by_id[event.target.dataset.id];
                        open_subweapon_modal(item);
                        let bounds = swr_canvas.getBoundingClientRect();
                        mousepos[0] = event.clientX-bounds.left;
                        mousepos[1] = event.clientY-bounds.top;
                    });
                }; // otherwise this will have a button in the item modal

                function _swexplore(parentsubwep,swpath) {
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
                    let arr = parentsubwep.subweapons.items || [];
                    arr.forEach((childsubwep, idx) => {
                        _swexplore(childsubwep, swpath + "abcd".slice(idx,idx+1));
                    });
                }

                item.subweapons.items.forEach((subwep, idx) => {
                    _swexplore(subwep,"a"+"abcd".slice(idx,idx+1));
                });
            }
        }

        if ("to_obtain" in item) {
            item_el.style["cursor"] = "pointer";

            if (item_tooltip) {
                item_tooltip.appendChild(create_element("div", "secondary item_notice", `Obtained in: ${item.to_obtain.name}`));
                item_tooltip.appendChild(create_element("div", "secondary item_notice", `Click to go to waveset`));
            }

            item_el.addEventListener("click", (event) => {
                item = item_by_id[event.target.dataset.id];
                let url = `waveset_viewer${(location.protocol !== "https:" ? ".html" : "")}?w=${item.to_obtain.file}` // local: http ci: https
                window.open(url, "_blank");
            });
        }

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
    } else {
        item_el.addEventListener("click", (event) => {
            item = item_by_id[event.target.dataset.id];
            open_item_modal(item);
        });
    };
    return item_el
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
    console.log("goto",wid,swid)
    const query = `[data-id='${wid}']`;
    if (hidden_item_list.includes(wid)) {
        showHiddenItems = true;
        await update_items();
    }
    const search = document.querySelectorAll(query)
    if (search.length===1) {
        // remove all existing highlights first & clear their timeouts
        let highlights = document.body.getElementsByClassName("highlight");
        while (highlights.length) {
            clearTimeout(highlights[0].dataset.timeout_id);
            delete highlights[0].dataset.timeout_id;
            highlights[0].classList.remove("highlight");
        }
        // highlight/open sw modal
        const welement = search[0];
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
    } else if (search.length>1) {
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

// TODO 
/*
autofocus attribute is not needed as it is not a yes/no popup
see https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/dialog#additional_notes
*/
async function open_item_modal(item) {
    // ...
}

// reference: https://unixpapa.com/js/key.html
document.addEventListener("keydown", (event) => {
    if (event.code==="KeyK" && event.ctrlKey) {
        event.preventDefault();  // Prevent Ctrl+K browser search keybind
        search_modal = document.getElementById("search_modal");
        if (search_modal === null) {
            open_search();
        } else {
            search_modal.remove();
        }
    };
    if (event.code==="Escape") {
        if ((search_modal = document.getElementById("search_modal")) !== null) {
            search_modal.remove();
        }
    }
    if (event.code==="Enter") {
        if ((search_results = document.getElementById("search_results")) !== null) {
            if (search_results.innerHTML.length > 0) {
                document.getElementById("search_modal").remove();
                interface_goto(search_results.getElementsByClassName("item_instance")[0].dataset.id,null) // get first item (best match) and go to it
            }
        }
    }
})

async function open_search() {
    modal = create_element("div", "modal");
    modal.addEventListener("click", function(){
        document.getElementById("search_modal").remove();
    })
    modal.id = "search_modal";
    modal = document.body.appendChild(modal);
    modal_container = modal.appendChild(create_element("div","search_modal_container"));
    modal_content = modal_container.appendChild(create_element("div","search_modal_content"));

    let search_bar = create_element("input");
    search_bar.type = "search";
    search_bar.addEventListener("click", (event)=>{event.stopPropagation()});
    search_bar.addEventListener("input", search);
    search_bar = modal_content.appendChild(search_bar);
    search_bar.focus();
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
        order.forEach((element, element_index) => {
            // using info.idx here instead of idxs because uf.info() may have
            // further reduced the initial idxs based on prefix/suffix rules
            let idx = info.idx[element];
            let item = item_by_contents[haystack[idx]];
            const item_el = iter_item(results_container, item, false);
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
                document.getElementById("search_modal").remove();
                interface_goto(event.target.dataset.id,event.target.dataset.swid || null);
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
