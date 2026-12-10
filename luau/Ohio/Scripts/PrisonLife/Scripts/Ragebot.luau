local Genv = getgenv()

local GetService = game.GetService

local GetAttribute = game.GetAttribute
local SetAttribute = game.SetAttribute
local GetAttributes = game.GetAttributes

local FindFirstChild = game.FindFirstChild
local WaitForChild = game.WaitForChild
local FindFirstChildOfClass = game.FindFirstChildOfClass

local RaycastParamsNew = RaycastParams.new

local TaskSpawn = task.spawn

local Vector3New = Vector3.new

local Players = GetService(game, "Players")
local ReplicatedStorage = GetService(game, "ReplicatedStorage")
local Workspace = GetService(game, "Workspace")
local RunService = GetService(game, "RunService")

local Folder_GunRemotes = WaitForChild(ReplicatedStorage, "GunRemotes")
local Event_ShootEvent = WaitForChild(Folder_GunRemotes, "ShootEvent")

local LocalPlayer = Players.LocalPlayer
local GetPlayers = Players.GetPlayers
local Raycast = workspace.Raycast
local Tick = tick

local RenderStepped = RunService.RenderStepped

local PlayerGui = WaitForChild(LocalPlayer, "PlayerGui")

local Folder_GuiHome = WaitForChild(PlayerGui, "Home")
local Gui_Hud = WaitForChild(Folder_GuiHome, "hud")
local Gui_BottomRightFrame = WaitForChild(Gui_Hud, "BottomRightFrame")
local Gui_GunFrame = WaitForChild(Gui_BottomRightFrame, "GunFrame")
local Gui_BulletsLabel = WaitForChild(Gui_GunFrame, "BulletsLabel")

local NextShoot = 0

local function GetFireRate(LocalTool: Tool)
    if not LocalTool then return end

    local FireRate = GetAttribute(LocalTool, "FireRate")

    return FireRate * 1.5
end

local function SyncLocalAmmo(LocalTool: Tool, CurrentAmmo: number)
    local ToolAttributes = GetAttributes(LocalTool)

    local NewLocalAmmo = CurrentAmmo - 1
    SetAttribute(LocalTool, "Local_CurrentAmmo", NewLocalAmmo)

    if ToolAttributes.Behavior == "Sniper" then
        Gui_BulletsLabel.Text = NewLocalAmmo .. " | " .. GetAttribute(LocalTool, "StoredAmmo")
    else
        Gui_BulletsLabel.Text = NewLocalAmmo .. "/" .. ToolAttributes.MaxAmmo
    end
end

local HitRaycastParams = RaycastParamsNew()
HitRaycastParams.FilterDescendantsInstances = { LocalPlayer.Character }
HitRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
HitRaycastParams.IgnoreWater = true

local function GetHitPoint(Origin: Vector3, HitCharacter: Model, HitPart: BasePart, PartPos: Vector3)
    if not Origin or not PartPos or not HitCharacter or not HitPart then return end

    HitRaycastParams.FilterDescendantsInstances = { LocalPlayer.Character, HitCharacter }

    local CurrentHitPoint = PartPos + Vector3New(0, 0, 0) -- Hit Offsets
    local HitDirection = CurrentHitPoint - Origin
    local HitResult = Raycast(Workspace, Origin, HitDirection, HitRaycastParams)

    if HitResult then return end

    return CurrentHitPoint
end

local function Hit(LocalTool: Tool, Origin: Vector3, HitPlayer: Instance)
    if Tick() < NextShoot then return end
    if not LocalTool or not Origin or not HitPlayer then return end

    local HitTeam = HitPlayer.Team
    if HitTeam == LocalPlayer.Team then return end

    local HitCharacter = HitPlayer.Character
    if not HitCharacter then return end
    if FindFirstChildOfClass(HitCharacter, "ForceField") then return end

    local HitHumanoid = FindFirstChildOfClass(HitCharacter, "Humanoid")
    if not HitHumanoid or HitHumanoid.Health <= 0 then return end

    local HitPart = FindFirstChild(HitCharacter, "Head")
    if not HitPart then return end

    local HitPositon = GetHitPoint(Origin, HitCharacter, HitPart, HitPart.Position)
    if not HitPositon then return end

    Event_ShootEvent:FireServer({ { Origin, HitPositon, HitPart } })

    NextShoot = Tick() + GetFireRate(LocalTool)

    return true
end

local function Ragebot()
    local LocalCharacter = LocalPlayer.Character
    if not LocalCharacter then return end

    local LocalTool = LocalCharacter:FindFirstChildOfClass("Tool")
    if not LocalTool then return end

    local CurrentAmmo = GetAttribute(LocalTool, "Local_CurrentAmmo")
    if not CurrentAmmo or CurrentAmmo <= 0 then return end

    local LocalOriginPart = FindFirstChild(LocalCharacter, "Head")
    if not LocalOriginPart then return end

    local ShootOrigin = LocalOriginPart.Position
    if not ShootOrigin then return end

    for _, HitPlayer in GetPlayers(Players) do
        if not HitPlayer then continue end
        if HitPlayer == LocalPlayer then continue end

        local HitCharacter = HitPlayer.Character
        if not HitCharacter then continue end

        if not GetAttribute(HitCharacter, "Hostile") then continue end

        if not Hit(LocalTool, ShootOrigin, HitPlayer) then continue end
        SyncLocalAmmo(LocalTool, CurrentAmmo)
    end
end

if Genv.Ragebot then Genv.Ragebot:Disconnect() ; Genv.Ragebot = nil end
Genv.Ragebot = RenderStepped:Connect(Ragebot)

print("$$$")
