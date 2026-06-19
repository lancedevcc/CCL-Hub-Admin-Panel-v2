local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer

--------------------------------------------------
-- ADMINS
--------------------------------------------------

local ADMINS = {
	[10416579445] = true,
}

if not ADMINS[LocalPlayer.UserId] then
	return
end

--------------------------------------------------
-- HELPERS
--------------------------------------------------

local Character, Humanoid, RootPart

local function UpdateCharacter(char)
	Character = char
	Humanoid = char:WaitForChild("Humanoid")
	RootPart = char:WaitForChild("HumanoidRootPart")
end

UpdateCharacter(LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait())
LocalPlayer.CharacterAdded:Connect(UpdateCharacter)

local function FindPlayer(name)
	if not name then return nil end
	name = string.lower(name)
	for _, plr in ipairs(Players:GetPlayers()) do
		if string.sub(string.lower(plr.Name), 1, #name) == name then
			return plr
		end
	end
end

local function Notify(msg)
	print("[ADMIN] " .. msg)
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "Admin Panel",
			Text = msg,
			Duration = 3,
		})
	end)
end

--------------------------------------------------
-- GUI
--------------------------------------------------

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AdminPanel"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 340, 0, 46)
Frame.Position = UDim2.new(0.5, -170, 0, 16)
Frame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
Frame.BorderSizePixel = 0
Frame.Visible = false
Frame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = Frame

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(60, 60, 60)
UIStroke.Thickness = 1
UIStroke.Parent = Frame

local TextBox = Instance.new("TextBox")
TextBox.Size = UDim2.new(1, -16, 1, -12)
TextBox.Position = UDim2.new(0, 8, 0, 6)
TextBox.BackgroundTransparency = 1
TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
TextBox.PlaceholderText = "Type a command... (e.g. ;fling bob)"
TextBox.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
TextBox.Text = ""
TextBox.Font = Enum.Font.GothamMedium
TextBox.TextSize = 14
TextBox.TextXAlignment = Enum.TextXAlignment.Left
TextBox.ClearTextOnFocus = true
TextBox.Parent = Frame

-- Toggle open/close with Right Shift
local PanelOpen = false

local function TogglePanel()
	PanelOpen = not PanelOpen
	Frame.Visible = PanelOpen
	if PanelOpen then
		TextBox:CaptureFocus()
	else
		TextBox:ReleaseFocus()
		TextBox.Text = ""
	end
end

UIS.InputBegan:Connect(function(input, gpe)
	if input.KeyCode == Enum.KeyCode.RightShift then
		TogglePanel()
	end
end)

-- Run command when Enter is pressed
TextBox.FocusLost:Connect(function(enterPressed)
	if enterPressed and TextBox.Text ~= "" then
		local msg = TextBox.Text
		TextBox.Text = ""
		Frame.Visible = false
		PanelOpen = false
		-- Small delay so the panel closes before the command runs
		task.spawn(function()
			Command(msg)
		end)
	else
		-- Closed without entering, just hide
		Frame.Visible = false
		PanelOpen = false
		TextBox.Text = ""
	end
end)

--------------------------------------------------
-- NOCLIP
--------------------------------------------------

local Noclip = false

RunService.Stepped:Connect(function()
	if not Noclip or not Character then return end
	for _, v in ipairs(Character:GetDescendants()) do
		if v:IsA("BasePart") then
			v.CanCollide = false
		end
	end
end)

--------------------------------------------------
-- FLY
--------------------------------------------------

local Flying = false
local FlySpeed = 80
local BG, BV
local Control = { F=0, B=0, L=0, R=0, U=0, D=0 }

UIS.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.W then Control.F = 1 end
	if input.KeyCode == Enum.KeyCode.S then Control.B = 1 end
	if input.KeyCode == Enum.KeyCode.A then Control.L = 1 end
	if input.KeyCode == Enum.KeyCode.D then Control.R = 1 end
	if input.KeyCode == Enum.KeyCode.Space then Control.U = 1 end
	if input.KeyCode == Enum.KeyCode.LeftControl then Control.D = 1 end
end)

UIS.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.W then Control.F = 0 end
	if input.KeyCode == Enum.KeyCode.S then Control.B = 0 end
	if input.KeyCode == Enum.KeyCode.A then Control.L = 0 end
	if input.KeyCode == Enum.KeyCode.D then Control.R = 0 end
	if input.KeyCode == Enum.KeyCode.Space then Control.U = 0 end
	if input.KeyCode == Enum.KeyCode.LeftControl then Control.D = 0 end
end)

local FlyConnection

