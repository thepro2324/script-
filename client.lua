local P = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local VU = game:GetService("VirtualUser")
local LP = P.LocalPlayer

local old = game.CoreGui:FindFirstChild("ControlMenuUI")
if old then old:Destroy() end

local SG = Instance.new("ScreenGui")
SG.Name = "ControlMenuUI"
SG.ResetOnSpawn = false
SG.Parent = game.CoreGui

local F = Instance.new("Frame")
F.Size = UDim2.new(0, 390, 0, 560)
F.Position = UDim2.new(0.5, -195, 0.12, 0)
F.BackgroundColor3 = Color3.fromRGB(18, 19, 27)
F.BorderSizePixel = 0
F.Active = true
F.Draggable = true
F.Parent = SG

local fc = Instance.new("UICorner")
fc.CornerRadius = UDim.new(0, 12)
fc.Parent = F

local fs = Instance.new("UIStroke")
fs.Color = Color3.fromRGB(80, 160, 255)
fs.Thickness = 2
fs.Parent = F

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 28)
title.Position = UDim2.new(0, 10, 0, 6)
title.BackgroundTransparency = 1
title.Text = "CONTROL MENU PRO MAX"
title.TextColor3 = Color3.fromRGB(120, 190, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBlack
title.Parent = F

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 20)
status.Position = UDim2.new(0, 10, 0, 34)
status.BackgroundTransparency = 1
status.Text = "Sel: None | Orbit: OFF | Fly: OFF | Fling: OFF"
status.TextColor3 = Color3.fromRGB(190, 215, 240)
status.Font = Enum.Font.Code
status.TextSize = 11
status.Parent = F

-- מצבים וערכים
local headSitEnabled = false
local lockInsideEnabled = false
local flyEnabled = false
local freecamEnabled = false
local noclipEnabled = false
local infJumpEnabled = false
local bunnyHopEnabled = false
local wallClimbEnabled = false
local lowGravEnabled = false
local antiAfkEnabled = false
local spectateEnabled = false
local flingSelectedEnabled = false
local flingNearbyEnabled = false
local touchFlingEnabled = false
local orbitFlingEnabled = false
local spinTrollEnabled = false
local orbitTrollEnabled = false
local haloOrbitEnabled = false
local shakeTrollEnabled = false
local bounceTrollEnabled = false
local discoTrollEnabled = false
local ghostBodyEnabled = false
local upsideDownEnabled = false
local fovPulseEnabled = false

local selectedPlayer = nil
local savedWaypoint = nil

local walkSpeedVal = 16
local jumpPowerVal = 50
local flySpeedVal = 70
local flingRadius = 25
local spinSpeedVal = 60
local orbitSpeedVal = 25
local orbitRadiusVal = 4.5
local orbitHeightVal = 1.5
local defaultGravity = workspace.Gravity
local defaultFOV = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70

local function getHumanoid(c) return c and c:FindFirstChildOfClass("Humanoid") end
local function getRoot(c) return c and c:FindFirstChild("HumanoidRootPart") end

local function applyStats()
	local h = getHumanoid(LP.Character)
	if not h then return end
	h.WalkSpeed = walkSpeedVal
	if h.UseJumpPower then
		h.JumpPower = jumpPowerVal
	else
		h.JumpHeight = math.max(7.2, jumpPowerVal * 0.144)
	end
end

local function updateSpectate()
	local cam = workspace.CurrentCamera
	if freecamEnabled then return end
	if spectateEnabled and selectedPlayer and selectedPlayer.Parent == P and selectedPlayer.Character then
		local th = getHumanoid(selectedPlayer.Character)
		if th then
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = th
			return
		end
	end
	local myH = getHumanoid(LP.Character)
	if myH then
		cam.CameraType = Enum.CameraType.Custom
		cam.CameraSubject = myH
	end
end

local function updateStatus()
	local selName = (selectedPlayer and selectedPlayer.Parent == P) and selectedPlayer.Name or "None"
	local flingState = (flingNearbyEnabled or flingSelectedEnabled or touchFlingEnabled or orbitFlingEnabled) and "ON" or "OFF"
	local orbitState = (orbitTrollEnabled or haloOrbitEnabled) and "ON" or "OFF"
	status.Text = string.format(
		"Sel: %s | Orbit: %s | Fly: %s | Fling: %s",
		selName,
		orbitState,
		flyEnabled and "ON" or "OFF",
		flingState
	)
end

-- Anti-AFK
LP.Idled:Connect(function()
	if antiAfkEnabled then
		pcall(function()
			VU:CaptureController()
			VU:ClickButton2(Vector2.new())
		end)
	end
end)

-- סרגל קטגוריות
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -20, 0, 32)
tabBar.Position = UDim2.new(0, 10, 0, 58)
tabBar.BackgroundColor3 = Color3.fromRGB(14, 15, 22)
tabBar.BorderSizePixel = 0
tabBar.Parent = F
local tbc = Instance.new("UICorner")
tbc.CornerRadius = UDim.new(0, 8)
tbc.Parent = tabBar

