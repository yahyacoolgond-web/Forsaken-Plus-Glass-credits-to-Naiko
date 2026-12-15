local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local SoundService = game:GetService("SoundService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local parent = player:WaitForChild("PlayerGui")

local old = parent:FindFirstChild("ForsakenPlusGlass")
if old then old:Destroy() end

local function new(class, props, par)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	o.Parent = par
	return o
end

local function C(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local function pos(x, y)
	return UDim2.fromOffset(x, y)
end

local white = C(246, 248, 255)
local muted = C(164, 177, 199)
local accent = C(132, 190, 255)

local function round(o, r)
	return new("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

local function frame(p, x, y, w, h, c, a, r)
	local o = new("Frame", {
		Position = pos(x, y),
		Size = pos(w, h),
		BackgroundColor3 = c or white,
		BackgroundTransparency = a or 0,
		BorderSizePixel = 0,
	}, p)
	if r then round(o, r) end
	return o
end

local function text(p, s, x, y, w, h, size, color, bold)
	return new("TextLabel", {
		Position = pos(x, y),
		Size = pos(w, h),
		BackgroundTransparency = 1,
		Text = s,
		TextColor3 = color or white,
		TextSize = size,
		Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, p)
end

local icons = {
	dashboard = 139929981863901,
	settings = 80758916183665,
	bell = 97392696311902,
	image = 112751259236831,
	close = 110786993356448,
	minus = 118026365011536,
	refresh = 138133190015277,
	activity = 94212016861936,
	sparkles = 138635884129147,
	sliders = 85538382643347,
	arrow = 113692007244654,
}

local function icon(p, n, x, y, s, color)
	return new("ImageLabel", {
		Position = pos(x, y),
		Size = pos(s, s),
		BackgroundTransparency = 1,
		Image = "rbxassetid://" .. icons[n],
		ImageColor3 = color or white,
		ScaleType = Enum.ScaleType.Fit,
	}, p)
end

local connections = {}
local alive = true

local function on(sig, fn)
	local c = sig:Connect(fn)
	table.insert(connections, c)
	return c
end

player.Idled:Connect(function()
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end)

local State = {
	InfiniteStamina = false,
	AntiSlow = false,
	SpeedEnabled = false,
	SpeedValue = 22,
	Noclip = false,
	FullBright = false,
	KillerESP = false,
	SurvivorESP = false,
	GeneratorESP = false,
	AutoBlock = false,
	AutoBlockMode = "Automatic",
	AutoPunch = false,
	BlockCooldown = 0,
	AnimChanger = false,
	SelectedAnim = "Default",
}

local AnimList = {
	"Default",
	"Ninja",
	"Zombie",
	"Stylish",
	"Robot",
	"Cartoony",
	"Superhero",
	"Elder",
	"Toy",
	"Old School"
}

local AnimIds = {
	Default = {
		idle = "http://www.roblox.com/asset/?id=180435571",
		walk = "http://www.roblox.com/asset/?id=180426354",
		run = "http://www.roblox.com/asset/?id=180426354"
	},
	Ninja = {
		idle = "http://www.roblox.com/asset/?id=656117400",
		walk = "http://www.roblox.com/asset/?id=656118341",
		run = "http://www.roblox.com/asset/?id=656118852"
	},
	Zombie = {
		idle = "http://www.roblox.com/asset/?id=616158929",
		walk = "http://www.roblox.com/asset/?id=616161497",
		run = "http://www.roblox.com/asset/?id=616163682"
	},
	Stylish = {
		idle = "http://www.roblox.com/asset/?id=616136790",
		walk = "http://www.roblox.com/asset/?id=616138447",
		run = "http://www.roblox.com/asset/?id=616140816"
	},
	Robot = {
		idle = "http://www.roblox.com/asset/?id=616136790",
		walk = "http://www.roblox.com/asset/?id=616138447",
		run = "http://www.roblox.com/asset/?id=616140816"
	},
	Cartoony = {
		idle = "http://www.roblox.com/asset/?id=742637544",
		walk = "http://www.roblox.com/asset/?id=742640026",
		run = "http://www.roblox.com/asset/?id=742638842"
	},
	Superhero = {
		idle = "http://www.roblox.com/asset/?id=616111295",
		walk = "http://www.roblox.com/asset/?id=616113536",
		run = "http://www.roblox.com/asset/?id=616117093"
	},
	Elder = {
		idle = "http://www.roblox.com/asset/?id=845386501",
		walk = "http://www.roblox.com/asset/?id=845397239",
		run = "http://www.roblox.com/asset/?id=845403856"
	},
	Toy = {
		idle = "http://www.roblox.com/asset/?id=782841498",
		walk = "http://www.roblox.com/asset/?id=782843345",
		run = "http://www.roblox.com/asset/?id=782845736"
	},
	["Old School"] = {
		idle = "http://www.roblox.com/asset/?id=5319828216",
		walk = "http://www.roblox.com/asset/?id=5319831724",
		run = "http://www.roblox.com/asset/?id=5319844329"
	}
}

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "ForsakenPlusGlassESP"
ESPFolder.Parent = game:GetService("CoreGui")

local function GetCharacter()
	return player.Character
end

local function GetHumanoid()
	local char = GetCharacter()
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function GetRoot()
	local char = GetCharacter()
	return char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
end

local function ClearESP()
	for _, v in ipairs(ESPFolder:GetChildren()) do
		v:Destroy()
	end
end

local function CreateESP(object, color, textLabel)
	if not object or not object.Parent then return end

	local highlight = Instance.new("Highlight")
	highlight.Adornee = object
	highlight.FillColor = color
	highlight.OutlineColor = color
	highlight.FillTransparency = 0.6
	highlight.OutlineTransparency = 0.25
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = ESPFolder

	if textLabel then
		local part = object:IsA("Model") and (object.PrimaryPart or object:FindFirstChild("HumanoidRootPart") or object:FindFirstChildWhichIsA("BasePart"))
		if part then
			local billboard = Instance.new("BillboardGui")
			billboard.Adornee = part
			billboard.Size = UDim2.new(0, 200, 0, 40)
			billboard.StudsOffset = Vector3.new(0, 3.5, 0)
			billboard.AlwaysOnTop = true
			billboard.Parent = ESPFolder

			local label = Instance.new("TextLabel")
			label.Size = UDim2.new(1, 0, 1, 0)
			label.BackgroundTransparency = 1
			label.Text = textLabel
			label.TextColor3 = color
			label.TextStrokeTransparency = 0.3
			label.Font = Enum.Font.GothamBold
			label.TextSize = 14
			label.Parent = billboard
		end
	end
end

local function ApplyAnimation()
	local hum = GetHumanoid()
	if not hum then return end

	local animate = hum.Parent and hum.Parent:FindFirstChild("Animate")
	if not animate then return end

	local data = AnimIds[State.SelectedAnim]
	if not data then return end

	pcall(function()
		if animate:FindFirstChild("idle") then
			local idle = animate.idle:FindFirstChildOfClass("Animation") or animate.idle:FindFirstChild("Animation1")
			if idle then idle.AnimationId = data.idle end
		end
		if animate:FindFirstChild("walk") then
			local walk = animate.walk:FindFirstChildOfClass("Animation")
			if walk then walk.AnimationId = data.walk end
		end
		if animate:FindFirstChild("run") then
			local run = animate.run:FindFirstChildOfClass("Animation")
			if run then run.AnimationId = data.run end
		end
	end)
end

local function TryBlock()
	if tick() - State.BlockCooldown < 0.75 then return end
	State.BlockCooldown = tick()

	pcall(function()
		local vim = game:GetService("VirtualInputManager")
		if vim then
			vim:SendKeyEvent(true, Enum.KeyCode.Q, false, game)
			task.wait(0.04)
			vim:SendKeyEvent(false, Enum.KeyCode.Q, false, game)
		end
	end)

	pcall(function()
		local mainUI = player.PlayerGui:FindFirstChild("MainUI")
		if mainUI then
			local container = mainUI:FindFirstChild("AbilityContainer")
			if container then
				for _, btn in ipairs(container:GetDescendants()) do
					if (btn:IsA("TextButton") or btn:IsA("ImageButton")) then
						local n = string.lower(btn.Name)
						if n:find("block") or n:find("ability1") or n:find("ability") then
							pcall(function()
								firesignal(btn.MouseButton1Click)
							end)
							break
						end
					end
				end
			end
		end
	end)
end

local attackKeywords = {"slash", "swing", "attack", "punch", "hit", "m1", "swing1", "swing2", "blade"}

on(SoundService.DescendantAdded, function(sound)
	if not State.AutoBlock then return end
	if State.AutoBlockMode \~= "Sound" and State.AutoBlockMode \~= "Automatic" then return end
	if not sound:IsA("Sound") then return end

	local name = string.lower(sound.Name)
	for _, keyword in ipairs(attackKeywords) do
		if name:find(keyword) then
			local root = GetRoot()
			if root and sound.Parent then
				local part = sound.Parent:IsA("BasePart") and sound.Parent or sound.Parent:FindFirstChildWhichIsA("BasePart")
				if part and (part.Position - root.Position).Magnitude < 26 then
					TryBlock()
				end
			end
			break
		end
	end
end)

task.spawn(function()
	while alive do
		task.wait(0.04)
		if not State.AutoBlock then continue end
		if State.AutoBlockMode \~= "Animation" and State.AutoBlockMode \~= "Automatic" then continue end

		local root = GetRoot()
		if not root then continue end

		local playersFolder = workspace:FindFirstChild("Players")
		local killers = playersFolder and playersFolder:FindFirstChild("Killers")
		if not killers then continue end

		for _, killer in ipairs(killers:GetChildren()) do
			if killer:IsA("Model") then
				local kRoot = killer:FindFirstChild("HumanoidRootPart") or killer.PrimaryPart
				if kRoot and (kRoot.Position - root.Position).Magnitude < 24 then
					local hum = killer:FindFirstChildOfClass("Humanoid")
					if hum then
						local animator = hum:FindFirstChildOfClass("Animator")
						if animator then
							for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
								local animName = string.lower(tostring(track.Name) .. (track.Animation and track.Animation.Name or ""))
								if animName:find("attack") or animName:find("slash") or animName:find("swing") or animName:find("m1") or animName:find("punch") or animName:find("blade") then
									if track.TimePosition < 0.38 then
										TryBlock()
										break
									end
								end
							end
						end
					end
				end
			end
		end
	end
end)

local gui = new("ScreenGui", {
	Name = "ForsakenPlusGlass",
	ResetOnSpawn = false,
	IgnoreGuiInset = false,
	DisplayOrder = 100,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parent)

local rootGui = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
}, gui)

local function spring(x, z, w)
	return { x = x, v = 0, t = x, z = z or 0.8, w = w or 24 }
end

local function step(s, dt)
	local x, v, w, z = s.x - s.t, s.v, s.w, s.z
	if z >= 0.999 then
		local j = v + w * x
		local e = math.exp(-w * dt)
		s.x = s.t + (x + j * dt) * e
		s.v = (v - w * j * dt) * e
	else
		local d = w * math.sqrt(1 - z * z)
		local e = math.exp(-z * w * dt)
		local c, b = math.cos(d * dt), math.sin(d * dt)
		s.x = s.t + e * (x * c + (v + z * w * x) / d * b)
		s.v = e * (v * c - (z * w * v + w * w * x) / d * b)
	end
	if math.abs(s.x - s.t) < 0.0005 and math.abs(s.v) < 0.005 then
		s.x = s.t
		s.v = 0
	end
	return s.x
end

local function glass(p, x, y, w, h, r, alpha)
	local o = frame(p, x, y, w, h, C(20, 26, 39), alpha, r)
	new("UIStroke", { Color = C(198, 221, 255), Transparency = 0.76, Thickness = 1 }, o)
	new("UIGradient", {
		Rotation = 125,
		Color = ColorSequence.new(C(132, 153, 184), C(29, 38, 56)),
	}, o)
	return o
end

local anims = {}

local function button(p, label, n, x, y, w, h, fn, primary)
	local b = new("TextButton", {
		Position = pos(x, y),
		Size = pos(w, h),
		Text = "",
		AutoButtonColor = false,
		BackgroundColor3 = primary and C(205, 225, 255) or C(99, 123, 155),
		BackgroundTransparency = primary and 0.05 or 0.73,
		BorderSizePixel = 0,
	}, p)
	round(b, 11)

	local sc = new("UIScale", { Scale = 1 }, b)
	local sp = spring(1, 0.72, 30)
	table.insert(anims, { scale = sc, s = sp })

	local col = primary and C(20, 35, 55) or white
	if n then icon(b, n, 10, (h - 16) / 2, 16, col) end
	if label \~= "" then
		text(b, label, n and 33 or 10, 0, w - (n and 37 or 15), h, 12, col, true)
	end

	on(b.InputBegan, function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			sp.t = 0.94
		end
	end)
	on(b.InputEnded, function() sp.t = 1 end)
	on(b.MouseLeave, function() sp.t = 1 end)
	on(b.Activated, function()
		sp.t = 1
		fn()
	end)
	return b
end

local function createToggle(parent, y, label, initial, callback)
	local card = glass(parent, 0, y, 435, 46, 14, 0.65)
	text(card, label, 14, 0, 300, 46, 13, white, true)

	local track = new("TextButton", {
		Text = "",
		AutoButtonColor = false,
		Position = pos(370, 8),
		Size = pos(50, 30),
		BackgroundColor3 = C(70, 84, 104),
		BorderSizePixel = 0,
	}, card)
	round(track, 15)

	local knob = frame(track, 3, 3, 24, 24, white, 0, 12)
	local state = initial
	local sp = spring(state and 1 or 0, 0.72, 25)

	on(track.Activated, function()
		state = not state
		sp.t = state and 1 or 0
		callback(state)
	end)

	table.insert(anims, {
		update = function(dt)
			local t = math.clamp(step(sp, dt), 0, 1)
			knob.Position = pos(3 + 22 * t, 3)
			track.BackgroundColor3 = C(70, 84, 104):Lerp(C(57, 190, 139), t)
		end,
	})
end

local holder = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.55),
	Size = pos(620, 380),
	BackgroundTransparency = 1,
}, rootGui)

