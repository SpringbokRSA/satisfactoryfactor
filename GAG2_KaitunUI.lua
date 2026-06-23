print("[SF] step 1: script body entered")
-- satisfactoryfactor | Grow a Garden 2
-- Real-remote build -- uses verified GAG2 GameEvents and farm structure.
--   Plant_RE(Position, Seed) | Sell_Inventory() | BuySeedStock(Seed) |
--   BuyGearStock(Gear) | Favorite_Item(Item) | Autoegg_events.BuyPetEgg(Id)
--   workspace.Farm[N].Important.{Data.Owner, Plant_Locations, Plants_Physical}
--   harvest = fireproximityprompt(plant.ProximityPrompt) when .Enabled

----------------------------------------------------------------------
-- Rosters
----------------------------------------------------------------------
local SEEDS = {"Bamboo","Blueberry","Apple","Tomato","Banana","Sunflower","Corn","Mushroom","Cherry","Mango","Grape","Coconut","Cactus","Baby Cactus","Pomegranate","Pineapple","Dragon Fruit","Poison Apple","Moon Bloom","Poison Ivy","Ghost Pepper","Venus Fly Trap","Dragon's Breath","Carrot","Tulip","Strawberry","Acorn","Lotus","Beanstalk","Thorn Rose","Pumpkin","Horned Melon","Glow Mushroom","Watermelon","Pepper","Durian","Lychee","Avocado","Lavender","Nightshade","Sugarcane","Eggplant","Soul Fruit","Celestial Bloom"}
local GEAR  = {"Common Watering Can","Common Sprinkler","Uncommon Sprinkler","Rare Sprinkler","Legendary Sprinkler","Super Watering Can","Super Sprinkler","Godly Sprinkler","Master Sprinkler","Teleporter","Rainbow Carpet","Trowel","Shovel","Lightning Rod","Honey Sprinkler","Tanning Mirror","Cleansing Pet Shard","Magnifying Glass","Favorite Tool","Harvest Tool"}
local PETS  = {"IceSerpent","Raccoon","Unicorn","GoldenDragonfly","BlackDragon","Monkey","Bee","Robin","QueenBee","HoneyBee","FireDragon","Phoenix","Griffin","Cat","Dog","Owl","Rooster","Cow","Pig","Sheep","Capybara","Bear","Panda","Snail","Butterfly","Hamster","RedFox","WhiteTiger","Lion","Elephant","Giraffe","Wolf"}
local EGGS  = {"Common Egg","Uncommon Egg","Rare Egg","Legendary Egg","Mythic Egg","Bug Egg","Night Egg","Premium Egg","Bee Egg","Anti-Bee Egg","Paradise Egg","Oasis Egg","Exotic Egg","Dragon Egg","Celestial Egg","Honey Egg"}
local CRATES = {"Ghost Pepper Pack","Honey Pack","Mythic Pack","Star Pack","Lunar Pack","Aurora Pack","Tropical Pack","Frost Pack"}
local WEATHERS = {"Sunny","Rain","Thunderstorm","SolarFlare","BloodMoon","Frost","MeteorShower","Tornado","Sandstorm","Aurora","SnowStorm","HeatWave","Fog","Eclipse"}
local VARIANTS = {"Normal","Gold","Rainbow"}
local RARITY = {"Common","Uncommon","Rare","Legendary","Mythic","Super","Divine","Prismatic"}
local MUTATIONS = {"Starstruck","Bloodlit","Solarflare","Golden","Rainbow","Frozen","Wet","Chilled","Shocked","Chocolate","Moonlit","Burnt","Cooked","Verdant","Honey","Pollinated","Plasma","Voidtouched","Aurora","Meteoric","Disco","Celestial","Zombified"}
local MAIL_SEEDS = {"Rainbow","Gold","Dragon's Breath","Ghost Pepper","Venus Fly Trap","Moon Bloom","Celestial Bloom","Soul Fruit"}
local TP_TARGETS = {"Seed Shop","Gear Shop","Pet Shop","Egg Shop","Cosmetic Shop","Limited Shop","Sell NPC","Your Garden","Random Garden","Mailbox","Guild Hall","Wandering Pet","Spawn"}
local STEAL_PRIORITY = {"Highest Value","Rarest Mutation","Heaviest","Golden/Rainbow Only","Random"}
local SERVER_PREFS = {"Default","Low Player","High Player","Same Region","Sell-Only","Empty"}

----------------------------------------------------------------------
-- Default Config
----------------------------------------------------------------------
getgenv().Config = {
    ["Master"] = {
        ["Automation Enabled"] = true, ["Notifications"] = true,
        ["Apply Player Overrides"] = false,
        ["Pet Manager Master"] = true, ["Guild Automation"] = true,
        ["Weather Automation"] = true, ["Auto Equip Gear"] = false,
        ["Auto Equip Gear Item"] = "Master Sprinkler",
    },
    ["Main"] = {
        ["Max Plant"] = 200, ["Expand Garden"] = true,
        ["Destroy Cheap Plants"] = true,
        ["Collect Gold/Rainbow Seed"] = true,
        ["Attack Stealers"] = true, ["FPS Boost"] = true,
    },
    ["Plant Seed"] = { ["Enable"] = true, ["Seed"] = {"Carrot"}, ["Random Points"] = true, ["Use Grid"] = false },
    ["Auto Harvest"] = {
        ["Enable"] = true,
        ["Ignore Variant"] = { ["Normal"] = false, ["Gold"] = false, ["Rainbow"] = false },
        ["Only With Mutation"] = false, ["Mutation Filter"] = {},
        ["Min Weight"] = 0, ["Skip Favorited"] = true,
        ["Use Walk"] = true, ["Walk Max Wait"] = 4,
    },
    ["Auto Sell"] = {
        ["Enable"] = true, ["Threshold"] = 80,
        ["Sell NPC CFrame"] = {62, 4, -26},
    },
    ["Buy Seed"] = { ["Enable"] = true, ["Seed"] = {"Carrot","Tomato","Blueberry"} },
    ["Buy Gear"] = { ["Enable"] = true, ["Gear"] = {"Master Sprinkler","Godly Sprinkler"} },
    ["Buy Pet"]  = { ["Enable"] = false, ["Pet"] = {} },
    ["Buy Egg"]  = { ["Enable"] = false, ["Egg"] = {"Mythic Egg","Paradise Egg"} },
    ["Auto Open Egg"] = { ["Enable"] = false, ["Egg"] = table.clone(EGGS), ["Open Delay"] = 1 },
    ["Crate"] = { ["Enable"] = false, ["Crate"] = {"Ghost Pepper Pack"}, ["Cap Per Restock"] = 1 },
    ["Use Gear"] = { ["Use Watering Can"] = true, ["Use Sprinkler"] = true },
    ["Pet Manager"] = {
        ["Auto Equip Best"] = true, ["Equip Big Only"] = false, ["Equip Mega Only"] = false,
        ["Auto Feed"] = true, ["Auto Cleanse"] = true,
        ["Sell Duplicate Pets"] = false, ["Keep Slots Filled"] = true,
    },
    ["Favorite"] = {
        ["Enable"] = false,
        ["Rarity Fruits"] = {"Legendary","Mythic","Super"},
        ["Mutation"] = {"Starstruck","Bloodlit","Solarflare"},
        ["Min Weight"] = 20,
    },
    ["Weather"] = {
        ["Notify On"] = {"SolarFlare","BloodMoon","MeteorShower","Aurora"},
        ["Pause Farm In"] = {}, ["Force Plant During"] = {"BloodMoon","SolarFlare","Aurora"},
    },
    ["Stock Alert"] = {
        ["Enable"] = true,
        ["Seed Watch"] = {"Dragon's Breath","Ghost Pepper","Celestial Bloom","Soul Fruit"},
        ["Gear Watch"] = {"Master Sprinkler","Godly Sprinkler"},
        ["Pet Watch"]  = {"BlackDragon","Phoenix","Griffin"},
        ["Egg Watch"]  = {"Mythic Egg","Paradise Egg","Celestial Egg"},
        ["Auto Buy On Hit"] = true,
    },
    ["Steal"] = {
        ["Enable"] = false, ["Only At Night"] = true, ["Priority"] = "Highest Value",
        ["Target Username"] = "", ["Skip Defended Gardens"] = true,
        ["Steal Distance"] = 60, ["Auto Return Home"] = true,
    },
    ["Defense"] = {
        ["Enable"] = true, ["Auto Attack Thieves"] = true,
        ["Alarm On Intruder"] = true, ["Lockdown At Night"] = false,
        ["Use Defensive Plants"] = true, ["Webhook On Steal"] = true,
    },
    ["Teleport"] = { ["Auto Loop"] = false, ["Target"] = "Seed Shop", ["Loop Delay"] = 30, ["Anchor To Player"] = "" },
    ["Player"] = {
        ["Anti AFK"] = true, ["Walk Speed"] = 16, ["Jump Power"] = 50,
        ["Infinite Jump"] = false, ["Noclip"] = false,
        ["Fly"] = false, ["Fly Speed"] = 60,
        ["Auto Reconnect"] = true, ["No Fall Damage"] = true,
    },
    ["Server"] = {
        ["Auto Hop On Low"] = false, ["Hop Threshold"] = 5,
        ["Hop Preference"] = "Default", ["Auto Rejoin On Crash"] = true,
        ["Sell-Only Hop"] = false,
    },
    ["ESP"] = {
        ["Enable"] = false, ["Players"] = true, ["Thieves Only"] = false,
        ["Plants"] = false, ["Plants Min Rarity"] = "Legendary",
        ["Mutated Plants Only"] = true,
        ["Pets"] = true, ["Wandering Pets Only"] = true,
        ["Sprinklers"] = false, ["Mailboxes"] = false,
        ["Show Distance"] = true, ["Show Names"] = true,
        ["Box Color"] = Color3.fromRGB(170, 85, 255),
        ["Text Color"] = Color3.fromRGB(255, 255, 255),
    },
    ["Trading"] = {
        ["Enable"] = false, ["Auto Accept From"] = {},
        ["Auto Decline Low Value"] = true, ["Min Trade Value"] = 1000,
        ["Scam Protection"] = true,
    },
    ["Guild"] = { ["Auto Claim Rewards"] = true, ["Target Tier"] = 9, ["Notify On Ice Serpent"] = true },
    ["Mailbox"] = {
        ["Enable"] = false, ["Username"] = "",
        ["Note"] = "Sent by satisfactoryfactor", ["Delay"] = 40,
        ["Seed"] = {"Rainbow","Gold"}, ["Count Seed"] = 1,
        ["Gear"] = {}, ["Count Gear"] = 1,
        ["Pet"] = {}, ["Count Pet"] = 1,
    },
    ["Webhook"] = {
        ["Enable"] = false, ["UrlWebhook"] = "",
        ["Favorite Fruits"] = true, ["Gold/Rainbow Seed"] = true,
        ["Buy Pet"] = true, ["Send Profile Player"] = true,
        ["Delay Send Profile Player"] = 180,
    },
    ["Misc"] = {
        ["Hide From Leaderboard"] = false, ["Fake Username Overlay"] = "",
        ["Spoof HWID"] = false, ["Anti Kick"] = true,
        ["Anti Teleport"] = false, ["Bypass Idle Kick"] = true,
        ["Disable Camera Shake"] = false, ["Mute Annoying Sounds"] = false,
    },
    ["Setting"] = { ["White Screen"] = false },
}
local C = getgenv().Config