local pages = {}
local pageLayouts = {}
local tabButtons = {}

local function createPage(name)
	local p = Instance.new("ScrollingFrame")
	p.Name = name .. "Page"
	p.Size = UDim2.new(1, -20, 1, -104)
	p.Position = UDim2.new(0, 10, 0, 96)
	p.BackgroundTransparency = 1
	p.BorderSizePixel = 0
	p.ScrollBarThickness = 4
	p.CanvasSize = UDim2.new(0, 0, 0, 0)
	p.Visible = false
	p.Parent = F

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 5)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = p

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		p.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
	end)

	pages[name] = p
	pageLayouts[name] = layout
	return p
end

local function selectTab(name)
	for k, p in pairs(pages) do
		p.Visible = (k == name)
	end
	for k, b in pairs(tabButtons) do
		b.BackgroundColor3 = (k == name) and Color3.fromRGB(55, 130, 225) or Color3.fromRGB(30, 33, 46)
	end
end

local tabNames = {"Player", "Target", "Fling", "Trolls"}
for i, name in ipairs(tabNames) do
	createPage(name)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1 / #tabNames, -4, 1, -4)
	btn.Position = UDim2.new((i - 1) / #tabNames, 2, 0, 2)
	btn.BackgroundColor3 = Color3.fromRGB(30, 33, 46)
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Text = name
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.Parent = tabBar
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = btn
	tabButtons[name] = btn
	btn.MouseButton1Click:Connect(function()
		selectTab(name)
	end)
end

-- כלי עזר לבניית UI מסודר עם גלילה
local orderCounter = 0
local function nextOrder()
	orderCounter += 1
	return orderCounter
end

local function mkBtn(parent, text, color, cb)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -6, 0, 30)
	b.LayoutOrder = nextOrder()
	b.BackgroundColor3 = color
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.Parent = parent
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = b
	b.MouseButton1Click:Connect(cb)
	return b
end

local function mkNumberInput(parent, labelText, defaultVal, minVal, maxVal, onChange)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 30)
	row.LayoutOrder = nextOrder()
	row.BackgroundColor3 = Color3.fromRGB(28, 30, 42)
	row.BorderSizePixel = 0
	row.Parent = parent
	local rc = Instance.new("UICorner")
	rc.CornerRadius = UDim.new(0, 8)
	rc.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.58, -8, 1, 0)
	lbl.Position = UDim2.new(0, 10, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(220, 230, 245)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = row

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.42, -10, 0, 24)
	box.Position = UDim2.new(0.58, 0, 0, 3)
	box.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
	box.TextColor3 = Color3.fromRGB(120, 210, 255)
	box.Text = tostring(defaultVal)
	box.PlaceholderText = tostring(defaultVal)
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.Code
	box.TextSize = 12
	box.Parent = row
	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0, 6)
	bc.Parent = box

	box.FocusLost:Connect(function()
		local num = tonumber(box.Text)
		if num then
			num = math.clamp(num, minVal, maxVal)
			box.Text = tostring(num)
			onChange(num)
		else
			box.Text = tostring(defaultVal)
		end
	end)

	return box
end

-- ==================== 1. PLAYER ====================
local playerPage = pages["Player"]

local flyBtn
flyBtn = mkBtn(playerPage, "Fly: OFF", Color3.fromRGB(60, 130, 210), function()
	flyEnabled = not flyEnabled
	flyBtn.Text = flyEnabled and "Fly: ON" or "Fly: OFF"
	local r = getRoot(LP.Character)
	if r then
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
	end
	updateStatus()
end)

local freecamCF = CFrame.new()
local freecamBtn
freecamBtn = mkBtn(playerPage, "Freecam (Body Stays): OFF", Color3.fromRGB(50, 120, 185), function()
	freecamEnabled = not freecamEnabled
	freecamBtn.Text = freecamEnabled and "Freecam (Body Stays): ON" or "Freecam (Body Stays): OFF"
	local cam = workspace.CurrentCamera
	if freecamEnabled then
		freecamCF = cam.CFrame
		cam.CameraType = Enum.CameraType.Scriptable
	else
		cam.CameraType = Enum.CameraType.Custom
		updateSpectate()
	end
end)

local noclipBtn
noclipBtn = mkBtn(playerPage, "Noclip: OFF", Color3.fromRGB(75, 115, 175), function()
	noclipEnabled = not noclipEnabled
	noclipBtn.Text = noclipEnabled and "Noclip: ON" or "Noclip: OFF"
end)

local infJumpBtn
infJumpBtn = mkBtn(playerPage, "Infinite Jump: OFF", Color3.fromRGB(95, 105, 185), function()
	infJumpEnabled = not infJumpEnabled
	infJumpBtn.Text = infJumpEnabled and "Infinite Jump: ON" or "Infinite Jump: OFF"
end)

