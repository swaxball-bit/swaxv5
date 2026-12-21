-- swax.cc — SLR Safe Build | Config Codes | Custom Skies | Fixed Aim
-- Insert = menu | End = unload | Keys customizable in Settings
-- All toggles & keys OFF / None by default

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

pcall(function()
	for _, v in ipairs(CoreGui:GetChildren()) do
		if v.Name == "swax_ui" then v:Destroy() end
	end
end)

-- ================= BASE64 =================
local b64chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64encode(data)
	local out = {}
	local i = 1
	local n = #data
	while i <= n do
		local a = data:byte(i) or 0
		local b = data:byte(i + 1)
		local c = data:byte(i + 2)
		local triple = a * 65536 + (b or 0) * 256 + (c or 0)
		out[#out + 1] = b64chars:sub(math.floor(triple / 262144) % 64 + 1, math.floor(triple / 262144) % 64 + 1)
		out[#out + 1] = b64chars:sub(math.floor(triple / 4096) % 64 + 1, math.floor(triple / 4096) % 64 + 1)
		out[#out + 1] = b and b64chars:sub(math.floor(triple / 64) % 64 + 1, math.floor(triple / 64) % 64 + 1) or "="
		out[#out + 1] = c and b64chars:sub(triple % 64 + 1, triple % 64 + 1) or "="
		i = i + 3
	end
	return table.concat(out)
end

local function b64decode(data)
	data = data:gsub("[^" .. b64chars .. "=]", "")
	local out = {}
	local i = 1
	while i <= #data do
		local c1 = b64chars:find(data:sub(i, i), 1, true) - 1
		local c2 = b64chars:find(data:sub(i + 1, i + 1), 1, true) - 1
		local ch3 = data:sub(i + 2, i + 2)
		local ch4 = data:sub(i + 3, i + 3)
		local c3 = ch3 == "=" and 0 or (b64chars:find(ch3, 1, true) - 1)
		local c4 = ch4 == "=" and 0 or (b64chars:find(ch4, 1, true) - 1)
		local triple = (c1 or 0) * 262144 + (c2 or 0) * 4096 + (c3 or 0) * 64 + (c4 or 0)
		out[#out + 1] = string.char(math.floor(triple / 65536) % 256)
		if ch3 ~= "=" then out[#out + 1] = string.char(math.floor(triple / 256) % 256) end
		if ch4 ~= "=" then out[#out + 1] = string.char(triple % 256) end
		i = i + 4
	end
	return table.concat(out)
end

-- ================= GAME DETECT =================
local DetectedGame = { name = "Universal", mode = "UNIVERSAL", placeId = game.PlaceId }
pcall(function()
	local gname = ""
	pcall(function() gname = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name end)
	local low = (gname or ""):lower()
	if game.PlaceId == 2788229376 or low:find("da hood", 1, true) then
		DetectedGame = { name = "Da Hood", mode = "DAHOOD", placeId = game.PlaceId }
	elseif low:find("london", 1, true) then
		DetectedGame = { name = "South London Remastered", mode = "SLR", placeId = game.PlaceId }
	else
		DetectedGame = { name = gname ~= "" and gname or "Universal", mode = "UNIVERSAL", placeId = game.PlaceId }
	end
end)
pcall(function() getgenv().swax_game = DetectedGame end)

local BLUE = Color3.fromRGB(70, 150, 255)
local BG = Color3.fromRGB(11, 13, 19)
local PANEL = Color3.fromRGB(16, 19, 28)
local CARD = Color3.fromRGB(21, 25, 37)
local TEXT = Color3.fromRGB(220, 230, 245)
local MUTED = Color3.fromRGB(110, 125, 150)

local Config = {
	SilentAim = false,
	SilentKey = "None",
	Aimbot = false,
	AimbotKey = "None",
	Activation = "Always Active",
	Hitpart = "Closest Part",
	Prediction = 0.12,
	HitpartChance = 100,
	WallCheck = false,
	TeamCheck = false,
	Priority = "Distance",
	Smoothness = 0.25,
	HitboxExpand = false,
	HitboxPart = "Head",
	ShowFOV = false,
	FOVRadius = 150,

	RapidFire = false,
	RapidKey = "None",
	RapidDelay = 10,
	NoSpread = false,
	InstantHit = false,
	KillAura = false,
	AuraKey = "None",
	AuraRange = 15,

	AutoFire = false,
	AutoKey = "None",
	NoRecoil = false,
	NoShake = false,
	Triggerbot = false,
	TriggerKey = "None",
	InfAmmoVis = false,

	ESP = false,
	ESPKey = "None",
	ESPName = false,
	ESP_HP = false,
	ESP_Armor = false,
	Tracers = false,
	HeadDot = false,
	DistanceText = false,
	HealthRed = 0,
	HealthGreen = 168,
	HealthBlue = 107,
	ArmorRed = 0,

	Sky = "None",

	AntiAFK = false,
	AntiLegs = false,
	AutoRejoin = false,
	WalkSpeed = 16,
	SpeedEnabled = false,
	Fly = false,
	FlyKey = "None",
	FlySpeed = 60,

	MenuKey = "Insert",
	UnloadKey = "End",
}
pcall(function() getgenv().swax = Config end)

-- ================= GUI =================
local gui = Instance.new("ScreenGui")
gui.Name = "swax_ui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent = CoreGui end)
if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end

local fovFrame = Instance.new("Frame")
fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovFrame.Position = UDim2.fromScale(0.5, 0.5)
fovFrame.BackgroundTransparency = 1
fovFrame.Visible = false
fovFrame.ZIndex = 3
fovFrame.Parent = gui
Instance.new("UICorner", fovFrame).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke")
fovStroke.Color = BLUE
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.2
fovStroke.Parent = fovFrame

local main = Instance.new("Frame")
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.Size = UDim2.fromOffset(760, 470)
main.BackgroundColor3 = BG
main.BorderSizePixel = 0
main.ZIndex = 5
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mStroke = Instance.new("UIStroke")
mStroke.Color = BLUE
mStroke.Transparency = 0.75
mStroke.Parent = main

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 40)
top.BackgroundColor3 = PANEL
top.BorderSizePixel = 0
top.ZIndex = 6
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 12)

local brand = Instance.new("TextLabel")
brand.Size = UDim2.fromOffset(160, 24)
brand.Position = UDim2.fromOffset(14, 8)
brand.BackgroundTransparency = 1
brand.Text = "swax.cc"
brand.TextColor3 = BLUE
brand.TextSize = 15
brand.Font = Enum.Font.GothamBold
brand.TextXAlignment = Enum.TextXAlignment.Left
brand.ZIndex = 7
brand.Parent = top

local activeLbl = Instance.new("TextLabel")
activeLbl.Size = UDim2.fromOffset(300, 24)
activeLbl.Position = UDim2.new(1, -314, 0, 8)
activeLbl.BackgroundTransparency = 1
activeLbl.Text = string.format("Detected: %s [%s]", DetectedGame.name, DetectedGame.mode)
activeLbl.TextColor3 = BLUE
activeLbl.TextSize = 11
activeLbl.Font = Enum.Font.GothamBold
activeLbl.TextXAlignment = Enum.TextXAlignment.Right
activeLbl.ZIndex = 7
activeLbl.Parent = top

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, 0, 0, 34)
tabBar.Position = UDim2.fromOffset(0, 40)
tabBar.BackgroundColor3 = Color3.fromRGB(13, 16, 24)
tabBar.BorderSizePixel = 0
tabBar.ZIndex = 6
tabBar.Parent = main

local tabList = Instance.new("UIListLayout")
tabList.FillDirection = Enum.FillDirection.Horizontal
tabList.Padding = UDim.new(0, 6)
tabList.VerticalAlignment = Enum.VerticalAlignment.Center
tabList.Parent = tabBar

local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -74)
content.Position = UDim2.fromOffset(0, 74)
content.BackgroundTransparency = 1
content.ZIndex = 6
content.Parent = main

local pages = {}
local tabDefs = { "Combat", "Hardcore Mode", "Weapon Mods", "Visuals", "Misc", "Settings" }

local uiRegistry = { toggles = {}, sliders = {}, dropdowns = {}, keys = {} }

local function makeCard(parent, title, x, y, w, h)
	local card = Instance.new("Frame")
	card.Position = UDim2.fromOffset(x, y)
	card.Size = UDim2.fromOffset(w, h)
	card.BackgroundColor3 = CARD
	card.BorderSizePixel = 0
	card.ZIndex = 7
	card.Parent = parent
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
	local t = Instance.new("TextLabel")
	t.Position = UDim2.fromOffset(12, 6)
	t.Size = UDim2.new(1, -24, 0, 22)
	t.BackgroundTransparency = 1
	t.Text = title
	t.TextColor3 = BLUE
	t.TextSize = 13
	t.Font = Enum.Font.GothamBold
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.ZIndex = 8
	t.Parent = card
	return card
end

local function setToggleVisual(key, btn, knob)
	local on = Config[key]
	btn.BackgroundColor3 = on and BLUE or Color3.fromRGB(50, 55, 70)
	knob.Position = on and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = on and TEXT or Color3.fromRGB(180, 190, 210)
end

local function addToggle(parent, label, key, y)
	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(10, y)
	row.Size = UDim2.new(1, -20, 0, 26)
	row.BackgroundTransparency = 1
	row.ZIndex = 8
	row.Parent = parent
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -50, 1, 0)
	txt.BackgroundTransparency = 1
	txt.Text = label
	txt.TextColor3 = TEXT
	txt.TextSize = 12
	txt.Font = Enum.Font.Gotham
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.ZIndex = 8
	txt.Parent = row
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(36, 18)
	btn.Position = UDim2.new(1, -36, 0.5, -9)
	btn.BackgroundColor3 = Color3.fromRGB(50, 55, 70)
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 9
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(14, 14)
	knob.Position = UDim2.fromOffset(2, 2)
	knob.BackgroundColor3 = Color3.fromRGB(180, 190, 210)
	knob.BorderSizePixel = 0
	knob.ZIndex = 10
	knob.Parent = btn
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
	btn.MouseButton1Click:Connect(function()
		Config[key] = not Config[key]
		setToggleVisual(key, btn, knob)
	end)
	setToggleVisual(key, btn, knob)
	uiRegistry.toggles[key] = function() setToggleVisual(key, btn, knob) end
end

local function addSlider(parent, label, key, minV, maxV, y, isFloat)
	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(10, y)
	row.Size = UDim2.new(1, -20, 0, 26)
	row.BackgroundTransparency = 1
	row.ZIndex = 8
	row.Parent = parent
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(0, 130, 1, 0)
	txt.BackgroundTransparency = 1
	txt.Text = label
	txt.TextColor3 = TEXT
	txt.TextSize = 12
	txt.Font = Enum.Font.Gotham
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.ZIndex = 8
	txt.Parent = row
	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -180, 0, 4)
	bar.Position = UDim2.new(0, 130, 0.5, -2)
	bar.BackgroundColor3 = Color3.fromRGB(45, 50, 65)
	bar.BorderSizePixel = 0
	bar.ZIndex = 8
	bar.Parent = row
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new((Config[key] - minV) / (maxV - minV), 0, 1, 0)
	fill.BackgroundColor3 = BLUE
	fill.BorderSizePixel = 0
	fill.ZIndex = 9
	fill.Parent = bar
	local val = Instance.new("TextLabel")
	val.Size = UDim2.fromOffset(36, 26)
	val.Position = UDim2.new(1, -36, 0, 0)
	val.BackgroundTransparency = 1
	val.Text = tostring(Config[key])
	val.TextColor3 = TEXT
	val.TextSize = 12
	val.Font = Enum.Font.GothamBold
	val.TextXAlignment = Enum.TextXAlignment.Right
	val.ZIndex = 8
	val.Parent = row
	local function refresh()
		local pct = math.clamp((Config[key] - minV) / (maxV - minV), 0, 1)
		fill.Size = UDim2.new(pct, 0, 1, 0)
		val.Text = tostring(Config[key])
	end
	local dragging = false
	local function update(input)
		local pos = input.Position.X - bar.AbsolutePosition.X
		local pct = math.clamp(pos / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local v = minV + pct * (maxV - minV)
		if isFloat then v = math.floor(v * 100) / 100 else v = math.floor(v + 0.5) end
		Config[key] = v
		refresh()
	end
	bar.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			update(inp)
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			update(inp)
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	uiRegistry.sliders[key] = refresh
end

local function addDropdown(parent, label, key, options, y)
	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(10, y)
	row.Size = UDim2.new(1, -20, 0, 26)
	row.BackgroundTransparency = 1
	row.ZIndex = 8
	row.Parent = parent
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -100, 1, 0)
	txt.BackgroundTransparency = 1
	txt.Text = label
	txt.TextColor3 = TEXT
	txt.TextSize = 12
	txt.Font = Enum.Font.Gotham
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.ZIndex = 8
	txt.Parent = row
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(92, 20)
	btn.Position = UDim2.new(1, -92, 0.5, -10)
	btn.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
	btn.Text = tostring(Config[key])
	btn.TextColor3 = TEXT
	btn.TextSize = 11
	btn.Font = Enum.Font.Gotham
	btn.ZIndex = 9
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
	local idx = 1
	for i, o in ipairs(options) do if o == Config[key] then idx = i end end
	btn.MouseButton1Click:Connect(function()
		idx = idx + 1
		if idx > #options then idx = 1 end
		Config[key] = options[idx]
		btn.Text = options[idx]
	end)
	uiRegistry.dropdowns[key] = function() btn.Text = tostring(Config[key]) end
end

local function addKeybind(parent, label, key, y)
	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(10, y)
	row.Size = UDim2.new(1, -20, 0, 24)
	row.BackgroundTransparency = 1
	row.ZIndex = 8
	row.Parent = parent
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -90, 1, 0)
	txt.BackgroundTransparency = 1
	txt.Text = label
	txt.TextColor3 = TEXT
	txt.TextSize = 12
	txt.Font = Enum.Font.Gotham
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.ZIndex = 8
	txt.Parent = row
	local keyBtn = Instance.new("TextButton")
	keyBtn.Size = UDim2.fromOffset(80, 20)
	keyBtn.Position = UDim2.new(1, -80, 0.5, -10)
	keyBtn.BackgroundColor3 = Color3.fromRGB(35, 40, 55)
	keyBtn.Text = tostring(Config[key])
	keyBtn.TextColor3 = TEXT
	keyBtn.TextSize = 11
	keyBtn.Font = Enum.Font.Gotham
	keyBtn.ZIndex = 9
	keyBtn.Parent = row
	Instance.new("UICorner", keyBtn).CornerRadius = UDim.new(0, 5)
	local listening = false
	keyBtn.MouseButton1Click:Connect(function()
		listening = true
		keyBtn.Text = "Press key..."
	end)
	local conn
	conn = UserInputService.InputBegan:Connect(function(input, gp)
		if not listening then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
				Config[key] = "None"
			else
				Config[key] = input.KeyCode.Name
			end
			keyBtn.Text = Config[key]
			listening = false
		end
	end)
	uiRegistry.keys[key] = function() keyBtn.Text = tostring(Config[key]) end