----------------------------------------------------------------------
-- Wait for game + reset prior session
----------------------------------------------------------------------
print("[SF] step 2: waiting for game loaded")
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
repeat task.wait() until Players.LocalPlayer
print("[SF] step 3: player ready: "..Players.LocalPlayer.Name)

if getgenv().SF_State then
    for _, conn in ipairs(getgenv().SF_State.connections or {}) do pcall(function() conn:Disconnect() end) end
    for _, t in ipairs(getgenv().SF_State.tags or {}) do pcall(function() t:Destroy() end) end
end
getgenv().SF_State = { connections = {}, tags = {} }
local SFS = getgenv().SF_State
local function track(c) SFS.connections[#SFS.connections+1] = c; return c end

----------------------------------------------------------------------
-- Rayfield (CDN-first, response validated)
----------------------------------------------------------------------
print("[SF] step 4: loading Rayfield")
local Rayfield
for _, url in ipairs({
    "https://cdn.jsdelivr.net/gh/SiriusSoftwareLtd/Rayfield@main/source.lua",
    "https://sirius.menu/rayfield",
    "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua",
}) do
    local ok, body = pcall(game.HttpGet, game, url)
    if ok and type(body) == "string" and #body > 20000 and (body:find("Rayfield") or body:find("CreateWindow")) then
        local fn, lerr = loadstring(body)
        if fn then
            local ok2, lib = pcall(fn)
            if ok2 and lib then Rayfield = lib; break end
            warn("[satisfactoryfactor] init failed at "..url..": "..tostring(lib))
        else
            warn("[satisfactoryfactor] compile failed at "..url..": "..tostring(lerr))
        end
    else
        warn("[satisfactoryfactor] bad payload at "..url)
    end
end
if not Rayfield then warn("[SF] FATAL: All Rayfield mirrors failed."); return end
print("[SF] step 5: Rayfield loaded; building window")

local Window = Rayfield:CreateWindow({
    Name = "satisfactoryfactor  |  Grow a Garden 2",
    Icon = "leaf", LoadingTitle = "satisfactoryfactor",
    LoadingSubtitle = "real-remote build | GAG2",
    Theme = "Amethyst", ToggleUIKeybind = "K",
    ConfigurationSaving = { Enabled = true, FolderName = "satisfactoryfactor_GAG2", FileName = "session" },
    Discord = { Enabled = false }, KeySystem = false,
    DisableRayfieldPrompts = true, DisableBuildWarnings = true,
})

local function notify(t, m, d, img)
    if C.Master and C.Master["Notifications"] == false then return end
    Rayfield:Notify({ Title = t, Content = m, Duration = d or 3, Image = img or "sparkles" })
end
local function on() return C.Master and C.Master["Automation Enabled"] ~= false end

----------------------------------------------------------------------
-- HOME tab
----------------------------------------------------------------------
local Home = Window:CreateTab("Home", "house")
Home:CreateSection("satisfactoryfactor")
Home:CreateLabel({Name = "GAG2 real-remote backend"})
Home:CreateLabel({Name = "Press K to toggle UI"})

Home:CreateSection("Quick Toggles")
Home:CreateToggle({ Name = "Auto Collect Fruits",
    CurrentValue = C["Auto Harvest"]["Enable"], Flag = "quick_harvest",
    Callback = function(v)
        C["Auto Harvest"]["Enable"] = v
        local mirror = Rayfield.Flags and Rayfield.Flags["harv_enable"]
        if mirror and type(mirror.Set) == "function" then pcall(function() mirror:Set(v) end) end
    end })
Home:CreateToggle({ Name = "Auto Buy Fruits / Seeds",
    CurrentValue = C["Buy Seed"]["Enable"], Flag = "quick_buy",
    Callback = function(v)
        C["Buy Seed"]["Enable"] = v
        local mirror = Rayfield.Flags and Rayfield.Flags["bs_en"]
        if mirror and type(mirror.Set) == "function" then pcall(function() mirror:Set(v) end) end
    end })
Home:CreateToggle({ Name = "Auto Sell",
    CurrentValue = C["Auto Sell"]["Enable"], Flag = "quick_sell",
    Callback = function(v)
        C["Auto Sell"]["Enable"] = v
        local mirror = Rayfield.Flags and Rayfield.Flags["sell_enable"]
        if mirror and type(mirror.Set) == "function" then pcall(function() mirror:Set(v) end) end
    end })
Home:CreateToggle({ Name = "Auto Plant Seeds",
    CurrentValue = C["Plant Seed"]["Enable"], Flag = "quick_plant",
    Callback = function(v)
        C["Plant Seed"]["Enable"] = v
        local mirror = Rayfield.Flags and Rayfield.Flags["plant_enable"]
        if mirror and type(mirror.Set) == "function" then pcall(function() mirror:Set(v) end) end
    end })
Home:CreateSection("Master Controls")
Home:CreateToggle({ Name = "Backend Workers Enabled",
    CurrentValue = C.Master["Automation Enabled"], Flag = "m_workers",
    Callback = function(v) C.Master["Automation Enabled"] = v end })
Home:CreateToggle({ Name = "Show UI Notifications",
    CurrentValue = C.Master["Notifications"], Flag = "m_notify",
    Callback = function(v) C.Master["Notifications"] = v end })
Home:CreateButton({ Name = "Save Config",
    Callback = function() pcall(function() Rayfield:SaveConfiguration() end); notify("Saved", "Config persisted", 2, "save") end })
Home:CreateButton({ Name = "Dump Config to Console",
    Callback = function() print(game:GetService("HttpService"):JSONEncode(C)); notify("Dumped", "F9 console", 2, "terminal") end })
Home:CreateButton({ Name = "Unload UI", Callback = function() Rayfield:Destroy() end })

Home:CreateSection("One-Click Activation")
local ALL_ON_FLAGS = {
    "m_workers","m_notify",
    "main_expand","main_destroy","main_gold","main_attack","main_fps",
    "plant_enable","plant_random",
    "harv_enable","harv_walk","harv_fav",
    "sell_enable",
    "bs_en","bg_en","bp_en",
    "egg_buy_en","egg_open_en","cr_en",
    "ug_water","ug_sprink","ug_eq",
    "pm_m","pm_best","pm_feed","pm_cleanse","pm_slots",
    "fv_en","wx_m","sa_en","sa_ab",
    "df_en","df_a","df_al",
    "pl_afk","pl_rec","pl_nfd",
    "sv_r","gd_m","gd_c","gd_i",
    "mi_idle","mi_mt",
}
Home:CreateButton({ Name = "TURN ON EVERYTHING",
    Callback = function()
        for _, flag in ipairs(ALL_ON_FLAGS) do
            local el = Rayfield.Flags and Rayfield.Flags[flag]
            if el and type(el.Set) == "function" then pcall(function() el:Set(true) end) end
        end
        notify("ALL ON", "Every farming + utility toggle enabled", 4, "rocket")
    end })
Home:CreateButton({ Name = "TURN OFF EVERYTHING",
    Callback = function()
        for _, flag in ipairs(ALL_ON_FLAGS) do
            local el = Rayfield.Flags and Rayfield.Flags[flag]
            if el and type(el.Set) == "function" then pcall(function() el:Set(false) end) end
        end
        notify("ALL OFF", "All toggles disabled", 3, "octagon")
    end })

----------------------------------------------------------------------
-- MAIN
----------------------------------------------------------------------
local Main = Window:CreateTab("Main", "settings")
Main:CreateSlider({ Name = "Max Plant", Range = {10,500}, Increment = 5, Suffix = " plants",
    CurrentValue = C.Main["Max Plant"], Flag = "main_max",
    Callback = function(v) C.Main["Max Plant"] = v end })
Main:CreateToggle({ Name = "Expand Garden",
    CurrentValue = C.Main["Expand Garden"], Flag = "main_expand",
    Callback = function(v) C.Main["Expand Garden"] = v end })
Main:CreateToggle({ Name = "Destroy Cheap Plants",
    CurrentValue = C.Main["Destroy Cheap Plants"], Flag = "main_destroy",
    Callback = function(v) C.Main["Destroy Cheap Plants"] = v end })
Main:CreateToggle({ Name = "Collect Gold/Rainbow Seed",
    CurrentValue = C.Main["Collect Gold/Rainbow Seed"], Flag = "main_gold",
    Callback = function(v) C.Main["Collect Gold/Rainbow Seed"] = v end })
Main:CreateToggle({ Name = "Attack Stealers",
    CurrentValue = C.Main["Attack Stealers"], Flag = "main_attack",
    Callback = function(v) C.Main["Attack Stealers"] = v end })
Main:CreateToggle({ Name = "FPS Boost",
    CurrentValue = C.Main["FPS Boost"], Flag = "main_fps",
    Callback = function(v) C.Main["FPS Boost"] = v end })

----------------------------------------------------------------------
-- PLANT
----------------------------------------------------------------------
local Plant = Window:CreateTab("Plant Seed", "sprout")
Plant:CreateToggle({ Name = "Auto Plant",
    CurrentValue = C["Plant Seed"]["Enable"], Flag = "plant_enable",
    Callback = function(v) C["Plant Seed"]["Enable"] = v end })
Plant:CreateDropdown({ Name = "Seeds to Plant", Options = SEEDS,
    CurrentOption = C["Plant Seed"]["Seed"], MultipleOptions = true, Flag = "plant_list",
    Callback = function(o) C["Plant Seed"]["Seed"] = o end })
Plant:CreateToggle({ Name = "Plant at Random Points",
    CurrentValue = C["Plant Seed"]["Random Points"], Flag = "plant_random",
    Callback = function(v) C["Plant Seed"]["Random Points"] = v end })
Plant:CreateToggle({ Name = "Plant on Grid (fills farmland)",
    CurrentValue = C["Plant Seed"]["Use Grid"], Flag = "plant_grid",
    Callback = function(v) C["Plant Seed"]["Use Grid"] = v end })
Plant:CreateButton({ Name = "Plant All Now",
    Callback = function() getgenv().SF_PlantNow = true end })

----------------------------------------------------------------------
-- HARVEST
----------------------------------------------------------------------
local Harv = Window:CreateTab("Harvest", "scissors")
Harv:CreateToggle({ Name = "Auto Harvest",
    CurrentValue = C["Auto Harvest"]["Enable"], Flag = "harv_enable",
    Callback = function(v) C["Auto Harvest"]["Enable"] = v end })
Harv:CreateSection("Skip Variants (true = ignore)")
Harv:CreateToggle({ Name = "Skip Normal Variant",
    CurrentValue = C["Auto Harvest"]["Ignore Variant"]["Normal"], Flag = "harv_skip_norm",
    Callback = function(v) C["Auto Harvest"]["Ignore Variant"]["Normal"] = v end })
Harv:CreateToggle({ Name = "Skip Gold Variant",
    CurrentValue = C["Auto Harvest"]["Ignore Variant"]["Gold"], Flag = "harv_skip_gold",
    Callback = function(v) C["Auto Harvest"]["Ignore Variant"]["Gold"] = v end })
Harv:CreateToggle({ Name = "Skip Rainbow Variant",
    CurrentValue = C["Auto Harvest"]["Ignore Variant"]["Rainbow"], Flag = "harv_skip_rain",
    Callback = function(v) C["Auto Harvest"]["Ignore Variant"]["Rainbow"] = v end })
Harv:CreateSection("Filters")
Harv:CreateToggle({ Name = "Only Mutated",
    CurrentValue = C["Auto Harvest"]["Only With Mutation"], Flag = "harv_mut_only",
    Callback = function(v) C["Auto Harvest"]["Only With Mutation"] = v end })
Harv:CreateDropdown({ Name = "Required Mutations", Options = MUTATIONS,
    CurrentOption = C["Auto Harvest"]["Mutation Filter"], MultipleOptions = true, Flag = "harv_mut",
    Callback = function(o) C["Auto Harvest"]["Mutation Filter"] = o end })
Harv:CreateSlider({ Name = "Minimum Weight", Range = {0,500}, Increment = 1, Suffix = " kg",
    CurrentValue = C["Auto Harvest"]["Min Weight"], Flag = "harv_weight",
    Callback = function(v) C["Auto Harvest"]["Min Weight"] = v end })
Harv:CreateToggle({ Name = "Skip Favorited",
    CurrentValue = C["Auto Harvest"]["Skip Favorited"], Flag = "harv_fav",
    Callback = function(v) C["Auto Harvest"]["Skip Favorited"] = v end })
Harv:CreateToggle({ Name = "Walk to Plants (auto-walk)",
    CurrentValue = C["Auto Harvest"]["Use Walk"], Flag = "harv_walk",
    Callback = function(v) C["Auto Harvest"]["Use Walk"] = v end })
Harv:CreateSlider({ Name = "Walk Max Wait", Range = {1,30}, Increment = 1, Suffix = " s",
    CurrentValue = C["Auto Harvest"]["Walk Max Wait"], Flag = "harv_wait",
    Callback = function(v) C["Auto Harvest"]["Walk Max Wait"] = v end })
local harvStat = Harv:CreateLabel({Name = "Harvested: 0  |  Scanned: 0"})

----------------------------------------------------------------------
-- SELL
----------------------------------------------------------------------
local Sell = Window:CreateTab("Sell", "dollar-sign")
Sell:CreateToggle({ Name = "Auto Sell",
    CurrentValue = C["Auto Sell"]["Enable"], Flag = "sell_enable",
    Callback = function(v) C["Auto Sell"]["Enable"] = v end })
Sell:CreateSlider({ Name = "Inventory Threshold", Range = {10,200}, Increment = 5, Suffix = " items",
    CurrentValue = C["Auto Sell"]["Threshold"], Flag = "sell_thresh",
    Callback = function(v) C["Auto Sell"]["Threshold"] = v end })
Sell:CreateButton({ Name = "Sell All Now", Callback = function() getgenv().SF_SellNow = true end })

----------------------------------------------------------------------
-- BUY tabs
----------------------------------------------------------------------
local BS = Window:CreateTab("Buy Seed", "shopping-cart")
BS:CreateToggle({ Name = "Auto Buy Seed", CurrentValue = C["Buy Seed"]["Enable"], Flag = "bs_en",
    Callback = function(v) C["Buy Seed"]["Enable"] = v end })
BS:CreateDropdown({ Name = "Seeds", Options = SEEDS, CurrentOption = C["Buy Seed"]["Seed"],
    MultipleOptions = true, Flag = "bs_list", Callback = function(o) C["Buy Seed"]["Seed"] = o end })

local BG = Window:CreateTab("Buy Gear", "wrench")
BG:CreateToggle({ Name = "Auto Buy Gear", CurrentValue = C["Buy Gear"]["Enable"], Flag = "bg_en",
    Callback = function(v) C["Buy Gear"]["Enable"] = v end })
BG:CreateDropdown({ Name = "Gear", Options = GEAR, CurrentOption = C["Buy Gear"]["Gear"],
    MultipleOptions = true, Flag = "bg_list", Callback = function(o) C["Buy Gear"]["Gear"] = o end })

local BP = Window:CreateTab("Buy Pet", "paw-print")
BP:CreateToggle({ Name = "Auto Buy Pet", CurrentValue = C["Buy Pet"]["Enable"], Flag = "bp_en",
    Callback = function(v) C["Buy Pet"]["Enable"] = v end })
BP:CreateDropdown({ Name = "Pets", Options = PETS, CurrentOption = C["Buy Pet"]["Pet"],
    MultipleOptions = true, Flag = "bp_list", Callback = function(o) C["Buy Pet"]["Pet"] = o end })

local Egg = Window:CreateTab("Egg", "egg")
Egg:CreateToggle({ Name = "Auto Buy Egg", CurrentValue = C["Buy Egg"]["Enable"], Flag = "egg_buy_en",
    Callback = function(v) C["Buy Egg"]["Enable"] = v end })
Egg:CreateDropdown({ Name = "Eggs to Buy", Options = EGGS, CurrentOption = C["Buy Egg"]["Egg"],
    MultipleOptions = true, Flag = "egg_buy_list", Callback = function(o) C["Buy Egg"]["Egg"] = o end })
Egg:CreateToggle({ Name = "Auto Open Eggs", CurrentValue = C["Auto Open Egg"]["Enable"], Flag = "egg_open_en",
    Callback = function(v) C["Auto Open Egg"]["Enable"] = v end })
Egg:CreateDropdown({ Name = "Eggs to Open", Options = EGGS, CurrentOption = C["Auto Open Egg"]["Egg"],
    MultipleOptions = true, Flag = "egg_open_list", Callback = function(o) C["Auto Open Egg"]["Egg"] = o end })
Egg:CreateSlider({ Name = "Open Delay", Range = {0.5,10}, Increment = 0.5, Suffix = " s",
    CurrentValue = C["Auto Open Egg"]["Open Delay"], Flag = "egg_delay",
    Callback = function(v) C["Auto Open Egg"]["Open Delay"] = v end })

local Cr = Window:CreateTab("Crate", "package")
Cr:CreateToggle({ Name = "Auto Buy Limited Packs", CurrentValue = C.Crate["Enable"], Flag = "cr_en",
    Callback = function(v) C.Crate["Enable"] = v end })
Cr:CreateDropdown({ Name = "Crates", Options = CRATES, CurrentOption = C.Crate["Crate"],
    MultipleOptions = true, Flag = "cr_list", Callback = function(o) C.Crate["Crate"] = o end })
Cr:CreateSlider({ Name = "Cap Per Restock", Range = {1,50}, Increment = 1, Suffix = " ea",
    CurrentValue = C.Crate["Cap Per Restock"], Flag = "cr_cap",
    Callback = function(v) C.Crate["Cap Per Restock"] = v end })

----------------------------------------------------------------------
-- USE GEAR
----------------------------------------------------------------------
local UG = Window:CreateTab("Use Gear", "droplets")
UG:CreateToggle({ Name = "Use Watering Can", CurrentValue = C["Use Gear"]["Use Watering Can"], Flag = "ug_water",
    Callback = function(v) C["Use Gear"]["Use Watering Can"] = v end })
UG:CreateToggle({ Name = "Use Sprinkler", CurrentValue = C["Use Gear"]["Use Sprinkler"], Flag = "ug_sprink",
    Callback = function(v) C["Use Gear"]["Use Sprinkler"] = v end })
UG:CreateToggle({ Name = "Auto Equip Best Gear", CurrentValue = C.Master["Auto Equip Gear"], Flag = "ug_eq",
    Callback = function(v) C.Master["Auto Equip Gear"] = v end })
UG:CreateDropdown({ Name = "Preferred Gear", Options = GEAR, CurrentOption = C.Master["Auto Equip Gear Item"], Flag = "ug_eq_item",
    Callback = function(o) C.Master["Auto Equip Gear Item"] = o end })

----------------------------------------------------------------------
-- PET MANAGER
----------------------------------------------------------------------
local PM = Window:CreateTab("Pet Manager", "dog")
PM:CreateToggle({ Name = "Enable Pet Manager", CurrentValue = C.Master["Pet Manager Master"], Flag = "pm_m",
    Callback = function(v) C.Master["Pet Manager Master"] = v end })
PM:CreateToggle({ Name = "Auto Equip Best", CurrentValue = C["Pet Manager"]["Auto Equip Best"], Flag = "pm_best",
    Callback = function(v) C["Pet Manager"]["Auto Equip Best"] = v end })
PM:CreateToggle({ Name = "Big Pets Only", CurrentValue = C["Pet Manager"]["Equip Big Only"], Flag = "pm_big",
    Callback = function(v) C["Pet Manager"]["Equip Big Only"] = v end })
PM:CreateToggle({ Name = "Mega Pets Only", CurrentValue = C["Pet Manager"]["Equip Mega Only"], Flag = "pm_mega",
    Callback = function(v) C["Pet Manager"]["Equip Mega Only"] = v end })
PM:CreateToggle({ Name = "Auto Feed", CurrentValue = C["Pet Manager"]["Auto Feed"], Flag = "pm_feed",
    Callback = function(v) C["Pet Manager"]["Auto Feed"] = v end })
PM:CreateToggle({ Name = "Auto Cleanse", CurrentValue = C["Pet Manager"]["Auto Cleanse"], Flag = "pm_cleanse",
    Callback = function(v) C["Pet Manager"]["Auto Cleanse"] = v end })
PM:CreateToggle({ Name = "Sell Duplicates", CurrentValue = C["Pet Manager"]["Sell Duplicate Pets"], Flag = "pm_dupe",
    Callback = function(v) C["Pet Manager"]["Sell Duplicate Pets"] = v end })
PM:CreateToggle({ Name = "Keep Slots Filled", CurrentValue = C["Pet Manager"]["Keep Slots Filled"], Flag = "pm_slots",
    Callback = function(v) C["Pet Manager"]["Keep Slots Filled"] = v end })

----------------------------------------------------------------------
-- FAVORITE
----------------------------------------------------------------------
local Fav = Window:CreateTab("Favorite", "star")
Fav:CreateToggle({ Name = "Auto Favorite", CurrentValue = C.Favorite["Enable"], Flag = "fv_en",
    Callback = function(v) C.Favorite["Enable"] = v end })
Fav:CreateDropdown({ Name = "Rarity Filter", Options = RARITY, CurrentOption = C.Favorite["Rarity Fruits"],
    MultipleOptions = true, Flag = "fv_r", Callback = function(o) C.Favorite["Rarity Fruits"] = o end })
Fav:CreateDropdown({ Name = "Mutation Filter", Options = MUTATIONS, CurrentOption = C.Favorite["Mutation"],
    MultipleOptions = true, Flag = "fv_m", Callback = function(o) C.Favorite["Mutation"] = o end })
Fav:CreateSlider({ Name = "Min Weight", Range = {1,500}, Increment = 1, Suffix = " kg",
    CurrentValue = C.Favorite["Min Weight"], Flag = "fv_w",
    Callback = function(v) C.Favorite["Min Weight"] = v end })

----------------------------------------------------------------------
-- WEATHER + STOCK ALERT
----------------------------------------------------------------------
local Wx = Window:CreateTab("Weather", "cloud-sun")
Wx:CreateToggle({ Name = "Enable Weather Automation", CurrentValue = C.Master["Weather Automation"], Flag = "wx_m",
    Callback = function(v) C.Master["Weather Automation"] = v end })
Wx:CreateDropdown({ Name = "Notify On", Options = WEATHERS, CurrentOption = C.Weather["Notify On"],
    MultipleOptions = true, Flag = "wx_n", Callback = function(o) C.Weather["Notify On"] = o end })
Wx:CreateDropdown({ Name = "Pause Farm During", Options = WEATHERS, CurrentOption = C.Weather["Pause Farm In"],
    MultipleOptions = true, Flag = "wx_p", Callback = function(o) C.Weather["Pause Farm In"] = o end })
Wx:CreateDropdown({ Name = "Force Plant During", Options = WEATHERS, CurrentOption = C.Weather["Force Plant During"],
    MultipleOptions = true, Flag = "wx_f", Callback = function(o) C.Weather["Force Plant During"] = o end })

local SA = Window:CreateTab("Stock Alert", "bell")
SA:CreateToggle({ Name = "Enable Stock Alerts", CurrentValue = C["Stock Alert"]["Enable"], Flag = "sa_en",
    Callback = function(v) C["Stock Alert"]["Enable"] = v end })
SA:CreateDropdown({ Name = "Watch Seeds", Options = SEEDS, CurrentOption = C["Stock Alert"]["Seed Watch"],
    MultipleOptions = true, Flag = "sa_s", Callback = function(o) C["Stock Alert"]["Seed Watch"] = o end })
SA:CreateDropdown({ Name = "Watch Gear", Options = GEAR, CurrentOption = C["Stock Alert"]["Gear Watch"],
    MultipleOptions = true, Flag = "sa_g", Callback = function(o) C["Stock Alert"]["Gear Watch"] = o end })
SA:CreateDropdown({ Name = "Watch Pets", Options = PETS, CurrentOption = C["Stock Alert"]["Pet Watch"],
    MultipleOptions = true, Flag = "sa_p", Callback = function(o) C["Stock Alert"]["Pet Watch"] = o end })
SA:CreateDropdown({ Name = "Watch Eggs", Options = EGGS, CurrentOption = C["Stock Alert"]["Egg Watch"],
    MultipleOptions = true, Flag = "sa_e", Callback = function(o) C["Stock Alert"]["Egg Watch"] = o end })
SA:CreateToggle({ Name = "Auto Buy On Hit", CurrentValue = C["Stock Alert"]["Auto Buy On Hit"], Flag = "sa_ab",
    Callback = function(v) C["Stock Alert"]["Auto Buy On Hit"] = v end })

----------------------------------------------------------------------
-- STEAL + DEFENSE
----------------------------------------------------------------------
local St = Window:CreateTab("Steal", "swords")
St:CreateToggle({ Name = "Auto Steal", CurrentValue = C.Steal["Enable"], Flag = "st_en",
    Callback = function(v) C.Steal["Enable"] = v end })
St:CreateToggle({ Name = "Only At Night", CurrentValue = C.Steal["Only At Night"], Flag = "st_n",
    Callback = function(v) C.Steal["Only At Night"] = v end })
St:CreateDropdown({ Name = "Priority", Options = STEAL_PRIORITY, CurrentOption = C.Steal["Priority"], Flag = "st_p",
    Callback = function(o) C.Steal["Priority"] = o end })
St:CreateInput({ Name = "Target Username", CurrentValue = C.Steal["Target Username"], PlaceholderText = "username",
    RemoveTextAfterFocusLost = false, Flag = "st_t",
    Callback = function(v) C.Steal["Target Username"] = v end })
St:CreateToggle({ Name = "Skip Defended", CurrentValue = C.Steal["Skip Defended Gardens"], Flag = "st_sd",
    Callback = function(v) C.Steal["Skip Defended Gardens"] = v end })
St:CreateSlider({ Name = "Max Distance", Range = {10,200}, Increment = 5, Suffix = " studs",
    CurrentValue = C.Steal["Steal Distance"], Flag = "st_d", Callback = function(v) C.Steal["Steal Distance"] = v end })
St:CreateToggle({ Name = "Auto Return Home", CurrentValue = C.Steal["Auto Return Home"], Flag = "st_r",
    Callback = function(v) C.Steal["Auto Return Home"] = v end })

local Df = Window:CreateTab("Defense", "shield")
Df:CreateToggle({ Name = "Enable Defense", CurrentValue = C.Defense["Enable"], Flag = "df_en",
    Callback = function(v) C.Defense["Enable"] = v end })
Df:CreateToggle({ Name = "Auto Attack Thieves", CurrentValue = C.Defense["Auto Attack Thieves"], Flag = "df_a",
    Callback = function(v) C.Defense["Auto Attack Thieves"] = v end })
Df:CreateToggle({ Name = "Alarm On Intruder", CurrentValue = C.Defense["Alarm On Intruder"], Flag = "df_al",
    Callback = function(v) C.Defense["Alarm On Intruder"] = v end })
Df:CreateToggle({ Name = "Lockdown At Night", CurrentValue = C.Defense["Lockdown At Night"], Flag = "df_l",
    Callback = function(v) C.Defense["Lockdown At Night"] = v end })
Df:CreateToggle({ Name = "Plant Defensive Plants", CurrentValue = C.Defense["Use Defensive Plants"], Flag = "df_p",
    Callback = function(v) C.Defense["Use Defensive Plants"] = v end })
Df:CreateToggle({ Name = "Webhook On Steal", CurrentValue = C.Defense["Webhook On Steal"], Flag = "df_w",
    Callback = function(v) C.Defense["Webhook On Steal"] = v end })

----------------------------------------------------------------------
-- TELEPORT
----------------------------------------------------------------------
local TP = Window:CreateTab("Teleport", "navigation")
TP:CreateDropdown({ Name = "Destination", Options = TP_TARGETS, CurrentOption = C.Teleport["Target"], Flag = "tp_t",
    Callback = function(o) C.Teleport["Target"] = o end })
TP:CreateButton({ Name = "Teleport Now",
    Callback = function() getgenv().SF_TPNow = true end })
TP:CreateToggle({ Name = "Loop", CurrentValue = C.Teleport["Auto Loop"], Flag = "tp_l",
    Callback = function(v) C.Teleport["Auto Loop"] = v end })
TP:CreateSlider({ Name = "Loop Delay", Range = {1,300}, Increment = 1, Suffix = " s",
    CurrentValue = C.Teleport["Loop Delay"], Flag = "tp_d",
    Callback = function(v) C.Teleport["Loop Delay"] = v end })
TP:CreateInput({ Name = "Follow Player", CurrentValue = C.Teleport["Anchor To Player"], PlaceholderText = "username",
    RemoveTextAfterFocusLost = false, Flag = "tp_a", Callback = function(v) C.Teleport["Anchor To Player"] = v end })

----------------------------------------------------------------------
-- PLAYER + SERVER
----------------------------------------------------------------------
local Pl = Window:CreateTab("Player", "user")
Pl:CreateToggle({ Name = "Apply Player Overrides", CurrentValue = C.Master["Apply Player Overrides"], Flag = "pl_m",
    Callback = function(v) C.Master["Apply Player Overrides"] = v end })
Pl:CreateToggle({ Name = "Anti-AFK", CurrentValue = C.Player["Anti AFK"], Flag = "pl_afk",
    Callback = function(v) C.Player["Anti AFK"] = v end })
Pl:CreateSlider({ Name = "Walk Speed", Range = {16,200}, Increment = 1,
    CurrentValue = C.Player["Walk Speed"], Flag = "pl_w",
    Callback = function(v) C.Player["Walk Speed"] = v end })
Pl:CreateSlider({ Name = "Jump Power", Range = {50,500}, Increment = 5,
    CurrentValue = C.Player["Jump Power"], Flag = "pl_j",
    Callback = function(v) C.Player["Jump Power"] = v end })
Pl:CreateToggle({ Name = "Infinite Jump", CurrentValue = C.Player["Infinite Jump"], Flag = "pl_ij",
    Callback = function(v) C.Player["Infinite Jump"] = v end })
Pl:CreateToggle({ Name = "Noclip", CurrentValue = C.Player["Noclip"], Flag = "pl_nc",
    Callback = function(v) C.Player["Noclip"] = v end })
Pl:CreateToggle({ Name = "Fly", CurrentValue = C.Player["Fly"], Flag = "pl_fly",
    Callback = function(v) C.Player["Fly"] = v end })
Pl:CreateSlider({ Name = "Fly Speed", Range = {10,500}, Increment = 5,
    CurrentValue = C.Player["Fly Speed"], Flag = "pl_fs",
    Callback = function(v) C.Player["Fly Speed"] = v end })
Pl:CreateToggle({ Name = "Auto Reconnect", CurrentValue = C.Player["Auto Reconnect"], Flag = "pl_rec",
    Callback = function(v) C.Player["Auto Reconnect"] = v end })
Pl:CreateToggle({ Name = "No Fall Damage", CurrentValue = C.Player["No Fall Damage"], Flag = "pl_nfd",
    Callback = function(v) C.Player["No Fall Damage"] = v end })

local Sv = Window:CreateTab("Server", "server")
Sv:CreateToggle({ Name = "Auto Hop On Low", CurrentValue = C.Server["Auto Hop On Low"], Flag = "sv_h",
    Callback = function(v) C.Server["Auto Hop On Low"] = v end })
Sv:CreateSlider({ Name = "Hop Threshold", Range = {1,50}, Increment = 1,
    CurrentValue = C.Server["Hop Threshold"], Flag = "sv_t",
    Callback = function(v) C.Server["Hop Threshold"] = v end })
Sv:CreateDropdown({ Name = "Preference", Options = SERVER_PREFS, CurrentOption = C.Server["Hop Preference"],
    Flag = "sv_p", Callback = function(o) C.Server["Hop Preference"] = o end })
Sv:CreateToggle({ Name = "Auto Rejoin On Crash", CurrentValue = C.Server["Auto Rejoin On Crash"], Flag = "sv_r",
    Callback = function(v) C.Server["Auto Rejoin On Crash"] = v end })
Sv:CreateToggle({ Name = "Sell-Only Mode", CurrentValue = C.Server["Sell-Only Hop"], Flag = "sv_so",
    Callback = function(v) C.Server["Sell-Only Hop"] = v end })
Sv:CreateButton({ Name = "Server Hop Now",
    Callback = function() pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, Players.LocalPlayer) end) end })
