local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local PLACE_ID = game.PlaceId

-- UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DevMenuGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(310, 270)
mainFrame.Position = UDim2.fromScale(0.05, 0.3)
mainFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 32)
title.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
title.Text = "Меню"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.Parent = mainFrame

-- Вкладки
local tabs = {}
local pages = {}
local tabNames = { "Fly", "Сервери", "До гравця" }

local function switchTab(index)
	for i, page in ipairs(pages) do
		page.Visible = (i == index)
		tabs[i].BackgroundColor3 = (i == index)
			and Color3.fromRGB(50, 50, 62)
			or Color3.fromRGB(35, 35, 42)
	end
end

for i, name in ipairs(tabNames) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1 / #tabNames, 0, 0, 30)
	btn.Position = UDim2.new((i - 1) / #tabNames, 0, 0, 32)
	btn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
	btn.BorderSizePixel = 0
	btn.Text = name
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 12
	btn.Parent = mainFrame
	tabs[i] = btn

	local page = Instance.new("Frame")
	page.Size = UDim2.new(1, 0, 1, -62)
	page.Position = UDim2.fromOffset(0, 62)
	page.BackgroundTransparency = 1
	page.Visible = false
	page.Parent = mainFrame
	pages[i] = page

	btn.MouseButton1Click:Connect(function()
		switchTab(i)
	end)
end

-- === ВКЛАДКА 1: FLY ===
local flyToggleBtn = Instance.new("TextButton")
flyToggleBtn.Size = UDim2.new(0.85, 0, 0, 44)
flyToggleBtn.Position = UDim2.fromScale(0.075, 0.35)
flyToggleBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 60)
flyToggleBtn.Text = "Fly: ВИМК"
flyToggleBtn.TextColor3 = Color3.new(1, 1, 1)
flyToggleBtn.Font = Enum.Font.GothamBold
flyToggleBtn.TextSize = 14
flyToggleBtn.Parent = pages[1]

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
	if flying then stopFly() else startFly() end
end)

player.CharacterAdded:Connect(function()
	if flying then stopFly() end
end)

-- === ВКЛАДКА 2: СПИСОК СЕРВЕРІВ (до 100) ===
local refreshBtn = Instance.new("TextButton")
refreshBtn.Size = UDim2.new(0.92, 0, 0, 30)
refreshBtn.Position = UDim2.fromOffset(12, 8)
refreshBtn.BackgroundColor3 = Color3.fromRGB(55, 130, 210)
refreshBtn.Text = "Оновити список (до 100)"
refreshBtn.TextColor3 = Color3.new(1, 1, 1)
refreshBtn.Font = Enum.Font.GothamSemibold
refreshBtn.TextSize = 12
refreshBtn.Parent = pages[2]

local serverScroll = Instance.new("ScrollingFrame")
serverScroll.Size = UDim2.new(0.92, 0, 1, -48)
serverScroll.Position = UDim2.fromOffset(12, 44)
serverScroll.BackgroundColor3 = Color3.fromRGB(22, 22, 27)
serverScroll.BorderSizePixel = 0
serverScroll.ScrollBarThickness = 5
serverScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
serverScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
serverScroll.Parent = pages[2]

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 4)
listLayout.Parent = serverScroll