end

for i, name in ipairs(tabDefs) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(100, 24)
	btn.BackgroundColor3 = i == 1 and BLUE or Color3.fromRGB(20, 24, 34)
	btn.Text = name
	btn.TextColor3 = TEXT
	btn.TextSize = 11
	btn.Font = Enum.Font.Gotham
	btn.AutoButtonColor = false
	btn.ZIndex = 7
	btn.LayoutOrder = i
	btn.Parent = tabBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	local page = Instance.new("Frame")
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundTransparency = 1
	page.ZIndex = 6
	page.Parent = content
	page.Visible = (i == 1)
	pages[name] = page

	btn.MouseButton1Click:Connect(function()
		for n, p in pairs(pages) do p.Visible = (n == name) end
		for _, b in ipairs(tabBar:GetChildren()) do
			if b:IsA("TextButton") then b.BackgroundColor3 = Color3.fromRGB(20, 24, 34) end
		end
		btn.BackgroundColor3 = BLUE
	end)
end

-- Combat
local combat = pages["Combat"]
local c1 = makeCard(combat, "aimbot & silent", 12, 10, 340, 290)
addToggle(c1, "Silent Aim (Ray Redirect)", "SilentAim", 32)
addKeybind(c1, "Silent Aim Toggle Key", "SilentKey", 58)
addToggle(c1, "Aimbot (Camera Lock)", "Aimbot", 86)
addKeybind(c1, "Aimbot Toggle Key", "AimbotKey", 112)
addDropdown(c1, "Activation", "Activation", {"Always Active", "Hold Key", "Toggle"}, 140)
addDropdown(c1, "Target Hitpart", "Hitpart", {"Closest Part", "Head", "Torso"}, 166)
addDropdown(c1, "Target Priority", "Priority", {"Distance", "Lowest HP", "Crosshair"}, 192)
addSlider(c1, "Prediction", "Prediction", 0, 1, 218, true)
addSlider(c1, "Hitpart Chance %", "HitpartChance", 0, 100, 244)