local bhopBtn
bhopBtn = mkBtn(playerPage, "Bunny Hop (Auto Jump): OFF", Color3.fromRGB(80, 135, 165), function()
	bunnyHopEnabled = not bunnyHopEnabled
	bhopBtn.Text = bunnyHopEnabled and "Bunny Hop (Auto Jump): ON" or "Bunny Hop (Auto Jump): OFF"
end)

local climbBtn
climbBtn = mkBtn(playerPage, "Spider Wall Climb: OFF", Color3.fromRGB(70, 145, 145), function()
	wallClimbEnabled = not wallClimbEnabled
	climbBtn.Text = wallClimbEnabled and "Spider Wall Climb: ON" or "Spider Wall Climb: OFF"
end)

local gravBtn
gravBtn = mkBtn(playerPage, "Low Gravity (Moon): OFF", Color3.fromRGB(90, 95, 170), function()
	lowGravEnabled = not lowGravEnabled
	workspace.Gravity = lowGravEnabled and 45 or defaultGravity
	gravBtn.Text = lowGravEnabled and "Low Gravity (Moon): ON" or "Low Gravity (Moon): OFF"
end)

local afkBtn
afkBtn = mkBtn(playerPage, "Anti-AFK: OFF", Color3.fromRGB(65, 145, 125), function()
	antiAfkEnabled = not antiAfkEnabled
	afkBtn.Text = antiAfkEnabled and "Anti-AFK: ON" or "Anti-AFK: OFF"
end)

mkBtn(playerPage, "Save Current Position", Color3.fromRGB(55, 125, 95), function()
	local r = getRoot(LP.Character)
	if r then
		savedWaypoint = r.CFrame
	end
end)

mkBtn(playerPage, "TP to Saved Position", Color3.fromRGB(45, 145, 110), function()
	local r = getRoot(LP.Character)
	if r and savedWaypoint then
		r.CFrame = savedWaypoint
		r.AssemblyLinearVelocity = Vector3.zero
	end
end)

mkBtn(playerPage, "Stop Velocity / Safe Drop", Color3.fromRGB(130, 85, 65), function()
	local r = getRoot(LP.Character)
	if r then
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
	end
end)

mkNumberInput(playerPage, "Fly / Freecam Speed:", flySpeedVal, 5, 500, function(v)
	flySpeedVal = v
end)

mkNumberInput(playerPage, "Walk Speed:", walkSpeedVal, 0, 500, function(v)
	walkSpeedVal = v
	applyStats()
end)

mkNumberInput(playerPage, "Jump Power:", jumpPowerVal, 0, 500, function(v)
	jumpPowerVal = v
	applyStats()
end)

UIS.JumpRequest:Connect(function()
	if infJumpEnabled then
		local h = getHumanoid(LP.Character)
		if h and h.Health > 0 then
			h:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

-- ==================== 2. TARGET ====================
local targetPage = pages["Target"]

local selectedLbl = Instance.new("TextLabel")
selectedLbl.Size = UDim2.new(1, -6, 0, 24)
selectedLbl.LayoutOrder = nextOrder()
selectedLbl.BackgroundColor3 = Color3.fromRGB(28, 32, 46)
selectedLbl.TextColor3 = Color3.fromRGB(130, 210, 255)
selectedLbl.Text = "Selected Player: None"
selectedLbl.Font = Enum.Font.GothamBold
selectedLbl.TextSize = 11
selectedLbl.Parent = targetPage
local slc = Instance.new("UICorner")
slc.CornerRadius = UDim.new(0, 6)
slc.Parent = selectedLbl

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -6, 0, 28)
searchBox.LayoutOrder = nextOrder()
searchBox.BackgroundColor3 = Color3.fromRGB(32, 34, 46)
searchBox.TextColor3 = Color3.new(1, 1, 1)
searchBox.PlaceholderText = "Search player (e.g. G)..."
searchBox.PlaceholderColor3 = Color3.fromRGB(150, 160, 180)
searchBox.Text = ""
searchBox.ClearTextOnFocus = false
searchBox.Font = Enum.Font.GothamBold
searchBox.TextSize = 11
searchBox.Parent = targetPage
local sbc = Instance.new("UICorner")
sbc.CornerRadius = UDim.new(0, 6)
sbc.Parent = searchBox

local resultsFrame = Instance.new("ScrollingFrame")
resultsFrame.Size = UDim2.new(1, -6, 0, 115)
resultsFrame.LayoutOrder = nextOrder()
resultsFrame.BackgroundColor3 = Color3.fromRGB(14, 15, 22)
resultsFrame.BorderSizePixel = 0
resultsFrame.ScrollBarThickness = 4
resultsFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
resultsFrame.Parent = targetPage
local rfc = Instance.new("UICorner")
rfc.CornerRadius = UDim.new(0, 6)
rfc.Parent = resultsFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 3)
listLayout.Parent = resultsFrame

