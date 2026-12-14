local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:WaitForChild("PlayerGui")
local mouse = player:GetMouse()

local oldGui = playerGui:FindFirstChild("LuxuryScrollingMenu")
if oldGui then
	oldGui:Destroy()
end

local translations = {
	EN = {
		menuTitle = "MENU",
		cats = {
			MAIN = "MAIN",
			MOVEMENT = "MOVEMENT",
			PLAYERS = "PLAYERS",
			VISUALS = "VISUALS",
			LANGUAGES = "LANGUAGES",
		},
		on = "ON",
		off = "OFF",
		searchPlaceholder = "Type letter (e.g. G)...",
		speedPlaceholder = "Speed (e.g. 50)",
		flySpeedPlaceholder = "Fly speed (e.g. 60)",
		noTarget = "Selected: None",
		selectedPrefix = "Selected: ",
		langStatus = "Active Language: English",
		labels = {
			SPEED_TOGGLE = "Custom WalkSpeed",
			INF_JUMP = "Infinite Jump",
			CTRL_TP = "Ctrl + Click Teleport",
			FLY_TOGGLE = "Fly Mode",
			NOCLIP_TOGGLE = "Noclip",
			GLOBAL_ESP = "Global Players ESP",
			TARGET_ESP = "Selected Player ESP",
			AIM_CAM = "Camera Aim On Target",
			TP_HEAD = "TP On Target Head",
			TP_INSIDE = "TP Inside Target Body",
		},
	},
	HE = {
		menuTitle = "תפריט",
		cats = {
			MAIN = "ראשי",
			MOVEMENT = "תנועה",
			PLAYERS = "שחקנים",
			VISUALS = "נראות",
			LANGUAGES = "שפות",
		},
		on = "פעיל",
		off = "כבוי",
		searchPlaceholder = "הקלד אות (למשל G)...",
		speedPlaceholder = "מהירות (למשל 50)",
		flySpeedPlaceholder = "מהירות תעופה (למשל 60)",
		noTarget = "נבחר: אף אחד",
		selectedPrefix = "נבחר: ",
		langStatus = "שפה פעילה: עברית",
		labels = {
			SPEED_TOGGLE = "מהירות מותאמת",
			INF_JUMP = "קפיצות אינסופיות",
			CTRL_TP = "השתגרות ב-Ctrl + קליק",
			FLY_TOGGLE = "מצב תעופה",
			NOCLIP_TOGGLE = "מעבר דרך קירות (Noclip)",
			GLOBAL_ESP = "ESP לכל השחקנים",
			TARGET_ESP = "ESP לשחקן הנבחר",
			AIM_CAM = "כיוון מצלמה לשחקן הנבחר",
			TP_HEAD = "השתגר על ראש השחקן",
			TP_INSIDE = "היכנס לתוך גוף השחקן",
		},
	},
	ES = {
		menuTitle = "MENÚ",
		cats = {
			MAIN = "PRINCIPAL",
			MOVEMENT = "MOVIMIENTO",
			PLAYERS = "JUGADORES",
			VISUALS = "VISUALES",
			LANGUAGES = "IDIOMAS",
		},
		on = "ACTIVO",
		off = "INACTIVO",
		searchPlaceholder = "Escribe letra (ej. G)...",
		speedPlaceholder = "Velocidad (ej. 50)",
		flySpeedPlaceholder = "Vel. vuelo (ej. 60)",
		noTarget = "Seleccionado: Ninguno",
		selectedPrefix = "Seleccionado: ",
		langStatus = "Idioma activo: Español",
		labels = {
			SPEED_TOGGLE = "Velocidad Personalizada",
			INF_JUMP = "Salto Infinito",
			CTRL_TP = "TP con Ctrl + Clic",
			FLY_TOGGLE = "Modo Volar",
			NOCLIP_TOGGLE = "Atravesar Muros (Noclip)",
			GLOBAL_ESP = "ESP Global Jugadores",
			TARGET_ESP = "ESP Jugador Elegido",
			AIM_CAM = "Cámara al Objetivo",
			TP_HEAD = "TP Cabeza del Objetivo",
			TP_INSIDE = "TP Dentro del Cuerpo",
		},
	},
}

local currentLang = "EN"
local selectedTargetPlayer = nil

local state = {
	speedEnabled = false,
	customSpeed = 32,
	infJump = false,
	ctrlTp = false,
	flyEnabled = false,
	flySpeed = 60,
	noclip = false,
	globalEsp = false,
	targetEsp = false,
	aimCam = false,
}