local c2 = makeCard(combat, "fov & checks", 366, 10, 340, 200)
addToggle(c2, "Wall Check", "WallCheck", 34)
addToggle(c2, "Team Check", "TeamCheck", 62)
addToggle(c2, "Show FOV Circle", "ShowFOV", 90)
addSlider(c2, "FOV Radius", "FOVRadius", 50, 400, 118)
addSlider(c2, "Aimbot Smoothness", "Smoothness", 0.02, 1, 146, true)

local c3 = makeCard(combat, "hitbox", 366, 220, 340, 100)
addToggle(c3, "Hitbox Expander", "HitboxExpand", 34)
addDropdown(c3, "Expand Part", "HitboxPart", {"Head", "Torso", "HumanoidRootPart"}, 62)

-- Hardcore Mode
local hardcore = pages["Hardcore Mode"]
local h1 = makeCard(hardcore, "fire rate", 12, 10, 340, 170)
addToggle(h1, "Rapid Fire", "RapidFire", 34)
addKeybind(h1, "Rapid Fire Toggle Key", "RapidKey", 60)
addSlider(h1, "Rapid Fire Delay %", "RapidDelay", 0, 100, 88)
addToggle(h1, "Instant Hit", "InstantHit", 118)

local h2 = makeCard(hardcore, "accuracy", 366, 10, 340, 100)
addToggle(h2, "No Spread (Pinpoint)", "NoSpread", 34)

local h3 = makeCard(hardcore, "kill aura", 12, 190, 340, 150)
addToggle(h3, "Kill Aura", "KillAura", 34)
addKeybind(h3, "Kill Aura Toggle Key", "AuraKey", 60)
addSlider(h3, "Aura Range (studs)", "AuraRange", 5, 50, 88)

