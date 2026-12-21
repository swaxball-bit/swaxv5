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
Instance.new("UICor
