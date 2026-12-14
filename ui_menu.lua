local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("LuxuryScrollingMenu")
if oldGui then
	oldGui:Destroy()
end

-- מילון שפות לתפריט
local translations = {
	EN = {
		menuTitle = "MENU",
		cats = {
			MAIN = "MAIN",
			VISUALS = "VISUALS",
			MOVEMENT = "MOVEMENT",
			MISC = "MISC",
			LANGUAGES = "LANGUAGES",
		},
		on = "ON",
		off = "OFF",
		statusLabel = "Active Language: English",
		opts = {
			SPEED_BOOST = "Speed Boost (36)",
			SUPER_JUMP = "Super Jump (95)",
			LOW_GRAVITY_FEEL = "Float / Light Step",
			HIGH_FOV = "Wide FOV (95)",
			CHARACTER_GLOW = "Character Glow Aura",
			BRIGHT_NIGHT = "Night Vision Lighting",
			SMOOTH_CAMERA = "Camera Reset Helper",
			HUD_STATUS = "Client Status Badge",
		},
	},
	HE = {
		menuTitle = "תפריט",
		cats = {
			MAIN = "ראשי",
			VISUALS = "נראות",
			MOVEMENT = "תנועה",
			MISC = "שונות",
			LANGUAGES = "שפות",
		},
		on = "פעיל",
		off = "כבוי",
		statusLabel = "שפה פעילה: עברית",
		opts = {
			SPEED_BOOST = "הגברת מהירות (36)",
			SUPER_JUMP = "קפיצה גבוהה (95)",
			LOW_GRAVITY_FEEL = "צעד קל / ריחוף",
			HIGH_FOV = "שדה ראייה רחב (95)",
			CHARACTER_GLOW = "הילה סביב הדמות",
			BRIGHT_NIGHT = "תאורת ראיית לילה",
			SMOOTH_CAMERA = "איפוס מצלמה",
			HUD_STATUS = "תג סטטוס בלקוח",
		},
	},
	ES = {
		menuTitle = "MENÚ",
		cats = {
			MAIN = "PRINCIPAL",
			VISUALS = "VISUALES",
			MOVEMENT = "MOVIMIENTO",
			MISC = "VARIOS",
			LANGUAGES = "IDIOMAS",
		},
		on = "ACTIVO",
		off = "INACTIVO",
		statusLabel = "Idioma activo: Español",
		opts = {
			SPEED_BOOST = "Velocidad Extra (36)",
			SUPER_JUMP = "Salto Alto (95)",
			LOW_GRAVITY_FEEL = "Paso Ligero",
			HIGH_FOV = "Campo de Visión (95)",
			CHARACTER_GLOW = "Aura Brillante",
			BRIGHT_NIGHT = "Visión Nocturna",
			SMOOTH_CAMERA = "Reiniciar Cámara",
			HUD_STATUS = "Insignia de Estado",
		},
	},
}

local currentLang = "EN"
local localizedButtons = {} -- { {btn = TextButton, key = string, getState = function} }
local tabButtonsMap = {} -- { [catId] = TextButton }
local sectionHeadersMap = {} -- { [catId] = TextLabel }
local langStatusLabel = nil
local titleLabel = nil

local function getHumanoid()
	local char = player.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

-- ניהול מצבי הגדרות בלקוח
local featureStates = {
	SPEED_BOOST = false,
	SUPER_JUMP = false,
	LOW_GRAVITY_FEEL = false,
	HIGH_FOV = false,
	CHARACTER_GLOW = false,
	BRIGHT_NIGHT = false,
	SMOOTH_CAMERA = false,
	HUD_STATUS = false,
}

local savedLighting = {
	Brightness = Lighting.Brightness,
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	ClockTime = Lighting.ClockTime,
}

local statusBadge = Instance.new("TextLabel")
statusBadge.Name = "ClientStatusBadge"
statusBadge.Size = UDim2.new(0, 190, 0, 32)
statusBadge.Position = UDim2.new(1, -206, 0, 16)
statusBadge.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
statusBadge.BorderSizePixel = 0
statusBadge.Text = "SP CLIENT // ACTIVE"
statusBadge.TextColor3 = Color3.fromRGB(235, 240, 255)
statusBadge.Font = Enum.Font.GothamBold
statusBadge.TextSize = 12
statusBadge.Visible = false
statusBadge.ZIndex = 20