-- Weapon Mods
local wmods = pages["Weapon Mods"]
local w1 = makeCard(wmods, "weapon", 12, 10, 340, 240)
addToggle(w1, "Auto-Fire (Full-Auto)", "AutoFire", 34)
addKeybind(w1, "Auto-Fire Toggle Key", "AutoKey", 60)
addToggle(w1, "Triggerbot (Crosshair Auto-Click)", "Triggerbot", 88)
addKeybind(w1, "Triggerbot Toggle Key", "TriggerKey", 114)
addToggle(w1, "Infinite Ammo (Visual)", "InfAmmoVis", 142)
addToggle(w1, "No Recoil", "NoRecoil", 170)
addToggle(w1, "No Camera Shake / Bob", "NoShake", 198)

-- Visuals
local visuals = pages["Visuals"]
local v1 = makeCard(visuals, "player esp", 12, 10, 340, 250)
addToggle(v1, "Player ESP", "ESP", 34)
addKeybind(v1, "ESP Toggle Key", "ESPKey", 60)
addToggle(v1, "Show Name", "ESPName", 88)
addToggle(v1, "Show HP Numbers", "ESP_HP", 114)
addToggle(v1, "Show Armor Numbers", "ESP_Armor", 140)
addToggle(v1, "Tracers", "Tracers", 166)
addToggle(v1, "Head Dot", "HeadDot", 192)
addToggle(v1, "Distance Text", "DistanceText", 218)

local v2 = makeCard(visuals, "custom bar colors", 366, 10, 340, 170)
addSlider(v2, "Health Red", "HealthRed", 0, 255, 34)
addSlider(v2, "Health Green", "HealthGreen", 0, 255, 62)
addSlider(v2, "Health Blue", "HealthBlue", 0, 255, 90)
addSlider(v2, "Armor Red", "ArmorRed", 0, 255, 118)

local v3 = makeCard(visuals, "custom sky", 366, 190, 340, 130)
addDropdown(v3, "Sky Preset", "Sky", {"None", "Galaxy Sky", "Anime Sky", "Red Aurora", "Blue Aurora"}, 34)

-- Misc
local misc = pages["Misc"]
local m1 = makeCard(misc, "movement", 12, 10, 340, 210)
addToggle(m1, "WalkSpeed Override", "SpeedEnabled", 34)
addSlider(m1, "WalkSpeed", "WalkSpeed", 16, 200, 62)
addToggle(m1, "Fly", "Fly", 90)
addKeybind(m1, "Fly Toggle Key", "FlyKey", 116)
addSlider(m1, "Fly Speed", "FlySpeed", 20, 300, 144)

local m2 = makeCard(misc, "protection", 366, 10, 340, 150)
addToggle(m2, "Anti AFK", "AntiAFK", 34)
addToggle(m2, "Anti Legs", "AntiLegs", 62)
addToggle(m2, "Auto Rejoin", "AutoRejoin", 90)

-- Settings
local settings = pages["Settings"]
local s1 = makeCard(settings, "controls", 12, 10, 340, 200)
addKeybind(s1, "Menu Key", "MenuKey", 34)
addKeybind(s1, "Unload Key", "UnloadKey", 62)

local s2 = makeCard(settings, "config codes", 366, 10, 340, 290)
local cfgBox = Instance.new("TextBox")
cfgBox.Position = UDim2.fromOffset(12, 32)
cfgBox.Size = UDim2.new(1, -24, 0, 120)
cfgBox.BackgroundColor3 = Color3.fromRGB(14, 17, 25)
cfgBox.TextColor3 = TEXT
cfgBox.PlaceholderText = "Paste config code here..."
cfgBox.PlaceholderColor3 = MUTED
cfgBox.Text = ""
cfgBox.TextSize = 11
cfgBox.Font = Enum.Font.Code
cfgBox.ZIndex = 9
cfgBox.Parent = s2
Instance.new("UICorner", cfgBox).CornerRadius = UDim.new(0, 6)

local function makeBtn(parent, txt, x, y, w)
	local b = Instance.new("TextButton")
	b.Position = UDim2.fromOffset(x, y)
	b.Size = UDim2.fromOffset(w, 24)
	b.BackgroundColor3 = Color3.fromRGB(30, 36, 52)
	b.Text = txt
	b.TextColor3 = TEXT
	b.TextSize = 11
	b.Font = Enum.Font.Gotham
	b.ZIndex = 9
	b.Parent = parent
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
	return b
end

local function generateCode()
	local payload = HttpService:JSONEncode(Config)
	local enc = b64encode(payload)
	local rand = string.format("%04X", math.random(0, 65535))
	return "SWAX-" .. rand .. "-" .. enc
end

local function applyCode(code)
	pcall(function()
		local parts = code:split("-")
		if #parts < 3 or parts[1] ~= "SWAX" then return end
		local json = b64decode(parts[3])
		local data = HttpService:JSONDecode(json)
		for k, v in pairs(data) do
			if Config[k] ~= nil then Config[k] = v end
		end
		for key, fn in pairs(uiRegistry.toggles) do fn() end
		for key, fn in pairs(uiRegistry.sliders) do fn() end
		for key, fn in pairs(uiRegistry.dropdowns) do fn() end
		for key, fn in pairs(uiRegistry.keys) do fn() end
	end)
end

local saveBtn = makeBtn(s2, "Save Code", 12, 162, 96)
local loadBtn = makeBtn(s2, "Load Code", 116, 162, 96)
local copyBtn = makeBtn(s2, "Copy Code", 220, 162, 96)
local statusLbl = Instance.new("TextLabel")
statusLbl.Position = UDim2.fromOffset(12, 196)
statusLbl.Size = UDim2.new(1, -24, 0, 20)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = "status: idle"
statusLbl.TextColor3 = MUTED
statusLbl.TextSize = 11
statusLbl.Font = Enum.Font.Code
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.ZIndex = 8
statusLbl.Parent = s2

saveBtn.MouseButton1Click:Connect(function()
	local code = generateCode()
	cfgBox.Text = code
	statusLbl.Text = "generated config code"
end)
loadBtn.MouseButton1Click:Connect(function()
	applyCode(cfgBox.Text)
	statusLbl.Text = "loaded config code"
end)
copyBtn.MouseButton1Click:Connect(function()
	pcall(function()
		if setclipboard then setclipboard(cfgBox.Text) end
	end)
	statusLbl.Text = "copied to clipboard"
end)