local function StartFly()
	if Flying or not RootPart then return end
	Flying = true

	BG = Instance.new("BodyGyro")
	BG.P = 90000
	BG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
	BG.CFrame = RootPart.CFrame
	BG.Parent = RootPart

	BV = Instance.new("BodyVelocity")
	BV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	BV.Parent = RootPart

	FlyConnection = RunService.RenderStepped:Connect(function()
		if not Flying or not RootPart then return end
		local Cam = workspace.CurrentCamera
		BG.CFrame = Cam.CFrame
		local Direction =
			(Cam.CFrame.LookVector * (Control.F - Control.B))
			+ (Cam.CFrame.RightVector * (Control.R - Control.L))
			+ (Vector3.new(0, 1, 0) * (Control.U - Control.D))
		BV.Velocity = Direction * FlySpeed
	end)
end

local function StopFly()
	Flying = false
	if FlyConnection then FlyConnection:Disconnect() FlyConnection = nil end
	if BG then BG:Destroy() BG = nil end
	if BV then BV:Destroy() BV = nil end
end

--------------------------------------------------
-- SPECTATE
--------------------------------------------------

local Camera = workspace.CurrentCamera
local Spectating = false

local function SpectatePlayer(name)
	local Target = FindPlayer(name)
	if not Target or not Target.Character then return end
	local Hum = Target.Character:FindFirstChildOfClass("Humanoid")
	if Hum then
		Camera.CameraSubject = Hum
		Spectating = true
	end
end

local function Unspectate()
	if Humanoid then
		Camera.CameraSubject = Humanoid
		Spectating = false
	end
end

--------------------------------------------------
-- TELEPORT
--------------------------------------------------

local function TeleportToPlayer(name)
	local Target = FindPlayer(name)
	if not Target or not Target.Character then return end
	local TargetRoot = Target.Character:FindFirstChild("HumanoidRootPart")
	if not TargetRoot then return end
	RootPart.CFrame = TargetRoot.CFrame + Vector3.new(0, 3, 0)
end

--------------------------------------------------
-- FLING
--------------------------------------------------

local FlingActive = false

local function FlingPlayer(name, power)
	local Target = FindPlayer(name)
	if not Target or not Target.Character then
		Notify("Player not found!")
		return
	end
	if FlingActive then return end
	FlingActive = true

	power = power or 1

	local WasFlying = Flying
	if WasFlying then StopFly() end

	local WasSpectating = Spectating
	if WasSpectating then Unspectate() end

	local OldSpeed = Humanoid.WalkSpeed
	local OldJump = Humanoid.JumpPower
	Humanoid.WalkSpeed = 0
	Humanoid.JumpPower = 0

	local WasNoclip = Noclip
	Noclip = false

	local FlingBV = Instance.new("BodyVelocity")
	FlingBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	FlingBV.Velocity = Vector3.new(0, 0, 0)
	FlingBV.Parent = RootPart

	local slams = power == 1 and 30 or 60

	for i = 1, slams do
		if not FlingActive then break end

		local TargetRoot = Target.Character and Target.Character:FindFirstChild("HumanoidRootPart")
		if not TargetRoot then break end

		local angle = (i / slams) * math.pi * 8
		local offset = Vector3.new(math.cos(angle) * 2, 0.5, math.sin(angle) * 2)
		RootPart.CFrame = CFrame.new(TargetRoot.Position + offset)

		local dir = (TargetRoot.Position - RootPart.Position).Unit
		FlingBV.Velocity = dir * (600 * power)

		task.wait(0.04)
	end

	FlingBV.Velocity = Vector3.new(0, 0, 0)
	task.wait(0.05)
	FlingBV:Destroy()

	Noclip = WasNoclip
	Humanoid.WalkSpeed = OldSpeed
	Humanoid.JumpPower = OldJump
	FlingActive = false

	if WasFlying then StartFly() end
	if WasSpectating and Target and Target.Character then
		SpectatePlayer(Target.Name)
	end

	Notify("Flung " .. Target.Name .. "!")
end

--------------------------------------------------
-- SPIN
--------------------------------------------------

local SpinActive = {}