-- שיגור לתוך הדמות של השחקן הנבחר (חד פעמי)
mkBtn(targetPage, "TP Inside Character", Color3.fromRGB(65, 130, 235), function()
	if not selectedPlayer or selectedPlayer.Parent ~= P then return end
	local r = getRoot(LP.Character)
	local tr = getRoot(selectedPlayer.Character)
	if r and tr then
		for _, part in ipairs(LP.Character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
		r.CFrame = tr.CFrame
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
	end
end)

-- נעילה רציפה בתוך הדמות של השחקן הנבחר
local lockInsideBtn
lockInsideBtn = mkBtn(targetPage, "Lock Inside Character: OFF", Color3.fromRGB(50, 115, 215), function()
	lockInsideEnabled = not lockInsideEnabled
	lockInsideBtn.Text = lockInsideEnabled and "Lock Inside Character: ON" or "Lock Inside Character: OFF"
end)

mkBtn(targetPage, "TP Behind Selected", Color3.fromRGB(55, 140, 120), function()
	if not selectedPlayer or selectedPlayer.Parent ~= P then return end
	local r = getRoot(LP.Character)
	local tr = getRoot(selectedPlayer.Character)
	if r and tr then
		r.CFrame = tr.CFrame * CFrame.new(0, 0, 3.2)
		r.AssemblyLinearVelocity = Vector3.zero
	end
end)

mkBtn(targetPage, "TP Above Selected", Color3.fromRGB(55, 130, 150), function()
	if not selectedPlayer or selectedPlayer.Parent ~= P then return end
	local r = getRoot(LP.Character)
	local tr = getRoot(selectedPlayer.Character)
	if r and tr then
		r.CFrame = tr.CFrame * CFrame.new(0, 5.5, 0)
		r.AssemblyLinearVelocity = Vector3.zero
	end
end)

mkBtn(targetPage, "TP In Front (Face to Face)", Color3.fromRGB(70, 120, 165), function()
	if not selectedPlayer or selectedPlayer.Parent ~= P then return end
	local r = getRoot(LP.Character)
	local tr = getRoot(selectedPlayer.Character)
	if r and tr then
		local frontPos = (tr.CFrame * CFrame.new(0, 0, -3.5)).Position
		r.CFrame = CFrame.lookAt(frontPos, tr.Position)
		r.AssemblyLinearVelocity = Vector3.zero
	end
end)

local sitBtn
sitBtn = mkBtn(targetPage, "Head Sit on Selected: OFF", Color3.fromRGB(45, 110, 200), function()
	headSitEnabled = not headSitEnabled
	sitBtn.Text = headSitEnabled and "Head Sit on Selected: ON" or "Head Sit on Selected: OFF"
	updateStatus()
end)

local specBtn
specBtn = mkBtn(targetPage, "Spectate Selected: OFF", Color3.fromRGB(70, 115, 175), function()
	spectateEnabled = not spectateEnabled
	specBtn.Text = spectateEnabled and "Spectate Selected: ON" or "Spectate Selected: OFF"
	updateSpectate()
end)

local function refreshSearchList()
	for _, child in ipairs(resultsFrame:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	local query = string.lower(searchBox.Text)
	local count = 0

	for _, p in ipairs(P:GetPlayers()) do
		if p ~= LP then
			local nLower = string.lower(p.Name)
			local dLower = string.lower(p.DisplayName)
			if query == "" or string.find(nLower, query, 1, true) or string.find(dLower, query, 1, true) then
				count += 1
				local itemBtn = Instance.new("TextButton")
				itemBtn.Size = UDim2.new(1, -6, 0, 24)
				itemBtn.BackgroundColor3 = (selectedPlayer == p)
					and Color3.fromRGB(50, 130, 220)
					or Color3.fromRGB(36, 40, 56)
				itemBtn.TextColor3 = Color3.new(1, 1, 1)
				itemBtn.Font = Enum.Font.GothamBold
				itemBtn.TextSize = 11
				itemBtn.TextXAlignment = Enum.TextXAlignment.Left
				itemBtn.Text = "  " .. p.Name .. (p.DisplayName ~= p.Name and (" (" .. p.DisplayName .. ")") or "")
				itemBtn.Parent = resultsFrame

				local ic = Instance.new("UICorner")
				ic.CornerRadius = UDim.new(0, 5)
				ic.Parent = itemBtn

				itemBtn.MouseButton1Click:Connect(function()
					selectedPlayer = p
					selectedLbl.Text = "Selected Player: " .. p.Name
					updateSpectate()
					updateStatus()
					refreshSearchList()
				end)
			end
		end
	end

	resultsFrame.CanvasSize = UDim2.new(0, 0, 0, count * 27)
end

searchBox:GetPropertyChangedSignal("Text"):Connect(refreshSearchList)
P.PlayerAdded:Connect(refreshSearchList)
P.PlayerRemoving:Connect(function(plr)
	if selectedPlayer == plr then
		selectedPlayer = nil
		selectedLbl.Text = "Selected Player: None"
		updateSpectate()
		updateStatus()
	end
	refreshSearchList()
end)
refreshSearchList()

-- ==================== 3. FLING ====================
local flingPage = pages["Fling"]

local savedPosBeforeFling = nil

local function stopFlingCleanup()
	local r = getRoot(LP.Character)
	local h = getHumanoid(LP.Character)
	if r then
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
		if savedPosBeforeFling then
			r.CFrame = savedPosBeforeFling
			savedPosBeforeFling = nil
		end
	end
	if h then
		h.PlatformStand = false
	end
end

local flingSelBtn
flingSelBtn = mkBtn(flingPage, "Collision Fling Selected: OFF", Color3.fromRGB(190, 55, 85), function()
	flingSelectedEnabled = not flingSelectedEnabled
	if flingSelectedEnabled then
		flingNearbyEnabled = false
		local r = getRoot(LP.Character)
		if r then savedPosBeforeFling = r.CFrame end
	else
		stopFlingCleanup()
	end
	flingSelBtn.Text = flingSelectedEnabled and "Collision Fling Selected: ON" or "Collision Fling Selected: OFF"
	updateStatus()
end)

local flingNearBtn
flingNearBtn = mkBtn(flingPage, "Collision Fling Nearby: OFF", Color3.fromRGB(195, 65, 55), function()
	flingNearbyEnabled = not flingNearbyEnabled
	if flingNearbyEnabled then
		flingSelectedEnabled = false
		local r = getRoot(LP.Character)
		if r then savedPosBeforeFling = r.CFrame end
	else
		stopFlingCleanup()
	end
	flingNearBtn.Text = flingNearbyEnabled and "Collision Fling Nearby: ON" or "Collision Fling Nearby: OFF"
	updateStatus()
end)

local orbitFlingBtn
orbitFlingBtn = mkBtn(flingPage, "Orbit Fling Selected: OFF", Color3.fromRGB(180, 60, 110), function()
	orbitFlingEnabled = not orbitFlingEnabled
	orbitFlingBtn.Text = orbitFlingEnabled and "Orbit Fling Selected: ON" or "Orbit Fling Selected: OFF"
	updateStatus()
end)

local touchFlingBtn
touchFlingBtn = mkBtn(flingPage, "Touch Fling (Anti-Touch): OFF", Color3.fromRGB(165, 55, 95), function()
	touchFlingEnabled = not touchFlingEnabled
	touchFlingBtn.Text = touchFlingEnabled and "Touch Fling (Anti-Touch): ON" or "Touch Fling (Anti-Touch): OFF"
	updateStatus()
end)

mkNumberInput(flingPage, "Nearby Radius:", flingRadius, 5, 250, function(v)
	flingRadius = v
end)

-- ==================== 4. TROLLS ====================
local trollsPage = pages["Trolls"]

local function triggerJumpscare()
	local oldJS = SG:FindFirstChild("JumpscareOverlay")
	if oldJS then oldJS:Destroy() end

	local overlay = Instance.new("Frame")
	overlay.Name = "JumpscareOverlay"
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.ZIndex = 100
	overlay.Parent = SG

	local img = Instance.new("ImageLabel")
	img.Size = UDim2.new(1, 0, 1, 0)
	img.BackgroundTransparency = 1
	img.Image = "rbxassetid://152509638"
	img.ScaleType = Enum.ScaleType.Stretch
	img.ZIndex = 101
	img.Parent = overlay

	local snd = Instance.new("Sound")
	snd.SoundId = "rbxassetid://9125402735"
	snd.Volume = 4
	snd.Parent = overlay
	pcall(function() snd:Play() end)

	local cam = workspace.CurrentCamera
	local origCF = cam.CFrame
	local startT = tick()
	local shakeCon
	shakeCon = RS.RenderStepped:Connect(function()
		local elapsed = tick() - startT
		if elapsed >= 1.4 or not overlay.Parent then
			shakeCon:Disconnect()
			if overlay.Parent then overlay:Destroy() end
			return
		end
		img.Visible = (math.floor(elapsed * 24) % 2 == 0)
		overlay.BackgroundColor3 = (math.floor(elapsed * 20) % 2 == 0)
			and Color3.fromRGB(160, 0, 0)
			or Color3.new(0, 0, 0)
		cam.CFrame = origCF * CFrame.Angles(
			math.rad(math.random(-8, 8)),
			math.rad(math.random(-8, 8)),
			math.rad(math.random(-8, 8))
		)
	end)
end

local orbitBtn
orbitBtn = mkBtn(trollsPage, "Orbit Selected Player: OFF", Color3.fromRGB(55, 135, 175), function()
	orbitTrollEnabled = not orbitTrollEnabled
	if orbitTrollEnabled then haloOrbitEnabled = false end
	orbitBtn.Text = orbitTrollEnabled and "Orbit Selected Player: ON" or "Orbit Selected Player: OFF"
	updateStatus()
end)

local haloBtn
haloBtn = mkBtn(trollsPage, "Halo Orbit (Above Head): OFF", Color3.fromRGB(50, 155, 185), function()
	haloOrbitEnabled = not haloOrbitEnabled
	if haloOrbitEnabled then orbitTrollEnabled = false end
	haloBtn.Text = haloOrbitEnabled and "Halo Orbit (Above Head): ON" or "Halo Orbit (Above Head): OFF"
	updateStatus()
end)

mkBtn(trollsPage, "Trigger Jumpscare", Color3.fromRGB(175, 35, 35), function()
	triggerJumpscare()
end)

local spinBtn
spinBtn = mkBtn(trollsPage, "Crazy Spin Troll: OFF", Color3.fromRGB(125, 70, 190), function()
	spinTrollEnabled = not spinTrollEnabled
	spinBtn.Text = spinTrollEnabled and "Crazy Spin Troll: ON" or "Crazy Spin Troll: OFF"
end)

local upsideBtn
upsideBtn = mkBtn(trollsPage, "Upside Down Character: OFF", Color3.fromRGB(145, 65, 145), function()
	upsideDownEnabled = not upsideDownEnabled
	upsideBtn.Text = upsideDownEnabled and "Upside Down Character: ON" or "Upside Down Character: OFF"
end)

local shakeBtn
shakeBtn = mkBtn(trollsPage, "Shake Troll: OFF", Color3.fromRGB(155, 95, 45), function()
	shakeTrollEnabled = not shakeTrollEnabled
	shakeBtn.Text = shakeTrollEnabled and "Shake Troll: ON" or "Shake Troll: OFF"
end)

local bounceBtn
bounceBtn = mkBtn(trollsPage, "Bounce Troll: OFF", Color3.fromRGB(65, 155, 115), function()
	bounceTrollEnabled = not bounceTrollEnabled
	bounceBtn.Text = bounceTrollEnabled and "Bounce Troll: ON" or "Bounce Troll: OFF"
end)

local discoBtn
discoBtn = mkBtn(trollsPage, "Disco Flash Body: OFF", Color3.fromRGB(160, 65, 155), function()
	discoTrollEnabled = not discoTrollEnabled
	discoBtn.Text = discoTrollEnabled and "Disco Flash Body: ON" or "Disco Flash Body: OFF"
end)

local ghostBtn
ghostBtn = mkBtn(trollsPage, "Local Ghost Body: OFF", Color3.fromRGB(85, 100, 140), function()
	ghostBodyEnabled = not ghostBodyEnabled
	ghostBtn.Text = ghostBodyEnabled and "Local Ghost Body: ON" or "Local Ghost Body: OFF"
	local c = LP.Character
	if c then
		for _, part in ipairs(c:GetDescendants()) do
			if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
				part.LocalTransparencyModifier = ghostBodyEnabled and 0.75 or 0
			end
		end
	end
end)

local fovBtn
fovBtn = mkBtn(trollsPage, "Camera FOV Pulse: OFF", Color3.fromRGB(95, 115, 175), function()
	fovPulseEnabled = not fovPulseEnabled
	fovBtn.Text = fovPulseEnabled and "Camera FOV Pulse: ON" or "Camera FOV Pulse: OFF"
	if not fovPulseEnabled and workspace.CurrentCamera then
		workspace.CurrentCamera.FieldOfView = defaultFOV
	end
end)

-- בועת טקסט מקומית על הראש של היעד
local bubbleInput = Instance.new("TextBox")
bubbleInput.Size = UDim2.new(1, -6, 0, 28)
bubbleInput.LayoutOrder = nextOrder()
bubbleInput.BackgroundColor3 = Color3.fromRGB(32, 34, 46)
bubbleInput.TextColor3 = Color3.new(1, 1, 1)
bubbleInput.PlaceholderText = "Local bubble text above target..."
bubbleInput.PlaceholderColor3 = Color3.fromRGB(150, 160, 180)
bubbleInput.Text = ""
bubbleInput.ClearTextOnFocus = false
bubbleInput.Font = Enum.Font.GothamBold
bubbleInput.TextSize = 11
bubbleInput.Parent = trollsPage
local bic = Instance.new("UICorner")
bic.CornerRadius = UDim.new(0, 6)
bic.Parent = bubbleInput

mkBtn(trollsPage, "Show Local Bubble Above Target", Color3.fromRGB(50, 130, 200), function()
	if not selectedPlayer or not selectedPlayer.Character then return end
	local head = selectedPlayer.Character:FindFirstChild("Head") or getRoot(selectedPlayer.Character)
	local txt = bubbleInput.Text
	if not head or txt == "" then return end

	local oldB = head:FindFirstChild("LocalTargetBubble")
	if oldB then oldB:Destroy() end

	local bb = Instance.new("BillboardGui")
	bb.Name = "LocalTargetBubble"
	bb.Adornee = head
	bb.Size = UDim2.new(0, 220, 0, 44)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	bb.Parent = head

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
	lbl.BackgroundTransparency = 0.2
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.TextScaled = true
	lbl.Font = Enum.Font.GothamBold
	lbl.Text = txt
	lbl.Parent = bb

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = lbl

	task.delay(4.5, function()
		if bb and bb.Parent then bb:Destroy() end
	end)
end)

mkNumberInput(trollsPage, "Orbit Speed (1-10000):", orbitSpeedVal, 1, 10000, function(v)
	orbitSpeedVal = v
end)

mkNumberInput(trollsPage, "Orbit Radius:", orbitRadiusVal, 1, 50, function(v)
	orbitRadiusVal = v
end)

mkNumberInput(trollsPage, "Orbit Height:", orbitHeightVal, -10, 25, function(v)
	orbitHeightVal = v
end)

mkNumberInput(trollsPage, "Spin Speed:", spinSpeedVal, 1, 500, function(v)
	spinSpeedVal = v
end)

-- ==================== לולאה ראשית ====================
local nearbyIndex = 1
local orbitAngle = 0
local selfSpinAngle = 0

RS.Heartbeat:Connect(function(dt)
	local cam = workspace.CurrentCamera
	if fovPulseEnabled and cam then
		cam.FieldOfView = defaultFOV + math.sin(tick() * 8) * 18
	end

	-- מצלמה חופשית (Freecam) בזמן שהדמות נשארת במקום
	if freecamEnabled and cam then
		local move = Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.E) or UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
		if UIS:IsKeyDown(Enum.KeyCode.Q) or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
		if move.Magnitude > 0 then
			freecamCF = freecamCF + (move.Unit * flySpeedVal * dt)
		end
		cam.CFrame = freecamCF
	end

	local c = LP.Character
	local r = getRoot(c)
	local h = getHumanoid(c)
	if not c or not r or not h or h.Health <= 0 then return end

	applyStats()

	if bunnyHopEnabled and h.MoveDirection.Magnitude > 0 and h.FloorMaterial ~= Enum.Material.Air then
		h:ChangeState(Enum.HumanoidStateType.Jumping)
	end

	if wallClimbEnabled and h.MoveDirection.Magnitude > 0 then
		local rayParams = RaycastParams.new()
		rayParams.FilterDescendantsInstances = {c}
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		local hit = workspace:Raycast(r.Position, r.CFrame.LookVector * 2.2, rayParams)
		if hit then
			r.AssemblyLinearVelocity = Vector3.new(r.AssemblyLinearVelocity.X, math.max(28, walkSpeedVal * 0.9), r.AssemblyLinearVelocity.Z)
		end
	end

	if discoTrollEnabled then
		local col = Color3.fromHSV((tick() * 1.5) % 1, 0.9, 1)
		for _, part in ipairs(c:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Color = col
			end
		end
	end

	if noclipEnabled or lockInsideEnabled then
		for _, part in ipairs(c:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end

	-- נעילה בתוך הדמות של השחקן הנבחר
	if lockInsideEnabled and selectedPlayer and selectedPlayer.Parent == P then
		local tr = getRoot(selectedPlayer.Character)
		if tr then
			r.CFrame = tr.CFrame
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			return
		end
	end

	-- Orbit או Halo Orbit סביב שחקן נבחר עם מהירות עד 10,000
	if (orbitTrollEnabled or haloOrbitEnabled) and selectedPlayer and selectedPlayer.Parent == P then
		local tc = selectedPlayer.Character
		local tr = getRoot(tc)
		local head = tc and tc:FindFirstChild("Head")
		if tr then
			orbitAngle = (orbitAngle + orbitSpeedVal * dt * 0.35) % (math.pi * 20000)
			selfSpinAngle = (selfSpinAngle + orbitSpeedVal * dt * 0.8) % (math.pi * 20000)
			local basePos = (haloOrbitEnabled and head) and (head.Position + Vector3.new(0, 2.5, 0)) or tr.Position
			local rad = haloOrbitEnabled and math.min(orbitRadiusVal, 3) or orbitRadiusVal
			local hOff = haloOrbitEnabled and 0 or orbitHeightVal
			local offset = Vector3.new(
				math.cos(orbitAngle) * rad,
				hOff,
				math.sin(orbitAngle) * rad
			)
			r.CFrame = CFrame.new(basePos + offset) * CFrame.Angles(0, selfSpinAngle, 0)
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			return
		end
	end

	-- Orbit Fling
	if orbitFlingEnabled and selectedPlayer and selectedPlayer.Parent == P then
		local tr = getRoot(selectedPlayer.Character)
		if tr then
			for _, part in ipairs(c:GetDescendants()) do
				if part:IsA("BasePart") then part.CanCollide = true end
			end
			orbitAngle = (orbitAngle + 35 * dt) % (math.pi * 200)
			local offset = Vector3.new(math.cos(orbitAngle) * 2.2, 0, math.sin(orbitAngle) * 2.2)
			r.CFrame = CFrame.new(tr.Position + offset)
			r.AssemblyLinearVelocity = Vector3.new(0, 140, 0)
			r.AssemblyAngularVelocity = Vector3.new(9999, 9999, 9999)
			return
		end
	end

	-- Collision Fling
	if flingSelectedEnabled or flingNearbyEnabled then
		local targetRoot = nil
		if flingSelectedEnabled and selectedPlayer and selectedPlayer.Parent == P then
			targetRoot = getRoot(selectedPlayer.Character)
		elseif flingNearbyEnabled then
			local candidates = {}
			for _, p in ipairs(P:GetPlayers()) do
				if p ~= LP and p.Character then
					local tr = getRoot(p.Character)
					local th = getHumanoid(p.Character)
					if tr and th and th.Health > 0 then
						local baseRef = savedPosBeforeFling and savedPosBeforeFling.Position or r.Position
						if (tr.Position - baseRef).Magnitude <= flingRadius then
							table.insert(candidates, tr)
						end
					end
				end
			end
			if #candidates > 0 then
				nearbyIndex = ((nearbyIndex - 1) % #candidates) + 1
				targetRoot = candidates[nearbyIndex]
				if math.floor(tick() * 8) % 2 == 0 then
					nearbyIndex += 1
				end
			end
		end

		if targetRoot then
			for _, part in ipairs(c:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = true
				end
			end
			local jitter = Vector3.new(
				math.sin(tick() * 60) * 1.2,
				0,
				math.cos(tick() * 60) * 1.2
			)
			r.CFrame = CFrame.new(targetRoot.Position + jitter)
			r.AssemblyLinearVelocity = Vector3.new(0, 150, 0)
			r.AssemblyAngularVelocity = Vector3.new(9999, 9999, 9999)
		end
		return
	end

	-- Touch Fling פסיבי
	if touchFlingEnabled then
		r.AssemblyAngularVelocity = Vector3.new(0, 9999, 0)
	end

	-- היפוך דמות על הראש
	if upsideDownEnabled then
		local pos = r.Position
		local _, yaw, _ = r.CFrame:ToEulerAnglesYXZ()
		r.CFrame = CFrame.new(pos) * CFrame.Angles(math.pi, yaw, 0)
	end

	-- סיבוב מהיר (Spin Troll)
	if spinTrollEnabled then
		r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(spinSpeedVal * dt * 60), 0)
	end

	-- רעידת דמות (Shake Troll)
	if shakeTrollEnabled then
		local shakeOffset = Vector3.new(
			math.random(-2, 2) * 0.4,
			math.random(-1, 1) * 0.3,
			math.random(-2, 2) * 0.4
		)
		r.CFrame = r.CFrame + shakeOffset
	end

	-- קפיצות מהירות (Bounce Troll)
	if bounceTrollEnabled and h.FloorMaterial ~= Enum.Material.Air then
		r.AssemblyLinearVelocity = Vector3.new(r.AssemblyLinearVelocity.X, 75, r.AssemblyLinearVelocity.Z)
	end

	-- ישיבה על הראש
	if headSitEnabled and selectedPlayer and selectedPlayer.Parent == P then
		local tc = selectedPlayer.Character
		local tr = getRoot(tc)
		local head = tc and tc:FindFirstChild("Head")
		if tr then
			local basePos = head and head.Position or (tr.Position + Vector3.new(0, 2.5, 0))
			local sitPos = basePos + Vector3.new(0, 2.2, 0)
			r.CFrame = CFrame.lookAt(sitPos, sitPos + tr.CFrame.LookVector)
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			h.Sit = true
		end
	end

	-- תעופה חופשית
	if flyEnabled and not headSitEnabled then
		local moveVec = Vector3.zero
		if UIS:IsKeyDown(Enum.KeyCode.W) then moveVec += cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.S) then moveVec -= cam.CFrame.LookVector end
		if UIS:IsKeyDown(Enum.KeyCode.D) then moveVec += cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.A) then moveVec -= cam.CFrame.RightVector end
		if UIS:IsKeyDown(Enum.KeyCode.Space) then moveVec += Vector3.new(0, 1, 0) end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then moveVec -= Vector3.new(0, 1, 0) end

		if moveVec.Magnitude > 0 then
			r.CFrame = r.CFrame + (moveVec.Unit * flySpeedVal * dt)
		end
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
	end
end)

LP.CharacterAdded:Connect(function()
	task.wait(0.3)
	applyStats()
	updateSpectate()
end)

selectTab("Target")