local fit = new("UIScale", { Scale = 1 }, holder)
local motion = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
}, holder)

local zoom = new("UIScale", { Scale = 0.8 }, motion)
local openSpring = spring(0.8, 0.76, 19)
openSpring.t = 1

local win = glass(motion, 0, 0, 620, 380, 24, 0.25)
win.ZIndex = 2

text(win, "FORSAKEN PLUS", 24, 12, 280, 26, 17, white, true)
text(win, "GLASS EDITION", 24, 36, 220, 16, 11, muted, false)

local status = frame(win, 270, 14, 100, 24, C(91, 190, 165), 0.81, 12)
frame(status, 9, 8, 7, 7, C(113, 242, 178), 0, 4)
text(status, "ONLINE", 22, 0, 74, 24, 10, white, true)

local visible = true
local reopen

local function setOpen(v)
	visible = v
	openSpring.t = v and 1 or 0.78
	if v then
		holder.Visible = true
		reopen.Visible = false
	end
end

button(win, "", "minus", 516, 12, 38, 32, function() setOpen(false) end)
button(win, "", "close", 558, 12, 38, 32, function() setOpen(false) end)

local nav = glass(win, 14, 60, 144, 300, 18, 0.60)
local pane = frame(win, 171, 60, 435, 300, white, 1)
pane.ClipsDescendants = true