local function applyFeature(key, enabled)
	featureStates[key] = enabled
	local hum = getHumanoid()
	local camera = workspace.CurrentCamera

	if key == "SPEED_BOOST" and hum then
		hum.WalkSpeed = enabled and 36 or 16
	elseif key == "SUPER_JUMP" and hum then
		hum.UseJumpPower = true
		hum.JumpPower = enabled and 95 or 50
	elseif key == "LOW_GRAVITY_FEEL" and hum then
		hum.WalkSpeed = enabled and 24 or (featureStates.SPEED_BOOST and 36 or 16)
		hum.JumpPower = enabled and 72 or (featureStates.SUPER_JUMP and 95 or 50)
	elseif key == "HIGH_FOV" and camera then
		camera.FieldOfView = enabled and 95 or 70
	elseif key == "CHARACTER_GLOW" and player.Character then
		local existing = player.Character:FindFirstChild("SPAuraHighlight")
		if enabled and not existing then
			local hl = Instance.new("Highlight")
			hl.Name = "SPAuraHighlight"
			hl.FillColor = Color3.fromRGB(210, 220, 255)
			hl.OutlineColor = Color3.fromRGB(255, 255, 255)
			hl.FillTransparency = 0.65
			hl.OutlineTransparency = 0.1
			hl.Parent = player.Character
		elseif not enabled and existing then
			existing:Destroy()
		end
	elseif key == "BRIGHT_NIGHT" then
		if enabled then
			Lighting.Brightness = 3
			Lighting.Ambient = Color3.fromRGB(180, 185, 205)
			Lighting.OutdoorAmbient = Color3.fromRGB(180, 185, 205)
			Lighting.ClockTime = 14
		else
			Lighting.Brightness = savedLighting.Brightness
			Lighting.Ambient = savedLighting.Ambient
			Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
			Lighting.ClockTime = savedLighting.ClockTime
		end
	elseif key == "SMOOTH_CAMERA" and camera then
		camera.CameraType = Enum.CameraType.Custom
		if hum then
			camera.CameraSubject = hum
		end
		camera.FieldOfView = featureStates.HIGH_FOV and 95 or 70
	elseif key == "HUD_STATUS" then
		statusBadge.Visible = enabled
	end
end

-- שמירה מחדש על הגדרות הדמות לאחר Respawn
player.CharacterAdded:Connect(function(char)
	local hum = char:WaitForChild("Humanoid", 5)
	task.wait(0.2)
	if hum then
		if featureStates.SPEED_BOOST then
			hum.WalkSpeed = 36
		end
		if featureStates.SUPER_JUMP then
			hum.UseJumpPower = true
			hum.JumpPower = 95
		end
		if featureStates.LOW_GRAVITY_FEEL then
			hum.JumpPower = math.max(hum.JumpPower, 72)
		end
	end
	if featureStates.CHARACTER_GLOW then
		applyFeature("CHARACTER_GLOW", true)
	end
end)

local function refreshLanguage()
	local dict = translations[currentLang] or translations.EN
	if titleLabel then
		titleLabel.Text = dict.menuTitle
	end
	for catId, tabBtn in pairs(tabButtonsMap) do
		tabBtn.Text = "    " .. (dict.cats[catId] or catId)
	end
	for catId, headerLbl in pairs(sectionHeadersMap) do
		headerLbl.Text = (dict.cats[catId] or catId) .. " // CONTROLS"
	end
	for _, item in ipairs(localizedButtons) do
		local isOn = item.getState()
		local label = dict.opts[item.key] or item.key
		local stateText = isOn and dict.on or dict.off
		item.btn.Text = "   " .. label .. "  [" .. stateText .. "]"
	end
	if langStatusLabel then
		langStatusLabel.Text = dict.statusLabel
	end
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LuxuryScrollingMenu"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

Instance.new("UICorner", statusBadge).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", statusBadge).Color = Color3.fromRGB(160, 168, 190)
statusBadge.Parent = screenGui

-- מסגרת ראשית
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 580, 0, 360)
mainFrame.Position = UDim2.new(0.5, -290, 0.5, -180)
mainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Visible = true
mainFrame.Parent = screenGui

Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 12)