local function loadServers()
	for _, child in ipairs(serverScroll:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end

	refreshBtn.Text = "Завантаження..."
	local url = "https://games.roblox.com/v1/games/" .. PLACE_ID .. "/servers/Public?sortOrder=Asc&limit=100"

	local ok, raw = pcall(function()
		return game:HttpGet(url)
	end)
	refreshBtn.Text = "Оновити список (до 100)"

	if not ok then
		local errLabel = Instance.new("TextLabel")
		errLabel.Size = UDim2.new(1, 0, 0, 30)
		errLabel.BackgroundTransparency = 1
		errLabel.Text = "Помилка: HttpGet недоступний"
		errLabel.TextColor3 = Color3.fromRGB(230, 90, 90)
		errLabel.Font = Enum.Font.Gotham
		errLabel.TextSize = 12
		errLabel.Parent = serverScroll
		return
	end

	local decoded = HttpService:JSONDecode(raw)
	if not decoded or not decoded.data then return end

	for i, srv in ipairs(decoded.data) do
		local isCurrent = (srv.id == game.JobId)
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, -6, 0, 30)
		row.BackgroundColor3 = isCurrent
			and Color3.fromRGB(45, 75, 55)
			or Color3.fromRGB(38, 38, 46)
		row.BorderSizePixel = 0
		row.Text = string.format("#%d | %d/%d гравців | %d ms%s",
			i, srv.playing or 0, srv.maxPlayers or 0, srv.ping or 0, isCurrent and " (Ти тут)" or "")
		row.TextColor3 = Color3.new(1, 1, 1)
		row.Font = Enum.Font.Gotham
		row.TextSize = 11
		row.Parent = serverScroll

		if not isCurrent then
			row.MouseButton1Click:Connect(function()
				row.Text = "Телепортація..."
				TeleportService:TeleportToPlaceInstance(PLACE_ID, srv.id, player)
			end)
		end
	end
end

refreshBtn.MouseButton1Click:Connect(loadServers)

-- === ВКЛАДКА 3: ПРИЄДНАТИСЯ ДО ГРАВЦЯ ===
local inputBox = Instance.new("TextBox")
inputBox.Size = UDim2.new(0.85, 0, 0, 36)
inputBox.Position = UDim2.fromScale(0.075, 0.18)
inputBox.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
inputBox.BorderSizePixel = 0
inputBox.PlaceholderText = "Введи нік або UserId..."
inputBox.Text = ""
inputBox.TextColor3 = Color3.new(1, 1, 1)
inputBox.Font = Enum.Font.Gotham
inputBox.TextSize = 13
inputBox.ClearTextOnFocus = false
inputBox.Parent = pages[3]

local joinBtn = Instance.new("TextButton")
joinBtn.Size = UDim2.new(0.85, 0, 0, 38)
joinBtn.Position = UDim2.fromScale(0.075, 0.44)
joinBtn.BackgroundColor3 = Color3.fromRGB(60, 160, 95)
joinBtn.BorderSizePixel = 0
joinBtn.Text = "Приєднатися"
joinBtn.TextColor3 = Color3.new(1, 1, 1)
joinBtn.Font = Enum.Font.GothamBold
joinBtn.TextSize = 14
joinBtn.Parent = pages[3]

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.85, 0, 0, 28)
statusLabel.Position = UDim2.fromScale(0.075, 0.72)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = ""
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 210)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 12
statusLabel.Parent = pages[3]

local function setStatus(text, isOk)
	statusLabel.Text = text
	statusLabel.TextColor3 = isOk
		and Color3.fromRGB(100, 220, 130)
		or Color3.fromRGB(235, 100, 100)
end

joinBtn.MouseButton1Click:Connect(function()
	local input = string.gsub(inputBox.Text, "^%s*(.-)%s*$", "%1")
	if input == "" then
		setStatus("Введи нік або ID", false)
		return
	end

	setStatus("Пошук гравця...", true)

	local targetUserId = tonumber(input)
	if not targetUserId then
		local okId, resId = pcall(function()
			return Players:GetUserIdFromNameAsync(input)
		end)
		if not okId or not resId then
			setStatus("Гравця не знайдено", false)
			return
		end
		targetUserId = resId
	end

	if targetUserId == player.UserId then
		setStatus("Ти вже тут", false)
		return
	end

	local okPlace, sameServer, errMsg, placeId, jobId = pcall(function()
		return TeleportService:GetPlayerPlaceInstanceAsync(targetUserId)
	end)

	if not okPlace then
		setStatus("Не вдалося перевірити гравця", false)
		return
	end
	if sameServer then
		setStatus("Гравець уже на цьому сервері", false)
		return
	end
	if not placeId or not jobId or jobId == "" then
		setStatus("Гравець офлайн або доступ закрито", false)
		return
	end

	setStatus("Телепортація...", true)
	TeleportService:TeleportToPlaceInstance(placeId, jobId, player)
end)

switchTab(1)
