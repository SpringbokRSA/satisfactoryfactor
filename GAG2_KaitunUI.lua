-- satisfactoryfactor — Grow a Garden 2 full UI + working backend
-- Owns getgenv().Config and runs the worker loops that consume it.
-- Kaitun loader is optional; the backend in this file does the work.

----------------------------------------------------------------------
-- KAITUN LOADER (optional fallback)
----------------------------------------------------------------------
local KAITUN_URL = "https://raw.githubusercontent.com/Dev-BlueX/REPLACE_ME/refs/heads/main/KaitunGag2.lua"

----------------------------------------------------------------------
-- Roster data
----------------------------------------------------------------------
local SEEDS = {
    "Bamboo","Blueberry","Apple","Tomato","Banana","Sunflower","Corn","Mushroom",
    "Cherry","Mango","Grape","Coconut","Cactus","Baby Cactus","Pomegranate","Pineapple",
    "Dragon Fruit","Poison Apple","Moon Bloom","Poison Ivy","Ghost Pepper","Venus Fly Trap",
    "Dragon's Breath","Carrot","Tulip","Strawberry","Acorn","Lotus","Beanstalk","Thorn Rose",
    "Pumpkin","Horned Melon","Glow Mushroom","Watermelon","Pepper","Durian","Lychee","Avocado",
    "Lavender","Nightshade","Sugarcane","Eggplant","Soul Fruit","Celestial Bloom",
}
local GEAR = {
    "Common Watering Can","Common Sprinkler","Uncommon Sprinkler","Rare Sprinkler",
    "Legendary Sprinkler","Super Watering Can","Super Sprinkler","Godly Sprinkler",
    "Master Sprinkler","Teleporter","Rainbow Carpet","Trowel","Shovel","Lightning Rod",
    "Honey Sprinkler","Tanning Mirror","Cleansing Pet Shard","Magnifying Glass",
    "Favorite Tool","Harvest Tool",
}
local PETS = {
    "IceSerpent","Raccoon","Unicorn","GoldenDragonfly","BlackDragon","Monkey","Bee","Robin",
    "QueenBee","HoneyBee","FireDragon","Phoenix","Griffin","Cat","Dog","Owl","Rooster",
    "Cow","Pig","Sheep","Capybara","Bear","Panda","Snail","Butterfly","Hamster",
    "RedFox","WhiteTiger","Lion","Elephant","Giraffe","Wolf",
}
local EGGS = {
    "Common Egg","Uncommon Egg","Rare Egg","Legendary Egg","Mythic Egg","Bug Egg",
    "Night Egg","Premium Egg","Bee Egg","Anti-Bee Egg","Paradise Egg","Oasis Egg",
    "Exotic Egg","Dragon Egg","Celestial Egg","Honey Egg",
}
local CRATES = {
    "Ghost Pepper Pack","Honey Pack","Mythic Pack","Star Pack","Lunar Pack",
    "Aurora Pack","Tropical Pack","Frost Pack",
}
local WEATHERS = {
    "Sunny","Rain","Thunderstorm","SolarFlare","BloodMoon","Frost","MeteorShower",
    "Tornado","Sandstorm","Aurora","SnowStorm","HeatWave","Fog","Eclipse",
}
local RARITY = {"Common","Uncommon","Rare","Legendary","Mythic","Super","Divine","Prismatic"}
local MUTATIONS = {
    "Starstruck","Bloodlit","Solarflare","Golden","Rainbow","Frozen","Wet","Chilled",
    "Shocked","Chocolate","Moonlit","Burnt","Cooked","Verdant","Honey","Pollinated",
    "Plasma","Voidtouched","Aurora","Meteoric","Disco","Celestial","Zombified",
}
local MAIL_SEEDS = {"Rainbow","Gold","Dragon's Breath","Ghost Pepper","Venus Fly Trap","Moon Bloom","Celestial Bloom","Soul Fruit"}
local TP_TARGETS = {
    "Seed Shop","Gear Shop","Pet Shop","Egg Shop","Cosmetic Shop","Limited Shop",
    "Sell NPC","Your Garden","Random Garden","Mailbox","Guild Hall","Wandering Pet",
    "Spawn","Honey Beehive","Event Area",
}
local STEAL_PRIORITY = {"Highest Value","Rarest Mutation","Heaviest","Golden/Rainbow Only","Random"}
local SERVER_PREFS = {"Default","Low Player","High Player","Same Region","Sell-Only","Empty"}

----------------------------------------------------------------------
-- Default Config
----------------------------------------------------------------------
getgenv().Config = {
    ["Master"] = {
        ["Automation Enabled"] = true,
        ["Notifications"] = true,
        ["Apply Player Overrides"] = false,
        ["Pet Manager Master"] = true,
        ["Guild Automation"] = true,
        ["Weather Automation"] = true,
        ["Auto Equip Gear"] = false,
        ["Auto Equip Gear Item"] = "Master Sprinkler",
    },
    ["Setting"] = { ["White Screen"] = false },
    ["Main"] = {
        ["Max Plant"] = 200, ["Expand Garden"] = true,
        ["Destroy Plants Priced Under 40% Most Expensive Plant"] = true,
        ["Collect Gold/Rainbow Seed"] = true,
        ["Attack Player Steal Your Fruits"] = true, ["FPS Boost"] = true,
    },
    ["Plant Seed"] = { ["Enable"] = true, ["Seed"] = table.clone(SEEDS) },
    ["Buy Seed"]   = { ["Enable"] = true, ["Seed"] = table.clone(SEEDS) },
    ["Buy Gear"]   = { ["Enable"] = true, ["Gear"] = table.clone(GEAR) },
    ["Buy Pet"]    = { ["Enable"] = true, ["Pet"]  = table.clone(PETS) },
    ["Use Gear"]   = { ["Use Watering Can"] = true, ["Use Sprinkler"] = true },
    ["Favorite"] = {
        ["Enable"] = false,
        ["Rarity Fruits"] = {"Legendary","Mythic","Super"},
        ["Mutation"] = {"Starstruck","Bloodlit","Solarflare"},
        ["Minium Weight"] = 20,
    },
    ["Mailbox"] = {
        ["Enable"] = false, ["Username"] = "",
        ["Note"] = "Send By satisfactoryfactor", ["Delay"] = 40,
        ["Seed"] = {"Rainbow","Gold","Dragon's Breath"}, ["Count Seed"] = 1,
        ["Gear"] = {}, ["Count Gear"] = 1,
        ["Pet"]  = {}, ["Count Pet"]  = 1,
    },
    ["Webhook"] = {
        ["Enable"] = false, ["UrlWebhook"] = "",
        ["Favorite Fruits"] = true, ["Gold/Rainbow Seed"] = true,
        ["Buy Pet"] = true, ["Send Profile Player"] = true,
        ["Delay Send Profile Player"] = 180,
    },
    ["Auto Harvest"] = {
        ["Enable"] = true, ["Rarity"] = table.clone(RARITY),
        ["Only With Mutation"] = false, ["Mutation Filter"] = {},
        ["Min Weight"] = 0, ["Skip Favorited"] = true,
        ["Use ProximityPrompt"] = true, ["Tween To Plant"] = true,
        ["Tween Distance"] = 12, ["Only Ripe"] = true,
        ["Collect Drops Nearby"] = true, ["Drop Radius"] = 40,
    },
    ["Auto Sell"] = {
        ["Enable"] = true, ["Auto Sell On Threshold"] = true,
        ["Inventory Threshold"] = 80,
        ["Skip Rarity"] = {"Mythic","Super","Divine","Prismatic"},
        ["Skip Mutation"] = {"Rainbow","Golden","Celestial"},
        ["Sell At NPC"] = true,
    },
    ["Buy Egg"] = { ["Enable"] = false, ["Egg"] = {"Mythic Egg","Bug Egg","Paradise Egg"} },
    ["Auto Open Egg"] = { ["Enable"] = false, ["Egg"] = table.clone(EGGS), ["Open Delay"] = 1 },
    ["Crate"] = { ["Enable"] = false, ["Crate"] = {"Ghost Pepper Pack"}, ["Cap Per Restock"] = 1 },
    ["Pet Manager"] = {
        ["Auto Equip Best"] = true, ["Equip Big Only"] = false, ["Equip Mega Only"] = false,
        ["Auto Feed"] = true, ["Auto Cleanse"] = true,
        ["Sell Duplicate Pets"] = false, ["Keep Slots Filled"] = true,
    },
    ["Weather"] = {
        ["Notify On"] = {"SolarFlare","BloodMoon","MeteorShower","Aurora"},
        ["Pause Farm In"] = {},
        ["Force Plant During"] = {"BloodMoon","SolarFlare","Aurora"},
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
        ["Enable"] = false, ["Only At Night"] = true,
        ["Priority"] = "Highest Value", ["Target Username"] = "",
        ["Skip Defended Gardens"] = true, ["Steal Distance"] = 60,
        ["Auto Return Home"] = true,
    },
    ["Defense"] = {
        ["Enable"] = true, ["Auto Attack Thieves"] = true,
        ["Alarm On Intruder"] = true, ["Lockdown At Night"] = false,
        ["Use Defensive Plants"] = true, ["Notify Webhook On Steal"] = true,
    },
    ["Teleport"] = {
        ["Auto Loop"] = false, ["Target"] = "Seed Shop",
        ["Loop Delay"] = 30, ["Anchor To Player"] = "",
    },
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
    ["Guild"] = {
        ["Auto Claim Rewards"] = true, ["Target Tier"] = 9,
        ["Notify On Ice Serpent"] = true,
    },
    ["Misc"] = {
        ["Hide From Leaderboard"] = false, ["Fake Username Overlay"] = "",
        ["Spoof HWID"] = false, ["Anti Kick"] = true,
        ["Anti Teleport"] = false, ["Bypass Idle Kick"] = true,
        ["Disable Camera Shake"] = false, ["Mute Annoying Sounds"] = false,
    },
}
local C = getgenv().Config

----------------------------------------------------------------------
-- Wait for game to be ready
----------------------------------------------------------------------
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
repeat task.wait() until Players.LocalPlayer

----------------------------------------------------------------------
-- Reset prior session (re-execute safe)
----------------------------------------------------------------------
if getgenv().SF_State then
    for _, conn in ipairs(getgenv().SF_State.connections or {}) do pcall(function() conn:Disconnect() end) end
    for _, t in ipairs(getgenv().SF_State.tags or {}) do pcall(function() t:Destroy() end) end