local pages = {}
local active = 1
local pageSpring = spring(0, 0.82, 25)
local oldPage = nil
local direction = 1
local highlight = frame(nav, 7, 9, 130, 36, C(138, 185, 250), 0.77, 10)
local highlightSpring = spring(9, 0.77, 25)

local function selectPage(i)
	if i == active then return end
	if oldPage then oldPage.Visible = false end
	oldPage = pages[active]
	direction = i > active and 1 or -1
	active = i
	highlightSpring.t = 9 + (i - 1) * 44
	pageSpring.x = 0
	pageSpring.v = 0
	pageSpring.t = 1
	pages[i].Position = pos(direction * 435, 0)
	pages[i].Visible = true
end

local tabData = {
	{ "Player", "activity" },
	{ "Combat", "sparkles" },
	{ "Visuals", "image" },
	{ "Anims", "sliders" },
	{ "Settings", "settings" },
}

for i, v in ipairs(tabData) do
	local idx = i
	button(nav, v[1], v[2], 7, 9 + (i - 1) * 44, 130, 36, function()
		selectPage(idx)
	end).BackgroundTransparency = 1

	local page = frame(pane, 0, 0, 435, 300, white, 1)
	page.Visible = i == 1
	pages[i] = page
end

text(nav, "NAIKO INSPIRED", 10, 270, 130, 18, 10, muted, true)

