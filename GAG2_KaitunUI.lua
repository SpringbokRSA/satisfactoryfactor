print("[SF] step 1: script body entered")
-- satisfactoryfactor | Grow a Garden 2
-- Custom inline UI (no external loader) + real GAG2 remotes.
--   Plant_RE / Sell_Inventory / BuySeedStock / BuyGearStock / Favorite_Item
--   workspace.Farm[N].Important.{Data.Owner, Plant_Locations, Plants_Physical}
--   harvest = fireproximityprompt(plant.ProximityPrompt) when .Enabled

----------------------------------------------------------------------
-- Rosters
----------------------------------------------------------------------
-- REAL GAG2 names (from StockValues runtime dump)
local SEEDS = {"Cactus","Carrot","Strawberry","Tomato","Apple","Bamboo","Corn","Pineapple","Hypnobloom","Rainbow","Blueberry","Tulip","Mushroom","Green Bean","Banana","Grape","Coconut","Mango","Dragon Fruit","Acorn","Cherry","Sunflower","Venus Fly Trap","Pomegranate","Poison Apple","Venom Spitter","Moon Bloom","Dragon's Breath","Ghost Pepper","Poison Ivy","Baby Cactus","Glow Mushroom","Romanesco","Horned Melon","Gold"}
local GEAR  = {"Trowel","Common Sprinkler","Uncommon Sprinkler","Rare Sprinkler","Speed Mushroom","Gnome","Supersize Mushroom","Common Watering Can","Sign","Megaphone","Wheelbarrow","Legendary Sprinkler","Strawberry Sniper","Super Sprinkler","Jump Mushroom","Shrink Mushroom","Invisibility Mushroom","Teleporter","Legendary Pet Teleporter","Mythic Pet Teleporter","Super Pet Teleporter","Super Watering Can","Basic Pot","Flashbang","Player Magnet","Grappling Hook"}
local PETS  = {"Unicorn","Robin","Bee","Owl","Frog","Deer","Bunny","Big Bee","Huge Bee","Big Bunny","Huge Bunny","Big Frog","Huge Frog","Big Deer","Huge Deer","Raccoon","Big Raccoon","Huge Raccoon","Big Robin","Huge Robin","Big Unicorn","Huge Unicorn","Golden Dragonfly","Big Golden Dragonfly","Huge Golden Dragonfly","Monkey","Big Monkey","Huge Monkey","Big Owl","Huge Owl","Ice Serpent","Big Ice Serpent","Huge Ice Serpent","Bear","Big Bear","Huge Bear","Black Dragon","Big Black Dragon","Huge Black Dragon","Turtle","Big Turtle","Huge Turtle"}
local EGGS  = {"Common Egg","Uncommon Egg","Rare Egg","Legendary Egg","Mythic Egg","Bug Egg","Night Egg","Bee Egg","Anti-Bee Egg","Paradise Egg","Exotic Egg"}
local CRATES = {"Light Crate","Arch Crate","Bench Crate","Sign Crate","Ladder Crate","Fence Crate","Conveyor Crate","Picture Frame Crate","Bridge Crate","Seesaw Crate","Teleporter Pad Crate","Owner Door Crate","Spring Crate","Bear Trap Crate","Roleplay Crate","Common Guild Crate","Uncommon Guild Crate","Rare Guild Crate","Epic Guild Crate","Legendary Guild Crate","Mythic Guild Crate","Super Guild Crate"}
local WEATHERS = {"Sunny","Rain","Thunderstorm","SolarFlare","BloodMoon","Frost","MeteorShower","Tornado","Sandstorm","Aurora"}
local RARITY = {"Common","Uncommon","Rare","Legendary","Mythic","Super","Divine","Prismatic"}
local MUTATIONS = {"Starstruck","Bloodlit","Solarflare","Golden","Rainbow","Frozen","Wet","Chilled","Shocked","Chocolate","Moonlit","Burnt","Cooked","Verdant","Honey","Pollinated","Plasma","Voidtouched","Aurora","Meteoric","Disco","Celestial","Zombified"}
local TP_TARGETS = {"Seed Shop","Gear Shop","Pet Shop","Egg Shop","Sell NPC","Your Garden","Spawn"}