local mainGradient = Instance.new("UIGradient")
mainGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 28)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
})
mainGradient.Rotation = 135
mainGradient.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Thickness = 1.4
mainStroke.Color = Color3.fromRGB(185, 190, 210)
mainStroke.Parent = mainFrame

-- כותרת עליונה
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 46)
topBar.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 12)

titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -110, 1, 0)
titleLabel.Position = UDim2.new(0, 18, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "MENU"
titleLabel.TextColor3 = Color3.fromRGB(245, 246, 250)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

-- כפתור SP (מזעור / סגירה חלקית)
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Name = "MinimizeButton"
minimizeBtn.Size = UDim2.new(0, 30, 0, 28)
minimizeBtn.Position = UDim2.new(1, -76, 0.5, -14)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 30)
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = Color3.fromRGB(220, 224, 240)
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 14
minimizeBtn.Parent = topBar
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 6)

-- כפתור סגירה (X)
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseButton"
closeBtn.Size = UDim2.new(0, 30, 0, 28)
closeBtn.Position = UDim2.new(1, -40, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(32, 14, 18)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(245, 110, 110)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- קו הפרדה
local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.new(0, 12, 0, 46)
divider.BackgroundColor3 = Color3.fromRGB(50, 52, 65)
divider.BorderSizePixel = 0
divider.Parent = mainFrame

-- סרגל קטגוריות בצד שמאל
local sideBar = Instance.new("Frame")
sideBar.Name = "SideCategories"
sideBar.Size = UDim2.new(0, 165, 1, -66)
sideBar.Position = UDim2.new(0, 12, 0, 54)
sideBar.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
sideBar.BorderSizePixel = 0
sideBar.Parent = mainFrame
Instance.new("UICorner", sideBar).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", sideBar).Color = Color3.fromRGB(40, 42, 52)

local sideList = Instance.new("UIListLayout")
sideList.Padding = UDim.new(0, 8)
sideList.SortOrder = Enum.SortOrder.LayoutOrder
sideList.Parent = sideBar

local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 10)
sidePad.PaddingBottom = UDim.new(0, 10)
sidePad.PaddingLeft = UDim.new(0, 10)
sidePad.PaddingRight = UDim.new(0, 10)
sidePad.Parent = sideBar

-- אזור תוכן בצד ימין
local contentHost = Instance.new("Frame")
contentHost.Name = "ContentHost"
contentHost.Size = UDim2.new(0, 383, 0, 294)
contentHost.Position = UDim2.new(0, 185, 0, 54)
contentHost.BackgroundTransparency = 1
contentHost.Parent = mainFrame

local categories = { "MAIN", "VISUALS", "MOVEMENT", "MISC", "LANGUAGES" }
local tabs = {}
local scrollFrames = {}

local categoryItems = {
	MAIN = { "HUD_STATUS", "SMOOTH_CAMERA", "BRIGHT_NIGHT", "CHARACTER_GLOW" },
	VISUALS = { "HIGH_FOV", "CHARACTER_GLOW", "BRIGHT_NIGHT", "HUD_STATUS" },
	MOVEMENT = { "SPEED_BOOST", "SUPER_JUMP", "LOW_GRAVITY_FEEL", "SMOOTH_CAMERA" },
	MISC = { "BRIGHT_NIGHT", "SMOOTH_CAMERA", "HUD_STATUS", "SPEED_BOOST" },
}

local function createFeatureButton(parent, featureKey, order)
	local btn = Instance.new("TextButton")
	btn.Name = "Feature_" .. featureKey .. "_" .. order
	btn.LayoutOrder = order
	btn.Size = UDim2.new(0, 350, 0, 38)
	btn.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.AutoButtonColor = false
	btn.ZIndex = 5
	btn.Parent = parent

	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(55, 58, 72)
	stroke.Thickness = 1
	stroke.Parent = btn

	local function syncVisuals()
		local active = featureStates[featureKey] == true
		btn.BackgroundColor3 = active and Color3.fromRGB(34, 36, 50) or Color3.fromRGB(18, 18, 25)
		btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 208, 222)
		stroke.Color = active and Color3.fromRGB(210, 215, 235) or Color3.fromRGB(55, 58, 72)
	end

	table.insert(localizedButtons, {
		btn = btn,
		key = featureKey,
		getState = function()
			return featureStates[featureKey] == true
		end,
	})

	btn.MouseButton1Click:Connect(function()
		local nextState = not (featureStates[featureKey] == true)
		applyFeature(featureKey, nextState)
		syncVisuals()
		refreshLanguage()
	end)

	syncVisuals()
	return btn