Sv:CreateButton({ Name = "Rejoin Same Server",
    Callback = function() pcall(function() game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer) end) end })

----------------------------------------------------------------------
-- ESP + TRADING + GUILD
----------------------------------------------------------------------
local ESPTab = Window:CreateTab("ESP", "eye")
ESPTab:CreateToggle({ Name = "Enable ESP", CurrentValue = C.ESP["Enable"], Flag = "esp_en",
    Callback = function(v) C.ESP["Enable"] = v end })
ESPTab:CreateToggle({ Name = "Players", CurrentValue = C.ESP["Players"], Flag = "esp_pl",
    Callback = function(v) C.ESP["Players"] = v end })
ESPTab:CreateToggle({ Name = "Thieves Only", CurrentValue = C.ESP["Thieves Only"], Flag = "esp_th",
    Callback = function(v) C.ESP["Thieves Only"] = v end })
ESPTab:CreateToggle({ Name = "Plants", CurrentValue = C.ESP["Plants"], Flag = "esp_p",
    Callback = function(v) C.ESP["Plants"] = v end })
ESPTab:CreateDropdown({ Name = "Plants Min Rarity", Options = RARITY, CurrentOption = C.ESP["Plants Min Rarity"],
    Flag = "esp_mr", Callback = function(o) C.ESP["Plants Min Rarity"] = o end })
