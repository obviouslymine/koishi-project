local Genv = getgenv()
local GetService = game.GetService
local Players = GetService(game, "Players")
local RunService = GetService(game, "RunService")
local ReplicatedStorage = GetService(game, "ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local UpdateTilt = ReplicatedStorage.Remotes.UpdateTilt

LocalPlayer.Character.CharacterTilt.Enabled = false

if Genv.TiltSpin then Genv.TiltSpin:Disconnect() ; Genv.TiltSpin = nil end

local Frames = 0
local CurrentYaw = 0

local YawSpeed = 10
local PitchSpeed = 1
local CycleLength = 60

Genv.TiltSpin = RunService.Heartbeat:Connect(function(DeltaTime: number)
    Frames += 1

    local Character = LocalPlayer.Character
    if not Character then return end

    local RootPart = Character:FindFirstChild("HumanoidRootPart")
    if not RootPart then return end

    local Speed = CycleLength / PitchSpeed
    local CycleHalf = Speed / 2
    CurrentYaw += DeltaTime * YawSpeed * (Frames % Speed >= CycleHalf and 1 or -1)

    local Pitch = Frames % Speed >= CycleHalf and 0.785 or -0.785
    local Jitter = math.random() * (math.random(1, 2) == 1 and 1 or -1) * 0.5

    RootPart.CFrame = CFrame.new(RootPart.Position) * CFrame.Angles(0, CurrentYaw, 0)
    UpdateTilt:FireServer(Pitch + Jitter * 0.1, 0, nil, nil)
end)
