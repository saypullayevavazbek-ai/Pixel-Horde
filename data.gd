extends RefCounted
# 10 worlds x 10 levels. "Name color"
const BIOMES = "Green Meadow 3a6b35,Daisy Field 5a7d32,Old Orchard 4d6128,Quiet Creek 2f6650,Oak Woods 28502c,Mossy Path 3f5a24,Beehive Hill 7a6a22,Foggy Farm 56604a,Fallen Log 4f3f28,King Tree 1f4a22,Bone Yard 3a3648,Broken Chapel 453a52,Crow Fence 2e2c3a,Sunken Tombs 2b3440,Candle Crypt 4a3830,Widow Garden 3d2a40,Grave Bell 34384a,Coffin Road 40302c,Moon Cemetery 273050,Lich Gate 2d1f45,Spore Cave 4a2f55,Glow Tunnel 1f4f55,Toad Pool 2f5238,Red Caps 6a2a2c,Root Maze 4c3626,Slime Falls 2c6a3a,Fungus Market 5c3a50,Blue Molds 253f66,Rot Hollow 4a4a20,Mother Shroom 55204c,Dry Dunes 9a7a42,Cactus Flats 7c7a3a,Salt Lake a09a88,Lost Caravan 8a5c34,Scorpion Nest 6e3f22,Sun Temple b08a30,Glass Sand 7a9088,Vulture Cliff 805040,Buried City 6a5a48,Pharaoh Tomb 5a4418,Snow Gate 8fa8bc,Pine Drift 5c7e8c,Ice Lake 6fa0c0,Wolf Pass 7a8494,Frozen Camp 8c8ca0,Aurora Ridge 3f7a7a,Crystal Cavern 5a70b0,Blizzard Peak a8bccc,Yeti Den 647088,Winter Throne 4a5c9a,Black Swamp 243222,Leech Bog 3a3f1c,Drowned Village 2a4446,Witch Hut 3c2448,Gator Bend 2f4a2a,Poison Marsh 4f6a14,Lantern Docks 57402a,Eel River 1c3a4c,Hag Circle 402a34,Hydra Pit 16402e,Ash Road 4a4242,Ember Fields 6a3018,Coal Mine 2c2626,Magma River 7c2a10,Smoke Forest 453630,Iron Forge 584040,Sulfur Vents 7a6410,Obsidian Stairs 241c2c,Phoenix Nest 8a4410,Volcano Heart 6c140c,Cloud Steps 90a0c8,Wind Bridge 6890b8,Sky Garden 4a9078,Storm Isle 3c4868,Harp Ruins 9a88a8,Rainbow Falls 7868a8,Thunder Spire 50487c,Angel Library a89870,Comet Dock 384c80,Heaven Gate b0a070,Gear City 5c5448,Scrap Dump 605038,Steam Works 6c6460,Neon Alley 3c1c5c,Wire Jungle 1c4c40,Battery Lab 28583c,Laser Hall 581c38,Robot Arena 44485c,Server Vault 14304c,Core Reactor 1c6470,Void Edge 180c28,Broken Stars 101838,Mirror World 303848,Time Scar 342048,Nightmare Sea 0c2430,Eye Canyon 3c0c24,Silent Moon 383844,Black Sun 281808,Chaos Court 30083c,The Last Night 08040c"
# name, pixels(6 rows), color, hp, speed, damage, behaviour: 0 walk 1 zigzag 2 dash 3 shoot 4 split 5 explode 6 blink 7 heal 8 circle
const MON = [
["Slime","........|..gggg..|.gggggg.|.gkggkg.|gggggggg|.gggggg.","g",4,36,6,0],
["Rat","........|w.....w.|.wwwww..|.wkwkww.|..wwwwww|..w..w.w","f",5,55,6,0],
["Wasp","w......w|.w.kk.w.|..yyyy..|..kkkk..|..yyyy..|...kk...","y",5,62,7,1],
["Skeleton","..wwww..|.wkwwkw.|..wwww..|.w.ww.w.|...ww...|..w..w..","w",9,40,9,0],
["Crow","........|d..dd..d|ddddddd.|.dyddyd.|...dd...|...y....","d",7,70,8,1],
["Zombie","..gggg..|..rggr..|gggbbggg|...bb...|...bb...|..g..g..","g",18,28,12,0],
["Puffcap","..rrrr..|.rwrrwr.|rrrrrrrr|..wkkw..|..wwww..|........","r",14,34,10,5],
["Toad","........|.g....g.|gkggggkg|gggggggg|.gwwwwg.|gg....gg","g",20,45,11,2],
["Blob","...cc...|..cccc..|.cwccwc.|cccccccc|cccccccc|.cccccc.","c",22,30,11,4],
["Scorpion","y......y|yy.yy.yy|.yyyyyy.|..kyyk..|.y.yy.y.|....y...","y",18,56,13,2],
["Mummy","..wwww..|..kwwk..|wwffwwww|..wwww..|..fwwf..|..w..w..","w",30,30,14,0],
["Vulture","f......f|ff.rr.ff|fffrrfff|..ffff..|...ff...|..y..y..","f",20,66,12,8],
["Ice Imp","c......c|.c.cc.c.|..cccc..|..kcck..|...cc...|..c..c..","c",22,48,12,3],
["Wolf","w.......|ww......|wrw....w|wwwwwwww|.wwwwww.|.w....w.","w",28,72,14,2],
["Yeti","..wwww..|.wbwwbw.|wwwkkwww|ww.ww.ww|..wwww..|.ww..ww.","w",60,30,18,0],
["Leech","........|......rr|.....rkr|....rr..|.rrrr...|rr......","r",26,64,12,1],
["Witch","...dd...|..dddd..|dddddddd|..ssss..|..dhhd..|.dhhhhd.","h",30,34,14,3],
["Bog Golem","..ffff..|.fgffgf.|ffffffff|ff.gg.ff|..ffff..|.ff..ff.","f",75,26,20,7],
["Ember","...y....|..yry...|.yrrry..|.rkrkr..|.rrrrr..|..rrr...","r",30,58,14,5],
["Lava Hound","........|r.....y.|rr...rrr|rrrrrrkr|.ryyrr..|.r...r..","r",45,70,17,2],
["Forge Knight","..hhhh..|..kyyk..|hhhhhhhh|h.hyyh.h|..hhhh..|..k..k..","d",90,32,20,0],
["Cloud Eye","..wwww..|.wwwwww.|wwwccwww|wwwckwww|.wwwwww.|..wwww..","w",40,44,15,3],
["Harpy","h......h|hh.ss.hh|hhskskhh|..hhhh..|..h..h..|..y..y..","h",42,75,16,1],
["Seraph","yyyyyyyy|..wwww..|w.wcwc.w|wwwwwwww|..wwww..|...ww...","y",70,40,18,7],
["Drone","b..bb..b|.bbbbbb.|..brrb..|..bbbb..|.b....b.|........","b",40,72,15,8],
["Turret","...kk...|...rr...|..bbbb..|.bwbbwb.|bbbbbbbb|.kk..kk.","b",80,18,18,3],
["Mech","..cccc..|..crrc..|kccccccc|k.cyyc.k|..c..c..|.kk..kk.","c",120,34,22,2],
["Shade","..kkkk..|.kkkkkk.|.krkkrk.|.kkkkkk.|kkkkkkkk|k.k..k.k","k",60,52,18,6],
["Star Eater","y..hh..y|.hhhhhh.|hhwwwwhh|hhwkkwhh|.hhhhhh.|y..hh..y","h",100,40,22,4],
["Nightmare","r......r|.r.kk.r.|.kkkkkk.|kkrkkrkk|.kwkwkk.|..k..k..","d",150,46,25,6]]
# name, stat, amount, stat2, amount2. stats: dmg hp spd mag crit regen armor cd xp gold chg critd
const AB = [["Sharp Edge","dmg",12],["Big Heart","hp",25],["Quick Feet","spd",8],["Magnet Hand","mag",25],["Eagle Eye","crit",5],["Slow Heal","regen",1],["Thick Skin","armor",6],["Fast Hands","cd",6],["Quick Study","xp",10],["Treasure Nose","gold",12],["Battery","chg",12],["Heavy Hit","critd",25],
["Berserker","dmg",22,"armor",-5],["Glass Blade","dmg",30,"hp",-15],["Tank Body","hp",50,"spd",-4],["Rabbit Legs","spd",14,"hp",-8],["Vampire Blood","regen",2,"dmg",4],["Iron Shell","armor",10,"spd",-3],["Clockwork","cd",10,"dmg",-4],["Scholar","xp",18,"gold",-5],["Greedy","gold",25,"xp",-5],["Sniper","crit",8,"cd",-3],
["Warrior","dmg",8,"hp",15],["Runner","spd",8,"mag",15],["Guardian","armor",5,"regen",1],["Hunter","crit",4,"critd",15],["Wizard Mind","cd",5,"xp",6],["Pirate","gold",10,"mag",15],["Engineer","chg",10,"cd",4],["Giant Blood","hp",35,"regen",1],["Assassin","crit",6,"spd",5],["Gladiator","dmg",10,"armor",4],
["Monk","regen",1,"spd",6],["Miner","gold",15,"armor",3],["Alchemist","xp",10,"chg",8],["Ninja","spd",10,"crit",3],["Paladin","hp",20,"armor",5],["Executioner","critd",40,"hp",-10],["Stormcaller","chg",18,"hp",-8],["Gem Lover","mag",35,"xp",6],["Lucky Coin","gold",8,"crit",4],["Old Armor","armor",8,"hp",15],
["Fury","dmg",6,"cd",6],["Phoenix Feather","regen",2,"hp",15],["Wind Cloak","spd",12,"armor",2],["Brain Food","xp",15,"hp",10],["Titan Grip","dmg",15,"spd",-4],["Focus","crit",5,"chg",8],["Hoarder","mag",40,"gold",10],["Last Stand","armor",12,"dmg",6],["Dragon Heart","hp",30,"dmg",10],["Time Gear","cd",12,"spd",-3]]
# name:effects:power. F freeze B blast P push G pull H heal S shield R rage V speed Z lightning C clear M magnet X gold E execute N burn W slow
const PW = "Boom:BP:2,Deep Freeze:F:3,Holy Heal:H:3,Bubble Shield:S:4,Red Rage:R:6,Turbo:V:7,Sky Thunder:Z:3,Black Hole:GB:2,Gem Storm:M:1,Gold Rain:X:3,Reaper:E:3,Wildfire:N:5,Molasses:W:7,Bullet Wipe:CS:2,Ice Nova:FB:2,Shatter:FE:3,Healing Wave:HP:2,Guardian Angel:SH:3,Blood Rage:RH:4,Lightning Run:VZ:2,Meteor:BN:4,Tornado:GN:3,Earthquake:PW:5,Time Stop:FC:5,Sun Flare:BC:3,Vacuum:GM:2,Jackpot:XM:5,Judgement:EZ:2,Fire Dance:NV:6,War Cry:RP:5,Frost Armor:FS:3,Static Field:ZW:4,Nature Gift:HM:4,Fortress:SP:6,Hunter Mark:RE:4,Mud Trap:WN:5,Star Fall:BZ:4,Warp:GS:3,Pure Light:HC:5,Berserk Dash:RV:8,Winter King:FZ:4,Inferno:NB:8,Golden Touch:XE:4,Cyclone:GP:4,Second Wind:HV:5,Doomsday:BEZ:4,Sanctuary:SHC:5,Avalanche:FPB:5,Overload:ZRV:6,Supernova:BNZ:7"
