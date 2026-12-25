let SEARCH_INDEX;

// Mobile UI
// usage: mobile_state.matches
let mobile_state = window.matchMedia("(max-width: 700px)"); // bit smaller than the css compact mode cause it is assumed that the device isn't quite in portrait mode yet
let last_switch_state = mobile_state;

async function update_mobile_state() {
    if (mobile_state.matches !== last_switch_state) {
        last_switch_state = mobile_state.matches;
        console.log("[update_mobile_state] Switching UI state!");
    }
}
window.onresize = update_mobile_state;

/*
https://developer.mozilla.org/en-US/docs/Web/HTML/Reference/Elements/dialog
*/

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
                if (document.activeElement) {
                    if ("url" in document.activeElement.dataset) {
                        window.open(document.activeElement.dataset.url);
                        close_search();
                        return;
                    }
                }
                window.open(search_results.getElementsByClassName("u_search_result")[0].dataset.url);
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
    let haystack = Object.keys(SEARCH_INDEX);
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
        let order = uf.sort(info, haystack, needle).slice(0,10);

        // render post-filtered & ordered matches
        // (element, element_index)
        order.forEach((element, _) => {
            // using info.idx here instead of idxs because uf.info() may have
            // further reduced the initial idxs based on prefix/suffix rules
            let idx = info.idx[element];
            let result_data = SEARCH_INDEX[haystack[idx]];
            
            const result_el = create_element("div", "u_search_result", "");
            result_el.tabIndex = 0;
            result_el.dataset.url = result_data.url;

            if (Boolean(result_data.icon)) {
                if (result_data.icon.includes(".png")) {
                    let img = new Image();
                    img.src = result_data.icon;
                    result_el.appendChild(img);
                    result_el.classList.add("icon-fixed");
                } else {
                    result_el.appendChild(create_element("div","icon",result_data.icon)); // Status Effect icons
                    result_el.classList.add("icon-min");
                }
            } else {
                result_el.classList.add("noicon");
            }
            result_el.appendChild(create_element("b", "", result_data.name));
            result_el.appendChild(create_element("span", "ex_mobile_hidden", result_data.desc));
            result_el.appendChild(create_element("i", "secondary ex_mobile_hidden", result_data.type));
            
            // onclick
            result_el.style["cursor"] = "pointer";
            result_el.addEventListener("click", (_) => {
                close_search();
                window.open(result_data.url);//, "_blank");
            });

            results_container.appendChild(result_el);
        });
    }
}

// REQUEST ===================================================
async function fetch_index() {
    data_file = `data/search_index.json`;
    try {
        const response = await fetch(data_file);
        if (!response.ok) {
            throw new Error(`[fetch_index] Response status: ${response.status}`);
        }

        SEARCH_INDEX = await response.json();
    } catch (error) {
        console.error(`[fetch_index] ${error.message}`);
    }

    console.log(`[fetch_index] Fetched ${data_file}`);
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

fetch_index();