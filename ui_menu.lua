local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
if not player then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	player = Players.LocalPlayer
end

local playerGui = player:WaitForChild("PlayerGui")

local existingGui = playerGui:FindFirstChild("LuxuryScrollingMenu")
if existingGui then
	existingGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LuxuryScrollingMenu"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

-- מסגרת ראשית גדולה ויוקרתית
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 580, 0, 360)
mainFrame.Position = UDim2.new(0.5, -290, 0.5, -180)
mainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Visible = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainGradient = Instance.new("UIGradient")
mainGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 18, 24)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
})
mainGradient.Rotation = 135
mainGradient.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Thickness = 1.3
mainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
mainStroke.Parent = mainFrame

local strokeGradient = Instance.new("UIGradient")
strokeGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(205, 210, 225)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(50, 52, 62)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 180, 195)),
})
strokeGradient.Rotation = 45
strokeGradient.Parent = mainStroke

-- סרגל כותרת עליון
local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 46)
topBar.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 12)
topCorner.Parent = topBar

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

-- כפתור מזעור (סגירה חלקית ל-SP)
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Name = "MinimizeButton"
minimizeBtn.Size = UDim2.new(0, 30, 0, 28)
minimizeBtn.Position = UDim2.new(1, -76, 0.5, -14)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = Color3.fromRGB(210, 214, 228)
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 14
minimizeBtn.AutoButtonColor = false
minimizeBtn.Parent = topBar

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 6)
minCorner.Parent = minimizeBtn

-- כפתור סגירה מלאה (X)
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "CloseButton"
closeBtn.Size = UDim2.new(0, 30, 0, 28)
closeBtn.Position = UDim2.new(1, -40, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(28, 14, 16)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(240, 110, 110)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.AutoButtonColor = false
closeBtn.Parent = topBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeBtn

-- קו הפרדה מתחת לכותרת
local divider = Instance.new("Frame")
divider.Name = "Divider"
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.new(0, 12, 0, 46)
divider.BackgroundColor3 = Color3.fromRGB(45, 47, 58)
divider.BorderSizePixel = 0
divider.Parent = mainFrame

-- סרגל קטגוריות בצד שמאל
local sideBar = Instance.new("Frame")
sideBar.Name = "SideCategories"
sideBar.Size = UDim2.new(0, 165, 1, -66)
sideBar.Position = UDim2.new(0, 12, 0, 54)
sideBar.BackgroundColor3 = Color3.fromRGB(8, 8, 11)
sideBar.BorderSizePixel = 0
sideBar.Parent = mainFrame

local sideCorner = Instance.new("UICorner")
sideCorner.CornerRadius = UDim.new(0, 8)
sideCorner.Parent = sideBar

local sideStroke = Instance.new("UIStroke")
sideStroke.Color = Color3.fromRGB(36, 38, 46)
sideStroke.Thickness = 1
sideStroke.Parent = sideBar

local sideList = Instance.new("UIListLayout")
sideList.Padding = UDim.new(0, 8)
sideList.SortOrder = Enum.SortOrder.LayoutOrder
sideList.Parent = sideBar

local sidePadding = Instance.new("UIPadding")
sidePadding.PaddingTop = UDim.new(0, 10)
sidePadding.PaddingBottom = UDim.new(0, 10)
sidePadding.PaddingLeft = UDim.new(0, 10)
sidePadding.PaddingRight = UDim.new(0, 10)
sidePadding.Parent = sideBar

-- אזור התוכן הראשי (ScrollingFrame נפרד לכל קטגוריה)
local contentHost = Instance.new("Frame")
contentHost.Name = "ContentHost"
contentHost.Size = UDim2.new(1, -197, 1, -66)
contentHost.Position = UDim2.new(0, 185, 0, 54)
contentHost.BackgroundTransparency = 1
contentHost.Parent = mainFrame

local categories = { "MAIN", "VISUALS", "MOVEMENT", "MISC" }
local tabs = {}
local scrollFrames = {}

local function bindCanvasSize(scrollFrame, listLayout, padTop, padBottom)
	local function updateCanvas()
		local totalHeight = listLayout.AbsoluteContentSize.Y + padTop + padBottom
		scrollFrame.CanvasSize = UDim2.new(0, 0, 0, math.max(0, totalHeight))
	end

	listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)
	task.defer(updateCanvas)
end

