-- Tracers.luau

local Genv = getgenv()

local IsFunctionHooked = isfunctionhooked
local HookFunction = hookfunction

local GetService = game.GetService

local FindFirstChild = game.FindFirstChild
local FindFirstChildOfClass = game.FindFirstChildOfClass

local InstanceNew = Instance.new
local Clone = game.Clone
local NumberSequenceNew = NumberSequence.new
local ColorSequenceNew = ColorSequence.new
local Destroy = game.Destroy
local TaskDelay = task.delay
local TaskWait = task.wait

local HookMetaMethod = hookmetamethod
local GetRawMetaTable = getrawmetatable
local RestoreFunction = restorefunction

local CFrameNew = CFrame.new

local Color3FromRGB = Color3.fromRGB
local Vector3New = Vector3.new

local TaskSpawn = task.spawn

--

local Workspace = GetService(game, "Workspace")
local ReplicatedStorage = GetService(game, "ReplicatedStorage")
local Terrain = FindFirstChildOfClass(Workspace, "Terrain")

--

local GunTracers = require(ReplicatedStorage.SharedModules.GunTracers)

--

local TracerProperties = {
    ["Obelus"] = {
        ["Texture"] = "rbxassetid://2382169232",
        ["Brightness"] = 1.5,
        ["Transparency"] = NumberSequenceNew(0.45),
        ["LightEmission"] = 1,
        ["LightInfluence"] = 0,
        ["Segments"] = 1,
        ["TextureLength"] = 5,
        ["TextureMode"] = Enum.TextureMode.Stretch,
        ["TextureSpeed"] = 0,
        ["Width0"] = 0.3,
        ["Width1"] = 0.3,
        ["FaceCamera"] = true
    },

    ["Lightning"] = {
        ["Texture"] = "rbxassetid://7151778302",
        ["Brightness"] = 1.5,
        ["Transparency"] = NumberSequenceNew(0.45),
        ["LightEmission"] = 1,
        ["LightInfluence"] = 0,
        ["Segments"] = 10,
        ["TextureLength"] = 1,
        ["TextureMode"] = Enum.TextureMode.Stretch,
        ["TextureSpeed"] = 1,
        ["Width0"] = 1.2,
        ["Width1"] = 1.2,
        ["FaceCamera"] = true
    },

    ["DNA"] = {
        ["Texture"] = "rbxassetid://7071778278",
        ["Brightness"] = 1.5,
        ["Transparency"] = NumberSequenceNew(0.45),
        ["LightEmission"] = 1,
        ["LightInfluence"] = 0,
        ["Segments"] = 1,
        ["TextureLength"] = 12,
        ["TextureMode"] = Enum.TextureMode.Wrap,
        ["TextureSpeed"] = 1,
        ["Width0"] = 0.6,
        ["Width1"] = 0.6,
        ["FaceCamera"] = true
    }
}

--

Genv.Hooks = Genv.Hooks or {}

local Misc = {}
local Visuals = {}
local Hook = {}

-- Misc
do
    Misc.SetProperties = function(Instance: Instance, Properties: {})
        for Property, Value in Properties do
            Instance[Property] = Value
        end
    end

    Misc.Create = function(ClassName: string, Properties: {})
        local NewInstance = InstanceNew(ClassName)
        Misc.SetProperties(NewInstance, Properties)

        return NewInstance
    end
end

