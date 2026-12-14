local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("LuxuryScrollingMenu")
if oldGui then
	oldGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LuxuryScrollingMenu"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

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

local titleLabel = Instance.new("TextLabel")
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

local categories = { "MAIN", "VISUALS", "MOVEMENT", "MISC" }
local tabs = {}
local scrollFrames = {}

local function createButton(parent, text, order)
	local active = false

	local btn = Instance.new("TextButton")
	btn.Name = "OptionBtn_" .. order
	btn.LayoutOrder = order
	btn.Size = UDim2.new(0, 350, 0, 38)
	btn.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
	btn.BorderSizePixel = 0
	btn.Text = "   " .. text .. "  [OFF]"
	btn.TextColor3 = Color3.fromRGB(205, 208, 222)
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

	btn.MouseButton1Click:Connect(function()
		active = not active
		btn.Text = "   " .. text .. (active and "  [ON]" or "  [OFF]")
		btn.BackgroundColor3 = active and Color3.fromRGB(34, 36, 50) or Color3.fromRGB(18, 18, 25)
		btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 208, 222)
		stroke.Color = active and Color3.fromRGB(210, 215, 235) or Color3.fromRGB(55, 58, 72)
	end)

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

	for i = 1, 8 do
		createButton(sf, catName .. " Button " .. i, i + 1)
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
	tab.Size = UDim2.new(0, 145, 0, 36)
	tab.BackgroundColor3 = Color3.fromRGB(13, 13, 18)
	tab.BorderSizePixel = 0
	tab.Text = "    " .. catName
	tab.TextColor3 = Color3.fromRGB(140, 142, 158)
	tab.Font = Enum.Font.GothamSemibold
	tab.TextSize = 13
	tab.TextXAlignment = Enum.TextXAlignment.Left
	tab.AutoButtonColor = false
	tab.Parent = sideBar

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