end

for _, catName in ipairs(categories) do
	local sf = Instance.new("ScrollingFrame")
	sf.Name = catName .. "_Scroll"
	sf.Size = UDim2.new(0, 383, 0, 294)
	sf.Position = UDim2.new(0, 0, 0, 0)
	sf.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
	sf.BorderSizePixel = 0
	sf.ScrollBarThickness = 6
	sf.ScrollBarImageColor3 = Color3.fromRGB(180, 185, 205)
	sf.ScrollingDirection = Enum.ScrollingDirection.Y
	sf.CanvasSize = UDim2.new(0, 0, 0, 460)
	sf.Visible = false
	sf.ZIndex = 3
	sf.Parent = contentHost

	Instance.new("UICorner", sf).CornerRadius = UDim.new(0, 8)
	Instance.new("UIStroke", sf).Color = Color3.fromRGB(40, 42, 52)

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = sf

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 12)
	pad.PaddingBottom = UDim.new(0, 12)
	pad.PaddingLeft = UDim.new(0, 12)
	pad.PaddingRight = UDim.new(0, 12)
	pad.Parent = sf

	local header = Instance.new("TextLabel")
	header.Name = "Header"
	header.LayoutOrder = 1
	header.Size = UDim2.new(0, 350, 0, 26)
	header.BackgroundTransparency = 1
	header.Text = catName .. " // CONTROLS"
	header.TextColor3 = Color3.fromRGB(240, 242, 250)
	header.Font = Enum.Font.GothamBold
	header.TextSize = 14
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.ZIndex = 4
	header.Parent = sf
	sectionHeadersMap[catName] = header

	if catName == "LANGUAGES" then
		local langList = {
			{ code = "EN", label = "English (EN)" },
			{ code = "HE", label = "עברית (HE)" },
			{ code = "ES", label = "Español (ES)" },
		}

		for idx, langInfo in ipairs(langList) do
			local lBtn = Instance.new("TextButton")
			lBtn.Name = "LangBtn_" .. langInfo.code
			lBtn.LayoutOrder = idx + 1
			lBtn.Size = UDim2.new(0, 350, 0, 40)
			lBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
			lBtn.BorderSizePixel = 0
			lBtn.Text = "   " .. langInfo.label
			lBtn.TextColor3 = Color3.fromRGB(220, 224, 240)
			lBtn.Font = Enum.Font.GothamSemibold
			lBtn.TextSize = 13
			lBtn.TextXAlignment = Enum.TextXAlignment.Left
			lBtn.AutoButtonColor = false
			lBtn.ZIndex = 5
			lBtn.Parent = sf

			Instance.new("UICorner", lBtn).CornerRadius = UDim.new(0, 6)
			local lStroke = Instance.new("UIStroke")
			lStroke.Color = Color3.fromRGB(60, 64, 80)
			lStroke.Thickness = 1
			lStroke.Parent = lBtn

			lBtn.MouseButton1Click:Connect(function()
				currentLang = langInfo.code
				refreshLanguage()
			end)
		end

		langStatusLabel = Instance.new("TextLabel")
		langStatusLabel.Name = "LangStatus"
		langStatusLabel.LayoutOrder = 10
		langStatusLabel.Size = UDim2.new(0, 350, 0, 32)
		langStatusLabel.BackgroundTransparency = 1
		langStatusLabel.Text = translations.EN.statusLabel
		langStatusLabel.TextColor3 = Color3.fromRGB(165, 170, 188)
		langStatusLabel.Font = Enum.Font.GothamMedium
		langStatusLabel.TextSize = 12
		langStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
		langStatusLabel.ZIndex = 4
		langStatusLabel.Parent = sf
	else
		local keys = categoryItems[catName] or {}
		for i, key in ipairs(keys) do
			createFeatureButton(sf, key, i + 1)
		end
	end

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		sf.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 28)
	end)
	sf.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 28)

	scrollFrames[catName] = sf