local function createCategoryButton(parentScroll, labelText, orderIndex)
	local state = false

	local btn = Instance.new("TextButton")
	btn.Name = "Btn_" .. orderIndex
	btn.LayoutOrder = orderIndex
	btn.Size = UDim2.new(1, 0, 0, 38)
	btn.BackgroundColor3 = Color3.fromRGB(15, 15, 21)
	btn.BorderSizePixel = 0
	btn.Text = "   " .. labelText .. "   [OFF]"
	btn.TextColor3 = Color3.fromRGB(185, 188, 202)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.AutoButtonColor = false
	btn.Parent = parentScroll

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = btn

	local btnStroke = Instance.new("UIStroke")
	btnStroke.Color = Color3.fromRGB(40, 42, 52)
	btnStroke.Thickness = 1
	btnStroke.Parent = btn

	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.Text = "   " .. labelText .. (state and "   [ON]" or "   [OFF]")
		TweenService:Create(btn, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = state and Color3.fromRGB(28, 30, 40) or Color3.fromRGB(15, 15, 21),
			TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 188, 202),
		}):Play()
		TweenService:Create(btnStroke, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Color = state and Color3.fromRGB(190, 196, 215) or Color3.fromRGB(40, 42, 52),
		}):Play()
	end)
end

for _, catName in ipairs(categories) do
	local scrollFrame = Instance.new("ScrollingFrame")
	scrollFrame.Name = catName .. "ScrollingFrame"
	scrollFrame.Size = UDim2.new(1, 0, 1, 0)
	scrollFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 11)
	scrollFrame.BorderSizePixel = 0
	scrollFrame.ScrollBarThickness = 5
	scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(165, 170, 190)
	scrollFrame.ScrollingDirection = Enum.ScrollingDirection.Y
	scrollFrame.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	scrollFrame.Visible = false
	scrollFrame.Parent = contentHost

	local scrollCorner = Instance.new("UICorner")
	scrollCorner.CornerRadius = UDim.new(0, 8)
	scrollCorner.Parent = scrollFrame

	local scrollStroke = Instance.new("UIStroke")
	scrollStroke.Color = Color3.fromRGB(36, 38, 46)
	scrollStroke.Thickness = 1
	scrollStroke.Parent = scrollFrame

	local padTop, padBottom = 12, 12

	local scrollList = Instance.new("UIListLayout")
	scrollList.Padding = UDim.new(0, 8)
	scrollList.SortOrder = Enum.SortOrder.LayoutOrder
	scrollList.Parent = scrollFrame

	local scrollPadding = Instance.new("UIPadding")
	scrollPadding.PaddingTop = UDim.new(0, padTop)
	scrollPadding.PaddingBottom = UDim.new(0, padBottom)
	scrollPadding.PaddingLeft = UDim.new(0, 14)
	scrollPadding.PaddingRight = UDim.new(0, 14)
	scrollPadding.Parent = scrollFrame

	bindCanvasSize(scrollFrame, scrollList, padTop, padBottom)

	local headerLine = Instance.new("TextLabel")
	headerLine.Name = "SectionTitle"
	headerLine.LayoutOrder = 1
	headerLine.Size = UDim2.new(1, 0, 0, 26)
	headerLine.BackgroundTransparency = 1
	headerLine.Text = catName .. " // OPTIONS"
	headerLine.TextColor3 = Color3.fromRGB(235, 238, 248)
	headerLine.Font = Enum.Font.GothamBold
	headerLine.TextSize = 14
	headerLine.TextXAlignment = Enum.TextXAlignment.Left
	headerLine.Parent = scrollFrame

	for btnIndex = 1, 8 do
		createCategoryButton(scrollFrame, catName .. " Option #" .. btnIndex, btnIndex + 1)
	end

	scrollFrames[catName] = scrollFrame
end

local activeCategory = nil

local function selectCategory(name)
	if activeCategory == name then
		return
	end
	activeCategory = name

	for catName, sf in pairs(scrollFrames) do
		sf.Visible = (catName == name)
		if catName == name then
			sf.CanvasPosition = Vector2.new(0, 0)
		end
	end

	for catName, tabBtn in pairs(tabs) do
		local indicator = tabBtn:FindFirstChild("AccentBar")
		local isSelected = (catName == name)

		TweenService:Create(tabBtn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = isSelected and Color3.fromRGB(26, 26, 34) or Color3.fromRGB(12, 12, 16),
			TextColor3 = isSelected and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(130, 132, 148),
		}):Play()

		if indicator then
			TweenService:Create(indicator, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundTransparency = isSelected and 0 or 1,
			}):Play()
		end
	end
end