local titleLabel = nil
local tabButtonsMap = {}
local sectionHeadersMap = {}
local toggleBindings = {}
local searchBox = nil
local speedBox = nil
local flySpeedBox = nil
local selectedPlayerLabel = nil
local langStatusLabel = nil
local refreshPlayerListFn = nil

local function getCharAndRoot(targetPlr)
	local plr = targetPlr or player
	local char = plr.Character
	if not char then return nil, nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	return char, hum, root
end

local function refreshLanguage()
	local dict = translations[currentLang] or translations.EN
	if titleLabel then
		titleLabel.Text = dict.menuTitle
	end
	for catId, tabBtn in pairs(tabButtonsMap) do
		tabBtn.Text = "    " .. (dict.cats[catId] or catId)
	end
	for catId, headerLbl in pairs(sectionHeadersMap) do
		headerLbl.Text = (dict.cats[catId] or catId) .. " // PANEL"
	end
	for _, item in ipairs(toggleBindings) do
		local isOn = item.getState()
		local label = dict.labels[item.key] or item.key
		local statusStr = isOn and dict.on or dict.off
		item.btn.Text = "   " .. label .. "  [" .. statusStr .. "]"
	end
	if searchBox then
		searchBox.PlaceholderText = dict.searchPlaceholder
	end
	if speedBox then
		speedBox.PlaceholderText = dict.speedPlaceholder
	end
	if flySpeedBox then
		flySpeedBox.PlaceholderText = dict.flySpeedPlaceholder
	end
	if selectedPlayerLabel then
		if selectedTargetPlayer and selectedTargetPlayer.Parent == Players then
			selectedPlayerLabel.Text = dict.selectedPrefix .. selectedTargetPlayer.DisplayName .. " (@" .. selectedTargetPlayer.Name .. ")"
		else
			selectedTargetPlayer = nil
			selectedPlayerLabel.Text = dict.noTarget
		end
	end
	if langStatusLabel then
		langStatusLabel.Text = dict.langStatus
	end
	if refreshPlayerListFn then
		refreshPlayerListFn()
	end
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LuxuryScrollingMenu"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 620, 0, 390)
mainFrame.Position = UDim2.new(0.5, -310, 0.5, -195)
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

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.new(0, 12, 0, 46)
divider.BackgroundColor3 = Color3.fromRGB(50, 52, 65)
divider.BorderSizePixel = 0
divider.Parent = mainFrame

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

local contentHost = Instance.new("Frame")
contentHost.Name = "ContentHost"
contentHost.Size = UDim2.new(0, 423, 0, 324)
contentHost.Position = UDim2.new(0, 185, 0, 54)
contentHost.BackgroundTransparency = 1
contentHost.Parent = mainFrame

local categories = { "MAIN", "MOVEMENT", "PLAYERS", "VISUALS", "LANGUAGES" }
local tabs = {}
local scrollFrames = {}

local function bindScrollAutoSize(sf, layout)
	local function update()
		sf.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 28)
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(update)
	task.defer(update)
end

local function styleToggleBtn(btn, active)
	btn.BackgroundColor3 = active and Color3.fromRGB(34, 36, 50) or Color3.fromRGB(18, 18, 25)
	btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 208, 222)
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = active and Color3.fromRGB(210, 215, 235) or Color3.fromRGB(55, 58, 72)
	end
end

local function createToggle(parent, key, getState, setState, order)
	local btn = Instance.new("TextButton")
	btn.Name = "Toggle_" .. key
	btn.LayoutOrder = order
	btn.Size = UDim2.new(0, 390, 0, 36)
	btn.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
	btn.BorderSizePixel = 0
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.AutoButtonColor = false
	btn.ZIndex = 5
	btn.Parent = parent

	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(55, 58, 72)
	stroke.Thickness = 1
	stroke.Parent = btn

	table.insert(toggleBindings, {
		btn = btn,
		key = key,
		getState = getState,
	})

	btn.MouseButton1Click:Connect(function()
		local nextVal = not getState()
		setState(nextVal)
		styleToggleBtn(btn, nextVal)
		refreshLanguage()
	end)

	styleToggleBtn(btn, getState())
	return btn
end