----------------------------------------------------------------------
-- Default Config
----------------------------------------------------------------------
getgenv().Config = {
    ["Master"] = { ["Automation"] = true, ["Notifications"] = true, ["Apply Player Overrides"] = false },
    ["Main"] = { ["Max Plant"] = 200, ["Destroy Cheap"] = true, ["Collect Gold/Rainbow"] = true, ["Attack Stealers"] = true, ["FPS Boost"] = true },
    ["Plant Seed"] = { ["Enable"] = true, ["Seed"] = {"Carrot"}, ["Random Points"] = true },
    ["Auto Harvest"] = { ["Enable"] = true, ["Skip Normal"] = false, ["Skip Gold"] = false, ["Skip Rainbow"] = false, ["Min Weight"] = 0, ["Skip Favorited"] = true, ["Use Walk"] = true, ["Walk Max Wait"] = 4 },
    ["Auto Sell"] = { ["Enable"] = true, ["Threshold"] = 80, ["NPC X"] = 62, ["NPC Y"] = 4, ["NPC Z"] = -26 },
    ["Buy Seed"] = { ["Enable"] = true, ["Seed"] = {"Carrot","Tomato","Blueberry"} },
    ["Buy Gear"] = { ["Enable"] = true, ["Gear"] = {"Master Sprinkler"} },
    ["Buy Pet"]  = { ["Enable"] = false, ["Pet"] = {} },
    ["Buy Egg"]  = { ["Enable"] = false, ["Egg"] = {} },
    ["Auto Open Egg"] = { ["Enable"] = false, ["Open Delay"] = 1 },
    ["Use Gear"] = { ["Watering Can"] = true, ["Sprinkler"] = true, ["Auto Equip"] = false, ["Gear"] = "Master Sprinkler" },
    ["Pet Manager"] = { ["Enable"] = true, ["Equip Best"] = true, ["Auto Feed"] = true, ["Auto Cleanse"] = true },
    ["Favorite"] = { ["Enable"] = false, ["Min Weight"] = 20 },
    ["Weather"] = { ["Notify"] = true, ["Pause Bad"] = false },
    ["Stock Alert"] = { ["Enable"] = true, ["Auto Buy On Hit"] = true },
    ["Steal"] = { ["Enable"] = false, ["Only At Night"] = true },
    ["Defense"] = { ["Enable"] = true, ["Attack Thieves"] = true, ["Alarm"] = true },
    ["Teleport"] = { ["Target"] = "Seed Shop", ["Loop"] = false, ["Loop Delay"] = 30 },
    ["Player"] = { ["Anti AFK"] = true, ["Walk Speed"] = 16, ["Jump Power"] = 50, ["Infinite Jump"] = false, ["Noclip"] = false, ["Fly"] = false, ["Fly Speed"] = 60, ["No Fall Damage"] = true, ["Auto Reconnect"] = true },
    ["Server"] = { ["Auto Hop"] = false, ["Hop Threshold"] = 5, ["Auto Rejoin"] = true },
    ["ESP"] = { ["Enable"] = false, ["Players"] = true, ["Plants"] = false },
    ["Mailbox"] = { ["Enable"] = false, ["Username"] = "", ["Delay"] = 40 },
    ["Webhook"] = { ["Enable"] = false, ["URL"] = "" },
    ["Misc"] = { ["Mute Sounds"] = false, ["Bypass Idle Kick"] = true },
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
    for _, c in ipairs(getgenv().SF_State.connections or {}) do pcall(function() c:Disconnect() end) end
    for _, g in ipairs(getgenv().SF_State.guis or {}) do pcall(function() g:Destroy() end) end
    for _, t in ipairs(getgenv().SF_State.tags or {}) do pcall(function() t:Destroy() end) end
end
getgenv().SF_State = { connections = {}, guis = {}, tags = {} }
local SFS = getgenv().SF_State
local function trackConn(c) SFS.connections[#SFS.connections+1] = c; return c end

----------------------------------------------------------------------
-- ============== CUSTOM UI LIBRARY  (inline, no external) ==========
----------------------------------------------------------------------
print("[SF] step 4: building custom UI")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

local THEME = {
    Bg       = Color3.fromRGB(20, 18, 28),
    Bg2      = Color3.fromRGB(28, 25, 38),
    Bg3      = Color3.fromRGB(38, 33, 52),
    Accent   = Color3.fromRGB(170, 85, 255),
    AccentDk = Color3.fromRGB(120, 60, 200),
    Text     = Color3.fromRGB(235, 230, 245),
    TextDim  = Color3.fromRGB(160, 155, 175),
    Good     = Color3.fromRGB(80, 200, 120),
    Bad      = Color3.fromRGB(220, 80, 80),
}

-- Try parenting to CoreGui for executor; PlayerGui as fallback
local function uiParent()
    local cg = game:GetService("CoreGui")
    if pcall(function() return cg.Name end) then return cg end
    return PlayerGui
end

local sg = Instance.new("ScreenGui")
sg.Name = "SatisfactoryFactor"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = uiParent()
SFS.guis[#SFS.guis+1] = sg

local function corner(parent, r) local c = Instance.new("UICorner", parent); c.CornerRadius = UDim.new(0, r or 6); return c end
local function stroke(parent, color, thick) local s = Instance.new("UIStroke", parent); s.Color = color; s.Thickness = thick or 1; return s end
local function pad(parent, n) local p = Instance.new("UIPadding", parent); p.PaddingTop = UDim.new(0, n); p.PaddingBottom = UDim.new(0, n); p.PaddingLeft = UDim.new(0, n); p.PaddingRight = UDim.new(0, n); return p end

-- ----------- Main window -----------
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.Size = UDim2.fromOffset(640, 420)
Main.BackgroundColor3 = THEME.Bg
Main.BorderSizePixel = 0
Main.Parent = sg
corner(Main, 10); stroke(Main, THEME.Accent, 1)

-- ----------- Title bar -----------
local TitleBar = Instance.new("Frame", Main)
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 36)
TitleBar.BackgroundColor3 = THEME.Bg2
TitleBar.BorderSizePixel = 0
corner(TitleBar, 10)

local TitleBarFix = Instance.new("Frame", TitleBar) -- mask bottom corners
TitleBarFix.Size = UDim2.new(1, 0, 0, 10); TitleBarFix.Position = UDim2.new(0, 0, 1, -10)
TitleBarFix.BackgroundColor3 = THEME.Bg2; TitleBarFix.BorderSizePixel = 0

local TitleLabel = Instance.new("TextLabel", TitleBar)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 14, 0, 0); TitleLabel.Size = UDim2.new(1, -100, 1, 0)
TitleLabel.Font = Enum.Font.GothamBold; TitleLabel.TextSize = 15
TitleLabel.TextColor3 = THEME.Text; TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Text = "satisfactoryfactor  |  Grow a Garden 2"

local function makeCloseBtn(text, x, color, cb)
    local b = Instance.new("TextButton", TitleBar)
    b.AnchorPoint = Vector2.new(1, 0.5); b.Position = UDim2.new(1, x, 0.5, 0)
    b.Size = UDim2.fromOffset(26, 22)
    b.BackgroundColor3 = color; b.BorderSizePixel = 0
    b.Text = text; b.Font = Enum.Font.GothamBold; b.TextSize = 14; b.TextColor3 = THEME.Text
    corner(b, 4)
    b.MouseButton1Click:Connect(cb)
    return b
end

local minimized = false
local Body
makeCloseBtn("_", -34, THEME.Bg3, function()
    minimized = not minimized
    Body.Visible = not minimized
    Main.Size = minimized and UDim2.fromOffset(640, 36) or UDim2.fromOffset(640, 420)
end)
makeCloseBtn("X", -6, THEME.Bad, function() sg.Enabled = false end)

-- Drag
do
    local dragging, dragStart, startPos
    TitleBar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = i.Position; startPos = Main.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

-- ----------- Body (sidebar + content) -----------
Body = Instance.new("Frame", Main)
Body.Position = UDim2.new(0, 0, 0, 36); Body.Size = UDim2.new(1, 0, 1, -36)
Body.BackgroundTransparency = 1

local Sidebar = Instance.new("ScrollingFrame", Body)
Sidebar.Position = UDim2.new(0, 8, 0, 8); Sidebar.Size = UDim2.new(0, 150, 1, -16)
Sidebar.BackgroundColor3 = THEME.Bg2; Sidebar.BorderSizePixel = 0
Sidebar.ScrollBarThickness = 3; Sidebar.ScrollBarImageColor3 = THEME.Accent
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.AutomaticCanvasSize = Enum.AutomaticSize.Y
corner(Sidebar, 6)
local sbLayout = Instance.new("UIListLayout", Sidebar)
sbLayout.Padding = UDim.new(0, 4); sbLayout.SortOrder = Enum.SortOrder.LayoutOrder
pad(Sidebar, 6)

local ContentHolder = Instance.new("Frame", Body)
ContentHolder.Position = UDim2.new(0, 166, 0, 8); ContentHolder.Size = UDim2.new(1, -174, 1, -16)
ContentHolder.BackgroundColor3 = THEME.Bg2; ContentHolder.BorderSizePixel = 0
corner(ContentHolder, 6)

-- ----------- Tabs API -----------
local Tabs = {}
local activeTab

local function selectTab(tab)
    for _, t in ipairs(Tabs) do
        t.Page.Visible = (t == tab)
        t.Button.BackgroundColor3 = (t == tab) and THEME.Accent or THEME.Bg3
    end
    activeTab = tab
end

local function createTab(name)
    local btn = Instance.new("TextButton", Sidebar)
    btn.Size = UDim2.new(1, 0, 0, 28); btn.BackgroundColor3 = THEME.Bg3; btn.BorderSizePixel = 0
    btn.Text = name; btn.Font = Enum.Font.Gotham; btn.TextSize = 13; btn.TextColor3 = THEME.Text
    corner(btn, 4)

    local page = Instance.new("ScrollingFrame", ContentHolder)
    page.Size = UDim2.new(1, 0, 1, 0); page.BackgroundTransparency = 1
    page.ScrollBarThickness = 4; page.ScrollBarImageColor3 = THEME.Accent
    page.CanvasSize = UDim2.new(0, 0, 0, 0); page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    local layout = Instance.new("UIListLayout", page); layout.Padding = UDim.new(0, 6); layout.SortOrder = Enum.SortOrder.LayoutOrder
    pad(page, 10)

    local tab = { Page = page, Button = btn, Name = name }
    Tabs[#Tabs+1] = tab
    btn.MouseButton1Click:Connect(function() selectTab(tab) end)
    if not activeTab then selectTab(tab) end
    return tab
end

-- Widget helpers
local function addRow(tab, h)
    local r = Instance.new("Frame", tab.Page)
    r.Size = UDim2.new(1, -8, 0, h or 30); r.BackgroundColor3 = THEME.Bg3; r.BorderSizePixel = 0
    corner(r, 5)
    return r
end

local function addSection(tab, text)
    local lbl = Instance.new("TextLabel", tab.Page)
    lbl.Size = UDim2.new(1, -8, 0, 22); lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 13; lbl.TextColor3 = THEME.Accent
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = text
end

local function addLabel(tab, text)
    local lbl = Instance.new("TextLabel", tab.Page)
    lbl.Size = UDim2.new(1, -8, 0, 20); lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12; lbl.TextColor3 = THEME.TextDim
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = text
    return lbl
end

local function addToggle(tab, name, getVal, setVal)
    local r = addRow(tab, 32)
    local lbl = Instance.new("TextLabel", r)
    lbl.Position = UDim2.new(0, 10, 0, 0); lbl.Size = UDim2.new(1, -60, 1, 0); lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 13; lbl.TextColor3 = THEME.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = name

    local switch = Instance.new("TextButton", r)
    switch.AnchorPoint = Vector2.new(1, 0.5); switch.Position = UDim2.new(1, -10, 0.5, 0)
    switch.Size = UDim2.fromOffset(42, 20); switch.BorderSizePixel = 0; switch.Text = ""
    corner(switch, 10)

    local dot = Instance.new("Frame", switch)
    dot.AnchorPoint = Vector2.new(0, 0.5); dot.Size = UDim2.fromOffset(16, 16)
    dot.BorderSizePixel = 0; dot.BackgroundColor3 = THEME.Text
    corner(dot, 8)

    local function paint()
        local v = getVal()
        switch.BackgroundColor3 = v and THEME.Accent or THEME.Bg
        TweenService:Create(dot, TweenInfo.new(0.15), { Position = v and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) }):Play()
    end
    paint()

    switch.MouseButton1Click:Connect(function() setVal(not getVal()); paint() end)
    return { Set = function(_, v) setVal(v); paint() end, Get = getVal }
end

local function addSlider(tab, name, min, max, step, getVal, setVal, suffix)
    local r = addRow(tab, 48)
    local lbl = Instance.new("TextLabel", r)
    lbl.Position = UDim2.new(0, 10, 0, 4); lbl.Size = UDim2.new(1, -20, 0, 18); lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12; lbl.TextColor3 = THEME.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left

    local track = Instance.new("Frame", r)
    track.Position = UDim2.new(0, 10, 0, 28); track.Size = UDim2.new(1, -20, 0, 8)
    track.BackgroundColor3 = THEME.Bg; track.BorderSizePixel = 0
    corner(track, 4)

    local fill = Instance.new("Frame", track)
    fill.BackgroundColor3 = THEME.Accent; fill.BorderSizePixel = 0; fill.Size = UDim2.new(0, 0, 1, 0)
    corner(fill, 4)

    local function paint()
        local v = getVal()
        local p = (v - min) / (max - min)
        fill.Size = UDim2.new(p, 0, 1, 0)
        lbl.Text = name .. ": " .. tostring(v) .. (suffix or "")
    end
    paint()

    local dragging
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true end
    end)
    UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
    end)
    UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local rel = math.clamp((i.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            local v = min + (max - min) * rel
            v = math.floor(v / step + 0.5) * step
            setVal(v); paint()
        end
    end)
    return { Set = function(_, v) setVal(v); paint() end }
end

local function addButton(tab, name, cb)
    local r = addRow(tab, 32)
    local b = Instance.new("TextButton", r)
    b.Size = UDim2.new(1, 0, 1, 0); b.BackgroundTransparency = 1; b.Text = name
    b.Font = Enum.Font.GothamBold; b.TextSize = 13; b.TextColor3 = THEME.Text
    b.MouseButton1Click:Connect(cb)
    return b
end

local function addInput(tab, name, placeholder, getVal, setVal)
    local r = addRow(tab, 32)
    local lbl = Instance.new("TextLabel", r)
    lbl.Position = UDim2.new(0, 10, 0, 0); lbl.Size = UDim2.new(0, 140, 1, 0); lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12; lbl.TextColor3 = THEME.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = name

    local tb = Instance.new("TextBox", r)
    tb.Position = UDim2.new(0, 150, 0, 4); tb.Size = UDim2.new(1, -160, 1, -8)
    tb.BackgroundColor3 = THEME.Bg; tb.BorderSizePixel = 0
    tb.Text = getVal() or ""; tb.PlaceholderText = placeholder or ""
    tb.Font = Enum.Font.Code; tb.TextSize = 12; tb.TextColor3 = THEME.Text
    tb.PlaceholderColor3 = THEME.TextDim; tb.ClearTextOnFocus = false
    corner(tb, 4)
    tb.FocusLost:Connect(function() setVal(tb.Text) end)
end

local function addDropdown(tab, name, options, multi, getVal, setVal)
    local r = addRow(tab, 32)
    local lbl = Instance.new("TextLabel", r)
    lbl.Position = UDim2.new(0, 10, 0, 0); lbl.Size = UDim2.new(0, 140, 1, 0); lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12; lbl.TextColor3 = THEME.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Text = name

    local btn = Instance.new("TextButton", r)
    btn.Position = UDim2.new(0, 150, 0, 4); btn.Size = UDim2.new(1, -160, 1, -8)
    btn.BackgroundColor3 = THEME.Bg; btn.BorderSizePixel = 0
    btn.Font = Enum.Font.Gotham; btn.TextSize = 12; btn.TextColor3 = THEME.Text
    corner(btn, 4)

    local function preview()
        local v = getVal()
        if multi then
            if type(v) == "table" and #v > 0 then
                btn.Text = (#v <= 3) and table.concat(v, ", ") or (#v .. " selected")
            else btn.Text = "(none)" end
        else
            btn.Text = tostring(v or "(none)")
        end
    end
    preview()

    local listFrame
    btn.MouseButton1Click:Connect(function()
        if listFrame then listFrame:Destroy(); listFrame = nil; return end
        listFrame = Instance.new("Frame", sg)
        listFrame.Size = UDim2.fromOffset(220, math.min(240, 8 + #options * 26))
        listFrame.BackgroundColor3 = THEME.Bg2; listFrame.BorderSizePixel = 0
        listFrame.Position = UDim2.fromOffset(btn.AbsolutePosition.X, btn.AbsolutePosition.Y + btn.AbsoluteSize.Y + 2)
        listFrame.ZIndex = 50
        corner(listFrame, 5); stroke(listFrame, THEME.Accent, 1)

        local scroll = Instance.new("ScrollingFrame", listFrame)
        scroll.Size = UDim2.new(1, -4, 1, -4); scroll.Position = UDim2.new(0, 2, 0, 2)
        scroll.BackgroundTransparency = 1; scroll.ScrollBarThickness = 3
        scroll.ScrollBarImageColor3 = THEME.Accent; scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
        scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; scroll.ZIndex = 50
        local lay = Instance.new("UIListLayout", scroll); lay.Padding = UDim.new(0, 2)
        pad(scroll, 4)

        local function selected(opt)
            local v = getVal()
            if multi then for _, x in ipairs(v or {}) do if x == opt then return true end end; return false
            else return v == opt end
        end

        for _, opt in ipairs(options) do
            local row = Instance.new("TextButton", scroll)
            row.Size = UDim2.new(1, 0, 0, 22); row.BorderSizePixel = 0
            row.BackgroundColor3 = selected(opt) and THEME.Accent or THEME.Bg3
            row.Text = opt; row.Font = Enum.Font.Gotham; row.TextSize = 12; row.TextColor3 = THEME.Text
            row.ZIndex = 51
            corner(row, 3)
            row.MouseButton1Click:Connect(function()
                if multi then
                    local v = table.clone(getVal() or {})
                    local found
                    for i, x in ipairs(v) do if x == opt then found = i; break end end
                    if found then table.remove(v, found) else v[#v+1] = opt end
                    setVal(v); row.BackgroundColor3 = selected(opt) and THEME.Accent or THEME.Bg3
                else
                    setVal(opt); preview(); listFrame:Destroy(); listFrame = nil
                end
                preview()
            end)
        end
    end)
    return { Refresh = preview }
end

----------------------------------------------------------------------
-- ============== UI: TABS  ============================================
----------------------------------------------------------------------
local Home = createTab("Home")
addSection(Home, "satisfactoryfactor")
addLabel(Home, "Custom inline UI - no external loader")
addSection(Home, "Quick Toggles")
addToggle(Home, "Auto Collect Fruits", function() return C["Auto Harvest"]["Enable"] end, function(v) C["Auto Harvest"]["Enable"] = v end)
addToggle(Home, "Auto Buy Fruits / Seeds", function() return C["Buy Seed"]["Enable"] end, function(v) C["Buy Seed"]["Enable"] = v end)
addToggle(Home, "Auto Sell", function() return C["Auto Sell"]["Enable"] end, function(v) C["Auto Sell"]["Enable"] = v end)
addToggle(Home, "Auto Plant Seeds", function() return C["Plant Seed"]["Enable"] end, function(v) C["Plant Seed"]["Enable"] = v end)
addSection(Home, "Master")
addToggle(Home, "Backend Workers Enabled", function() return C.Master["Automation"] end, function(v) C.Master["Automation"] = v end)
addToggle(Home, "Show Notifications", function() return C.Master["Notifications"] end, function(v) C.Master["Notifications"] = v end)
addButton(Home, "TURN ON EVERYTHING (farming)", function()
    C["Auto Harvest"]["Enable"] = true; C["Buy Seed"]["Enable"] = true; C["Auto Sell"]["Enable"] = true; C["Plant Seed"]["Enable"] = true
    C["Buy Gear"]["Enable"] = true; C["Use Gear"]["Watering Can"] = true; C["Use Gear"]["Sprinkler"] = true
    C["Pet Manager"]["Enable"] = true; C["Defense"]["Enable"] = true
    C.Player["Anti AFK"] = true; C.Player["No Fall Damage"] = true; C.Player["Auto Reconnect"] = true
    selectTab(Home) -- refresh
end)
addButton(Home, "TURN OFF EVERYTHING", function()
    for _, key in ipairs({"Auto Harvest","Buy Seed","Auto Sell","Plant Seed","Buy Gear","Pet Manager","Defense"}) do
        if C[key] then C[key]["Enable"] = false end
    end
    C["Use Gear"]["Watering Can"] = false; C["Use Gear"]["Sprinkler"] = false
    selectTab(Home)
end)
addButton(Home, "Unload UI", function() sg:Destroy() end)

local Plant = createTab("Plant")
addSection(Plant, "Auto Plant")
addToggle(Plant, "Auto Plant Seeds", function() return C["Plant Seed"]["Enable"] end, function(v) C["Plant Seed"]["Enable"] = v end)
addToggle(Plant, "Plant at Random Points", function() return C["Plant Seed"]["Random Points"] end, function(v) C["Plant Seed"]["Random Points"] = v end)
addDropdown(Plant, "Seed(s)", SEEDS, true, function() return C["Plant Seed"]["Seed"] end, function(v) C["Plant Seed"]["Seed"] = v end)

local Harv = createTab("Harvest")
addSection(Harv, "Auto Collect Fruits")
addToggle(Harv, "Enable", function() return C["Auto Harvest"]["Enable"] end, function(v) C["Auto Harvest"]["Enable"] = v end)
addToggle(Harv, "Skip Normal Variant", function() return C["Auto Harvest"]["Skip Normal"] end, function(v) C["Auto Harvest"]["Skip Normal"] = v end)
addToggle(Harv, "Skip Gold Variant", function() return C["Auto Harvest"]["Skip Gold"] end, function(v) C["Auto Harvest"]["Skip Gold"] = v end)
addToggle(Harv, "Skip Rainbow Variant", function() return C["Auto Harvest"]["Skip Rainbow"] end, function(v) C["Auto Harvest"]["Skip Rainbow"] = v end)
addToggle(Harv, "Skip Favorited", function() return C["Auto Harvest"]["Skip Favorited"] end, function(v) C["Auto Harvest"]["Skip Favorited"] = v end)
addToggle(Harv, "Walk To Plants", function() return C["Auto Harvest"]["Use Walk"] end, function(v) C["Auto Harvest"]["Use Walk"] = v end)
addSlider(Harv, "Walk Max Wait", 1, 30, 1, function() return C["Auto Harvest"]["Walk Max Wait"] end, function(v) C["Auto Harvest"]["Walk Max Wait"] = v end, " s")
addSlider(Harv, "Min Weight", 0, 500, 1, function() return C["Auto Harvest"]["Min Weight"] end, function(v) C["Auto Harvest"]["Min Weight"] = v end, " kg")
local harvStat = addLabel(Harv, "Harvested: 0   Scanned: 0")

local Sell = createTab("Sell")
addSection(Sell, "Auto Sell")
addToggle(Sell, "Enable", function() return C["Auto Sell"]["Enable"] end, function(v) C["Auto Sell"]["Enable"] = v end)
addSlider(Sell, "Threshold", 10, 200, 5, function() return C["Auto Sell"]["Threshold"] end, function(v) C["Auto Sell"]["Threshold"] = v end, " items")
addButton(Sell, "Sell All Now", function() getgenv().SF_SellNow = true end)

local Buy = createTab("Buy")
addSection(Buy, "Auto Buy")
addToggle(Buy, "Auto Buy Seed", function() return C["Buy Seed"]["Enable"] end, function(v) C["Buy Seed"]["Enable"] = v end)
addDropdown(Buy, "Seeds", SEEDS, true, function() return C["Buy Seed"]["Seed"] end, function(v) C["Buy Seed"]["Seed"] = v end)
addToggle(Buy, "Auto Buy Gear", function() return C["Buy Gear"]["Enable"] end, function(v) C["Buy Gear"]["Enable"] = v end)
addDropdown(Buy, "Gear", GEAR, true, function() return C["Buy Gear"]["Gear"] end, function(v) C["Buy Gear"]["Gear"] = v end)
addToggle(Buy, "Auto Buy Pet", function() return C["Buy Pet"]["Enable"] end, function(v) C["Buy Pet"]["Enable"] = v end)
addDropdown(Buy, "Pets", PETS, true, function() return C["Buy Pet"]["Pet"] end, function(v) C["Buy Pet"]["Pet"] = v end)
addToggle(Buy, "Auto Buy Egg", function() return C["Buy Egg"]["Enable"] end, function(v) C["Buy Egg"]["Enable"] = v end)
addDropdown(Buy, "Eggs", EGGS, true, function() return C["Buy Egg"]["Egg"] end, function(v) C["Buy Egg"]["Egg"] = v end)
addToggle(Buy, "Auto Open Eggs", function() return C["Auto Open Egg"]["Enable"] end, function(v) C["Auto Open Egg"]["Enable"] = v end)

local UseG = createTab("Use Gear")
addToggle(UseG, "Use Watering Can", function() return C["Use Gear"]["Watering Can"] end, function(v) C["Use Gear"]["Watering Can"] = v end)
addToggle(UseG, "Use Sprinkler", function() return C["Use Gear"]["Sprinkler"] end, function(v) C["Use Gear"]["Sprinkler"] = v end)
addToggle(UseG, "Auto Equip Gear", function() return C["Use Gear"]["Auto Equip"] end, function(v) C["Use Gear"]["Auto Equip"] = v end)
addDropdown(UseG, "Gear", GEAR, false, function() return C["Use Gear"]["Gear"] end, function(v) C["Use Gear"]["Gear"] = v end)

local PM = createTab("Pets")
addToggle(PM, "Pet Manager", function() return C["Pet Manager"]["Enable"] end, function(v) C["Pet Manager"]["Enable"] = v end)
addToggle(PM, "Equip Best", function() return C["Pet Manager"]["Equip Best"] end, function(v) C["Pet Manager"]["Equip Best"] = v end)
addToggle(PM, "Auto Feed", function() return C["Pet Manager"]["Auto Feed"] end, function(v) C["Pet Manager"]["Auto Feed"] = v end)
addToggle(PM, "Auto Cleanse", function() return C["Pet Manager"]["Auto Cleanse"] end, function(v) C["Pet Manager"]["Auto Cleanse"] = v end)

local Def = createTab("Defense")
addToggle(Def, "Defense Enabled", function() return C.Defense["Enable"] end, function(v) C.Defense["Enable"] = v end)
addToggle(Def, "Auto Attack Thieves", function() return C.Defense["Attack Thieves"] end, function(v) C.Defense["Attack Thieves"] = v end)
addToggle(Def, "Alarm On Intruder", function() return C.Defense["Alarm"] end, function(v) C.Defense["Alarm"] = v end)

local Pl = createTab("Player")
addToggle(Pl, "Apply Stat Overrides", function() return C.Master["Apply Player Overrides"] end, function(v) C.Master["Apply Player Overrides"] = v end)
addToggle(Pl, "Anti-AFK", function() return C.Player["Anti AFK"] end, function(v) C.Player["Anti AFK"] = v end)
addSlider(Pl, "Walk Speed", 16, 200, 1, function() return C.Player["Walk Speed"] end, function(v) C.Player["Walk Speed"] = v end)
addSlider(Pl, "Jump Power", 50, 500, 5, function() return C.Player["Jump Power"] end, function(v) C.Player["Jump Power"] = v end)
addToggle(Pl, "Infinite Jump", function() return C.Player["Infinite Jump"] end, function(v) C.Player["Infinite Jump"] = v end)
addToggle(Pl, "Noclip", function() return C.Player["Noclip"] end, function(v) C.Player["Noclip"] = v end)
addToggle(Pl, "Fly", function() return C.Player["Fly"] end, function(v) C.Player["Fly"] = v end)
addSlider(Pl, "Fly Speed", 10, 500, 5, function() return C.Player["Fly Speed"] end, function(v) C.Player["Fly Speed"] = v end)
addToggle(Pl, "No Fall Damage", function() return C.Player["No Fall Damage"] end, function(v) C.Player["No Fall Damage"] = v end)
addToggle(Pl, "Auto Reconnect", function() return C.Player["Auto Reconnect"] end, function(v) C.Player["Auto Reconnect"] = v end)

local Sv = createTab("Server")
addToggle(Sv, "Auto Hop On Low", function() return C.Server["Auto Hop"] end, function(v) C.Server["Auto Hop"] = v end)
addSlider(Sv, "Hop Threshold", 1, 50, 1, function() return C.Server["Hop Threshold"] end, function(v) C.Server["Hop Threshold"] = v end)
addToggle(Sv, "Auto Rejoin On Crash", function() return C.Server["Auto Rejoin"] end, function(v) C.Server["Auto Rejoin"] = v end)
addButton(Sv, "Server Hop Now", function() pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId, LP) end) end)
addButton(Sv, "Rejoin Same Server", function() pcall(function() game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end) end)

local TP = createTab("Teleport")
addDropdown(TP, "Target", TP_TARGETS, false, function() return C.Teleport["Target"] end, function(v) C.Teleport["Target"] = v end)
addButton(TP, "Teleport Now", function() getgenv().SF_TPNow = true end)
addToggle(TP, "Loop Teleport", function() return C.Teleport["Loop"] end, function(v) C.Teleport["Loop"] = v end)
addSlider(TP, "Loop Delay", 1, 300, 1, function() return C.Teleport["Loop Delay"] end, function(v) C.Teleport["Loop Delay"] = v end, " s")

local Dump = createTab("Dump Source")
addSection(Dump, "Decompile + write client source to disk")
addLabel(Dump, "Writes to <Solara workspace>/SF_GAG2_Dump/")
addLabel(Dump, "Only CLIENT scripts (server code is unreachable)")
local dumpStatus = addLabel(Dump, "Idle")

local function safePath(s)
    return s:gsub("^game%.", ""):gsub("%.", "/"):gsub("[<>:\"|?*]", "_")
end

local function dumpService(serviceName, label)
    if type(decompile) ~= "function" then notify("No decompiler", "decompile() unavailable in this executor", 5); return end
    if type(writefile) ~= "function" then notify("No writefile", "writefile() unavailable", 5); return end
    task.spawn(function()
        local svc = game:GetService(serviceName)
        if not svc then notify("Service?", serviceName.." not found", 4); return end
        local base = "SF_GAG2_Dump/"..label
        pcall(function() makefolder("SF_GAG2_Dump") end)
        pcall(function() makefolder(base) end)
        local descendants = svc:GetDescendants()
        local total = #descendants
        local dumped, failed, skipped = 0, 0, 0
        local createdFolders = {}
        for i, d in ipairs(descendants) do
            if d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("Script") then
                local rel = safePath(d:GetFullName()):gsub("^[^/]+/", "")
                local file = base .. "/" .. rel .. ".lua"
                -- Pre-create folders
                local parts = {}
                for part in file:gmatch("[^/]+") do parts[#parts+1] = part end
                parts[#parts] = nil
                local acc = ""
                for _, p in ipairs(parts) do
                    acc = (acc == "" and p) or (acc.."/"..p)
                    if not createdFolders[acc] then
                        createdFolders[acc] = true
                        pcall(function() makefolder(acc) end)
                    end
                end
                local ok, src = pcall(decompile, d)
                if ok and src and #src > 5 then
                    local ok2 = pcall(writefile, file, src)
                    if ok2 then dumped = dumped + 1 else failed = failed + 1 end
                else failed = failed + 1 end
            else skipped = skipped + 1 end
            if i % 20 == 0 then
                pcall(function() dumpStatus.Text = label.." "..i.."/"..total.."   dumped="..dumped.."  fail="..failed end)
                task.wait()
            end
        end
        pcall(function() dumpStatus.Text = label.." DONE   dumped="..dumped.."  fail="..failed.."  total="..total end)
        notify("Dumped "..label, dumped.." scripts written to "..base, 8)
        print("[SF] "..label.." dumped="..dumped.." fail="..failed.." total="..total)
    end)
end

addButton(Dump, "Dump ReplicatedStorage (modules + remotes)", function()
    dumpService("ReplicatedStorage", "ReplicatedStorage")
end)
addButton(Dump, "Dump ReplicatedFirst (early loaders)", function()
    dumpService("ReplicatedFirst", "ReplicatedFirst")
end)
addButton(Dump, "Dump StarterPlayer (LocalScripts)", function()
    dumpService("StarterPlayer", "StarterPlayer")
end)
addButton(Dump, "Dump StarterGui (UI scripts)", function()
    dumpService("StarterGui", "StarterGui")
end)
addButton(Dump, "Dump StarterPack", function()
    dumpService("StarterPack", "StarterPack")
end)
addButton(Dump, "Dump PlayerScripts (running localscripts)", function()
    if type(decompile) ~= "function" then notify("No decompiler", "n/a", 4); return end
    if type(writefile) ~= "function" then notify("No writefile", "n/a", 4); return end
    task.spawn(function()
        local ps = LP:FindFirstChild("PlayerScripts")
        if not ps then notify("PlayerScripts", "not found", 4); return end
        local base = "SF_GAG2_Dump/PlayerScripts"
        pcall(function() makefolder("SF_GAG2_Dump") end); pcall(function() makefolder(base) end)
        local d, f = 0, 0
        for _, c in ipairs(ps:GetDescendants()) do
            if c:IsA("LocalScript") or c:IsA("ModuleScript") then
                local ok, src = pcall(decompile, c)
                if ok and src and #src > 5 then
                    local rel = c:GetFullName():gsub("^game%.", ""):gsub("%.", "_"):gsub("[<>:\"/\\|?*]", "_")
                    local ok2 = pcall(writefile, base.."/"..rel..".lua", src)
                    if ok2 then d = d + 1 else f = f + 1 end
                else f = f + 1 end
            end
        end
        pcall(function() dumpStatus.Text = "PlayerScripts DONE  dumped="..d.."  fail="..f end)
        notify("PlayerScripts done", d.." dumped", 6)
    end)
end)
addButton(Dump, "DUMP EVERYTHING (chain all)", function()
    task.spawn(function()
        dumpService("ReplicatedStorage", "ReplicatedStorage"); task.wait(5)
        dumpService("ReplicatedFirst", "ReplicatedFirst"); task.wait(3)
        dumpService("StarterPlayer", "StarterPlayer"); task.wait(5)
        dumpService("StarterGui", "StarterGui"); task.wait(5)
        dumpService("StarterPack", "StarterPack"); task.wait(3)
        notify("ALL DONE", "Check workspace/SF_GAG2_Dump/", 8)
    end)
end)

local Misc = createTab("Misc")
addToggle(Misc, "FPS Boost", function() return C.Main["FPS Boost"] end, function(v) C.Main["FPS Boost"] = v end)
addToggle(Misc, "Mute Sounds", function() return C.Misc["Mute Sounds"] end, function(v) C.Misc["Mute Sounds"] = v end)
addToggle(Misc, "Bypass Idle Kick", function() return C.Misc["Bypass Idle Kick"] end, function(v) C.Misc["Bypass Idle Kick"] = v end)
addToggle(Misc, "Collect Gold/Rainbow", function() return C.Main["Collect Gold/Rainbow"] end, function(v) C.Main["Collect Gold/Rainbow"] = v end)
addToggle(Misc, "Attack Stealers", function() return C.Main["Attack Stealers"] end, function(v) C.Main["Attack Stealers"] = v end)
addToggle(Misc, "Destroy Cheap Plants", function() return C.Main["Destroy Cheap"] end, function(v) C.Main["Destroy Cheap"] = v end)

-- Floating reopen button (in case user X'es the window)
local function reopen()
    if sg.Enabled then return end
    sg.Enabled = true
end
local hotkey = Instance.new("BindableEvent")
UIS.InputBegan:Connect(function(i, gpe)
    if gpe then return end
    if i.KeyCode == Enum.KeyCode.K then sg.Enabled = not sg.Enabled end
end)

print("[SF] step 5: UI built; "..#Tabs.." tabs")

----------------------------------------------------------------------
-- ============== BACKEND  (real GAG2 paths) ====================
----------------------------------------------------------------------
print("[SF] step 6: backend starting")
local RS = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TS = game:GetService("TeleportService")
local HTTP = game:GetService("HttpService")

-- GAG2 confirmed paths (from runtime dump)
local Gardens = Workspace:WaitForChild("Gardens", 10)        -- workspace.Gardens
local NPCS = Workspace:WaitForChild("NPCS", 10)              -- workspace.NPCS
local StockValues = RS:FindFirstChild("StockValues")          -- shop stocks
local WeatherValues = RS:FindFirstChild("WeatherValues")
local SharedModules = RS:FindFirstChild("SharedModules")
local Networking = SharedModules and SharedModules:FindFirstChild("Networking")
local NT = Networking and pcall(require, Networking) and require(Networking)
local Leaderstats = LP:WaitForChild("leaderstats", 5)
local Sheckles = Leaderstats and Leaderstats:FindFirstChild("Sheckles")
local Backpack = LP:WaitForChild("Backpack")
local NightFlag = RS:FindFirstChild("Night")
-- Legacy compat (workers below still use these names)
local Farms = Gardens
local GameEvents = RS:FindFirstChild("Remotes")               -- intentionally minimal; ByteNet handles real actions
local Autoegg_events = nil

local function notify(title, text, dur)
    if not C.Master["Notifications"] then return end
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = "[SF] " .. title, Text = text, Duration = dur or 4 })
    end)
end
local function on() return C.Master["Automation"] end

local function fire(name, ...)
    if not GameEvents then return false end
    local r = GameEvents:FindFirstChild(name)
    if not r then return false end
    if r:IsA("RemoteEvent") or r:IsA("UnreliableRemoteEvent") then
        return pcall(r.FireServer, r, ...)
    elseif r:IsA("RemoteFunction") then
        return pcall(r.InvokeServer, r, ...)
    end
    return false
end

-- GAG2: plots owned via attributes. Plot6.Owner = "bro20644", Plot6.OwnerUserId = 1568781267
local function getFarm(name)
    if not Gardens then return nil end
    for _, plot in ipairs(Gardens:GetChildren()) do
        if plot:GetAttribute("OwnerUserId") == LP.UserId then return plot end
        if plot:GetAttribute("Owner") == name then return plot end
    end
end

-- GAG2 plot direct children: Visual, Sprinklers, Signs, Plants, Props, SpawnPoint, PlotSizeReference
local MyFarm = getFarm(LP.Name)
local MyImp = MyFarm  -- no "Important" subfolder in GAG2; plot itself is the root
local PlantLocs = MyFarm and (MyFarm:FindFirstChild("PlotSizeReference") or MyFarm:FindFirstChild("SpawnPoint"))
local PlantsPhys = MyFarm and MyFarm:FindFirstChild("Plants")  -- the real plants folder

local function getArea(part)
    local c = part:GetPivot().Position; local s = part.Size
    return math.ceil(c.X - s.X/2), math.ceil(c.Z - s.Z/2), math.floor(c.X + s.X/2), math.floor(c.Z + s.Z/2)
end
local function randomFarmPoint()
    if not PlantLocs then return nil end
    -- PlantLocs is a single Part (PlotSizeReference); pick random point inside it
    if PlantLocs:IsA("BasePart") then
        local x1, z1, x2, z2 = getArea(PlantLocs)
        return Vector3.new(math.random(x1, x2), 4, math.random(z1, z2))
    end
    local lands = PlantLocs:GetChildren(); if #lands == 0 then return nil end
    local land = lands[math.random(1, #lands)]
    local x1, z1, x2, z2 = getArea(land)
    return Vector3.new(math.random(x1, x2), 4, math.random(z1, z2))
end

local function getHRP()
    local c = LP.Character or LP.CharacterAdded:Wait()
    return c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

-- Anti-AFK
trackConn(LP.Idled:Connect(function()
    if C.Player["Anti AFK"] or C.Misc["Bypass Idle Kick"] then
        local vu = game:GetService("VirtualUser")
        pcall(function() vu:CaptureController(); vu:ClickButton2(Vector2.new()) end)
    end
end))

-- Walk/jump push
task.spawn(function()
    while task.wait(1) do
        if C.Master["Apply Player Overrides"] then
            local c = LP.Character; local h = c and c:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h.WalkSpeed = C.Player["Walk Speed"]; h.JumpPower = C.Player["Jump Power"]; h.UseJumpPower = true end) end
        end
    end
end)

-- Infinite Jump / Noclip
trackConn(UIS.JumpRequest:Connect(function()
    if C.Player["Infinite Jump"] then
        pcall(function() (LP.Character or LP.CharacterAdded:Wait()):FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
end))
trackConn(RunService.Stepped:Connect(function()
    if not C.Player["Noclip"] then return end
    local c = LP.Character; if not c then return end
    for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
end))

-- Fly
local flyBV, flyBG
local function stopFly() if flyBV then flyBV:Destroy() end; if flyBG then flyBG:Destroy() end; flyBV = nil; flyBG = nil end
local function startFly()
    local hrp = getHRP(); if not hrp then return end
    stopFly()
    flyBV = Instance.new("BodyVelocity", hrp); flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge); flyBV.Velocity = Vector3.zero
    flyBG = Instance.new("BodyGyro", hrp); flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge); flyBG.P = 9e4; flyBG.D = 100
end
trackConn(RunService.RenderStepped:Connect(function()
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

-- No fall damage
local function hookFD(c)
    local h = c:WaitForChild("Humanoid")
    trackConn(h.StateChanged:Connect(function(_, new)
        if C.Player["No Fall Damage"] and (new == Enum.HumanoidStateType.FallingDown or new == Enum.HumanoidStateType.Ragdoll) then
            h:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end))
end
if LP.Character then hookFD(LP.Character) end
trackConn(LP.CharacterAdded:Connect(function(c)
    hookFD(c)
    MyFarm = getFarm(LP.Name); MyImp = MyFarm and MyFarm:FindFirstChild("Important")
    PlantLocs = MyImp and MyImp:FindFirstChild("Plant_Locations")
    PlantsPhys = MyImp and MyImp:FindFirstChild("Plants_Physical")
end))

-- Auto reconnect
trackConn(TS.TeleportInitFailed:Connect(function()
    if C.Player["Auto Reconnect"] or C.Server["Auto Rejoin"] then
        task.wait(2); pcall(function() TS:TeleportToPlaceInstance(game.PlaceId, game.JobId, LP) end)
    end
end))

-- FPS boost / mute sounds
task.spawn(function()
    while task.wait(15) do
        if C.Main["FPS Boost"] then
            pcall(function() Lighting.GlobalShadows = false; Lighting.FogEnd = 9e9; settings().Rendering.QualityLevel = 1 end)
            for _, d in ipairs(game:GetDescendants()) do
                if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") or d:IsA("Beam") then d.Enabled = false end
            end
        end
        if C.Misc["Mute Sounds"] then
            for _, s in ipairs(Workspace:GetDescendants()) do if s:IsA("Sound") then s.Volume = 0 end end
        end
    end
end)

-- Auto plant
local function equipSeed(name)
    for _, t in ipairs(Backpack:GetChildren()) do
        local pn = t:FindFirstChild("Plant_Name")
        if pn and pn.Value == name then
            local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h:EquipTool(t) end) end; return t
        end
    end
end
task.spawn(function()
    while task.wait(0.8) do
        if not (on() and C["Plant Seed"]["Enable"]) then continue end
        local seeds = C["Plant Seed"]["Seed"]; if #seeds == 0 then continue end
        local seed = seeds[math.random(1, #seeds)]
        equipSeed(seed); task.wait(0.1)
        local pt = randomFarmPoint(); if pt then fire("Plant_RE", pt, seed) end
    end
end)

-- Auto harvest stats
local harvCount, harvScanned = 0, 0
local function refreshHarvStat() pcall(function() harvStat.Text = "Harvested: "..harvCount.."   Scanned: "..harvScanned end) end

-- GAG2: plant attribute PlantGrowthReady=true when ripe; ProximityPrompt ActionText="Harvest"
local function findHarvestPrompt(p)
    for _, d in ipairs(p:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled and d.ActionText == "Harvest" then return d end
    end
end
local function canHarvest(p) return findHarvestPrompt(p) ~= nil, findHarvestPrompt(p) end
local function collectHarvestable(parent, out, hrp, ignoreDist)
    for _, p in ipairs(parent:GetChildren()) do
        if not p:IsA("Model") then continue end
        -- GAG2 ripeness signal:
        if p:GetAttribute("PlantGrowthReady") == false then continue end
        local prim = p.PrimaryPart or p:FindFirstChildWhichIsA("BasePart")
        if not prim then continue end
        if not ignoreDist and hrp and (hrp.Position - prim.Position).Magnitude > 15 then continue end
        local prompt = findHarvestPrompt(p)
        if prompt then out[#out+1] = p end
        -- Recurse into Fruits subfolder if any
        local fruits = p:FindFirstChild("Fruits")
        if fruits then collectHarvestable(fruits, out, hrp, ignoreDist) end
    end
end
local function harvestOne(p)
    local prompt = findHarvestPrompt(p); if not prompt then return false end
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt, 1); return ok
    end
    local ok = pcall(function() prompt:InputHoldBegin(); task.wait((prompt.HoldDuration or 0) + 0.05); prompt:InputHoldEnd() end)
    return ok
end

task.spawn(function()
    while task.wait(0.4) do
        if not (on() and C["Auto Harvest"]["Enable"] and PlantsPhys) then continue end
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local out = {}
        collectHarvestable(PlantsPhys, out, hrp, false)
        harvScanned = #out
        for _, p in ipairs(out) do if harvestOne(p) then harvCount = harvCount + 1 end end
        refreshHarvStat()
    end
end)

-- Auto walk
task.spawn(function()
    while task.wait(1) do
        if not (on() and C["Auto Harvest"]["Enable"] and C["Auto Harvest"]["Use Walk"] and PlantsPhys) then continue end
        local c = LP.Character; local h = c and c:FindFirstChildOfClass("Humanoid"); if not h then continue end
        local out = {}; collectHarvestable(PlantsPhys, out, nil, true)
        if #out == 0 then
            local pt = randomFarmPoint(); if pt then h:MoveTo(pt) end
        else
            for _, p in ipairs(out) do h:MoveTo(p:GetPivot().Position) end
        end
        task.wait(math.random(1, C["Auto Harvest"]["Walk Max Wait"]))
    end
end)

-- Auto sell
local isSelling = false
local function doSell()
    if isSelling then return end
    isSelling = true
    local c = LP.Character; if not c then isSelling = false; return end
    local prev = c:GetPivot()
    local prevS = Sheckles and Sheckles.Value or 0
    pcall(function() c:PivotTo(CFrame.new(C["Auto Sell"]["NPC X"], C["Auto Sell"]["NPC Y"], C["Auto Sell"]["NPC Z"])) end)
    local el = 0
    while task.wait(0.1) do
        el = el + 0.1; if el > 6 then break end
        if Sheckles and Sheckles.Value ~= prevS then break end
        fire("Sell_Inventory")
    end
    pcall(function() c:PivotTo(prev) end)
    task.wait(0.2); isSelling = false
end
task.spawn(function()
    while task.wait(2) do
        local trig = getgenv().SF_SellNow == true; getgenv().SF_SellNow = false
        if not (trig or (on() and C["Auto Sell"]["Enable"])) then continue end
        local n = 0; for _ in ipairs(Backpack:GetChildren()) do n = n + 1 end
        if not trig and n < C["Auto Sell"]["Threshold"] then continue end
        doSell()
    end
end)
trackConn(Backpack.ChildAdded:Connect(function()
    if not (on() and C["Auto Sell"]["Enable"]) then return end
    local n = 0; for _ in ipairs(Backpack:GetChildren()) do n = n + 1 end
    if n >= C["Auto Sell"]["Threshold"] then doSell() end
end))

-- Auto buy
local function buyEgg(e)
    if Autoegg_events then
        local r = Autoegg_events:FindFirstChild("BuyPetEgg")
        if r then pcall(r.FireServer, r, e); return true end
    end
    return fire("BuyEgg", e) or fire("BuyPetEgg", e)
end
task.spawn(function()
    while task.wait(3) do
        if not on() then continue end
        if C["Buy Seed"]["Enable"] then for _, s in ipairs(C["Buy Seed"]["Seed"]) do fire("BuySeedStock", s) end end
        if C["Buy Gear"]["Enable"] then for _, g in ipairs(C["Buy Gear"]["Gear"]) do fire("BuyGearStock", g) end end
        if C["Buy Pet"]["Enable"] then for _, p in ipairs(C["Buy Pet"]["Pet"]) do fire("BuyPet", p) end end
        if C["Buy Egg"]["Enable"] then for _, e in ipairs(C["Buy Egg"]["Egg"]) do buyEgg(e) end end
    end
end)

-- Auto open eggs
task.spawn(function()
    while true do
        if on() and C["Auto Open Egg"]["Enable"] then
            for _, it in ipairs(Backpack:GetChildren()) do
                local _ = fire("OpenEgg", it.Name) or fire("HatchEgg", it.Name)
            end
            task.wait(C["Auto Open Egg"]["Open Delay"] or 1)
        end
        task.wait(1)
    end
end)

-- Use gear (water + sprinkler + auto equip)
local function equipGear(name)
    for _, t in ipairs(Backpack:GetChildren()) do
        if t.Name:find(name) or t.Name == name then
            local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
            if h then pcall(function() h:EquipTool(t) end) end; return
        end
    end
end
task.spawn(function()
    while task.wait(1.5) do
        if not on() then continue end
        if C["Use Gear"]["Auto Equip"] and C["Use Gear"]["Gear"] then equipGear(C["Use Gear"]["Gear"]) end
        if not PlantsPhys then continue end
        if C["Use Gear"]["Watering Can"] then
            for _, p in ipairs(PlantsPhys:GetDescendants()) do
                if p:GetAttribute("Watered") == false then
                    local _ = fire("WaterPlant", p) or fire("Water_RE", p)
                end
            end
        end
        if C["Use Gear"]["Sprinkler"] then
            local _ = fire("UseSprinkler") or fire("DeploySprinkler") or fire("PlaceSprinkler")
        end
    end
end)

-- Pet manager
task.spawn(function()
    while task.wait(5) do
        if not (on() and C["Pet Manager"]["Enable"]) then continue end
        if C["Pet Manager"]["Equip Best"] then local _ = fire("EquipBestPets") or fire("AutoEquipPets") end
        if C["Pet Manager"]["Auto Feed"] then local _ = fire("FeedAllPets") or fire("FeedPets") end
        if C["Pet Manager"]["Auto Cleanse"] then local _ = fire("CleanseAllPets") or fire("CleansePets") end
    end
end)

-- Defense
task.spawn(function()
    while task.wait(2) do
        if not (on() and C.Defense["Enable"] and MyImp) then continue end
        local pp = MyImp:FindFirstChild("Plants_Physical")
        local first = pp and pp:GetChildren()[1]; if not first then continue end
        local cen = first:GetPivot().Position
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl == LP then continue end
            local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart"); if not h then continue end
            if (h.Position - cen).Magnitude < 80 then
                if C.Defense["Alarm"] then notify("Intruder", pl.Name.." near garden", 4) end
                if C.Defense["Attack Thieves"] then local _ = fire("AttackPlayer", pl) or fire("Attack", pl) end
            end
        end
    end
end)

-- Teleport
local function teleportTo(name)
    local lc = name:lower()
    if lc == "your garden" and MyImp then
        local pp = MyImp:FindFirstChild("Plants_Physical"); local first = pp and pp:GetChildren()[1]
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if first and hrp then hrp.CFrame = first:GetPivot() + Vector3.new(0, 4, 0); return true end
    end
    if lc == "sell npc" then
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if hrp then hrp.CFrame = CFrame.new(C["Auto Sell"]["NPC X"], C["Auto Sell"]["NPC Y"], C["Auto Sell"]["NPC Z"]); return true end
    end
    for _, d in ipairs(Workspace:GetDescendants()) do
        if (d:IsA("BasePart") or d:IsA("Model")) and d.Name:lower():find(lc) then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.CFrame = (d:IsA("Model") and d:GetPivot() or d.CFrame) + Vector3.new(0, 3, 0); return true end
        end
    end
    return false
end
task.spawn(function()
    while task.wait(0.2) do if getgenv().SF_TPNow then getgenv().SF_TPNow = false; teleportTo(C.Teleport["Target"]) end end
end)
task.spawn(function()
    while task.wait(1) do
        if on() and C.Teleport["Loop"] then teleportTo(C.Teleport["Target"]); task.wait(C.Teleport["Loop Delay"]) end
    end
end)

-- Server hop
task.spawn(function()
    while task.wait(30) do
        if C.Server["Auto Hop"] and #Players:GetPlayers() <= C.Server["Hop Threshold"] then
            pcall(function() TS:Teleport(game.PlaceId, LP) end)
        end
    end
end)

-- Collect gold/rainbow
task.spawn(function()
    while task.wait(2) do
        if not (on() and C.Main["Collect Gold/Rainbow"]) then continue end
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

-- Attack stealers
task.spawn(function()
    while task.wait(1.5) do
        if not (on() and C.Main["Attack Stealers"] and MyImp) then continue end
        local pp = MyImp:FindFirstChild("Plants_Physical"); local first = pp and pp:GetChildren()[1]; if not first then continue end
        local cen = first:GetPivot().Position
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl == LP then continue end
            local h = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart"); if not h then continue end
            if (h.Position - cen).Magnitude < 60 then local _ = fire("AttackPlayer", pl) or fire("Attack", pl) end
        end
    end
end)

-- Diagnostic buttons (added here so they can see backend symbols)
addSection(Home, "Diagnostics")
addLabel(Home, "Farm: "..(MyFarm and MyFarm.Name or "NOT FOUND"))
addLabel(Home, "GameEvents: "..(GameEvents and "found ("..(#GameEvents:GetChildren()).." remotes)" or "NOT FOUND"))
addButton(Home, "DUMP STRUCTURE TO F9", function()
    print("\n========== SF DEBUG DUMP ==========")
    print("LP.Name="..LP.Name.."  UserId="..LP.UserId)
    print("\n--- ReplicatedStorage children ---")
    for _, c in ipairs(game:GetService("ReplicatedStorage"):GetChildren()) do
        print(string.format("  [%s] %s", c.ClassName, c.Name))
    end
    print("\n--- Workspace children ---")
    for _, c in ipairs(game.Workspace:GetChildren()) do
        print(string.format("  [%s] %s", c.ClassName, c.Name))
    end
    if GameEvents then
        print("\n--- GameEvents children (all remotes) ---")
        for _, c in ipairs(GameEvents:GetChildren()) do
            print(string.format("  [%s] %s", c.ClassName, c.Name))
        end
    else
        print("\nGameEvents NOT FOUND")
    end
    if Farms then
        print("\n--- Farms container ("..Farms.Name..") ---")
        for _, f in ipairs(Farms:GetChildren()) do
            print("  farm: "..f.Name)
            for _, d in ipairs(f:GetDescendants()) do
                if d.Name == "Owner" and (d:IsA("ValueBase")) then
                    print("    Owner at "..d:GetFullName().." = "..tostring(d.Value))
                end
            end
        end
    else print("\nNo farm container in Workspace") end
    print("\n--- leaderstats ---")
    local ls = LP:FindFirstChild("leaderstats")
    if ls then for _, c in ipairs(ls:GetChildren()) do print("  "..c.Name.."="..tostring(c.Value)) end else print("  none") end
    print("==================================\n")
    notify("Debug", "F9 console output", 4)
end)
addButton(Home, "COPY NPC + PLANT DUMP v3 TO CLIPBOARD", function()
    local L = {"========== SF v3 NPC/PLANT DUMP =========="}
    table.insert(L, "MyPlot = "..tostring(MyFarm and MyFarm.Name or "nil"))
    -- NPCs and their ProximityPrompts
    local npcs = game.Workspace:FindFirstChild("NPCS")
    if npcs then
        table.insert(L, "--- NPCs and their ProximityPrompts ---")
        for _, n in ipairs(npcs:GetChildren()) do
            table.insert(L, "NPC: "..n.Name)
            for _, d in ipairs(n:GetDescendants()) do
                if d:IsA("ProximityPrompt") then
                    table.insert(L, "  Prompt: ActionText='"..d.ActionText.."' ObjectText='"..d.ObjectText.."' Enabled="..tostring(d.Enabled))
                end
            end
            for k, v in pairs(n:GetAttributes()) do table.insert(L, "  attr "..k.."="..tostring(v)) end
            local part = n.PrimaryPart or n:FindFirstChildWhichIsA("BasePart")
            if part then table.insert(L, "  pos="..tostring(part.Position)) end
        end
    end
    -- Show first plant in MyPlot.Plants to see structure
    if MyFarm then
        local plants = MyFarm:FindFirstChild("Plants")
        if plants then
            table.insert(L, "--- MyPlot.Plants children (first 5) ---")
            local n = 0
            for _, p in ipairs(plants:GetChildren()) do
                n = n + 1; if n > 5 then break end
                table.insert(L, "Plant: "..p.Name.." ["..p.ClassName.."]")
                for _, d in ipairs(p:GetDescendants()) do
                    if d:IsA("ProximityPrompt") then
                        table.insert(L, "  Prompt: '"..d.ActionText.."' / '"..d.ObjectText.."' Enabled="..tostring(d.Enabled))
                    elseif d:IsA("ValueBase") then
                        table.insert(L, "  Value: "..d.ClassName.." "..d.Name.."="..tostring(d.Value))
                    end
                end
                for k, v in pairs(p:GetAttributes()) do table.insert(L, "  attr "..k.."="..tostring(v)) end
            end
        end
    end
    -- Stock items
    local sv = game:GetService("ReplicatedStorage"):FindFirstChild("StockValues")
    if sv then
        for _, shop in ipairs(sv:GetChildren()) do
            local items = shop:FindFirstChild("Items")
            if items then
                table.insert(L, "--- StockValues."..shop.Name..".Items ---")
                for _, it in ipairs(items:GetChildren()) do
                    local attrs = {}
                    for k, v in pairs(it:GetAttributes()) do attrs[#attrs+1] = k.."="..tostring(v) end
                    table.insert(L, "  "..it.Name.." ["..it.ClassName.."]"..(#attrs > 0 and " {"..table.concat(attrs, ", ").."}" or ""))
                end
            end
        end
    end
    local text = table.concat(L, "\n")
    local ok = pcall(function() setclipboard(text) end)
    if ok then notify("Copied", "v3 dump on clipboard", 6) else notify("Failed", "F9 fallback", 4); print(text) end
end)

addButton(Home, "COPY DEEP DUMP v2 TO CLIPBOARD", function()
    local L = {"========== SF DEEP DUMP v2 =========="}
    table.insert(L, "LP="..LP.Name.." UserId="..LP.UserId)
    local RS = game:GetService("ReplicatedStorage")
    local function dump(folder, label, deep)
        if not folder then table.insert(L, "[MISSING] "..label); return end
        table.insert(L, "--- "..label.." ---")
        for _, c in ipairs(folder:GetChildren()) do
            table.insert(L, string.format("  [%s] %s", c.ClassName, c.Name))
        end
        if deep then
            for _, c in ipairs(folder:GetChildren()) do
                if c:IsA("Folder") or c:IsA("Configuration") then
                    for _, c2 in ipairs(c:GetChildren()) do
                        table.insert(L, string.format("    [%s] %s/%s", c2.ClassName, c.Name, c2.Name))
                    end
                end
            end
        end
    end
    dump(RS:FindFirstChild("RemoteEvents"), "ReplicatedStorage.RemoteEvents")
    dump(RS:FindFirstChild("Remotes"), "ReplicatedStorage.Remotes")
    dump(RS:FindFirstChild("SharedModules"), "ReplicatedStorage.SharedModules", true)
    dump(RS:FindFirstChild("Modules"), "ReplicatedStorage.Modules")
    dump(RS:FindFirstChild("StockValues"), "ReplicatedStorage.StockValues", true)
    dump(RS:FindFirstChild("WeatherValues"), "ReplicatedStorage.WeatherValues")
    dump(RS:FindFirstChild("ServerValues"), "ReplicatedStorage.ServerValues")
    dump(RS:FindFirstChild("GardenZoneData"), "ReplicatedStorage.GardenZoneData", true)
    local gardens = game.Workspace:FindFirstChild("Gardens")
    if gardens then
        local plot1 = gardens:FindFirstChild("Plot1") or gardens:GetChildren()[1]
        if plot1 then
            table.insert(L, "--- Workspace.Gardens."..plot1.Name.." children ---")
            for _, c in ipairs(plot1:GetChildren()) do
                table.insert(L, string.format("  [%s] %s", c.ClassName, c.Name))
            end
            table.insert(L, "--- "..plot1.Name.." attributes ---")
            for k, v in pairs(plot1:GetAttributes()) do table.insert(L, "  "..k.." = "..tostring(v)) end
            local imp = plot1:FindFirstChild("Important")
            if imp then
                table.insert(L, "--- "..plot1.Name..".Important children ---")
                for _, c in ipairs(imp:GetChildren()) do
                    table.insert(L, string.format("  [%s] %s", c.ClassName, c.Name))
                end
                for _, c in ipairs(imp:GetChildren()) do
                    if c:IsA("Folder") or c:IsA("Configuration") then
                        for _, c2 in ipairs(c:GetChildren()) do
                            table.insert(L, string.format("    [%s] %s/%s", c2.ClassName, c.Name, c2.Name))
                        end
                    end
                end
            end
        end
        -- Find which plot is OURS via attribute / valuebase scan
        table.insert(L, "--- Plot ownership scan ---")
        for _, p in ipairs(gardens:GetChildren()) do
            for k, v in pairs(p:GetAttributes()) do
                if tostring(v) == LP.Name or tostring(v) == tostring(LP.UserId) then
                    table.insert(L, "  "..p.Name.." has attr "..k.."="..tostring(v).." (MATCH)")
                end
            end
            for _, d in ipairs(p:GetDescendants()) do
                if d:IsA("ValueBase") and tostring(d.Value) == LP.Name then
                    table.insert(L, "  "..p.Name.." has "..d.Name.." at "..d:GetFullName().." = "..tostring(d.Value))
                end
            end
        end
    end
    dump(game.Workspace:FindFirstChild("_Gardens"), "Workspace._Gardens")
    dump(game.Workspace:FindFirstChild("NPCS"), "Workspace.NPCS")
    local text = table.concat(L, "\n")
    local ok = pcall(function() setclipboard(text) end) or pcall(function() (toclipboard or set_clipboard)(text) end)
    if ok then notify("Copied", "Deep dump v2 on clipboard", 6) else notify("Failed", "Check F9", 4); print(text) end
end)
addButton(Home, "COPY STRUCTURE DUMP TO CLIPBOARD (v1)", function()
    local lines = {"========== SF DUMP =========="}
    table.insert(lines, "LP="..LP.Name.." UserId="..LP.UserId)
    table.insert(lines, "--- RS children ---")
    for _, c in ipairs(game:GetService("ReplicatedStorage"):GetChildren()) do
        table.insert(lines, string.format("[%s] %s", c.ClassName, c.Name))
    end
    table.insert(lines, "--- Workspace children ---")
    for _, c in ipairs(game.Workspace:GetChildren()) do
        table.insert(lines, string.format("[%s] %s", c.ClassName, c.Name))
    end
    if GameEvents then
        table.insert(lines, "--- "..GameEvents.Name.." remotes ---")
        for _, c in ipairs(GameEvents:GetChildren()) do
            table.insert(lines, string.format("[%s] %s", c.ClassName, c.Name))
        end
    end
    if Farms then
        table.insert(lines, "--- Farm container: "..Farms.Name.." ---")
        for _, f in ipairs(Farms:GetChildren()) do
            table.insert(lines, "farm: "..f.Name)
            for _, d in ipairs(f:GetDescendants()) do
                if d.Name == "Owner" and d:IsA("ValueBase") then
                    table.insert(lines, "  Owner at "..d:GetFullName().." = "..tostring(d.Value))
                end
            end
        end
    end
    table.insert(lines, "--- leaderstats ---")
    local ls = LP:FindFirstChild("leaderstats")
    if ls then for _, c in ipairs(ls:GetChildren()) do table.insert(lines, c.Name.."="..tostring(c.Value)) end end
    local text = table.concat(lines, "\n")
    local ok = pcall(function() setclipboard(text) end) or pcall(function() (toclipboard or set_clipboard)(text) end)
    if ok then notify("Copied", "Dump on clipboard - paste to chat", 6)
    else notify("Clipboard unavailable", "Solara setclipboard failed - use F9 dump", 6); print(text) end
end)
addButton(Home, "TRY SELL VIA NPC: Sam", function()
    local sam = game.Workspace.NPCS:FindFirstChild("Sam")
    if not sam then notify("Sam", "NPC not found", 3); return end
    local part = sam.PrimaryPart or sam:FindFirstChildWhichIsA("BasePart")
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local prev = hrp and hrp.CFrame
    if hrp and part then hrp.CFrame = part.CFrame + Vector3.new(0, 0, 4) end
    task.wait(0.3)
    local prevS = Sheckles and Sheckles.Value or 0
    for _, d in ipairs(sam:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled and type(fireproximityprompt) == "function" then
            pcall(fireproximityprompt, d, 1)
        end
    end
    task.wait(1.5)
    local delta = (Sheckles and Sheckles.Value or 0) - prevS
    if hrp and prev then hrp.CFrame = prev end
    notify("Sell via Sam", "Sheckles change: +"..delta, 5)
    print("[SF] Sell test via Sam: Sheckles delta="..delta)
end)
addButton(Home, "TRY SELL VIA NPC: Steven", function()
    local n = game.Workspace.NPCS:FindFirstChild("Steven")
    if not n then return end
    local part = n.PrimaryPart or n:FindFirstChildWhichIsA("BasePart")
    local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    local prev = hrp and hrp.CFrame
    if hrp and part then hrp.CFrame = part.CFrame + Vector3.new(0, 0, 4) end
    task.wait(0.3)
    local prevS = Sheckles and Sheckles.Value or 0
    for _, d in ipairs(n:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled and type(fireproximityprompt) == "function" then
            pcall(fireproximityprompt, d, 1)
        end
    end
    task.wait(1.5)
    local delta = (Sheckles and Sheckles.Value or 0) - prevS
    if hrp and prev then hrp.CFrame = prev end
    notify("Sell via Steven", "Sheckles change: +"..delta, 5)
end)
addButton(Home, "RE-RESOLVE FARM", function()
    MyFarm = getFarm(LP.Name)
    MyImp = MyFarm and MyFarm:FindFirstChild("Important")
    PlantLocs = MyImp and MyImp:FindFirstChild("Plant_Locations")
    PlantsPhys = MyImp and MyImp:FindFirstChild("Plants_Physical")
    notify("Resolve", MyFarm and ("Found: "..MyFarm.Name) or "FARM NOT FOUND", 4)
    print("[SF] Farm re-resolved: "..tostring(MyFarm and MyFarm.Name or "nil"))
end)

notify("satisfactoryfactor", "UI loaded | "..(MyFarm and ("farm: "..MyFarm.Name) or "FARM NOT FOUND - click DUMP STRUCTURE on Home"), 8)
print("[SF] step 7: backend running; Farm="..tostring(MyFarm and MyFarm.Name or "no")..", GameEvents="..tostring(GameEvents and "yes" or "no"))