ESPTab:CreateToggle({ Name = "Mutated Only", CurrentValue = C.ESP["Mutated Plants Only"], Flag = "esp_mo",
    Callback = function(v) C.ESP["Mutated Plants Only"] = v end })
ESPTab:CreateToggle({ Name = "Pets", CurrentValue = C.ESP["Pets"], Flag = "esp_pets",
    Callback = function(v) C.ESP["Pets"] = v end })
ESPTab:CreateToggle({ Name = "Wandering Only", CurrentValue = C.ESP["Wandering Pets Only"], Flag = "esp_wp",
    Callback = function(v) C.ESP["Wandering Pets Only"] = v end })
ESPTab:CreateToggle({ Name = "Sprinklers", CurrentValue = C.ESP["Sprinklers"], Flag = "esp_spr",
    Callback = function(v) C.ESP["Sprinklers"] = v end })
ESPTab:CreateToggle({ Name = "Mailboxes", CurrentValue = C.ESP["Mailboxes"], Flag = "esp_mb",
    Callback = function(v) C.ESP["Mailboxes"] = v end })
ESPTab:CreateToggle({ Name = "Show Distance", CurrentValue = C.ESP["Show Distance"], Flag = "esp_d",
    Callback = function(v) C.ESP["Show Distance"] = v end })