end
getgenv().SF_State = { connections = {}, tags = {} }
local SFS = getgenv().SF_State
local function track(c) SFS.connections[#SFS.connections+1] = c; return c end

----------------------------------------------------------------------
-- Rayfield load (CDN mirrors first — bypass GitHub rate-limit)
----------------------------------------------------------------------
local Rayfield
for _, url in ipairs({
    "https://cdn.jsdelivr.net/gh/SiriusSoftwareLtd/Rayfield@main/source.lua",
    "https://sirius.menu/rayfield",
    "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua",
}) do
    local ok, body = pcall(game.HttpGet, game, url)
    if not ok or type(body) ~= "string" or #body < 20000 or not (body:find("Rayfield") or body:find("CreateWindow")) then
        warn("[satisfactoryfactor] Rayfield source from "..url.." looked invalid (rate-limited or bad payload); trying next")
    else
        local fn, lerr = loadstring(body)
        if not fn then
            warn("[satisfactoryfactor] loadstring failed on "..url..": "..tostring(lerr))
        else
            local ok2, result = pcall(fn)
            if ok2 and result then Rayfield = result; break
            else warn("[satisfactoryfactor] Rayfield init errored from "..url..": "..tostring(result)) end
        end
    end
end
if not Rayfield then
    warn("[satisfactoryfactor] All Rayfield mirrors failed — likely IP-blocked from GitHub & CDN.")
    return
end

local Window = Rayfield:CreateWindow({
    Name = "satisfactoryfactor  ·  Grow a Garden 2",
    Icon = "leaf", LoadingTitle = "satisfactoryfactor",
    LoadingSubtitle = "loading offsets · resolving remotes",
    Theme = "Amethyst", ToggleUIKeybind = "K",
    ConfigurationSaving = { Enabled = true, FolderName = "satisfactoryfactor_GAG2", FileName = "session" },
    Discord = { Enabled = false }, KeySystem = false,
    DisableRayfieldPrompts = true, DisableBuildWarnings = true,
})

local function notify(t, m, d, img)
    if C.Master and C.Master["Notifications"] == false then return end
    Rayfield:Notify({ Title = t, Content = m, Duration = d or 3, Image = img or "sparkles" })
end
local function automationOn() return C.Master and C.Master["Automation Enabled"] ~= false end

----------------------------------------------------------------------
-- HOME
----------------------------------------------------------------------
local Home = Window:CreateTab("Home", "house")
Home:CreateSection("Status")
Home:CreateLabel({Name = "satisfactoryfactor — full backend build"})
Home:CreateLabel({Name = "Target: Grow a Garden 2  ·  x64 Win11"})
Home:CreateLabel({Name = "Press [K] to toggle UI"})
Home:CreateSection("Launch")
Home:CreateButton({ Name = "Launch Kaitun Loader (optional)",
    Callback = function()
        notify("Launching", "Firing Kaitun loader", 4, "rocket")
        local ok, err = pcall(function() loadstring(game:HttpGet(KAITUN_URL))() end)
        if not ok then notify("Loader failed", tostring(err), 8, "alert-triangle") end
    end })
Home:CreateButton({ Name = "Dump Config to Console",
    Callback = function()
        print("=== getgenv().Config ===")
        print(game:GetService("HttpService"):JSONEncode(C))
        notify("Dumped", "Check developer console (F9)", 3, "terminal")
    end })
Home:CreateButton({ Name = "Unload UI", Callback = function() Rayfield:Destroy() end })

Home:CreateSection("Master Controls")
Home:CreateToggle({ Name = "Backend Workers Enabled (master kill switch)",
    CurrentValue = C.Master["Automation Enabled"], Flag = "master_workers",
    Callback = function(v) C.Master["Automation Enabled"] = v end })
Home:CreateToggle({ Name = "Show UI Notifications",
    CurrentValue = C.Master["Notifications"], Flag = "master_notify",
    Callback = function(v) C.Master["Notifications"] = v end })
Home:CreateButton({ Name = "Save Config Now",
    Callback = function() pcall(function() Rayfield:SaveConfiguration() end); notify("Saved", "Config persisted", 2, "save") end })
Home:CreateButton({ Name = "STOP All Backend Workers",
    Callback = function() C.Master["Automation Enabled"] = false; notify("STOP", "All automation halted", 3, "octagon") end })
Home:CreateButton({ Name = "Resume Backend Workers",
    Callback = function() C.Master["Automation Enabled"] = true; notify("RUN", "Automation resumed", 3, "play") end })

----------------------------------------------------------------------
-- MAIN
----------------------------------------------------------------------
local Main = Window:CreateTab("Main", "settings")
Main:CreateSection("Garden")
Main:CreateSlider({ Name = "Max Plant", Range = {10, 500}, Increment = 5, Suffix = " plants",
    CurrentValue = C.Main["Max Plant"], Flag = "main_maxplant",
    Callback = function(v) C.Main["Max Plant"] = v end })
Main:CreateToggle({ Name = "Expand Garden",
    CurrentValue = C.Main["Expand Garden"], Flag = "main_expand",
    Callback = function(v) C.Main["Expand Garden"] = v end })
Main:CreateToggle({ Name = "Destroy Plants Priced Under 40% Most Expensive",
    CurrentValue = C.Main["Destroy Plants Priced Under 40% Most Expensive Plant"], Flag = "main_destroy_cheap",
    Callback = function(v) C.Main["Destroy Plants Priced Under 40% Most Expensive Plant"] = v end })
Main:CreateSection("Automation")
Main:CreateToggle({ Name = "Collect Gold / Rainbow Seed",
    CurrentValue = C.Main["Collect Gold/Rainbow Seed"], Flag = "main_collect_gold",
    Callback = function(v) C.Main["Collect Gold/Rainbow Seed"] = v end })
Main:CreateToggle({ Name = "Attack Player Stealing Your Fruits",
    CurrentValue = C.Main["Attack Player Steal Your Fruits"], Flag = "main_attack",
    Callback = function(v) C.Main["Attack Player Steal Your Fruits"] = v end })
Main:CreateToggle({ Name = "FPS Boost",
    CurrentValue = C.Main["FPS Boost"], Flag = "main_fps",
    Callback = function(v) C.Main["FPS Boost"] = v
        if v then
            pcall(function()
                game:GetService("Lighting").GlobalShadows = false
                game:GetService("Lighting").FogEnd = 9e9
                settings().Rendering.QualityLevel = 1
            end)
            for _, t in ipairs(game:GetDescendants()) do
                if t:IsA("ParticleEmitter") or t:IsA("Trail") then t.Enabled = false end
                if t:IsA("Smoke") or t:IsA("Fire") or t:IsA("Sparkles") then t.Enabled = false end
            end
        end
    end })

----------------------------------------------------------------------
-- PLANT
----------------------------------------------------------------------
local Plant = Window:CreateTab("Plant Seed", "sprout")
Plant:CreateToggle({ Name = "Auto Plant Seed",
    CurrentValue = C["Plant Seed"]["Enable"], Flag = "plant_enable",
    Callback = function(v) C["Plant Seed"]["Enable"] = v end })
Plant:CreateDropdown({ Name = "Seeds to Plant", Options = SEEDS,
    CurrentOption = C["Plant Seed"]["Seed"], MultipleOptions = true, Flag = "plant_seeds",
    Callback = function(o) C["Plant Seed"]["Seed"] = o end })

----------------------------------------------------------------------
-- HARVEST
----------------------------------------------------------------------
local Harv = Window:CreateTab("Harvest", "scissors")
Harv:CreateToggle({ Name = "Auto Harvest",
    CurrentValue = C["Auto Harvest"]["Enable"], Flag = "harv_enable",
    Callback = function(v) C["Auto Harvest"]["Enable"] = v end })
Harv:CreateDropdown({ Name = "Rarity Filter", Options = RARITY,
    CurrentOption = C["Auto Harvest"]["Rarity"], MultipleOptions = true, Flag = "harv_rarity",
    Callback = function(o) C["Auto Harvest"]["Rarity"] = o end })
Harv:CreateToggle({ Name = "Only Mutated Plants",
    CurrentValue = C["Auto Harvest"]["Only With Mutation"], Flag = "harv_mutonly",
    Callback = function(v) C["Auto Harvest"]["Only With Mutation"] = v end })
Harv:CreateDropdown({ Name = "Required Mutations", Options = MUTATIONS,
    CurrentOption = C["Auto Harvest"]["Mutation Filter"], MultipleOptions = true, Flag = "harv_mut",
    Callback = function(o) C["Auto Harvest"]["Mutation Filter"] = o end })
Harv:CreateSlider({ Name = "Minimum Weight", Range = {0, 500}, Increment = 1, Suffix = " kg",
    CurrentValue = C["Auto Harvest"]["Min Weight"], Flag = "harv_weight",
    Callback = function(v) C["Auto Harvest"]["Min Weight"] = v end })
Harv:CreateToggle({ Name = "Skip Favorited",
    CurrentValue = C["Auto Harvest"]["Skip Favorited"], Flag = "harv_skipfav",
    Callback = function(v) C["Auto Harvest"]["Skip Favorited"] = v end })
Harv:CreateToggle({ Name = "Only Harvest Ripe Plants",
    CurrentValue = C["Auto Harvest"]["Only Ripe"], Flag = "harv_ripe",
    Callback = function(v) C["Auto Harvest"]["Only Ripe"] = v end })
Harv:CreateToggle({ Name = "Use ProximityPrompt If Present",
    CurrentValue = C["Auto Harvest"]["Use ProximityPrompt"], Flag = "harv_pp",
    Callback = function(v) C["Auto Harvest"]["Use ProximityPrompt"] = v end })
Harv:CreateToggle({ Name = "Tween / Snap To Plant Before Firing",
    CurrentValue = C["Auto Harvest"]["Tween To Plant"], Flag = "harv_tween",
    Callback = function(v) C["Auto Harvest"]["Tween To Plant"] = v end })
Harv:CreateSlider({ Name = "Snap Distance", Range = {3, 50}, Increment = 1, Suffix = " studs",
    CurrentValue = C["Auto Harvest"]["Tween Distance"], Flag = "harv_tweendist",
    Callback = function(v) C["Auto Harvest"]["Tween Distance"] = v end })
Harv:CreateToggle({ Name = "Pick Up Dropped Items Nearby",
    CurrentValue = C["Auto Harvest"]["Collect Drops Nearby"], Flag = "harv_drops",
    Callback = function(v) C["Auto Harvest"]["Collect Drops Nearby"] = v end })
Harv:CreateSlider({ Name = "Drop Pickup Radius", Range = {5, 150}, Increment = 5, Suffix = " studs",
    CurrentValue = C["Auto Harvest"]["Drop Radius"], Flag = "harv_droprad",
    Callback = function(v) C["Auto Harvest"]["Drop Radius"] = v end })
local harvStatLabel = Harv:CreateLabel({Name = "Harvested: 0  ·  Failed: 0  ·  Plants scanned: 0"})

----------------------------------------------------------------------
-- SELL
----------------------------------------------------------------------
local Sell = Window:CreateTab("Sell", "dollar-sign")
Sell:CreateToggle({ Name = "Auto Sell",
    CurrentValue = C["Auto Sell"]["Enable"], Flag = "sell_enable",
    Callback = function(v) C["Auto Sell"]["Enable"] = v end })
Sell:CreateToggle({ Name = "Sell On Inventory Threshold",
    CurrentValue = C["Auto Sell"]["Auto Sell On Threshold"], Flag = "sell_thresh_on",
    Callback = function(v) C["Auto Sell"]["Auto Sell On Threshold"] = v end })
Sell:CreateSlider({ Name = "Threshold", Range = {10, 200}, Increment = 5, Suffix = " items",
    CurrentValue = C["Auto Sell"]["Inventory Threshold"], Flag = "sell_thresh",
    Callback = function(v) C["Auto Sell"]["Inventory Threshold"] = v end })
Sell:CreateDropdown({ Name = "Skip Rarity (keep)", Options = RARITY,
    CurrentOption = C["Auto Sell"]["Skip Rarity"], MultipleOptions = true, Flag = "sell_skiprare",
    Callback = function(o) C["Auto Sell"]["Skip Rarity"] = o end })
Sell:CreateDropdown({ Name = "Skip Mutation (keep)", Options = MUTATIONS,
    CurrentOption = C["Auto Sell"]["Skip Mutation"], MultipleOptions = true, Flag = "sell_skipmut",
    Callback = function(o) C["Auto Sell"]["Skip Mutation"] = o end })
Sell:CreateToggle({ Name = "Walk To Sell NPC",
    CurrentValue = C["Auto Sell"]["Sell At NPC"], Flag = "sell_npc",
    Callback = function(v) C["Auto Sell"]["Sell At NPC"] = v end })
Sell:CreateButton({ Name = "Sell All Now", Callback = function() getgenv().SF_SellNow = true; notify("Sell", "Manual sell-all queued", 2, "dollar-sign") end })

----------------------------------------------------------------------
-- BUY tabs
----------------------------------------------------------------------
local BuyS = Window:CreateTab("Buy Seed", "shopping-cart")
BuyS:CreateToggle({ Name = "Auto Buy Seed", CurrentValue = C["Buy Seed"]["Enable"], Flag = "buyseed_enable",
    Callback = function(v) C["Buy Seed"]["Enable"] = v end })
BuyS:CreateDropdown({ Name = "Seeds", Options = SEEDS, CurrentOption = C["Buy Seed"]["Seed"],
    MultipleOptions = true, Flag = "buyseed_list", Callback = function(o) C["Buy Seed"]["Seed"] = o end })

local BuyG = Window:CreateTab("Buy Gear", "wrench")
BuyG:CreateToggle({ Name = "Auto Buy Gear", CurrentValue = C["Buy Gear"]["Enable"], Flag = "buygear_enable",
    Callback = function(v) C["Buy Gear"]["Enable"] = v end })
BuyG:CreateDropdown({ Name = "Gear", Options = GEAR, CurrentOption = C["Buy Gear"]["Gear"],
    MultipleOptions = true, Flag = "buygear_list", Callback = function(o) C["Buy Gear"]["Gear"] = o end })

local BuyP = Window:CreateTab("Buy Pet", "paw-print")
BuyP:CreateToggle({ Name = "Auto Buy Pet", CurrentValue = C["Buy Pet"]["Enable"], Flag = "buypet_enable",
    Callback = function(v) C["Buy Pet"]["Enable"] = v end })
BuyP:CreateDropdown({ Name = "Pets", Options = PETS, CurrentOption = C["Buy Pet"]["Pet"],
    MultipleOptions = true, Flag = "buypet_list", Callback = function(o) C["Buy Pet"]["Pet"] = o end })

local Egg = Window:CreateTab("Egg", "egg")
Egg:CreateSection("Buy")
Egg:CreateToggle({ Name = "Auto Buy Egg", CurrentValue = C["Buy Egg"]["Enable"], Flag = "buyegg_enable",
    Callback = function(v) C["Buy Egg"]["Enable"] = v end })
Egg:CreateDropdown({ Name = "Eggs To Buy", Options = EGGS, CurrentOption = C["Buy Egg"]["Egg"],
    MultipleOptions = true, Flag = "buyegg_list", Callback = function(o) C["Buy Egg"]["Egg"] = o end })
Egg:CreateSection("Open")
Egg:CreateToggle({ Name = "Auto Open Eggs", CurrentValue = C["Auto Open Egg"]["Enable"], Flag = "openegg_enable",
    Callback = function(v) C["Auto Open Egg"]["Enable"] = v end })
Egg:CreateDropdown({ Name = "Eggs To Open", Options = EGGS, CurrentOption = C["Auto Open Egg"]["Egg"],
    MultipleOptions = true, Flag = "openegg_list", Callback = function(o) C["Auto Open Egg"]["Egg"] = o end })
Egg:CreateSlider({ Name = "Open Delay", Range = {0.5, 10}, Increment = 0.5, Suffix = " s",
    CurrentValue = C["Auto Open Egg"]["Open Delay"], Flag = "openegg_delay",
    Callback = function(v) C["Auto Open Egg"]["Open Delay"] = v end })

local Cr = Window:CreateTab("Crate", "package")
Cr:CreateToggle({ Name = "Auto Buy Limited Packs", CurrentValue = C.Crate["Enable"], Flag = "crate_enable",
    Callback = function(v) C.Crate["Enable"] = v end })
Cr:CreateDropdown({ Name = "Crates", Options = CRATES, CurrentOption = C.Crate["Crate"],
    MultipleOptions = true, Flag = "crate_list", Callback = function(o) C.Crate["Crate"] = o end })
Cr:CreateSlider({ Name = "Cap Per Restock", Range = {1, 50}, Increment = 1, Suffix = " ea",
    CurrentValue = C.Crate["Cap Per Restock"], Flag = "crate_cap",
    Callback = function(v) C.Crate["Cap Per Restock"] = v end })

----------------------------------------------------------------------
-- USE GEAR
----------------------------------------------------------------------
local UseG = Window:CreateTab("Use Gear", "droplets")
UseG:CreateToggle({ Name = "Use Watering Can", CurrentValue = C["Use Gear"]["Use Watering Can"], Flag = "use_watering",
    Callback = function(v) C["Use Gear"]["Use Watering Can"] = v end })
UseG:CreateToggle({ Name = "Use Sprinkler", CurrentValue = C["Use Gear"]["Use Sprinkler"], Flag = "use_sprinkler",
    Callback = function(v) C["Use Gear"]["Use Sprinkler"] = v end })
UseG:CreateToggle({ Name = "Auto Equip Best Gear",
    CurrentValue = C.Master["Auto Equip Gear"], Flag = "use_equip",
    Callback = function(v) C.Master["Auto Equip Gear"] = v end })
UseG:CreateDropdown({ Name = "Preferred Gear to Equip", Options = GEAR,
    CurrentOption = C.Master["Auto Equip Gear Item"], Flag = "use_equip_item",
    Callback = function(o) C.Master["Auto Equip Gear Item"] = o end })

----------------------------------------------------------------------
-- PET MANAGER
----------------------------------------------------------------------
local PM = Window:CreateTab("Pet Manager", "dog")
PM:CreateToggle({ Name = "Enable Pet Manager",
    CurrentValue = C.Master["Pet Manager Master"], Flag = "pm_master",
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
PM:CreateToggle({ Name = "Sell Duplicate Pets", CurrentValue = C["Pet Manager"]["Sell Duplicate Pets"], Flag = "pm_dupe",
    Callback = function(v) C["Pet Manager"]["Sell Duplicate Pets"] = v end })
PM:CreateToggle({ Name = "Keep Slots Filled", CurrentValue = C["Pet Manager"]["Keep Slots Filled"], Flag = "pm_slots",
    Callback = function(v) C["Pet Manager"]["Keep Slots Filled"] = v end })

----------------------------------------------------------------------
-- FAVORITE
----------------------------------------------------------------------
local Fav = Window:CreateTab("Favorite", "star")
Fav:CreateToggle({ Name = "Auto Favorite", CurrentValue = C.Favorite["Enable"], Flag = "fav_enable",
    Callback = function(v) C.Favorite["Enable"] = v end })
Fav:CreateDropdown({ Name = "Rarity Filter", Options = RARITY, CurrentOption = C.Favorite["Rarity Fruits"],
    MultipleOptions = true, Flag = "fav_rarity", Callback = function(o) C.Favorite["Rarity Fruits"] = o end })
Fav:CreateDropdown({ Name = "Mutation Filter", Options = MUTATIONS, CurrentOption = C.Favorite["Mutation"],
    MultipleOptions = true, Flag = "fav_mutation", Callback = function(o) C.Favorite["Mutation"] = o end })
Fav:CreateSlider({ Name = "Minimum Weight", Range = {1, 500}, Increment = 1, Suffix = " kg",
    CurrentValue = C.Favorite["Minium Weight"], Flag = "fav_weight",
    Callback = function(v) C.Favorite["Minium Weight"] = v end })

----------------------------------------------------------------------
-- WEATHER + STOCK ALERT
----------------------------------------------------------------------
local Wx = Window:CreateTab("Weather", "cloud-sun")
Wx:CreateToggle({ Name = "Enable Weather Automation",
    CurrentValue = C.Master["Weather Automation"], Flag = "wx_master",
    Callback = function(v) C.Master["Weather Automation"] = v end })
Wx:CreateDropdown({ Name = "Notify On", Options = WEATHERS, CurrentOption = C.Weather["Notify On"],
    MultipleOptions = true, Flag = "wx_notify", Callback = function(o) C.Weather["Notify On"] = o end })
Wx:CreateDropdown({ Name = "Pause Farm During", Options = WEATHERS, CurrentOption = C.Weather["Pause Farm In"],
    MultipleOptions = true, Flag = "wx_pause", Callback = function(o) C.Weather["Pause Farm In"] = o end })
Wx:CreateDropdown({ Name = "Force Plant During", Options = WEATHERS, CurrentOption = C.Weather["Force Plant During"],
    MultipleOptions = true, Flag = "wx_force", Callback = function(o) C.Weather["Force Plant During"] = o end })

local SA = Window:CreateTab("Stock Alert", "bell")
SA:CreateToggle({ Name = "Enable Alerts", CurrentValue = C["Stock Alert"]["Enable"], Flag = "sa_enable",
    Callback = function(v) C["Stock Alert"]["Enable"] = v end })
SA:CreateDropdown({ Name = "Watch Seeds", Options = SEEDS, CurrentOption = C["Stock Alert"]["Seed Watch"],
    MultipleOptions = true, Flag = "sa_seed", Callback = function(o) C["Stock Alert"]["Seed Watch"] = o end })
SA:CreateDropdown({ Name = "Watch Gear", Options = GEAR, CurrentOption = C["Stock Alert"]["Gear Watch"],
    MultipleOptions = true, Flag = "sa_gear", Callback = function(o) C["Stock Alert"]["Gear Watch"] = o end })
SA:CreateDropdown({ Name = "Watch Pets", Options = PETS, CurrentOption = C["Stock Alert"]["Pet Watch"],
    MultipleOptions = true, Flag = "sa_pet", Callback = function(o) C["Stock Alert"]["Pet Watch"] = o end })
SA:CreateDropdown({ Name = "Watch Eggs", Options = EGGS, CurrentOption = C["Stock Alert"]["Egg Watch"],
    MultipleOptions = true, Flag = "sa_egg", Callback = function(o) C["Stock Alert"]["Egg Watch"] = o end })
SA:CreateToggle({ Name = "Auto Buy On Hit", CurrentValue = C["Stock Alert"]["Auto Buy On Hit"], Flag = "sa_autobuy",
    Callback = function(v) C["Stock Alert"]["Auto Buy On Hit"] = v end })

----------------------------------------------------------------------
-- STEAL + DEFENSE
----------------------------------------------------------------------
local St = Window:CreateTab("Steal", "swords")
St:CreateToggle({ Name = "Auto Steal", CurrentValue = C.Steal["Enable"], Flag = "st_enable",
    Callback = function(v) C.Steal["Enable"] = v end })
St:CreateToggle({ Name = "Only At Night", CurrentValue = C.Steal["Only At Night"], Flag = "st_night",
    Callback = function(v) C.Steal["Only At Night"] = v end })
St:CreateDropdown({ Name = "Priority", Options = STEAL_PRIORITY, CurrentOption = C.Steal["Priority"], Flag = "st_prio",
    Callback = function(o) C.Steal["Priority"] = o end })
St:CreateInput({ Name = "Target Username", CurrentValue = C.Steal["Target Username"], PlaceholderText = "username",
    RemoveTextAfterFocusLost = false, Flag = "st_target", Callback = function(v) C.Steal["Target Username"] = v end })
St:CreateToggle({ Name = "Skip Defended", CurrentValue = C.Steal["Skip Defended Gardens"], Flag = "st_skip",
    Callback = function(v) C.Steal["Skip Defended Gardens"] = v end })
St:CreateSlider({ Name = "Max Distance", Range = {10, 200}, Increment = 5, Suffix = " studs",
    CurrentValue = C.Steal["Steal Distance"], Flag = "st_dist", Callback = function(v) C.Steal["Steal Distance"] = v end })
St:CreateToggle({ Name = "Auto Return Home", CurrentValue = C.Steal["Auto Return Home"], Flag = "st_return",
    Callback = function(v) C.Steal["Auto Return Home"] = v end })

local Df = Window:CreateTab("Defense", "shield")
Df:CreateToggle({ Name = "Enable Defense", CurrentValue = C.Defense["Enable"], Flag = "df_enable",
    Callback = function(v) C.Defense["Enable"] = v end })
Df:CreateToggle({ Name = "Auto Attack Thieves", CurrentValue = C.Defense["Auto Attack Thieves"], Flag = "df_attack",
    Callback = function(v) C.Defense["Auto Attack Thieves"] = v end })
Df:CreateToggle({ Name = "Alarm On Intruder", CurrentValue = C.Defense["Alarm On Intruder"], Flag = "df_alarm",
    Callback = function(v) C.Defense["Alarm On Intruder"] = v end })
Df:CreateToggle({ Name = "Lockdown At Night", CurrentValue = C.Defense["Lockdown At Night"], Flag = "df_lock",
    Callback = function(v) C.Defense["Lockdown At Night"] = v end })
Df:CreateToggle({ Name = "Plant Defensive Plants", CurrentValue = C.Defense["Use Defensive Plants"], Flag = "df_plants",
    Callback = function(v) C.Defense["Use Defensive Plants"] = v end })
Df:CreateToggle({ Name = "Webhook On Steal Event", CurrentValue = C.Defense["Notify Webhook On Steal"], Flag = "df_wh",
    Callback = function(v) C.Defense["Notify Webhook On Steal"] = v end })

----------------------------------------------------------------------
-- TELEPORT
----------------------------------------------------------------------
local TP = Window:CreateTab("Teleport", "navigation")
TP:CreateDropdown({ Name = "Destination", Options = TP_TARGETS, CurrentOption = C.Teleport["Target"], Flag = "tp_target",
    Callback = function(o) C.Teleport["Target"] = o end })
TP:CreateButton({ Name = "Teleport Now",
    Callback = function() getgenv().SF_TeleportNow = true; notify("TP", "Sending you to "..tostring(C.Teleport["Target"]), 2, "navigation") end })
TP:CreateToggle({ Name = "Loop Teleport", CurrentValue = C.Teleport["Auto Loop"], Flag = "tp_loop",
    Callback = function(v) C.Teleport["Auto Loop"] = v end })
TP:CreateSlider({ Name = "Loop Delay", Range = {1, 300}, Increment = 1, Suffix = " s",
    CurrentValue = C.Teleport["Loop Delay"], Flag = "tp_loopdelay",
    Callback = function(v) C.Teleport["Loop Delay"] = v end })
TP:CreateInput({ Name = "Follow Player", CurrentValue = C.Teleport["Anchor To Player"], PlaceholderText = "username",
    RemoveTextAfterFocusLost = false, Flag = "tp_anchor",
    Callback = function(v) C.Teleport["Anchor To Player"] = v end })

----------------------------------------------------------------------
-- PLAYER
----------------------------------------------------------------------
local Pl = Window:CreateTab("Player", "user")
Pl:CreateToggle({ Name = "Apply Player Stat Overrides (walk/jump live-push)",
    CurrentValue = C.Master["Apply Player Overrides"], Flag = "pl_master",
    Callback = function(v) C.Master["Apply Player Overrides"] = v end })
Pl:CreateToggle({ Name = "Anti-AFK", CurrentValue = C.Player["Anti AFK"], Flag = "pl_afk",
    Callback = function(v) C.Player["Anti AFK"] = v end })
Pl:CreateSlider({ Name = "Walk Speed", Range = {16, 200}, Increment = 1,
    CurrentValue = C.Player["Walk Speed"], Flag = "pl_walk",
    Callback = function(v) C.Player["Walk Speed"] = v end })
Pl:CreateSlider({ Name = "Jump Power", Range = {50, 500}, Increment = 5,
    CurrentValue = C.Player["Jump Power"], Flag = "pl_jump",
    Callback = function(v) C.Player["Jump Power"] = v end })
Pl:CreateToggle({ Name = "Infinite Jump", CurrentValue = C.Player["Infinite Jump"], Flag = "pl_infjump",
    Callback = function(v) C.Player["Infinite Jump"] = v end })
Pl:CreateToggle({ Name = "Noclip", CurrentValue = C.Player["Noclip"], Flag = "pl_noclip",
    Callback = function(v) C.Player["Noclip"] = v end })
Pl:CreateToggle({ Name = "Fly", CurrentValue = C.Player["Fly"], Flag = "pl_fly",
    Callback = function(v) C.Player["Fly"] = v end })
Pl:CreateSlider({ Name = "Fly Speed", Range = {10, 500}, Increment = 5,
    CurrentValue = C.Player["Fly Speed"], Flag = "pl_flyspd",
    Callback = function(v) C.Player["Fly Speed"] = v end })
Pl:CreateToggle({ Name = "Auto Reconnect", CurrentValue = C.Player["Auto Reconnect"], Flag = "pl_recon",
    Callback = function(v) C.Player["Auto Reconnect"] = v end })
Pl:CreateToggle({ Name = "No Fall Damage", CurrentValue = C.Player["No Fall Damage"], Flag = "pl_fall",
    Callback = function(v) C.Player["No Fall Damage"] = v end })

----------------------------------------------------------------------
-- SERVER
----------------------------------------------------------------------
local Sv = Window:CreateTab("Server", "server")
Sv:CreateToggle({ Name = "Auto Hop Empty Servers", CurrentValue = C.Server["Auto Hop On Low"], Flag = "sv_hop",
    Callback = function(v) C.Server["Auto Hop On Low"] = v end })
Sv:CreateSlider({ Name = "Hop Threshold", Range = {1, 50}, Increment = 1,
    CurrentValue = C.Server["Hop Threshold"], Flag = "sv_hopthresh",
    Callback = function(v) C.Server["Hop Threshold"] = v end })
Sv:CreateDropdown({ Name = "Hop Preference", Options = SERVER_PREFS, CurrentOption = C.Server["Hop Preference"],
    Flag = "sv_pref", Callback = function(o) C.Server["Hop Preference"] = o end })
Sv:CreateToggle({ Name = "Auto Rejoin On Crash", CurrentValue = C.Server["Auto Rejoin On Crash"], Flag = "sv_rejoin",
    Callback = function(v) C.Server["Auto Rejoin On Crash"] = v end })
Sv:CreateToggle({ Name = "Sell-Only Mode", CurrentValue = C.Server["Sell-Only Hop"], Flag = "sv_sellonly",
    Callback = function(v) C.Server["Sell-Only Hop"] = v end })
Sv:CreateButton({ Name = "Server Hop Now",
    Callback = function()
        local TS = game:GetService("TeleportService")
        pcall(function() TS:Teleport(game.PlaceId, Players.LocalPlayer) end)
    end })
Sv:CreateButton({ Name = "Rejoin Same Server",
    Callback = function()
        local TS = game:GetService("TeleportService")
        pcall(function() TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer) end)
    end })

----------------------------------------------------------------------
-- ESP
----------------------------------------------------------------------
local E = Window:CreateTab("ESP", "eye")
E:CreateToggle({ Name = "Enable ESP", CurrentValue = C.ESP["Enable"], Flag = "esp_enable",
    Callback = function(v) C.ESP["Enable"] = v end })
E:CreateSection("Players")
E:CreateToggle({ Name = "Show Players", CurrentValue = C.ESP["Players"], Flag = "esp_players",
    Callback = function(v) C.ESP["Players"] = v end })
E:CreateToggle({ Name = "Thieves Only", CurrentValue = C.ESP["Thieves Only"], Flag = "esp_thieves",
    Callback = function(v) C.ESP["Thieves Only"] = v end })
E:CreateSection("Plants & Pets")
E:CreateToggle({ Name = "Show Plants", CurrentValue = C.ESP["Plants"], Flag = "esp_plants",
    Callback = function(v) C.ESP["Plants"] = v end })
E:CreateDropdown({ Name = "Min Rarity", Options = RARITY, CurrentOption = C.ESP["Plants Min Rarity"],
    Flag = "esp_minrare", Callback = function(o) C.ESP["Plants Min Rarity"] = o end })
E:CreateToggle({ Name = "Mutated Only", CurrentValue = C.ESP["Mutated Plants Only"], Flag = "esp_mutonly",
    Callback = function(v) C.ESP["Mutated Plants Only"] = v end })
E:CreateToggle({ Name = "Show Pets", CurrentValue = C.ESP["Pets"], Flag = "esp_pets",
    Callback = function(v) C.ESP["Pets"] = v end })
E:CreateToggle({ Name = "Wandering Only", CurrentValue = C.ESP["Wandering Pets Only"], Flag = "esp_wpets",
    Callback = function(v) C.ESP["Wandering Pets Only"] = v end })
E:CreateSection("World")
E:CreateToggle({ Name = "Show Sprinklers", CurrentValue = C.ESP["Sprinklers"], Flag = "esp_sprink",
    Callback = function(v) C.ESP["Sprinklers"] = v end })
E:CreateToggle({ Name = "Show Mailboxes", CurrentValue = C.ESP["Mailboxes"], Flag = "esp_mail",
    Callback = function(v) C.ESP["Mailboxes"] = v end })
E:CreateSection("Display")
E:CreateToggle({ Name = "Show Distance", CurrentValue = C.ESP["Show Distance"], Flag = "esp_dist",
    Callback = function(v) C.ESP["Show Distance"] = v end })
E:CreateToggle({ Name = "Show Names", CurrentValue = C.ESP["Show Names"], Flag = "esp_names",
    Callback = function(v) C.ESP["Show Names"] = v end })
E:CreateColorPicker({ Name = "Box Color", Color = C.ESP["Box Color"], Flag = "esp_boxcol",
    Callback = function(c) C.ESP["Box Color"] = c end })
E:CreateColorPicker({ Name = "Text Color", Color = C.ESP["Text Color"], Flag = "esp_txtcol",
    Callback = function(c) C.ESP["Text Color"] = c end })

----------------------------------------------------------------------
-- TRADING + GUILD
----------------------------------------------------------------------
local Tr = Window:CreateTab("Trading", "handshake")
Tr:CreateToggle({ Name = "Enable Trade Automation", CurrentValue = C.Trading["Enable"], Flag = "tr_enable",
    Callback = function(v) C.Trading["Enable"] = v end })
Tr:CreateInput({ Name = "Accept From (comma names)",
    CurrentValue = table.concat(C.Trading["Auto Accept From"], ","), PlaceholderText = "user1,user2",
    RemoveTextAfterFocusLost = false, Flag = "tr_accept",
    Callback = function(v)
        local list = {}; for w in tostring(v):gmatch("[^,%s]+") do list[#list+1] = w end
        C.Trading["Auto Accept From"] = list
    end })
Tr:CreateToggle({ Name = "Auto Decline Low Value", CurrentValue = C.Trading["Auto Decline Low Value"], Flag = "tr_decline",
    Callback = function(v) C.Trading["Auto Decline Low Value"] = v end })
Tr:CreateSlider({ Name = "Min Trade Value", Range = {0, 1000000}, Increment = 1000,
    CurrentValue = C.Trading["Min Trade Value"], Flag = "tr_minval",
    Callback = function(v) C.Trading["Min Trade Value"] = v end })
Tr:CreateToggle({ Name = "Scam Protection", CurrentValue = C.Trading["Scam Protection"], Flag = "tr_scam",
    Callback = function(v) C.Trading["Scam Protection"] = v end })

local Gd = Window:CreateTab("Guild", "trophy")
Gd:CreateToggle({ Name = "Enable Guild Automation",
    CurrentValue = C.Master["Guild Automation"], Flag = "gd_master",
    Callback = function(v) C.Master["Guild Automation"] = v end })
Gd:CreateToggle({ Name = "Auto Claim Rewards", CurrentValue = C.Guild["Auto Claim Rewards"], Flag = "gd_claim",
    Callback = function(v) C.Guild["Auto Claim Rewards"] = v end })
Gd:CreateSlider({ Name = "Target Tier", Range = {1, 9}, Increment = 1,
    CurrentValue = C.Guild["Target Tier"], Flag = "gd_tier",
    Callback = function(v) C.Guild["Target Tier"] = v end })
Gd:CreateToggle({ Name = "Notify On Ice Serpent", CurrentValue = C.Guild["Notify On Ice Serpent"], Flag = "gd_ice",
    Callback = function(v) C.Guild["Notify On Ice Serpent"] = v end })

----------------------------------------------------------------------
-- MAILBOX
----------------------------------------------------------------------
local Mail = Window:CreateTab("Mailbox", "mail")
Mail:CreateToggle({ Name = "Enable Mailbox Send", CurrentValue = C.Mailbox["Enable"], Flag = "mail_enable",
    Callback = function(v) C.Mailbox["Enable"] = v end })
Mail:CreateInput({ Name = "Recipient", CurrentValue = C.Mailbox["Username"], PlaceholderText = "TargetUser",
    RemoveTextAfterFocusLost = false, Flag = "mail_user",
    Callback = function(v) C.Mailbox["Username"] = v end })
Mail:CreateInput({ Name = "Note", CurrentValue = C.Mailbox["Note"], PlaceholderText = "Note text",
    RemoveTextAfterFocusLost = false, Flag = "mail_note",
    Callback = function(v) C.Mailbox["Note"] = v end })
Mail:CreateSlider({ Name = "Send Delay", Range = {5, 300}, Increment = 5, Suffix = " sec",
    CurrentValue = C.Mailbox["Delay"], Flag = "mail_delay",
    Callback = function(v) C.Mailbox["Delay"] = v end })
Mail:CreateDropdown({ Name = "Seeds", Options = MAIL_SEEDS, CurrentOption = C.Mailbox["Seed"],
    MultipleOptions = true, Flag = "mail_seed", Callback = function(o) C.Mailbox["Seed"] = o end })
Mail:CreateSlider({ Name = "Seed Count", Range = {1, 20}, Increment = 1, Suffix = " ea",
    CurrentValue = C.Mailbox["Count Seed"], Flag = "mail_seed_n",
    Callback = function(v) C.Mailbox["Count Seed"] = v end })
Mail:CreateDropdown({ Name = "Gear", Options = GEAR, CurrentOption = C.Mailbox["Gear"],
    MultipleOptions = true, Flag = "mail_gear", Callback = function(o) C.Mailbox["Gear"] = o end })
Mail:CreateSlider({ Name = "Gear Count", Range = {1, 20}, Increment = 1, Suffix = " ea",
    CurrentValue = C.Mailbox["Count Gear"], Flag = "mail_gear_n",
    Callback = function(v) C.Mailbox["Count Gear"] = v end })
Mail:CreateDropdown({ Name = "Pets", Options = PETS, CurrentOption = C.Mailbox["Pet"],
    MultipleOptions = true, Flag = "mail_pet", Callback = function(o) C.Mailbox["Pet"] = o end })
Mail:CreateSlider({ Name = "Pet Count", Range = {1, 20}, Increment = 1, Suffix = " ea",
    CurrentValue = C.Mailbox["Count Pet"], Flag = "mail_pet_n",
    Callback = function(v) C.Mailbox["Count Pet"] = v end })

----------------------------------------------------------------------
-- WEBHOOK
----------------------------------------------------------------------
local WH = Window:CreateTab("Webhook", "webhook")
WH:CreateToggle({ Name = "Enable Webhook", CurrentValue = C.Webhook["Enable"], Flag = "wh_enable",
    Callback = function(v) C.Webhook["Enable"] = v end })
WH:CreateInput({ Name = "Webhook URL", CurrentValue = C.Webhook["UrlWebhook"],
    PlaceholderText = "https://discord.com/api/webhooks/...",
    RemoveTextAfterFocusLost = false, Flag = "wh_url",
    Callback = function(v) C.Webhook["UrlWebhook"] = v end })
WH:CreateToggle({ Name = "Send Favorite Fruits", CurrentValue = C.Webhook["Favorite Fruits"], Flag = "wh_fav",
    Callback = function(v) C.Webhook["Favorite Fruits"] = v end })
WH:CreateToggle({ Name = "Send Gold/Rainbow Seed", CurrentValue = C.Webhook["Gold/Rainbow Seed"], Flag = "wh_gold",
    Callback = function(v) C.Webhook["Gold/Rainbow Seed"] = v end })
WH:CreateToggle({ Name = "Send Pet Purchases", CurrentValue = C.Webhook["Buy Pet"], Flag = "wh_pet",
    Callback = function(v) C.Webhook["Buy Pet"] = v end })
WH:CreateToggle({ Name = "Send Player Profile", CurrentValue = C.Webhook["Send Profile Player"], Flag = "wh_profile",
    Callback = function(v) C.Webhook["Send Profile Player"] = v end })
WH:CreateSlider({ Name = "Profile Delay", Range = {30, 600}, Increment = 10, Suffix = " sec",
    CurrentValue = C.Webhook["Delay Send Profile Player"], Flag = "wh_profile_delay",
    Callback = function(v) C.Webhook["Delay Send Profile Player"] = v end })

----------------------------------------------------------------------
-- MISC / ANTI-DETECT
----------------------------------------------------------------------
local Mi = Window:CreateTab("Misc", "wrench")
Mi:CreateToggle({ Name = "Hide From Leaderboard", CurrentValue = C.Misc["Hide From Leaderboard"], Flag = "mi_hide",
    Callback = function(v) C.Misc["Hide From Leaderboard"] = v end })
Mi:CreateInput({ Name = "Fake Username Overlay", CurrentValue = C.Misc["Fake Username Overlay"],
    PlaceholderText = "displayed name", RemoveTextAfterFocusLost = false, Flag = "mi_fakename",
    Callback = function(v) C.Misc["Fake Username Overlay"] = v end })
Mi:CreateToggle({ Name = "Spoof HWID", CurrentValue = C.Misc["Spoof HWID"], Flag = "mi_hwid",
    Callback = function(v) C.Misc["Spoof HWID"] = v end })
Mi:CreateToggle({ Name = "Anti Kick", CurrentValue = C.Misc["Anti Kick"], Flag = "mi_antikick",
    Callback = function(v) C.Misc["Anti Kick"] = v end })
Mi:CreateToggle({ Name = "Anti Teleport", CurrentValue = C.Misc["Anti Teleport"], Flag = "mi_antitp",
    Callback = function(v) C.Misc["Anti Teleport"] = v end })
Mi:CreateToggle({ Name = "Bypass Idle Kick", CurrentValue = C.Misc["Bypass Idle Kick"], Flag = "mi_idle",
    Callback = function(v) C.Misc["Bypass Idle Kick"] = v end })
Mi:CreateToggle({ Name = "Disable Camera Shake", CurrentValue = C.Misc["Disable Camera Shake"], Flag = "mi_shake",
    Callback = function(v) C.Misc["Disable Camera Shake"] = v end })
Mi:CreateToggle({ Name = "Mute Sounds", CurrentValue = C.Misc["Mute Annoying Sounds"], Flag = "mi_mute",
    Callback = function(v) C.Misc["Mute Annoying Sounds"] = v end })

local Set = Window:CreateTab("Setting", "palette")
Set:CreateToggle({ Name = "White Screen Mode", CurrentValue = C.Setting["White Screen"], Flag = "set_whitescreen",
    Callback = function(v) C.Setting["White Screen"] = v end })
Set:CreateLabel({Name = "UI Toggle: K  ·  Config auto-saves"})

Rayfield:LoadConfiguration()

----------------------------------------------------------------------
-- =====================  BACKEND WORKERS  ======================
----------------------------------------------------------------------
local RS = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local HttpSvc = game:GetService("HttpService")
local LP = Players.LocalPlayer

-- Net resolver: SharedModules.Networking + GameEvents + Remotes folders
local Net = {}
do
    local SM = RS:FindFirstChild("SharedModules")
    if SM then
        local mod = SM:FindFirstChild("Networking")
        if mod then local ok, NT = pcall(require, mod); if ok then Net.NT = NT end end
    end
    Net.GameEvents = RS:FindFirstChild("GameEvents")
        or RS:FindFirstChild("Remotes") or RS:FindFirstChild("Events")
end

local function fireAction(action, ...)
    local args = {...}
    if Net.NT then
        local sub = Net.NT[action] or Net.NT.Action or Net.NT.Remote
        if sub then
            if type(sub) == "function" then
                local ok = pcall(sub, action, table.unpack(args)); if ok then return true end
            elseif type(sub) == "table" then
                for _, method in ipairs({"Fire","Invoke","Send","FireServer","InvokeServer"}) do
                    if type(sub[method]) == "function" then
                        local ok = pcall(sub[method], sub, action, table.unpack(args))
                        if ok then return true end
                    end
                end
            end
        end
    end
    if Net.GameEvents then
        local r = Net.GameEvents:FindFirstChild(action)
        if r then
            if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
                pcall(r.FireServer, r, table.unpack(args)); return true
            elseif r:IsA("RemoteFunction") then
                pcall(r.InvokeServer, r, table.unpack(args)); return true
            end
        end
    end
    return false
end

local function getChar() return LP.Character or LP.CharacterAdded:Wait() end
local function getHRP()
    local c = getChar()
    return c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

----------------------------------------------------------------------
-- ANTI-AFK (Idled + VirtualUser)
----------------------------------------------------------------------
track(LP.Idled:Connect(function()
    if C.Player["Anti AFK"] or C.Misc["Bypass Idle Kick"] then
        local vu = game:GetService("VirtualUser")
        pcall(function() vu:CaptureController(); vu:ClickButton2(Vector2.new()) end)
    end
end))

----------------------------------------------------------------------
-- WALK SPEED / JUMP POWER pushed live
----------------------------------------------------------------------
local function pushHumanoidStats()
    if not C.Master["Apply Player Overrides"] then return end
    local c = LP.Character; if not c then return end
    local h = c:FindFirstChildOfClass("Humanoid"); if not h then return end
    pcall(function()
        h.WalkSpeed = C.Player["Walk Speed"]
        h.JumpPower = C.Player["Jump Power"]
        h.UseJumpPower = true
    end)
end
track(LP.CharacterAdded:Connect(function() task.wait(0.5); pushHumanoidStats() end))
task.spawn(function() while task.wait(1) do pushHumanoidStats() end end)

----------------------------------------------------------------------
-- INFINITE JUMP
----------------------------------------------------------------------
track(UIS.JumpRequest:Connect(function()
    if C.Player["Infinite Jump"] then
        pcall(function() getChar():FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
end))

----------------------------------------------------------------------
-- NOCLIP
----------------------------------------------------------------------
track(RunService.Stepped:Connect(function()
    if not C.Player["Noclip"] then return end
    local c = LP.Character; if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end))

----------------------------------------------------------------------
-- FLY (camera-relative, WSAD + Space/Shift)
----------------------------------------------------------------------
local flyBV, flyBG
local function stopFly() if flyBV then flyBV:Destroy() end; if flyBG then flyBG:Destroy() end; flyBV=nil; flyBG=nil end
local function startFly()
    local hrp = getHRP(); if not hrp then return end
    stopFly()
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    flyBV.Velocity = Vector3.zero; flyBV.Parent = hrp
    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    flyBG.P = 9e4; flyBG.D = 100; flyBG.Parent = hrp
end
track(RunService.RenderStepped:Connect(function()
    if not C.Player["Fly"] then if flyBV then stopFly() end; return end
    if not flyBV or not flyBV.Parent then startFly() end
    if not flyBV then return end
    local cam = Workspace.CurrentCamera; if not cam then return end
    local dir = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.yAxis end
    flyBV.Velocity = dir * (C.Player["Fly Speed"] or 60)
    flyBG.CFrame = cam.CFrame
end))

----------------------------------------------------------------------
-- NO FALL DAMAGE
----------------------------------------------------------------------
local function hookFallDamage(c)
    local h = c:WaitForChild("Humanoid")
    track(h.StateChanged:Connect(function(_, new)
        if C.Player["No Fall Damage"] and (new == Enum.HumanoidStateType.FallingDown or new == Enum.HumanoidStateType.Ragdoll) then
            h:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end))
    track(h.HealthChanged:Connect(function(hp)
        if C.Player["No Fall Damage"] and hp < h.Health then h.Health = h.MaxHealth end
    end))
end
if LP.Character then hookFallDamage(LP.Character) end
track(LP.CharacterAdded:Connect(hookFallDamage))

----------------------------------------------------------------------
-- AUTO-RECONNECT
----------------------------------------------------------------------
track(TeleportService.TeleportInitFailed:Connect(function()
    if C.Player["Auto Reconnect"] or C.Server["Auto Rejoin On Crash"] then
        task.wait(2)
        pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
    end
end))
LP.OnTeleport:Connect(function(state)
    if state == Enum.TeleportState.Failed then
        task.wait(2); pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
    end
end)

----------------------------------------------------------------------
-- ANTI-KICK / ANTI-TELEPORT (hookmetamethod)
----------------------------------------------------------------------
do
    if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
        local old
        old = hookmetamethod(game, "__namecall", function(self, ...)
            local m = getnamecallmethod()
            if C.Misc["Anti Kick"] and m == "Kick" and self == LP then return nil end
            if C.Misc["Anti Teleport"] and (m == "Teleport" or m == "TeleportToPlaceInstance" or m == "TeleportToPrivateServer") then
                return nil
            end
            return old(self, ...)
        end)
    end
end

----------------------------------------------------------------------
-- HIDE FROM LEADERBOARD / FAKE USERNAME
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(1) do
        if C.Misc["Hide From Leaderboard"] then
            local pg = LP:FindFirstChild("PlayerGui")
            if pg then
                for _, g in ipairs(pg:GetDescendants()) do
                    if g:IsA("TextLabel") and (g.Text == LP.Name or g.Text == LP.DisplayName) then
                        g.Visible = false
                    end
                end
            end
        end
        if C.Misc["Fake Username Overlay"] ~= "" then
            pcall(function() LP.DisplayName = C.Misc["Fake Username Overlay"] end)
        end
    end
end)

----------------------------------------------------------------------
-- MUTE SOUNDS + CAMERA SHAKE
----------------------------------------------------------------------
track(Workspace.DescendantAdded:Connect(function(d)
    if C.Misc["Mute Annoying Sounds"] and d:IsA("Sound") then d.Volume = 0 end
end))
task.spawn(function()
    while task.wait(2) do
        if C.Misc["Mute Annoying Sounds"] then
            for _, s in ipairs(Workspace:GetDescendants()) do
                if s:IsA("Sound") then s.Volume = 0 end
            end
        end
        if C.Misc["Disable Camera Shake"] then
            local cam = Workspace.CurrentCamera
            if cam then
                for _, s in ipairs(cam:GetChildren()) do
                    if s.Name:lower():find("shake") or s.Name:lower():find("bob") then pcall(s.Destroy, s) end
                end
            end
        end
    end
end)

----------------------------------------------------------------------
-- FPS BOOST (on toggle, also lock textures)
----------------------------------------------------------------------
local function applyFpsBoost()
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 1
        settings().Rendering.QualityLevel = 1
    end)
    for _, d in ipairs(game:GetDescendants()) do
        if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or d:IsA("Beam") then
            d.Enabled = false
        end
        if d:IsA("MeshPart") then pcall(function() d.RenderFidelity = Enum.RenderFidelity.Performance end) end
    end
end
task.spawn(function()
    while task.wait(15) do if C.Main["FPS Boost"] then applyFpsBoost() end end
end)

----------------------------------------------------------------------
-- WHITE SCREEN
----------------------------------------------------------------------
task.spawn(function()
    local sg
    while task.wait(1) do
        if C.Setting["White Screen"] and not sg then
            sg = Instance.new("ScreenGui"); sg.IgnoreGuiInset = true; sg.ResetOnSpawn = false
            sg.Parent = LP:WaitForChild("PlayerGui")
            local f = Instance.new("Frame", sg)
            f.Size = UDim2.new(1,0,1,0); f.BackgroundColor3 = Color3.new(1,1,1); f.BorderSizePixel = 0
        elseif (not C.Setting["White Screen"]) and sg then
            sg:Destroy(); sg = nil
        end
    end
end)

----------------------------------------------------------------------
-- ESP (BillboardGui based)
----------------------------------------------------------------------
local function newTag(adornee, label, kind)
    if not adornee or not adornee.Parent then return end
    local existing = adornee:FindFirstChild("SF_ESP")
    if existing then
        existing:FindFirstChild("Label").Text = label
        existing:FindFirstChild("Label").TextColor3 = C.ESP["Text Color"]
        existing:FindFirstChild("Bar").BackgroundColor3 = C.ESP["Box Color"]
        return
    end
    local bb = Instance.new("BillboardGui")
    bb.Name = "SF_ESP"; bb.Size = UDim2.new(0, 220, 0, 40)
    bb.AlwaysOnTop = true; bb.LightInfluence = 0; bb.MaxDistance = 2000
    bb.Adornee = adornee; bb.Parent = adornee
    SFS.tags[#SFS.tags+1] = bb
    local bar = Instance.new("Frame", bb); bar.Name = "Bar"
    bar.Size = UDim2.new(1, 0, 0, 4); bar.Position = UDim2.new(0, 0, 0.5, -2)
    bar.BackgroundColor3 = C.ESP["Box Color"]; bar.BorderSizePixel = 0
    local t = Instance.new("TextLabel", bb); t.Name = "Label"
    t.Size = UDim2.new(1, 0, 1, 0); t.BackgroundTransparency = 1
    t.Font = Enum.Font.GothamBold; t.TextSize = 13
    t.TextColor3 = C.ESP["Text Color"]; t.TextStrokeTransparency = 0.4
    t.Text = label
end

local function clearTags()
    for _, t in ipairs(SFS.tags) do pcall(function() t:Destroy() end) end
    SFS.tags = {}
end

local rarityRank = {Common=1, Uncommon=2, Rare=3, Legendary=4, Mythic=5, Super=6, Divine=7, Prismatic=8}

task.spawn(function()
    while task.wait(0.5) do
        if not C.ESP["Enable"] then clearTags(); continue end
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        -- Players
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl == LP then continue end
            local c = pl.Character; local part = c and c:FindFirstChild("HumanoidRootPart")
            if part and C.ESP["Players"] then
                local lbl = C.ESP["Show Names"] and pl.Name or ""
                if C.ESP["Show Distance"] and hrp then
                    lbl = lbl .. (lbl ~= "" and "  " or "") .. math.floor((hrp.Position - part.Position).Magnitude) .. "m"
                end
                newTag(part, lbl, "Player")
            end
        end
        -- World scan (plants/pets/sprinklers/mailboxes)
        for _, d in ipairs(Workspace:GetDescendants()) do
            if not d:IsA("Model") then continue end
            local nm = d.Name:lower()
            local prim = d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart")
            if not prim then continue end
            local label, want = nil, false
            if C.ESP["Plants"] and (nm:find("plant") or nm:find("crop") or nm:find("fruit")) then
                local rar = d:GetAttribute("Rarity")
                local mut = d:GetAttribute("Mutation")
                local mrr = rarityRank[C.ESP["Plants Min Rarity"]] or 1
                if (rarityRank[rar] or 0) >= mrr then
                    if (not C.ESP["Mutated Plants Only"]) or (mut and mut ~= "") then
                        label = (mut and (mut.." ") or "") .. d.Name; want = true
                    end
                end
            end
            if C.ESP["Pets"] and (nm:find("pet") or d:GetAttribute("Pet")) then
                if (not C.ESP["Wandering Pets Only"]) or d:GetAttribute("Wandering") then
                    label = "Pet · " .. d.Name; want = true
                end
            end
            if C.ESP["Sprinklers"] and nm:find("sprinkler") then label = "Sprinkler · "..d.Name; want = true end
            if C.ESP["Mailboxes"] and nm:find("mailbox") then label = "Mailbox · "..d.Name; want = true end
            if want then
                if C.ESP["Show Distance"] and hrp then
                    label = label .. "  " .. math.floor((hrp.Position - prim.Position).Magnitude) .. "m"
                end
                newTag(prim, label, "World")
            end
        end
    end
end)

----------------------------------------------------------------------
-- GARDEN / PLANT RESOLVERS
----------------------------------------------------------------------
local function attrOf(obj, ...)
    for _, k in ipairs({...}) do
        local v = obj:GetAttribute(k); if v ~= nil then return v end
    end
end

local function ownerMatches(obj, p)
    local owner = attrOf(obj, "Owner","OwnerName","OwnerUserId","UserId","PlayerId","PlayerName")
    if owner == nil then return nil end -- unknown owner; treat as ambiguous
    return owner == p.Name or owner == p.UserId or tostring(owner) == tostring(p.UserId)
end

local function findGarden(forPlayer)
    forPlayer = forPlayer or LP
    local candidates = {}
    for _, root in ipairs({Workspace, Workspace:FindFirstChild("Farms"), Workspace:FindFirstChild("Plots"),
                           Workspace:FindFirstChild("Gardens"), Workspace:FindFirstChild("PlayerPlots"),
                           Workspace:FindFirstChild("Map") }) do
        if root then
            for _, m in ipairs(root:GetChildren()) do
                if m:IsA("Model") or m:IsA("Folder") then
                    local nm = m.Name:lower()
                    if nm:find("farm") or nm:find("garden") or nm:find("plot") then
                        candidates[#candidates+1] = m
                    end
                end
            end
        end
    end
    for _, m in ipairs(candidates) do
        local match = ownerMatches(m, forPlayer)
        if match == true then return m end
    end
    -- Fallback: pick one whose owner attr explicitly mentions us in descendants
    for _, m in ipairs(candidates) do
        for _, d in ipairs(m:GetDescendants()) do
            if ownerMatches(d, forPlayer) then return m end
        end
    end
    return nil
end

local function isPlant(o)
    if not (o:IsA("Model") or o:IsA("BasePart")) then return false end
    local nm = o.Name:lower()
    if nm:find("plant") or nm:find("crop") or nm:find("fruit") or nm:find("harvest") then return true end
    if attrOf(o, "PlantType","CropType","FruitType","SeedType","Plant") then return true end
    if attrOf(o, "Rarity","Variant","Mutation","Mutations","Weight","GrowthStage","Stage","Ripe","Harvestable") ~= nil then return true end
    return false
end

local function isRipe(o)
    local ripe = attrOf(o, "Ripe","Harvestable","Ready","CanHarvest","IsRipe")
    if ripe == true then return true end
    if ripe == false then return false end
    local stage = attrOf(o, "Stage","GrowthStage","Growth","GrowStage")
    if type(stage) == "string" then
        local s = stage:lower()
        if s == "ripe" or s == "mature" or s == "fullgrown" or s == "ready" or s == "harvestable" then return true end
        if s == "growing" or s == "sapling" or s == "seedling" then return false end
    elseif type(stage) == "number" then
        return stage >= 100 or stage >= 5  -- handles both 0..100 and 1..5 schemes
    end
    -- If a ProximityPrompt with HoldDuration=0 exists, treat as ready
    local pp = o:FindFirstChildWhichIsA("ProximityPrompt", true)
    if pp and pp.Enabled then return true end
    return nil -- unknown; let the harvest attempt try anyway
end

local function partOf(o)
    if o:IsA("BasePart") then return o end
    return o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart")
end

local function collectHarvestables(garden)
    local out = {}
    if garden then
        for _, d in ipairs(garden:GetDescendants()) do
            if isPlant(d) then out[#out+1] = d end
        end
    end
    -- Fallback: scan whole workspace plus RS player folder for plants belonging to us
    if #out == 0 then
        for _, d in ipairs(Workspace:GetDescendants()) do
            if isPlant(d) then
                local own = ownerMatches(d, LP)
                if own ~= false then out[#out+1] = d end
            end
        end
        local rsP = RS:FindFirstChild("Players") or RS:FindFirstChild("PlayerData")
        if rsP then
            local mine = rsP:FindFirstChild(tostring(LP.UserId)) or rsP:FindFirstChild(LP.Name)
            if mine then
                for _, d in ipairs(mine:GetDescendants()) do
                    if isPlant(d) then out[#out+1] = d end
                end
            end
        end
    end
    return out
end

----------------------------------------------------------------------
-- AUTO-PLANT
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(0.8) do
        if not automationOn() then continue end
        if not C["Plant Seed"]["Enable"] then continue end
        if #C["Plant Seed"]["Seed"] == 0 then continue end
        local g = findGarden(); if not g then continue end
        for _, plot in ipairs(g:GetDescendants()) do
            if plot:IsA("BasePart") and plot.Name:lower():find("plot") then
                if not plot:GetAttribute("Occupied") then
                    local seed = C["Plant Seed"]["Seed"][math.random(1, #C["Plant Seed"]["Seed"])]
                    local _ = fireAction("PlantSeed", plot, seed) or fireAction("Plant", plot, seed) or fireAction("Plant_RE", plot, seed)
                end
            end
        end
    end
end)

----------------------------------------------------------------------
-- AUTO-HARVEST  (hardened)
----------------------------------------------------------------------
local stat = { harvested = 0, failed = 0, scanned = 0 }
local function updateHarvLabel()
    pcall(function()
        harvStatLabel:Set("Harvested: "..stat.harvested.."  ·  Failed: "..stat.failed.."  ·  Plants scanned: "..stat.scanned)
    end)
end

local function mutationHit(p, want)
    if #want == 0 then return true end
    local mut = attrOf(p, "Mutation","Mutations","Mutated")
    if type(mut) == "table" then
        for _, m in ipairs(mut) do
            for _, w in ipairs(want) do if m == w then return true end end
        end
    else
        for _, w in ipairs(want) do if mut == w then return true end end
    end
    return false
end

local function passesHarvestFilters(p, cfg)
    if cfg["Skip Favorited"] then
        if attrOf(p, "Favorited","Favorite","IsFavorited") then return false end
    end
    local w = attrOf(p, "Weight","Size","Mass") or 0
    if w < (cfg["Min Weight"] or 0) then return false end
    if #cfg["Rarity"] > 0 then
        local rar = attrOf(p, "Rarity","Variant","Tier")
        local hit = false
        for _, r in ipairs(cfg["Rarity"]) do if r == rar then hit = true; break end end
        if not hit then return false end
    end
    if cfg["Only With Mutation"] then
        local mut = attrOf(p, "Mutation","Mutations","Mutated")
        if type(mut) == "table" then if #mut == 0 then return false end
        elseif (not mut or mut == "") then return false end
    end
    if not mutationHit(p, cfg["Mutation Filter"]) then return false end
    if cfg["Only Ripe"] then
        local r = isRipe(p)
        if r == false then return false end
    end
    return true
end

local function snapTo(p, maxDist)
    local part = partOf(p); if not part then return false end
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return false end
    local d = (hrp.Position - part.Position).Magnitude
    if d > maxDist then
        local saved = hrp.CFrame
        hrp.CFrame = part.CFrame + Vector3.new(0, 2, 0)
        return true, saved
    end
    return true, nil
end

local function firePromptIfAny(p)
    local pp = p:FindFirstChildWhichIsA("ProximityPrompt", true)
    if not pp or not pp.Enabled then return false end
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, pp, 1)
        if ok then return true end
    end
    local ok = pcall(function()
        pp:InputHoldBegin()
        task.wait((pp.HoldDuration or 0) + 0.05)
        pp:InputHoldEnd()
    end)
    return ok
end

local HARVEST_REMOTES = {
    "HarvestPlant","Harvest","CollectCrop","Collect","HarvestCrop","PickFruit",
    "Crops_Collect","CollectFruit","HarvestFruit","Pluck","PickPlant","GrabFruit",
}
local function fireHarvestRemotes(p)
    for _, name in ipairs(HARVEST_REMOTES) do
        if fireAction(name, p) then return true end
    end
    -- Some games expect the Crops folder or a plant ID
    local id = attrOf(p, "ID","Id","PlantId","CropId","Guid")
    if id then
        for _, name in ipairs(HARVEST_REMOTES) do
            if fireAction(name, id) then return true end
        end
    end
    -- Some games expect (player, plant)
    for _, name in ipairs(HARVEST_REMOTES) do
        if fireAction(name, LP, p) then return true end
    end
    return false
end

local function harvestOne(p)
    if C["Auto Harvest"]["Use ProximityPrompt"] then
        if firePromptIfAny(p) then return true end
    end
    if C["Auto Harvest"]["Tween To Plant"] then
        snapTo(p, C["Auto Harvest"]["Tween Distance"] or 12)
    end
    return fireHarvestRemotes(p)
end

task.spawn(function()
    while task.wait(0.4) do
        if not automationOn() then continue end
        if not C["Auto Harvest"]["Enable"] then continue end
        -- Honor pause-during-weather
        if lastWeather and #C.Weather["Pause Farm In"] > 0 then
            local pause = false
            for _, w in ipairs(C.Weather["Pause Farm In"]) do if w == lastWeather then pause = true; break end end
            if pause then continue end
        end
        local g = findGarden()
        local plants = collectHarvestables(g)
        stat.scanned = #plants
        for _, p in ipairs(plants) do
            if not p.Parent then continue end
            if passesHarvestFilters(p, C["Auto Harvest"]) then
                local ok = pcall(function() return harvestOne(p) end)
                if ok then stat.harvested = stat.harvested + 1
                else stat.failed = stat.failed + 1 end
            end
        end
        updateHarvLabel()
    end
end)

-- Pickup dropped items (gold/rainbow seeds, harvested fruits left on ground)
task.spawn(function()
    while task.wait(0.8) do
        if not automationOn() then continue end
        if not C["Auto Harvest"]["Collect Drops Nearby"] then continue end
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end
        local rad = C["Auto Harvest"]["Drop Radius"] or 40
        for _, d in ipairs(Workspace:GetDescendants()) do
            if (d:IsA("BasePart") or d:IsA("Model")) then
                local nm = d.Name:lower()
                if nm:find("drop") or nm:find("seed") or nm:find("gold") or nm:find("rainbow")
                    or nm:find("loose") or nm:find("dropped") or attrOf(d, "Pickup","Droppable","IsDrop") then
                    local pt = partOf(d); if not pt then continue end
                    if (hrp.Position - pt.Position).Magnitude <= rad then
                        local pp = d:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if pp and pp.Enabled then firePromptIfAny(d)
                        else
                            local _ = fireAction("Pickup", d) or fireAction("Collect", d)
                                or fireAction("PickupItem", d) or fireAction("CollectDrop", d)
                                or fireAction("CollectSpecialSeed", d)
                        end
                    end
                end
            end
        end
    end
end)

----------------------------------------------------------------------
-- AUTO-SELL
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(2) do
        local trigger = getgenv().SF_SellNow == true
        getgenv().SF_SellNow = false
        if not automationOn() and not trigger then continue end
        if not (trigger or C["Auto Sell"]["Enable"]) then continue end
        local bp = LP:FindFirstChild("Backpack")
        local count = 0
        if bp then for _ in ipairs(bp:GetChildren()) do count = count + 1 end end
        if (not trigger) and C["Auto Sell"]["Auto Sell On Threshold"] and count < C["Auto Sell"]["Inventory Threshold"] then continue end
        if C["Auto Sell"]["Sell At NPC"] then
            for _, n in ipairs(Workspace:GetDescendants()) do
                if n:IsA("Model") and n.Name:lower():find("sell") then
                    local part = n.PrimaryPart or n:FindFirstChildWhichIsA("BasePart")
                    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                    if part and hrp then hrp.CFrame = part.CFrame + Vector3.new(0, 3, 3); task.wait(0.3) end
                    break
                end
            end
        end
        local _ = fireAction("SellInventory") or fireAction("SellAll") or fireAction("Sell") or fireAction("Sell_RE")
    end
end)

----------------------------------------------------------------------
-- AUTO-BUY: seed / gear / pet / egg / crate
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(3) do
        if not automationOn() then continue end
        if C["Buy Seed"]["Enable"] then
            for _, s in ipairs(C["Buy Seed"]["Seed"]) do
                local _ = fireAction("BuySeedStock", s) or fireAction("BuySeed", s) or fireAction("BuyFromSeedShop", s)
            end
        end
        if C["Buy Gear"]["Enable"] then
            for _, g in ipairs(C["Buy Gear"]["Gear"]) do
                local _ = fireAction("BuyGearStock", g) or fireAction("BuyGear", g) or fireAction("BuyFromGearShop", g)
            end
        end
        if C["Buy Pet"]["Enable"] then
            for _, p in ipairs(C["Buy Pet"]["Pet"]) do
                local _ = fireAction("BuyPet", p) or fireAction("BuyFromPetShop", p)
            end
        end
        if C["Buy Egg"]["Enable"] then
            for _, e in ipairs(C["Buy Egg"]["Egg"]) do
                local _ = fireAction("BuyEgg", e) or fireAction("BuyFromEggShop", e)
            end
        end
        if C.Crate["Enable"] then
            for _, cr in ipairs(C.Crate["Crate"]) do
                for _ = 1, C.Crate["Cap Per Restock"] do
                    local _ = fireAction("BuyCrate", cr) or fireAction("BuyPack", cr) or fireAction("BuyLimitedShop", cr)
                end
            end
        end
    end
end)

----------------------------------------------------------------------
-- AUTO-OPEN EGGS
----------------------------------------------------------------------
task.spawn(function()
    while true do
        if automationOn() and C["Auto Open Egg"]["Enable"] then
            local bp = LP:FindFirstChild("Backpack")
            if bp then
                for _, item in ipairs(bp:GetChildren()) do
                    for _, want in ipairs(C["Auto Open Egg"]["Egg"]) do
                        if item.Name == want then
                            local _ = fireAction("OpenEgg", item.Name) or fireAction("HatchEgg", item.Name) or fireAction("UseEgg", item.Name)
                            task.wait(C["Auto Open Egg"]["Open Delay"] or 1)
                            break
                        end
                    end
                end
            end
        end
        task.wait(1)
    end
end)

----------------------------------------------------------------------
-- WATER + SPRINKLER
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(1.5) do
        if not automationOn() then continue end
        if C.Master["Auto Equip Gear"] and C.Master["Auto Equip Gear Item"] ~= "" then
            local _ = fireAction("EquipGear", C.Master["Auto Equip Gear Item"])
                or fireAction("Equip", C.Master["Auto Equip Gear Item"])
        end
        local g = findGarden(); if not g then continue end
        if C["Use Gear"]["Use Watering Can"] then
            for _, plant in ipairs(g:GetDescendants()) do
                if plant:GetAttribute("Watered") == false then
                    local _ = fireAction("WaterPlant", plant) or fireAction("Water", plant)
                end
            end
        end
        if C["Use Gear"]["Use Sprinkler"] then
            local _ = fireAction("UseSprinkler") or fireAction("DeploySprinkler") or fireAction("PlaceSprinkler")
        end
    end
end)

----------------------------------------------------------------------
-- PET MANAGER
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(5) do
        if not (automationOn() and C.Master["Pet Manager Master"]) then continue end
        if C["Pet Manager"]["Auto Equip Best"] then
            local _ = fireAction("EquipBestPets") or fireAction("AutoEquipPets") or fireAction("EquipBest")
        end
        if C["Pet Manager"]["Equip Big Only"] then fireAction("EquipBigPets") end
        if C["Pet Manager"]["Equip Mega Only"] then fireAction("EquipMegaPets") end
        if C["Pet Manager"]["Auto Feed"] then local _ = fireAction("FeedAllPets") or fireAction("FeedPets") end
        if C["Pet Manager"]["Auto Cleanse"] then local _ = fireAction("CleanseAllPets") or fireAction("CleansePets") end
        if C["Pet Manager"]["Sell Duplicate Pets"] then fireAction("SellDuplicatePets") end
    end
end)

----------------------------------------------------------------------
-- FAVORITE
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(1) do
        if not automationOn() then continue end
        if not C.Favorite["Enable"] then continue end
        local g = findGarden(); if not g then continue end
        for _, p in ipairs(g:GetDescendants()) do
            local r = p:GetAttribute("Rarity"); local m = p:GetAttribute("Mutation"); local w = p:GetAttribute("Weight") or 0
            local rOk = false; for _, x in ipairs(C.Favorite["Rarity Fruits"]) do if x == r then rOk = true; break end end
            local mOk = (#C.Favorite["Mutation"] == 0); for _, x in ipairs(C.Favorite["Mutation"]) do if x == m then mOk = true; break end end
            if rOk and mOk and w >= C.Favorite["Minium Weight"] then
                if not p:GetAttribute("Favorited") then
                    local _ = fireAction("FavoriteItem", p) or fireAction("ToggleFavorite", p)
                end
            end
        end
    end
end)

----------------------------------------------------------------------
-- WEATHER MONITOR
----------------------------------------------------------------------
local lastWeather = ""
task.spawn(function()
    while task.wait(2) do
        if not (C.Master["Weather Automation"]) then continue end
        local wstate = nil
        local wfolder = Workspace:FindFirstChild("Weather") or RS:FindFirstChild("Weather") or RS:FindFirstChild("WeatherState")
        if wfolder then
            for _, c in ipairs(wfolder:GetChildren()) do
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
-- STOCK ALERT
----------------------------------------------------------------------
local seenStock = {}
task.spawn(function()
    while task.wait(8) do
        if not automationOn() then continue end
        if not C["Stock Alert"]["Enable"] then continue end
        local function check(label, container, watch, buyAction)
            if not container then return end
            for _, item in ipairs(container:GetChildren()) do
                for _, want in ipairs(watch) do
                    if item.Name == want and (item:GetAttribute("Stock") or 0) > 0 then
                        local key = label.."_"..want
                        if not seenStock[key] then
                            seenStock[key] = true
                            notify(label.." Stock", want.." available now", 6, "bell")
                            if C["Stock Alert"]["Auto Buy On Hit"] then
                                local _ = fireAction("Buy"..label.."Stock", want) or fireAction("Buy"..label, want)
                            end
                            task.delay(60, function() seenStock[key] = nil end)
                        end
                    end
                end
            end
        end
        local shops = RS:FindFirstChild("Shops") or RS:FindFirstChild("ShopStock") or Workspace:FindFirstChild("Shops")
        if shops then
            check("Seed", shops:FindFirstChild("Seeds") or shops:FindFirstChild("SeedShop"), C["Stock Alert"]["Seed Watch"])
            check("Gear", shops:FindFirstChild("Gears") or shops:FindFirstChild("GearShop"), C["Stock Alert"]["Gear Watch"])
            check("Pet",  shops:FindFirstChild("Pets")  or shops:FindFirstChild("PetShop"),  C["Stock Alert"]["Pet Watch"])
            check("Egg",  shops:FindFirstChild("Eggs")  or shops:FindFirstChild("EggShop"),  C["Stock Alert"]["Egg Watch"])
        end
    end
end)

----------------------------------------------------------------------
-- STEAL
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(3) do
        if not automationOn() then continue end
        if not C.Steal["Enable"] then continue end
        if C.Steal["Only At Night"] then
            local hr = (Lighting.ClockTime or 12)
            if hr >= 6 and hr <= 18 then continue end
        end
        local target = nil
        for _, m in ipairs(Workspace:GetChildren()) do
            if m:IsA("Model") then
                local nm = m.Name:lower()
                if nm:find("farm") or nm:find("garden") then
                    local owner = m:GetAttribute("Owner") or m:GetAttribute("OwnerName")
                    if owner and owner ~= LP.Name and owner ~= LP.UserId then
                        if C.Steal["Target Username"] == "" or tostring(owner) == C.Steal["Target Username"] then
                            target = m; break
                        end
                    end
                end
            end
        end
        if target then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            local part = target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart")
            if hrp and part then hrp.CFrame = part.CFrame + Vector3.new(0, 5, 0) end
            task.wait(0.4)
            for _, p in ipairs(target:GetDescendants()) do
                local _ = fireAction("StealCrop", p) or fireAction("HarvestPlant", p)
            end
            if C.Steal["Auto Return Home"] then
                local mine = findGarden()
                if mine then
                    local pt = mine.PrimaryPart or mine:FindFirstChildWhichIsA("BasePart")
                    if pt and hrp then hrp.CFrame = pt.CFrame + Vector3.new(0, 5, 0) end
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
        if not automationOn() then continue end
        if not C.Defense["Enable"] then continue end
        local mine = findGarden(); if not mine then continue end
        local prim = mine.PrimaryPart or mine:FindFirstChildWhichIsA("BasePart"); if not prim then continue end
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl == LP then continue end
            local c = pl.Character; local h = c and c:FindFirstChild("HumanoidRootPart"); if not h then continue end
            if (h.Position - prim.Position).Magnitude < 80 then
                if C.Defense["Alarm On Intruder"] then notify("Intruder", pl.Name.." near garden", 4, "alert-triangle") end
                if C.Defense["Auto Attack Thieves"] then local _ = fireAction("AttackPlayer", pl) or fireAction("Attack", pl) end
                if C.Defense["Notify Webhook On Steal"] and C.Webhook["Enable"] and C.Webhook["UrlWebhook"] ~= "" then
                    local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
                    if req then
                        pcall(req, {
                            Url = C.Webhook["UrlWebhook"], Method = "POST",
                            Headers = {["Content-Type"]="application/json"},
                            Body = HttpSvc:JSONEncode({content = "Intruder: "..pl.Name})
                        })
                    end
                end
            end
        end
    end
end)

----------------------------------------------------------------------
-- TELEPORT (manual button + loop)
----------------------------------------------------------------------
local function teleportToTarget(name)
    local lc = name:lower()
    -- search by name
    local match
    for _, d in ipairs(Workspace:GetDescendants()) do
        if (d:IsA("BasePart") or d:IsA("Model")) and d.Name:lower():find(lc) then match = d; break end
    end
    -- player anchor
    if not match and C.Teleport["Anchor To Player"] ~= "" then
        local target = Players:FindFirstChild(C.Teleport["Anchor To Player"])
        if target and target.Character then
            match = target.Character:FindFirstChild("HumanoidRootPart")
        end
    end
    -- own garden
    if not match and lc:find("your garden") then
        local g = findGarden(); if g then match = g.PrimaryPart or g:FindFirstChildWhichIsA("BasePart") end
    end
    if not match then return false end
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    local pos = match:IsA("Model") and (match.PrimaryPart and match.PrimaryPart.CFrame or match:GetPivot()) or match.CFrame
    hrp.CFrame = pos + Vector3.new(0, 3, 0)
    return true
end

task.spawn(function()
    while task.wait(0.2) do
        if getgenv().SF_TeleportNow then
            getgenv().SF_TeleportNow = false
            teleportToTarget(C.Teleport["Target"])
        end
    end
end)
task.spawn(function()
    while task.wait(1) do
        if automationOn() and C.Teleport["Auto Loop"] then
            teleportToTarget(C.Teleport["Target"])
            task.wait(C.Teleport["Loop Delay"])
        end
    end
end)

----------------------------------------------------------------------
-- SERVER HOP (low player auto)
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(30) do
        if C.Server["Auto Hop On Low"] and #Players:GetPlayers() <= C.Server["Hop Threshold"] then
            pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
        end
    end
end)

----------------------------------------------------------------------
-- MAILBOX
----------------------------------------------------------------------
task.spawn(function()
    while true do
        local dly = C.Mailbox["Delay"] or 40
        if automationOn() and C.Mailbox["Enable"] and C.Mailbox["Username"] ~= "" then
            for _, s in ipairs(C.Mailbox["Seed"]) do
                local _ = fireAction("MailboxSend", C.Mailbox["Username"], "Seed", s, C.Mailbox["Count Seed"], C.Mailbox["Note"])
                    or fireAction("SendMail", C.Mailbox["Username"], {Type="Seed", Item=s, Count=C.Mailbox["Count Seed"], Note=C.Mailbox["Note"]})
            end
            for _, g in ipairs(C.Mailbox["Gear"]) do
                fireAction("MailboxSend", C.Mailbox["Username"], "Gear", g, C.Mailbox["Count Gear"], C.Mailbox["Note"])
            end
            for _, p in ipairs(C.Mailbox["Pet"]) do
                fireAction("MailboxSend", C.Mailbox["Username"], "Pet", p, C.Mailbox["Count Pet"], C.Mailbox["Note"])
            end
        end
        task.wait(dly)
    end
end)

----------------------------------------------------------------------
-- WEBHOOK profile
----------------------------------------------------------------------
local function postWebhook(payload)
    if not C.Webhook["Enable"] or C.Webhook["UrlWebhook"] == "" then return end
    local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
    if not req then return end
    pcall(req, {
        Url = C.Webhook["UrlWebhook"], Method = "POST",
        Headers = {["Content-Type"]="application/json"},
        Body = HttpSvc:JSONEncode(payload)
    })
end
task.spawn(function()
    while true do
        if C.Webhook["Enable"] and C.Webhook["Send Profile Player"] then
            postWebhook({content = "Profile · "..LP.Name.." · place "..tostring(game.PlaceId).." · server "..tostring(game.JobId)})
        end
        task.wait(C.Webhook["Delay Send Profile Player"] or 180)
    end
end)

----------------------------------------------------------------------
-- TRADING auto-accept
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(2) do
        if not automationOn() then continue end
        if not C.Trading["Enable"] then continue end
        local pg = LP:FindFirstChild("PlayerGui"); if not pg then continue end
        for _, gui in ipairs(pg:GetDescendants()) do
            if gui:IsA("TextButton") and (gui.Text:lower() == "accept" or gui.Name:lower():find("accept")) then
                local sg = gui:FindFirstAncestorOfClass("ScreenGui")
                local who = sg and sg.Name or ""
                local accept = false
                for _, u in ipairs(C.Trading["Auto Accept From"]) do
                    if who:lower():find(u:lower()) then accept = true; break end
                end
                if accept then
                    pcall(function()
                        if type(firesignal) == "function" then firesignal(gui.MouseButton1Click) end
                    end)
                end
            end
        end
    end
end)

----------------------------------------------------------------------
-- GUILD reward claim
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(60) do
        if not (automationOn() and C.Master["Guild Automation"]) then continue end
        if C.Guild["Auto Claim Rewards"] then
            local _ = fireAction("ClaimGuildReward") or fireAction("ClaimGuildRewards") or fireAction("ClaimGuild")
        end
    end
end)