local function SpinPlayer(name)
	local Target = FindPlayer(name)
	if not Target or not Target.Character then return end
	if SpinActive[Target.UserId] then return end
	SpinActive[Target.UserId] = true

	local WasFlying = Flying
	if WasFlying then StopFly() end

	local WasSpectating = Spectating
	if WasSpectating then Unspectate() end

	local WasNoclip = Noclip
	Noclip = false

	local OldSpeed = Humanoid.WalkSpeed
	Humanoid.WalkSpeed = 0

	local SpinBV = Instance.new("BodyVelocity")
	SpinBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	SpinBV.Velocity = Vector3.new(0, 0, 0)
	SpinBV.Parent = RootPart

	local angle = 0
	local radius = 2.5

	task.spawn(function()
		while SpinActive[Target.UserId] do
			local TargetRoot = Target.Character and Target.Character:FindFirstChild("HumanoidRootPart")
			if not TargetRoot then break end

			angle = angle + 0.4
			local x = math.cos(angle) * radius
			local z = math.sin(angle) * radius
			local orbitPos = TargetRoot.Position + Vector3.new(x, 0.5, z)

			local dir = (orbitPos - RootPart.Position)
			SpinBV.Velocity = dir * 40
			RootPart.CFrame = CFrame.new(orbitPos, TargetRoot.Position)

			task.wait(0.04)
		end

		SpinBV.Velocity = Vector3.new(0, 0, 0)
		task.wait(0.05)
		SpinBV:Destroy()

		Noclip = WasNoclip
		Humanoid.WalkSpeed = OldSpeed

		if WasFlying then StartFly() end
		if WasSpectating and Target and Target.Character then
			SpectatePlayer(Target.Name)
		end

		Notify("Stopped spinning")
	end)

	Notify("Spinning around " .. Target.Name .. " — type unspin " .. Target.Name .. " to stop")
end

local function UnspinPlayer(name)
	local Target = FindPlayer(name)
	if not Target then return end
	SpinActive[Target.UserId] = false
end

--------------------------------------------------
-- COMMANDS
-- Note: prefix is optional when using the GUI box
-- so both ";fling bob" and "fling bob" both work
--------------------------------------------------

local PREFIX = ";"

function Command(msg)
	-- Strip prefix if present so GUI works without typing ;
	local stripped = msg
	if string.sub(msg, 1, 1) == PREFIX then
		stripped = string.sub(msg, 2)
	end

	local Args = string.split(stripped, " ")
	local Cmd = string.lower(Args[1])

	if Cmd == "fly" then
		StartFly()
	elseif Cmd == "unfly" then
		StopFly()
	elseif Cmd == "noclip" then
		Noclip = true
	elseif Cmd == "clip" then
		Noclip = false
	elseif Cmd == "tp" then
		TeleportToPlayer(Args[2])
	elseif Cmd == "goto" then
		TeleportToPlayer(Args[2])
	elseif Cmd == "view" then
		SpectatePlayer(Args[2])
	elseif Cmd == "unview" then
		Unspectate()
	elseif Cmd == "ws" then
		local Speed = tonumber(Args[2])
		if Speed and Humanoid then Humanoid.WalkSpeed = Speed end
	elseif Cmd == "jp" then
		local Power = tonumber(Args[2])
		if Power and Humanoid then Humanoid.JumpPower = Power end
	elseif Cmd == "fs" then
		local Speed = tonumber(Args[2])
		if Speed then FlySpeed = Speed end
	elseif Cmd == "sit" then
		if Humanoid then Humanoid.Sit = true end
	elseif Cmd == "jump" then
		if Humanoid then Humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
	elseif Cmd == "resetws" then
		if Humanoid then Humanoid.WalkSpeed = 16 end
	elseif Cmd == "resetjp" then
		if Humanoid then Humanoid.JumpPower = 50 end
	elseif Cmd == "coords" then
		if RootPart then print(RootPart.Position) end
	elseif Cmd == "rejoin" then
		TeleportService:Teleport(game.PlaceId, LocalPlayer)
	elseif Cmd == "fling" then
		task.spawn(FlingPlayer, Args[2], 1)
	elseif Cmd == "yeet" then
		task.spawn(FlingPlayer, Args[2], 4)
	elseif Cmd == "spin" then
		SpinPlayer(Args[2])
	elseif Cmd == "unspin" then
		UnspinPlayer(Args[2])
	elseif Cmd == "cmds" then
		print([[
All commands work with or without the ; prefix, both in chat and in the GUI panel (Right Shift).

fly / unfly / fs <speed>
noclip / clip
tp <player> / goto <player>
view <player> / unview
ws <number> / jp <number>
resetws / resetjp
sit / jump
coords / rejoin
fling <player>
yeet <player>
spin <player> / unspin <player>
cmds
		]])
	end
end

--------------------------------------------------
-- CHAT LISTENER
--------------------------------------------------

LocalPlayer.Chatted:Connect(Command)

Notify("Troll Admin Loaded!")
Notify("Right Shift to open panel")