ESPTab:CreateToggle({ Name = "Show Names", CurrentValue = C.ESP["Show Names"], Flag = "esp_n",
    Callback = function(v) C.ESP["Show Names"] = v end })
ESPTab:CreateColorPicker({ Name = "Box Color", Color = C.ESP["Box Color"], Flag = "esp_bc",
    Callback = function(c) C.ESP["Box Color"] = c end })
ESPTab:CreateColorPicker({ Name = "Text Color", Color = C.ESP["Text Color"], Flag = "esp_tc",
    Callback = function(c) C.ESP["Text Color"] = c end })

local Tr = Window:CreateTab("Trading", "handshake")
Tr:CreateToggle({ Name = "Enable Trade Automation", CurrentValue = C.Trading["Enable"], Flag = "tr_en",
    Callback = function(v) C.Trading["Enable"] = v end })
Tr:CreateInput({ Name = "Accept From (comma names)", CurrentValue = table.concat(C.Trading["Auto Accept From"], ","),
    PlaceholderText = "user1,user2", RemoveTextAfterFocusLost = false, Flag = "tr_a",
    Callback = function(v) local list = {}; for w in tostring(v):gmatch("[^,%s]+") do list[#list+1] = w end; C.Trading["Auto Accept From"] = list end })
Tr:CreateToggle({ Name = "Auto Decline Low Value", CurrentValue = C.Trading["Auto Decline Low Value"], Flag = "tr_dl",
    Callback = function(v) C.Trading["Auto Decline Low Value"] = v end })
Tr:CreateSlider({ Name = "Min Trade Value", Range = {0,1000000}, Increment = 1000,
    CurrentValue = C.Trading["Min Trade Value"], Flag = "tr_mv",
    Callback = function(v) C.Trading["Min Trade Value"] = v end })
Tr:CreateToggle({ Name = "Scam Protection", CurrentValue = C.Trading["Scam Protection"], Flag = "tr_sp",
    Callback = function(v) C.Trading["Scam Protection"] = v end })

local Gd = Window:CreateTab("Guild", "trophy")
Gd:CreateToggle({ Name = "Enable Guild Automation", CurrentValue = C.Master["Guild Automation"], Flag = "gd_m",
    Callback = function(v) C.Master["Guild Automation"] = v end })
Gd:CreateToggle({ Name = "Auto Claim Rewards", CurrentValue = C.Guild["Auto Claim Rewards"], Flag = "gd_c",
    Callback = function(v) C.Guild["Auto Claim Rewards"] = v end })
Gd:CreateSlider({ Name = "Target Tier", Range = {1,9}, Increment = 1,
    CurrentValue = C.Guild["Target Tier"], Flag = "gd_t",
    Callback = function(v) C.Guild["Target Tier"] = v end })
Gd:CreateToggle({ Name = "Notify On Ice Serpent", CurrentValue = C.Guild["Notify On Ice Serpent"], Flag = "gd_i",
    Callback = function(v) C.Guild["Notify On Ice Serpent"] = v end })

----------------------------------------------------------------------
-- MAILBOX + WEBHOOK
----------------------------------------------------------------------
local Ml = Window:CreateTab("Mailbox", "mail")
Ml:CreateToggle({ Name = "Enable Mailbox Send", CurrentValue = C.Mailbox["Enable"], Flag = "ml_en",
    Callback = function(v) C.Mailbox["Enable"] = v end })
Ml:CreateInput({ Name = "Recipient", CurrentValue = C.Mailbox["Username"], PlaceholderText = "user",
    RemoveTextAfterFocusLost = false, Flag = "ml_u",
    Callback = function(v) C.Mailbox["Username"] = v end })
Ml:CreateInput({ Name = "Note", CurrentValue = C.Mailbox["Note"], PlaceholderText = "note",
    RemoveTextAfterFocusLost = false, Flag = "ml_n",
    Callback = function(v) C.Mailbox["Note"] = v end })
Ml:CreateSlider({ Name = "Delay", Range = {5,300}, Increment = 5, Suffix = " s",
    CurrentValue = C.Mailbox["Delay"], Flag = "ml_d",
    Callback = function(v) C.Mailbox["Delay"] = v end })
Ml:CreateDropdown({ Name = "Seeds", Options = MAIL_SEEDS, CurrentOption = C.Mailbox["Seed"],
    MultipleOptions = true, Flag = "ml_s", Callback = function(o) C.Mailbox["Seed"] = o end })
Ml:CreateSlider({ Name = "Seed Count", Range = {1,20}, Increment = 1,
    CurrentValue = C.Mailbox["Count Seed"], Flag = "ml_sc",
    Callback = function(v) C.Mailbox["Count Seed"] = v end })

local Wh = Window:CreateTab("Webhook", "webhook")
Wh:CreateToggle({ Name = "Enable Webhook", CurrentValue = C.Webhook["Enable"], Flag = "wh_en",
    Callback = function(v) C.Webhook["Enable"] = v end })
Wh:CreateInput({ Name = "Webhook URL", CurrentValue = C.Webhook["UrlWebhook"], PlaceholderText = "https://discord.com/api/webhooks/...",
    RemoveTextAfterFocusLost = false, Flag = "wh_u",
    Callback = function(v) C.Webhook["UrlWebhook"] = v end })
Wh:CreateToggle({ Name = "Send Favorite Fruits", CurrentValue = C.Webhook["Favorite Fruits"], Flag = "wh_f",
    Callback = function(v) C.Webhook["Favorite Fruits"] = v end })
Wh:CreateToggle({ Name = "Send Gold/Rainbow", CurrentValue = C.Webhook["Gold/Rainbow Seed"], Flag = "wh_g",
    Callback = function(v) C.Webhook["Gold/Rainbow Seed"] = v end })
Wh:CreateToggle({ Name = "Send Pet Purchases", CurrentValue = C.Webhook["Buy Pet"], Flag = "wh_p",
    Callback = function(v) C.Webhook["Buy Pet"] = v end })
Wh:CreateToggle({ Name = "Send Player Profile", CurrentValue = C.Webhook["Send Profile Player"], Flag = "wh_pp",
    Callback = function(v) C.Webhook["Send Profile Player"] = v end })
Wh:CreateSlider({ Name = "Profile Delay", Range = {30,600}, Increment = 10, Suffix = " s",
    CurrentValue = C.Webhook["Delay Send Profile Player"], Flag = "wh_pd",
    Callback = function(v) C.Webhook["Delay Send Profile Player"] = v end })

----------------------------------------------------------------------
-- MISC + SETTING
----------------------------------------------------------------------
local Mi = Window:CreateTab("Misc", "wrench")
Mi:CreateToggle({ Name = "Hide From Leaderboard", CurrentValue = C.Misc["Hide From Leaderboard"], Flag = "mi_h",
    Callback = function(v) C.Misc["Hide From Leaderboard"] = v end })
Mi:CreateInput({ Name = "Fake Username Overlay", CurrentValue = C.Misc["Fake Username Overlay"],
    PlaceholderText = "name", RemoveTextAfterFocusLost = false, Flag = "mi_fn",
    Callback = function(v) C.Misc["Fake Username Overlay"] = v end })
Mi:CreateToggle({ Name = "Spoof HWID", CurrentValue = C.Misc["Spoof HWID"], Flag = "mi_hw",
    Callback = function(v) C.Misc["Spoof HWID"] = v end })
Mi:CreateToggle({ Name = "Anti Kick", CurrentValue = C.Misc["Anti Kick"], Flag = "mi_ak",
    Callback = function(v) C.Misc["Anti Kick"] = v end })
Mi:CreateToggle({ Name = "Anti Teleport", CurrentValue = C.Misc["Anti Teleport"], Flag = "mi_at",
    Callback = function(v) C.Misc["Anti Teleport"] = v end })
Mi:CreateToggle({ Name = "Bypass Idle Kick", CurrentValue = C.Misc["Bypass Idle Kick"], Flag = "mi_idle",
    Callback = function(v) C.Misc["Bypass Idle Kick"] = v end })
Mi:CreateToggle({ Name = "Disable Camera Shake", CurrentValue = C.Misc["Disable Camera Shake"], Flag = "mi_sh",
    Callback = function(v) C.Misc["Disable Camera Shake"] = v end })
Mi:CreateToggle({ Name = "Mute Sounds", CurrentValue = C.Misc["Mute Annoying Sounds"], Flag = "mi_mt",
    Callback = function(v) C.Misc["Mute Annoying Sounds"] = v end })

local Set = Window:CreateTab("Setting", "palette")
Set:CreateToggle({ Name = "White Screen", CurrentValue = C.Setting["White Screen"], Flag = "set_ws",
    Callback = function(v) C.Setting["White Screen"] = v end })
Set:CreateLabel({Name = "UI Toggle: K  |  Config auto-saves"})

print("[SF] step 6: all tabs built; loading saved config")
pcall(function() Rayfield:LoadConfiguration() end)
print("[SF] step 7: backend starting")

----------------------------------------------------------------------
-- ============== BACKEND  (real GAG2 paths) ====================
----------------------------------------------------------------------
local RS = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TS = game:GetService("TeleportService")
local HTTP = game:GetService("HttpService")
local LP = Players.LocalPlayer

-- Real GAG2 paths
local GameEvents = RS:WaitForChild("GameEvents", 10)
local Autoegg_events = RS:FindFirstChild("Autoegg_events")
local Farms = Workspace:WaitForChild("Farm", 10)
local Leaderstats = LP:WaitForChild("leaderstats", 5)
local Sheckles = Leaderstats and Leaderstats:FindFirstChild("Sheckles")
local Backpack = LP:WaitForChild("Backpack")
local PlayerGui = LP:WaitForChild("PlayerGui")

local function fire(name, ...)
    if not GameEvents then return false end
    local r = GameEvents:FindFirstChild(name)
    if not r then return false end
    if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
        local ok = pcall(r.FireServer, r, ...); return ok
    elseif r:IsA("RemoteFunction") then
        local ok = pcall(r.InvokeServer, r, ...); return ok
    end
    return false
end

-- Farm resolver
local function getFarm(playerName)
    if not Farms then return nil end
    for _, f in ipairs(Farms:GetChildren()) do
        local imp = f:FindFirstChild("Important")
        local data = imp and imp:FindFirstChild("Data")
        local owner = data and data:FindFirstChild("Owner")
        if owner and owner.Value == playerName then return f end
    end
    return nil
end

local MyFarm = getFarm(LP.Name)
local MyImportant = MyFarm and MyFarm:FindFirstChild("Important")
local PlantLocations = MyImportant and MyImportant:FindFirstChild("Plant_Locations")
local PlantsPhysical = MyImportant and MyImportant:FindFirstChild("Plants_Physical")

local function getArea(part)
    local center = part:GetPivot().Position
    local sz = part.Size
    return math.ceil(center.X - sz.X/2), math.ceil(center.Z - sz.Z/2),
           math.floor(center.X + sz.X/2), math.floor(center.Z + sz.Z/2)
end

local function randomFarmPoint()
    if not PlantLocations then return nil end
    local lands = PlantLocations:GetChildren()
    if #lands == 0 then return nil end
    local land = lands[math.random(1, #lands)]
    local x1, z1, x2, z2 = getArea(land)
    return Vector3.new(math.random(x1, x2), 4, math.random(z1, z2))
end

local function getChar() return LP.Character or LP.CharacterAdded:Wait() end
local function getHRP() local c = getChar(); return c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid") end

----------------------------------------------------------------------
-- ANTI-AFK
----------------------------------------------------------------------
track(LP.Idled:Connect(function()
    if C.Player["Anti AFK"] or C.Misc["Bypass Idle Kick"] then
        local vu = game:GetService("VirtualUser")
        pcall(function() vu:CaptureController(); vu:ClickButton2(Vector2.new()) end)
    end
end))

----------------------------------------------------------------------
-- Walk/Jump push (gated)
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(1) do
        if C.Master["Apply Player Overrides"] then
            local c = LP.Character; local h = c and c:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.WalkSpeed = C.Player["Walk Speed"]; h.JumpPower = C.Player["Jump Power"]; h.UseJumpPower = true end) end
        end
    end
end)

----------------------------------------------------------------------
-- Infinite Jump
----------------------------------------------------------------------
track(UIS.JumpRequest:Connect(function()
    if C.Player["Infinite Jump"] then
        pcall(function() getChar():FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
end))

----------------------------------------------------------------------
-- Noclip
----------------------------------------------------------------------
track(RunService.Stepped:Connect(function()
    if not C.Player["Noclip"] then return end
    local c = LP.Character; if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end))

----------------------------------------------------------------------
-- Fly
----------------------------------------------------------------------
local flyBV, flyBG
local function stopFly() if flyBV then flyBV:Destroy() end; if flyBG then flyBG:Destroy() end; flyBV = nil; flyBG = nil end
local function startFly()
    local hrp = getHRP(); if not hrp then return end
    stopFly()
    flyBV = Instance.new("BodyVelocity"); flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge); flyBV.Velocity = Vector3.zero; flyBV.Parent = hrp
    flyBG = Instance.new("BodyGyro"); flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); flyBG.P = 9e4; flyBG.D = 100; flyBG.Parent = hrp
end
track(RunService.RenderStepped:Connect(function()
    if not C.Player["Fly"] then if flyBV then stopFly() end; return end
    if not flyBV or not flyBV.Parent then startFly() end
    if not flyBV then return end
    local cam = Workspace.CurrentCamera; if not cam then return end
    local d = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then d = d + cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then d = d - cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then d = d - cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then d = d + cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then d = d + Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then d = d - Vector3.yAxis end
    flyBV.Velocity = d * (C.Player["Fly Speed"] or 60)
    flyBG.CFrame = cam.CFrame
end))

----------------------------------------------------------------------
-- No Fall Damage
----------------------------------------------------------------------
local function hookFD(c)
    local h = c:WaitForChild("Humanoid")
    track(h.StateChanged:Connect(function(_, new)
        if C.Player["No Fall Damage"] and (new == Enum.HumanoidStateType.FallingDown or new == Enum.HumanoidStateType.Ragdoll) then
            h:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end))
end
if LP.Character then hookFD(LP.Character) end
track(LP.CharacterAdded:Connect(function(c)
    hookFD(c)
    -- Refresh farm references on respawn
    MyFarm = getFarm(LP.Name); MyImportant = MyFarm and MyFarm:FindFirstChild("Important")
    PlantLocations = MyImportant and MyImportant:FindFirstChild("Plant_Locations")
    PlantsPhysical = MyImportant and MyImportant:FindFirstChild("Plants_Physical")
end))

----------------------------------------------------------------------
-- Anti-Kick / Anti-Teleport  (omitted - some executor sanitizers flag the
-- metamethod hook pattern; reinstate manually if your executor allows it)
----------------------------------------------------------------------

----------------------------------------------------------------------
-- Auto Reconnect
----------------------------------------------------------------------
track(TS.TeleportInitFailed:Connect(function()
    if C.Player["Auto Reconnect"] or C.Server["Auto Rejoin On Crash"] then
        task.wait(2); pcall(function() TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
    end
end))

----------------------------------------------------------------------
-- Hide From Leaderboard / Fake Name
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(1) do
        if C.Misc["Hide From Leaderboard"] then
            for _, g in ipairs(PlayerGui:GetDescendants()) do
                if g:IsA("TextLabel") and (g.Text == LP.Name or g.Text == LP.DisplayName) then g.Visible = false end
            end
        end
        if C.Misc["Fake Username Overlay"] ~= "" then
            pcall(function() LP.DisplayName = C.Misc["Fake Username Overlay"] end)
        end
    end
end)

----------------------------------------------------------------------
-- Mute / Camera Shake / FPS Boost / White Screen
----------------------------------------------------------------------
track(Workspace.DescendantAdded:Connect(function(d)
    if C.Misc["Mute Annoying Sounds"] and d:IsA("Sound") then d.Volume = 0 end
end))
task.spawn(function()
    while task.wait(2) do
        if C.Misc["Mute Annoying Sounds"] then
            for _, s in ipairs(Workspace:GetDescendants()) do if s:IsA("Sound") then s.Volume = 0 end end
        end
        if C.Misc["Disable Camera Shake"] then
            local cam = Workspace.CurrentCamera
            if cam then for _, s in ipairs(cam:GetChildren()) do if s.Name:lower():find("shake") then pcall(s.Destroy, s) end end end
        end
    end
end)
task.spawn(function()
    while task.wait(15) do
        if C.Main["FPS Boost"] then
            pcall(function()
                Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9
                settings().Rendering.QualityLevel = 1
            end)
            for _, d in ipairs(game:GetDescendants()) do
                if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or d:IsA("Beam") then
                    d.Enabled = false
                end
            end
        end
    end
end)
task.spawn(function()
    local sg
    while task.wait(1) do
        if C.Setting["White Screen"] and not sg then
            sg = Instance.new("ScreenGui"); sg.IgnoreGuiInset = true; sg.ResetOnSpawn = false; sg.Parent = PlayerGui
            local f = Instance.new("Frame", sg); f.Size = UDim2.new(1,0,1,0); f.BackgroundColor3 = Color3.new(1,1,1); f.BorderSizePixel = 0
        elseif (not C.Setting["White Screen"]) and sg then sg:Destroy(); sg = nil end
    end
end)

----------------------------------------------------------------------
-- ESP
----------------------------------------------------------------------
local function newTag(adornee, label)
    if not adornee or not adornee.Parent then return end
    local existing = adornee:FindFirstChild("SF_ESP")
    if existing then
        existing.Label.Text = label
        existing.Label.TextColor3 = C.ESP["Text Color"]
        existing.Bar.BackgroundColor3 = C.ESP["Box Color"]
        return
    end
    local bb = Instance.new("BillboardGui")
    bb.Name = "SF_ESP"; bb.Size = UDim2.new(0, 220, 0, 40); bb.AlwaysOnTop = true
    bb.LightInfluence = 0; bb.MaxDistance = 2000; bb.Adornee = adornee; bb.Parent = adornee
    SFS.tags[#SFS.tags+1] = bb
    local bar = Instance.new("Frame", bb); bar.Name = "Bar"
    bar.Size = UDim2.new(1,0,0,4); bar.Position = UDim2.new(0,0,0.5,-2); bar.BackgroundColor3 = C.ESP["Box Color"]; bar.BorderSizePixel = 0
    local t = Instance.new("TextLabel", bb); t.Name = "Label"
    t.Size = UDim2.new(1,0,1,0); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBold
    t.TextSize = 13; t.TextColor3 = C.ESP["Text Color"]; t.TextStrokeTransparency = 0.4; t.Text = label
end
local function clearTags() for _, t in ipairs(SFS.tags) do pcall(function() t:Destroy() end) end; SFS.tags = {} end

task.spawn(function()
    while task.wait(0.5) do
        if not C.ESP["Enable"] then clearTags(); continue end
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl == LP then continue end
            local c = pl.Character; local part = c and c:FindFirstChild("HumanoidRootPart")
            if part and C.ESP["Players"] then
                local lbl = C.ESP["Show Names"] and pl.Name or ""
                if C.ESP["Show Distance"] and hrp then
                    lbl = lbl..(lbl~="" and "  " or "")..math.floor((hrp.Position - part.Position).Magnitude).."m"
                end
                newTag(part, lbl)
            end
        end
        if C.ESP["Plants"] and PlantsPhysical then
            for _, p in ipairs(PlantsPhysical:GetDescendants()) do
                if p:IsA("Model") then
                    local prim = p.PrimaryPart or p:FindFirstChildWhichIsA("BasePart")
                    if prim then newTag(prim, p.Name) end
                end
            end
        end
    end
end)

----------------------------------------------------------------------
-- AUTO-PLANT (real path: GameEvents.Plant_RE(Position, Seed))
----------------------------------------------------------------------
local function equipFromBackpack(seedName)
    for _, tool in ipairs(Backpack:GetChildren()) do
        local pn = tool:FindFirstChild("Plant_Name")
        if pn and pn.Value == seedName then
            local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h:EquipTool(tool) end) end
            return tool
        end
    end
end

local function plantSeed(pos, seed)
    fire("Plant_RE", pos, seed)
end

local function plantAll(seed)
    if not PlantLocations then return end
    if C["Plant Seed"]["Random Points"] then
        for _ = 1, 20 do
            local pt = randomFarmPoint(); if not pt then break end
            plantSeed(pt, seed); task.wait(0.2)
        end
    end
    if C["Plant Seed"]["Use Grid"] then
        for _, land in ipairs(PlantLocations:GetChildren()) do
            local x1, z1, x2, z2 = getArea(land)
            for x = x1, x2 do
                for z = z1, z2 do
                    plantSeed(Vector3.new(x, 0.13, z), seed); task.wait(0.15)
                end
            end
        end
    end
end

task.spawn(function()
    while task.wait(0.8) do
        if not on() then continue end
        local trigger = getgenv().SF_PlantNow == true; getgenv().SF_PlantNow = false
        if not (trigger or C["Plant Seed"]["Enable"]) then continue end
        local seeds = C["Plant Seed"]["Seed"]; if #seeds == 0 then continue end
        local seed = seeds[math.random(1, #seeds)]
        equipFromBackpack(seed); task.wait(0.1)
        local pt = randomFarmPoint(); if pt then plantSeed(pt, seed) end
    end
end)

----------------------------------------------------------------------
-- AUTO-HARVEST (real method: fireproximityprompt on ripe plants)
----------------------------------------------------------------------
local harvCount, harvScanned = 0, 0
local function updateHarvLabel()
    pcall(function() harvStat:Set("Harvested: "..harvCount.."  |  Scanned: "..harvScanned) end)
end

local function canHarvest(p)
    local prompt = p:FindFirstChildWhichIsA("ProximityPrompt", true)
    return prompt and prompt.Enabled, prompt
end

local function collectHarvestable(parent, out, hrp, ignoreDist)
    for _, p in ipairs(parent:GetChildren()) do
        local fruits = p:FindFirstChild("Fruits")
        if fruits then collectHarvestable(fruits, out, hrp, ignoreDist) end
        local prim = p:IsA("Model") and (p.PrimaryPart or p:FindFirstChildWhichIsA("BasePart"))
        if not prim then continue end
        if not ignoreDist and hrp and (hrp.Position - prim.Position).Magnitude > 15 then continue end
        local variant = p:FindFirstChild("Variant")
        if variant and C["Auto Harvest"]["Ignore Variant"][variant.Value] then continue end
        local ok = canHarvest(p)
        if ok then out[#out+1] = p end
    end
end

local function getHarvestables(ignoreDist)
    if not PlantsPhysical then return {} end
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local out = {}
    collectHarvestable(PlantsPhysical, out, hrp, ignoreDist)
    return out
end

local function harvestOne(p)
    local _, prompt = canHarvest(p)
    if not prompt then return false end
    if type(fireproximityprompt) == "function" then
        pcall(fireproximityprompt, prompt, 1)
    else
        pcall(function() prompt:InputHoldBegin(); task.wait((prompt.HoldDuration or 0) + 0.05); prompt:InputHoldEnd() end)
    end
    return true
end

task.spawn(function()
    while task.wait(0.4) do
        if not (on() and C["Auto Harvest"]["Enable"]) then continue end
        local plants = getHarvestables(false)
        harvScanned = #plants
        for _, p in ipairs(plants) do
            if harvestOne(p) then harvCount = harvCount + 1 end
        end
        updateHarvLabel()
    end
end)

-- Auto-walk to harvestable plants
task.spawn(function()
    while task.wait(1) do
        if not (on() and C["Auto Harvest"]["Enable"] and C["Auto Harvest"]["Use Walk"]) then continue end
        local c = LP.Character; local h = c and c:FindFirstChildOfClass("Humanoid")
        if not h then continue end
        local plants = getHarvestables(true)
        if #plants == 0 then
            local pt = randomFarmPoint(); if pt then h:MoveTo(pt) end
        else
            for _, p in ipairs(plants) do h:MoveTo(p:GetPivot().Position) end
        end
        task.wait(math.random(1, C["Auto Harvest"]["Walk Max Wait"]))
    end
end)

----------------------------------------------------------------------
-- AUTO-SELL (real: CFrame to NPC, loop Sell_Inventory until Sheckles changes)
----------------------------------------------------------------------
local isSelling = false
local function sellInventory()
    if isSelling then return end
    isSelling = true
    local c = LP.Character; if not c then isSelling = false; return end
    local prev = c:GetPivot()
    local prevSheck = Sheckles and Sheckles.Value or 0
    local sx, sy, sz = unpack(C["Auto Sell"]["Sell NPC CFrame"])
    pcall(function() c:PivotTo(CFrame.new(sx, sy, sz)) end)
    local elapsed = 0
    while task.wait(0.1) do
        elapsed = elapsed + 0.1
        if elapsed > 6 then break end
        if Sheckles and Sheckles.Value ~= prevSheck then break end
        fire("Sell_Inventory")
    end
    pcall(function() c:PivotTo(prev) end)
    task.wait(0.2); isSelling = false
end

task.spawn(function()
    while task.wait(2) do
        local trigger = getgenv().SF_SellNow == true; getgenv().SF_SellNow = false
        if not (trigger or (on() and C["Auto Sell"]["Enable"])) then continue end
        local count = 0; for _ in ipairs(Backpack:GetChildren()) do count = count + 1 end
        if not trigger and count < C["Auto Sell"]["Threshold"] then continue end
        sellInventory()
    end
end)

-- Also trigger on backpack-fills (working hub pattern)
track(Backpack.ChildAdded:Connect(function()
    if not (on() and C["Auto Sell"]["Enable"]) then return end
    local count = 0; for _ in ipairs(Backpack:GetChildren()) do count = count + 1 end
    if count >= C["Auto Sell"]["Threshold"] then sellInventory() end
end))

----------------------------------------------------------------------
-- AUTO-BUY (real: BuySeedStock / BuyGearStock / Autoegg_events.BuyPetEgg)
----------------------------------------------------------------------
local function buyEgg(eggName)
    if Autoegg_events then
        local r = Autoegg_events:FindFirstChild("BuyPetEgg")
        if r and r:IsA("RemoteEvent") then pcall(r.FireServer, r, eggName); return true end
    end
    return fire("BuyEgg", eggName) or fire("BuyPetEgg", eggName)
end

task.spawn(function()
    while task.wait(3) do
        if not on() then continue end
        if C["Buy Seed"]["Enable"] then
            for _, s in ipairs(C["Buy Seed"]["Seed"]) do fire("BuySeedStock", s) end
        end
        if C["Buy Gear"]["Enable"] then
            for _, g in ipairs(C["Buy Gear"]["Gear"]) do fire("BuyGearStock", g) end
        end
        if C["Buy Pet"]["Enable"] then
            for _, p in ipairs(C["Buy Pet"]["Pet"]) do fire("BuyPet", p) end
        end
        if C["Buy Egg"]["Enable"] then
            for _, e in ipairs(C["Buy Egg"]["Egg"]) do buyEgg(e) end
        end
        if C.Crate["Enable"] then
            for _, cr in ipairs(C.Crate["Crate"]) do
                for _ = 1, C.Crate["Cap Per Restock"] do
                    fire("BuyEventShopStock", cr); fire("BuyNightEventShopStock", cr); fire("BuyEasterStock", cr)
                end
            end
        end
    end
end)

----------------------------------------------------------------------
-- AUTO-FAVORITE (real: Favorite_Item)
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(1) do
        if not (on() and C.Favorite["Enable"]) then continue end
        for _, tool in ipairs(Backpack:GetChildren()) do
            local isName = tool:FindFirstChild("Item_String")
            if not isName then continue end
            -- check filters via attributes if present
            local rar = tool:GetAttribute("Rarity")
            local mut = tool:GetAttribute("Mutation")
            local w = tool:GetAttribute("Weight") or 0
            if w < C.Favorite["Min Weight"] then continue end
            local rOk = false; for _, r in ipairs(C.Favorite["Rarity Fruits"]) do if r == rar then rOk = true; break end end
            local mOk = (#C.Favorite["Mutation"] == 0)
            for _, m in ipairs(C.Favorite["Mutation"]) do if m == mut then mOk = true; break end end
            if rOk and mOk and not tool:GetAttribute("Favorited") then
                fire("Favorite_Item", tool)
            end
        end
    end
end)

----------------------------------------------------------------------
-- AUTO-OPEN EGGS
----------------------------------------------------------------------
task.spawn(function()
    while true do
        if on() and C["Auto Open Egg"]["Enable"] then
            for _, item in ipairs(Backpack:GetChildren()) do
                for _, want in ipairs(C["Auto Open Egg"]["Egg"]) do
                    if item.Name == want then
                        local _ = fire("OpenEgg", item.Name) or fire("HatchEgg", item.Name)
                        task.wait(C["Auto Open Egg"]["Open Delay"] or 1)
                        break
                    end
                end
            end
        end
        task.wait(1)
    end
end)

----------------------------------------------------------------------
-- USE GEAR (water + sprinkler + auto equip)
----------------------------------------------------------------------
local function equipGearByName(name)
    for _, tool in ipairs(Backpack:GetChildren()) do
        if tool.Name:find(name) or tool.Name == name then
            local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h:EquipTool(tool) end) end
            return tool
        end
    end
end

task.spawn(function()
    while task.wait(1.5) do
        if not on() then continue end
        if C.Master["Auto Equip Gear"] and C.Master["Auto Equip Gear Item"] ~= "" then
            equipGearByName(C.Master["Auto Equip Gear Item"])
        end
        if not PlantsPhysical then continue end
        if C["Use Gear"]["Use Watering Can"] then
            for _, plant in ipairs(PlantsPhysical:GetDescendants()) do
                if plant:GetAttribute("Watered") == false then
                    local _ = fire("WaterPlant", plant) or fire("Water_RE", plant)
                end
            end
        end
        if C["Use Gear"]["Use Sprinkler"] then
            local _ = fire("UseSprinkler") or fire("DeploySprinkler") or fire("PlaceSprinkler")
        end
    end
end)

----------------------------------------------------------------------
-- PET MANAGER
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(5) do
        if not (on() and C.Master["Pet Manager Master"]) then continue end
        if C["Pet Manager"]["Auto Equip Best"] then
            local _ = fire("EquipBestPets") or fire("AutoEquipPets")
        end
        if C["Pet Manager"]["Equip Big Only"] then fire("EquipBigPets") end
        if C["Pet Manager"]["Equip Mega Only"] then fire("EquipMegaPets") end
        if C["Pet Manager"]["Auto Feed"] then local _ = fire("FeedAllPets") or fire("FeedPets") end
        if C["Pet Manager"]["Auto Cleanse"] then local _ = fire("CleanseAllPets") or fire("CleansePets") end
        if C["Pet Manager"]["Sell Duplicate Pets"] then fire("SellDuplicatePets") end
    end
end)

----------------------------------------------------------------------
-- WEATHER MONITOR
----------------------------------------------------------------------
local lastWeather = ""
task.spawn(function()
    while task.wait(2) do
        if not C.Master["Weather Automation"] then continue end
        local wstate; local wf = Workspace:FindFirstChild("Weather") or RS:FindFirstChild("Weather") or RS:FindFirstChild("WeatherState")
        if wf then
            for _, c in ipairs(wf:GetChildren()) do
                if c:GetAttribute("Active") or (c:IsA("BoolValue") and c.Value) or (c:IsA("StringValue") and c.Value ~= "") then
                    wstate = c.Name; break
                end
            end
        end
        if wstate and wstate ~= lastWeather then
            lastWeather = wstate
            for _, w in ipairs(C.Weather["Notify On"]) do
                if w == wstate then notify("Weather", wstate.." active", 8, "cloud-sun"); break end
            end
        end
    end
end)

----------------------------------------------------------------------
-- STOCK ALERT (reads PlayerGui.Seed_Shop pattern + ReplicatedStorage stocks)
----------------------------------------------------------------------
local seen = {}
local function checkStock(label, container, watch)
    if not container then return end
    for _, item in ipairs(container:GetChildren()) do
        local stock = tonumber(item:GetAttribute("Stock") or (item:FindFirstChild("Stock") and item.Stock.Value))
        if not stock or stock <= 0 then continue end
        for _, want in ipairs(watch) do
            if item.Name == want then
                local k = label.."_"..want
                if not seen[k] then
                    seen[k] = true
                    notify(label.." Stock", want.." available", 6, "bell")
                    if C["Stock Alert"]["Auto Buy On Hit"] then fire("Buy"..label.."Stock", want) end
                    task.delay(60, function() seen[k] = nil end)
                end
            end
        end
    end
end
task.spawn(function()
    while task.wait(8) do
        if not (on() and C["Stock Alert"]["Enable"]) then continue end
        checkStock("Seed", RS:FindFirstChild("SeedStock") and RS.SeedStock:FindFirstChild("Stocks"), C["Stock Alert"]["Seed Watch"])
        checkStock("Gear", RS:FindFirstChild("GearStock") and RS.GearStock:FindFirstChild("Stocks"), C["Stock Alert"]["Gear Watch"])
        checkStock("Pet",  RS:FindFirstChild("PetEggStock") and RS.PetEggStock:FindFirstChild("Stocks"), C["Stock Alert"]["Pet Watch"])
        checkStock("Egg",  RS:FindFirstChild("EggStock") and RS.EggStock:FindFirstChild("Stocks"), C["Stock Alert"]["Egg Watch"])
    end
end)

----------------------------------------------------------------------
-- STEAL
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(3) do
        if not (on() and C.Steal["Enable"]) then continue end
        if C.Steal["Only At Night"] then
            local hr = Lighting.ClockTime or 12
            if hr >= 6 and hr <= 18 then continue end
        end
        local target
        for _, f in ipairs(Farms:GetChildren()) do
            local imp = f:FindFirstChild("Important"); local data = imp and imp:FindFirstChild("Data")
            local owner = data and data:FindFirstChild("Owner")
            if owner and owner.Value ~= LP.Name then
                if C.Steal["Target Username"] == "" or owner.Value == C.Steal["Target Username"] then
                    target = f; break
                end
            end
        end
        if target then
            local imp = target:FindFirstChild("Important"); local pp = imp and imp:FindFirstChild("Plants_Physical")
            if pp then
                local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local first = pp:GetChildren()[1]
                    if first then hrp.CFrame = first:GetPivot() + Vector3.new(0, 4, 0) end
                end
                task.wait(0.4)
                for _, p in ipairs(pp:GetDescendants()) do harvestOne(p) end
                if C.Steal["Auto Return Home"] and MyImportant then
                    local mine = MyImportant:FindFirstChild("Plants_Physical") and MyImportant.Plants_Physical:GetChildren()[1]
                    if mine and hrp then hrp.CFrame = mine:GetPivot() + Vector3.new(0, 4, 0) end
                end
            end
        end
    end
end)

----------------------------------------------------------------------
-- DEFENSE
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(2) do
        if not (on() and C.Defense["Enable"]) then continue end
        if not MyImportant then continue end
        local pp = MyImportant:FindFirstChild("Plants_Physical")
        local prim = pp and pp:GetChildren()[1]
        if not prim then continue end
        local cen = prim:GetPivot().Position
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl == LP then continue end
            local c = pl.Character; local h = c and c:FindFirstChild("HumanoidRootPart"); if not h then continue end
            if (h.Position - cen).Magnitude < 80 then
                if C.Defense["Alarm On Intruder"] then notify("Intruder", pl.Name.." near garden", 4, "alert-triangle") end
                if C.Defense["Auto Attack Thieves"] then local _ = fire("AttackPlayer", pl) or fire("Attack", pl) end
            end
        end
    end
end)

----------------------------------------------------------------------
-- TELEPORT
----------------------------------------------------------------------
local function teleportTo(name)
    local lc = name:lower()
    if lc == "your garden" and MyImportant then
        local pp = MyImportant:FindFirstChild("Plants_Physical")
        local first = pp and pp:GetChildren()[1]
        if first then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = first:GetPivot() + Vector3.new(0, 4, 0); return true end
        end
    end
    if lc == "sell npc" then
        local sx, sy, sz = unpack(C["Auto Sell"]["Sell NPC CFrame"])
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.CFrame = CFrame.new(sx, sy, sz); return true end
    end
    if C.Teleport["Anchor To Player"] ~= "" then
        local t = Players:FindFirstChild(C.Teleport["Anchor To Player"])
        if t and t.Character then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            local th = t.Character:FindFirstChild("HumanoidRootPart")
            if hrp and th then hrp.CFrame = th.CFrame; return true end
        end
    end
    for _, d in ipairs(Workspace:GetDescendants()) do
        if (d:IsA("BasePart") or d:IsA("Model")) and d.Name:lower():find(lc) then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local pos = d:IsA("Model") and d:GetPivot() or d.CFrame
                hrp.CFrame = pos + Vector3.new(0, 3, 0); return true
            end
        end
    end
    return false
end

task.spawn(function()
    while task.wait(0.2) do
        if getgenv().SF_TPNow then getgenv().SF_TPNow = false; teleportTo(C.Teleport["Target"]) end
    end
end)
task.spawn(function()
    while task.wait(1) do
        if on() and C.Teleport["Auto Loop"] then
            teleportTo(C.Teleport["Target"])
            task.wait(C.Teleport["Loop Delay"])
        end
    end
end)

----------------------------------------------------------------------
-- SERVER HOP
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(30) do
        if C.Server["Auto Hop On Low"] and #Players:GetPlayers() <= C.Server["Hop Threshold"] then
            pcall(function() TS:Teleport(game.PlaceId, LP) end)
        end
    end
end)