end

local function selectCategory(name)
	for catName, sf in pairs(scrollFrames) do
		sf.Visible = (catName == name)
	end

	for catName, tabBtn in pairs(tabs) do
		local isSelected = (catName == name)
		local bar = tabBtn:FindFirstChild("AccentBar")
		TweenService:Create(tabBtn, TweenInfo.new(0.15), {
			BackgroundColor3 = isSelected and Color3.fromRGB(28, 28, 38) or Color3.fromRGB(13, 13, 18),
			TextColor3 = isSelected and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(140, 142, 158),
		}):Play()
		if bar then
			bar.BackgroundTransparency = isSelected and 0 or 1
		end
	end
end

for i, catName in ipairs(categories) do
	local tab = Instance.new("TextButton")
	tab.Name = catName .. "_Tab"
	tab.LayoutOrder = i
	tab.Size = UDim2.new(0, 145, 0, 34)
	tab.BackgroundColor3 = Color3.fromRGB(13, 13, 18)
	tab.BorderSizePixel = 0
	tab.Text = "    " .. catName
	tab.TextColor3 = Color3.fromRGB(140, 142, 158)
	tab.Font = Enum.Font.GothamSemibold
	tab.TextSize = 12
	tab.TextXAlignment = Enum.TextXAlignment.Left
	tab.AutoButtonColor = false
	tab.Parent = sideBar
	tabButtonsMap[catName] = tab

	Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 6)

	local bar = Instance.new("Frame")
	bar.Name = "AccentBar"
	bar.Size = UDim2.new(0, 3, 0.6, 0)
	bar.Position = UDim2.new(0, 5, 0.2, 0)
	bar.BackgroundColor3 = Color3.fromRGB(220, 224, 240)
	bar.BackgroundTransparency = 1
	bar.BorderSizePixel = 0
	bar.Parent = tab
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	tabs[catName] = tab

	tab.MouseButton1Click:Connect(function()
		selectCategory(catName)
	end)
end

selectCategory("MAIN")
refreshLanguage()

-- כפתור SP נגרר במזעור
local spButton = Instance.new("TextButton")
spButton.Name = "SPButton"
spButton.Size = UDim2.new(0, 56, 0, 38)
spButton.Position = UDim2.new(0, 24, 0.5, -19)
spButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
spButton.BorderSizePixel = 0
spButton.Text = "SP"
spButton.TextColor3 = Color3.fromRGB(255, 255, 255)
spButton.Font = Enum.Font.GothamBold
spButton.TextSize = 14
spButton.AutoButtonColor = false
spButton.Visible = false
spButton.Active = true
spButton.Parent = screenGui

Instance.new("UICorner", spButton).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", spButton).Color = Color3.fromRGB(190, 195, 215)

local function makeDraggable(guiObj, isButton)
	local moveConn, endConn
	guiObj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local startPos = guiObj.Position
			local startInput = input.Position
			local dragged = false

			if moveConn then moveConn:Disconnect() end
			if endConn then endConn:Disconnect() end

			moveConn = UserInputService.InputChanged:Connect(function(m)
				if m.UserInputType == Enum.UserInputType.MouseMovement then
					local delta = m.Position - startInput
					if delta.Magnitude > 5 then
						dragged = true
					end
					guiObj.Position = UDim2.new(
						startPos.X.Scale,
						startPos.X.Offset + delta.X,
						startPos.Y.Scale,
						startPos.Y.Offset + delta.Y
					)
				end
			end)

			endConn = UserInputService.InputEnded:Connect(function(e)
				if e.UserInputType == Enum.UserInputType.MouseButton1 then
					if moveConn then moveConn:Disconnect(); moveConn = nil end
					if endConn then endConn:Disconnect(); endConn = nil end
					if isButton and not dragged then
						guiObj.Visible = false
						mainFrame.Visible = true
					end
				end
			end)
		end
	end)
end

makeDraggable(mainFrame, false)
makeDraggable(spButton, true)

minimizeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	spButton.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	spButton.Visible = false
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if not gp and input.KeyCode == Enum.KeyCode.RightShift then
		if mainFrame.Visible then
			mainFrame.Visible = false
			spButton.Visible = false
		else
			spButton.Visible = false
			mainFrame.Visible = true
		end
	end
end)