for i, catName in ipairs(categories) do
	local tab = Instance.new("TextButton")
	tab.Name = catName .. "Tab"
	tab.LayoutOrder = i
	tab.Size = UDim2.new(1, 0, 0, 36)
	tab.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
	tab.BorderSizePixel = 0
	tab.Text = "    " .. catName
	tab.TextColor3 = Color3.fromRGB(130, 132, 148)
	tab.Font = Enum.Font.GothamSemibold
	tab.TextSize = 13
	tab.TextXAlignment = Enum.TextXAlignment.Left
	tab.AutoButtonColor = false
	tab.Parent = sideBar

	local tabCorner = Instance.new("UICorner")
	tabCorner.CornerRadius = UDim.new(0, 6)
	tabCorner.Parent = tab

	local accentBar = Instance.new("Frame")
	accentBar.Name = "AccentBar"
	accentBar.Size = UDim2.new(0, 3, 0.6, 0)
	accentBar.Position = UDim2.new(0, 5, 0.2, 0)
	accentBar.BackgroundColor3 = Color3.fromRGB(220, 224, 240)
	accentBar.BackgroundTransparency = 1
	accentBar.BorderSizePixel = 0
	accentBar.Parent = tab

	local accentCorner = Instance.new("UICorner")
	accentCorner.CornerRadius = UDim.new(1, 0)
	accentCorner.Parent = accentBar

	tabs[catName] = tab

	tab.MouseButton1Click:Connect(function()
		selectCategory(catName)
	end)
end

selectCategory("MAIN")

-- כפתור צף ונגרר בשם SP
local spButton = Instance.new("TextButton")
spButton.Name = "SPButton"
spButton.Size = UDim2.new(0, 54, 0, 36)
spButton.Position = UDim2.new(0, 24, 0.5, -18)
spButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
spButton.BorderSizePixel = 0
spButton.Text = "SP"
spButton.TextColor3 = Color3.fromRGB(245, 246, 250)
spButton.Font = Enum.Font.GothamBold
spButton.TextSize = 14
spButton.AutoButtonColor = false
spButton.Visible = false
spButton.Active = true
spButton.Parent = screenGui

local spCorner = Instance.new("UICorner")
spCorner.CornerRadius = UDim.new(0, 8)
spCorner.Parent = spButton

local spStroke = Instance.new("UIStroke")
spStroke.Color = Color3.fromRGB(185, 190, 208)
spStroke.Thickness = 1.2
spStroke.Parent = spButton

local function makeDraggable(targetGui)
	local moveConn = nil
	local releaseConn = nil

	targetGui.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			local dragStart = input.Position
			local startPos = targetGui.Position
			local moved = false

			if moveConn then moveConn:Disconnect() end
			if releaseConn then releaseConn:Disconnect() end

			moveConn = UserInputService.InputChanged:Connect(function(moveInput)
				if moveInput.UserInputType == Enum.UserInputType.MouseMovement then
					local delta = moveInput.Position - dragStart
					if delta.Magnitude > 4 then
						moved = true
					end
					targetGui.Position = UDim2.new(
						startPos.X.Scale,
						startPos.X.Offset + delta.X,
						startPos.Y.Scale,
						startPos.Y.Offset + delta.Y
					)
				end
			end)

			releaseConn = UserInputService.InputEnded:Connect(function(endInput)
				if endInput.UserInputType == Enum.UserInputType.MouseButton1 then
					if moveConn then moveConn:Disconnect(); moveConn = nil end
					if releaseConn then releaseConn:Disconnect(); releaseConn = nil end
					if targetGui:IsA("GuiButton") and not moved then
						targetGui:SetAttribute("WasClick", true)
					end
				end
			end)
		end
	end)
end

local topMoveConn = nil
local topReleaseConn = nil

topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		local dragStart = input.Position
		local startPos = mainFrame.Position

		if topMoveConn then topMoveConn:Disconnect() end
		if topReleaseConn then topReleaseConn:Disconnect() end

		topMoveConn = UserInputService.InputChanged:Connect(function(moveInput)
			if moveInput.UserInputType == Enum.UserInputType.MouseMovement then
				local delta = moveInput.Position - dragStart
				mainFrame.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end)

		topReleaseConn = UserInputService.InputEnded:Connect(function(endInput)
			if endInput.UserInputType == Enum.UserInputType.MouseButton1 then
				if topMoveConn then topMoveConn:Disconnect(); topMoveConn = nil end
				if topReleaseConn then topReleaseConn:Disconnect(); topReleaseConn = nil end
			end
		end)
	end
end)

makeDraggable(spButton)

minimizeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	spButton.Visible = true
end)

closeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	spButton.Visible = false
end)

spButton.MouseButton1Click:Connect(function()
	if spButton:GetAttribute("WasClick") then
		spButton:SetAttribute("WasClick", false)
		spButton.Visible = false
		mainFrame.Visible = true
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
		if mainFrame.Visible then
			mainFrame.Visible = false
			spButton.Visible = false
		else
			spButton.Visible = false
			mainFrame.Visible = true
		end
	end
end)
