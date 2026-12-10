local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local load = require(ReplicatedStorage.devv).load
local inventory = require(ReplicatedStorage.devv.client.Objects.v3item.modules.inventory)

local Signal = load("Signal")
local GUID = load("GUID")

local Item = inventory.getEquipped()

--

local HitPlayer = Players["GriegArchive"]
local HitUserId = HitPlayer.UserId
local HitCharacter = HitPlayer.Character
local HitPart = HitCharacter.Head

--

local NewCFrame = CFrame.new(0/0, 0/0, 0/0)
local NewGUID = GUID()

local Success, StickyID = Signal.InvokeServer("throwSticky", NewGUID, Item.name, Item.guid, 0/0, HitPart.Position)
print(Success)
if not Success then return end

Signal.InvokeServer("hitSticky", StickyID or NewGUID, HitPart, NewCFrame, NewCFrame)

-- firemodes: "auto", "burst", "semi"

print("OK")