local function createActionBtn(parent, text, order, onClick)
	local btn = Instance.new("TextButton")
	btn.Name = "Action_" .. order
	btn.LayoutOrder = order
	btn.Size = UDim2.new(0, 390, 0, 36)
	btn.BackgroundColor3 = Color3.fromRGB(22, 22, 31)
	btn.BorderSizePixel = 0
	btn.Text = "   " .. text
	btn.TextColor3 = Color3.fromRGB(235, 238, 250)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.AutoButtonColor = false
	btn.ZIndex = 5
	btn.Parent = parent

	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(70, 74, 92)
	stroke.Thickness = 1
	stroke.Parent = btn

	btn.MouseButton1Click:Connect(onClick)
	return btn
end

local function createInputBox(parent, placeholder, defaultText, order, onFocusLost)
	local box = Instance.new("TextBox")
	box.Name = "Input_" .. order
	box.LayoutOrder = order
	box.Size = UDim2.new(0, 390, 0, 34)
	box.BackgroundColor3 = Color3.fromRGB(13, 13, 19)
	box.BorderSizePixel = 0
	box.PlaceholderText = placeholder
	box.PlaceholderColor3 = Color3.fromRGB(120, 124, 142)
	box.Text = defaultText or ""
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.Font = Enum.Font.GothamMedium
	box.TextSize = 12
	box.ClearTextOnFocus = false
	box.ZIndex = 5
	box.Parent = parent

	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(65, 68, 85)
	stroke.Thickness = 1
	stroke.Parent = box

	box.FocusLost:Connect(function()
		onFocusLost(box.Text)
	end)

	return box
end

for _, catName in ipairs(categories) do
	local sf = Instance.new("ScrollingFrame")
	sf.Name = catName .. "_Scroll"
	sf.Size = UDim2.new(0, 423, 0, 324)
	sf.Position = UDim2.new(0, 0, 0, 0)
	sf.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
	sf.BorderSizePixel = 0
	sf.ScrollBarThickness = 6
	sf.ScrollBarImageColor3 = Color3.fromRGB(180, 185, 205)
	sf.ScrollingDirection = Enum.ScrollingDirection.Y
	sf.CanvasSize = UDim2.new(0, 0, 0, 500)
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
	header.Size = UDim2.new(0, 390, 0, 24)
	header.BackgroundTransparency = 1
	header.Text = catName .. " // PANEL"
	header.TextColor3 = Color3.fromRGB(240, 242, 250)
	header.Font = Enum.Font.GothamBold
	header.TextSize = 14
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.ZIndex = 4
	header.Parent = sf
	sectionHeadersMap[catName] = header

	bindScrollAutoSize(sf, layout)
	scrollFrames[catName] = sf
end

do
	local sf = scrollFrames.MAIN
	createToggle(sf, "CTRL_TP", function() return state.ctrlTp end, function(v) state.ctrlTp = v end, 2)
	createToggle(sf, "NOCLIP_TOGGLE", function() return state.noclip end, function(v) state.noclip = v end, 3)
	createToggle(sf, "GLOBAL_ESP", function() return state.globalEsp end, function(v) state.globalEsp = v end, 4)
end

do
	local sf = scrollFrames.MOVEMENT

	speedBox = createInputBox(sf, "Speed (e.g. 50)", tostring(state.customSpeed), 2, function(txt)
		local num = tonumber(txt)
		if num and num > 0 then
			state.customSpeed = num
			local _, hum = getCharAndRoot()
			if state.speedEnabled and hum then
				hum.WalkSpeed = state.customSpeed
			end
		end
	end)

	createToggle(sf, "SPEED_TOGGLE", function() return state.speedEnabled end, function(v)
		state.speedEnabled = v
		local _, hum = getCharAndRoot()
		if hum then
			hum.WalkSpeed = v and state.customSpeed or 16
		end
	end, 3)

	flySpeedBox = createInputBox(sf, "Fly speed (e.g. 60)", tostring(state.flySpeed), 4, function(txt)
		local num = tonumber(txt)
		if num and num > 0 then
			state.flySpeed = num
		end
	end)

	createToggle(sf, "FLY_TOGGLE", function() return state.flyEnabled end, function(v)
		state.flyEnabled = v
	end, 5)

	createToggle(sf, "INF_JUMP", function() return state.infJump end, function(v)
		state.infJump = v
	end, 6)
end

