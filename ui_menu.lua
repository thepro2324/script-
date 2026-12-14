local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local existingGui = playerGui:FindFirstChild("LuxuryScrollingMenu")
if existingGui then
	existingGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "LuxuryScrollingMenu"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 580, 0, 360)
mainFrame.Position = UDim2.new(0.5, -290, 0.5, -180)
mainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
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
titleLabel.Size = UDim2.new(1, -130, 1, 0)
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

local divider = Instance.new("Frame")
divider.Name = "Divider"
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.new(0, 12, 0, 46)
divider.BackgroundColor3 = Color3.fromRGB(45, 47, 58)
divider.BorderSizePixel = 0
divider.Parent = mainFrame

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

local contentHost = Instance.new("Frame")
contentHost.Name = "ContentHost"
contentHost.Size = UDim2.new(1, -197, 1, -66)
contentHost.Position = UDim2.new(0, 185, 0, 54)
contentHost.BackgroundTransparency = 1
contentHost.Parent = mainFrame

local categories = { "MAIN", "VISUALS", "MOVEMENT", "MISC" }
local tabs = {}
local scrollFrames = {}
local orderByCat = {}

local function bindCanvasSize(scrollFrame, listLayout, padTop, padBottom)
	local function updateCanvas()
		local totalHeight = listLayout.AbsoluteContentSize.Y + padTop + padBottom
		scrollFrame.CanvasSize = UDim2.new(0, 0, 0, math.max(0, totalHeight))
	end

	listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)
	task.defer(updateCanvas)
end

for _, catName in ipairs(categories) do
	orderByCat[catName] = 1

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
	headerLine.LayoutOrder = orderByCat[catName]
	orderByCat[catName] += 1
	headerLine.Size = UDim2.new(1, 0, 0, 24)
	headerLine.BackgroundTransparency = 1
	headerLine.Text = catName .. " // CONTROLS"
	headerLine.TextColor3 = Color3.fromRGB(235, 238, 248)
	headerLine.Font = Enum.Font.GothamBold
	headerLine.TextSize = 13
	headerLine.TextXAlignment = Enum.TextXAlignment.Left
	headerLine.Parent = scrollFrame

	scrollFrames[catName] = scrollFrame
end

local activeCategory = nil

local function selectCategory(name)
	if activeCategory == name then return end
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

-- API לבניית פקדים דינמית מתוך קובץ הפיצ'רים
local UI = {}

function UI.setTitle(text)
	titleLabel.Text = tostring(text)
end

function UI.addLabel(catName, text)
	local sf = scrollFrames[catName]
	if not sf then return end
	local lbl = Instance.new("TextLabel")
	lbl.LayoutOrder = orderByCat[catName]
	orderByCat[catName] += 1
	lbl.Size = UDim2.new(1, 0, 0, 26)
	lbl.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
	lbl.BorderSizePixel = 0
	lbl.Text = "   " .. tostring(text)
	lbl.TextColor3 = Color3.fromRGB(190, 198, 220)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = sf
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = lbl
	return lbl
end

function UI.addButton(catName, text, callback)
	local sf = scrollFrames[catName]
	if not sf then return end
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = orderByCat[catName]
	orderByCat[catName] += 1
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundColor3 = Color3.fromRGB(18, 18, 25)
	btn.BorderSizePixel = 0
	btn.Text = "   " .. tostring(text)
	btn.TextColor3 = Color3.fromRGB(235, 238, 248)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.AutoButtonColor = false
	btn.Parent = sf

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = btn

	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(45, 48, 62)
	s.Thickness = 1
	s.Parent = btn

	btn.MouseButton1Click:Connect(function()
		if callback then callback(btn) end
	end)
	return btn
end

function UI.addInput(catName, placeholder, defaultText, onEnter)
	local sf = scrollFrames[catName]
	if not sf then return end
	local box = Instance.new("TextBox")
	box.LayoutOrder = orderByCat[catName]
	orderByCat[catName] += 1
	box.Size = UDim2.new(1, 0, 0, 32)
	box.BackgroundColor3 = Color3.fromRGB(12, 12, 17)
	box.BorderSizePixel = 0
	box.Text = defaultText or ""
	box.PlaceholderText = placeholder or ""
	box.PlaceholderColor3 = Color3.fromRGB(120, 125, 145)
	box.TextColor3 = Color3.fromRGB(240, 242, 250)
	box.ClearTextOnFocus = false
	box.Font = Enum.Font.GothamMedium
	box.TextSize = 12
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.Parent = sf

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = box

	local s = Instance.new("UIStroke")
	s.Color = Color3.fromRGB(52, 56, 72)
	s.Thickness = 1
	s.Parent = box

	if onEnter then
		box.FocusLost:Connect(function()
			onEnter(box.Text, box)
		end)
	end
	return box
end

function UI.addPlayerList(catName, onSelect)
	local sf = scrollFrames[catName]
	if not sf then return end

	local searchBox = UI.addInput(catName, "Search player name...", "", nil)

	local holder = Instance.new("ScrollingFrame")
	holder.LayoutOrder = orderByCat[catName]
	orderByCat[catName] += 1
	holder.Size = UDim2.new(1, 0, 0, 110)
	holder.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
	holder.BorderSizePixel = 0
	holder.ScrollBarThickness = 4
	holder.CanvasSize = UDim2.new(0, 0, 0, 0)
	holder.Parent = sf

	local hc = Instance.new("UICorner")
	hc.CornerRadius = UDim.new(0, 6)
	hc.Parent = holder

	local ll = Instance.new("UIListLayout")
	ll.Padding = UDim.new(0, 4)
	ll.Parent = holder

	local selected = nil

	local function rebuild()
		for _, ch in ipairs(holder:GetChildren()) do
			if ch:IsA("TextButton") then ch:Destroy() end
		end
		local q = string.lower(searchBox.Text)
		local count = 0
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player then
				if q == "" or string.find(string.lower(plr.Name), q, 1, true) or string.find(string.lower(plr.DisplayName), q, 1, true) then
					count += 1
					local item = Instance.new("TextButton")
					item.Size = UDim2.new(1, -6, 0, 24)
					item.BackgroundColor3 = (selected == plr) and Color3.fromRGB(36, 42, 62) or Color3.fromRGB(18, 18, 24)
					item.TextColor3 = Color3.new(1, 1, 1)
					item.Font = Enum.Font.GothamMedium
					item.TextSize = 11
					item.TextXAlignment = Enum.TextXAlignment.Left
					item.Text = "   " .. plr.Name .. (plr.DisplayName ~= plr.Name and (" (" .. plr.DisplayName .. ")") or "")
					item.Parent = holder
					local ic = Instance.new("UICorner")
					ic.CornerRadius = UDim.new(0, 5)
					ic.Parent = item

					item.MouseButton1Click:Connect(function()
						selected = plr
						if onSelect then onSelect(plr) end
						rebuild()
					end)
				end
			end
		end
		holder.CanvasSize = UDim2.new(0, 0, 0, count * 28)
	end

	searchBox:GetPropertyChangedSignal("Text"):Connect(rebuild)
	Players.PlayerAdded:Connect(rebuild)
	Players.PlayerRemoving:Connect(function(plr)
		if selected == plr then
			selected = nil
			if onSelect then onSelect(nil) end
		end
		rebuild()
	end)
	rebuild()
end

return UI
