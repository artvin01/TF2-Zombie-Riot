import os
import util

for dir_ in [
    "gh-pages/repo_img",
    "gh-pages/wavesets",
    "gh-pages/data",
    "gh-pages/embed",
]: os.makedirs(dir_,exist_ok=True)
import modules.static
import modules.phrase
if util.FILEEND:
    import threading
    def waveset_modules():
        # Waveset-based modules
        import modules.wavesets
        threading.Thread(target=lambda: __import__("modules.npcs")).start()
        threading.Thread(target=lambda: ([
            __import__("modules.weapon"),
            __import__("modules.embeds")
        ])).start()

    threading.Thread(target=waveset_modules).start()
    threading.Thread(target=lambda: __import__("modules.skilltree")).start()
    threading.Thread(target=lambda: __import__("modules.status_effects")).start()
else:
    import modules.wavesets
    import modules.npcs
    import modules.weapon
    import modules.embeds
    import modules.skilltree
    import modules.status_effects