do
	local sf = scrollFrames.PLAYERS

	selectedPlayerLabel = Instance.new("TextLabel")
	selectedPlayerLabel.Name = "SelectedTargetLabel"
	selectedPlayerLabel.LayoutOrder = 2
	selectedPlayerLabel.Size = UDim2.new(0, 390, 0, 24)
	selectedPlayerLabel.BackgroundTransparency = 1
	selectedPlayerLabel.Text = "Selected: None"
	selectedPlayerLabel.TextColor3 = Color3.fromRGB(185, 200, 235)
	selectedPlayerLabel.Font = Enum.Font.GothamBold
	selectedPlayerLabel.TextSize = 12
	selectedPlayerLabel.TextXAlignment = Enum.TextXAlignment.Left
	selectedPlayerLabel.ZIndex = 5
	selectedPlayerLabel.Parent = sf

	searchBox = createInputBox(sf, "Type letter (e.g. G)...", "", 3, function()
		if refreshPlayerListFn then
			refreshPlayerListFn()
		end
	end)
	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		if refreshPlayerListFn then
			refreshPlayerListFn()
		end
	end)

	createActionBtn(sf, "TP On Target Head", 4, function()
		if not selectedTargetPlayer then return end
		local _, myHum, myRoot = getCharAndRoot()
		local tChar, _, tRoot = getCharAndRoot(selectedTargetPlayer)
		local head = tChar and tChar:FindFirstChild("Head")
		if myRoot and (head or tRoot) then
			local basePos = head and head.Position or tRoot.Position
			myRoot.CFrame = CFrame.new(basePos + Vector3.new(0, 3.5, 0))
			if myHum then myHum:ChangeState(Enum.HumanoidStateType.Running) end
		end
	end)

	createActionBtn(sf, "TP Inside Target Body", 5, function()
		if not selectedTargetPlayer then return end
		local _, myHum, myRoot = getCharAndRoot()
		local _, _, tRoot = getCharAndRoot(selectedTargetPlayer)
		if myRoot and tRoot then
			myRoot.CFrame = tRoot.CFrame
			if myHum then myHum:ChangeState(Enum.HumanoidStateType.Running) end
		end
	end)

	createToggle(sf, "TARGET_ESP", function() return state.targetEsp end, function(v)
		state.targetEsp = v
	end, 6)

	createToggle(sf, "AIM_CAM", function() return state.aimCam end, function(v)
		state.aimCam = v
	end, 7)

	local resultsHolder = Instance.new("Frame")
	resultsHolder.Name = "PlayerResultsHolder"
	resultsHolder.LayoutOrder = 8
	resultsHolder.Size = UDim2.new(0, 390, 0, 10)
	resultsHolder.BackgroundTransparency = 1
	resultsHolder.ZIndex = 5
	resultsHolder.Parent = sf

	local resultsLayout = Instance.new("UIListLayout")
	resultsLayout.Padding = UDim.new(0, 6)
	resultsLayout.SortOrder = Enum.SortOrder.LayoutOrder
	resultsLayout.Parent = resultsHolder

	resultsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		resultsHolder.Size = UDim2.new(0, 390, 0, resultsLayout.AbsoluteContentSize.Y)
	end)

	refreshPlayerListFn = function()
		for _, child in ipairs(resultsHolder:GetChildren()) do
			if not child:IsA("UIListLayout") then
				child:Destroy()
			end
		end

		local query = string.lower((searchBox and searchBox.Text) or "")
		local matches = {}

		for _, plr in ipairs(Players:GetPlayers()) do
			local nameMatch = string.find(string.lower(plr.Name), query, 1, true) ~= nil
			local dispMatch = string.find(string.lower(plr.DisplayName), query, 1, true) ~= nil
			if query == "" or nameMatch or dispMatch then
				table.insert(matches, plr)
			end
		end

		for idx, plr in ipairs(matches) do
			local row = Instance.new("TextButton")
			row.Name = "PlayerRow_" .. plr.UserId
			row.LayoutOrder = idx
			row.Size = UDim2.new(0, 390, 0, 44)
			row.BackgroundColor3 = (selectedTargetPlayer == plr) and Color3.fromRGB(36, 38, 54) or Color3.fromRGB(16, 16, 22)
			row.BorderSizePixel = 0
			row.Text = ""
			row.AutoButtonColor = false
			row.ZIndex = 6
			row.Parent = resultsHolder
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

			local rStroke = Instance.new("UIStroke")
			rStroke.Color = (selectedTargetPlayer == plr) and Color3.fromRGB(215, 220, 240) or Color3.fromRGB(50, 52, 66)
			rStroke.Thickness = 1
			rStroke.Parent = row

			local thumb = Instance.new("ImageLabel")
			thumb.Name = "SkinThumb"
			thumb.Size = UDim2.new(0, 34, 0, 34)
			thumb.Position = UDim2.new(0, 5, 0.5, -17)
			thumb.BackgroundColor3 = Color3.fromRGB(24,
