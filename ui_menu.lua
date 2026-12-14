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
minimizeBtn.AutoButtonColor = false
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
closeBtn.AutoButtonColor = false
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
local sectionHeadersMap = {}
local orderMap = {}

local function bindScrollAutoSize(sf, layout)
	local function update()
		sf.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 28)
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(update)
	task.defer(update)
end

for _, catName in ipairs(categories) do
	orderMap[catName] = 1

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
	header.LayoutOrder = orderMap[catName]
	orderMap[catName] += 1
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
		local isSelected = (catName == name)
		TweenService:Create(tabBtn, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = isSelected and Color3.fromRGB(30, 32, 44) or Color3.fromRGB(14, 14, 19),
			TextColor3 = isSelected and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(145, 148, 165),
		}):Play()
	end
end

for i, catName in ipairs(categories) do
	local tab = Instance.new("TextButton")
	tab.Name = catName .. "Tab"
	tab.LayoutOrder = i
	tab.Size = UDim2.new(1, 0, 0, 36)
	tab.BackgroundColor3 = Color3.fromRGB(14, 14, 19)
	tab.BorderSizePixel = 0
	tab.Text = "    " .. catName
	tab.TextColor3 = Color3.fromRGB(145, 148, 165)
	tab.Font = Enum.Font.GothamSemibold
	tab.TextSize = 13
	tab.TextXAlignment = Enum.TextXAlignment.Left
	tab.AutoButtonColor = false
	tab.Parent = sideBar
	Instance.new("UICorner", tab).CornerRadius = UDim.new(0, 6)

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
Instance.new("UICorner", spButton).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", spButton).Color = Color3.fromRGB(185, 190, 208)

local topMoveConn, topReleaseConn
topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		local dragStart = input.Position
		local startPos = mainFrame.Position
		if topMoveConn then topMoveConn:Disconnect() end
		if topReleaseConn then topReleaseConn:Disconnect() end

		topMoveConn = UserInputService.InputChanged:Connect(function(moveInput)
			if moveInput.UserInputType == Enum.UserInputType.MouseMovement then
				local delta = moveInput.Position - dragStart
				mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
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

local spMoveConn, spReleaseConn
spButton.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		local dragStart = input.Position
		local startPos = spButton.Position
		local moved = false
		if spMoveConn then spMoveConn:Disconnect() end
		if spReleaseConn then spReleaseConn:Disconnect() end

		spMoveConn = UserInputService.InputChanged:Connect(function(moveInput)
			if moveInput.UserInputType == Enum.UserInputType.MouseMovement then
				local delta = moveInput.Position - dragStart
				if delta.Magnitude > 4 then moved = true end
				spButton.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end)

		spReleaseConn = UserInputService.InputEnded:Connect(function(endInput)
			if endInput.UserInputType == Enum.UserInputType.MouseButton1 then
				if spMoveConn then spMoveConn:Disconnect(); spMoveConn = nil end
				if spReleaseConn then spReleaseConn:Disconnect(); spReleaseConn = nil end
				if not moved then
					spButton:SetAttribute("WasClick", true)
				end
			end
		end)
	end
end)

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

local UI = {
	screenGui = screenGui,
	tabs = tabs,
	sectionHeaders = sectionHeadersMap,
}

function UI.setTitle(text)
	titleLabel.Text = tostring(text)
end

function UI.addLabel(catName, text)
	local sf = scrollFrames[catName]
	if not sf then return end
	local lbl = Instance.new("TextLabel")
	lbl.LayoutOrder = orderMap[catName]
	orderMap[catName] += 1
	lbl.Size = UDim2.new(0, 390, 0, 26)
	lbl.BackgroundTransparency = 1
	lbl.Text = "   " .. tostring(text)
	lbl.TextColor3 = Color3.fromRGB(190, 202, 235)
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 5
	lbl.Parent = sf
	return lbl
end

function UI.addButton(catName, text, onClick)
	local sf = scrollFrames[catName]
	if not sf then return end
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = orderMap[catName]
	orderMap[catName] += 1
	btn.Size = UDim2.new(0, 390, 0, 36)
	btn.BackgroundColor3 = Color3.fromRGB(22, 22, 31)
	btn.BorderSizePixel = 0
	btn.Text = "   " .. tostring(text)
	btn.TextColor3 = Color3.fromRGB(235, 238, 250)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.AutoButtonColor = false
	btn.ZIndex = 5
	btn.Parent = sf
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	local st = Instance.new("UIStroke")
	st.Color = Color3.fromRGB(70, 74, 92)
	st.Thickness = 1
	st.Parent = btn

	btn.MouseButton1Click:Connect(function()
		if onClick then onClick(btn) end
	end)
	return btn
end

function UI.styleToggle(btn, active)
	btn.BackgroundColor3 = active and Color3.fromRGB(34, 36, 50) or Color3.fromRGB(18, 18, 25)
	btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 208, 222)
	local st = btn:FindFirstChildOfClass("UIStroke")
	if st then
		st.Color = active and Color3.fromRGB(210, 215, 235) or Color3.fromRGB(55, 58, 72)
	end
