import asyncio

import modules.phrase
import util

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
    util._make_asset_list()
asyncio.run(main())