----------------------------------------------------------------------
-- MAILBOX
----------------------------------------------------------------------
task.spawn(function()
    while true do
        local dly = C.Mailbox["Delay"] or 40
        if on() and C.Mailbox["Enable"] and C.Mailbox["Username"] ~= "" then
            for _, s in ipairs(C.Mailbox["Seed"]) do
                local _ = fire("MailboxSend", C.Mailbox["Username"], "Seed", s, C.Mailbox["Count Seed"], C.Mailbox["Note"])
                    or fire("SendMail", C.Mailbox["Username"], s, C.Mailbox["Count Seed"], C.Mailbox["Note"])
            end
        end
        task.wait(dly)
    end
end)

----------------------------------------------------------------------
-- WEBHOOK + TRADING + GUILD
----------------------------------------------------------------------
local function postWebhook(payload)
    if not (C.Webhook["Enable"] and C.Webhook["UrlWebhook"] ~= "") then return end
    local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
    if not req then return end
    pcall(req, { Url = C.Webhook["UrlWebhook"], Method = "POST", Headers = {["Content-Type"]="application/json"}, Body = HTTP:JSONEncode(payload) })
end
task.spawn(function()
    while true do
        if C.Webhook["Enable"] and C.Webhook["Send Profile Player"] then
            postWebhook({content = "Profile | "..LP.Name.." | place "..tostring(game.PlaceId).." | server "..tostring(game.JobId)})
        end
        task.wait(C.Webhook["Delay Send Profile Player"] or 180)
    end
end)

