/* Audio player */
let last_vol = 1/4;
let last_muted = false;
let last_song_id = -1;

let shuffle=false;
let loop=false;
let max_songs=0;

function set_audio_resource(obj) {
    if (max_songs>0) {
        if (last_song_id!==-1) { document.getElementById(last_song_id).classList.remove("music_playing") };
        obj.classList.add("music_playing");
    }
    last_song_id=obj.id;
    document.getElementById("music_title").innerHTML = apply_morecolors(obj.dataset.title) + " - " + apply_morecolors(obj.dataset.artist);

    let audio = document.getElementsByTagName("audio")[0];
    if (audio!==undefined) {
        last_vol = audio.volume;
        last_muted = audio.muted;
    }

    let mphtml = `<audio controls autoplay muted onended="nextsong();"><source src="filepath" type="audio/mpeg"></audio>`;
    const music_player = document.getElementById("music_player");
    music_player.innerHTML= mphtml.replace("filepath",obj.dataset.file);
    music_player.parentElement.classList.remove("hidden");

    audio = document.getElementsByTagName("audio")[0];
    audio.volume = last_vol;audio.muted = last_muted;
    audio.loop = loop;
    document.getElementsByTagName("audio")[0].volume = last_vol;

    navigator.mediaSession.metadata = new MediaMetadata({
        title: remove_morecolors(obj.dataset.title),
        artist: remove_morecolors(obj.dataset.artist.replace(" - ","").replace("- ","")),
    });
}

function nextsong() {
    if (max_songs>0) {
        let id = Number(last_song_id)+1;
        if (shuffle) { id=randsong() };
        if (id>max_songs) {id=0}; // loop back to start
        set_audio_resource(document.getElementById(id));
    }
}

function setloop(state) {
    audio = document.getElementsByTagName("audio")[0];
    audio.loop = state;loop = state;
}

function randsong() {
    let array = [...Array(max_songs).keys()];
    array.splice(last_song_id,1)
    return array[Math.floor(Math.random() * array.length)]; //inclusive min/max
}

function randint(min, max) { //inclusive min/max
    return Math.floor(Math.random() * (max - min + 1)) + min;
}

function hide_context_menu() {
    const menu = document.getElementById("src_context_menu");
    if (menu !== null) {
        menu.style.display = "none";
    }
}

function get_song_count() {
    const audio_els = document.querySelectorAll(".audio");
    const validIds = Array.from(audio_els).map(element => {
        const numMatch = element.id.match(/\d+/);
        return numMatch ? parseInt(numMatch[0], 10) : NaN;
    }).filter(id => !isNaN(id));
    if (validIds.length > 0) {
        max_songs = Math.max(...validIds);
        document.addEventListener("click", hide_context_menu);
        audio_els.forEach((el) => {
            el.addEventListener("contextmenu", (e) => {
                e.preventDefault();
                const context_menu = document.getElementById("src_context_menu");
                const list_el = document.getElementById("src_context_menu_list");
                empty_element(list_el);
                el.dataset.src.split(";").forEach((src) => {
                    let itm = create_element_adv("li", {});
                    itm.appendChild(create_element_adv("a", { "href": src, "innerHTML": src }));
                    list_el.appendChild(itm);
                })

                console.log("set bnlock")
                context_menu.style.display = 'block';
                context_menu.style.left = e.pageX + "px";
                context_menu.style.top = e.pageY + "px";
            })
        })
    }
}

window.onload = get_song_count;


// LIB ===================================================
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

function empty_element(el) {
    while (el.firstChild) { el.removeChild(el.firstChild) };
}