local playerPage = pages[1]
text(playerPage, "Player", 4, 4, 400, 24, 18, white, true)
createToggle(playerPage, 36, "Infinite Stamina", false, function(v) State.InfiniteStamina = v end)
createToggle(playerPage, 88, "Anti
Slowness", false, function(v) State.AntiSlow = v end)
createToggle(playerPage, 140, "Speed Multiplier", false, function(v)
	State.SpeedEnabled = v
	local hum = GetHumanoid()
	if hum and not v then hum.WalkSpeed = 16 end
end)
createToggle(playerPage, 192, "Noclip", false, function(v) State.Noclip = v end)

local combatPage = pages[2]
text(combatPage, "Combat", 4, 4, 400, 24, 18, white, true)
createToggle(combatPage, 36, "Auto Block", false, function(v) State.AutoBlock = v end)
createToggle(combatPage, 88, "Auto Punch", false, function(v) State.AutoPunch = v end)

text(combatPage, "Detection Mode", 4, 145, 200, 18, 13, muted, true)

local modeButtons = {}
local modes = {"Sound", "Animation", "Automatic"}

local function updateModeButtons()
	for _, btn in ipairs(modeButtons) do
		btn.BackgroundTransparency = (btn.Name == State.AutoBlockMode) and 0.1 or 0.7
	end
end

for i, mode in ipairs(modes) do
	local btn = button(combatPage, mode, nil, 4 + (i-1)*142, 170, 135, 38, function()
		State.AutoBlockMode = mode
		updateModeButtons()
	end)
	btn.Name = mode
	table.insert(modeButtons, btn)
end
updateModeButtons()

local visualsPage = pages[3]
text(visualsPage, "Visuals", 4, 4, 400, 24, 18, white, true)
createToggle(visualsPage, 36, "Killer ESP", false, function(v)
	State.KillerESP = v
	if not v then ClearESP() end
end)
createToggle(visualsPage, 88, "Survivor ESP", false, function(v)
	State.SurvivorESP = v
	if not v then ClearESP() end
end)
createToggle(visualsPage, 140, "Generator ESP", false, function(v)
	State.GeneratorESP = v
	if not v then ClearESP() end
end)
createToggle(visualsPage, 192, "Fullbright", false, function(v)
	State.FullBright = v
	if v then
		Lighting.Brightness = 2
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
		Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
	else
		Lighting.Brightness = 1
		Lighting.FogEnd = 1000
		Lighting.GlobalShadows = true
	end
end)

local animPage = pages[4]
text(animPage, "Animation Changer", 4, 4, 400, 24, 18, white, true)
createToggle(animPage, 36, "Enable Anim Changer", false, function(v)
	State.AnimChanger = v
	if v then ApplyAnimation() end
end)

text(animPage, "Select Animation:", 4, 95, 300, 20, 13, muted, true)

local currentAnimIndex = 1
local animLabel = text(animPage, "Default", 4, 125, 300, 24, 16, white, true)

button(animPage, "Previous", nil, 4, 165, 130, 40, function()
	currentAnimIndex = currentAnimIndex - 1
	if currentAnimIndex < 1 then currentAnimIndex = #AnimList end
	State.SelectedAnim = AnimList[currentAnimIndex]
	animLabel.Text = State.SelectedAnim
	if State.AnimChanger then ApplyAnimation() end
end)

button(animPage, "Next", nil, 150, 165, 130, 40, function()
	currentAnimIndex = currentAnimIndex + 1
	if currentAnimIndex > #AnimList then currentAnimIndex = 1 end
	State.SelectedAnim = AnimList[currentAnimIndex]
	animLabel.Text = State.SelectedAnim
	if State.AnimChanger then ApplyAnimation() end
end, true)

local settingsPage = pages[5]
text(settingsPage, "Settings", 4, 4, 400, 24, 18, white, true)

button(settingsPage, "Destroy UI", "close", 0, 50, 200, 44, function()
	ClearESP()
	if ESPFolder then ESPFolder:Destroy() end
	gui:Destroy()
	alive = false
end)

button(settingsPage, "Rejoin Server", "refresh", 220, 50, 200, 44, function()
	TeleportService:Teleport(game.PlaceId, player)
end, true)

reopen = button(rootGui, "Forsaken", "sparkles", 0, 0, 140, 42, function()
	setOpen(true)
end, true)
reopen.AnchorPoint = Vector2.new(0.5, 1)
reopen.Position = UDim2.new(0.5, 0, 1, -18)
reopen.Visible = false

on(Run.RenderStepped, function(dt)
	if not alive then return end
	local d = math.min(dt, 0.1)
	local vp = rootGui.AbsoluteSize
	if vp.X < 1 or vp.Y < 1 then return end

	fit.Scale = math.max(0.1, math.min(1, (vp.X - 24) / 620, (vp.Y - 32) / 520))
	zoom.Scale = step(openSpring, d)

	if not visible and openSpring.x == openSpring.t then
		holder.Visible = false
		reopen.Visible = true
	end

	if holder.Visible then
		highlight.Position = pos(7, step(highlightSpring, d))
		if oldPage then