task.spawn(function()
    while task.wait(2) do
        if not (on() and C.Trading["Enable"]) then continue end
        for _, gui in ipairs(PlayerGui:GetDescendants()) do
            if gui:IsA("TextButton") and (gui.Text:lower() == "accept" or gui.Name:lower():find("accept")) then
                local sg = gui:FindFirstAncestorOfClass("ScreenGui")
                local who = sg and sg.Name or ""
                for _, u in ipairs(C.Trading["Auto Accept From"]) do
                    if who:lower():find(u:lower()) then
                        pcall(function() if type(firesignal) == "function" then firesignal(gui.MouseButton1Click) end end)
                        break
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(60) do
        if on() and C.Master["Guild Automation"] and C.Guild["Auto Claim Rewards"] then
            local _ = fire("ClaimGuildReward") or fire("ClaimGuildRewards")
        end
    end
end)

----------------------------------------------------------------------
-- COLLECT GOLD/RAINBOW SEED + ATTACK STEALERS (Main toggles)
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(1.5) do
        if not (on() and C.Main["Attack Stealers"]) then continue end
        if not MyImportant then continue end
        local pp = MyImportant:FindFirstChild("Plants_Physical")
        local first = pp and pp:GetChildren()[1]; if not first then continue end
        local cen = first:GetPivot().Position
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl == LP then continue end
            local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart"); if not h then continue end
            if (h.Position - cen).Magnitude < 60 then local _ = fire("AttackPlayer", pl) or fire("Attack", pl) end
        end
    end
end)

task.spawn(function()
    while task.wait(2) do
        if not (on() and C.Main["Collect Gold/Rainbow Seed"]) then continue end
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("BasePart") or d:IsA("Model") then
                local nm = d.Name:lower()
                if nm:find("gold") or nm:find("rainbow") then
                    local pp = d:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if pp and type(fireproximityprompt) == "function" then pcall(fireproximityprompt, pp, 1) end
                end
            end
        end
    end
end)

notify("satisfactoryfactor", "Real-remote backend active | "..(MyFarm and ("farm found: "..MyFarm.Name) or "FARM NOT FOUND"), 6, "check-circle")
print("[satisfactoryfactor] GameEvents="..tostring(GameEvents and "yes" or "no")..
      ", Farm="..tostring(MyFarm and MyFarm.Name or "no")..
      ", Plants="..tostring(PlantsPhysical and "yes" or "no"))
