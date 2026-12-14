local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")

local LP = Players.LocalPlayer
local playerGui = LP:WaitForChild("PlayerGui")
local UIS = UserInputService

local function attach(UI)
	UI.setTitle("LUXURY MENU // MULTI-SCRIPT")

	local selectedPlayer = nil
	local savedPos = nil
	local savedFlingPos = nil

	local flyEnabled = false
	local freecamEnabled = false
	local noclipEnabled = false
	local infJumpEnabled = false
	local bunnyHopEnabled = false
	local wallClimbEnabled = false
	local lowGravEnabled = false
	local antiAfkEnabled = false
	local lockInsideEnabled = false
	local headSitEnabled = false
	local spectateEnabled = false
	local orbitEnabled = false
	local haloOrbitEnabled = false
	local flingSelectedEnabled = false
	local flingNearbyEnabled = false
	local orbitFlingEnabled = false
	local touchFlingEnabled = false
	local spinEnabled = false
	local shakeEnabled = false
	local bounceEnabled = false
	local discoEnabled = false
	local ghostEnabled = false
	local upsideDownEnabled = false
	local fovPulseEnabled = false

	local walkSpeedVal = 16
	local jumpPowerVal = 50
	local flySpeedVal = 70
	local orbitSpeedVal = 30
	local orbitRadiusVal = 4.5
	local spinSpeedVal = 60
	local flingRadius = 25
	local defaultGravity = workspace.Gravity
	local defaultFOV = workspace.CurrentCamera and workspace.CurrentCamera.FieldOfView or 70
	local freecamCF = CFrame.new()

	local function getHum(c) return c and c:FindFirstChildOfClass("Humanoid") end
	local function getRoot(c) return c and c:FindFirstChild("HumanoidRootPart") end

	local function setCharacterCanCollide(c, state)
		if not c then return end
		for _, p in ipairs(c:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
				p.CanCollide = state
			end
		end
	end

	local function applyStats()
		local h = getHum(LP.Character)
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
		if freecamEnabled or not cam then return end
		if spectateEnabled and selectedPlayer and selectedPlayer.Parent == Players and selectedPlayer.Character then
			local th = getHum(selectedPlayer.Character)
			if th then
				cam.CameraType = Enum.CameraType.Custom
				cam.CameraSubject = th
				return
			end
		end
		local myH = getHum(LP.Character)
		if myH then
			cam.CameraType = Enum.CameraType.Custom
			cam.CameraSubject = myH
		end
	end

	LP.Idled:Connect(function()
		if antiAfkEnabled then
			pcall(function()
				VirtualUser:CaptureController()
				VirtualUser:ClickButton2(Vector2.new())
			end)
		end
	end)

	UIS.JumpRequest:Connect(function()
		if infJumpEnabled then
			local h = getHum(LP.Character)
			if h and h.Health > 0 then
				h:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end)

	-- ================= MAIN (Target & Teleports) =================
	local targetLbl = UI.addLabel("MAIN", "Selected: None")

	UI.addPlayerList("MAIN", function(plr)
		selectedPlayer = plr
		targetLbl.Text = "   Selected: " .. (plr and plr.Name or "None")
		updateSpectate()
	end)

	UI.addButton("MAIN", "TP Inside Character", function()
		if not selectedPlayer or not selectedPlayer.Character then return end
		local r = getRoot(LP.Character)
		local tr = getRoot(selectedPlayer.Character)
		if r and tr then
			setCharacterCanCollide(LP.Character, false)
			r.CFrame = tr.CFrame
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
		end
	end)

	UI.addButton("MAIN", "TP Above Head", function()
		if not selectedPlayer or not selectedPlayer.Character then return end
		local r = getRoot(LP.Character)
		local tc = selectedPlayer.Character
		local head = tc:FindFirstChild("Head")
		local tr = getRoot(tc)
		if r and (head or tr) then
			local anchor = head and head.CFrame or tr.CFrame
			r.CFrame = CFrame.new(anchor.Position + Vector3.new(0, 3.5, 0)) * anchor.Rotation
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
		end
	end)

	UI.addButton("MAIN", "Lock Inside Character: OFF", function(btn)
		lockInsideEnabled = not lockInsideEnabled
		btn.Text = "   Lock Inside Character: " .. (lockInsideEnabled and "ON" or "OFF")
		if not lockInsideEnabled and not noclipEnabled then
			setCharacterCanCollide(LP.Character, true)
		end
	end)

	UI.addButton("MAIN", "Head Sit: OFF", function(btn)
		headSitEnabled = not headSitEnabled
		btn.Text = "   Head Sit: " .. (headSitEnabled and "ON" or "OFF")
		if not headSitEnabled then
			local h = getHum(LP.Character)
			if h then h.Sit = false end
		end
	end)

	UI.addButton("MAIN", "Spectate Target: OFF", function(btn)
		spectateEnabled = not spectateEnabled
		btn.Text = "   Spectate Target: " .. (spectateEnabled and "ON" or "OFF")
		updateSpectate()
	end)

	-- ================= MOVEMENT =================
	UI.addButton("MOVEMENT", "Fly: OFF", function(btn)
		flyEnabled = not flyEnabled
		btn.Text = "   Fly: " .. (flyEnabled and "ON" or "OFF")
	end)

	UI.addButton("MOVEMENT", "Freecam (Body Stays): OFF", function(btn)
		freecamEnabled = not freecamEnabled
		btn.Text = "   Freecam (Body Stays): " .. (freecamEnabled and "ON" or "OFF")
		local cam = workspace.CurrentCamera
		if freecamEnabled and cam then
			freecamCF = cam.CFrame
			cam.CameraType = Enum.CameraType.Scriptable
		elseif cam then
			cam.CameraType = Enum.CameraType.Custom
			updateSpectate()
		end
	end)

	UI.addButton("MOVEMENT", "Noclip: OFF", function(btn)
		noclipEnabled = not noclipEnabled
		btn.Text = "   Noclip: " .. (noclipEnabled and "ON" or "OFF")
		if not noclipEnabled and not lockInsideEnabled then
			setCharacterCanCollide(LP.Character, true)
		end
	end)

	UI.addButton("MOVEMENT", "Infinite Jump: OFF", function(btn)
		infJumpEnabled = not infJumpEnabled
		btn.Text = "   Infinite Jump: " .. (infJumpEnabled and "ON" or "OFF")
	end)

	UI.addButton("MOVEMENT", "Bunny Hop: OFF", function(btn)
		bunnyHopEnabled = not bunnyHopEnabled
		btn.Text = "   Bunny Hop: " .. (bunnyHopEnabled and "ON" or "OFF")
	end)

	UI.addButton("MOVEMENT", "Spider Wall Climb: OFF", function(btn)
		wallClimbEnabled = not wallClimbEnabled
		btn.Text = "   Spider Wall Climb: " .. (wallClimbEnabled and "ON" or "OFF")
	end)

	UI.addButton("MOVEMENT", "Low Gravity: OFF", function(btn)
		lowGravEnabled = not lowGravEnabled
		workspace.Gravity = lowGravEnabled and 45 or defaultGravity
		btn.Text = "   Low Gravity: " .. (lowGravEnabled and "ON" or "OFF")
	end)

	UI.addButton("MOVEMENT", "Save Position", function()
		local r = getRoot(LP.Character)
		if r then savedPos = r.CFrame end
	end)

	UI.addButton("MOVEMENT", "TP Saved Position", function()
		local r = getRoot(LP.Character)
		if r and savedPos then
			r.CFrame = savedPos
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
		end
	end)

	UI.addInput("MOVEMENT", "WalkSpeed (default 16)", "16", function(txt)
		local n = tonumber(txt)
		if n then walkSpeedVal = math.clamp(n, 0, 500); applyStats() end
	end)

	UI.addInput("MOVEMENT", "JumpPower (default 50)", "50", function(txt)
		local n = tonumber(txt)
		if n then jumpPowerVal = math.clamp(n, 0, 500); applyStats() end
	end)

	UI.addInput("MOVEMENT", "Fly / Freecam Speed (default 70)", "70", function(txt)
		local n = tonumber(txt)
		if n then flySpeedVal = math.clamp(n, 5, 500) end
	end)

	-- ================= VISUALS =================
	UI.addButton("VISUALS", "Local Ghost Body: OFF", function(btn)
		ghostEnabled = not ghostEnabled
		btn.Text = "   Local Ghost Body: " .. (ghostEnabled and "ON" or "OFF")
		if LP.Character then
			for _, p in ipairs(LP.Character:GetDescendants()) do
				if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
					p.LocalTransparencyModifier = ghostEnabled and 0.75 or 0
				end
			end
		end
	end)

	UI.addButton("VISUALS", "Disco Flash Body: OFF", function(btn)
		discoEnabled = not discoEnabled
		btn.Text = "   Disco Flash Body: " .. (discoEnabled and "ON" or "OFF")
	end)

	UI.addButton("VISUALS", "Camera FOV Pulse: OFF", function(btn)
		fovPulseEnabled = not fovPulseEnabled
		btn.Text = "   Camera FOV Pulse: " .. (fovPulseEnabled and "ON" or "OFF")
		if not fovPulseEnabled and workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView = defaultFOV
		end
	end)

	local bubbleBox = UI.addInput("VISUALS", "Local bubble text above target...", "", nil)
	UI.addButton("VISUALS", "Show Local Bubble Above Target", function()
		if not selectedPlayer or not selectedPlayer.Character then return end
		local head = selectedPlayer.Character:FindFirstChild("Head") or getRoot(selectedPlayer.Character)
		local msg = bubbleBox.Text
		if not head or msg == "" then return end

		local old = head:FindFirstChild("LocalBubbleGui")
		if old then old:Destroy() end

		local bb = Instance.new("BillboardGui")
		bb.Name = "LocalBubbleGui"
		bb.Adornee = head
		bb.Size = UDim2.new(0, 220, 0, 44)
		bb.StudsOffset = Vector3.new(0, 3, 0)
		bb.AlwaysOnTop = true
		bb.Parent = head

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundColor3 = Color3.fromRGB(16, 16, 22)
		lbl.BackgroundTransparency = 0.2
		lbl.TextColor3 = Color3.new(1, 1, 1)
		lbl.TextScaled = true
		lbl.Font = Enum.Font.GothamBold
		lbl.Text = msg
		lbl.Parent = bb

		task.delay(4, function()
			if bb and bb.Parent then bb:Destroy() end
		end)
	end)

	UI.addButton("VISUALS", "Trigger Jumpscare", function()
		local gui = playerGui:FindFirstChild("LuxuryScrollingMenu")
		if not gui then return end
		local old = gui:FindFirstChild("JSOverlay")
		if old then old:Destroy() end

		local f = Instance.new("Frame")
		f.Name = "JSOverlay"
		f.Size = UDim2.new(1, 0, 1, 0)
		f.BackgroundColor3 = Color3.new(0, 0, 0)
		f.ZIndex = 200
		f.Parent = gui

		local img = Instance.new("ImageLabel")
		img.Size = UDim2.new(1, 0, 1, 0)
		img.BackgroundTransparency = 1
		img.Image = "rbxassetid://152509638"
		img.ScaleType = Enum.ScaleType.Stretch
		img.ZIndex = 201
		img.Parent = f

		local snd = Instance.new("Sound")
		snd.SoundId = "rbxassetid://9125402735"
		snd.Volume = 4
		snd.Parent = f
		pcall(function() snd:Play() end)

		task.delay(1.3, function()
			if f and f.Parent then f:Destroy() end
		end)
	end)

	-- ================= MISC (Orbit, Fling & Trolls) =================
	UI.addButton("MISC", "Orbit Target: OFF", function(btn)
		orbitEnabled = not orbitEnabled
		btn.Text = "   Orbit Target: " .. (orbitEnabled and "ON" or "OFF")
	end)

	UI.addButton("MISC", "Halo Orbit Target: OFF", function(btn)
		haloOrbitEnabled = not haloOrbitEnabled
		btn.Text = "   Halo Orbit Target: " .. (haloOrbitEnabled and "ON" or "OFF")
	end)

	UI.addButton("MISC", "Collision Fling Selected: OFF", function(btn)
		flingSelectedEnabled = not flingSelectedEnabled
		btn.Text = "   Collision Fling Selected: " .. (flingSelectedEnabled and "ON" or "OFF")
		local r = getRoot(LP.Character)
		if flingSelectedEnabled and r then
			savedFlingPos = r.CFrame
		elseif not flingSelectedEnabled and r then
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			if savedFlingPos then r.CFrame = savedFlingPos; savedFlingPos = nil end
		end
	end)

	UI.addButton("MISC", "Collision Fling Nearby: OFF", function(btn)
		flingNearbyEnabled = not flingNearbyEnabled
		btn.Text = "   Collision Fling Nearby: " .. (flingNearbyEnabled and "ON" or "OFF")
		local r = getRoot(LP.Character)
		if flingNearbyEnabled and r then
			savedFlingPos = r.CFrame
		elseif not flingNearbyEnabled and r then
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			if savedFlingPos then r.CFrame = savedFlingPos; savedFlingPos = nil end
		end
	end)

	UI.addButton("MISC", "Orbit Fling Selected: OFF", function(btn)
		orbitFlingEnabled = not orbitFlingEnabled
		btn.Text = "   Orbit Fling Selected: " .. (orbitFlingEnabled and "ON" or "OFF")
	end)

	UI.addButton("MISC", "Touch Fling: OFF", function(btn)
		touchFlingEnabled = not touchFlingEnabled
		btn.Text = "   Touch Fling: " .. (touchFlingEnabled and "ON" or "OFF")
	end)

	UI.addButton("MISC", "Spin Troll: OFF", function(btn)
		spinEnabled = not spinEnabled
		btn.Text = "   Spin Troll: " .. (spinEnabled and "ON" or "OFF")
	end)

	UI.addButton("MISC", "Shake Troll: OFF", function(btn)
		shakeEnabled = not shakeEnabled
		btn.Text = "   Shake Troll: " .. (shakeEnabled and "ON" or "OFF")
	end)

	UI.addButton("MISC", "Bounce Troll: OFF", function(btn)
		bounceEnabled = not bounceEnabled
		btn.Text = "   Bounce Troll: " .. (bounceEnabled and "ON" or "OFF")
	end)

	UI.addButton("MISC", "Upside Down: OFF", function(btn)
		upsideDownEnabled = not upsideDownEnabled
		btn.Text = "   Upside Down: " .. (upsideDownEnabled and "ON" or "OFF")
	end)

	UI.addButton("MISC", "Anti-AFK: OFF", function(btn)
		antiAfkEnabled = not antiAfkEnabled
		btn.Text = "   Anti-AFK: " .. (antiAfkEnabled and "ON" or "OFF")
	end)

	UI.addInput("MISC", "Orbit Speed (1-10000)", "30", function(txt)
		local n = tonumber(txt)
		if n then orbitSpeedVal = math.clamp(n, 1, 10000) end
	end)

	UI.addInput("MISC", "Orbit Radius (1-50)", "4.5", function(txt)
		local n = tonumber(txt)
		if n then orbitRadiusVal = math.clamp(n, 1, 50) end
	end)

	-- ================= LOOP =================
	local angle = 0
	local nearbyIdx = 1

	RunService.Heartbeat:Connect(function(dt)
		local cam = workspace.CurrentCamera
		if fovPulseEnabled and cam then
			cam.FieldOfView = defaultFOV + math.sin(tick() * 8) * 18
		end

		if freecamEnabled and cam then
			local move = Vector3.zero
			if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
			if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.new(0, 1, 0) end
			if move.Magnitude > 0 then
				freecamCF = freecamCF + (move.Unit * flySpeedVal * dt)
			end
			cam.CFrame = freecamCF
		end

		local c = LP.Character
		local r = getRoot(c)
		local h = getHum(c)
		if not c or not r or not h or h.Health <= 0 then return end

		applyStats()

		if bunnyHopEnabled and h.MoveDirection.Magnitude > 0 and h.FloorMaterial ~= Enum.Material.Air then
			h:ChangeState(Enum.HumanoidStateType.Jumping)
		end

		if wallClimbEnabled and h.MoveDirection.Magnitude > 0 then
			local params = RaycastParams.new()
			params.FilterDescendantsInstances = {c}
			params.FilterType = Enum.RaycastFilterType.Exclude
			if workspace:Raycast(r.Position, r.CFrame.LookVector * 2.2, params) then
				r.AssemblyLinearVelocity = Vector3.new(r.AssemblyLinearVelocity.X, 32, r.AssemblyLinearVelocity.Z)
			end
		end

		if discoEnabled then
			local col = Color3.fromHSV((tick() * 1.5) % 1, 0.9, 1)
			for _, p in ipairs(c:GetDescendants()) do
				if p:IsA("BasePart") then p.Color = col end
			end
		end

		if noclipEnabled or lockInsideEnabled then
			setCharacterCanCollide(c, false)
		end

		if lockInsideEnabled and selectedPlayer and selectedPlayer.Character then
			local tr = getRoot(selectedPlayer.Character)
			if tr then
				r.CFrame = tr.CFrame
				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero
				return
			end
		end

		if (orbitEnabled or haloOrbitEnabled) and selectedPlayer and selectedPlayer.Character then
			local tc = selectedPlayer.Character
			local tr = getRoot(tc)
			local head = tc:FindFirstChild("Head")
			if tr then
				angle = (angle + orbitSpeedVal * dt * 0.35) % (math.pi * 20000)
				local base = (haloOrbitEnabled and head) and (head.Position + Vector3.new(0, 2.5, 0)) or tr.Position
				local rad = haloOrbitEnabled and math.min(orbitRadiusVal, 3) or orbitRadiusVal
				local off = Vector3.new(math.cos(angle) * rad, 0, math.sin(angle) * rad)
				r.CFrame = CFrame.new(base + off) * CFrame.Angles(0, angle * 2, 0)
				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero
				return
			end
		end

		if orbitFlingEnabled and selectedPlayer and selectedPlayer.Character then
			local tr = getRoot(selectedPlayer.Character)
			if tr then
				setCharacterCanCollide(c, true)
				angle = (angle + 35 * dt) % (math.pi * 200)
				r.CFrame = CFrame.new(tr.Position + Vector3.new(math.cos(angle) * 2.2, 0, math.sin(angle) * 2.2))
				r.AssemblyLinearVelocity = Vector3.new(0, 140, 0)
				r.AssemblyAngularVelocity = Vector3.new(9999, 9999, 9999)
				return
			end
		end

		if flingSelectedEnabled or flingNearbyEnabled then
			local targetRoot = nil
			if flingSelectedEnabled and selectedPlayer and selectedPlayer.Character then
				targetRoot = getRoot(selectedPlayer.Character)
			elseif flingNearbyEnabled then
				local list = {}
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= LP and p.Character then
						local tr = getRoot(p.Character)
						if tr and (tr.Position - r.Position).Magnitude <= flingRadius then
							table.insert(list, tr)
						end
					end
				end
				if #list > 0 then
					nearbyIdx = ((nearbyIdx - 1) % #list) + 1
					targetRoot = list[nearbyIdx]
					nearbyIdx += 1
				end
			end
			if targetRoot then
				setCharacterCanCollide(c, true)
				r.CFrame = CFrame.new(targetRoot.Position + Vector3.new(math.sin(tick() * 60), 0, math.cos(tick() * 60)))
				r.AssemblyLinearVelocity = Vector3.new(0, 150, 0)
				r.AssemblyAngularVelocity = Vector3.new(9999, 9999, 9999)
			end
			return
		end

		if touchFlingEnabled then
			r.AssemblyAngularVelocity = Vector3.new(0, 9999, 0)
		end

		if upsideDownEnabled then
			local _, yaw, _ = r.CFrame:ToEulerAnglesYXZ()
			r.CFrame = CFrame.new(r.Position) * CFrame.Angles(math.pi, yaw, 0)
		end

		if spinEnabled then
			r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(spinSpeedVal * dt * 60), 0)
		end

		if shakeEnabled then
			r.CFrame = r.CFrame + Vector3.new(math.random(-2, 2) * 0.35, 0, math.random(-2, 2) * 0.35)
		end

		if bounceEnabled and h.FloorMaterial ~= Enum.Material.Air then
			r.AssemblyLinearVelocity = Vector3.new(r.AssemblyLinearVelocity.X, 75, r.AssemblyLinearVelocity.Z)
		end

		if headSitEnabled and selectedPlayer and selectedPlayer.Character then
			local tr = getRoot(selectedPlayer.Character)
			local head = selectedPlayer.Character:FindFirstChild("Head")
			if tr then
				local base = head and head.Position or (tr.Position + Vector3.new(0, 2.5, 0))
				r.CFrame = CFrame.new(base + Vector3.new(0, 2.2, 0))
				r.AssemblyLinearVelocity = Vector3.zero
				h.Sit = true
			end
		end

		if flyEnabled and not headSitEnabled and cam then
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
end

return {
	attach = attach,
}