----------------------------------------------------------------------
-- DESTROY CHEAP PLANTS (Main toggle)
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(10) do
        if not automationOn() then continue end
        if not C.Main["Destroy Plants Priced Under 40% Most Expensive Plant"] then continue end
        local g = findGarden(); if not g then continue end
        local prices = {}
        for _, p in ipairs(g:GetDescendants()) do
            local pr = p:GetAttribute("Price") or p:GetAttribute("Value")
            if pr then prices[p] = pr end
        end
        local maxP = 0; for _, v in pairs(prices) do if v > maxP then maxP = v end end
        local cutoff = maxP * 0.4
        for p, v in pairs(prices) do
            if v < cutoff then
                local _ = fireAction("DestroyPlant", p) or fireAction("RemovePlant", p) or fireAction("Shovel", p)
            end
        end
    end
end)

----------------------------------------------------------------------
-- ATTACK STEALERS (Main toggle, separate from Defense)
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(1.5) do
        if not automationOn() then continue end
        if not C.Main["Attack Player Steal Your Fruits"] then continue end
        local mine = findGarden(); if not mine then continue end
        local prim = mine.PrimaryPart or mine:FindFirstChildWhichIsA("BasePart"); if not prim then continue end
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl == LP then continue end
            local c = pl.Character; local h = c and c:FindFirstChild("HumanoidRootPart"); if not h then continue end
            if (h.Position - prim.Position).Magnitude < 60 then
                local _ = fireAction("AttackPlayer", pl) or fireAction("Attack", pl)
            end
        end
    end
end)

----------------------------------------------------------------------
-- COLLECT GOLD/RAINBOW SEED (Main toggle)
----------------------------------------------------------------------
task.spawn(function()
    while task.wait(2) do
        if not automationOn() then continue end
        if not C.Main["Collect Gold/Rainbow Seed"] then continue end
        for _, d in ipairs(Workspace:GetDescendants()) do
            if d:IsA("BasePart") or d:IsA("Model") then
                local nm = d.Name:lower()
                if nm:find("gold") or nm:find("rainbow") then
                    local _ = fireAction("CollectSpecialSeed", d) or fireAction("Collect", d) or fireAction("Pickup", d)
                end
            end
        end
    end
end)

----------------------------------------------------------------------
-- READY
----------------------------------------------------------------------
notify("satisfactoryfactor ready", "Backend active · K to toggle UI", 6, "check-circle")
print("[satisfactoryfactor] backend running; Net.NT="..tostring(Net.NT and "yes" or "no")..", GameEvents="..tostring(Net.GameEvents and Net.GameEvents.Name or "none"))