end

function UI.addInput(catName, placeholder, defaultText, onFocusLost)
	local sf = scrollFrames[catName]
	if not sf then return end
	local box = Instance.new("TextBox")
	box.LayoutOrder = orderMap[catName]
	orderMap[catName] += 1
	box.Size = UDim2.new(0, 390, 0, 34)
	box.BackgroundColor3 = Color3.fromRGB(13, 13, 19)
	box.BorderSizePixel = 0
	box.PlaceholderText = placeholder or ""
	box.PlaceholderColor3 = Color3.fromRGB(120, 124, 142)
	box.Text = defaultText or ""
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.Font = Enum.Font.GothamMedium
	box.TextSize = 12
	box.ClearTextOnFocus = false
	box.ZIndex = 5
	box.Parent = sf
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)
	local st = Instance.new("UIStroke")
	st.Color = Color3.fromRGB(65, 68, 85)
	st.Thickness = 1
	st.Parent = box

	if onFocusLost then
		box.FocusLost:Connect(function()
			onFocusLost(box.Text)
		end)
	end
	return box
end

function UI.addPlayerList(catName, searchBox, getSelected, onSelect)
	local sf = scrollFrames[catName]
	if not sf then return end

	local holder = Instance.new("Frame")
	holder.Name = "PlayerResultsHolder"
	holder.LayoutOrder = orderMap[catName]
	orderMap[catName] += 1
	holder.Size = UDim2.new(0, 390, 0, 10)
	holder.BackgroundTransparency = 1
	holder.ZIndex = 5
	holder.Parent = sf

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = holder

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		holder.Size = UDim2.new(0, 390, 0, layout.AbsoluteContentSize.Y)
	end)

	local function refresh()
		for _, ch in ipairs(holder:GetChildren()) do
			if not ch:IsA("UIListLayout") then
				ch:Destroy()
			end
		end

		local query = string.lower((searchBox and searchBox.Text) or "")
		local currentSel = getSelected and getSelected() or nil
		local idx = 0

		for _, plr in ipairs(Players:GetPlayers()) do
			local nameMatch = string.find(string.lower(plr.Name), query, 1, true) ~= nil
			local dispMatch = string.find(string.lower(plr.DisplayName), query, 1, true) ~= nil
			if query == "" or nameMatch or dispMatch then
				idx += 1
				local isSel = (currentSel == plr)

				local row = Instance.new("TextButton")
				row.Name = "PlayerRow_" .. plr.UserId
				row.LayoutOrder = idx
				row.Size = UDim2.new(0, 390, 0, 44)
				row.BackgroundColor3 = isSel and Color3.fromRGB(36, 38, 54) or Color3.fromRGB(16, 16, 22)
				row.BorderSizePixel = 0
				row.Text = ""
				row.AutoButtonColor = false
				row.ZIndex = 6
				row.Parent = holder
				Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

				local rStroke = Instance.new("UIStroke")
				rStroke.Color = isSel and Color3.fromRGB(215, 220, 240) or Color3.fromRGB(50, 52, 66)
				rStroke.Thickness = 1
				rStroke.Parent = row

				local thumb = Instance.new("ImageLabel")
				thumb.Name = "SkinThumb"
				thumb.Size = UDim2.new(0, 34, 0, 34)
				thumb.Position = UDim2.new(0, 5, 0.5, -17)
				thumb.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
				thumb.BorderSizePixel = 0
				thumb.ZIndex = 7
				thumb.Parent = row
				Instance.new("UICorner", thumb).CornerRadius = UDim.new(0, 6)

				task.spawn(function()
					local ok, content = pcall(function()
						return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
					end)
					if ok and content and thumb.Parent then
						thumb.Image = content
					end
				end)

				local nameLbl = Instance.new("TextLabel")
				nameLbl.Size = UDim2.new(1, -48, 1, 0)
				nameLbl.Position = UDim2.new(0, 45, 0, 0)
				nameLbl.BackgroundTransparency = 1
				nameLbl.Text = plr.DisplayName .. " (@" .. plr.Name .. ")"
				nameLbl.TextColor3 = Color3.fromRGB(240, 242, 250)
				nameLbl.Font = Enum.Font.GothamSemibold
				nameLbl.TextSize = 12
				nameLbl.TextXAlignment = Enum.TextXAlignment.Left
				nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
				nameLbl.ZIndex = 7
				nameLbl.Parent = row

				row.MouseButton1Click:Connect(function()
					if onSelect then onSelect(plr) end
					refresh()
				end)
			end
		end
	end

	if searchBox then
		searchBox:GetPropertyChangedSignal("Text"):Connect(refresh)
	end
	Players.PlayerAdded:Connect(refresh)
	Players.PlayerRemoving:Connect(function(plr)
		if getSelected and getSelected() == plr and onSelect then
			onSelect(nil)
		end
		refresh()
	end)
	refresh()

	return refresh
end

return UI