local s3 = makeCard(settings, "detected game", 366, 310, 340, 80)
local gameLbl = Instance.new("TextLabel")
gameLbl.Position = UDim2.fromOffset(12, 30)
gameLbl.Size = UDim2.new(1, -24, 0, 44)
gameLbl.BackgroundTransparency = 1
gameLbl.Text = string.format("Game: %s | Mode: %s | ID: %d", DetectedGame.name, DetectedGame.mode, DetectedGame.placeId)
gameLbl.TextColor3 = TEXT
gameLbl.TextSize = 11
gameLbl.Font = Enum.Font.Code
gameLbl.TextXAlignment = Enum.TextXAlignment.Left
gameLbl.TextYAlignment = Enum.TextYAlignment.Top
gameLbl.ZIndex = 8
gameLbl.Parent = s3

local unloadBtn = makeBtn(settings, "Uninject (Unload)", 12, 398, 340)
unloadBtn.BackgroundColor3 = Color3.fromRGB(45, 20, 25)
unloadBtn.MouseButton1Click:Connect(function()
	pcall(function() getgenv().swax = nil end)
	gui:Destroy()
end)

-- drag
local dragging, dragStart, startPos
top.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- ================= KEYBINDS =================
local heldKeys = {}
local keyMap = {}
local function refreshKeyMap()
	keyMap = {}
	for k, v in pairs(Config) do
		if type(v) == "string" and k:find("Key") and v ~= "None" then
			keyMap[v] = k
		end
	end
end
refreshKeyMap()

UserInputService.InputBegan:Connect(function(input, processed)
	if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
	local name = input.KeyCode.Name
	heldKeys[name] = true
	if Config.MenuKey ~= "None" and name == Config.MenuKey then
		main.Visible = not main.Visible
	elseif Config.UnloadKey ~= "None" and name == Config.UnloadKey then
		pcall(function() getgenv().swax = nil end)
		gui:Destroy()
	end
	refreshKeyMap()
	-- toggle bindings
	if Config.SilentKey ~= "None" and name == Config.SilentKey then Config.SilentAim = not Config.SilentAim end
	if Config.AimbotKey ~= "None" and name == Config.AimbotKey then Config.Aimbot = not Config.Aimbot end
	if Config.RapidKey ~= "None" and name == Config.RapidKey then Config.RapidFire = not Config.RapidFire end
	if Config.AuraKey ~= "None" and name == Config.AuraKey then Config.KillAura = not Config.KillAura end
	if Config.AutoKey ~= "None" and name == Config.AutoKey then Config.AutoFire = not Config.AutoFire end
	if Config.TriggerKey ~= "None" and name == Config.TriggerKey then Config.Triggerbot = not Config.Triggerbot end
	if Config.ESPKey ~= "None" and name == Config.ESPKey then Config.ESP = not Config.ESP end
	if Config.FlyKey ~= "None" and name == Config.FlyKey then Config.Fly = not Config.Fly end
	-- sync UI
	for _, fn in pairs(uiRegistry.toggles) do fn() end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Keyboard then
		heldKeys[input.KeyCode.Name] = false
	end
end)

-- ================= ESP =================
local espFolder = Instance.new("Folder")
espFolder.Name = "swax_esp"
espFolder.Parent = gui
local tracerFolder = Instance.new("Folder")
tracerFolder.Name = "swax_tracers"
tracerFolder.Parent = gui
local espCache = {}

local function createESP(p)
	local box = Instance.new("Frame")
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.BackgroundTransparency = 1
	box.ZIndex = 2
	box.Visible = false
	box.Parent = espFolder
	local stroke = Instance.new("UIStroke")
	stroke.Color = BLUE
	stroke.Thickness = 1.5
	stroke.Parent = box
	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(1, 0, 0, 14)
	nameLbl.Position = UDim2.new(0, 0, 0, -18)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = p.Name
	nameLbl.TextColor3 = TEXT
	nameLbl.TextSize = 11
	nameLbl.Font = Enum.Font.GothamBold
	nameLbl.ZIndex = 3
	nameLbl.Parent = box
	local hpBar = Instance.new("Frame")
	hpBar.AnchorPoint = Vector2.new(1, 1)
	hpBar.Position = UDim2.new(0, -4, 1, 0)
	hpBar.Size = UDim2.new(0, 3, 1, 0)
	hpBar.BackgroundColor3 = Color3.fromRGB(Config.HealthRed, Config.HealthGreen, Config.HealthBlue)
	hpBar.BorderSizePixel = 0
	hpBar.ZIndex = 3
	hpBar.Parent = box
	local hpLbl = Instance.new("TextLabel")
	hpLbl.Size = UDim2.new(1, 0, 0, 12)
	hpLbl.Position = UDim2.new(0, 0, 1, 2)
	hpLbl.BackgroundTransparency = 1
	hpLbl.TextColor3 = TEXT
	hpLbl.TextSize = 10
	hpLbl.Font = Enum.Font.Gotham
	hpLbl.ZIndex = 3
	hpLbl.Parent = box
	local distLbl = Instance.new("TextLabel")
	distLbl.Size = UDim2.new(1, 0, 0, 12)
	distLbl.Position = UDim2.new(0, 0, 0, -30)
	distLbl.BackgroundTransparency = 1
	distLbl.TextColor3 = MUTED
	distLbl.TextSize = 10
	distLbl.Font = Enum.Font.Gotham
	distLbl.ZIndex = 3
	distLbl.Parent = box
	local headDot = Instance.new("Frame")
	headDot.Size = UDim2.fromOffset(6, 6)
	headDot.AnchorPoint = Vector2.new(0.5, 0.5)
	headDot.Position = UDim2.new(0.5, 0, 0, -8)
	headDot.BackgroundColor3 = BLUE
	headDot.BorderSizePixel = 0
	headDot.Visible = false
	headDot.ZIndex = 4
	headDot.Parent = box
	Instance.new("UICorner", headDot).CornerRadius = UDim.new(1, 0)
	local tracer = Instance.new("Frame")
	tracer.AnchorPoint = Vector2.new(0, 0.5)
	tracer.BackgroundColor3 = BLUE
	tracer.BorderSizePixel = 0
	tracer.ZIndex = 1
	tracer.Visible = false
	tracer.Parent = tracerFolder
	return {box = box, stroke = stroke, name = nameLbl, hpBar = hpBar, hpLbl = hpLbl, distLbl = distLbl, headDot = headDot, tracer = tracer}
end

