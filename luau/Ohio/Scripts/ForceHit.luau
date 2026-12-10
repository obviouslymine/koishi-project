local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local load = require(ReplicatedStorage.devv).load
local inventory = require(ReplicatedStorage.devv.client.Objects.v3item.modules.inventory)

local Signal = load("Signal")
local GUID = load("GUID")

local Item = inventory.getEquipped()

local ShootPacketTable = {}

--

local HitPlayer = Players["$$$$$USERNAME$$$$$"]
local HitUserId = HitPlayer.UserId
local HitCharacter = HitPlayer.Character
local HitPart = HitCharacter.Head

--

local HitPos = Vector3.new(0/0, 0/0, 0/0)
local Origin = Vector3.new(0/0, 0/0, 0/0)
local NewCFrame = CFrame.new(Origin, HitPos)
local NewGUID = GUID()

table.insert(ShootPacketTable, { NewGUID, NewCFrame })

Signal.FireServer("replicateShot")
Signal.FireServer("replicateProjectiles", Item.guid, ShootPacketTable, Item.firemode)

Signal.FireServer("projectileHit", NewGUID, "player", {
    hitPlayerId = HitUserId,
    hitPart = HitPart,
    hitSize = HitPart.Size,
    pos = Vector3.new(0/0, 0/0, 0/0),
    color = nil
})

-- firemodes: "auto", "burst", "semi"

print("OK")
