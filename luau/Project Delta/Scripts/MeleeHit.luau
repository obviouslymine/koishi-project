local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local VFX = require(ReplicatedStorage.Modules:WaitForChild("VFX"))

local LocalPlayer = Players.LocalPlayer
local LocalCharacter = LocalPlayer.Character
local LocalHead = LocalCharacter:FindFirstChild("Head")

local Enemy = Players["USERNAME"]
local EnemyCharacter = Enemy.Character
local EnemyHitPart = EnemyCharacter:FindFirstChild("Head")

local Origin = LocalHead.Position
local HitPosition = EnemyHitPart.Position
local HitNormal = (HitPosition - Origin).Unit
local HitMaterial = EnemyHitPart.Material

VFX.Impact(EnemyHitPart, HitPosition, HitNormal, HitMaterial, HitNormal, "Melee", true)

local Event = game:GetService("ReplicatedStorage").Remotes.MeleeInflict
Event:FireServer(
    EnemyCharacter,
    EnemyHitPart,
    "NormalAttack"
)

local Event = game:GetService("ReplicatedStorage").Remotes.MeleeReplicate
Event:FireServer(
    EnemyHitPart,
    HitPosition,
    HitNormal,
    HitMaterial
)
