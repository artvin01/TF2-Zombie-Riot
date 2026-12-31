async function interface_goto(wid) {
    if (wid===null) {return}; // no params given
    console.log("goto",wid)
    const query = `[data-id='${wid}']`;
    const search = document.querySelectorAll(query)
    if (search.length===1) {
        // remove all existing highlights first & clear their timeouts
        let highlights = document.body.getElementsByClassName("highlight_bg");
        while (highlights.length) {
            clearTimeout(highlights[0].dataset.timeout_id);
            delete highlights[0].dataset.timeout_id;
            highlights[0].classList.remove("highlight_bg");
        }
        const welement = search[0];
        welement.parentElement.open = true;
        welement.scrollIntoView({"behavior": "smooth", "block": "center"});
        welement.classList.add("highlight_bg");
        welement.dataset.timeout_id = setTimeout(function(welement){
            welement.classList.remove("highlight_bg");
        }, 3000, welement);
    } else if (search.length>1) {
        notif_container = document.body.appendChild(create_element("div","notify_container"));
        notification = notif_container.appendChild(create_element("div","notify_notfound","Found multiple NPC matches!"));
        notification.style.padding = "4px"; // no red dot before load
        setTimeout(function(notification){
            notification.remove();
        }, 2000, notif_container)
        console.warn("[interface_goto] Found multiple matches for id!");
    } else {
        notif_container = document.body.appendChild(create_element("div","notify_container"));
        notification = notif_container.appendChild(create_element("div","notify_notfound","NPC not found!"));
        notification.style.padding = "4px"; // no red dot before load
        setTimeout(function(notification){
            notification.remove();
        }, 2000, notif_container);
    }
}


// LIB ===================================================
function create_element(tag, classes, content = "") {
    el = document.createElement(tag);
    if (classes!=="" && classes!==undefined) { el.classList.add(...classes.split(" ")); }
    el.innerHTML = content;
    return el
}
function create_element_adv(tag, attributes) {
    let element = document.createElement(tag);
    for (let val in attributes) {
        if (element.setAttribute) {
            if (val==="class") {
                element.classList.add(...attributes[val].split(" ").filter(i => i));
            } else if (element[val] in element) {
               element.setAttribute(val, attributes[val]);
            } else {
                element[val] = attributes[val];
            }
        } else {
            element[val] = attributes[val];
        }
    }
    return element;
}

function sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
}


interface_goto(new URLSearchParams(window.location.href.split('?')[1]).get("id"));
