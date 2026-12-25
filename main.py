import os

for dir_ in [
    "gh-pages/repo_img",
    "gh-pages/wavesets",
    "gh-pages/data",
    "gh-pages/embed",
]: os.makedirs(dir_,exist_ok=True)
import modules.static
import modules.phrase
import util, time
if util.multithread:
    import threading
    # Waveset-based modules
    def waveset_modules():
        import modules.wavesets
        threading.Thread(target=lambda: __import__("modules.npcs")).start()
        threading.Thread(target=lambda: __import__("modules.music")).start()
        threading.Thread(target=lambda: ([
            __import__("modules.weapon"),
            __import__("modules.embeds")
        ])).start()

    threading.Thread(target=waveset_modules).start()
    threading.Thread(target=lambda: __import__("modules.skilltree")).start()
    threading.Thread(target=lambda: __import__("modules.status_effects")).start()
else:
    import asyncio
    # Waveset-based modules
    async def waveset_modules():
        import modules.wavesets
        async def wm1():
            import modules.npcs
        async def wm2():
            import modules.weapon
            import modules.embeds
        async def wm3():
            import modules.music
        await asyncio.gather(wm1(),wm2(),wm3())
    # Misc modules
    async def mm1(): import modules.skilltree
    async def mm2(): import modules.status_effects
    async def main():
        await asyncio.gather(waveset_modules(), mm1(), mm2())
        util._save_search_index()
    asyncio.run(main())