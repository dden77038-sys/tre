--// STAR TRAIL HUB
--// Для собственной игры в Roblox Studio

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer

--========================
-- НАСТРОЙКИ
--========================

local Enabled = true

local SpawnDelay = 0.055
local StarLifeTime = 0.85
local MaxStars = 80

local StarSizeMin = 0.07
local StarSizeMax = 0.16

local DropHeight = 3.5
local DropDistance = 2.5

--========================
-- GUI HUB
--========================

local Gui = Instance.new("ScreenGui")
Gui.Name = "StarTrailHub"
Gui.ResetOnSpawn = false
Gui.Parent = Player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 210, 0, 95)
Main.Position = UDim2.new(0, 20, 0.5, -45)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
Main.BorderSizePixel = 0
Main.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 12)
Corner.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "✦ STAR TRAIL"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.Parent = Main

local Toggle = Instance.new("TextButton")
Toggle.Size = UDim2.new(0, 170, 0, 38)
Toggle.Position = UDim2.new(0.5, -85, 0, 45)
Toggle.BorderSizePixel = 0
Toggle.Font = Enum.Font.GothamBold
Toggle.TextSize = 15
Toggle.Parent = Main

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 9)
ToggleCorner.Parent = Toggle

local function UpdateButton()
	if Enabled then
		Toggle.Text = "ЗВЁЗДЫ: ВКЛ"
		Toggle.BackgroundColor3 = Color3.fromRGB(70, 170, 100)
	else
		Toggle.Text = "ЗВЁЗДЫ: ВЫКЛ"
		Toggle.BackgroundColor3 = Color3.fromRGB(170, 65, 65)
	end
end

Toggle.MouseButton1Click:Connect(function()
	Enabled = not Enabled
	UpdateButton()
end)

UpdateButton()

--========================
-- ЗВЁЗДЫ
--========================

local StarFolder = Instance.new("Folder")
StarFolder.Name = "LocalStarTrail"
StarFolder.Parent = workspace

local Stars = {}

local function RemoveOldStars()
	while #Stars > MaxStars do
		local Oldest = table.remove(Stars, 1)

		if Oldest and Oldest.Parent then
			Oldest:Destroy()
		end
	end
end

local function CreateStar(Character, RootPart)
	local Head = Character:FindFirstChild("Head")
	if not Head then return end

	local Star = Instance.new("Part")
	Star.Name = "FallingStar"
	Star.Shape = Enum.PartType.Ball
	Star.Material = Enum.Material.Neon
	Star.Color = Color3.fromRGB(255, 255, 255)
	Star.Anchored = true
	Star.CanCollide = false
	Star.CanTouch = false
	Star.CanQuery = false

	local Size = math.random(
		StarSizeMin * 100,
		StarSizeMax * 100
	) / 100

	Star.Size = Vector3.new(Size, Size, Size)

	-- Точка появления немного над головой
	local StartPosition =
		Head.Position
		+ Vector3.new(
			math.random(-120, 120) / 100,
			math.random(15, 30) / 10,
			math.random(-120, 120) / 100
		)

	-- Звезда появляется сзади по направлению движения
	local Velocity = RootPart.AssemblyLinearVelocity

	if Velocity.Magnitude > 1 then
		StartPosition -= Velocity.Unit * DropDistance
	end

	Star.Position = StartPosition
	Star.Transparency = 0

	Star.Parent = StarFolder
	table.insert(Stars, Star)

	RemoveOldStars()

	-- Плавное падение вниз + лёгкое движение в сторону
	local EndPosition =
		StartPosition
		+ Vector3.new(
			math.random(-100, 100) / 100,
			-DropHeight,
			math.random(-100, 100) / 100
		)

	local TweenInfoData = TweenInfo.new(
		StarLifeTime,
		Enum.EasingStyle.Quad,
		Enum.EasingDirection.In
	)

	local Tween = TweenService:Create(
		Star,
		TweenInfoData,
		{
			Position = EndPosition,
			Transparency = 1,
			Size = Vector3.new(0.01, 0.01, 0.01)
		}
	)

	Tween:Play()

	Tween.Completed:Connect(function()
		if Star and Star.Parent then
			Star:Destroy()
		end
	end)
end

--========================
-- ЦИКЛ ЭФФЕКТА
--========================

local LastSpawn = 0

RunService.RenderStepped:Connect(function()
	if not Enabled then return end

	local Character = Player.Character
	if not Character then return end

	local Humanoid = Character:FindFirstChildOfClass("Humanoid")
	local RootPart = Character:FindFirstChild("HumanoidRootPart")

	if not Humanoid or not RootPart then return end

	-- Только когда персонаж реально движется
	local Moving =
		Humanoid.MoveDirection.Magnitude > 0.05
		and RootPart.AssemblyLinearVelocity.Magnitude > 1

	if not Moving then
		return
	end

	if os.clock() - LastSpawn >= SpawnDelay then
		LastSpawn = os.clock()
		CreateStar(Character, RootPart)
	end
end)
