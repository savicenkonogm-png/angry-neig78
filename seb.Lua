local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DevMenuGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(260, 190)
mainFrame.Position = UDim2.fromScale(0.05, 0.35)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
title.Text = "Меню гри"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = mainFrame

local tabFlyBtn = Instance.new("TextButton")
tabFlyBtn.Size = UDim2.new(0.5, 0, 0, 30)
tabFlyBtn.Position = UDim2.fromOffset(0, 32)
tabFlyBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
tabFlyBtn.Text = "Fly"
tabFlyBtn.TextColor3 = Color3.new(1, 1, 1)
tabFlyBtn.Font = Enum.Font.GothamSemibold
tabFlyBtn.TextSize = 13
tabFlyBtn.Parent = mainFrame

local tabServerBtn = Instance.new("TextButton")
tabServerBtn.Size = UDim2.new(0.5, 0, 0, 30)
tabServerBtn.Position = UDim2.new(0.5, 0, 0, 32)
tabServerBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
tabServerBtn.Text = "Сервери"
tabServerBtn.TextColor3 = Color3.new(1, 1, 1)
tabServerBtn.Font = Enum.Font.GothamSemibold
tabServerBtn.TextSize = 13
tabServerBtn.Parent = mainFrame

local flyPage = Instance.new("Frame")
flyPage.Size = UDim2.new(1, 0, 1, -62)
flyPage.Position = UDim2.fromOffset(0, 62)
flyPage.BackgroundTransparency = 1
flyPage.Parent = mainFrame

local serverPage = Instance.new("Frame")
serverPage.Size = UDim2.new(1, 0, 1, -62)
serverPage.Position = UDim2.fromOffset(0, 62)
serverPage.BackgroundTransparency = 1
serverPage.Visible = false
serverPage.Parent = mainFrame

tabFlyBtn.MouseButton1Click:Connect(function()
	flyPage.Visible = true
	serverPage.Visible = false
	tabFlyBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	tabServerBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
end)

tabServerBtn.MouseButton1Click:Connect(function()
	flyPage.Visible = false
	serverPage.Visible = true
	tabServerBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	tabFlyBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
end)

local flyToggleBtn = Instance.new("TextButton")
flyToggleBtn.Size = UDim2.new(0.85, 0, 0, 42)
flyToggleBtn.Position = UDim2.fromScale(0.075, 0.28)
flyToggleBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
flyToggleBtn.Text = "Fly: ВИМК"
flyToggleBtn.TextColor3 = Color3.new(1, 1, 1)
flyToggleBtn.Font = Enum.Font.GothamBold
flyToggleBtn.TextSize = 14
flyToggleBtn.Parent = flyPage

local smallServerBtn = Instance.new("TextButton")
smallServerBtn.Size = UDim2.new(0.85, 0, 0, 42)
smallServerBtn.Position = UDim2.fromScale(0.075, 0.28)
smallServerBtn.BackgroundColor3 = Color3.fromRGB(55, 130, 210)
smallServerBtn.Text = "Інший сервер"
smallServerBtn.TextColor3 = Color3.new(1, 1, 1)
smallServerBtn.Font = Enum.Font.GothamBold
smallServerBtn.TextSize = 14
smallServerBtn.Parent = serverPage

smallServerBtn.MouseButton1Click:Connect(function()
	smallServerBtn.Text = "Телепорт..."
	TeleportService:Teleport(game.PlaceId)
end)

-- Fly
local flying = false
local flySpeed = 60
local flyConn, attachment, linearVel, alignOri

local function stopFly()
	flying = false
	flyToggleBtn.Text = "Fly: ВИМК"
	flyToggleBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)

	if flyConn then flyConn:Disconnect() flyConn = nil end
	if linearVel then linearVel:Destroy() linearVel = nil end
	if alignOri then alignOri:Destroy() alignOri = nil end
	if attachment then attachment:Destroy() attachment = nil end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end

local function startFly()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end

	flying = true
	flyToggleBtn.Text = "Fly: УВІМК"
	flyToggleBtn.BackgroundColor3 = Color3.fromRGB(60, 170, 90)
	hum.PlatformStand = true

	attachment = Instance.new("Attachment", root)

	linearVel = Instance.new("LinearVelocity", root)
	linearVel.Attachment0 = attachment
	linearVel.MaxForce = math.huge
	linearVel.VectorVelocity = Vector3.zero

	alignOri = Instance.new("AlignOrientation", root)
	alignOri.Attachment0 = attachment
	alignOri.Mode = Enum.OrientationAlignmentMode.OneAttachment
	alignOri.RigidityEnabled = true
	alignOri.CFrame = camera.CFrame

	flyConn = RunService.RenderStepped:Connect(function()
		if not flying or not root.Parent then
			stopFly()
			return
		end

		local dir = Vector3.zero
		local camCF = camera.CFrame

		if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camCF.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camCF.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camCF.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camCF.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end

		if dir.Magnitude > 0 then
			dir = dir.Unit * flySpeed
		end

		linearVel.VectorVelocity = dir
		alignOri.CFrame = camCF
	end)
end

flyToggleBtn.MouseButton1Click:Connect(function()
	if flying then
		stopFly()
	else
		startFly()
	end
end)

player.CharacterAdded:Connect(function()
	if flying then stopFly() end
end)