local function hasLOS(part)
	local origin = Camera.CFrame.Position
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local excl = {}
	if LocalPlayer.Character then excl[#excl + 1] = LocalPlayer.Character end
	excl[#excl + 1] = part
	excl[#excl + 1] = part.Parent
	params.FilterDescendantsInstances = excl
	local result = workspace:Raycast(origin, part.Position - origin, params)
	return result == nil or result.Instance:IsDescendantOf(part.Parent)
end

local function teamOK(p)
	if not Config.TeamCheck then return true end
	if not LocalPlayer.Team then return true end
	return p.Team ~= LocalPlayer.Team
end

local function getBoxBounds(character)
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	local found = false
	for _, d in ipairs(character:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name == "Head" or d.Name == "Torso" or d.Name == "UpperTorso" or d.Name == "LowerTorso" or d.Name == "HumanoidRootPart" or d.Name:find("Leg") or d.Name:find("Arm")) then
			local pos, onScreen = Camera:WorldToViewportPoint(d.Position)
			if onScreen then
				local offset = math.clamp(1200 / math.max(1, (Camera.CFrame.Position - d.Position).Magnitude), 2, 40)
				minX = math.min(minX, pos.X - offset)
				maxX = math.max(maxX, pos.X + offset)
				minY = math.min(minY, pos.Y - offset * 1.5)
				maxY = math.max(maxY, pos.Y + offset * 1.5)
				found = true
			end
		end
	end
	if not found then return nil end
	return minX, minY, maxX, maxY
end

local function updateESP()
	local viewport = Camera.ViewportSize
	local startX, startY = viewport.X / 2, viewport.Y
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and teamOK(p) then
			local root = p.Character:FindFirstChild("HumanoidRootPart")
			local hum = p.Character:FindFirstChildOfClass("Humanoid")
			if root and hum and hum.Health > 0 then
				local entry = espCache[p]
				if not entry then entry = createESP(p); espCache[p] = entry end
				local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
				local los = hasLOS(root)
				local visible = onScreen and (not Config.WallCheck or los)
				if Config.ESP and visible then
					local minX, minY, maxX, maxY = getBoxBounds(p.Character)
					if minX then
						entry.box.Visible = true
						entry.box.Position = UDim2.fromOffset((minX + maxX) / 2, (minY + maxY) / 2)
						entry.box.Size = UDim2.fromOffset(math.max(maxX - minX, 12), math.max(maxY - minY, 24))
					else
						local dist = (Camera.CFrame.Position - root.Position).Magnitude
						local scale = math.clamp(800 / dist, 24, 140)
						entry.box.Visible = true
						entry.box.Position = UDim2.fromOffset(pos.X, pos.Y)
						entry.box.Size = UDim2.fromOffset(scale, scale * 2)
					end
					entry.stroke.Color = los and BLUE or Color3.fromRGB(255, 80, 80)
					entry.name.Visible = Config.ESPName
					entry.name.Text = p.Name
					entry.hpBar.BackgroundColor3 = Color3.fromRGB(Config.HealthRed, Config.HealthGreen, Config.HealthBlue)
					local frac = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
					entry.hpBar.Size = UDim2.new(0, 3, frac, 0)
					entry.hpLbl.Visible = Config.ESP_HP
					entry.hpLbl.Text = tostring(math.floor(hum.Health))
					local dist = (Camera.CFrame.Position - root.Position).Magnitude
					entry.distLbl.Visible = Config.DistanceText
					entry.distLbl.Text = string.format("%dm", math.floor(dist))
					entry.headDot.Visible = Config.HeadDot
				else
					entry.box.Visible = false
					entry.headDot.Visible = false
					entry.distLbl.Visible = false
				end

				if Config.Tracers and visible then
					local dx = pos.X - startX
					local dy = pos.Y - startY
					local len = math.sqrt(dx * dx + dy * dy)
					local ang = math.deg(math.atan2(dy, dx))
					entry.tracer.Visible = true
					entry.tracer.Position = UDim2.fromOffset(startX, startY)
					entry.tracer.Size = UDim2.fromOffset(len, 1.5)
					entry.tracer.Rotation = ang
					entry.tracer.BackgroundColor3 = los and BLUE or Color3.fromRGB(255, 80, 80)
				else
					entry.tracer.Visible = false
				end
			end
		elseif espCache[p] then
			espCache[p].box.Visible = false
			espCache[p].tracer.Visible = false
		end
	end
end

Players.PlayerRemoving:Connect(function(p)
	if espCache[p] then
		espCache[p].box:Destroy()
		espCache[p].tracer:Destroy()
		espCache[p] = nil
	end
end)

-- ================= TARGETING =================
local function partFor(character)
	local mode = Config.Hitpart
	local part
	if mode == "Head" then
		part = character:FindFirstChild("Head")
	elseif mode == "Torso" then
		part = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	end
	if not part then part = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Head") end
	return part
end

local function getTarget()
	local center = Camera.ViewportSize / 2
	local best, bestScore = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and p.Character and teamOK(p) then
			local hum = p.Character:FindFirstChildOfClass("Humanoid")
			local part = partFor(p.Character)
			if part and hum and hum.Health > 0 then
				local screen, onScreen = Camera:WorldToViewportPoint(part.Position)
				if onScreen then
					local d2d = (Vector2.new(screen.X, screen.Y) - center).Magnitude
					if d2d <= Config.FOVRadius then
						if not Config.WallCheck or hasLOS(part) then
							local score = d2d
							if Config.Priority == "Lowest HP" then score = hum.Health end
							if score < bestScore then
								best = part
								bestScore = score
							end
						end
					end
				end
			end
		end
	end
	return best
end

-- ================= SILENT AIM + MOUST MOVEMENT =================
local mouse = LocalPlayer:GetMouse()
local firing = false
UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.UserInputType == Enum.UserInputType.MouseButton1 then firing = true end
end)
UserInputService.InputEnded:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 then firing = false end
end)

pcall(function()
	local mt = getrawmetatable and getrawmetatable(mouse)
	local oldIndex = mt and mt.__index
	if mt and oldIndex and setreadonly then
		setreadonly(mt, false)
		mt.__index = function(self, key)
			if self == mouse and Config.SilentAim then
				local active = true
				if Config.Activation == "Hold Key" then
					active = Config.SilentKey ~= "None" and heldKeys[Config.SilentKey] or false
				end
				if active then
					local t = getTarget()
					if t and math.random(1, 100) <= Config.HitpartChance then
						local predicted = t.Position + (t.Velocity * Config.Prediction)
						local camPos = Camera.CFrame.Position
						if key == "Hit" then
							return CFrame.new(predicted)
						elseif key == "Target" then
							return t
						elseif key == "UnitRay" then
							return Ray.new(camPos, (predicted - camPos).Unit)
						elseif key == "Origin" then
							return camPos
						end
					end
				end
			end
			return oldIndex(self, key)
		end
		setreadonly(mt, true)
	end
end)

-- Fallback silent aim via mouse delta when firing
local lastSilentAdjust = 0
RunService.RenderStepped:Connect(function(dt)
	pcall(function()
		if Config.SilentAim and firing then
			local active = true
			if Config.Activation == "Hold Key" then
				active = Config.SilentKey ~= "None" and heldKeys[Config.SilentKey] or false
			end
			if active then
				local t = getTarget()
				if t and math.random(1, 100) <= Config.HitpartChance then
					local screen, onScreen = Camera:WorldToViewportPoint(t.Position + t.Velocity * Config.Prediction)
					if onScreen then
						local vp = Camera.ViewportSize
						local cx, cy = vp.X / 2, vp.Y / 2
						local dx, dy = screen.X - cx, screen.Y - cy
						if mousemoverel and (math.abs(dx) > 2 or math.abs(dy) > 2) then
							pcall(function() mousemoverel(dx, dy) end)
						end
					end
				end
			end
		end
	end)
end)

-- Aimbot camera + mouse fallback
RunService.RenderStepped:Connect(function(dt)
	pcall(function()
		if Config.Aimbot then
			local active = true
			if Config.Activation == "Hold Key" then
				active = Config.AimbotKey ~= "None" and heldKeys[Config.AimbotKey] or false
			end
			if active then
				local t = getTarget()
				if t and math.random(1, 100) <= Config.HitpartChance then
					local predicted = t.Position + (t.Velocity * Config.Prediction)
					local camPos = Camera.CFrame.Position
					local targetCF = CFrame.new(camPos, predicted)
					Camera.CFrame = Camera.CFrame:Lerp(targetCF, math.clamp(Config.Smoothness, 0.02, 1))
					if mousemoverel then
						local screen, onScreen = Camera:WorldToViewportPoint(predicted)
						if onScreen then
							local vp = Camera.ViewportSize
							local dx = (screen.X - vp.X / 2) * Config.Smoothness * 0.4
							local dy = (screen.Y - vp.Y / 2) * Config.Smoothness * 0.4
							if math.abs(dx) > 1 or math.abs(dy) > 1 then
								pcall(function() mousemoverel(dx, dy) end)
							end
						end
					end
				end
			end
		end
	end)
end)

-- ================= HITBOX =================
local hitboxCache = {}
local origSizes = {}
RunService.Heartbeat:Connect(function()
	pcall(function()
		if Config.HitboxExpand then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer and p.Character and teamOK(p) then
					local part = p.Character:FindFirstChild(Config.HitboxPart)
					if part and part:IsA("BasePart") then
						if not origSizes[part] then origSizes[part] = part.Size end
						part.Size = origSizes[part] * 2.5
						hitboxCache[part] = true
					end
				end
			end
		else
			for part in pairs(hitboxCache) do
				if part.Parent and origSizes[part] then part.Size = origSizes[part] end
				hitboxCache[part] = nil
				origSizes[part] = nil
			end
		end
	end)
end)

-- ================= KILL AURA =================
local auraCooldown = 0
RunService.Heartbeat:Connect(function()
	pcall(function()
		if Config.KillAura then
			if tick() - auraCooldown < 0.12 then return end
			local char = LocalPlayer.Character
			if not char then return end
			local root = char:FindFirstChild("HumanoidRootPart")
			if not root then return end
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer and p.Character and teamOK(p) then
					local hum = p.Character:FindFirstChildOfClass("Humanoid")
					local pr = p.Character:FindFirstChild("HumanoidRootPart")
					if hum and pr and hum.Health > 0 then
						if (root.Position - pr.Position).Magnitude <= Config.AuraRange then
							pcall(function()
								mouse1click()
								local tool = char:FindFirstChildOfClass("Tool")
								if tool then tool:Activate() end
							end)
						end
					end
				end
			end
			auraCooldown = tick()
		end
	end)
end)

-- ================= MOVEMENT + FLY =================
local flyBV, flyBG
RunService.Heartbeat:Connect(function()
	pcall(function()
		local char = LocalPlayer.Character
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		if not hum or not root then return end
		if Config.SpeedEnabled then hum.WalkSpeed = Config.WalkSpeed end
		if Config.Fly then
			hum.PlatformStand = true
			if not flyBV or flyBV.Parent ~= root then
				if flyBV then flyBV:Destroy() end
				if flyBG then flyBG:Destroy() end
				flyBV = Instance.new("BodyVelocity")
				flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
				flyBV.Velocity = Vector3.zero
				flyBV.Parent = root
				flyBG = Instance.new("BodyGyro")
				flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
				flyBG.P = 1000
				flyBG.D = 50
				flyBG.Parent = root
			end
			local dir = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
			if dir.Magnitude > 0 then dir = dir.Unit end
			flyBV.Velocity = dir * Config.FlySpeed
			flyBG.CFrame = Camera.CFrame
		else
			if flyBV then flyBV:Destroy(); flyBV = nil end
			if flyBG then flyBG:Destroy(); flyBG = nil end
			if hum.PlatformStand then hum.PlatformStand = false end
		end
	end)
end)

-- ================= ANTI LEGS =================
RunService.Heartbeat:Connect(function()
	pcall(function()
		if Config.AntiLegs then
			local char = LocalPlayer.Character
			if char then
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum and not Config.Fly then
					hum:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
				end
				for _, c in ipairs(char:GetChildren()) do
					if c:IsA("BodyAngularVelocity") or c:IsA("BodyVelocity") or c:IsA("BodyForce") or c:IsA("VectorForce") then
						if c ~= flyBV then c:Destroy() end
					end
				end
			end
		end
	end)
end)

-- ================= RAPID FIRE / AUTO FIRE / TRIGGERBOT =================
local rapidCooldown = 0
task.spawn(function()
	while gui.Parent do
		task.wait(0.01)
		pcall(function()
			local char = LocalPlayer.Character
			local tool = char and char:FindFirstChildOfClass("Tool")
			if Config.AutoFire and firing then
				if tool then
					pcall(function() tool:Deactivate() end)
					pcall(function() tool:Activate() end)
				else
					mouse1click()
				end
			end
			if Config.RapidFire and firing then
				local now = tick()
				local delay = math.clamp(Config.RapidDelay / 100, 0.01, 0.25)
				if now - rapidCooldown >= delay then
					if tool then
						pcall(function() tool:Deactivate() end)
						pcall(function() tool:Activate() end)
					end
					pcall(function() mouse1click() end)
					rapidCooldown = now
				end
			end
			if Config.Triggerbot then
				local t = getTarget()
				if t then mouse1click() end
			end
		end)
	end
end)

-- ================= NO SPREAD / NO RECOIL =================
RunService.Heartbeat:Connect(function()
	pcall(function()
		local char = LocalPlayer.Character
		if not char then return end
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			if Config.NoSpread then
				for _, d in ipairs(tool:GetDescendants()) do
					if d:IsA("NumberValue") or d:IsA("IntValue") then
						local n = d.Name:lower()
						if n:find("spread") or n:find("accuracy") then
							pcall(function() d.Value = 0 end)
						end
					end
				end
				pcall(function() tool:SetAttribute("Spread", 0) end)
			end
			if Config.NoRecoil then
				for _, d in ipairs(tool:GetDescendants()) do
					if d:IsA("NumberValue") or d:IsA("IntValue") then
						local n = d.Name:lower()
						if n:find("recoil") or n:find("kick") or n:find("shake") then
							pcall(function() d.Value = 0 end)
						end
					end
				end
			end
		end
		if Config.NoRecoil or Config.NoShake then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then hum.CameraOffset = hum.CameraOffset:Lerp(Vector3.zero, 0.5) end
		end
	end)
end)

-- ================= INFINITE AMMO =================
RunService.Heartbeat:Connect(function()
	pcall(function()
		if Config.InfAmmoVis then
			local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
			local char = LocalPlayer.Character
			local function patch(container)
				if not container then return end
				for _, t in ipairs(container:GetChildren()) do
					if t:IsA("Tool") then
						for _, d in ipairs(t:GetDescendants()) do
							if (d:IsA("IntValue") or d:IsA("NumberValue")) and (d.Name:lower():find("ammo") or d.Name:lower():find("mag")) then
								pcall(function() d.Value = 30 end)
							end
						end
					end
				end
			end
			patch(bp); patch(char)
		end
	end)
end)

-- ================= CUSTOM SKIES =================
local skyObjects = {}
local function clearSky()
	for _, obj in pairs(skyObjects) do
		pcall(function() obj:Destroy() end)
	end
	skyObjects = {}
end

local function applySky(preset)
	clearSky()
	if preset == "None" then return end
	local presets = {
		["Galaxy Sky"] = {
			bk = "rbxassetid://1594083967", bt = "rbxassetid://1594083967",
			lf = "rbxassetid://1594083967", rt = "rbxassetid://1594083967",
			fr = "rbxassetid://1594083967", up = "rbxassetid://1594083967",
			fog = Color3.fromRGB(25, 10, 50), ambient = Color3.fromRGB(80, 50, 140),
			ccTint = Color3.fromRGB(150, 120, 255),
		},
		["Anime Sky"] = {
			bk = "rbxassetid://271042910", bt = "rbxassetid://271042910",
			lf = "rbxassetid://271042910", rt = "rbxassetid://271042910",
			fr = "rbxassetid://271042910", up = "rbxassetid://271042910",
			fog = Color3.fromRGB(255, 180, 220), ambient = Color3.fromRGB(255, 220, 240),
			ccTint = Color3.fromRGB(255, 180, 230),
		},
		["Red Aurora"] = {
			bk = "rbxassetid://617392307", bt = "rbxassetid://617392307",
			lf = "rbxassetid://617392307", rt = "rbxassetid://617392307",
			fr = "rbxassetid://617392307", up = "rbxassetid://617392307",
			fog = Color3.fromRGB(120, 20, 30), ambient = Color3.fromRGB(200, 80, 90),
			ccTint = Color3.fromRGB(255, 120, 120),
		},
		["Blue Aurora"] = {
			bk = "rbxassetid://617392307", bt = "rbxassetid://617392307",
			lf = "rbxassetid://617392307", rt = "rbxassetid://617392307",
			fr = "rbxassetid://617392307", up = "rbxassetid://617392307",
			fog = Color3.fromRGB(20, 60, 120), ambient = Color3.fromRGB(80, 150, 220),
			ccTint = Color3.fromRGB(120, 200, 255),
		},
	}
	local p = presets[preset]
	if not p then return end
	local sky = Instance.new("Sky")
	sky.SkyboxBk = p.bk; sky.SkyboxBt = p.bt; sky.SkyboxLf = p.lf
	sky.SkyboxRt = p.rt; sky.SkyboxFr = p.fr; sky.SkyboxUp = p.up
	sky.Parent = Lighting
	skyObjects[#skyObjects + 1] = sky

	local cc = Instance.new("ColorCorrectionEffect")
	cc.TintColor = p.ccTint
	cc.Parent = Lighting
	skyObjects[#skyObjects + 1] = cc

	local atmo = Instance.new("Atmosphere")
	atmo.Density = 0.3
	atmo.Color = p.ambient
	atmo.Parent = Lighting
	skyObjects[#skyObjects + 1] = atmo

	Lighting.FogColor = p.fog
	Lighting.OutdoorAmbient = p.ambient
end

local lastSky = "None"
RunService.Heartbeat:Connect(function()
	pcall(function()
		if Config.Sky ~= lastSky then
			lastSky = Config.Sky
			applySky(Config.Sky)
		end
	end)
end)

-- ================= MAIN RENDER =================
RunService.RenderStepped:Connect(function()
	pcall(function()
		Camera = workspace.CurrentCamera
		fovFrame.Visible = Config.ShowFOV
		if Config.ShowFOV then
			fovFrame.Size = UDim2.fromOffset(Config.FOVRadius * 2, Config.FOVRadius * 2)
		end
		updateESP()
	end)
end)

-- ================= ANTI AFK / AUTO REJOIN =================
task.spawn(function()
	while gui.Parent do
		task.wait(1)
		if Config.AntiAFK and LocalPlayer.Character then
			pcall(function()
				local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then hum:ChangeState(Enum.HumanoidStateType.Running) end
			end)
		end
	end
end)

pcall(function()
	LocalPlayer.OnTeleport:Connect(function(state)
		if Config.AutoRejoin and state == Enum.TeleportState.Failed then
			pcall(function()
				game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
			end)
		end
	end)
end)
