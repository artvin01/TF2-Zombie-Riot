// TODO embeds are still slightly scrollable due to tooltips
const obj = document.getElementById("waveset_embed")
function resize() {
    obj.style.height = obj.contentWindow.document.documentElement.scrollHeight + 'px';
}