-- Hook
do
    do -- Hook -> Function
        Hook.Function = {}

        Hook.Function.Add = function(Function: (...any) -> ...any, Callback: (Original: (...any) -> ...any, ...any) -> ...any)
            if IsFunctionHooked(Function) then RestoreFunction(Function) end

            local OldFunction; OldFunction = HookFunction(Function, function(...)
                return Callback(OldFunction, ...)
            end)
        end
    end

    do -- Hook -> MetaTable
        Hook.MetaTable = {}

        Hook.MetaTable.Add = function(Object: any, Method: string, Callback: (Original: (...any) -> ...any, ...any) -> ...any)
            if IsFunctionHooked(GetRawMetaTable(Object)[Method]) then RestoreFunction(GetRawMetaTable(Object)[Method]) end

            local OldFunction; OldFunction = HookMetaMethod(Object, Method, function(...)
                return Callback(OldFunction, ...)
            end)
        end
    end

    Hook.Init = function()
        Hook.Function.Add(GunTracers.createTaser, function(Original, Origin, HitPosition)
            TaskSpawn(Visuals.Tracers.OnCreateTracer, Origin, HitPosition)
            Original(Origin, HitPosition)
        end)

        Hook.Function.Add(GunTracers.createSniper, function(Original, Origin, HitPosition)
            TaskSpawn(Visuals.Tracers.OnCreateTracer, Origin, HitPosition)
            Original(Origin, HitPosition)
        end)

        Hook.Function.Add(GunTracers.createBullet, function(Original, Origin, HitPosition)
            TaskSpawn(Visuals.Tracers.OnCreateTracer, Origin, HitPosition)
            Original(Origin, HitPosition)
        end)
    end
end

-- Visuals
do
    do -- Visuals -> Tracers
        Visuals.Tracers = {}
        Visuals.Tracers.Cache = {}
        Visuals.Tracers.Names = { Beam = "Visuals.Tracers.Beam", Impact = "Visuals.Tracers.Impact" }

        Visuals.Tracers.NewBeam = function(Origin: Vector3, End: Vector3, Lifetime: number)
            local OriginAttachment = InstanceNew("Attachment", Terrain)
            local EndAttachment = InstanceNew("Attachment", Terrain)

            OriginAttachment.WorldCFrame = CFrameNew(Origin)
            EndAttachment.WorldCFrame = CFrameNew(End)

            local Beam = Clone(Visuals.Tracers.Cache.Beam)
            Beam.Attachment0 = OriginAttachment
            Beam.Attachment1 = EndAttachment
            Beam.Parent = Terrain

            TaskDelay(Lifetime, function()
                for i = 0, 1, 0.03 do
                    Beam.Transparency = NumberSequenceNew(i)

                    TaskWait()
                end

                Destroy(Beam)

                Destroy(OriginAttachment)
                Destroy(EndAttachment)
            end)
        end

        Visuals.Tracers.NewImpact = function(Position: Vector3, Lifetime: number)
            local Impact = Clone(Visuals.Tracers.Cache.Impact)

            Impact.CFrame = CFrameNew(Position)
            Impact.Transparency = 0
            Impact.Parent = Terrain

            TaskDelay(Lifetime, function()
                for i = 0, 1, 0.03 do
                    Impact.Transparency = i
                    TaskWait()
                end

                Destroy(Impact)
            end)
        end

        Visuals.Tracers.OnCreateTracer = function(Origin: Vector3, HitPosition: Vector3)
            local Lifetime = 0.5

            Visuals.Tracers.NewBeam(Origin, HitPosition, Lifetime)
            Visuals.Tracers.NewImpact(HitPosition, Lifetime)
        end

        Visuals.Tracers.Init = function()
            for _, Name in Visuals.Tracers.Names do local OldInstance = FindFirstChild(Terrain, Name) if OldInstance then Destroy(OldInstance) end end

            Visuals.Tracers.Cache.Beam = Misc.Create("Beam", { Name = Visuals.Tracers.Names.Beam, Parent = Terrain, Color = ColorSequenceNew(Color3FromRGB(255, 255, 255)), })

            Visuals.Tracers.Cache.Impact = Misc.Create("Part", { Name = Visuals.Tracers.Names.Impact, Parent = Terrain, Material = Enum.Material.ForceField, Color = Color3FromRGB(255, 255, 255), Size = Vector3New(0.35, 0.35, 0.35), Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, })

            Misc.SetProperties(Visuals.Tracers.Cache.Beam, TracerProperties["Lightning"])
        end
    end

    Visuals.Init = function()
        Visuals.Tracers.Init()
    end
end

-- Init
do
    Visuals.Init()
    Hook.Init()
end
