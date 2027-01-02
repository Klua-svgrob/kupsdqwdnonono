--[[
    拆除部门 / XGS — Zenth
    UI: ZenthHub/zenth-ui (Aether slim) · 内嵌源码 · RightShift 菜单
]]

--// 随机会话标签 (防枚举检测)
local TAG = tostring(math.random(100000,999999)) .. "_" .. tostring(math.random(100000,999999))

do
    local previous = getgenv().__XGSLibrary
    if previous and type(previous.Unload) == "function" then previous:Unload() end
end

--// Services
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")
local ReplicatedStorage= game:GetService("ReplicatedStorage")
-- XGS_LOCAL_PLAYER_READY_BEGIN
local LocalPlayer      = Players.LocalPlayer
while not LocalPlayer do
    task.wait()
    LocalPlayer = Players.LocalPlayer
end
-- XGS_LOCAL_PLAYER_READY_END

local Runtime: {[string]: any} = { Alive = true, Tasks = {} }
-- Shared feature table. Declared early so pre-PL.Init callbacks (AIM/Radar) close over it.
local PL: {[string]: any} = { cleanups = {} }
-- XGS_NATIVE_ORIGIN_BEGIN
-- Gun.update captures CurrentCamera.CFrame inside the CameraController
-- dispatch (RenderPriority.Camera + 1). The third-person camera is written
-- later at RenderPriority.Last, so bullet raycasts/simulations must use this
-- earlier frame position instead of the third-person render position.
do
    local step = "XGS_NativeOrigin"
    pcall(function() RunService:UnbindFromRenderStep(step) end)
    local ok = pcall(function()
        RunService:BindToRenderStep(step, Enum.RenderPriority.Camera.Value + 2, function()
            if not Runtime.Alive then return end
            local camera = Workspace.CurrentCamera
            if camera then Runtime.NativeCameraPosition = camera.CFrame.Position end
        end)
    end)
    Runtime.NativeOriginStep = ok and step or nil
end
function Runtime.NativeOrigin()
    return Runtime.NativeCameraPosition or (Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position) or nil
end
-- XGS_NATIVE_ORIGIN_END
local Connections = {}
function Runtime.InputBlocked(input)
    local environment = getgenv()
    local ui = environment.__XGSZenthUI
    return not Runtime.Alive or environment.__FloatKeyCapture ~= nil or environment.__AuraKeyCapture ~= nil
        or (ui and ui.IsInputReserved and ui:IsInputReserved(input))
        or input ~= nil and (environment.__FloatConsumedInput == input or environment.__AuraConsumedInput == input)
        or UserInputService:GetFocusedTextBox() ~= nil
end
local function reg(connection)
    if connection then
        if Runtime.Alive then table.insert(Connections, connection)
        else pcall(function() connection:Disconnect() end) end
    end
    return connection
end
do
    local function schedule(kind, seconds, callback, ...)
        if not Runtime.Alive then return end
        local args = table.pack(...)
        local thread
        thread = coroutine.create(function()
            if Runtime.Alive then
                local ok, message = pcall(callback, table.unpack(args, 1, args.n))
                Runtime.Tasks[thread] = nil
                if not ok then warn("[XGS task] " .. tostring(message)) end
            end
        end)
        Runtime.Tasks[thread] = true
        if kind == "delay" then task.delay(seconds, thread)
        elseif kind == "defer" then task.defer(thread)
        else task.spawn(thread) end
        return thread
    end
    function Runtime.Spawn(callback, ...) return schedule("spawn", 0, callback, ...) end
    function Runtime.Defer(callback, ...) return schedule("defer", 0, callback, ...) end
    function Runtime.Delay(seconds, callback, ...) return schedule("delay", seconds, callback, ...) end
end
local function disconnectAll()
    Runtime.Alive = false
    for _, connection in ipairs(Connections) do pcall(function() connection:Disconnect() end) end
    table.clear(Connections)
    local current = coroutine.running()
    for thread in pairs(Runtime.Tasks) do
        if thread ~= current then pcall(task.cancel, thread) end
    end
    table.clear(Runtime.Tasks)
end

do
(function()
-- UI objects below gethui must be updated by executor-owned workers, rather
-- than directly by callbacks entered from game-owned RunService threads.
return function(Runtime)
    Runtime.UIWorkers = {}
    Runtime.PendingUIValues = {}
    Runtime.PendingUIStarts = {}
    function Runtime.UISpawn(callback)
        local ticket = {Cancelled = false}
        Runtime.PendingUIStarts[#Runtime.PendingUIStarts + 1] = {Ticket = ticket, Callback = callback}
        return ticket
    end
    -- Capture the executor entry context before loading game modules. A task
    -- coroutine alone does not guarantee access to protected GUI descendants.
    local entryIdentity
    if type(getthreadidentity) == "function" then
        local ok, value = pcall(getthreadidentity)
        if ok and type(value) == "number" then entryIdentity = value end
    end
    Runtime.UIIdentity = entryIdentity
    function Runtime.WithUIIdentity(callback, ...)
        local previous
        if type(getthreadidentity) == "function" then
            local ok, value = pcall(getthreadidentity)
            if ok then previous = value end
        end
        if entryIdentity ~= nil and type(setthreadidentity) == "function" then
            local ok, message = pcall(setthreadidentity, entryIdentity)
            if not ok then return false, "无法恢复 UI 入口身份：" .. tostring(message) end
        end
        local result = table.pack(xpcall(callback, debug.traceback, ...))
        if previous ~= nil and type(setthreadidentity) == "function" then
            local ok, message = pcall(setthreadidentity, previous)
            if not ok then return false, "无法还原 UI 线程身份：" .. tostring(message) end
        end
        return table.unpack(result, 1, result.n)
    end
    function Runtime.UISet(flag, value)
        -- Coalesce by option; native callbacks never touch protected UI objects.
        if Runtime.Alive then Runtime.PendingUIValues[flag] = {Value = value} end
    end
    function Runtime.UIConnect(name, interval, callback, onError)
        local previous = Runtime.UIWorkers[name]
        if previous then previous:Disconnect() end
        local connection = {Connected = true}
        Runtime.UIWorkers[name] = connection
        function connection:Disconnect()
            self.Connected = false
            if self.StartTicket then self.StartTicket.Cancelled = true end
            if Runtime.UIWorkers[name] == self then Runtime.UIWorkers[name] = nil end
        end
        connection.StartTicket = Runtime.UISpawn(function()
            local dt = interval
            while Runtime.Alive and connection.Connected do
                local ok, message = Runtime.WithUIIdentity(callback, dt)
                if not ok then
                    connection:Disconnect()
                    if Runtime.Game then Runtime.Game:issue("UI/" .. name, message) end
                    if onError then pcall(onError, message) end
                    warn("[XGS UI/" .. name .. "] 已停止更新：" .. tostring(message))
                    return
                end
                dt = task.wait(interval)
            end
        end)
        return connection
    end
    Runtime.UIConnect("ControlDispatch", 0.05, function()
        local library = Runtime.UILibrary
        if not library or library._unloaded then return end
        local pending = Runtime.PendingUIValues
        Runtime.PendingUIValues = {}
        for flag, request in pairs(pending) do
            local option = library.Options[flag]
            if option then
                local ok, message = pcall(option.SetValue, option, request.Value, true)
                if not ok and Runtime.Game then Runtime.Game:issue("UI/" .. flag, message) end
            end
        end
    end)
    -- Only this coroutine starts GUI workers. Registrations from game/input
    -- callbacks merely queue Lua data and cannot supply their reduced context.
    Runtime.UIRootThread = Runtime.Spawn(function()
        while Runtime.Alive do
            local pending = Runtime.PendingUIStarts
            Runtime.PendingUIStarts = {}
            for _, request in ipairs(pending) do
                if not request.Ticket.Cancelled then
                    request.Ticket.Thread = Runtime.Spawn(request.Callback)
                end
            end
            task.wait(0.02)
        end
    end)
end
end)()(Runtime)
end

-- XGS_FRAMEWORK_ADAPTER_BEGIN
Runtime.Game = (function()
-- Adaptation for the supplied Client/Shared framework. No synthetic Instances or packets.
return function(Runtime, RS, Players, Workspace, RunService)
    local A = {Version = "2.0.0", Modules = {}, Requests = {}, Issues = {}, Connections = {},
        Changes = {}, Dead = false, LastError = nil, Options = {}, HookStatus = "未启用", RecoilRatio = 1}
    local paths = {
        Gun = "Client/GunEngine/Gun", Weapons = "Shared/GunEngine/Weapons",
        Viewmodel = "Client/GunEngine/Viewmodel",
        Match = "Shared/Match", Camera = "Client/Camera", Move = "Client/Movement/CharacterController",
        Config = "Shared/Movement/MovementConfig", Keys = "Client/Movement/Keybinds",
        Recoil = "Shared/GunEngine/RecoilPattern", Ballistics = "Shared/GunEngine/Ballistics",
        Prediction = "Client/GunEngine/Prediction", Network = "Shared/Utility/Network",
        Signal = "Shared/Utility/Signal", Loadout = "Client/GunEngine/Loadout",
        Melee = "Client/GunEngine/Melee",
        Grenade = "Client/GunEngine/Grenades/Grenade", Physics = "Shared/GunEngine/Grenades/GrenadePhysics",
        Smoke = "Client/GunEngine/Grenades/Smoke", GrenadeFX = "Client/GunEngine/Grenades/GrenadeEffects",
    }
    local function finite(v) return type(v) == "number" and v == v and math.abs(v) < math.huge end
    function A:find(path)
        local at = RS
        for name in path:gmatch("[^/]+") do at = at and at:FindFirstChild(name) end
        return at
    end
    function A:issue(key, message)
        self.Issues[key], self.LastError = tostring(message), tostring(message)
    end
    function A:module(key)
        if self.Dead then return nil end
        local instance = self:find(paths[key] or key)
        if not instance or not instance:IsA("ModuleScript") then
            self:issue(key, "等待模块 " .. (paths[key] or key)); return nil
        end
        local entry = self.Modules[key]
        if entry and entry.Instance == instance then return entry.Value end
        local request = self.Requests[key]
        if request and request.Instance == instance then
            if not request.Done and os.clock() - request.At > 8 then self:issue(key, "模块读取超时：" .. key) end
            return nil
        end
        request = {Instance = instance, At = os.clock(), Done = false}
        self.Requests[key] = request
        request.Thread = Runtime.Spawn(function()
            local ok, value = pcall(require, instance)
            request.Done = true
            if self.Dead or self.Requests[key] ~= request then return end
            if ok and type(value) == "table" then
                self.Modules[key] = {Instance = instance, Value = value}
                self.Issues[key] = nil
            else self:issue(key, "模块读取失败 " .. key .. ": " .. tostring(value)) end
        end)
        entry = self.Modules[key]
        return entry and entry.Instance == instance and entry.Value or nil
    end
    function A:must(key)
        local value = self:module(key)
        assert(value, self.Issues[key] or ("等待模块 " .. key))
        return value
    end
    function A:assets() return self:find("Assets") end
    function A:weapon()
        local loadout = self:module("Loadout")
        local gun = self:module("Gun")
        local weapons = self:module("Weapons")
        local current = loadout and loadout.get_current and loadout.get_current()
        local definition = weapons and current and weapons.get(current)
        return definition or gun and gun.get_weapon and gun.get_weapon() or nil
    end
    function A:weaponName() local weapon = self:weapon(); return weapon and weapon.Name end
    function A:worldModel(character)
        return character and (character:FindFirstChild("WeaponModel") or character:FindFirstChild("Gun"))
    end
    function A:weaponNameOf(character)
        if character == Players.LocalPlayer.Character then return self:weaponName() end
        local model = self:worldModel(character)
        return model and model:GetAttribute("Weapon")
    end
    function A:viewmodels()
        local camera, result = Workspace.CurrentCamera, {}
        if not camera then return result end
        for _, child in ipairs(camera:GetChildren()) do
            if child:IsA("Model") and child:FindFirstChild("TeamArms") then result[#result + 1] = child end
        end
        return result
    end
    function A:viewmodel() return self:viewmodels()[1] end
    function A:team(entity)
        if not entity then return nil end
        local player = entity:IsA("Player") and entity or Players:GetPlayerFromCharacter(entity)
        local value = (player or entity):GetAttribute("Team")
        return (value == "CT" or value == "T") and value or nil
    end
    function A:state(name)
        local match = self:module("Match")
        if not match then return nil end
        local aliases = {BombIsPlanted = "BombPlanted", CurrentRound = "Round", Clock = "PhaseEnds", TScore = "ScoreT", CTScore = "ScoreCT"}
        if name == "Clock" then return match.get_time_left() end
        return match.get(aliases[name] or name)
    end
    function A:money(player) return player and player:GetAttribute("Money") end
    function A:ammo()
        local gun = self:module("Gun")
        if gun and gun.get_ammo then return gun.get_ammo() end
        return nil, nil
    end
    function A:bindable(name)
        local api = {
            setPosition = {"Move", "set_position"}, getVelocity = {"Move", "get_velocity"},
            getIsGrounded = {"Move", "is_grounded"}, setMovementEnabled = {"Move", "set_enabled"},
            forceUncrouch = {"Move", "release_crouch"},
        }
        local spec = api[name]
        if not spec then return nil end
        if not self:module(spec[1]) then return nil end
        self.Bindables = self.Bindables or {}
        if self.Bindables[name] then return self.Bindables[name] end
        local owner = self
        local function call(_, ...)
            local module = owner:must(spec[1]); return module[spec[2]](...)
        end
        -- Plain call adapters; never pretend these are Roblox Bindable instances.
        local object = {Fire = call, Invoke = call}
        self.Bindables[name] = object
        return object
    end
    function A:change(group, object, key, applied)
        local entry = {Object = object, Key = key, Original = object[key], Applied = applied}
        self.Changes[group] = self.Changes[group] or {}
        table.insert(self.Changes[group], entry)
        object[key] = applied
        assert(object[key] == applied, "写入回读失败：" .. tostring(key))
    end
    function A:restore(group)
        local remaining = {}
        for index = #(self.Changes[group] or {}), 1, -1 do
            local entry = self.Changes[group][index]
            local ok = pcall(function()
                if entry.Object[entry.Key] == entry.Applied then
                    entry.Object[entry.Key] = entry.Original
                    assert(entry.Object[entry.Key] == entry.Original, "状态恢复回读失败")
                end
            end)
            if not ok then remaining[#remaining + 1] = entry end
        end
        self.Changes[group] = #remaining > 0 and remaining or nil
        return #remaining == 0
    end
    function A:setRecoil(on, ratio)
        assert(self:restore("recoil"), "后座状态尚未恢复")
        self.NoRecoil = on == true
        self.RecoilRatio = self.NoRecoil and 0 or ratio or 1
        if self.RecoilRatio == 1 then return end
        local recoil = self:must("Recoil")
        local original, owner = recoil.get_offset, self
        assert(type(original) == "function", "RecoilPattern.get_offset 不匹配")
        self:change("recoil", recoil, "get_offset", function(...)
            local offset = original(...)
            return owner.Dead and offset or offset * owner.RecoilRatio
        end)
        self:change("recoil", recoil, "VIEW_PUNCH_SCALE", recoil.VIEW_PUNCH_SCALE * self.RecoilRatio)
    end
    function A:setSpread(on)
        assert(self:restore("spread"), "散布状态尚未恢复")
        self.NoSpread = on == true
        if not self.NoSpread then return end
        local weapons = self:must("Weapons")
        for _, weapon in pairs(weapons.all()) do
            if weapon.Kind == "Gun" then
                for _, mode in ipairs(weapon.Modes or {weapon}) do
                    for _, key in ipairs({"Spread", "InaccuracyStand", "InaccuracyCrouch", "InaccuracyMove",
                        "InaccuracyJump", "InaccuracyLand", "InaccuracyLadder", "InaccuracyFire"}) do
                        if finite(mode[key]) then self:change("spread", mode, key, 0) end
                    end
                end
                for _, key in ipairs({"InaccuracyJumpInitial", "InaccuracyJumpApex", "InaccuracyReload"}) do
                    if finite(weapon[key]) then self:change("spread", weapon, key, 0) end
                end
            end
        end
    end
    function A:setTiming(reload, switch, seconds)
        assert(self:restore("timing"), "换弹状态尚未恢复")
        if not reload and not switch then return end
        local weapons = self:must("Weapons")
        for _, weapon in pairs(weapons.all()) do
            if reload and weapon.Kind == "Gun" then
                local oldTime = weapon.ReloadTime
                local value = math.clamp(tonumber(seconds) or 0.2, 0.1, 5)
                if finite(oldTime) and oldTime > 0 then
                    if finite(weapon.RefillTime) then self:change("timing", weapon, "RefillTime", value * weapon.RefillTime / oldTime) end
                    self:change("timing", weapon, "ReloadTime", value)
                end
            end
            if switch and finite(weapon.DeployTime) then self:change("timing", weapon, "DeployTime", 0.05) end
        end
    end
    function A:connectSignal(name, callback)
        local module = self:must("Signal")
        -- One upstream dispatcher per module/event survives reruns. Removing our
        -- subscriber never calls the game's sparse-array Disconnect implementation.
        local environment = getgenv()
        environment.__XGSGameSignalHub = environment.__XGSGameSignalHub or setmetatable({}, {__mode = "k"})
        local hub = environment.__XGSGameSignalHub
        hub[module] = hub[module] or {}
        local bucket = hub[module][name]
        if not bucket then
            bucket = {Listeners = {}}
            module.Connect(name, function(...)
                for token, listener in pairs(bucket.Listeners) do
                    if token.Connected then
                        local ok, message = pcall(listener, ...)
                        if not ok then warn("[XGS signal] " .. tostring(message)) end
                    end
                end
            end)
            hub[module][name] = bucket
        end
        local connection = {Connected = true}
        local owner = self
        bucket.Listeners[connection] = function(...)
            if not owner.Dead and Runtime.Alive then callback(...) end
        end
        function connection:Disconnect()
            if not self.Connected then return end
            self.Connected = false
            bucket.Listeners[self] = nil
            for index = #owner.Connections, 1, -1 do
                if owner.Connections[index] == self then table.remove(owner.Connections, index); break end
            end
        end
        self.Connections[#self.Connections + 1] = connection
        return connection
    end
    function A:shotSignal()
        local owner = self
        return {Connect = function(_, callback) return owner:connectSignal("gun_fired", callback) end}
    end
    function A:hitSignal()
        local owner = self
        return {Connect = function(_, callback)
            return owner:connectSignal("hit_confirmed", function(hits)
                if type(hits) ~= "table" then return end
                local seen = {}
                for _, hit in ipairs(hits) do
                    if hit.Humanoid and hit.Humanoid.Parent and finite(hit.Damage) and hit.Damage > 0 then
                        local target = hit.Humanoid.Parent
                        if not seen[target] then seen[target] = true; callback(target, hit.Damage, true, hit.Killed) end
                    end
                end
            end)
        end}
    end
    function A:estimate(origin, position, character, part)
        local ballistics, weapon = self:module("Ballistics"), self:weapon()
        if not ballistics or not weapon or weapon.Kind ~= "Gun" then return nil end
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then return nil end
        -- 与原生 Prediction.is_harmless_teammate 一致：出生保护与关闭友伤的队友不估算伤害。
        if character:GetAttribute("SpawnImmune") == true then return nil end
        local match = self:module("Match")
        if match and type(match.get) == "function" then
            local okDamage, teamDamage = pcall(match.get, "TeamDamage")
            if (not okDamage or teamDamage ~= true) and type(match.get_entity_from_character) == "function"
                and type(match.get_team) == "function" then
                local okEntity, entity = pcall(match.get_entity_from_character, character)
                if okEntity and entity and entity ~= Players.LocalPlayer then
                    local okMine, mine = pcall(match.get_team, Players.LocalPlayer)
                    local okTheirs, theirs = pcall(match.get_team, entity)
                    if okMine and okTheirs and mine ~= nil and mine == theirs then return nil end
                end
            end
        end
        local delta = position - origin
        if delta.Magnitude < 0.001 then return nil end
        local excluded = {Players.LocalPlayer.Character, Workspace.CurrentCamera}
        local prediction = self:module("Prediction")
        if prediction and type(prediction.get_ignore) == "function" then
            local ok, list = pcall(prediction.get_ignore, excluded)
            if ok and type(list) == "table" then excluded = list end
        end
        local hits = ballistics.trace(origin, delta.Unit, weapon, excluded)
        local hit
        for _, candidate in ipairs(hits) do
            if candidate.Humanoid and candidate.Humanoid.Parent == character and not candidate.Exit then hit = candidate; break end
        end
        if not hit then return nil end
        local damage = ballistics.get_damage(hit, weapon, true) -- read-only armor calculation
        local aimPart = (part ~= nil and typeof(part) == "Instance" and part:IsA("BasePart")) and part or nil
        return {Damage = damage, HealthLeft = math.max(0, humanoid.Health - damage), Walls = hit.Penetrated or 0,
            Character = character, Part = hit.Instance or part, AimPart = aimPart,
            Offset = aimPart and aimPart.CFrame:PointToObjectSpace(position) or nil,
            Position = position, Weapon = weapon.Name, At = os.clock(), Chain = hits}
    end
    function A:values(fn)
        assert(type(debug) == "table" and type(debug.getupvalues) == "function", "缺少 debug.getupvalues")
        local result = debug.getupvalues(fn)
        assert(type(result) == "table", "上值读取结果无效")
        return result
    end
    function A:releaseShot()
        if self.ReleaseExtraShot and not self.ReleaseExtraShot() then return false end
        local hook = self.ShotHook
        if not hook then return true end
        hook.Enabled = false
        local owned = false
        local ok = pcall(function()
            if self:values(hook.Fire)[18] == hook.Wrapper then
                owned = true
                debug.setupvalue(hook.Fire, 18, hook.Original)
                assert(self:values(hook.Fire)[18] == hook.Original, "射击回调恢复失败")
            end
        end)
        if ok then
            self.ShotHook = nil
            self.HookStatus = owned and "原生回调已恢复" or "本脚本方向层已停用，保留其他代码的回调"
        end
        return ok
    end
    function A:installShot(directionProvider)
        if self.ShotHook then
            local existing = self.ShotHook
            if existing.Enabled and self:values(existing.Fire)[18] == existing.Wrapper then return true end
            assert(self:releaseShot(), "旧射击回调尚未恢复，不能重复接入")
        end
        assert(type(debug) == "table" and type(debug.setupvalue) == "function", "缺少 debug.setupvalue")
        local gun, weapons, recoil = self:must("Gun"), self:must("Weapons"), self:must("Recoil")
        local prediction, ballistics, network = self:must("Prediction"), self:must("Ballistics"), self:must("Network")
        local pending, seen, found = {}, {}, {}
        local function enqueue(fn, depth)
            if type(fn) == "function" and not seen[fn] then
                seen[fn] = true
                pending[#pending + 1] = {fn, depth}
            end
        end
        for _, fn in pairs(gun) do enqueue(fn, 0) end
        local cursor = 1
        while cursor <= #pending and cursor <= 600 do
            local fn, depth = pending[cursor][1], pending[cursor][2]
            cursor += 1
            do
                local ok, values = pcall(self.values, self, fn)
                if ok then
                    if values[3] == weapons and values[10] == recoil and values[12] == prediction
                        and values[19] == ballistics and values[21] == network and type(values[18]) == "function" then
                        local helper = self:values(values[18])
                        if helper[1] == values[25] and typeof(helper[1]) == "Random" then found[#found + 1] = fn end
                    end
                    if depth < 5 then
                        for _, value in pairs(values) do
                            enqueue(value, depth + 1)
                        end
                    end
                end
            end
        end
        assert(cursor > #pending, "枪械闭包遍历超过预算，接入暂停")
        assert(#found == 1, "原生 fire 依赖不唯一或版本不匹配，接入暂停")
        local fire, owner = found[1], self
        local hook = {Fire = fire, Original = self:values(fire)[18], Enabled = true}
        hook.Wrapper = function(frame, inaccuracy, spread)
            if not hook.Enabled or owner.Dead or not Runtime.Alive then return hook.Original(frame, inaccuracy, spread) end
            local original = hook.Original(frame, owner.NoSpread and 0 or inaccuracy, owner.NoSpread and 0 or spread)
            local ok, direction = pcall(directionProvider, frame.Position, original)
            if ok and typeof(direction) == "Vector3" and direction.Magnitude > 0.001 then
                local result = direction.Unit
                if owner.NativeContext then owner.NativeContext.Direction = result end
                return result
            end
            if owner.NativeContext then owner.NativeContext.Direction = original end
            if not ok then owner:issue("Shot", direction) end
            return original
        end
        self.ShotHook = hook
        local ok, message = pcall(function()
            debug.setupvalue(fire, 18, hook.Wrapper)
            assert(self:values(fire)[18] == hook.Wrapper, "方向回调写入失败")
        end)
        if not ok then self:releaseShot(); error(message, 0) end
        self.HookStatus = "原生 scatter 回调已接入（服务端效果待实测）"
        return true
    end
    function A:allowed(flag, value)
        if value == false then return true end
        local reason = self.Unsupported and self.Unsupported[flag]
        if reason then self:issue(flag, reason); return false, reason end
        return true
    end
    function A:diagnostics()
        local states, requests = {}, {}
        for key, path in pairs(paths) do states[key] = self.Modules[key] and "ready" or self.Issues[key] or ("未读取：" .. path) end
        for key, request in pairs(self.Requests) do
            requests[key] = {done = request.Done, seconds = math.floor(os.clock() - request.At)}
        end
        return {version = self.Version, game = "112757576021097", modules = states, issues = table.clone(self.Issues),
            hook = self.HookStatus, pending = requests, unsupported = self.Unsupported, removed = self.Removed,
            antiAim = Runtime.AntiAimStatus and Runtime.AntiAimStatus() or nil,
            restored = Runtime.Restored and {settings = table.clone(Runtime.Restored.Settings), supplementSent = Runtime.Restored.Sent,
                status = Runtime.Restored.Status} or nil,
            lastError = self.LastError, running = not self.Dead}
    end
    function A:retry()
        for key, request in pairs(self.Requests) do
            if request.Done and not self.Modules[key] then self.Requests[key] = nil end
        end
        for key in pairs(paths) do self:module(key) end
    end
    function A:field(group, object, key, value)
        local entries = self.Changes[group]
        if value == nil then return self:restore(group) end
        if entries and entries[1] then
            local entry = entries[1]
            if entry.Object == object and entry.Key == key then
                if object[key] ~= entry.Applied then
                    self:issue(group, "属性被其他代码修改，暂停写入：" .. key)
                    return false
                end
                if value ~= entry.Applied then object[key] = value; entry.Applied = value end
                return true
            end
            assert(self:restore(group), "旧属性尚未恢复：" .. key)
        end
        self:change(group, object, key, value)
        return true
    end
    function A:applyMove(move, bh)
        local c = self:module("Config")
        if not c then return end
        local boost = bh and bh.On and bh.Boost
        local fields = {
            speed = {c.Speed, "Ground", move.Speed > 0 and move.Speed or nil},
            jump = {c, "JumpPower", move.Jump > 0 and move.Jump or nil},
            stamina = {c.Stamina, "JumpCost", (move.InfJump or boost and bh.InfStamina) and 0 or nil},
            friction = {c, "Friction", boost and (bh.Held or not bh.HoldOnly) and bh.Move and math.clamp(bh.Friction or 0, 0, 5) or nil},
            airmax = {c.Speed, "Air", boost and (bh.AirMax or 0) > 0 and bh.AirMax or nil},
            groundlimit = {c.Speed, "GroundLimit", boost and (bh.AirMax or 0) > 0 and math.max(bh.AirMax, 22.5) or nil},
            air = {c.Acceleration, "Air", move.Air > 0 and move.Air or nil},
            accel = {c.Acceleration, "Ground", move.GAcc > 0 and move.GAcc or nil},
            slope = {c.Collision, "MaxSlopeAngle", move.Slope > 0 and move.Slope or nil},
            step = {c.Collision, "MaxStepUp", move.Step > 0 and move.Step or nil},
        }
        for key, spec in pairs(fields) do self:field("move_" .. key, spec[1], spec[2], spec[3]) end
        self.MoveGravity = move.Gravity > 0 and move.Gravity or nil
        self:gravity(self.MoveGravity)
    end
    function A:gravity(value)
        local record = self.Gravity
        local current = Workspace:GetAttribute("Gravity")
        if record and current ~= record.Applied then
            self:issue("Gravity", "重力已被其他代码更新，暂停写入")
            if value == nil then self.Gravity = nil end
            return false
        end
        if value == nil then
            if record then Workspace:SetAttribute("Gravity", record.Original); self.Gravity = nil end
        else
            if not record then record = {Original = current}; self.Gravity = record end
            record.Applied = value
            if current ~= value then Workspace:SetAttribute("Gravity", value) end
        end
        return true
    end
    function A:destroy()
        if self.Dead then return end
        self.Dead = true
        self:releaseShot()
        for index = #self.Connections, 1, -1 do pcall(function() self.Connections[index]:Disconnect() end) end
        table.clear(self.Connections)
        for group in pairs(self.Changes) do if not self:restore(group) then self:issue(group, "卸载时状态恢复失败") end end
        self:gravity(nil)
    end
    -- Legacy call sites can be built before the server has replicated assets.
    for _, name in ipairs({"Gun", "Weapons", "Match", "Camera", "Move", "Config", "Loadout",
        "Recoil", "Signal", "Ballistics", "Prediction", "Network", "Grenade", "Physics"}) do A:module(name) end
    return A
end
end)()(Runtime, ReplicatedStorage, Players, Workspace, RunService)
-- XGS_FRAMEWORK_ADAPTER_END

--// 隐藏 UI 容器
--    gethui() 是执行器提供的受保护容器(通常挂在 CoreGui 下), game 侧的脚本
--    用 GetDescendants / FindFirstChild 扫不到, 也不会随角色重生被删。
--    拿不到就退 CoreGui, 再退 PlayerGui —— 保证任何执行器都不会因为缺函数崩。
local HUI = (function()
    local ok, h = pcall(function() return gethui and gethui() end)
    if ok and h then return h end
    local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui")
end)()

--// 3D 视觉容器
--    这里有个绕不过去的引擎限制: Part 只有在 Workspace 的子树里才会被渲染,
--    挂进 gethui()(= CoreGui 侧) 的 Part 是彻底不显示的, 所以曳光弹、投掷物
--    预测线这类"必须看得见"的东西没法真的挂 gethui()。
--    折中方案: 挂在 CurrentCamera 底下 —— Camera 本身是 Workspace 的子孙,
--    部件照样渲染; 但它不在 workspace:GetChildren() 里, 能躲开大部分按
--    workspace 顶层子节点做的枚举扫描(和默认刀 clone 用的是同一招)。
--    另外也趁机不再借用游戏的 MiscStorage: Client_2.txt:1894 会
--    MiscStorage:ClearAllChildren(), 挂在那儿的曳光弹会被游戏自己清掉。
local VIS = {}
do
    local folder
    function VIS.get()
        local cam = Workspace.CurrentCamera
        if not folder then
            folder = Instance.new("Folder")
            folder.Name = TAG
            folder.Archivable = false
        end
        -- Camera 在部分场景会整体重建, 这里跟着搬, 不重建容器,
        -- 免得把子节点(投掷预测的小球)一起销毁
        if cam then
            if folder.Parent ~= cam then folder.Parent = cam end
        elseif folder.Parent ~= Workspace then
            folder.Parent = Workspace
        end
        return folder
    end
    function VIS.clear()
        if folder then pcall(function() folder:Destroy() end); folder = nil end
    end
    -- 只读: 不触发创建/搬家。射线过滤表里要用它, 但不想因为一次射线
    -- 就把容器从 Camera 搬回 Workspace。
    function VIS.peek()
        return folder
    end
    -- CurrentCamera 会被整个替换(重生/观战切换), 换的时候就跟着搬过去。
    -- 用属性变更信号而不是每帧轮询, 平时零开销。
    pcall(function()
        reg(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
            pcall(VIS.get)
        end))
    end)
    Runtime.Defer(function() pcall(VIS.get) end)
end

-- XGS_ZENTH_UI_BEGIN
-- Zenth UI (Aether slim, https://github.com/ZenthHub/zenth-ui) 内嵌源码；适配层保留原 Library/Options 门面。
local function LoadZenthLibrary()
-- =====================================================================
-- Aether UI - consolidated single file (compact build)
-- Base 4.0 + patches 4.1 .. 9.1 merged into one file.
-- Public API, saved-file formats and worker endpoints are unchanged.
-- Dense layout: same token stream as the full build (verified), so
-- behaviour is identical; only whitespace and comments were removed.
-- =====================================================================
-- SECTION 1 - SERVICES, HELPERS, UTIL & THEME
local cloneref=cloneref or function (o)return o end local function Svc(n)return cloneref(game:GetService(n))end local Players=Svc("Players")local RunService=Svc("RunService")
local UIS=Svc("UserInputService")local TweenService=Svc("TweenService")local HttpService=Svc("HttpService")local CoreGui=Svc("CoreGui")local Stats=Svc("Stats")
local GuiService=Svc("GuiService")local Market=Svc("MarketplaceService")local Teleport=Svc("TeleportService")local TextService=Svc("TextService")local LocalPlayer=Players.LocalPlayer
local function PickFont(...)
		for _,n in ipairs({...})do
				local ok,f=pcall(function ()return Enum.Font[n]end)if ok and f then return f end
		end return Enum.Font.Gotham
end
local Lib={Version="4.0.0",Name="Aether",ConfigFolder="Aether",Flags={},Options={},Toggles={},Registry={},Connections={},Keybinds={},Panels={},Rainbows={},
Unloaded=false,Visible=true,Popup=nil,Scale=1,NotifyEnabled=true,UserScaled=false,ESPOptions={},ESPHooks={},PreviewTarget=nil,ImgAssets={},PreviewCache={},BlockList={},
LinkPreviews=true,ShowImages=true,ShareServer=true,Touch=UIS.TouchEnabled and not UIS.KeyboardEnabled,ToggleKey=Enum.KeyCode.RightShift,AnimMode="Full",AnimSpeed=1,ShowPill=true,Font=PickFont("BuilderSansMedium",
"GothamMedium"),FontBold=PickFont("BuilderSansBold","GothamBold"),IconSources={"https://raw.githubusercontent.com/Footagesus/Icons/main/Main.lua",
"https://raw.githubusercontent.com/Footagesus/Icons/main/Main-v2.lua",},CustomIcons={},DefaultChatUrl="https://aether-chat.j6n7.workers.dev",PtrShift=Vector2.zero,StartTime=os.clock(),}
Lib.Theme={Bg=Color3.fromRGB(14,14,17),Surface=Color3.fromRGB(18,18,22),Card=Color3.fromRGB(21,21,26),Field=Color3.fromRGB(29,29,35),
FieldHover=Color3.fromRGB(37,37,44),Stroke=Color3.fromRGB(40,40,48),Accent=Color3.fromRGB(86,182,170),OnAccent=Color3.fromRGB(10,16,15),Text=Color3.fromRGB(226,
228,234),SubText=Color3.fromRGB(140,144,157),Dim=Color3.fromRGB(92,95,107),Good=Color3.fromRGB(92,184,128),Bad=Color3.fromRGB(224,96,104),
Warn=Color3.fromRGB(222,174,86),}
Lib.Themes={Dark={Bg=Color3.fromRGB(14,14,17),Surface=Color3.fromRGB(18,18,22),Card=Color3.fromRGB(21,21,26),Field=Color3.fromRGB(29,29,35),
FieldHover=Color3.fromRGB(37,37,44),Stroke=Color3.fromRGB(40,40,48),Text=Color3.fromRGB(226,228,234),SubText=Color3.fromRGB(140,144,157),Dim=Color3.fromRGB(92,
95,107)},Midnight={Bg=Color3.fromRGB(9,11,20),Surface=Color3.fromRGB(13,16,28),Card=Color3.fromRGB(16,20,34),Field=Color3.fromRGB(24,29,48),
FieldHover=Color3.fromRGB(32,38,62),Stroke=Color3.fromRGB(36,43,68),Text=Color3.fromRGB(224,230,245),SubText=Color3.fromRGB(135,146,175),Dim=Color3.fromRGB(86,
96,125)},Graphite={Bg=Color3.fromRGB(24,24,26),Surface=Color3.fromRGB(30,30,33),Card=Color3.fromRGB(35,35,38),Field=Color3.fromRGB(45,45,49),
FieldHover=Color3.fromRGB(56,56,61),Stroke=Color3.fromRGB(62,62,68),Text=Color3.fromRGB(235,235,238),SubText=Color3.fromRGB(160,160,168),Dim=Color3.fromRGB(110,
110,118)},Mocha={Bg=Color3.fromRGB(19,15,14),Surface=Color3.fromRGB(25,20,18),Card=Color3.fromRGB(30,24,22),Field=Color3.fromRGB(41,33,30),
FieldHover=Color3.fromRGB(53,43,39),Stroke=Color3.fromRGB(60,49,45),Text=Color3.fromRGB(240,230,224),SubText=Color3.fromRGB(165,148,139),Dim=Color3.fromRGB(115,
99,91)},Forest={Bg=Color3.fromRGB(12,17,14),Surface=Color3.fromRGB(16,22,18),Card=Color3.fromRGB(19,27,22),Field=Color3.fromRGB(27,38,31),
FieldHover=Color3.fromRGB(35,49,40),Stroke=Color3.fromRGB(40,56,46),Text=Color3.fromRGB(222,236,227),SubText=Color3.fromRGB(135,160,144),Dim=Color3.fromRGB(88,
109,96)},Light={Bg=Color3.fromRGB(244,245,248),Surface=Color3.fromRGB(236,238,243),Card=Color3.fromRGB(255,255,255),Field=Color3.fromRGB(230,233,240),
FieldHover=Color3.fromRGB(218,222,232),Stroke=Color3.fromRGB(206,211,223),Text=Color3.fromRGB(28,31,40),SubText=Color3.fromRGB(88,94,110),Dim=Color3.fromRGB(140,
146,162)},Glass={Bg=Color3.fromRGB(10,10,12),Surface=Color3.fromRGB(16,16,20),Card=Color3.fromRGB(22,22,26),Field=Color3.fromRGB(30,30,36),
FieldHover=Color3.fromRGB(42,42,50),Stroke=Color3.fromRGB(68,70,80),Accent=Color3.fromRGB(238,240,245),OnAccent=Color3.fromRGB(14,14,18),Text=Color3.fromRGB(242,243,246),SubText=Color3.fromRGB(162,165,176),Dim=Color3.fromRGB(104,108,120)},}
local function Merge(d,g)
		local o={}for k,v in pairs(d)do o[k]=v end for k,v in pairs(g or {})do o[k]=v end return o
end local function Round(n,d)local m=10^(d or 0)return math.floor(n*m+0.5)/m end local function Clamp(n,a,b)return math.max(a,math.min(b,n))end local function Lerp(a,b,t)return a+(b-a)*t end
local function Map(n,a,b,c,d)if b==a then return c end return c+(n-a)*(d-c)/(b-a)end local function Trim(s)return (tostring(s):gsub("^%s+",""):gsub("%s+$",""))end
local function IndexOf(t,v)for i,x in ipairs(t)do if x==v then return i end end end local function H(n)return Lib.Touch and math.floor(n*1.1+0.5)or n end
local function ToHex(c)return string.format("%02X%02X%02X",math.floor(c.R*255+0.5),math.floor(c.G*255+0.5),math.floor(c.B*255+0.5))end local function FromHex(hex)
		hex=tostring(hex):gsub("#","")if #hex==3 then hex=hex:sub(1,1):rep(2)..hex:sub(2,2):rep(2)..hex:sub(3,3):rep(2)end if #hex~=6 then return nil end
		local r,g,b=tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16)if not (r and g and b)then return nil end return Color3.fromRGB(r,g,b)
end local function Clock(sec)
		sec=math.max(0,math.floor(sec))local h,m,s=math.floor(sec/3600),math.floor(sec%3600/60),sec%60 if h>0 then return string.format("%dh %02dm %02ds",h,m,s)end
		return string.format("%dm %02ds",m,s)
end local function Measure(text,size,font,maxW)
		local ok,v=pcall(function ()return TextService:GetTextSize(text,size,font,Vector2.new(maxW,10000))end)if ok and v then return v end return Vector2.new(maxW,size+2)
end local function CloneChar(char)
		local saved={}for _,d in ipairs(char:GetDescendants())do
				if not d.Archivable then
						table.insert(saved,d)pcall(function ()d.Archivable=true end)
				end
		end local was=char.Archivable pcall(function ()char.Archivable=true end)local ok,clone=pcall(function ()return char:Clone()end)pcall(function ()char.Archivable=was end)
		for _,d in ipairs(saved)do pcall(function ()d.Archivable=false end)end if ok and clone then return clone end
end Lib.Util={Merge=Merge,Round=Round,Clamp=Clamp,Lerp=Lerp,Map=Map,Trim=Trim,ToHex=ToHex,FromHex=FromHex,Clock=Clock}local function Safe(fn,...)
		if type(fn)~="function"then return end local ok,err=pcall(fn,...)if not ok then warn("[Aether] "..tostring(err))end return ok
-- SECTION 2 - CORE UI FACTORIES, ICONS, POPUPS, TOOLTIPS, INPUT
end local STAGE={}local Signal={}Signal.__index=Signal function Signal.new()return setmetatable({_h={}},Signal)end function Signal:Connect(fn)
		local h={fn=fn,alive=true}table.insert(self._h,h)return {Disconnect=function ()h.alive=false end}
end function Signal:Fire(...)
		for i=#self._h,1,-1 do if not self._h[i].alive then table.remove(self._h,i)end end for _,h in ipairs(self._h)do if h.alive then Safe(h.fn,...)end end
end function Lib:Connect(signal,fn)
		local c=signal:Connect(fn)table.insert(self.Connections,c)return c
end function Lib:Themed(inst,prop,key)
		table.insert(self.Registry,{inst,prop,key})inst[prop]=self.Theme[key]
end STAGE.Lib_SetThemeColor_1=function (self,key,color)
		self.Theme[key]=color for i=#self.Registry,1,-1 do
				local r=self.Registry[i]if r[1].Parent==nil then
						table.remove(self.Registry,i)
				elseif r[3]==key then
						pcall(function ()r[1][r[2]]=color end)
				end
		end
end Lib.SetThemeColor=STAGE.Lib_SetThemeColor_1
Lib._Modals={}
function Lib:_RefreshModalsTheme()
	for i=#self._Modals,1,-1 do
		local m=self._Modals[i]
		if not m or not m.Gui or not m.Gui.Parent then
			table.remove(self._Modals,i)
		elseif m.RefreshTheme then
			pcall(m.RefreshTheme,m)
		end
	end
end
do
	local _origSTC=Lib.SetThemeColor
	function Lib:SetThemeColor(key,color)
		local res=_origSTC(self,key,color)
		self:_RefreshModalsTheme()
		return res
	end
end
function Lib:SetAccent(color)
		local lum=0.299*color.R+0.587*color.G+0.114*color.B self:SetThemeColor("OnAccent",lum>0.55 and Color3.fromRGB(10,12,16)or Color3.new(1,1,1))self:SetThemeColor("Accent",color)
		local w=self.MainWindow
		if w then
			if w._RestyleDock then w:_RestyleDock()end
			if w.Tabs then for _,t in ipairs(w.Tabs)do if t.Rail and t.Rail.Style then t.Rail:Style(t==w.ActiveTab,true)end end end
		end
end Lib.Glass,Lib.GlassT={},0 function Lib:_Glass(inst,mult)
		table.insert(self.Glass,{inst,mult or 1})inst.BackgroundTransparency=Clamp(self.GlassT*(mult or 1),0,1)
end function Lib:SetGlass(t)
		self.GlassT=Clamp(tonumber(t)or 0,0,0.8)for i=#self.Glass,1,-1 do
				local g=self.Glass[i]if g[1].Parent==nil then table.remove(self.Glass,i)else g[1].BackgroundTransparency=Clamp(self.GlassT*g[2],0,1)end
		end
end function Lib:SetTheme(name)
		local t=self.Themes[name]if not t then return false end for k,v in pairs(t)do self:SetThemeColor(k,v)end
		if name=="Glass"then
			self:SetGlass(0.24)
			local w=self.MainWindow if w and w._RestyleDock then w:_RestyleDock()end
		elseif self._lastTheme=="Glass"then
			local op=self.Options and self.Options.WinOpacity and (tonumber(self.Options.WinOpacity.Value)or 0)or 0
			self:SetGlass(op/100)
		end
		self._lastTheme=name
		local w=self.MainWindow
		if w and w.Tabs then for _,t in ipairs(w.Tabs)do if t.Rail and t.Rail.Style then t.Rail:Style(t==w.ActiveTab,true)end end end
		if self._Tables then for _,tb in ipairs(self._Tables)do if tb._RefreshTheme then pcall(tb._RefreshTheme,tb)end end end
		return true
end local TextClasses={TextLabel=true,TextButton=true,TextBox=true}
local BorderClasses={Frame=true,ScrollingFrame=true,TextButton=true,TextLabel=true,TextBox=true,ImageLabel=true,ImageButton=true,ViewportFrame=true}local function New(class,props,children)
		local inst=Instance.new(class)props=props or {}local theme,parent=props.Theme,props.Parent if BorderClasses[class]then inst.BorderSizePixel=0 end if TextClasses[class]then
				inst.BackgroundTransparency=1 inst.Font=Lib.Font inst.TextSize=13 if class=="TextButton"then inst.AutoButtonColor=false end if class=="TextBox"then inst.ClearTextOnFocus=false end
				if props.TextColor3==nil and not (theme and theme.TextColor3)then
						theme=theme or {}theme.TextColor3="Text"
				end
		end if class=="ImageLabel"or class=="ImageButton"then inst.BackgroundTransparency=1 end if class=="ScrollingFrame"then
				inst.BackgroundTransparency=1 inst.ScrollBarImageColor3=Lib.Theme.Stroke inst.ScrollBarThickness=3 inst.CanvasSize=UDim2.new()inst.ScrollingDirection=Enum.ScrollingDirection.Y
				inst.BottomImage="rbxasset://textures/ui/Scroll/scroll-middle.png"inst.TopImage="rbxasset://textures/ui/Scroll/scroll-middle.png"
				inst.MidImage="rbxasset://textures/ui/Scroll/scroll-middle.png"
		end for k,v in pairs(props)do if k~="Theme"and k~="Parent"then inst[k]=v end end if theme then for prop,key in pairs(theme)do Lib:Themed(inst,prop,key)end end
		for _,child in ipairs(children or {})do child.Parent=inst end if parent then inst.Parent=parent end return inst
end local function Corner(p,r)return New("UICorner",{CornerRadius=UDim.new(0,r or 5),Parent=p})end local function Stroke(p,key,th,tr)
		return New("UIStroke",{Thickness=th or 1,Transparency=tr or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Theme={Color=key or "Stroke"},Parent=p})
end local function Pad(p,l,t,r,b)
		return New("UIPadding",{PaddingLeft=UDim.new(0,l or 0),PaddingTop=UDim.new(0,t or l or 0),PaddingRight=UDim.new(0,r or l or 0),PaddingBottom=UDim.new(0,b or t or l or 0),Parent=p})
end local function List(p,pad,dir,ha,va)
		return New("UIListLayout",{Padding=UDim.new(0,pad or 0),FillDirection=dir or Enum.FillDirection.Vertical,HorizontalAlignment=ha or Enum.HorizontalAlignment.Left,
		VerticalAlignment=va or Enum.VerticalAlignment.Top,SortOrder=Enum.SortOrder.LayoutOrder,Parent=p})
end local function AnimDur(d)
	if Lib.AnimMode=="Off"then return 0 end
	local mult=(Lib.AnimMode=="Fast")and 0.55 or 1
	local spd=math.max(0.25,tonumber(Lib.AnimSpeed)or 1)
	return math.max(0.01,(d or 0.14)*mult/spd)
end
local function CreateCornerGrip(parent,radius,zBase)
	local r=math.max(6,tonumber(radius)or 10)
	local z=zBase or 50
	local grip=New("TextButton",{Name="ResizeGrip",Text="",Size=UDim2.fromOffset(math.max(20,r+10),math.max(20,r+10)),AnchorPoint=Vector2.new(1,1),Position=UDim2.fromScale(1,1),ZIndex=z,AutoButtonColor=false,BackgroundTransparency=1,Parent=parent})
	local clip=New("Frame",{Name="ArcClip",AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,2,1,2),Size=UDim2.fromOffset(r+6,r+6),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=z,Parent=grip})
	local ring=New("Frame",{Name="ArcRing",AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-2,1,-2),Size=UDim2.fromOffset(r*2+2,r*2+2),BackgroundTransparency=1,ZIndex=z+1,Parent=clip})
	Corner(ring,r+1)
	local st=Instance.new("UIStroke")
	st.Thickness=2.2
	st.Color=Lib.Theme.SubText
	st.Transparency=0.35
	st.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	st.Parent=ring
	local function SetActive(on)
		local col=on and Lib.Theme.Accent or Lib.Theme.SubText
		local tr=on and 0 or 0.35
		local th=on and 2.8 or 2.2
		TweenService:Create(st,TweenInfo.new(AnimDur(0.11),Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Color=col,Transparency=tr,Thickness=th}):Play()
	end
	return grip,st,SetActive
end
local function AttachRipple(btn,tintKey)
	if not btn or not btn:IsA("GuiButton")then return end
	btn.ClipsDescendants=true
	btn.InputBegan:Connect(function (input)
		if not Lib.IsPress or not Lib.IsPress(input)or AnimDur(0.1)<=0 then return end
		local p=Lib.Pointer(input)-btn.AbsolutePosition
		local sz=btn.AbsoluteSize
		local maxD=math.max(sz.X,sz.Y)*2.2
		local r=New("Frame",{Name="Ripple",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(p.X,p.Y),Size=UDim2.fromOffset(8,8),BackgroundTransparency=0.76,ZIndex=btn.ZIndex+1,Theme={BackgroundColor3=tintKey or "Text"},Parent=btn})
		Corner(r,maxD/2)
		Lib.Tween(r,{Size=UDim2.fromOffset(maxD,maxD),BackgroundTransparency=1},0.34,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		task.delay(math.max(AnimDur(0.36),0.04),function ()if r.Parent then r:Destroy()end end)
	end)
end
local function AttachOverscroll(sf)
	if not sf or not sf:IsA("ScrollingFrame")then return end
	local child=nil
	local resetGen=0
	local offset=0
	sf.InputChanged:Connect(function (i)
		if i.UserInputType~=Enum.UserInputType.MouseWheel or AnimDur(0.1)<=0 then return end
		if not child or not child.Parent then
			for _,c in ipairs(sf:GetChildren())do if c:IsA("Frame")then child=c break end end
		end
		if not child then return end
		local maxY=math.max(0,sf.AbsoluteCanvasSize.Y-sf.AbsoluteSize.Y)
		local dir=i.Position.Z
		local atTop=(sf.CanvasPosition.Y<=1 and dir>0)
		local atBot=(sf.CanvasPosition.Y>=maxY-1 and dir<0)
		if not atTop and not atBot then return end
		resetGen=resetGen+1 local g=resetGen
		local step=dir*7
		offset=Clamp(offset+step,-12,12)
		local damped=offset/(1+math.abs(offset)/14)
		child.Position=UDim2.fromOffset(0,damped)
		task.delay(0.08,function ()
			if resetGen==g and child and child.Parent then
				offset=0
				Lib.Tween(child,{Position=UDim2.fromOffset(0,0)},0.26,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
			end
		end)
	end)
end
local function Tween(inst,props,d,style,dir)
	if typeof(inst)=="Instance"and type(props)=="table"then
		if props.BackgroundTransparency~=nil and (inst:GetAttribute("p75bar")or inst:GetAttribute("p70flat"))then
			local rest,n={},0 for k,v in pairs(props)do
				if k~="BackgroundTransparency"then rest[k]=v n=n+1 end
			end if n==0 then
				return {Completed=Signal.new(),Cancel=function ()end,Play=function ()end,Pause=function ()end}
			end props=rest
		end
	end
	local dur=AnimDur(d or 0.14)
	if dur<=0 then
		for k,v in pairs(props)do pcall(function ()inst[k]=v end)end
		return {Completed=Signal.new(),Cancel=function ()end,Play=function ()end,Pause=function ()end}
	end
	local t=TweenService:Create(inst,TweenInfo.new(dur,style or Enum.EasingStyle.Quad,dir or Enum.EasingDirection.Out),props)t:Play()return t
end local function Sink(f)f.Active=true return f end Lib.New,Lib.Corner,Lib.Stroke,Lib.Pad,Lib.List,Lib.Tween,Lib.Sink=New,Corner,Stroke,Pad,List,Tween,Sink
Lib.AttachRipple,Lib.AttachOverscroll,Lib.AnimDur=AttachRipple,AttachOverscroll,AnimDur
Lib.AddTopHighlight=function (f,inset)
	local pad=inset or 6
	return New("Frame",{Name="CardTopHighlight",Size=UDim2.new(1,-pad*2,0,1),Position=UDim2.fromOffset(pad,0),BackgroundColor3=WHITE,BackgroundTransparency=0.94,BorderSizePixel=0,ZIndex=2,Parent=f})
end
local X,Y=Enum.AutomaticSize.X,Enum.AutomaticSize.Y local LEFT,CENTER,RIGHT=Enum.TextXAlignment.Left,Enum.TextXAlignment.Center,Enum.TextXAlignment.Right local WHITE=Color3.new(1,1,1)
local function Wrap(label,container,extra,minH)
		label.TextWrapped=true label.AutomaticSize=Enum.AutomaticSize.None minH=minH or 14 local function Fit()
				if setthreadidentity then pcall(setthreadidentity,8)end
				pcall(function ()
						if not label.Parent then return end local h=math.max(math.ceil(label.TextBounds.Y),minH)local sx=label.Size.X
						if label.Size.Y.Offset~=h then label.Size=UDim2.new(sx.Scale,sx.Offset,0,h)end if container and container.Parent then
								local cs=container.Size container.Size=UDim2.new(cs.X.Scale,cs.X.Offset,0,h+(extra or 0))
						end
				end)
		end label:GetPropertyChangedSignal("TextBounds"):Connect(Fit)label:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit)label:GetPropertyChangedSignal("Text"):Connect(function ()task.defer(Fit)end)Fit()task.defer(Fit)
end function Lib.KnobOn()
		local c=Lib.Theme.Accent return (0.299*c.R+0.587*c.G+0.114*c.B)>0.6 and Lib.Theme.OnAccent or WHITE
end local function Fetch(url)
		local ok,body=pcall(function ()return game:HttpGet(url)end)if ok and type(body)=="string"and #body>0 then return body end
		local req=(syn and syn.request)or request or http_request or (http and http.request)or (fluxus and fluxus.request)if req then
				local ok2,res=pcall(req,{Url=url,Method="GET"})if ok2 and type(res)=="table"and res.StatusCode==200 and type(res.Body)=="string"then return res.Body end
		end
end local IconMod,IconInit,IconCache=nil,false,{}local function Probe(mod)
		local ok,r=pcall(function ()local fn=mod.Icon or mod.GetIcon or mod.icon return fn("x")end)return ok and r~=nil
end local function InitIcons()
		if IconInit then return end IconInit=true for _,src in ipairs(Lib.IconSources)do
				local body=Fetch(src)local fn=body and loadstring(body)if fn then
						local ok,mod=pcall(fn)if ok and type(mod)=="table"then
								if mod.SetIconsType then pcall(mod.SetIconsType,"lucide")end if Probe(mod)then IconMod=mod break end
						end
				end
		end
end local function ToAsset(i)if type(i)=="number"then return "rbxassetid://"..i end return tostring(i)end local function ResolveIcon(name)
		name=tostring(name)if IconCache[name]~=nil then return IconCache[name]or nil end local res=false if Lib.CustomIcons[name]then
				res={Image=Lib.CustomIcons[name]}
		elseif name:find("rbxasset")then
				res={Image=name}
		elseif IconMod then
				local ok,r=pcall(function ()local fn=IconMod.Icon or IconMod.GetIcon or IconMod.icon return fn(name)end)if ok and r then
						if type(r)=="string"then
								res={Image=r}
						elseif type(r)=="table"then
								local img=r[1]or r.Image or r.Id or r.id local rect=type(r[2])=="table"and r[2]or r local pos=rect.ImageRectPosition or rect.ImageRectOffset or rect.Position
								local sz=rect.ImageRectSize or rect.Size if img then res={Image=img,Pos=pos,Size=sz}end
						end
				end
		end IconCache[name]=res return res or nil
end STAGE.Lib_Icon_1=function (name,size,key,props,fallback)
		local img=New("ImageLabel",Merge({Size=UDim2.fromOffset(size,size),Theme={ImageColor3=key or "SubText"}},props))local r=ResolveIcon(name)if r then
				img.Image=ToAsset(r.Image)if r.Pos then img.ImageRectOffset=r.Pos end if r.Size then img.ImageRectSize=r.Size end
		else
				New("TextLabel",{Text=fallback or "•",Font=Lib.FontBold,TextSize=math.max(size-2,8),Size=UDim2.fromScale(1,1),Theme={TextColor3=key or "SubText"},Parent=img})
		end return img
end Lib.Icon=STAGE.Lib_Icon_1 local function Tint(img,color,d)
		Tween(img,{ImageColor3=color},d or 0.14)local t=img:FindFirstChildOfClass("TextLabel")if t then Tween(t,{TextColor3=color},d or 0.14)end
end local function IconButton(parent,icon,fallback,size,tip,hover,restT)
		restT=restT or 1 local b=New("TextButton",{Text="",Size=UDim2.fromOffset(size,size),ZIndex=3,Parent=parent})
		local fill=New("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=restT,Theme={BackgroundColor3=hover=="Bad"and "Bad"or "Field"},Parent=b})Corner(fill,6)
		if restT<1 then Stroke(fill,"Stroke",1,0.4)end local img=Lib.Icon(icon,14,"SubText",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=4,Parent=b},fallback)
		local api={Button=b,Icon=img,Rest="SubText",Fill=fill}
		b.MouseEnter:Connect(function ()if restT<1 then Tween(fill,{BackgroundColor3=Lib.Theme.FieldHover},0.08)else Tween(fill,{BackgroundTransparency=hover=="Bad"and 0.8 or 0.35},
		0.08)end Tint(img,Lib.Theme[hover or "Text"],0.1)end)
		b.MouseLeave:Connect(function ()if restT<1 then Tween(fill,{BackgroundColor3=Lib.Theme.Field},0.1)else Tween(fill,{BackgroundTransparency=1},0.1)end Tint(img,Lib.Theme[api.Rest],0.1)end)
		if tip then Lib:AddTooltip(b,tip)end return api
end local function GetGuiParent()
		local ok,parent=pcall(function ()if gethui then return gethui()end end)if ok and parent then return parent end ok,parent=pcall(function ()return CoreGui end)if ok and parent then
				local test=Instance.new("Folder")local okp=pcall(function ()test.Parent=parent end)test:Destroy()if okp then return parent end
		end return LocalPlayer:WaitForChild("PlayerGui")
end local function MakeGui(order)
		local c={}for i=1,12 do c[i]=string.char(math.random(97,122))end local gui=Instance.new("ScreenGui")gui.Name,gui.ResetOnSpawn,gui.IgnoreGuiInset=table.concat(c),false,true
		gui.ZIndexBehavior,gui.DisplayOrder=Enum.ZIndexBehavior.Sibling,order if syn and syn.protect_gui then pcall(syn.protect_gui,gui)end gui.Parent=GetGuiParent()return gui
end Lib.Gui,Lib.Overlay=MakeGui(900),MakeGui(960)if getgenv then
		local env=getgenv()if type(env.__AetherUI)=="table"and env.__AetherUI.Unload and env.__AetherUI~=Lib then pcall(function ()env.__AetherUI:Unload()end)end env.__AetherUI=Lib
end local function GetViewport()
		local s=Lib.Gui.AbsoluteSize if s.X>0 and s.Y>0 then return s end local cam=workspace.CurrentCamera return cam and cam.ViewportSize or Vector2.new(1280,720)
end local function IsPress(i)return i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch end
local function IsMove(i)return i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch end local function Pointer(input)
		if input and input.UserInputType==Enum.UserInputType.Touch then
				return Vector2.new(input.Position.X,input.Position.Y+(Lib.TouchDY or GuiService:GetGuiInset().Y))
		end return UIS:GetMouseLocation()+Lib.PtrShift
end local function IsOver(frame,pos)
		if not frame or not frame.Parent then return false end local m=pos or Pointer()local p,s=frame.AbsolutePosition,frame.AbsoluteSize
		return m.X>=p.X and m.X<=p.X+s.X and m.Y>=p.Y and m.Y<=p.Y+s.Y
end local function Press(btn,fn)
		local last=0 local function Go()
				if os.clock()-last<0.25 then return end last=os.clock()fn()
		end btn.InputBegan:Connect(function (i)if i.UserInputType==Enum.UserInputType.MouseButton1 then Go()end end)btn.Activated:Connect(Go)
end local function LockScroll(inst,locked)
		local sf=inst:FindFirstAncestorWhichIsA("ScrollingFrame")if sf then sf.ScrollingEnabled=not locked end local w=Lib.MainWindow
		if w then for _,t in ipairs(w.Tabs)do t.Scroll.ScrollingEnabled=not locked end end
end Lib.IsOver,Lib.IsPress,Lib.IsMove,Lib.Pointer,Lib.GetViewport,Lib.Press=IsOver,IsPress,IsMove,Pointer,GetViewport,Press if not Lib.Touch then
		local insetY=GuiService:GetGuiInset().Y local cands,seen={},{}for _,y in ipairs({0,insetY,-insetY,36,-36,58,-58})do
				if not seen[y]then seen[y]=true table.insert(cands,y)end
		end local pg=MakeGui(995)Lib.ProbeGui=pg local votes,probes,total,frames,done={},{},0,0,false for i=1,#cands do
				votes[i]=0 local p=Instance.new("Frame")p.AnchorPoint,p.Size=Vector2.new(0.5,0.5),UDim2.fromOffset(12,12)p.BackgroundTransparency,p.BorderSizePixel=1,0 p.Parent=pg
				p.MouseMoved:Connect(function ()votes[i]=votes[i]+1 total=total+1 end)probes[i]=p
		end
		Lib:Connect(RunService.RenderStepped,function ()if done then return end frames=frames+1 local m,o=UIS:GetMouseLocation(),pg.AbsolutePosition for i,y in ipairs(cands)do probes[i].
		Position=UDim2.fromOffset(m.X-o.X,m.Y+y-o.Y)end if total>=30 then local best=1 for i=2,#cands do if votes[i]>votes[best]then best=i end end if votes[best]>=total*0.6
		then Lib.PtrShift=Vector2.new(0,cands[best])end done=true elseif frames>2400 then done=true end if done then pcall(function ()pg:Destroy()end)Lib.ProbeGui=nil end end)
end local function OverlayOrigin()
		local ok,p=pcall(function ()return Lib.Overlay.AbsolutePosition end)return (ok and p)or Vector2.zero
end local function WinBounds()
		local w=Lib.MainWindow if not w or not w.Main or not w.Main.Parent or w.Minimized then return nil end local o=OverlayOrigin()local p,s=w.Main.AbsolutePosition-o,w.Main.AbsoluteSize
		return {p.X+6,p.Y+6,p.X+s.X-6,p.Y+s.Y-6}
end local function PlaceBelow(anchor,w,h,gap,alignRight,bounds)
		local origin=OverlayOrigin()local ap,as=anchor.AbsolutePosition-origin,anchor.AbsoluteSize local vp=Lib.Overlay.AbsoluteSize gap=gap or 4 local function Room(b)
				local minX,minY,maxX,maxY=4,4,vp.X-4,vp.Y-4 if b then
						minX,minY=math.max(minX,b[1]),math.max(minY,b[2])maxX,maxY=math.min(maxX,b[3]),math.min(maxY,b[4])
				end return minX,minY,maxX,maxY,maxY-(ap.Y+as.Y)-gap,ap.Y-gap-minY
		end local minX,minY,maxX,maxY,below,above=Room(bounds)if bounds and math.max(below,above)<math.min(h,90)then
				minX,minY,maxX,maxY,below,above=Room(nil)
		end local useBelow if below>=h then useBelow=true elseif above>=h then useBelow=false else useBelow=below>=above end local hh=math.min(h,math.max(useBelow and below or above,24))
		local y=useBelow and (ap.Y+as.Y+gap)or (ap.Y-gap-hh)local x=alignRight and (ap.X+as.X-w)or ap.X x=Clamp(x,minX,math.max(minX,maxX-w))return Vector2.new(x,y),hh
end local function PlaceAt(pos,w,h)
		local vp=Lib.Overlay.AbsoluteSize local p=pos-OverlayOrigin()return Vector2.new(Clamp(p.X,4,math.max(4,vp.X-w-4)),Clamp(p.Y,4,math.max(4,vp.Y-h-4)))
end  function Lib:_Catcher()
		if self._catcher and self._catcher.Parent then return self._catcher end
		local c=New("TextButton",{Name="PopupCatcher",Text="",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=2,Visible=false,Active=true,Parent=self.Overlay})
		c.InputBegan:Connect(function (i)if IsPress(i)then Lib:ClosePopup()end end)
		c.InputChanged:Connect(function (i)if i.UserInputType==Enum.UserInputType.MouseWheel then Lib:ClosePopup()end end)self._catcher=c return c
end function Lib:OpenPopup(frame,closeFn,ignore,noCatch)
		self:ClosePopup()self.Popup={Frame=frame,Close=closeFn,Ignore=ignore,NoCatch=noCatch}if not noCatch then self:_Catcher().Visible=true end
end function Lib:ClosePopup()
		local p=self.Popup self.Popup=nil if self._catcher then self._catcher.Visible=false end if p then Safe(p.Close)end
end
Lib:Connect(UIS.InputBegan,function (input)local p=Lib.Popup if p and p.NoCatch and IsPress(input)then local pos=Pointer(input)if not IsOver(p.Frame,
pos)and not (p.Ignore and IsOver(p.Ignore,pos))then task.defer(function ()if Lib.Popup==p then Lib:ClosePopup()end end)end end end)
Lib:Connect(RunService.Heartbeat,function ()local c,p=Lib._catcher,Lib.Popup if p and (not p.Frame or not p.Frame.Parent or not p.Frame.Visible)then Lib.Popup,p=nil,
nil end if c and c.Visible and (not p or p.NoCatch)then c.Visible=false end end)
do
		local tip=New("TextLabel",{Name="Tooltip",Visible=false,AutomaticSize=Enum.AutomaticSize.XY,Size=UDim2.new(),TextSize=11,BackgroundTransparency=0.06,
		Theme={BackgroundColor3="Card",TextColor3="Text"},ZIndex=50,Parent=Lib.Overlay})
		Corner(tip,5)Stroke(tip,"Stroke",1,0.52)Pad(tip,8,4,8,4)local source=nil function Lib:AddTooltip(inst,text)
				if Lib.Touch or not text or text==""then return end local hover=false
				inst.MouseEnter:Connect(function ()hover=true task.delay(0.42,function ()if hover and not Lib.Unloaded then source=text tip.Text=tostring(type(text)=="function"and text()or text)
				tip.Visible=true end end)end)
				inst.MouseLeave:Connect(function ()hover=false tip.Visible=false source=nil end)inst.InputBegan:Connect(function (i)if IsPress(i)then hover=false tip.Visible=false source=nil end end)
		end
		Lib:Connect(RunService.RenderStepped,function ()if tip.Visible then if type(source)=="function"then tip.Text=tostring(source())end local m=UIS:GetMouseLocation()tip.Position=UDim2
		.fromOffset(m.X+12,m.Y+20)end end)
end Lib.FPS=60 do
		local frames,last=0,os.clock()
		Lib:Connect(RunService.RenderStepped,function ()frames=frames+1 local now=os.clock()if now-last>=0.5 then Lib.FPS=math.floor(frames/(now-last)+0.5)frames,last=0,now end end)
end function Lib:GetPing()
		local ok,v=pcall(function ()return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()end)return (ok and v)and math.floor(v+0.5)or 0
end
Lib:Connect(RunService.RenderStepped,function ()if next(Lib.Rainbows)==nil then return end local hue=(os.clock()%6)/6 for p in pairs(Lib.Rainbows)do p.Hue=hue p:_Display()p:
_Fire(p.Transparency)end end)
local KeyShort={LeftControl="LCtrl",RightControl="RCtrl",LeftShift="LShift",RightShift="RShift",LeftAlt="LAlt",RightAlt="RAlt",Return="Enter",Backspace="Bksp",Escape="Esc",
Insert="Ins",Delete="Del",PageUp="PgUp",PageDown="PgDn",CapsLock="Caps",Zero="0",One="1",Two="2",Three="3",Four="4",Five="5",Six="6",Seven="7",Eight="8",
Nine="9"}
local function KeyName(key)
		if key==nil or key=="None"then return "None"end if typeof(key)=="EnumItem"then
				local n=key.Name if key.EnumType==Enum.UserInputType then
						if n=="MouseButton1"then return "MB1"elseif n=="MouseButton2"then return "MB2"elseif n=="MouseButton3"then return "MB3"end
				end return KeyShort[n]or n
		end return tostring(key)
end local function ResolveKey(name)
		if name==nil or name=="None"then return nil end if typeof(name)=="EnumItem"then return name end if name=="MB1"then return Enum.UserInputType.MouseButton1 end
		if name=="MB2"then return Enum.UserInputType.MouseButton2 end if name=="MB3"then return Enum.UserInputType.MouseButton3 end local ok,k=pcall(function ()return Enum.KeyCode[name]end)
		if ok and k then return k end for full,short in pairs(KeyShort)do
				if short==name then
						local ok2,k2=pcall(function ()return Enum.KeyCode[full]end)if ok2 and k2 then return k2 end
				end
		end
end local AvatarCache={}local function GetAvatar(userId,cb,kind,size)
		local key=userId..":"..tostring(kind or "HeadShot")if AvatarCache[key]then cb(AvatarCache[key])return end
		task.spawn(function ()local ok,url=pcall(function ()return (Players:GetUserThumbnailAsync(userId,Enum.ThumbnailType[kind or "HeadShot"],Enum.ThumbnailSize[size or "Size48x48"]))end)
		if ok and url then AvatarCache[key]=url cb(url)end end)
-- SECTION 3 - PANELS & DOCK CORE (panel solver layers live in the patch sections)
end STAGE.Lib__NewPanel_1=function (self,name,frame,startShown)
		local scale=New("UIScale",{Scale=Lib.Scale,Parent=frame})local p={Name=name,Frame=frame,Scale=scale,Enabled=startShown and true or false,_shown=startShown and true or false,_gen=0,_animating=false}
		local function GetFx()
			local st=frame:FindFirstChildOfClass("UIStroke")
			local sh=frame.Parent and frame.Parent:FindFirstChild(frame.Name.."_Shadow")
			local blur=sh and sh:FindFirstChild("Blur")
			return st,blur
		end
		local function CancelTweens()
			if p._tw then for _,tw in ipairs(p._tw)do pcall(function ()tw:Cancel()end)end end
			p._tw={}
		end
		local function Track(inst,props,dur,style,dir)
			local d=AnimDur(dur)
			if d<=0 then
				for k,v in pairs(props)do pcall(function ()inst[k]=v end)end
				return nil
			end
			local tw=TweenService:Create(inst,TweenInfo.new(d,style,dir or Enum.EasingDirection.Out),props)
			table.insert(p._tw,tw)tw:Play()return tw
		end
		local function ActivePill()
			if Lib.FloatingPill and Lib.FloatingPill.Parent and Lib.FloatingPill.Visible then return Lib.FloatingPill end
			if Lib.MobileButton and Lib.MobileButton.Parent and Lib.MobileButton.Visible then return Lib.MobileButton end
			return nil
		end
		local function GetPillGoal(restPos)
			if name~="Window" then return nil end
			local pill=ActivePill()
			if not pill then return nil end
			local pCenter=pill.AbsolutePosition+pill.AbsoluteSize/2
			local curAbs=p._restAbs or frame.AbsolutePosition
			local curSz=p._restAbsSz or frame.AbsoluteSize
			local targetSz=curSz*0.16
			local targetAbs=pCenter-targetSz/2
			return UDim2.new(restPos.X.Scale,restPos.X.Offset+(targetAbs.X-curAbs.X),restPos.Y.Scale,restPos.Y.Offset+(targetAbs.Y-curAbs.Y))
		end
		local function PulsePill()
			local pill=ActivePill()
			local ps=pill and pill:FindFirstChildOfClass("UIScale")
			if not ps or AnimDur(0.1)<=0 then return end
			ps.Scale=1.12
			TweenService:Create(ps,TweenInfo.new(AnimDur(0.22),Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
		end
		local function Restore(st,blur,base)
			-- Always cancel in-flight morph tweens first so a late frame at low FPS can never overwrite frame.Position with pillPos
			CancelTweens()
			if p._restPos then frame.Position=p._restPos end
			scale.Scale=base
			frame.BackgroundTransparency=p._restBg or Clamp(Lib.GlassT,0,1)
			if st and p._restSt~=nil then st.Transparency=p._restSt end
			if blur and p._restBlur~=nil then blur.ImageTransparency=p._restBlur end
			p._animating=false
		end
		frame.Visible=p._shown function p:Refresh(instant)
				local win=Lib.MainWindow local hiddenByMin=self.Side and not self.Moved and win and win.Minimized local want=Lib.Visible and self.Enabled and not hiddenByMin
				if want==self._shown then return end self._shown=want self._gen=self._gen+1 local gen,base=self._gen,Lib.Scale
				local st,blur=GetFx()
				-- Only capture _restPos when the frame is actually visible & idle (never read back a stale pill morph position!)
				if not self._animating and (frame.Visible or self._restPos==nil) then
					self._restPos=frame.Position
					self._restAbs=frame.AbsolutePosition
					self._restAbsSz=frame.AbsoluteSize
					self._restBg=self._keepTransparent and 1 or Clamp(Lib.GlassT,0,1)
					self._restSt=st and st.Transparency or 0
					self._restBlur=blur and blur.ImageTransparency or 0.22
				end
				CancelTweens()
				if instant or AnimDur(0.2)<=0 then
					frame.Visible=want Restore(st,blur,base)return
				end
				local restPos=self._restPos or frame.Position
				local pillPos=GetPillGoal(restPos)
				local targetPos=pillPos or UDim2.new(restPos.X.Scale,restPos.X.Offset,restPos.Y.Scale,restPos.Y.Offset+14)
				local targetScale=pillPos and (base*0.16)or (base*0.90)
				local openScale=pillPos and (base*0.16)or (base*0.92)
				local restBg=self._restBg or 0
				local restSt=self._restSt or 0
				local restBlur=self._restBlur or 0.22
				self._animating=true
				if want then
					if not frame.Visible then
						frame.Visible=true
						scale.Scale=openScale
						frame.Position=targetPos
						frame.BackgroundTransparency=math.min(restBg+(pillPos and 0.65 or 0.35),0.96)
						if st then st.Transparency=math.min(restSt+0.55,0.95)end
						if blur then blur.ImageTransparency=0.95 end
					end
					local od=pillPos and 0.26 or 0.22
					Track(scale,{Scale=base},od,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
					local posTw=Track(frame,{Position=restPos,BackgroundTransparency=restBg},od,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
					if st then Track(st,{Transparency=restSt},0.20,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)end
					if blur then Track(blur,{ImageTransparency=restBlur},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)end
					if pillPos then PulsePill()end
					if posTw then
						posTw.Completed:Once(function ()if self._gen==gen then Restore(st,blur,base)end end)
					else
						task.delay(AnimDur(od)+0.02,function ()if self._gen==gen then Restore(st,blur,base)end end)
					end
				else
					local cd=pillPos and 0.21 or 0.15
					Track(scale,{Scale=targetScale},cd,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
					local posTw=Track(frame,{Position=targetPos,BackgroundTransparency=math.min(restBg+(pillPos and 0.7 or 0.45),1)},cd,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
					if st then Track(st,{Transparency=1},cd-0.02,Enum.EasingStyle.Quad,Enum.EasingDirection.In)end
					if blur then Track(blur,{ImageTransparency=1},cd-0.01,Enum.EasingStyle.Quad,Enum.EasingDirection.In)end
					if posTw then
						posTw.Completed:Once(function ()
							if self._gen==gen then
								frame.Visible=false Restore(st,blur,Lib.Scale)
								if pillPos then PulsePill()end
							end
						end)
					else
						task.delay(AnimDur(cd)+0.02,function ()
							if self._gen==gen then
								frame.Visible=false Restore(st,blur,Lib.Scale)
								if pillPos then PulsePill()end
							end
						end)
					end
				end
		end function p:Set(state,instant)
				self.Enabled=state and true or false self:Refresh(instant)if self.OnChanged then Safe(self.OnChanged,self.Enabled)end
		end Lib.Panels[name]=p if name~="Window"then Lib:_Glass(frame,1)end return p
end Lib._NewPanel=STAGE.Lib__NewPanel_1 function Lib:SetVisible(state)
		self.Visible=state and true or false if not self.Visible then self:ClosePopup()elseif self.MainWindow then task.defer(function ()self.MainWindow:Clamp()end)end
		for _,p in pairs(self.Panels)do p:Refresh()end
end function Lib:ToggleVisible()self:SetVisible(not self.Visible)end
Lib:Connect(UIS.InputBegan,function (input)if UIS:GetFocusedTextBox()then return end if Lib.ToggleKey~=Enum.KeyCode.Unknown and input.KeyCode==Lib.ToggleKey then Lib:ToggleVisible()elseif Lib.MinimizeKey and Lib.MinimizeKey~=Enum.KeyCode.Unknown and input.KeyCode==Lib.MinimizeKey and Lib.MainWindow then Lib.MainWindow:ToggleMinimize()end end)
STAGE.Lib__ApplyScale_1=function (self,s)
		local w=self.MainWindow local old,cx,cy=self.Scale,nil,nil if w and w.Main then
				local p=w.Main.Position cx,cy=p.X.Offset+w.W*old/2,p.Y.Offset+(w.Minimized and 46 or w.H)*old/2
		end self.Scale=Clamp(tonumber(s)or 1,0.5,1.5)for _,p in pairs(self.Panels)do p.Scale.Scale=self.Scale end
		if self._Modals then
			for i=#self._Modals,1,-1 do
				local m=self._Modals[i]
				if not m or not m.Gui or not m.Gui.Parent then table.remove(self._Modals,i)
				else
					if m.ApplyScale then pcall(m.ApplyScale,m,self.Scale)end
					if m.DockedSide and m.PlaceDocked then pcall(m.PlaceDocked,m,m.DockedSide,false)end
				end
			end
		end
		if w then
				w:_Fit()if cx then
						local hh=w.Minimized and 46 or w.H w.Main.Position=UDim2.fromOffset(cx-w.W*self.Scale/2,cy-hh*self.Scale/2)w:Clamp(true)
				end for _,p in pairs(self.Panels)do if p.Side then self:_Place(p)end end
		end
end Lib._ApplyScale=STAGE.Lib__ApplyScale_1 STAGE.Lib_SetScale_1=function (self,s)
		self.UserScaled=true self:_ApplyScale(s)
end Lib.SetScale=STAGE.Lib_SetScale_1
local function AddShadow(target,radius,spread,trans,offsetY)
	if not target or not target.Parent then return nil end
	if target.ZIndex<2 then target.ZIndex=2 end
	local w=target.Size.X.Offset
	if not spread then spread=(w>0 and w<340)and 72 or ((w>=600)and 128 or 100)end
	trans=trans or 0.22
	offsetY=offsetY or 6
	local sh=Instance.new("Frame")
	sh.Name=target.Name.."_Shadow"
	sh.BackgroundTransparency=1
	sh.BorderSizePixel=0
	sh.ClipsDescendants=false
	sh.Active=false
	sh.Selectable=false
	sh.ZIndex=target.ZIndex-1
	sh.AnchorPoint=target.AnchorPoint
	sh.Size=target.Size
	sh.Position=target.Position
	sh.Visible=target.Visible
	sh.Parent=target.Parent
	local img=Instance.new("ImageLabel")
	img.Name="Blur"
	img.BackgroundTransparency=1
	img.BorderSizePixel=0
	img.Active=false
	img.Selectable=false
	img.Image="rbxassetid://8992230677"
	img.ImageColor3=Color3.new(0,0,0)
	img.ImageTransparency=trans
	img.ScaleType=Enum.ScaleType.Slice
	img.SliceCenter=Rect.new(Vector2.new(99,99),Vector2.new(99,99))
	img.AnchorPoint=Vector2.new(0.5,0.5)
	img.Position=UDim2.new(0.5,0,0.5,offsetY)
	img.Size=UDim2.new(1,spread,1,spread)
	img.ZIndex=sh.ZIndex
	img.Parent=sh
	local shScale=Instance.new("UIScale")
	shScale.Scale=1
	shScale.Parent=sh
	local boundUS,usConn=nil,nil
	local function sync()
		if not sh.Parent or not target.Parent then return end
		sh.AnchorPoint=target.AnchorPoint
		sh.Size=target.Size
		sh.Position=target.Position
		sh.Visible=target.Visible
		local sc=(boundUS and boundUS.Parent)and boundUS.Scale or 1
		if math.abs(shScale.Scale-sc)>0.0001 then shScale.Scale=sc end
	end
	local function bindScale(us)
		if us==boundUS then return end
		if usConn then pcall(function ()usConn:Disconnect()end)usConn=nil end
		boundUS=us
		if us then
			usConn=us:GetPropertyChangedSignal("Scale"):Connect(sync)
		end
		sync()
	end
	bindScale(target:FindFirstChildOfClass("UIScale"))
	local c1=target:GetPropertyChangedSignal("Position"):Connect(sync)
	local c2=target:GetPropertyChangedSignal("Size"):Connect(sync)
	local c3=target:GetPropertyChangedSignal("AnchorPoint"):Connect(sync)
	local c4=target:GetPropertyChangedSignal("Visible"):Connect(sync)
	local c5=target.ChildAdded:Connect(function (ch)
		if ch:IsA("UIScale")then bindScale(ch)end
	end)
	local c6=target.ChildRemoved:Connect(function (ch)
		if ch==boundUS then bindScale(target:FindFirstChildOfClass("UIScale"))end
	end)
	target.Destroying:Connect(function ()
		c1:Disconnect()c2:Disconnect()c3:Disconnect()c4:Disconnect()c5:Disconnect()c6:Disconnect()
		if usConn then pcall(function ()usConn:Disconnect()end)end
		pcall(function ()sh:Destroy()end)
	end)
	return sh
end
function Lib:_AddShadow(target,radius,spread,trans,offsetY)return AddShadow(target,radius,spread,trans,offsetY)end
function Lib:_DockPos(panel)
		local win,s=self.MainWindow,self.Scale local pos=win.Main.Position local ax,ay,aw=pos.X.Offset,pos.Y.Offset,win.W*s local vp=GetViewport()
		local pw,ph=(panel.CW or panel.W)*s,(panel.CH or panel.H)*s local x=(panel.Side=="left")and (ax-12-pw)or (ax+aw+12)if win.Dragged then return Vector2.new(x,ay)end
		return Vector2.new(Clamp(x,4,math.max(4,vp.X-pw-4)),Clamp(ay,4,math.max(4,vp.Y-ph-4)))
end function Lib:_HasRoom(panel)
		local win,s=self.MainWindow,self.Scale local pos=win.Main.Position local vp=GetViewport()local pw=(panel.CW or panel.W)*s if win.Dragged then return true end
		if panel.Side=="left"then return pos.X.Offset-12-pw>=4 end return pos.X.Offset+win.W*s+12+pw<=vp.X-4
end STAGE.Lib__Place_1=function (self,panel,animate)
		local win=self.MainWindow if not win or panel.Moved or not panel.Side then return end local vp,s=GetViewport(),self.Scale
		local w,h=math.min(panel.W,(vp.X-8)/s),math.min(panel.H,(vp.Y-8)/s)panel.CW,panel.CH=w,h panel.Frame.Size=UDim2.fromOffset(w,h)local p if self:_HasRoom(panel)then
				p=self:_DockPos(panel)
		else
				p=Vector2.new(Clamp((vp.X-w*s)/2,4,math.max(4,vp.X-w*s-4)),Clamp((vp.Y-h*s)/2,4,math.max(4,vp.Y-h*s-4)))
		end local target=UDim2.fromOffset(p.X,p.Y)if animate then Tween(panel.Frame,{Position=target},0.22,Enum.EasingStyle.Quint)else panel.Frame.Position=target end
end Lib._Place=STAGE.Lib__Place_1 STAGE.Lib__MakePanel_1=function (self,name,title,icon,w,h,side,short)
		local vp,s=GetViewport(),self.Scale w,h=math.min(w,(vp.X-8)/s),math.min(h,(vp.Y-8)/s)
		local frame=Sink(New("Frame",{Name=name,Size=UDim2.fromOffset(w,h),Theme={BackgroundColor3="Bg"},Parent=self.Gui}))Corner(frame,8)Stroke(frame)AddShadow(frame,8)local panel=self:_NewPanel(name,frame,false)
		panel.Side,panel.W,panel.H=side,w,h local head=New("Frame",{Name="Head",Size=UDim2.new(1,0,0,38),BackgroundTransparency=1,Parent=frame})
		New("Frame",{Size=UDim2.new(1,-24,0,1),Position=UDim2.fromOffset(12,37),BackgroundTransparency=0.35,Theme={BackgroundColor3="Stroke"},Parent=frame})
		Lib.Icon(icon,14,"SubText",{AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,12,0.5,0),Parent=head})
		panel.TitleLabel=New("TextLabel",{Text=title,Font=Lib.FontBold,TextSize=13,Size=UDim2.new(1,-100,1,0),Position=UDim2.fromOffset(33,0),TextXAlignment=LEFT,Parent=head})
		local close=IconButton(head,"x","×",H(26),"Close","Bad")close.Button.AnchorPoint,close.Button.Position=Vector2.new(1,0.5),UDim2.new(1,-8,0.5,0)
		close.Button.Activated:Connect(function ()panel.UserSet=true panel:Set(false)end)local dock=IconButton(head,"link","o",H(26),"Snap back to the menu","Accent")
		dock.Button.AnchorPoint,dock.Button.Position,dock.Button.Visible=Vector2.new(1,0.5),UDim2.new(1,-(8+H(26)+2),0.5,0),false function panel:Dock(animate)
				self.Moved=false dock.Button.Visible=false Lib:_Place(self,animate~=false)self:Refresh()
		end dock.Button.Activated:Connect(function ()panel:Dock(true)end)
		self:MakeDraggable(head,frame,{OnMove=function ()panel.Moved=true dock.Button.Visible=true end,OnEnd=function ()if not self.MainWindow then return end if (frame.AbsolutePosition-self
		:_DockPos(panel)).Magnitude<36 then panel:Dock(true)end end,})
		panel.Head=head if self.MainWindow then self.MainWindow:_AddPanelButton(panel,icon,short or title,title)end return panel,frame
-- SECTION 4 - WINDOW, TABS, SUB-TABS, GROUPBOXES, ELEMENTS, PICKERS, NOTIFY, DIALOG, PROMPT
end Lib._MakePanel=STAGE.Lib__MakePanel_1 local Elements,Groupbox,SubTab,Tab,Window={},{},{},{},{}SubTab.__index,Tab.__index,Window.__index=SubTab,Tab,Window
local BoxMT={__index=function (_,k)local v=Groupbox[k]if v~=nil then return v end return Elements[k]end}
Lib.Elements,Lib.Window,Lib.Tab,Lib.SubTab,Lib.Groupbox=Elements,Window,Tab,SubTab,Groupbox local function SideButton(parent,icon,text,order,compact)
		local b={}b.Button=New("TextButton",{Text="",Size=UDim2.new(1,0,0,H(30)),LayoutOrder=order,ZIndex=3,Parent=parent})
		b.Fill=New("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=2,Theme={BackgroundColor3="Field"},Parent=b.Button})Corner(b.Fill,6)
		b.Icon=Lib.Icon(icon,15,"Dim",{AnchorPoint=Vector2.new(0.5,0.5),Position=compact and UDim2.fromScale(0.5,0.5)or UDim2.new(0,18,0.5,0),ZIndex=4,Parent=b.Button})
		if not compact then
				b.Label=New("TextLabel",{Text=text,Font=Lib.Font,TextSize=12,Size=UDim2.new(1,-38,1,0),Position=UDim2.fromOffset(34,0),TextXAlignment=LEFT,ZIndex=4,
				TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="SubText"},Parent=b.Button})
		end b.Active=false b._iconBasePos=b.Icon.Position b._iconBumpGen=0 function b:Style(active,instant)
				local becameActive=(active==true and self.Active~=true)
				self.Active=active
				if self.Label then self.Label.Font=active and Lib.FontBold or Lib.Font end
				Tween(self.Fill,{BackgroundTransparency=1},0.10)
				if instant then
					Tint(self.Icon,active and Lib.Theme.Accent or Lib.Theme.Dim,0.01)
					if self.Label then self.Label.TextColor3=active and Lib.Theme.Text or Lib.Theme.SubText end
					if self._iconBasePos then self.Icon.Position=self._iconBasePos end
				else
					Tint(self.Icon,active and Lib.Theme.Accent or Lib.Theme.Dim,0.16)
					if self.Label then Tween(self.Label,{TextColor3=active and Lib.Theme.Text or Lib.Theme.SubText},0.16)end
					if becameActive and self.Icon and self.Icon.Parent and AnimDur(0.1)>0 then
						local base=self._iconBasePos or self.Icon.Position
						local curX=self.Icon.Position.X
						local basePos=UDim2.new(curX.Scale,curX.Offset,base.Y.Scale,base.Y.Offset)
						self._iconBasePos=basePos
						self._iconBumpGen=(self._iconBumpGen or 0)+1
						local gen=self._iconBumpGen
						Tween(self.Icon,{Position=UDim2.new(basePos.X.Scale,basePos.X.Offset,basePos.Y.Scale,basePos.Y.Offset+2.5)},0.08,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
						task.delay(AnimDur(0.08),function ()
							if self.Icon and self.Icon.Parent and self._iconBumpGen==gen then
								Tween(self.Icon,{Position=basePos},0.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
							end
						end)
					end
				end
		end b.Button.MouseEnter:Connect(function ()if not b.Active then Tween(b.Fill,{BackgroundTransparency=0.68},0.08)if b.Label then Tween(b.Label,{TextColor3=Lib.Theme.Text},0.08)end end end)
		b.Button.MouseLeave:Connect(function ()if not b.Active then Tween(b.Fill,{BackgroundTransparency=1},0.10)if b.Label then Tween(b.Label,{TextColor3=Lib.Theme.SubText},0.10)end end end)return b
end local function Chip(parent,icon,text,order)
		local b={Active=false,Count=0,Compact=false}local tw,th=Lib.Touch and 38 or 30,Lib.Touch and 22 or 16 local kn=th-6 local function KX(on)return on and (tw-kn-3)or 3 end
		b.Button=New("TextButton",{Text="",Size=UDim2.new(1,0,0,H(32)),LayoutOrder=order,Parent=parent})
		b.Fill=New("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=0.6,Theme={BackgroundColor3="Field"},Parent=b.Button})Corner(b.Fill,7)
		b.Icon=Lib.Icon(icon,15,"SubText",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0,19,0.5,0),ZIndex=2,Parent=b.Button})
		b.Label=New("TextLabel",{Text=text,TextSize=13,Size=UDim2.new(1,-(38+tw+14),1,0),Position=UDim2.fromOffset(38,0),TextXAlignment=LEFT,ZIndex=2,
		TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="SubText"},Parent=b.Button})
		b.Track=New("Frame",{Size=UDim2.fromOffset(tw,th),AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-9,0.5,0),ZIndex=2,Theme={BackgroundColor3="Stroke"},Parent=b.Button})
		Corner(b.Track,th/2)b.Knob=New("Frame",{Size=UDim2.fromOffset(kn,kn),AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,3,0.5,0),ZIndex=3,Theme={BackgroundColor3="Dim"},Parent=b.Track})
		Corner(b.Knob,kn/2)
		b.Dot=New("Frame",{Size=UDim2.fromOffset(6,6),AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-4,1,-4),Visible=false,ZIndex=3,Theme={BackgroundColor3="Accent"},Parent=b.Button})
		Corner(b.Dot,3)b.BadgeFrame=New("Frame",{Size=UDim2.fromOffset(15,15),Position=UDim2.new(0,24,0,-3),Visible=false,ZIndex=6,Theme={BackgroundColor3="Bad"},Parent=b.Button})
		Corner(b.BadgeFrame,8)b.BadgeText=New("TextLabel",{Text="1",Font=Lib.FontBold,TextSize=9,Size=UDim2.fromScale(1,1),TextColor3=WHITE,ZIndex=7,Parent=b.BadgeFrame})
		function b:Layout(_,compact)
				self.Compact=compact and true or false self.Label.Visible=not self.Compact self.Track.Visible=not self.Compact self.Dot.Visible=self.Compact and self.Active
				self.Icon.Position=self.Compact and UDim2.fromScale(0.5,0.5)or UDim2.new(0,19,0.5,0)self.BadgeFrame.AnchorPoint=self.Compact and Vector2.new(1,0)or Vector2.new(0,0)
				self.BadgeFrame.Position=self.Compact and UDim2.new(1,-1,0,1)or UDim2.new(0,24,0,-3)
		end function b:Style(on)
				self.Active=on if self.Compact then
						Tween(self.Fill,{BackgroundColor3=on and Lib.Theme.FieldHover or Lib.Theme.Field,BackgroundTransparency=on and 0 or 0.6},0.14)
				else
						Tween(self.Fill,{BackgroundTransparency=on and 0.3 or 0.6},0.14)
				end Tween(self.Track,{BackgroundColor3=on and Lib.Theme.Accent or Lib.Theme.Stroke},0.14)
				Tween(self.Knob,{Position=UDim2.new(0,KX(on),0.5,0),BackgroundColor3=on and Lib.KnobOn()or Lib.Theme.Dim},0.18,Enum.EasingStyle.Quint)
				Tint(self.Icon,on and Lib.Theme.Accent or Lib.Theme.SubText)Tween(self.Label,{TextColor3=on and Lib.Theme.Text or Lib.Theme.SubText},0.14)self.Dot.Visible=self.Compact and on
		end function b:SetBadge(n)
				self.Count=n self.BadgeFrame.Visible=n>0 self.BadgeText.Text=n>9 and "9+"or tostring(n)
		end function b:AddBadge()self:SetBadge(self.Count+1)end b.Button.MouseEnter:Connect(function ()if not b.Active then Tween(b.Fill,{BackgroundTransparency=0.35},0.08)end end)
		b.Button.MouseLeave:Connect(function ()if not b.Active then Tween(b.Fill,{BackgroundTransparency=0.6},0.1)end end)return b
end STAGE.Lib_CreateWindow_1=function (self,cfg)
		cfg=Merge({Title="Aether",Subtitle="",Icon="layout-grid",Size=nil,ToggleKey=Enum.KeyCode.RightShift,Folder=nil,Accent=nil,SearchPlaceholder="Search settings...",
		MinSize=Vector2.new(400,280),Sidebar="full"},cfg)
		self.Name=cfg.Title self.ConfigFolder=cfg.Folder or cfg.Title if cfg.ToggleKey then self.ToggleKey=cfg.ToggleKey end if cfg.MinimizeKey then self.MinimizeKey=cfg.MinimizeKey end InitIcons()if cfg.Accent then self:SetAccent(cfg.Accent)end
		local scale,aw,ah=self:_Metrics()local explicit=typeof(cfg.Size)=="UDim2"self.Scale=scale
		local win=setmetatable({Cfg=cfg,Tabs={},PanelButtons={},Locked=false,Auto=not explicit,UserSized=false,BaseW=explicit and cfg.Size.X.Offset or aw,
		BaseH=explicit and cfg.Size.Y.Offset or ah},Window)
		self.MainWindow=win local vp,s=GetViewport(),self.Scale local W,Hh=math.min(win.BaseW,(vp.X-16)/s),math.min(win.BaseH,(vp.Y-16)/s)win.W,win.H=W,Hh local compact=cfg.Sidebar~="full"
		local SW=compact and 54 or 122 win.SW,win.Compact=SW,compact win.OneCol=(W-SW-24)*s<440
		local main=Sink(New("Frame",{Name="Window",Size=UDim2.fromOffset(W,Hh),Position=UDim2.fromOffset((vp.X-W*s)/2,(vp.Y-Hh*s)/2),BackgroundTransparency=1,Parent=self.Gui}))
		Corner(main,8)Stroke(main,"Stroke",1,0.45)AddShadow(main,8)win.Main=main win.Panel=self:_NewPanel("Window",main,true) win.Panel._keepTransparent=true win.Panel._restBg=1
		New("Frame",{Name="TopHighlight",Size=UDim2.new(1,-16,0,1),Position=UDim2.fromOffset(8,0),BackgroundColor3=WHITE,BackgroundTransparency=0.93,BorderSizePixel=0,ZIndex=30,Parent=main})
		-- Single-layer split backgrounds (zero double/triple alpha overlap at high UI Transparency)
		win.BodyClip=New("Frame",{Name="BodyBgClip",Position=UDim2.fromOffset(SW,0),Size=UDim2.new(1,-SW,1,0),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=0,Parent=main})
		win.BodyBg=New("Frame",{Name="BodyBg",Position=UDim2.fromOffset(-10,0),Size=UDim2.new(1,10,1,0),ZIndex=0,Theme={BackgroundColor3="Bg"},Parent=win.BodyClip})
		Corner(win.BodyBg,8)self:_Glass(win.BodyBg,1)
		local side=New("Frame",{Name="Sidebar",Size=UDim2.new(0,SW,1,0),BackgroundTransparency=1,Parent=main})win.Side=side
		win.SideBgClip=New("Frame",{Name="SideBgClip",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=0,Parent=side})
		win.SideBg=New("Frame",{Name="SideBg",Size=UDim2.new(1,10,1,0),ZIndex=0,Theme={BackgroundColor3="Surface"},Parent=win.SideBgClip})
		Corner(win.SideBg,8)self:_Glass(win.SideBg,1)
		win.SideDiv=New("Frame",{Size=UDim2.new(0,1,1,0),Position=UDim2.fromOffset(SW,0),BackgroundTransparency=0.48,Theme={BackgroundColor3="Stroke"},Parent=main})
		win.SideLabels={}win.SideBtns={}win.SideCollapsed=compact
		local brand=New("Frame",{Size=UDim2.new(1,0,0,50),BackgroundTransparency=1,Parent=side})win.Brand=brand
		local function SyncDockedModals()
			if not Lib._Modals then return end
			for i=#Lib._Modals,1,-1 do
				local m=Lib._Modals[i]
				if not m or not m.Gui or not m.Gui.Parent then table.remove(Lib._Modals,i)
				elseif m.DockedSide and m.PlaceDocked then pcall(m.PlaceDocked,m,m.DockedSide,false)end
			end
		end
		local dragOpts={Check=function ()return not win.Locked end,Momentum=true,OnMove=function ()win.Dragged=true SyncDockedModals()end,OnEnd=function ()win:Clamp()SyncDockedModals()end}self:MakeDraggable(brand,main,dragOpts)
		local isCustomLogo=(type(cfg.Icon)=="string"and(cfg.Icon:find("rbxasset")~=nil or cfg.Icon:find("^http")~=nil))or (cfg.LogoTint==false)
		local logoSz=isCustomLogo and 22 or 19
		win.IsCustomLogo=isCustomLogo win.LogoSize=logoSz
		win.Logo=Lib.Icon(cfg.Icon,logoSz,isCustomLogo and nil or "Accent",{AnchorPoint=Vector2.new(0.5,0.5),Position=win.Compact and UDim2.fromScale(0.5,0.5)or UDim2.new(0,22,0.5,0),Parent=brand},
		tostring(cfg.Title):sub(1,1):upper())
		if isCustomLogo and win.Logo then
				-- Keep full-color custom logos un-tinted with subtle rounded corners
				win.Logo.ImageColor3=WHITE
				for i=#Lib.Registry,1,-1 do
					local r=Lib.Registry[i]
					if r and r[1]==win.Logo and r[2]=="ImageColor3"then table.remove(Lib.Registry,i)end
				end
				Corner(win.Logo,5)
		end
		if not win.Compact then
				win.BrandLabel=New("TextLabel",{Text="",Font=Lib.FontBold,TextSize=18,TextColor3=WHITE,Size=UDim2.new(1,-46,1,0),Position=UDim2.fromOffset(38,0),TextXAlignment=LEFT,
				TextTruncate=Enum.TextTruncate.AtEnd,Parent=brand})
				for i=#Lib.Registry,1,-1 do
					local r=Lib.Registry[i]
					if r and r[1]==win.BrandLabel and r[2]=="TextColor3"then table.remove(Lib.Registry,i)end
				end
				win.BrandLabel.TextColor3=WHITE
				local bGrad=New("UIGradient",{Rotation=0,Color=ColorSequence.new({
					ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),
					ColorSequenceKeypoint.new(0.20,Color3.fromRGB(255,255,255)),
					ColorSequenceKeypoint.new(0.38,Color3.fromRGB(120,120,128)),
					ColorSequenceKeypoint.new(0.50,Color3.fromRGB(18,18,22)),
					ColorSequenceKeypoint.new(0.62,Color3.fromRGB(120,120,128)),
					ColorSequenceKeypoint.new(0.80,Color3.fromRGB(255,255,255)),
					ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255)),
				}),Offset=Vector2.new(0,0),Parent=win.BrandLabel})
				win.BrandGrad=bGrad
				local gradConn=nil
				gradConn=RunService.RenderStepped:Connect(function ()
					if not win.BrandLabel or not win.BrandLabel.Parent or not bGrad.Parent then
						if gradConn then gradConn:Disconnect()gradConn=nil end
						return
					end
					-- Slow organic wandering rotation + elliptical drift (white base, wider dark gradient band)
					local t=os.clock()
					local rot=(t*16+math.sin(t*0.31)*42+math.cos(t*0.19)*28)%360
					local ox=math.sin(t*0.43)*0.48+math.cos(t*0.23)*0.18
					local oy=math.cos(t*0.37)*0.42+math.sin(t*0.17)*0.16
					bGrad.Rotation=rot
					bGrad.Offset=Vector2.new(ox,oy)
				end)
				task.spawn(function ()
					local lbl=win.BrandLabel
					local function alive()return lbl and lbl.Parent and Lib.Gui and Lib.Gui.Parent end
					local function waitSafe(sec)
						local stop=os.clock()+sec
						while os.clock()<stop do
							if not alive()then return false end
							task.wait(0.05)
						end
						return alive()
					end
					while alive() do
						if win._introPlaying then
							if not waitSafe(0.08)then return end
							continue
						end
						local full=tostring(win.Cfg and win.Cfg.Title or cfg.Title or "Zenth")
						-- Type forward
						for i=1,#full do
							if not alive()then return end
							if win._introPlaying then break end
							lbl.Text=full:sub(1,i)
							if not waitSafe(0.11)then return end
						end
						if win._introPlaying then continue end
						-- Hold ~10s while gradient sweeps across the completed title
						if not waitSafe(10.0)then return end
						if win._introPlaying then continue end
						-- Delete backward
						for i=#full-1,0,-1 do
							if not alive()then return end
							if win._introPlaying then break end
							lbl.Text=full:sub(1,i)
							if not waitSafe(0.08)then return end
						end
						if not waitSafe(0.45)then return end
					end
				end)
				table.insert(win.SideLabels,win.BrandLabel)
		end if win.Compact then Lib:AddTooltip(brand,cfg.Title)end
		-- Shared-element sliding pill indicator for active sidebar tab
		win.SideIndicator=New("Frame",{Name="SideIndicator",Position=UDim2.fromOffset(8,70),Size=UDim2.new(1,-16,0,H(30)),BackgroundTransparency=0.25,ZIndex=1,Visible=false,Theme={BackgroundColor3="Field"},Parent=side})
		Corner(win.SideIndicator,6)Stroke(win.SideIndicator,"Stroke",1,0.55)
		win.TabList=New("Frame",{Position=UDim2.fromOffset(8,52),Size=UDim2.new(1,-16,1,-146),BackgroundTransparency=1,ZIndex=2,Parent=side})
		List(win.TabList,2)
		if not win.Compact then
			local gLbl=New("TextLabel",{Text="MAIN",Font=Lib.FontBold,TextSize=9,Size=UDim2.new(1,0,0,14),LayoutOrder=0,TextXAlignment=LEFT,ZIndex=3,Theme={TextColor3="Dim"},Parent=win.TabList})
			Pad(gLbl,8,0,0,0)table.insert(win.SideLabels,gLbl)
		end
		win.Bottom=New("Frame",{AnchorPoint=Vector2.new(0,1),Position=UDim2.new(0,8,1,-8),Size=UDim2.new(1,-16,0,0),AutomaticSize=Y,BackgroundTransparency=1,ZIndex=2,Parent=side})
		List(win.Bottom,5,Enum.FillDirection.Vertical,Enum.HorizontalAlignment.Left,Enum.VerticalAlignment.Bottom)
		local function SyncBottomIndicator()
			if win._MoveSideIndicator and win.ActiveTab and win.ActiveTab.Rail and win.ActiveTab.Rail.Button and win.ActiveTab.Rail.Button.Parent==win.Bottom then
				win._MoveSideIndicator(win,win.ActiveTab,true)
			end
		end
		win.Bottom:GetPropertyChangedSignal("AbsolutePosition"):Connect(SyncBottomIndicator)
		win.Bottom:GetPropertyChangedSignal("AbsoluteSize"):Connect(SyncBottomIndicator)
		local me=New("TextButton",{Name="Profile",Text="",Size=UDim2.new(1,0,0,H(38)),LayoutOrder=99,Parent=win.Bottom})
		New("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,-4),BackgroundTransparency=0.45,Theme={BackgroundColor3="Stroke"},Parent=me})
		win.MeFill=New("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Theme={BackgroundColor3="Field"},Parent=me})Corner(win.MeFill,6)
		local av=New("ImageLabel",{Size=UDim2.fromOffset(24,24),AnchorPoint=Vector2.new(0,0.5),Position=win.Compact and UDim2.new(0.5,-12,0.5,0)or UDim2.new(0,6,0.5,0),
		BackgroundTransparency=0,ZIndex=2,Theme={BackgroundColor3="Field"},Parent=me})
		Corner(av,12)win.Avatar=av GetAvatar(LocalPlayer.UserId,function (url)if av.Parent and not win.NameHidden then av.Image=url end end)if win.Compact then
				Lib:AddTooltip(me,"Profile")
		else
				win.NameLabel=New("TextLabel",{Text=LocalPlayer.DisplayName,Font=Lib.FontBold,TextSize=11,Size=UDim2.new(1,-56,0,14),Position=UDim2.fromOffset(36,6),TextXAlignment=LEFT,
				TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=2,Parent=me})
				local uLbl=New("TextLabel",{Text="@"..LocalPlayer.Name,TextSize=10,Size=UDim2.new(1,-56,0,12),Position=UDim2.fromOffset(36,20),TextXAlignment=LEFT,ZIndex=2,Theme={TextColor3="Dim"},Parent=me})
				win.UserLabel=uLbl
				local chev=Lib.Icon("chevron-right",11,"Dim",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-6,0.5,0),ZIndex=2,Parent=me},">")
				table.insert(win.SideLabels,win.NameLabel)table.insert(win.SideLabels,uLbl)
				if chev then win.MeChev=chev end
				Lib:AddTooltip(me,function ()return win.SideCollapsed and "Profile"or nil end)
		end me.MouseEnter:Connect(function ()if win.ActiveTab~=win.ProfileTab then Tween(win.MeFill,{BackgroundTransparency=0.65},0.08)end end)
		me.MouseLeave:Connect(function ()if win.ActiveTab~=win.ProfileTab then Tween(win.MeFill,{BackgroundTransparency=1},0.1)end end)me.Activated:Connect(function ()win:OpenProfile()end)
		local header=New("Frame",{Name="Header",Position=UDim2.fromOffset(SW+1,0),Size=UDim2.new(1,-(SW+1),0,46),BackgroundTransparency=1,Parent=main})win.Header=header local lastTap=0
		self:MakeDraggable(header,main,Merge(dragOpts,{OnTap=function ()if os.clock()-lastTap<0.35 then lastTap=0 win:ToggleMinimize()else lastTap=os.clock()end end}))
		-- Notion/Linear-style subtle floating toggle pill straddling the vertical sidebar divider
		local sBtn=New("TextButton",{Name="SidebarEdgeToggle",Text="",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromOffset(SW,46),Size=UDim2.fromOffset(18,18),
		BackgroundTransparency=0.35,ZIndex=25,Theme={BackgroundColor3="Field"},Parent=main})
		Corner(sBtn,9)local sStroke=Stroke(sBtn,"Stroke",1,0.55)
		local sIcon=Lib.Icon(compact and "chevron-right"or "chevron-left",11,"SubText",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ImageTransparency=0.45,ZIndex=26,Parent=sBtn},compact and ">"or "<")
		local sScale=New("UIScale",{Scale=1,Parent=sBtn})
		sBtn.MouseEnter:Connect(function ()
			Tint(sIcon,Lib.Theme.Accent,0.10)
			if sIcon:IsA("ImageLabel")then Tween(sIcon,{ImageTransparency=0},0.10)end
			Tween(sStroke,{Color=Lib.Theme.Accent,Transparency=0.25},0.12)
			Tween(sBtn,{BackgroundColor3=Lib.Theme.FieldHover,BackgroundTransparency=0},0.12)
			if AnimDur(0.1)>0 then Tween(sScale,{Scale=1.12},0.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out)end
		end)
		sBtn.MouseLeave:Connect(function ()
			Tint(sIcon,Lib.Theme.SubText,0.12)
			if sIcon:IsA("ImageLabel")then Tween(sIcon,{ImageTransparency=0.45},0.14)end
			Tween(sStroke,{Color=Lib.Theme.Stroke,Transparency=0.55},0.14)
			Tween(sBtn,{BackgroundColor3=Lib.Theme.Field,BackgroundTransparency=0.35},0.14)
			if AnimDur(0.1)>0 then Tween(sScale,{Scale=1},0.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)end
		end)
		Lib:AddTooltip(sBtn,function ()return win.SideCollapsed and "Expand sidebar"or "Collapse sidebar"end)
		sBtn.Activated:Connect(function ()win:ToggleSidebar()end)
		win.SideToggleBtn={Button=sBtn,Icon=sIcon,Stroke=sStroke}win.SideToggleScale=sScale
		if compact then sBtn.Visible=false end
		win.TitleLabel=New("TextLabel",{Text="",Font=Lib.FontBold,TextSize=15,Size=UDim2.new(0.5,-10,0,18),Position=UDim2.fromOffset(14,7),TextXAlignment=LEFT,
		TextTruncate=Enum.TextTruncate.AtEnd,Parent=header})
		win.SubLabel=New("TextLabel",{Text="",TextSize=11,Size=UDim2.new(0.5,-10,0,13),Position=UDim2.fromOffset(14,25),TextXAlignment=LEFT,
		TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="Dim"},Parent=header})
		local closeB=IconButton(header,"x","×",H(26),"Close","Bad")closeB.Button.AnchorPoint,closeB.Button.Position=Vector2.new(1,0.5),UDim2.new(1,-12,0,23)
		closeB.Button.Activated:Connect(function ()Lib:SetVisible(false)end)local minB=IconButton(header,"minus","-",H(26),function ()return win.Minimized and "Restore"or "Minimize"end,"Accent")
		minB.Button.AnchorPoint,minB.Button.Position=Vector2.new(1,0.5),UDim2.new(1,-(12+H(26)+6),0,23)minB.Button.Activated:Connect(function ()win:ToggleMinimize()end)
		win.MinBtn,win.MinIcon=minB,minB.Icon local sw=Clamp((W-SW)*0.38,100,220)
		local search=New("Frame",{Size=UDim2.fromOffset(sw,H(26)),AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-(12+(H(26)+6)*2),0,23),
		BackgroundTransparency=0,Theme={BackgroundColor3="Field"},Parent=header})
		Lib:_Glass(search,0.7)Corner(search,5)local searchStroke=Stroke(search,"Stroke",1,0.4)
		local searchIcon=Lib.Icon("search",13,"Dim",{AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,8,0.5,0),Parent=search},"?")
		win.SearchBox=New("TextBox",{Text="",PlaceholderText=cfg.SearchPlaceholder,PlaceholderColor3=Lib.Theme.Dim,TextSize=12,Size=UDim2.new(1,-48,1,0),
		Position=UDim2.fromOffset(28,0),TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Parent=search})
		local clear=New("TextButton",{Text="×",TextSize=15,Size=UDim2.fromOffset(20,20),AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-3,0.5,0),Visible=false,
		Theme={TextColor3="SubText"},Parent=search})
		-- Dusk-style subtle focus: only the search icon lights up cleanly
		clear.Activated:Connect(function ()win.SearchBox.Text=""end)
		win.SearchBox.Focused:Connect(function ()Tint(searchIcon,Lib.Theme.Accent,0.12)Tween(searchStroke,{Transparency=0.28},0.12)end)
		win.SearchBox.FocusLost:Connect(function ()Tint(searchIcon,Lib.Theme.Dim,0.14)Tween(searchStroke,{Color=Lib.Theme.Stroke,Transparency=0.4},0.14)end)
		win:_BuildSearch(search,clear)
		win.HeaderDiv=New("Frame",{Name="HeaderSubDivider",Position=UDim2.new(0,0,1,-1),Size=UDim2.new(1,0,0,1),BackgroundTransparency=0.58,ZIndex=5,Theme={BackgroundColor3="Stroke"},Parent=header})
		win.SubBar=New("Frame",{Name="SubBar",Position=UDim2.fromOffset(SW+14,49),Size=UDim2.new(1,-(SW+28),0,30),BackgroundTransparency=1,Visible=false,Parent=main})
		local ctrlHolder=New("Frame",{Name="SubBarCollapseControls",AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,0,0.5,0),Size=UDim2.fromOffset(52,24),BackgroundTransparency=1,ZIndex=12,Visible=false,Parent=win.SubBar})
		win.CollapseCtrl=ctrlHolder
		local function MakeSubBarBtn(name,iconName,xOff,tipText,collapsed)
			local btn=New("TextButton",{Name=name,Text="",Size=UDim2.fromOffset(24,24),Position=UDim2.fromOffset(xOff,0),BackgroundTransparency=0.55,ZIndex=13,Theme={BackgroundColor3="Field"},Parent=ctrlHolder})
			Corner(btn,5)Stroke(btn,"Stroke",1,0.5)
			Lib.Icon(iconName,13,"SubText",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=14,Parent=btn},collapsed and "^" or "v")
			Lib:AddTooltip(btn,tipText)
			btn.MouseEnter:Connect(function ()Tween(btn,{BackgroundTransparency=0.2},0.08)end)
			btn.MouseLeave:Connect(function ()Tween(btn,{BackgroundTransparency=0.55},0.1)end)
			btn.Activated:Connect(function ()
				local t=win.ActiveTab
				local s=t and t.ActiveSub
				if s and type(s.Groupboxes)=="table" then
					for _,gb in ipairs(s.Groupboxes) do
						if gb and gb.Collapsible and gb.SetCollapsed then pcall(gb.SetCollapsed,gb,collapsed) end
					end
				end
			end)
			return btn
		end
		MakeSubBarBtn("CollapseAllBtn","chevrons-up",0,"Collapse All",true)
		MakeSubBarBtn("ExpandAllBtn","chevrons-down",28,"Expand All",false)
		win.Pages=New("Frame",{Name="Pages",Position=UDim2.fromOffset(SW+12,52),Size=UDim2.new(1,-(SW+20),1,-60),BackgroundTransparency=1,ClipsDescendants=true,Parent=main})
		win.Pages:GetPropertyChangedSignal("AbsoluteSize"):Connect(function ()win:_Relayout()end)
		local grip,gripStroke,SetGripActive=CreateCornerGrip(main,10,12)
		local winResizing=false
		grip.MouseEnter:Connect(function ()SetGripActive(true)end)
		grip.MouseLeave:Connect(function ()if not winResizing then SetGripActive(false)end end)
		grip.InputBegan:Connect(function (input)if not IsPress(input)then return end local isTouch=input.UserInputType==Enum.UserInputType.Touch local sc=Lib.Scale local start,
		size0=Pointer(input),main.AbsoluteSize/sc winResizing=true SetGripActive(true)LockScroll(grip,true)local mc,ec mc=UIS.InputChanged:Connect(function (i)if isTouch then if i~=input then return end elseif i.UserInputType~=
		Enum.UserInputType.MouseMovement then return end local d,v=(Pointer(i)-start)/sc,GetViewport()local maxW,maxH=(v.X-16)/sc,(v.Y-16)/sc local nw=Clamp(size0.X+d.X,
		math.min(cfg.MinSize.X,maxW),maxW)local nh=Clamp(size0.Y+d.Y,math.min(cfg.MinSize.Y,maxH),maxH)win.W,win.H,win.BaseW,win.BaseH,win.UserSized=nw,nh,nw,
		nh,true main.Size=UDim2.fromOffset(nw,nh)end)ec=UIS.InputEnded:Connect(function (i)local fin=isTouch and (i==input)or (not isTouch and i.UserInputType==Enum.UserInputType.
		MouseButton1)if fin then winResizing=false SetGripActive(false)mc:Disconnect()ec:Disconnect()LockScroll(grip,false)win:Clamp()end end)end)
		win.Grip=grip local function Replace()
			for _,p in pairs(Lib.Panels)do if p.Side then Lib:_Place(p)end end
			for i=#Lib._Modals,1,-1 do
				local m=Lib._Modals[i]
				if not m or not m.Gui or not m.Gui.Parent then table.remove(Lib._Modals,i)
				elseif m.DockedSide and m.PlaceDocked then pcall(m.PlaceDocked,m,m.DockedSide,false)end
			end
		end main:GetPropertyChangedSignal("Position"):Connect(Replace)
		main:GetPropertyChangedSignal("Size"):Connect(Replace)
		Lib:Connect(self.Gui:GetPropertyChangedSignal("AbsoluteSize"),function ()if win.Auto and not win.UserSized and not Lib.UserScaled then win:AutoFit()else win:_Fit()end end)
		if self.ShowPill~=false then
			if self.Touch then self:CreateMobileButton()else self:CreateFloatingPill()end
		end
		if not compact then
			local l=self:_GetUiLayout()
			if l and l.sidebarCollapsed==true then
				task.defer(function ()if win.Main and win.Main.Parent then win:SetSidebarCollapsed(true,true)end end)
			end
		end
		if cfg.Intro==true then
			win.Main.Visible=false
			win.Panel._shown=false
			win._introPending=true
		end
		return win
end Lib.CreateWindow=STAGE.Lib_CreateWindow_1 STAGE.Window__Fit_1=function (self)
		local vp,s=GetViewport(),Lib.Scale local w,h=math.min(self.BaseW,(vp.X-16)/s),math.min(self.BaseH,(vp.Y-16)/s)self.W,self.H=w,h
		self.Main.Size=UDim2.fromOffset(w,self.Minimized and 46 or h)self:Clamp(true)
end Window._Fit=STAGE.Window__Fit_1 STAGE.Window_AutoFit_1=function (self,resetPosition)
		local s,w,h=Lib:_Metrics()self.BaseW,self.BaseH=w,h Lib:_ApplyScale(s)local sl=Lib.Options.UiScale if sl then sl:SetValue(math.floor(Lib.Scale*100+0.5),true)end
		if resetPosition then self:ResetPosition()end
end Window.AutoFit=STAGE.Window_AutoFit_1 STAGE.Window_Clamp_1=function (self,strict)
		local vp,s=GetViewport(),Lib.Scale local sz=Vector2.new(self.W*s,self.H*s)local pos=self.Main.Position local x,y if strict then
				x=Clamp(pos.X.Offset,4,math.max(4,vp.X-sz.X-4))y=Clamp(pos.Y.Offset,4,math.max(4,vp.Y-sz.Y-4))
		else
				x=Clamp(pos.X.Offset,44-sz.X,vp.X-44)y=Clamp(pos.Y.Offset,14-52*s,vp.Y-24)
		end if x~=pos.X.Offset or y~=pos.Y.Offset then
				self.Main.Position=UDim2.new(pos.X.Scale,x,pos.Y.Scale,y)
		end
end Window.Clamp=STAGE.Window_Clamp_1 function Window:ResetPosition()
		self.Dragged=false local vp,s=GetViewport(),Lib.Scale self.Main.Position=UDim2.fromOffset((vp.X-self.W*s)/2,(vp.Y-self.H*s)/2)self:Clamp(true)
end STAGE.Window_SetMinimized_1=function (self,state,instant)
		state=state and true or false if self.Minimized==state then return end self.Minimized=state self._minGen=(self._minGen or 0)+1 local gen=self._minGen Lib:ClosePopup()
		local main,MINH=self.Main,46 if self.MinBtn then
				self.MinBtn.Rest=state and "Accent"or "SubText"Tint(self.MinBtn.Icon,Lib.Theme[self.MinBtn.Rest],0.12)
		end for _,p in pairs(Lib.Panels)do p:Refresh()end local function Body(v)
				for _,f in ipairs({self.Pages,self.TabList,self.Bottom,self.Grip})do f.Visible=v end
				if self.SideToggleBtn and self.SideToggleBtn.Button and not self.Compact then self.SideToggleBtn.Button.Visible=v end
				if v then self:_UpdateSubBar()else self.SubBar.Visible=false end
		end if state then
				self.Bottom.Position=UDim2.new(0,8,0,self.H-8)main.ClipsDescendants=true local function Done()if self._minGen==gen then Body(false)end end
				if instant then main.Size=UDim2.fromOffset(self.W,MINH)Done()return end local t=Tween(main,{Size=UDim2.fromOffset(self.W,MINH)},0.3,Enum.EasingStyle.Quint)t.Completed:Connect(Done)
		else
				Body(true)main.ClipsDescendants=true local function Done()
						if self._minGen~=gen then return end main.ClipsDescendants=false self.Bottom.Position=UDim2.new(0,8,1,-8)self.Grip.Visible=true
				end if instant then main.Size=UDim2.fromOffset(self.W,self.H)Done()return end local t=Tween(main,{Size=UDim2.fromOffset(self.W,self.H)},0.34,Enum.EasingStyle.Quint)
				t.Completed:Connect(Done)
		end
end Window.SetMinimized=STAGE.Window_SetMinimized_1 function Window:ToggleMinimize()self:SetMinimized(not self.Minimized)end function Window:SetTransparency(t)Lib:SetGlass(t)end
function Window:SetLocked(s)self.Locked=s and true or false end function Window:SetNameHidden(s)
		self.NameHidden=s and true or false
		if self.NameLabel then self.NameLabel.Text=self.NameHidden and "Hidden"or LocalPlayer.DisplayName end
		if self.UserLabel then self.UserLabel.Text=self.NameHidden and "@hidden"or ("@"..LocalPlayer.Name)end
		if self._ProfileStats then
			if self._ProfileStats.Display then self._ProfileStats.Display:SetValue(self.NameHidden and "Hidden"or LocalPlayer.DisplayName)end
			if self._ProfileStats.User then self._ProfileStats.User:SetValue(self.NameHidden and "@hidden"or ("@"..LocalPlayer.Name))end
			if self._ProfileStats.Id then self._ProfileStats.Id:SetValue(self.NameHidden and "Hidden"or tostring(LocalPlayer.UserId))end
		end
		local key=LocalPlayer.UserId..":HeadShot"
		if self.NameHidden then self.Avatar.Image=""elseif AvatarCache[key]then self.Avatar.Image=AvatarCache[key]end
end function Window:_Relayout()
		local one=self.Pages.AbsoluteSize.X<440 if one==self.OneCol then return end self.OneCol=one for _,t in ipairs(self.Tabs)do for _,s in ipairs(t.Subs)do s:_SetColumns(one)end end
end function Window:SetTitle(t)self.Cfg.Title=t if self.BrandLabel then self.BrandLabel.Text=t end Lib.Name=t self:_UpdateSub()end
function Window:SetSubtitle(t)self.Cfg.Subtitle=t self:_UpdateSub()end
function Window:PlayIntro(opts)
	opts=type(opts)=="table" and opts or {}
	local onDone=opts.OnComplete
	local main=self.Main
	if not main or not main.Parent or not Lib.Overlay or not Lib.Overlay.Parent then
		if onDone then pcall(onDone)end
		return
	end
	if self._introOverlay and self._introOverlay.Parent then
		pcall(function ()self._introOverlay:Destroy()end)
		self._introOverlay=nil
	end
	self._introGen=(self._introGen or 0)+1
	local gen=self._introGen
	local fullTitle=tostring(opts.Title or (self.Cfg and self.Cfg.Title) or "Zenth")
	local accent=Lib.Theme.Accent or Color3.fromRGB(86,182,170)
	local bgCol=Lib.Theme.Bg or Color3.fromRGB(16,18,22)

	local function revealFinal()
		self._introPending=false
		self._introPlaying=false
		if self._introOverlay and self._introOverlay.Parent then
			pcall(function ()self._introOverlay:Destroy()end)
		end
		self._introOverlay=nil
		if not main.Parent then return end
		main.ClipsDescendants=false
		main.Size=UDim2.fromOffset(self.W,self.Minimized and 46 or self.H)
		if self.Logo then self.Logo.Visible=true end
		if self.BrandLabel then
			self.BrandLabel.Text=fullTitle
			self.BrandLabel.Visible=true
		end
		if self.SideToggleBtn and self.SideToggleBtn.Button and not self.Compact then
			self.SideToggleBtn.Button.Visible=not self.Minimized
		end
		if self.Grip then self.Grip.Visible=not self.Minimized end
		if self.Panel then
			self.Panel._shown=Lib.Visible~=false and self.Panel.Enabled~=false
			self.Panel.Scale.Scale=Lib.Scale
			main.Visible=self.Panel._shown
		else
			main.Visible=Lib.Visible~=false
		end
		if self.Minimized then self:SetMinimized(false,true)end
		self:Clamp(true)
	end

	-- Respect reduced-motion / disabled animations
	if opts.Instant or AnimDur(0.3)<=0 or self.Minimized then
		revealFinal()
		if onDone then pcall(onDone)end
		return
	end

	self._introPlaying=true
	self._introPending=false
	local s=Lib.Scale or 1
	local vp=GetViewport()
	local cx,cy=vp.X*0.5,vp.Y*0.5
	local logoSizeStart=64
	local titleFontSz=34
	local gap=14
	local measured=TextService:GetTextSize(fullTitle,titleFontSz,Lib.FontBold,Vector2.new(600,60))
	local textW=math.max(20,math.ceil(measured.X))
	local totalW=logoSizeStart+gap+textW
	local logoFinalX=cx-totalW*0.5+logoSizeStart*0.5
	local wordFinalX=logoFinalX+logoSizeStart*0.5+gap

	-- Prepare real window hidden at its final top-left position
	if self.Logo then self.Logo.Visible=false end
	if self.BrandLabel then self.BrandLabel.Visible=false end
	if self.SideToggleBtn and self.SideToggleBtn.Button then self.SideToggleBtn.Button.Visible=false end
	if self.Grip then self.Grip.Visible=false end
	main.Visible=false
	if self.Panel then self.Panel._shown=false self.Panel.Scale.Scale=s end
	self:Clamp(true)

	-- Full-screen overlay (click/tap anywhere skips)
	local overlay=New("TextButton",{
		Name="ZenthIntroOverlay",
		Text="",
		AutoButtonColor=false,
		BackgroundTransparency=1,
		Size=UDim2.fromScale(1,1),
		ZIndex=500,
		Parent=Lib.Overlay,
	})
	self._introOverlay=overlay

	local scrim=New("Frame",{
		Name="Scrim",
		BackgroundColor3=bgCol,
		BackgroundTransparency=1,
		BorderSizePixel=0,
		Size=UDim2.fromScale(1,1),
		ZIndex=500,
		Parent=overlay,
	})

	-- Logo anchor holder (moves from screen center -> left -> sidebar header)
	local logoHolder=New("Frame",{
		Name="LogoHolder",
		AnchorPoint=Vector2.new(0.5,0.5),
		Position=UDim2.fromOffset(cx,cy),
		Size=UDim2.fromOffset(logoSizeStart,logoSizeStart),
		BackgroundTransparency=1,
		ZIndex=503,
		Parent=overlay,
	})
	local logoScale=New("UIScale",{Scale=1,Parent=logoHolder})

	-- Phase 1: Two-tone Prism Z stroke draw (split into upper WHITE + lower ACCENT halves)
	local zStage=New("Frame",{
		Name="ZStrokeStage",
		AnchorPoint=Vector2.new(0.5,0.5),
		Position=UDim2.fromScale(0.5,0.5),
		Size=UDim2.fromOffset(64,64),
		BackgroundTransparency=1,
		ZIndex=504,
		Parent=logoHolder,
	})
	local upperHalf=New("Frame",{
		Name="UpperPrism",
		Size=UDim2.fromScale(1,1),
		Position=UDim2.fromOffset(0,0),
		BackgroundTransparency=1,
		ZIndex=505,
		Parent=zStage,
	})
	local lowerHalf=New("Frame",{
		Name="LowerPrism",
		Size=UDim2.fromScale(1,1),
		Position=UDim2.fromOffset(0,0),
		BackgroundTransparency=1,
		ZIndex=504,
		Parent=zStage,
	})
	local topStroke=New("Frame",{
		AnchorPoint=Vector2.new(0,0.5),
		Position=UDim2.fromOffset(8,14),
		Size=UDim2.fromOffset(0,11),
		BackgroundColor3=WHITE,
		BorderSizePixel=0,
		ZIndex=505,
		Parent=upperHalf,
	})
	Corner(topStroke,3)
	-- Static centered rotated bars (avoids Roblox Rotation-around-center drift while resizing!)
	-- Midpoint=(32,32), Angle=137.35 deg -> local -X is top-right (52,13.5), local +X is bottom-left (12,50.5)
	local diagUpper=New("Frame",{
		AnchorPoint=Vector2.new(0.5,0.5),
		Position=UDim2.fromOffset(32,32),
		Size=UDim2.fromOffset(55,10.5),
		Rotation=137.35,
		BackgroundColor3=WHITE,
		BorderSizePixel=0,
		ZIndex=504,
		Parent=upperHalf,
	})
	Corner(diagUpper,3)
	local diagGradU=New("UIGradient",{Rotation=0,Transparency=NumberSequence.new(1),Parent=diagUpper})
	local diagLower=New("Frame",{
		AnchorPoint=Vector2.new(0.5,0.5),
		Position=UDim2.fromOffset(32,32),
		Size=UDim2.fromOffset(55,10.5),
		Rotation=137.35,
		BackgroundColor3=accent,
		BorderSizePixel=0,
		ZIndex=504,
		Parent=lowerHalf,
	})
	Corner(diagLower,3)
	local diagGradL=New("UIGradient",{Rotation=0,Transparency=NumberSequence.new(1),Parent=diagLower})
	local function applyBandWipe(grad,lo,hi,p)
		local fillEnd=Clamp(p,0,hi)
		if fillEnd<=lo+0.002 then
			grad.Transparency=NumberSequence.new(1)
			return
		end
		local pts={}
		if lo>0.002 then
			table.insert(pts,NumberSequenceKeypoint.new(0,1))
			table.insert(pts,NumberSequenceKeypoint.new(math.max(0.001,lo-0.003),1))
			table.insert(pts,NumberSequenceKeypoint.new(lo,0))
		else
			table.insert(pts,NumberSequenceKeypoint.new(0,0))
		end
		if fillEnd>=0.998 then
			table.insert(pts,NumberSequenceKeypoint.new(1,0))
		else
			local a=Clamp(math.max(lo+0.002,fillEnd),0.002,0.994)
			local b=Clamp(a+0.02,a+0.002,0.998)
			if a>pts[#pts].Time+0.001 then table.insert(pts,NumberSequenceKeypoint.new(a,0))end
			if b>pts[#pts].Time+0.001 then table.insert(pts,NumberSequenceKeypoint.new(b,1))end
			table.insert(pts,NumberSequenceKeypoint.new(1,1))
		end
		grad.Transparency=NumberSequence.new(pts)
	end
	local function setDiagWipe(p)
		applyBandWipe(diagGradU,0,0.508,p)
		applyBandWipe(diagGradL,0.492,1,p)
	end
	local botStroke=New("Frame",{
		AnchorPoint=Vector2.new(0,0.5),
		Position=UDim2.fromOffset(8,50),
		Size=UDim2.fromOffset(0,11),
		BackgroundColor3=accent,
		BorderSizePixel=0,
		ZIndex=505,
		Parent=lowerHalf,
	})
	Corner(botStroke,3)

	-- Phase 2: Custom Zenth emblem tile + diagonal sheen sweep on snap
	local hasImg=self.IsCustomLogo and self.Logo and self.Logo:IsA("ImageLabel") and self.Logo.Image~=""
	local logoImg=nil
	local logoCorner=nil
	local sheenFrame=nil
	local sheenGrad=nil
	if hasImg then
		logoImg=New("ImageLabel",{
			Name="LogoEmblem",
			AnchorPoint=Vector2.new(0.5,0.5),
			Position=UDim2.fromScale(0.5,0.5),
			Size=UDim2.fromOffset(logoSizeStart,logoSizeStart),
			BackgroundTransparency=1,
			Image=self.Logo.Image,
			ImageTransparency=1,
			ZIndex=506,
			Parent=logoHolder,
		})
		logoCorner=Corner(logoImg,15)
		sheenFrame=New("Frame",{
			Name="LogoSheen",
			AnchorPoint=Vector2.new(0.5,0.5),
			Position=UDim2.fromScale(0.5,0.5),
			Size=UDim2.fromOffset(logoSizeStart,logoSizeStart),
			BackgroundColor3=WHITE,
			BackgroundTransparency=0,
			BorderSizePixel=0,
			Visible=false,
			ZIndex=507,
			Parent=logoHolder,
		})
		Corner(sheenFrame,15)
		sheenGrad=New("UIGradient",{
			Rotation=35,
			Offset=Vector2.new(-0.95,0),
			Transparency=NumberSequence.new({
				NumberSequenceKeypoint.new(0,1),
				NumberSequenceKeypoint.new(0.36,1),
				NumberSequenceKeypoint.new(0.48,0.40),
				NumberSequenceKeypoint.new(0.52,0.34),
				NumberSequenceKeypoint.new(0.64,1),
				NumberSequenceKeypoint.new(1,1),
			}),
			Parent=sheenFrame,
		})
	end

	-- Phase 3: Wordmark reveal (anchor Left-Center so docking to BrandLabel aligns to the pixel)
	local wordHolder=New("Frame",{
		Name="WordHolder",
		AnchorPoint=Vector2.new(0,0.5),
		Position=UDim2.fromOffset(wordFinalX,cy),
		Size=UDim2.fromOffset(textW+16,52),
		BackgroundTransparency=1,
		ClipsDescendants=true,
		ZIndex=502,
		Parent=overlay,
	})
	local wordScale=New("UIScale",{Scale=1,Parent=wordHolder})
	local wordLbl=New("TextLabel",{
		Text=fullTitle,
		Font=Lib.FontBold,
		TextSize=titleFontSz,
		TextColor3=WHITE,
		TextTransparency=1,
		TextXAlignment=LEFT,
		TextYAlignment=Enum.TextYAlignment.Center,
		BackgroundTransparency=1,
		Position=UDim2.fromOffset(-18,0),
		Size=UDim2.fromScale(1,1),
		ZIndex=503,
		Parent=wordHolder,
	})
	local wordGrad=New("UIGradient",{
		Rotation=15,
		Offset=Vector2.new(-0.3,0),
		Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,WHITE),
			ColorSequenceKeypoint.new(0.42,WHITE),
			ColorSequenceKeypoint.new(0.55,accent),
			ColorSequenceKeypoint.new(0.70,WHITE),
			ColorSequenceKeypoint.new(1,WHITE),
		}),
		Parent=wordLbl,
	})

	local skipped=false
	overlay.Activated:Connect(function ()
		skipped=true
	end)

	local function alive()
		return (not skipped) and self._introGen==gen and overlay.Parent~=nil and main.Parent~=nil and Lib.Gui and Lib.Gui.Parent~=nil
	end
	local function waitStep(sec)
		local stop=os.clock()+sec
		while os.clock()<stop do
			if not alive()then return false end
			RunService.Heartbeat:Wait()
		end
		return alive()
	end

	task.spawn(function ()
		local okRun,runErr=pcall(function ()
		-- Subtle scrim fade in
		TweenService:Create(scrim,TweenInfo.new(0.24,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=0.62}):Play()

		-- Pha 1: Draw geometric Z strictly in order: top (L->R), diagonal (R->L), bottom (L->R)
		TweenService:Create(topStroke,TweenInfo.new(0.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(48,11)}):Play()
		if not waitStep(0.20)then return end

		-- Diagonal stroke wipe (0 -> 1 along fixed 137.35° bar = top-right to bottom-left)
		local diagDur=0.26
		local diagStart=os.clock()
		while true do
			if not alive()then return end
			local alpha=Clamp((os.clock()-diagStart)/diagDur,0,1)
			local eased=1-(1-alpha)*(1-alpha)
			setDiagWipe(eased)
			if alpha>=1 then break end
			RunService.Heartbeat:Wait()
		end

		-- Bottom horizontal stroke (left -> right)
		TweenService:Create(botStroke,TweenInfo.new(0.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(48,11)}):Play()
		if not waitStep(0.26)then return end

		-- Pha 2: Prism Split & Snap -> morph into Zenth emblem + diagonal sheen sweep
		local splitInfo=TweenInfo.new(0.18,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)
		TweenService:Create(upperHalf,splitInfo,{Position=UDim2.fromOffset(7,-6)}):Play()
		TweenService:Create(lowerHalf,splitInfo,{Position=UDim2.fromOffset(-7,6)}):Play()
		if not waitStep(0.32)then return end

		-- Snap back together sharply
		local snapInfo=TweenInfo.new(0.12,Enum.EasingStyle.Quint,Enum.EasingDirection.In)
		TweenService:Create(upperHalf,snapInfo,{Position=UDim2.fromOffset(0,0)}):Play()
		TweenService:Create(lowerHalf,snapInfo,{Position=UDim2.fromOffset(0,0)}):Play()
		if not waitStep(0.12)then return end

		-- Impact recoil + reveal emblem + sheen glint
		logoScale.Scale=0.92
		TweenService:Create(logoScale,TweenInfo.new(0.24,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
		if logoImg then
			TweenService:Create(logoImg,TweenInfo.new(0.12,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{ImageTransparency=0}):Play()
			for _,b in ipairs({topStroke,diagUpper,diagLower,botStroke})do
				TweenService:Create(b,TweenInfo.new(0.10,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
			end
			if sheenFrame and sheenGrad then
				sheenFrame.Visible=true
				sheenGrad.Offset=Vector2.new(-0.95,0)
				TweenService:Create(sheenGrad,TweenInfo.new(0.36,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Offset=Vector2.new(0.95,0)}):Play()
				task.delay(0.38,function ()
					if sheenFrame and sheenFrame.Parent then sheenFrame.Visible=false end
				end)
			end
		end
		if not waitStep(0.36)then return end

		-- Pha 3: Slide logo left + wordmark reveal
		if sheenFrame then sheenFrame.Visible=false end
		TweenService:Create(logoHolder,TweenInfo.new(0.42,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=UDim2.fromOffset(logoFinalX,cy)}):Play()
		TweenService:Create(wordLbl,TweenInfo.new(0.40,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{
			TextTransparency=0,
			Position=UDim2.fromOffset(0,0),
		}):Play()
		TweenService:Create(wordGrad,TweenInfo.new(0.78,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),{Offset=Vector2.new(0.45,0)}):Play()
		if not waitStep(0.85)then return end

		-- Pha 4: Window unfold top->bottom + shared-element dock to sidebar header (1.81s -> 2.31s)
		local winPos=Vector2.new(main.Position.X.Offset,main.Position.Y.Offset)
		local targetLogoSz=(self.LogoSize or 22)*s
		local isCol=self.Compact or self.SideCollapsed
		local targetLogoPos=winPos+Vector2.new((isCol and self.SW*0.5 or 22)*s,25*s)
		local targetTitlePos=winPos+Vector2.new(38*s,25*s)
		local dur=0.50
		local info=TweenInfo.new(dur,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)

		main.ClipsDescendants=true
		main.Size=UDim2.fromOffset(self.W,0)
		main.Visible=true
		if self.Panel then self.Panel._shown=true self.Panel.Scale.Scale=s end

		local mainTw=TweenService:Create(main,info,{Size=UDim2.fromOffset(self.W,self.H)})
		mainTw:Play()
		TweenService:Create(scrim,TweenInfo.new(dur*0.85,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
		TweenService:Create(logoHolder,info,{Position=UDim2.fromOffset(targetLogoPos.X,targetLogoPos.Y)}):Play()
		TweenService:Create(logoScale,info,{Scale=targetLogoSz/logoSizeStart}):Play()
		if logoCorner then
			TweenService:Create(logoCorner,info,{CornerRadius=UDim.new(0,math.max(4,math.floor(5*s+0.5)))}):Play()
		end
		if not isCol then
			TweenService:Create(wordHolder,info,{Position=UDim2.fromOffset(targetTitlePos.X,targetTitlePos.Y)}):Play()
			TweenService:Create(wordScale,info,{Scale=(18*s)/titleFontSz}):Play()
		else
			TweenService:Create(wordLbl,TweenInfo.new(0.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{TextTransparency=1}):Play()
		end

		-- Wait cleanly for dock completion (or skip)
		local stopAt=os.clock()+dur+0.02
		while os.clock()<stopAt do
			if not alive()then break end
			RunService.Heartbeat:Wait()
		end
		end)
		if not okRun then warn("[Aether] PlayIntro error:",runErr)end
		revealFinal()
		if onDone then pcall(onDone)end
	end)
end
local function FadeTextLTR(label,newText,baseY,dur)
	if not label or not label.Parent then return end
	local gen=(label:GetAttribute("_ltrGen")or 0)+1
	label:SetAttribute("_ltrGen",gen)
	local grad=label:FindFirstChild("_LTRFade")
	local d=AnimDur(dur or 0.28)
	local basePos=UDim2.fromOffset(14,baseY)
	label.Text=newText
	label.TextTransparency=0
	if d<=0 or newText=="" then
		label.Position=basePos
		if grad then grad.Enabled=false end
		return
	end
	if not grad then
		grad=Instance.new("UIGradient")
		grad.Name="_LTRFade"
		grad.Rotation=0
		grad.Parent=label
	end
	local feather=0.14
	local function applyWipe(edge)
		local v0=Clamp((0-(edge-feather))/(2*feather),0,1)
		local v1=Clamp((1-(edge-feather))/(2*feather),0,1)
		local pts={NumberSequenceKeypoint.new(0,v0)}
		local a=edge-feather
		local b=edge+feather
		if a>0.002 and a<0.996 then
			table.insert(pts,NumberSequenceKeypoint.new(a,0))
		end
		if b>0.004 and b<0.998 and b>(pts[#pts].Time+0.002) then
			table.insert(pts,NumberSequenceKeypoint.new(b,1))
		end
		table.insert(pts,NumberSequenceKeypoint.new(1,v1))
		grad.Transparency=NumberSequence.new(pts)
	end
	-- Start fully hidden on the left (pure smooth fade-in, no slide/bounce)
	label.Position=basePos
	applyWipe(-feather)
	grad.Enabled=true
	local startAt=os.clock()
	local conn
	conn=RunService.Heartbeat:Connect(function ()
		if not label.Parent or label:GetAttribute("_ltrGen")~=gen then
			if conn then conn:Disconnect()end
			return
		end
		local t=Clamp((os.clock()-startAt)/d,0,1)
		-- easeOutQuad
		local eased=1-(1-t)^2
		local lw=math.max(label.AbsoluteSize.X,1)
		local maxT=Clamp((label.TextBounds.X/lw),0.18,1)
		local edge=Lerp(-feather,maxT+feather,eased)
		applyWipe(edge)
		if t>=1 then
			conn:Disconnect()
			label.Position=basePos
			grad.Enabled=false
		end
	end)
end
STAGE.Window__UpdateSub_1=function (self)
		local tab=self.ActiveTab
		local sub=tab and tab.ActiveSub
		local titleText=tab and tab.Name or ""
		local subText=""
		if sub and sub.Name and sub.Name~="" and (tab and #tab.Subs>1)then
			subText=sub.Name
		elseif self.Cfg.Subtitle~=""then
			subText=self.Cfg.Subtitle
		elseif sub and sub.Name and sub.Name~=""then
			subText=sub.Name
		end
		if self._lastTitleText==nil then
			self._lastTitleText=titleText
			self.TitleLabel.Text=titleText
		elseif self._lastTitleText~=titleText then
			self._lastTitleText=titleText
			FadeTextLTR(self.TitleLabel,titleText,7,0.45)
		end
		if self._lastSubText==nil then
			self._lastSubText=subText
			self.SubLabel.Text=subText
		elseif self._lastSubText~=subText then
			self._lastSubText=subText
			FadeTextLTR(self.SubLabel,subText,25,0.40)
		end
end Window._UpdateSub=STAGE.Window__UpdateSub_1 function Window:_LayoutDock()
		if self.DockTitle and self.DockTitle:IsA("TextLabel")then self.DockTitle.Visible=not self.Compact end for _,b in ipairs(self.PanelButtons)do b:Layout(nil,self.Compact)end
end function Window:_RestyleDock()for _,b in ipairs(self.PanelButtons)do b:Style(b.Active)end end STAGE.Window__AddPanelButton_1=function (self,panel,icon,label,tip)
		if not self.Dock then
				self.Dock=New("Frame",{Name="Dock",Size=UDim2.new(1,0,0,0),AutomaticSize=Y,LayoutOrder=50,BackgroundTransparency=1,Parent=self.Bottom})List(self.Dock,4)if self.Compact then
						self.DockTitle=New("Frame",{Size=UDim2.new(1,0,0,1),LayoutOrder=0,BackgroundTransparency=0.4,Theme={BackgroundColor3="Stroke"},Parent=self.Dock})
				else
						self.DockTitle=New("TextLabel",{Text="PANELS",Font=Lib.FontBold,TextSize=10,Size=UDim2.new(1,0,0,14),LayoutOrder=0,TextXAlignment=LEFT,Visible=true,
						Theme={TextColor3="Dim"},Parent=self.Dock})
						Pad(self.DockTitle,6,0,0,0)
				end
		end local b=Chip(self.Dock,icon,label,#self.PanelButtons+1)table.insert(self.PanelButtons,b)self:_LayoutDock()Lib:AddTooltip(b.Button,tip or label)
		b.Button.Activated:Connect(function ()panel.UserSet=true panel:Set(not panel.Enabled)end)panel.RailButton=b panel.OnChanged=function (state)
				b:Style(state)if state then b:SetBadge(0)end local t=Lib.Toggles["Show"..panel.Name]if t and t.Value~=state then t:SetValue(state,true)end
		end return b
end Window._AddPanelButton=STAGE.Window__AddPanelButton_1 local MoveSubIndicator STAGE.Window_AddTab_1=function (self,name,icon,hidden)
		local isSys=(name=="Settings")
		local mainCount=0
		for _,t in ipairs(self.Tabs)do if t.Name~="Settings"then mainCount+=1 end end
		local order=isSys and 90 or (mainCount+1)
		local railParent=isSys and self.Bottom or self.TabList
		if isSys and not self.Bottom:FindFirstChild("SysTabSep") then
			New("Frame",{Name="SysTabSep",Size=UDim2.new(1,0,0,1),LayoutOrder=89,BackgroundTransparency=0.55,Theme={BackgroundColor3="Stroke"},Parent=self.Bottom})
		end
		local tab=setmetatable({Window=self,Name=name,Subs={},Default=nil,ActiveSub=nil,Hidden=hidden,_subGen=0},Tab)tab.Rail=SideButton(railParent,icon or "circle",name,order,self.Compact)
		if tab.Rail.Label and self.SideLabels then table.insert(self.SideLabels,tab.Rail.Label)end
		if hidden then tab.Rail.Button.Visible=false end
		if not hidden then Lib:AddTooltip(tab.Rail.Button,function ()return (self.Compact or self.SideCollapsed)and name or nil end)end
		tab.Rail.Button.Activated:Connect(function ()self:SelectTab(tab)end)
		tab.Scroll=New("ScrollingFrame",{Name="Page_"..name,Size=UDim2.fromScale(1,1),AutomaticCanvasSize=Y,ClipsDescendants=true,Visible=false,Parent=self.Pages})Pad(tab.Scroll,0,0,8,12)AttachOverscroll(tab.Scroll)
		-- No UIListLayout on tab.Stack so subtab frames slide freely left/right (Dusk-style dual-page swipe)
		tab.Stack=New("Frame",{Size=UDim2.new(1,0,0,0),AutomaticSize=Y,BackgroundTransparency=1,ClipsDescendants=false,Parent=tab.Scroll})
		tab.PillHolder=New("ScrollingFrame",{Name="PillScroll_"..name,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ClipsDescendants=true,Visible=false,ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.X,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new(),ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,Parent=self.SubBar})
		List(tab.PillHolder,18,Enum.FillDirection.Horizontal,Enum.HorizontalAlignment.Left,Enum.VerticalAlignment.Top)
		tab.PillHolder:GetPropertyChangedSignal("CanvasPosition"):Connect(function ()
			if tab.ActiveSub and os.clock()>=(tab._subIndAnimUntil or 0) then MoveSubIndicator(tab,tab.ActiveSub,true) end
		end)
		-- Smooth mouse-wheel horizontal scrolling with zero visible scrollbar
		tab.PillHolder.InputChanged:Connect(function (i)
			if i.UserInputType~=Enum.UserInputType.MouseWheel then return end
			local maxX=math.max(0,tab.PillHolder.AbsoluteCanvasSize.X-tab.PillHolder.AbsoluteWindowSize.X)
			if maxX<=0 then return end
			local sc=(Lib.Scale and Lib.Scale>0)and Lib.Scale or 1
			local step=(i.Position.Z>0 and -56 or 56)/sc
			local tgtX=Clamp(tab.PillHolder.CanvasPosition.X+step,0,maxX)
			Tween(tab.PillHolder,{CanvasPosition=Vector2.new(tgtX,0)},0.12,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		end)
		tab.SubIndicator=New("Frame",{Name="SubIndicator",Size=UDim2.new(0,0,0,2),Position=UDim2.new(0,0,1,-2),BackgroundTransparency=0,ZIndex=6,Visible=false,Theme={BackgroundColor3="Accent"},Parent=self.SubBar})Corner(tab.SubIndicator,1)
		table.insert(self.Tabs,tab)
		if not self.ActiveTab and not hidden then self:SelectTab(tab)end return tab
end Window.AddTab=STAGE.Window_AddTab_1
function Window:AddSidebarButton(label,icon,order,callback,tooltip)
	if not self.TabList:FindFirstChild("ToolsSep") then
		local sepWrap=New("Frame",{Name="ToolsSep",Size=UDim2.new(1,0,0,10),LayoutOrder=48,BackgroundTransparency=1,Parent=self.TabList})
		New("Frame",{Position=UDim2.new(0,0,0.5,0),Size=UDim2.new(1,0,0,1),BackgroundTransparency=0.55,Theme={BackgroundColor3="Stroke"},Parent=sepWrap})
	end
	if not self.Compact and not self.TabList:FindFirstChild("SysHeader") then
		local sh=New("TextLabel",{Name="SysHeader",Text="TOOLS",Font=Lib.FontBold,TextSize=9,Size=UDim2.new(1,0,0,14),LayoutOrder=49,TextXAlignment=LEFT,ZIndex=3,Theme={TextColor3="Dim"},Parent=self.TabList})
		Pad(sh,8,0,0,0)if self.SideLabels then table.insert(self.SideLabels,sh)end
	end
	local btn=New("TextButton",{Name="Sidebar"..tostring(label):gsub("%s+",""),Text="",Size=UDim2.new(1,0,0,H(28)),LayoutOrder=order or 95,BackgroundTransparency=1,Theme={BackgroundColor3="Field"},Parent=self.TabList})
	Corner(btn,6)
	local ic=Lib.Icon(icon or "circle",14,"Dim",{AnchorPoint=Vector2.new(0.5,0.5),Position=self.Compact and UDim2.fromScale(0.5,0.5)or UDim2.new(0,18,0.5,0),ZIndex=2,Parent=btn},tostring(label):sub(1,1):upper())
	local tl=nil
	if not self.Compact then
		tl=New("TextLabel",{Text=label,Font=Lib.Font,TextSize=12,Size=UDim2.new(1,-38,1,0),Position=UDim2.fromOffset(34,0),TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=2,Theme={TextColor3="SubText"},Parent=btn})
		if self.SideLabels then table.insert(self.SideLabels,tl)end
	end
	if tooltip~=false then
		Lib:AddTooltip(btn,function ()return (self.Compact or self.SideCollapsed)and (tooltip or label)or nil end)
	end
	if self.SideBtns then table.insert(self.SideBtns,{btn=btn,icon=ic,label=tl})end
	btn.MouseEnter:Connect(function ()Tween(btn,{BackgroundTransparency=0.68},0.08)Tint(ic,Lib.Theme.Accent,0.10)if tl then Tween(tl,{TextColor3=Lib.Theme.Text},0.08)end end)
	btn.MouseLeave:Connect(function ()Tween(btn,{BackgroundTransparency=1},0.10)Tint(ic,Lib.Theme.Dim,0.10)if tl then Tween(tl,{TextColor3=Lib.Theme.SubText},0.10)end end)
	if callback then btn.Activated:Connect(function ()Safe(callback)end)end
	return btn
end
local MoveSideIndicator
function Window:SetSidebarCollapsed(state,instant)
	if self.Compact then return end
	state=state and true or false
	if self.SideCollapsed==state and not instant then return end
	self.SideCollapsed=state
	if not instant and Lib and Lib._GetUiLayout and Lib._SaveUiLayout then
		local l=Lib:_GetUiLayout()
		if type(l)=="table" then l.sidebarCollapsed=state Lib:_SaveUiLayout()end
	end
	self._sideGen=(self._sideGen or 0)+1
	local gen=self._sideGen
	local targetSW=state and 54 or 122
	self.SW=targetSW
	local multi=self.ActiveTab~=nil and #self.ActiveTab.Subs>1
	local top=multi and 82 or 52
	local dur=instant and 0 or AnimDur(0.36)
	-- Button tactile pop (subtle spring squash/bounce) & icon swap
	if self.SideToggleBtn and self.SideToggleBtn.Icon then
		local ico=self.SideToggleBtn.Icon
		local nm=state and "chevron-right"or "chevron-left"
		local r=ResolveIcon(nm)
		if r and ico:IsA("ImageLabel") then
			ico.Image=ToAsset(r.Image)
			if r.Pos then ico.ImageRectOffset=r.Pos end
			if r.Size then ico.ImageRectSize=r.Size end
		end
	end
	if not instant and self.SideToggleScale and dur>0 then
		self.SideToggleScale.Scale=0.84
		Tween(self.SideToggleScale,{Scale=1},0.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
	end
	-- Fade text labels out fast before collapsing; fade back in slightly delayed when expanding
	-- Keep Visible = true so UIListLayout never shifts tab/button icons vertically (fixes SideIndicator offset!)
	local function applyLabelTrans(val,t,sty,dir)
		for _,lbl in ipairs(self.SideLabels or {})do
			if lbl and lbl.Parent then
				lbl.Visible=true
				if t<=0 then lbl.TextTransparency=val
				else Tween(lbl,{TextTransparency=val},t,sty,dir)end
			end
		end
		if self.MeChev and self.MeChev.Parent then
			local p=self.MeChev:IsA("ImageLabel")and "ImageTransparency"or "TextTransparency"
			self.MeChev.Visible=true
			if t<=0 then self.MeChev[p]=val
			else Tween(self.MeChev,{[p]=val},t,sty,dir)end
		end
	end
	if dur<=0 then
		self.Side.Size=UDim2.new(0,targetSW,1,0)
		if self.BodyClip then self.BodyClip.Position=UDim2.fromOffset(targetSW,0)self.BodyClip.Size=UDim2.new(1,-targetSW,1,0)end
		if self.SideDiv then self.SideDiv.Position=UDim2.fromOffset(targetSW,0)end
		if self.SideToggleBtn and self.SideToggleBtn.Button then self.SideToggleBtn.Button.Position=UDim2.fromOffset(targetSW,46)end
		if self.Header then self.Header.Position=UDim2.fromOffset(targetSW+1,0)self.Header.Size=UDim2.new(1,-(targetSW+1),0,46)end
		self.SubBar.Position=UDim2.fromOffset(targetSW+14,49)self.SubBar.Size=UDim2.new(1,-(targetSW+28),0,30)
		self.Pages.Position=UDim2.fromOffset(targetSW+12,top)self.Pages.Size=UDim2.new(1,-(targetSW+20),1,-(top+8))
		if self.Logo then self.Logo.Position=state and UDim2.fromScale(0.5,0.5)or UDim2.new(0,22,0.5,0)end
		if self.Avatar then self.Avatar.Position=state and UDim2.new(0.5,-12,0.5,0)or UDim2.new(0,6,0.5,0)end
		for _,tb in ipairs(self.Tabs)do
			if tb.Rail and tb.Rail.Icon then tb.Rail.Icon.Position=state and UDim2.fromScale(0.5,0.5)or UDim2.new(0,18,0.5,0)end
		end
		for _,sb in ipairs(self.SideBtns or {})do
			if sb.icon then sb.icon.Position=state and UDim2.fromScale(0.5,0.5)or UDim2.new(0,18,0.5,0)end
		end
		applyLabelTrans(state and 1 or 0,0)
		MoveSideIndicator(self,self.ActiveTab,true)
		return
	end
	local springStyle=Enum.EasingStyle.Back
	local springDir=Enum.EasingDirection.Out
	if state then
		-- Phase 1: fast text fade-out before width shrinks
		applyLabelTrans(1,0.09,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
		task.delay(AnimDur(0.11),function ()
			if self._sideGen==gen and self.SideCollapsed then applyLabelTrans(1,0)end
		end)
	else
		-- Expanding: fade labels in smoothly after space opens up
		task.delay(AnimDur(0.12),function ()
			if self._sideGen==gen and not self.SideCollapsed then
				applyLabelTrans(0,0.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
			end
		end)
	end
	local delayW=state and 0.03 or 0
	local function runWidth()
		if self._sideGen~=gen then return end
		Tween(self.Side,{Size=UDim2.new(0,targetSW,1,0)},0.34,springStyle,springDir)
		if self.BodyClip then Tween(self.BodyClip,{Position=UDim2.fromOffset(targetSW,0),Size=UDim2.new(1,-targetSW,1,0)},0.34,springStyle,springDir)end
		if self.SideDiv then Tween(self.SideDiv,{Position=UDim2.fromOffset(targetSW,0)},0.34,springStyle,springDir)end
		if self.SideToggleBtn and self.SideToggleBtn.Button then Tween(self.SideToggleBtn.Button,{Position=UDim2.fromOffset(targetSW,46)},0.34,springStyle,springDir)end
		if self.Header then Tween(self.Header,{Position=UDim2.fromOffset(targetSW+1,0),Size=UDim2.new(1,-(targetSW+1),0,46)},0.34,springStyle,springDir)end
		Tween(self.SubBar,{Position=UDim2.fromOffset(targetSW+14,49),Size=UDim2.new(1,-(targetSW+28),0,30)},0.34,springStyle,springDir)
		Tween(self.Pages,{Position=UDim2.fromOffset(targetSW+12,top),Size=UDim2.new(1,-(targetSW+20),1,-(top+8))},0.34,springStyle,springDir)
		if self.Logo then Tween(self.Logo,{Position=state and UDim2.fromScale(0.5,0.5)or UDim2.new(0,22,0.5,0)},0.32,springStyle,springDir)end
		if self.Avatar then Tween(self.Avatar,{Position=state and UDim2.new(0.5,-12,0.5,0)or UDim2.new(0,6,0.5,0)},0.32,springStyle,springDir)end
		for _,tb in ipairs(self.Tabs)do
			if tb.Rail and tb.Rail.Icon then
				Tween(tb.Rail.Icon,{Position=state and UDim2.fromScale(0.5,0.5)or UDim2.new(0,18,0.5,0)},0.32,springStyle,springDir)
			end
		end
		for _,sb in ipairs(self.SideBtns or {})do
			if sb.icon then
				Tween(sb.icon,{Position=state and UDim2.fromScale(0.5,0.5)or UDim2.new(0,18,0.5,0)},0.32,springStyle,springDir)
			end
		end
		if self.SideIndicator and self.SideIndicator.Visible then
			Tween(self.SideIndicator,{Size=UDim2.new(1,-16,0,self.SideIndicator.Size.Y.Offset)},0.34,springStyle,springDir)
		end
	end
	if delayW>0 then task.delay(AnimDur(delayW),runWidth)else runWidth()end
end
function Window:ToggleSidebar()self:SetSidebarCollapsed(not self.SideCollapsed)end
STAGE.Window__UpdateSubBar_1=function (self,skipIndSnap)
		local tab=self.ActiveTab local multi=tab~=nil and #tab.Subs>1 local top=multi and 82 or 52 self.SubBar.Visible=multi and not self.Minimized
		if self.HeaderDiv then self.HeaderDiv.Visible=not self.Minimized end
		local anyCollapse=false
		if self.CollapseCtrl then
			local sub=tab and tab.ActiveSub
			if sub and type(sub.Groupboxes)=="table" then
				for _,gb in ipairs(sub.Groupboxes) do if gb and gb.Collapsible then anyCollapse=true break end end
			end
			self.CollapseCtrl.Visible=anyCollapse
		end
		self.Pages.Position=UDim2.fromOffset(self.SW+12,top)self.Pages.Size=UDim2.new(1,-(self.SW+20),1,-(top+8))
		local rightReserve=anyCollapse and 60 or 0
		for _,t in ipairs(self.Tabs)do
			t.PillHolder.Visible=(t==tab)
			t.PillHolder.Size=UDim2.new(1,-rightReserve,1,0)
			if t.SubIndicator then t.SubIndicator.Visible=(t==tab and multi and not self.Minimized)end
		end
		if not skipIndSnap and tab and tab.ActiveSub and multi and os.clock()>=(tab._subIndAnimUntil or 0) then task.defer(function ()if os.clock()>=(tab._subIndAnimUntil or 0) then MoveSubIndicator(tab,tab.ActiveSub,true)end end) end
end Window._UpdateSubBar=STAGE.Window__UpdateSubBar_1
local function StaggerSub(sub)
	if not sub or not sub.Groupboxes or AnimDur(0.1)<=0 then return end
	local idx=0
	for _,gb in ipairs(sub.Groupboxes)do
		local f=gb and gb.Frame
		if f and f.Parent and f.Visible then
			idx=idx+1
			local sc=f:FindFirstChild("_StaggerScale")
			if not sc then sc=New("UIScale",{Name="_StaggerScale",Scale=1,Parent=f})end
			local tok=(f:GetAttribute("_sTok")or 0)+1
			f:SetAttribute("_sTok",tok)
			sc.Scale=0.975
			local delay=(idx-1)*0.025
			task.delay(delay,function ()
				if f.Parent and f:GetAttribute("_sTok")==tok then
					Tween(sc,{Scale=1},0.20,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
				end
			end)
		end
	end
end
MoveSideIndicator=function (win,tab,instant)
	local ind=win and win.SideIndicator
	if not ind or not ind.Parent then return end
	if not tab or tab==win.ProfileTab or tab.Hidden then
		ind.Visible=false return
	end
	local b=tab.Rail and tab.Rail.Button
	if not b or not b.Parent then return end
	local function Apply()
		if not b.Parent or not ind.Parent or not win.Side or not win.Side.Parent then return end
		local sc=(Lib.Scale and Lib.Scale>0)and Lib.Scale or 1
		local ry=(b.AbsolutePosition.Y-win.Side.AbsolutePosition.Y)/sc
		local rh=b.AbsoluteSize.Y/sc
		if rh<=0 then return end
		local tgtPos=UDim2.fromOffset(8,ry)
		local tgtSz=UDim2.new(1,-16,0,rh)
		if instant or not ind.Visible then
			ind.Position=tgtPos ind.Size=tgtSz ind.Visible=true
		else
			Tween(ind,{Position=tgtPos,Size=tgtSz},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		end
	end
	if b.AbsoluteSize.Y>0 then Apply()else task.defer(Apply)end
end
Window._MoveSideIndicator=MoveSideIndicator
MoveSubIndicator=function (tab,sub,instant)
	local ind=tab and tab.SubIndicator
	local sb=tab and tab.Window and tab.Window.SubBar
	local ph=tab and tab.PillHolder
	if not ind or not ind.Parent or not sb or not ph or not sub or not sub.Pill then return end
	local function Apply()
		if not sub.Pill.Parent or not ind.Parent or not sb.Parent or not ph.Parent then return end
		local sc=(Lib.Scale and Lib.Scale>0)and Lib.Scale or 1
		local rx=(sub.Pill.AbsolutePosition.X-sb.AbsolutePosition.X)/sc
		local rw=sub.Pill.AbsoluteSize.X/sc
		if rw<=0 then return end
		-- Auto-scroll active subtab pill into view when switching tabs/subtabs
		if not instant and ph:IsA("ScrollingFrame") then
			local maxX=math.max(0,ph.AbsoluteCanvasSize.X-ph.AbsoluteWindowSize.X)
			if maxX>0 then
				local relLeft=(sub.Pill.AbsolutePosition.X-ph.AbsolutePosition.X)/sc+ph.CanvasPosition.X
				local relRight=relLeft+rw
				local viewW=ph.AbsoluteWindowSize.X/sc
				local curX=ph.CanvasPosition.X
				local tgtX=curX
				if relLeft<curX+4 then tgtX=math.max(0,relLeft-8)
				elseif relRight>curX+viewW-4 then tgtX=math.min(maxX,relRight-viewW+8) end
				if math.abs(tgtX-curX)>1 then
					Tween(ph,{CanvasPosition=Vector2.new(tgtX,0)},0.20,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
				end
			end
		end
		-- Clip underline strictly to the scrollable PillHolder viewport so it never overlaps Collapse/Expand buttons
		local clipLeft=(ph.AbsolutePosition.X-sb.AbsolutePosition.X)/sc
		local clipRight=clipLeft+(ph.AbsoluteSize.X/sc)
		local vl=math.max(rx,clipLeft)
		local vr=math.min(rx+rw,clipRight)
		local vw=vr-vl
		if vw<=1 then
			ind.Visible=false
			return
		end
		ind.Visible=(tab==tab.Window.ActiveTab and #tab.Subs>1 and not tab.Window.Minimized)
		local tgtPos=UDim2.new(0,vl,1,-2)
		local tgtSz=UDim2.fromOffset(vw,2)
		if tab._subIndTw then pcall(function ()tab._subIndTw:Cancel()end)tab._subIndTw=nil end
		if instant or not ind.Visible then
			tab._subIndAnimUntil=0
			ind.Position=tgtPos ind.Size=tgtSz
		else
			local dur=AnimDur(0.30)
			if dur<=0 then
				tab._subIndAnimUntil=0
				ind.Position=tgtPos ind.Size=tgtSz
			else
				tab._subIndAnimUntil=os.clock()+dur+0.02
				tab._subIndTw=Tween(ind,{Position=tgtPos,Size=tgtSz},0.30,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
			end
		end
	end
	if sub.Pill.AbsoluteSize.X>0 then Apply()else task.defer(Apply)end
end
STAGE.Window_SelectTab_1=function (self,tab)
		if self.ActiveTab==tab then return end local first=self.ActiveTab==nil Lib:ClosePopup()
		local prev=self.ActiveTab
		self._tabGen=(self._tabGen or 0)+1
		local gen=self._tabGen
		if prev and prev.Subs then
			for _,s in ipairs(prev.Subs) do
				if s._Hovered then s._Hovered=false if s._ApplyPillVisual then s._ApplyPillVisual(true)end end
			end
		end
		local animate=(not first and prev~=nil and prev~=tab and AnimDur(0.2)>0)
		for _,t in ipairs(self.Tabs)do
				if t~=tab and not (animate and t==prev) then
					t.Scroll.Visible=false
					t.Scroll.Position=UDim2.new()
				end
				t.Rail:Style(t==tab)
		end
		self.ActiveTab=tab if self.MeFill then Tween(self.MeFill,{BackgroundTransparency=(tab==self.ProfileTab)and 0.3 or 1},0.14)end self:_UpdateSub()self:_UpdateSubBar()
		MoveSideIndicator(self,tab,first)
		if tab.ActiveSub then MoveSubIndicator(tab,tab.ActiveSub,true)end
		if animate then
				local oldIdx=IndexOf(self.Tabs,prev)or 0
				local newIdx=IndexOf(self.Tabs,tab)or 0
				local dir=(newIdx>=oldIdx)and 1 or -1
				local sc=(Lib.Scale and Lib.Scale>0)and Lib.Scale or 1
				local slideH=math.max(self.Pages.AbsoluteSize.Y/sc,260)
				local prevSc=prev.Scroll:FindFirstChild("_SpringScale")or New("UIScale",{Name="_SpringScale",Scale=1,Parent=prev.Scroll})
				local nextSc=tab.Scroll:FindFirstChild("_SpringScale")or New("UIScale",{Name="_SpringScale",Scale=1,Parent=tab.Scroll})
				prev.Scroll.Visible=true
				prev.Scroll.Position=UDim2.new()
				prevSc.Scale=1
				tab.Scroll.Visible=true
				tab.Scroll.Position=UDim2.fromOffset(0,dir*slideH)
				nextSc.Scale=0.985
				-- Zero-overlap dual-page glide + restrained 8px spring settle (avoids aggressive 10% Back.Out overshoot)
				Tween(prev.Scroll,{Position=UDim2.fromOffset(0,-dir*slideH)},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
				Tween(tab.Scroll,{Position=UDim2.fromOffset(0,-dir*8)},0.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
				Tween(nextSc,{Scale=1},0.26,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
				task.delay(AnimDur(0.24),function ()
					if self._tabGen==gen and tab and tab.Scroll then
						Tween(tab.Scroll,{Position=UDim2.new()},0.14,Enum.EasingStyle.Sine,Enum.EasingDirection.Out)
					end
				end)
				task.delay(AnimDur(0.22)+0.02,function ()
					if self._tabGen==gen and prev and prev~=self.ActiveTab and prev.Scroll then
						prev.Scroll.Visible=false
						prev.Scroll.Position=UDim2.new()
						prevSc.Scale=1
					end
				end)
				task.delay(AnimDur(0.38)+0.02,function ()
					if self._tabGen==gen and tab and tab.Scroll then
						tab.Scroll.Position=UDim2.new()
						nextSc.Scale=1
					end
				end)
		else
				tab.Scroll.Visible=true
				tab.Scroll.Position=UDim2.new()
				local sc=tab.Scroll:FindFirstChild("_SpringScale")
				if sc then sc.Scale=1 end
		end
end Window.SelectTab=STAGE.Window_SelectTab_1 function Window:OpenProfile()
		if not self.ProfileTab then self.ProfileTab=Lib:_BuildProfile(self)end self:SelectTab(self.ProfileTab)
end function Tab:Show()self.Window:SelectTab(self)end  function Window:Goto(gb,row)
		if self.Minimized then self:SetMinimized(false,true)end local sub=gb.Sub local tab=sub.Tab self:SelectTab(tab)tab:SelectSub(sub)if gb.Collapsed then gb:SetCollapsed(false)end
		task.spawn(function ()task.wait(0.12)if not row.Parent then return end local sc=tab.Scroll local y=row.AbsolutePosition.Y-sc.AbsolutePosition.Y+sc.CanvasPosition.Y-28 Tween(sc,
		{CanvasPosition=Vector2.new(0,math.max(0,y))},0.25)local hl=New("Frame",{Size=UDim2.new(1,10,1,6),Position=UDim2.fromOffset(-5,-3),BackgroundTransparency=0.7,
		ZIndex=0,Theme={BackgroundColor3="Accent"},Parent=row})Corner(hl,4)Tween(hl,{BackgroundTransparency=1},1.4)task.delay(1.5,function ()hl:Destroy()end)end)
end function Lib:SetPillSize(sz)
		local defSz=self.Touch and 50 or 46
		local s=Clamp(math.floor((tonumber(sz)or defSz)+0.5),28,64)
		self.PillSize=s
		local pill=self.FloatingPill
		if not pill or not pill.Parent then return end
		pill.Size=UDim2.fromOffset(s,s)
		local c=pill:FindFirstChildOfClass("UICorner")
		if c then c.CornerRadius=UDim.new(0,math.floor(s/2))end
		local pImg=pill:FindFirstChildOfClass("ImageLabel")or pill:FindFirstChildOfClass("TextLabel")
		if pImg then
			local isCustom=(self._pillIsCustom==true)
			local logoSz=isCustom and math.floor(s*0.68+0.5)or math.floor(s*0.48+0.5)
			pImg.Size=UDim2.fromOffset(logoSz,logoSz)
			if isCustom then
				local ic=pImg:FindFirstChildOfClass("UICorner")
				if ic then ic.CornerRadius=UDim.new(0,math.floor(logoSz/2))end
			end
		end
		local gSz=self.Gui and self.Gui.AbsoluteSize or GetViewport()
		if gSz.X>0 and gSz.Y>0 then
			if type(self._pillSnapToEdge)=="function" then
				self._pillSnapToEdge()
			else
				local p=pill.Position
				pill.Position=UDim2.fromOffset(Clamp(p.X.Offset,10,math.max(10,gSz.X-s-10)),Clamp(p.Y.Offset,12,math.max(12,gSz.Y-s-12)))
			end
		end
end function Lib:ResetPillPosition()
		local l=self:_GetUiLayout()
		l.pill=nil
		self:_SaveUiLayout()
		local pill=self.FloatingPill
		local defSz=self.Touch and 50 or 46
		self:SetPillSize(defSz)
		if not pill or not pill.Parent then return end
		local gSz=self.Gui and self.Gui.AbsoluteSize or GetViewport()
		if gSz.X<=0 then gSz=GetViewport()end
		local gAbs=self.Gui and self.Gui.AbsolutePosition or Vector2.zero
		local insetTop=math.max(0,-gAbs.Y)
		local minTop=insetTop+72
		local nx=14
		local ny=Clamp(math.floor(gSz.Y*0.28),minTop,math.max(minTop,gSz.Y-defSz-24))
		Tween(pill,{Position=UDim2.fromOffset(nx,ny)},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		l.pill={x=math.floor(nx+0.5),y=math.floor(ny+0.5)}
		self:_SaveUiLayout()
end
function Lib:CreateFloatingPill()
		if self.FloatingPill and self.FloatingPill.Parent then return self.FloatingPill end
		local gSz=self.Gui.AbsoluteSize
		if gSz.X<=0 then gSz=GetViewport()end
		local win=self.MainWindow
		local defSz=self.Touch and 50 or 46
		local pillSz=Clamp(math.floor((tonumber(self.PillSize)or defSz)+0.5),28,64)
		self.PillSize=pillSz
		local gAbs=self.Gui.AbsolutePosition
		local insetTop=math.max(0,-gAbs.Y)
		local startX=14
		local minTop=insetTop+72
		local topY=Clamp(math.floor(gSz.Y*0.28),minTop,math.max(minTop,gSz.Y-pillSz-24))
		local savedLayout=self:_GetUiLayout()
		if savedLayout and savedLayout.pill and tonumber(savedLayout.pill.x) and tonumber(savedLayout.pill.y) then
			startX=Clamp(tonumber(savedLayout.pill.x),10,math.max(10,gSz.X-pillSz-10))
			topY=Clamp(tonumber(savedLayout.pill.y),insetTop+10,math.max(insetTop+10,gSz.Y-pillSz-12))
		end
		local pill=New("TextButton",{Name="FloatingPill",Text="",AutoButtonColor=false,Size=UDim2.fromOffset(pillSz,pillSz),Position=UDim2.fromOffset(startX,topY),BackgroundTransparency=0,ZIndex=30,Visible=self.ShowPill~=false,Theme={BackgroundColor3="Surface"},Parent=self.Gui})
		Corner(pill,math.floor(pillSz/2))local pst=Stroke(pill,"Accent",1.2,0.38)self:_Glass(pill,0.92)AddShadow(pill,math.floor(pillSz/2),36,0.22,4)
		local pScale=New("UIScale",{Scale=1,Parent=pill})
		local pIco=win and win.Cfg.Icon or "sparkles"
		local pCustom=(type(pIco)=="string"and(pIco:find("rbxasset")~=nil or pIco:find("^http")~=nil))or (win and win.Cfg.LogoTint==false)
		self._pillIsCustom=pCustom
		local logoSz=pCustom and math.floor(pillSz*0.68+0.5)or math.floor(pillSz*0.48+0.5)
		local pImg=Lib.Icon(pIco,logoSz,pCustom and nil or "Accent",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=32,Parent=pill},"Z")
		if pCustom and pImg then
			pImg.ImageColor3=WHITE
			for i=#Lib.Registry,1,-1 do
				local r=Lib.Registry[i]
				if r and r[1]==pImg and r[2]=="ImageColor3"then table.remove(Lib.Registry,i)end
			end
			Corner(pImg,math.floor(logoSz/2))
		end
		local pillSnapTw=nil
		local function SnapToEdge()
			if not pill.Parent then return end
			local ds=Lib._ActiveSmoothDrags and Lib._ActiveSmoothDrags[pill]
			if ds and ds.conn then pcall(function ()ds.conn:Disconnect()end)ds.conn=nil end
			if pillSnapTw then pcall(function ()pillSnapTw:Cancel()end)pillSnapTw=nil end
			local gAbs=self.Gui.AbsolutePosition
			local v=self.Gui.AbsoluteSize
			if v.X<=0 or v.Y<=0 then v=GetViewport()end
			-- Account for Roblox topbar inset when IgnoreGuiInset=true (e.g. gAbs.Y = -58)
			local insetTop=math.max(0,-gAbs.Y)
			local sz=self.PillSize or pill.Size.X.Offset
			local px,py=pill.Position.X.Offset,pill.Position.Y.Offset
			local mSide,mTop,mBot=10,insetTop+10,12
			local minX,maxX=mSide,math.max(mSide,v.X-sz-mSide)
			local minY,maxY=mTop,math.max(mTop,v.Y-sz-mBot)
			local dL=math.abs(px-minX)
			local dR=math.abs(maxX-px)
			local dT=math.abs(py-minY)
			local dB=math.abs(maxY-py)
			local mn=math.min(dL,dR,dT,dB)
			local nx,ny=Clamp(px,minX,maxX),Clamp(py,minY,maxY)
			if mn==dL then nx=minX elseif mn==dR then nx=maxX elseif mn==dT then ny=minY else ny=maxY end
			pillSnapTw=Tween(pill,{Position=UDim2.fromOffset(nx,ny)},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
			local l=self:_GetUiLayout()
			l.pill={x=math.floor(nx+0.5),y=math.floor(ny+0.5)}
			self:_SaveUiLayout()
		end
		self._pillSnapToEdge=SnapToEdge
		pill.MouseEnter:Connect(function ()
			Tween(pst,{Color=Lib.Theme.Accent,Transparency=0.08},0.12)
			Tween(pScale,{Scale=1.08},0.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
		end)
		pill.MouseLeave:Connect(function ()
			Tween(pst,{Color=Lib.Theme.Accent,Transparency=0.38},0.14)
			Tween(pScale,{Scale=1},0.16,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		end)
		self:MakeDraggable(pill,pill,{OnTap=function ()Lib:ToggleVisible()end,OnEnd=SnapToEdge})
		self:Connect(self.Gui:GetPropertyChangedSignal("AbsoluteSize"),function ()if pill.Visible then SnapToEdge()end end)
		self.FloatingPill=pill
		return pill
end
function Lib:CreateMobileButton()
		if self.MobileButton then return self.MobileButton end
		local btn=New("TextButton",{Name="MobileToggle",Text="",Size=UDim2.fromOffset(44,44),Position=UDim2.new(0,12,0.55,0),BackgroundTransparency=0,ZIndex=20,Visible=self.ShowPill~=false,
		Theme={BackgroundColor3="Surface"},Parent=self.Gui})
		Corner(btn,12)Stroke(btn,"Accent",1,0.4)New("UIScale",{Scale=1,Parent=btn})local win=self.MainWindow
		local mIco=win and win.Cfg.Icon or "menu"
		local mCustom=(type(mIco)=="string"and(mIco:find("rbxasset")~=nil or mIco:find("^http")~=nil))or (win and win.Cfg.LogoTint==false)
		local mImg=Lib.Icon(mIco,mCustom and 26 or 22,mCustom and nil or "Accent",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=21,Parent=btn})
		if mCustom and mImg then
			mImg.ImageColor3=WHITE
			for i=#Lib.Registry,1,-1 do
				local r=Lib.Registry[i]
				if r and r[1]==mImg and r[2]=="ImageColor3"then table.remove(Lib.Registry,i)end
			end
			Corner(mImg,6)
		end
		self:MakeDraggable(btn,btn,{OnTap=function ()Lib:ToggleVisible()end})self.MobileButton=btn return btn
end STAGE.Tab_AddSubTab_1=function (self,name,icon)
		local win=self.Window local sub=setmetatable({Tab=self,Name=name,Groupboxes={}},SubTab)
		sub.Frame=New("Frame",{Name="Sub_"..name,Size=UDim2.new(1,0,0,0),AutomaticSize=Y,BackgroundTransparency=1,LayoutOrder=#self.Subs+1,Visible=false,Parent=self.Stack})
		sub.Layout=List(sub.Frame,8,Enum.FillDirection.Horizontal,Enum.HorizontalAlignment.Left,Enum.VerticalAlignment.Top)local function Col(order)
				local c=New("Frame",{Size=UDim2.new(0.5,-4,0,0),AutomaticSize=Y,BackgroundTransparency=1,LayoutOrder=order,Parent=sub.Frame})List(c,8)return c
		end sub.Left,sub.Right=Col(1),Col(2)
		sub.Pill=New("TextButton",{Name="Pill_"..name,Text=name,TextSize=13,Size=UDim2.fromOffset(0,H(28)),AutomaticSize=X,LayoutOrder=#self.Subs+1,
		Theme={TextColor3="SubText"},Parent=self.PillHolder})
		sub.Under=New("Frame",{Size=UDim2.new(0,0,0,2),AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,0),BackgroundTransparency=1,Theme={BackgroundColor3="Accent"},Parent=sub.Pill})
		sub._Hovered=false
		sub._PillTweens=nil
		function sub._ApplyPillVisual(instant)
			local on=(self.ActiveSub==sub)
			local hov=(sub._Hovered==true)
			-- Active underline is handled by the shared sliding tab.SubIndicator; sub.Under only shows subtle hover preview
			local tgtSize=(not on and hov)and UDim2.new(0.65,0,0,2)or UDim2.new(0,0,0,2)
			local tgtTrans=(not on and hov)and 0.55 or 1
			local tgtCol=on and Lib.Theme.Text or (hov and Lib.Theme.SubText:Lerp(Lib.Theme.Text,0.75)or Lib.Theme.SubText)
			if sub._PillTweens then
				for _,tw in ipairs(sub._PillTweens) do pcall(tw.Cancel,tw)end
				sub._PillTweens=nil
			end
			if instant then
				sub.Under.Size=tgtSize sub.Under.BackgroundTransparency=tgtTrans sub.Pill.TextColor3=tgtCol return
			end
			local dur=(on or hov)and 0.18 or 0.16
			local sty=(on or hov)and Enum.EasingStyle.Quint or Enum.EasingStyle.Quad
			local t1=TweenService:Create(sub.Under,TweenInfo.new(AnimDur(dur),sty,Enum.EasingDirection.Out),{Size=tgtSize,BackgroundTransparency=tgtTrans})
			local t2=TweenService:Create(sub.Pill,TweenInfo.new(AnimDur(dur),sty,Enum.EasingDirection.Out),{TextColor3=tgtCol})
			sub._PillTweens={t1,t2}t1:Play()t2:Play()
		end
		sub.Pill.MouseEnter:Connect(function ()sub._Hovered=true sub._ApplyPillVisual(false)end)
		sub.Pill.MouseLeave:Connect(function ()sub._Hovered=false sub._ApplyPillVisual(false)end)
		sub.Pill.Activated:Connect(function ()self:SelectSub(sub)end)table.insert(self.Subs,sub)sub:_SetColumns(win.OneCol)if not self.ActiveSub then self:SelectSub(sub)else sub._ApplyPillVisual(true)end
		if win.ActiveTab==self then win:_UpdateSubBar()end return sub
end Tab.AddSubTab=STAGE.Tab_AddSubTab_1 function SubTab:_SetColumns(one)
		if self._FullWidth then
				if self.Left then self.Left.Visible=false end
				if self.Right then self.Right.Visible=false end
				return
		end
		if one then
				self.Layout.FillDirection=Enum.FillDirection.Vertical self.Left.Size,self.Right.Size=UDim2.new(1,0,0,0),UDim2.new(1,0,0,0)
		else
				self.Layout.FillDirection=Enum.FillDirection.Horizontal self.Left.Size,self.Right.Size=UDim2.new(0.5,-4,0,0),UDim2.new(0.5,-4,0,0)
		end
end STAGE.Tab_SelectSub_1=function (self,sub)
		local prev=self.ActiveSub
		self.ActiveSub=sub
		self._subGen=(self._subGen or 0)+1
		local gen=self._subGen
		local isLive=(self.Window.ActiveTab==self and prev~=nil and prev~=sub)
		for _,s in ipairs(self.Subs)do
			if s~=sub and not (isLive and s==prev) then
				s.Frame.Visible=false
				s.Frame.Position=UDim2.new()
			end
			if s._ApplyPillVisual then s._ApplyPillVisual(false)else Tween(s.Pill,{TextColor3=(s==sub)and Lib.Theme.Text or Lib.Theme.SubText},0.14)Tween(s.Under,{BackgroundTransparency=(s==sub)and 0 or 1},0.14)end
		end
		if self.Window.ActiveTab==self then
			self.Window:_UpdateSubBar(true)
			MoveSubIndicator(self,sub,prev==nil or prev==sub)
			if isLive and AnimDur(0.2)>0 then
				local oldIdx=IndexOf(self.Subs,prev)or 0
				local newIdx=IndexOf(self.Subs,sub)or 0
				local dir=(newIdx>=oldIdx)and 1 or -1
				local sc=(Lib.Scale and Lib.Scale>0)and Lib.Scale or 1
				local slideW=math.max((self.Window.Pages.AbsoluteSize.X/sc),280)
				local prevSc=prev.Frame:FindFirstChild("_SpringScale")or New("UIScale",{Name="_SpringScale",Scale=1,Parent=prev.Frame})
				local nextSc=sub.Frame:FindFirstChild("_SpringScale")or New("UIScale",{Name="_SpringScale",Scale=1,Parent=sub.Frame})
				prev.Frame.Visible=true
				prev.Frame.Position=UDim2.new()
				prevSc.Scale=1
				sub.Frame.Visible=true
				sub.Frame.Position=UDim2.fromOffset(dir*slideW,0)
				nextSc.Scale=0.985
				self.Scroll.CanvasPosition=Vector2.new(0,0)
				-- Zero-overlap dual-page glide + restrained 8px spring settle (avoids aggressive 10% Back.Out overshoot)
				Tween(prev.Frame,{Position=UDim2.fromOffset(-dir*slideW,0)},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
				Tween(sub.Frame,{Position=UDim2.fromOffset(-dir*8,0)},0.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
				Tween(nextSc,{Scale=1},0.26,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
				task.delay(AnimDur(0.24),function ()
					if self._subGen==gen and sub and sub.Frame then
						Tween(sub.Frame,{Position=UDim2.new()},0.14,Enum.EasingStyle.Sine,Enum.EasingDirection.Out)
					end
				end)
				task.delay(AnimDur(0.22)+0.02,function ()
					if self._subGen==gen and prev and prev~=self.ActiveSub and prev.Frame then
						prev.Frame.Visible=false
						prev.Frame.Position=UDim2.new()
						prevSc.Scale=1
					end
				end)
				task.delay(AnimDur(0.38)+0.02,function ()
					if self._subGen==gen and sub and sub.Frame then
						sub.Frame.Position=UDim2.new()
						nextSc.Scale=1
					end
				end)
			else
				sub.Frame.Visible=true
				sub.Frame.Position=UDim2.new()
				local sc=sub.Frame:FindFirstChild("_SpringScale")
				if sc then sc.Scale=1 end
			end
		else
			sub.Frame.Visible=true
			sub.Frame.Position=UDim2.new()
		end
		if self.Window and self.Window.ActiveTab==self then self.Window:_UpdateSub()end
end Tab.SelectSub=STAGE.Tab_SelectSub_1 function Tab:_Default()
		if not self.Default then self.Default=self:AddSubTab("General")end return self.Default
end function Tab:AddGroupbox(n,side,o)return self:_Default():AddGroupbox(n,side,o)end function Tab:AddLeftGroupbox(n,o)return self:_Default():AddGroupbox(n,"Left",o)end
function Tab:AddRightGroupbox(n,o)return self:_Default():AddGroupbox(n,"Right",o)end function SubTab:AddLeftGroupbox(n,o)return self:AddGroupbox(n,"Left",o)end
function SubTab:AddRightGroupbox(n,o)return self:AddGroupbox(n,"Right",o)end STAGE.SubTab_AddGroupbox_1=function (self,name,side,opts)
		opts=opts or {}local column=(side=="Right")and self.Right or self.Left local box=setmetatable({Name=name,Sub=self,Order=0,Entries={},Collapsed=false},BoxMT)box.Groupbox=box
		local frame=New("Frame",{Name="Groupbox_"..name,Size=UDim2.new(1,0,0,0),AutomaticSize=Y,LayoutOrder=#self.Groupboxes+1,Theme={BackgroundColor3="Card"},Parent=column})Lib:_Glass(frame,1)
		Corner(frame,6)Stroke(frame,"Stroke",1,0.58)
		New("Frame",{Name="CardTopHighlight",Size=UDim2.new(1,-12,0,1),Position=UDim2.fromOffset(6,0),BackgroundColor3=WHITE,BackgroundTransparency=0.94,BorderSizePixel=0,ZIndex=2,Parent=frame})
		local head=New("TextButton",{Name="Head",Text="",Size=UDim2.new(1,0,0,30),Parent=frame})local tx=12 if opts.Icon then
				Lib.Icon(opts.Icon,13,"SubText",{AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,12,0.5,0),Parent=head})tx=32
		end box.TitleLabel=New("TextLabel",{Text=name,Font=Lib.FontBold,TextSize=12,Size=UDim2.new(1,-(tx+30),1,0),Position=UDim2.fromOffset(tx,0),TextXAlignment=LEFT,Parent=head})
		New("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,30),BackgroundTransparency=0.62,Theme={BackgroundColor3="Stroke"},Parent=frame})
		local container=New("Frame",{Name="Container",Size=UDim2.new(1,0,0,0),Position=UDim2.fromOffset(0,31),AutomaticSize=Y,BackgroundTransparency=1,Parent=frame})Pad(container,12,9,12,12)
		List(container,8)box.Frame,box.Container=frame,container box.Collapsible=opts.Collapsible and true or false local arrow local animToken,activeTweens=0,nil if opts.Collapsible then
				arrow=Lib.Icon("chevron-down",14,"Dim",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-10,0.5,0),Parent=head},"v")
				head.Activated:Connect(function ()box:SetCollapsed(not box.Collapsed)end)
		end function box:SetCollapsed(state)
				if not arrow then return end
				state=(state==true)self.Collapsed=state
				animToken=animToken+1 local tok=animToken
				if activeTweens then for _,tw in ipairs(activeTweens)do pcall(tw.Cancel,tw)end activeTweens=nil end
				local info=TweenInfo.new(AnimDur(state and 0.2 or 0.24),Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
				local twA=TweenService:Create(arrow,info,{Rotation=state and -90 or 0})
				activeTweens={twA}twA:Play()
				local sc=(Lib.Scale and Lib.Scale>0)and Lib.Scale or 1
				local headH=(head.Size.Y.Offset>0)and head.Size.Y.Offset or 30
				local curH=frame.AbsoluteSize.Y/sc
				frame.ClipsDescendants=true
				if state then
					if curH<=headH+1 or not container.Visible then
						container.Visible=false frame.Size=UDim2.new(1,0,0,0)frame.AutomaticSize=Y frame.ClipsDescendants=false activeTweens=nil return
					end
					frame.AutomaticSize=Enum.AutomaticSize.None frame.Size=UDim2.new(1,0,0,curH)
					local twF=TweenService:Create(frame,info,{Size=UDim2.new(1,0,0,headH)})table.insert(activeTweens,twF)
					twF.Completed:Connect(function ()if animToken~=tok then return end container.Visible=false frame.Size=UDim2.new(1,0,0,0)frame.AutomaticSize=Y frame.ClipsDescendants=false activeTweens=nil end)
					twF:Play()
				else
					local startH=container.Visible and math.max(headH,curH)or headH
					frame.AutomaticSize=Enum.AutomaticSize.None frame.Size=UDim2.new(1,0,0,startH)container.Visible=true
					task.spawn(function ()
						task.wait()
						if animToken~=tok or not frame.Parent or not container.Parent then return end
						local contH=container.AbsoluteSize.Y/sc local tgtH=headH+1+math.max(0,contH)
						if tgtH<=startH+1 then frame.Size=UDim2.new(1,0,0,0)frame.AutomaticSize=Y frame.ClipsDescendants=false activeTweens=nil return end
						local twF=TweenService:Create(frame,info,{Size=UDim2.new(1,0,0,tgtH)})table.insert(activeTweens,twF)
						twF.Completed:Connect(function ()if animToken~=tok then return end frame.Size=UDim2.new(1,0,0,0)frame.AutomaticSize=Y frame.ClipsDescendants=false activeTweens=nil end)
						twF:Play()
					end)
				end
		end table.insert(self.Groupboxes,box)if self.Window and self.Window.ActiveTab==self.Tab and self.Tab.ActiveSub==self then self.Window:_UpdateSubBar()end return box
end SubTab.AddGroupbox=STAGE.SubTab_AddGroupbox_1
STAGE.SubTab_AddTable_1=function (self,cfg)
		cfg=Merge({Title="Table",Icon=nil,FullWidth=true,Side="Left",Summary="",RefreshText="Refresh",OnRefresh=nil,Legend=nil,Columns={},RowHeight=24,Rows=nil},cfg)
		local fullW=(cfg.FullWidth~=false)
		local parentCol
		if fullW then
				self._FullWidth=true
				if self.Left then self.Left.Visible=false end
				if self.Right then self.Right.Visible=false end
				parentCol=self.Frame
		else
				parentCol=(cfg.Side=="Right")and self.Right or self.Left
		end
		local card=New("Frame",{Name="Table_"..tostring(cfg.Title),Size=UDim2.new(1,0,0,0),AutomaticSize=Y,LayoutOrder=#self.Groupboxes+1,Theme={BackgroundColor3="Card"},Parent=parentCol})
		Lib:_Glass(card,1)Corner(card,6)Stroke(card,"Stroke",1,0.58)
		New("Frame",{Name="CardTopHighlight",Size=UDim2.new(1,-12,0,1),Position=UDim2.fromOffset(6,0),BackgroundColor3=WHITE,BackgroundTransparency=0.94,BorderSizePixel=0,ZIndex=2,Parent=card})
		local head=New("Frame",{Name="Head",Size=UDim2.new(1,0,0,30),BackgroundTransparency=1,Parent=card})
		local tx=12
		if cfg.Icon then
				Lib.Icon(cfg.Icon,13,"SubText",{AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,12,0.5,0),Parent=head})tx=32
		end
		local hasRefresh=(type(cfg.OnRefresh)=="function")
		local titleLbl=New("TextLabel",{Name="Title",Text=tostring(cfg.Title),Font=Lib.FontBold,TextSize=12,Size=UDim2.fromOffset(0,30),AutomaticSize=X,Position=UDim2.fromOffset(tx,0),TextXAlignment=LEFT,Parent=head})
		local summaryLbl=New("TextLabel",{Name="Summary",Text=tostring(cfg.Summary or ""),TextSize=11,Size=UDim2.new(1,-(tx+(hasRefresh and 140 or 20)),1,0),Position=UDim2.fromOffset(tx+10,0),TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="SubText"},Parent=head})
		local function AlignSummary()
				local tw=(titleLbl.TextBounds and titleLbl.TextBounds.X)or 48
				local sx=tx+math.max(tw,16)+10
				local rightReserve=hasRefresh and 94 or 12
				summaryLbl.Position=UDim2.fromOffset(sx,0)
				summaryLbl.Size=UDim2.new(1,-(sx+rightReserve),1,0)
		end
		titleLbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(AlignSummary)
		task.defer(AlignSummary)
		if hasRefresh then
				local rBtn=New("TextButton",{Name="RefreshBtn",Text="",AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-10,0.5,0),Size=UDim2.fromOffset(74,21),AutoButtonColor=false,ClipsDescendants=true,Theme={BackgroundColor3="Field"},Parent=head})
				Corner(rBtn,5)Stroke(rBtn,"Stroke",1,0.52)
				local rc=New("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Parent=rBtn})
				List(rc,4,Enum.FillDirection.Horizontal,Enum.HorizontalAlignment.Center,Enum.VerticalAlignment.Center)
				Lib.Icon("refresh-cw",11,"SubText",{LayoutOrder=1,Parent=rc})
				New("TextLabel",{Text=tostring(cfg.RefreshText or "Refresh"),TextSize=11,Size=UDim2.fromOffset(0,14),AutomaticSize=X,LayoutOrder=2,Theme={TextColor3="Text"},Parent=rc})
				rBtn.MouseEnter:Connect(function ()Tween(rBtn,{BackgroundColor3=Lib.Theme.FieldHover},0.12)end)
				rBtn.MouseLeave:Connect(function ()Tween(rBtn,{BackgroundColor3=Lib.Theme.Field},0.12)end)
				AttachRipple(rBtn,"Accent")
				rBtn.Activated:Connect(function ()cfg.OnRefresh()end)
		end
		New("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,30),BackgroundTransparency=0.62,Theme={BackgroundColor3="Stroke"},Parent=card})
		local body=New("Frame",{Name="Body",Size=UDim2.new(1,0,0,0),Position=UDim2.fromOffset(0,31),AutomaticSize=Y,BackgroundTransparency=1,Parent=card})
		Pad(body,10,8,10,10)List(body,5)
		local legendDots={}
		if type(cfg.Legend)=="table" and #cfg.Legend>0 then
				local lRow=New("Frame",{Name="Legend",Size=UDim2.new(1,0,0,14),BackgroundTransparency=1,LayoutOrder=1,Parent=body})
				List(lRow,14,Enum.FillDirection.Horizontal,Enum.HorizontalAlignment.Left,Enum.VerticalAlignment.Center)
				for i,it in ipairs(cfg.Legend) do
						local chip=New("Frame",{Size=UDim2.fromOffset(0,14),AutomaticSize=X,BackgroundTransparency=1,LayoutOrder=i,Parent=lRow})
						List(chip,5,Enum.FillDirection.Horizontal,Enum.HorizontalAlignment.Left,Enum.VerticalAlignment.Center)
						local isKey=(type(it.Color)=="string" and Lib.Theme[it.Color]~=nil)
						local dot=New("Frame",{Size=UDim2.fromOffset(6,6),BorderSizePixel=0,LayoutOrder=1,BackgroundColor3=isKey and Lib.Theme[it.Color] or (it.Color or Lib.Theme.SubText),Parent=chip})
						if isKey then Lib:Themed(dot,"BackgroundColor3",it.Color) end
						Corner(dot,3)
						New("TextLabel",{Text=tostring(it.Label or ""),TextSize=11,Size=UDim2.fromOffset(0,14),AutomaticSize=X,LayoutOrder=2,Theme={TextColor3="SubText"},Parent=chip})
						table.insert(legendDots,dot)
				end
		end
		local cols=cfg.Columns or {}
		local colAlign=function (a)
				if a=="Right" or a==Enum.TextXAlignment.Right then return Enum.TextXAlignment.Right end
				if a=="Center" or a==Enum.TextXAlignment.Center then return Enum.TextXAlignment.Center end
				return LEFT
		end
		-- Compute fixed-width left/right column positions cleanly so the Flex column fills all remaining width
		local padX,gap=8,6
		local leftOff,rightOff=padX,padX
		local flexIdx=nil
		local colMeta={}
		for i,c in ipairs(cols) do
				if c.Flex then flexIdx=i break end
		end
		if not flexIdx and #cols>0 then flexIdx=math.min(2,#cols) end
		for i=1,(flexIdx and flexIdx-1 or #cols) do
				local w=tonumber(cols[i].Width)or 56
				colMeta[i]={pos=UDim2.new(0,leftOff,0,0),size=UDim2.new(0,w,1,0)}
				leftOff=leftOff+w+gap
		end
		if flexIdx then
				for i=#cols,flexIdx+1,-1 do
						local w=tonumber(cols[i].Width)or 72
						rightOff=rightOff+w
						colMeta[i]={pos=UDim2.new(1,-rightOff,0,0),size=UDim2.new(0,w,1,0)}
						rightOff=rightOff+gap
				end
				colMeta[flexIdx]={pos=UDim2.new(0,leftOff,0,0),size=UDim2.new(1,-(leftOff+rightOff),1,0)}
		end
		local hdrRow=New("Frame",{Name="Columns",Size=UDim2.new(1,0,0,18),BackgroundTransparency=1,LayoutOrder=2,Parent=body})
		for i,c in ipairs(cols) do
				local m=colMeta[i]
				if m then
						New("TextLabel",{Text=tostring(c.Title or c.Key or ""),Font=Lib.FontBold,TextSize=11,Position=m.pos,Size=m.size,TextXAlignment=colAlign(c.Align),Theme={TextColor3="SubText"},Parent=hdrRow})
				end
		end
		New("Frame",{Size=UDim2.new(1,0,0,1),BackgroundTransparency=0.68,LayoutOrder=3,Theme={BackgroundColor3="Stroke"},Parent=body})
		local rowsHolder=New("Frame",{Name="Rows",Size=UDim2.new(1,0,0,0),AutomaticSize=Y,BackgroundTransparency=1,LayoutOrder=4,Parent=body})
		List(rowsHolder,1)
		local rowPool={}
		local rowH=tonumber(cfg.RowHeight)or 24
		local function ResolveCol(v)
				if typeof(v)=="Color3" then return v,nil end
				if type(v)=="string" and Lib.Theme[v] then return Lib.Theme[v],v end
				return Lib.Theme.Text,"Text"
		end
		local tblObj={Frame=card,Name=cfg.Title,TitleLabel=titleLbl,SummaryLabel=summaryLbl,RowsHolder=rowsHolder,Entries={}}
		local function EnsureRow(i)
				if rowPool[i] then return rowPool[i] end
				local isAlt=(i%2==0)
				local rf=New("Frame",{Name="Row_"..i,Size=UDim2.new(1,0,0,rowH),BackgroundTransparency=isAlt and 0.68 or 1,BorderSizePixel=0,LayoutOrder=i,Theme=isAlt and {BackgroundColor3="Field"} or nil,Parent=rowsHolder})
				Corner(rf,4)
				local lbls={}
				for ci,c in ipairs(cols) do
						local m=colMeta[ci]
						if m then
								local lbl=New("TextLabel",{Text="",RichText=true,Font=c.Bold and Lib.FontBold or Lib.Font,TextSize=tonumber(c.TextSize)or 12,Position=m.pos,Size=m.size,TextXAlignment=colAlign(c.Align),TextTruncate=Enum.TextTruncate.AtEnd,Parent=rf})
								lbls[ci]=lbl
						end
				end
				rf.MouseEnter:Connect(function ()rf.BackgroundColor3=Lib.Theme.FieldHover rf.BackgroundTransparency=0.35 end)
				rf.MouseLeave:Connect(function ()
						if isAlt then rf.BackgroundColor3=Lib.Theme.Field rf.BackgroundTransparency=0.68 else rf.BackgroundTransparency=1 end
				end)
				local entry={Frame=rf,Labels=lbls,KeyMap={}}
				rowPool[i]=entry
				return entry
		end
		function tblObj:SetSummary(txt)
				summaryLbl.Text=tostring(txt or "")
		end
		function tblObj:SetTitle(txt)
				titleLbl.Text=tostring(txt or "")
				AlignSummary()
		end
		function tblObj:SetVisible(s)
				card.Visible=(s==true)
		end
		function tblObj:SetRows(rows)
				rows=rows or {}
				for i,r in ipairs(rows) do
						local entry=EnsureRow(i)
						entry.Frame.Visible=true
						local cells=r.Cells or r
						local baseCol,baseKey=ResolveCol(r.Color)
						for ci,c in ipairs(cols) do
								local lbl=entry.Labels[ci]
								if lbl then
										local k=c.Key or ci
										lbl.Text=tostring(cells[k] or "")
										local cOverride=r.Colors and r.Colors[k]
										local col,ck=baseCol,baseKey
										if cOverride then col,ck=ResolveCol(cOverride) end
										lbl.TextColor3=col
										entry.KeyMap[ci]=ck
								end
						end
				end
				for i=#rows+1,#rowPool do
						rowPool[i].Frame.Visible=false
				end
		end
		-- Keep theme-keyed row text colors synced on SetTheme
		local prevRows=nil
		local origSetRows=tblObj.SetRows
		function tblObj:SetRows(rows)
				prevRows=rows
				origSetRows(self,rows)
		end
		if type(cfg.Rows)=="table" then tblObj:SetRows(cfg.Rows) end
		function tblObj:_RefreshTheme()
				if prevRows then origSetRows(self,prevRows) end
		end
		Lib._Tables=Lib._Tables or {}
		table.insert(Lib._Tables,tblObj)
		table.insert(self.Groupboxes,tblObj)
		if self.Window and self.Window.ActiveTab==self.Tab and self.Tab.ActiveSub==self then self.Window:_UpdateSubBar() end
		return tblObj
end
SubTab.AddTable=STAGE.SubTab_AddTable_1
function Tab:AddTable(cfg)return self:_Default():AddTable(cfg)end
function Groupbox:SetTitle(t)self.TitleLabel.Text=t self.Name=t end function Groupbox:SetVisible(s)self.Frame.Visible=s end
function Groupbox:_NextOrder()self.Order=self.Order+10 return self.Order end local DepBox={}function Elements:AddDependencyBox()
		local box=setmetatable({Order=0,Dependencies={}},{__index=function (_,k)local v=DepBox[k]if v~=nil then return v end return Elements[k]end})box.Groupbox=self.Groupbox
		box.Holder=New("Frame",{Name="DependencyBox",Size=UDim2.new(1,0,0,0),AutomaticSize=Y,BackgroundTransparency=1,LayoutOrder=self:_NextOrder(),Parent=self.Container})List(box.Holder,8)
		box.Container=box.Holder function box:_NextOrder()self.Order=self.Order+10 return self.Order end return box
end function DepBox:Update()
		local visible=true for _,dep in ipairs(self.Dependencies)do
				local v=dep[1].Value if type(v)=="table"then
						if not v[dep[2]]then visible=false break end
				elseif v~=dep[2]then visible=false break end
		end self.Holder.Visible=visible self.Holder.AutomaticSize=visible and Y or Enum.AutomaticSize.None if not visible then self.Holder.Size=UDim2.new(1,0,0,0)end
end function DepBox:SetupDependencies(deps)
		self.Dependencies=deps for _,d in ipairs(deps)do d[1]:OnChanged(function ()self:Update()end)end self:Update()
end function Elements:_Row(height)
		return New("Frame",{Name="Row",Size=UDim2.new(1,0,0,height),BackgroundTransparency=1,LayoutOrder=self:_NextOrder(),Parent=self.Container})
end local function NewObject(kind,idx,info,row,owner,text)
		local obj={Type=kind,Index=idx,Info=info,Row=row,Changed=Signal.new(),Visible=true,_ok=true}function obj:OnChanged(fn)return self.Changed:Connect(fn)end function obj:_Fire(...)
				if self.Index then Lib.Flags[self.Index]=self.Value end Safe(self.Info.Callback,self.Value,...)self.Changed:Fire(self.Value,...)
		end function obj:SetVisible(s)self.Visible=s and true or false self.Row.Visible=self.Visible end if idx then
				Lib.Options[idx]=obj if kind=="Toggle"then Lib.Toggles[idx]=obj end
		end if owner and owner.Groupbox and text then
				table.insert(owner.Groupbox.Entries,{row=row,obj=obj,name=tostring(text),text=(tostring(text).." "..tostring(info.Keywords or "")):lower()})
		end return obj
end local function Static(owner,row)
		if owner.Groupbox then table.insert(owner.Groupbox.Entries,{row=row,obj={Visible=true,_ok=true},name="",text="",static=true})end
end local function AddonHolder(obj)
		if obj.AddonFrame then return obj.AddonFrame end
		local f=New("Frame",{Name="Addons",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-(obj.AddonOffset or 0),0,0),Size=UDim2.new(0,0,1,0),AutomaticSize=X,
		BackgroundTransparency=1,ZIndex=3,Parent=obj.Row})
		List(f,5,Enum.FillDirection.Horizontal,Enum.HorizontalAlignment.Right,Enum.VerticalAlignment.Center)obj.AddonFrame=f
		f:GetPropertyChangedSignal("AbsoluteSize"):Connect(function ()local l=obj.Label if l and l.Parent then l.Size=UDim2.new(1,-((obj.LabelLeft or 0)+(obj.AddonOffset or 0)+f.
		AbsoluteSize.X+8),l.Size.Y.Scale,l.Size.Y.Offset)end end)
		return f
end local function InlinePanel(row)
		local n=(row:GetAttribute("PanelCount")or 0)+1 row:SetAttribute("PanelCount",n)
		local p=New("Frame",{Name="Inline",Size=UDim2.new(1,0,0,0),BackgroundTransparency=0,ClipsDescendants=true,Visible=false,LayoutOrder=row.LayoutOrder+n,
		Theme={BackgroundColor3="Surface"},Parent=row.Parent})
		Corner(p,6)Stroke(p,"Stroke",1,0.2)local o={Frame=p,Open=false,_gen=0}function o:Set(state,h)
				self.Open=state self._gen=self._gen+1 local gen=self._gen if state then
						p.Visible=true Tween(p,{Size=UDim2.new(1,0,0,h)},0.18,Enum.EasingStyle.Quint)
				else
						local t=Tween(p,{Size=UDim2.new(1,0,0,0)},0.14,Enum.EasingStyle.Quint)t.Completed:Connect(function ()if self._gen==gen then p.Visible=false end end)
				end
		end function o:Resize(h)if self.Open then Tween(p,{Size=UDim2.new(1,0,0,h)},0.1)end end return o
end function Elements:AddLabel(text,wrap)
		local row=New("Frame",{Name="Label",Size=UDim2.new(1,0,0,16),AutomaticSize=Y,BackgroundTransparency=1,LayoutOrder=self:_NextOrder(),Parent=self.Container})
		local label=New("TextLabel",{Text=text,TextSize=13,Size=UDim2.new(1,0,0,16),TextXAlignment=LEFT,TextYAlignment=Enum.TextYAlignment.Top,Theme={TextColor3="SubText"},Parent=row})
		if wrap~=false then Wrap(label,nil,nil,16)else label.TextTruncate=Enum.TextTruncate.AtEnd end local obj=NewObject("Label",nil,{},row,self,text)
		obj.TextLabel,obj.Label,obj.Text=label,label,text function obj:SetText(t)label.Text=t self.Text=t end function obj:AddColorPicker(i,inf)return Lib:_CreateColorPicker(self,i,inf)end
		function obj:AddKeyPicker(i,inf)return Lib:_CreateKeyPicker(self,i,inf)end return obj
end function Elements:AddParagraph(title,text)
		local row=New("Frame",{Name="Paragraph",Size=UDim2.new(1,0,0,16),AutomaticSize=Y,BackgroundTransparency=1,LayoutOrder=self:_NextOrder(),Parent=self.Container})List(row,3)
		local t=New("TextLabel",{Text=title,Font=Lib.FontBold,TextSize=13,Size=UDim2.new(1,0,0,16),TextXAlignment=LEFT,LayoutOrder=1,Parent=row})
		local b=New("TextLabel",{Text=text or "",TextSize=12,Size=UDim2.new(1,0,0,14),TextXAlignment=LEFT,TextYAlignment=Enum.TextYAlignment.Top,LayoutOrder=2,
		Theme={TextColor3="SubText"},Parent=row})
		Wrap(b)local obj=NewObject("Paragraph",nil,{},row,self,title)function obj:SetTitle(v)t.Text=v end function obj:SetText(v)b.Text=v end return obj
end function Elements:AddSection(text)
		local row=self:_Row(18)
		New("TextLabel",{Text=string.upper(text),Font=Lib.FontBold,TextSize=10,Size=UDim2.fromScale(1,1),TextXAlignment=LEFT,Position=UDim2.fromOffset(0,3),Theme={TextColor3="Dim"},Parent=row})
		Static(self,row)return row
end function Elements:AddDivider(text)
		local row=self:_Row(text and 14 or 5)if text then
				New("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.fromScale(0,0.5),Theme={BackgroundColor3="Stroke"},Parent=row})
				local l=New("TextLabel",{Text=text,TextSize=10,AutomaticSize=X,Size=UDim2.fromOffset(0,14),AnchorPoint=Vector2.new(0.5,0),Position=UDim2.fromScale(0.5,0),
				BackgroundTransparency=0,Theme={TextColor3="Dim",BackgroundColor3="Card"},Parent=row})
				Pad(l,6,0,6,0)Lib:_Glass(l,1)
		else
				New("Frame",{Size=UDim2.new(1,0,0,1),Position=UDim2.fromOffset(0,2),BackgroundTransparency=0.35,Theme={BackgroundColor3="Stroke"},Parent=row})
		end Static(self,row)return row
end function Elements:AddBlank(h)
		local row=self:_Row(h or 6)Static(self,row)return row
end function Elements:AddCallout(text,kind)
		local key=({info="Accent",success="Good",warn="Warn",error="Bad"})[kind or "info"]or "Accent"
		local row=New("Frame",{Name="Callout",Size=UDim2.new(1,0,0,30),BackgroundTransparency=0.88,LayoutOrder=self:_NextOrder(),Theme={BackgroundColor3=key},Parent=self.Container})Corner(row,5)
		New("Frame",{Size=UDim2.new(0,2,1,-10),Position=UDim2.fromOffset(6,5),Theme={BackgroundColor3=key},Parent=row})
		local l=New("TextLabel",{Text=text,TextSize=12,Size=UDim2.new(1,-28,0,14),Position=UDim2.fromOffset(18,8),TextXAlignment=LEFT,TextYAlignment=Enum.TextYAlignment.Top,Parent=row})
		Wrap(l,row,16)Static(self,row)local o={Row=row}function o:SetText(t)l.Text=t end return o
end function Elements:AddImage(info)
		info=Merge({Image="",Height=90,Fit=true,Round=6},type(info)=="table"and info or {Image=info})local row=self:_Row(info.Height)
		local img=New("ImageLabel",{Image=ToAsset(info.Image),Size=UDim2.fromScale(1,1),ScaleType=info.Fit and Enum.ScaleType.Fit or Enum.ScaleType.Crop,Parent=row})Corner(img,info.Round)
		Static(self,row)local o={Row=row,Image=img}function o:SetImage(v)img.Image=ToAsset(v)end return o
end local function FitLabelHit(row,label,lhit,obj,reserve)
		local function Fit()
				if setthreadidentity then pcall(setthreadidentity,8)end
				pcall(function ()
						if not row.Parent then return end local sc=math.max(Lib.Scale,0.01)local addon=obj.AddonFrame and (obj.AddonFrame.AbsoluteSize.X/sc)or 0
						local avail=math.max(row.AbsoluteSize.X/sc-reserve-addon-8,0)lhit.Size=UDim2.new(0,math.min(label.TextBounds.X+8,avail),1,0)
				end)
		end label:GetPropertyChangedSignal("TextBounds"):Connect(Fit)label:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit)row:GetPropertyChangedSignal("AbsoluteSize"):Connect(Fit)
		task.defer(Fit)
end function Elements:AddToggle(idx,info)
		info=Merge({Text=idx or "Toggle",Default=false,Risky=false,Disabled=false},info)local row=self:_Row(H(26))local obj=NewObject("Toggle",idx,info,row,self,info.Text)
		obj.Value=info.Default and true or false obj._def=obj.Value if idx then Lib.Flags[idx]=obj.Value end local tw,th=Lib.Touch and 42 or 32,Lib.Touch and 24 or 18 local kn=th-6
		local function KX(on)return on and (tw-kn-3)or 3 end obj.AddonOffset=tw+10
		local label=New("TextLabel",{Text=info.Text,TextSize=13,Size=UDim2.new(1,-(tw+8),1,0),TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,
		TextColor3=info.Risky and Lib.Theme.Bad or (obj.Value and Lib.Theme.Text or Lib.Theme.SubText),Parent=row})
		local track=New("Frame",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,0,0.5,0),Size=UDim2.fromOffset(tw,th),Theme={BackgroundColor3="Field"},Parent=row})Corner(track,th/2)
		Lib:_Glass(track,0.7)local tStroke=Stroke(track,"Stroke",1,obj.Value and 1 or 0.15)
		local fill=New("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=obj.Value and 0 or 1,Theme={BackgroundColor3="Accent"},Parent=track})Corner(fill,th/2)
		local knob=New("Frame",{AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,KX(obj.Value),0.5,0),Size=UDim2.fromOffset(kn,kn),ZIndex=2,
		BackgroundColor3=obj.Value and Lib.KnobOn()or Lib.Theme.Dim,Parent=track})
		Corner(knob,kn/2)local lockIco=info.Locked and Lib.Icon("lock",12,"Warn",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-(tw+6),0.5,0),ZIndex=2,Parent=row},"L")or nil
		if info.Locked then label.Size=UDim2.new(1,-(tw+24),1,0) obj.AddonOffset=tw+24 end
		local hit=New("TextButton",{Name="SwitchHit",Text="",Size=UDim2.new(0,tw+8,1,0),AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,4,0,0),ZIndex=2,Parent=row})
		local lhit=New("TextButton",{Name="LabelHit",Text="",Size=UDim2.new(0,0,1,0),ZIndex=2,Parent=row})FitLabelHit(row,label,lhit,obj,obj.AddonOffset)Lib:_AttachPinMenu(lhit,obj)
		Lib:_AttachPinMenu(hit,obj)obj.Label=label
		local flipTok=0
		local function Render()
				flipTok=flipTok+1 local tok=flipTok
				Tween(fill,{BackgroundTransparency=obj.Value and 0 or 1},0.14)Tween(tStroke,{Transparency=obj.Value and 1 or 0.15},0.14)
				if AnimDur(0.1)>0 then
					Tween(knob,{Size=UDim2.fromOffset(kn+6,math.max(kn-1,6)),Position=UDim2.new(0,KX(obj.Value),0.5,0),BackgroundColor3=obj.Value and Lib.KnobOn()or Lib.Theme.Dim},0.10,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
					task.delay(AnimDur(0.08),function ()
						if flipTok==tok and knob.Parent then
							Tween(knob,{Size=UDim2.fromOffset(kn,kn)},0.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
						end
					end)
				else
					knob.Size=UDim2.fromOffset(kn,kn)knob.Position=UDim2.new(0,KX(obj.Value),0.5,0)knob.BackgroundColor3=obj.Value and Lib.KnobOn()or Lib.Theme.Dim
				end
				if not info.Risky then Tween(label,{TextColor3=obj.Value and Lib.Theme.Text or Lib.Theme.SubText},0.12)end
		end function obj:SetValue(v,silent)
				if info.Locked then v=false end
				v=v and true or false if self.Value==v then return end self.Value=v Render()if silent then if idx then Lib.Flags[idx]=v end else self:_Fire()end
		end function obj:SetText(t)label.Text=t end function obj:SetDisabled(s)info.Disabled=s label.TextTransparency=s and 0.55 or (info.Locked and 0.35 or 0) track.BackgroundTransparency=s and 0.5 or (info.Locked and 0.45 or 0)end
		function obj:Toggle()if info.Locked then Safe(info.OnLocked or function ()Lib:ShowPremiumDialog(info.Text)end)return end self:SetValue(not self.Value)end function obj:AddColorPicker(i,inf)return Lib:_CreateColorPicker(self,i,inf)end
		function obj:AddKeyPicker(i,inf)return Lib:_CreateKeyPicker(self,i,inf)end local function Flip()if Lib._PinHold or info.Disabled then return end if info.Locked then Safe(info.OnLocked or function ()Lib:ShowPremiumDialog(info.Text)end)return end obj:SetValue(not obj.Value)end
		if info.Locked then obj.Value=false if idx then Lib.Flags[idx]=false end if lockIco then Lib:AddTooltip(lockIco,"Premium feature — click to upgrade")end end
		hit.Activated:Connect(Flip)lhit.Activated:Connect(Flip)obj:SetDisabled(info.Disabled)Lib:AddTooltip(row,info.Locked and ("Premium · "..tostring(info.Tooltip or info.Text))or info.Tooltip)return obj
end function Elements:AddCheckbox(idx,info)
		info=Merge({Text=idx or "Checkbox",Default=false,Disabled=false},info)local row=self:_Row(H(24))local obj=NewObject("Toggle",idx,info,row,self,info.Text)
		obj.Value=info.Default and true or false obj._def=obj.Value if idx then Lib.Flags[idx]=obj.Value end local bs=Lib.Touch and 20 or 16 obj.AddonOffset,obj.LabelLeft=0,bs+10
		local box=New("Frame",{AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,0,0.5,0),Size=UDim2.fromOffset(bs,bs),Theme={BackgroundColor3="Field"},Parent=row})
		Corner(box,4)Stroke(box,"Stroke",1,0.2)local fill=New("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=obj.Value and 0 or 1,Theme={BackgroundColor3="Accent"},Parent=box})
		Corner(fill,4)local tick=Lib.Icon("check",bs-4,"OnAccent",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=3,Visible=obj.Value,Parent=box},"✓")
		local label=New("TextLabel",{Text=info.Text,TextSize=13,Size=UDim2.new(1,-(bs+10),1,0),Position=UDim2.fromOffset(bs+10,0),TextXAlignment=LEFT,
		TextTruncate=Enum.TextTruncate.AtEnd,TextColor3=obj.Value and Lib.Theme.Text or Lib.Theme.SubText,Parent=row})
		local hit=New("TextButton",{Name="BoxHit",Text="",Size=UDim2.new(0,bs+6,1,0),ZIndex=2,Parent=row})
		local lhit=New("TextButton",{Name="LabelHit",Text="",Size=UDim2.new(0,0,1,0),Position=UDim2.fromOffset(bs+6,0),ZIndex=2,Parent=row})FitLabelHit(row,label,lhit,obj,bs+10)obj.Label=label
		local function Render()
				Tween(fill,{BackgroundTransparency=obj.Value and 0 or 1},0.12)tick.Visible=obj.Value Tween(label,{TextColor3=obj.Value and Lib.Theme.Text or Lib.Theme.SubText},0.12)
		end function obj:SetValue(v,silent)
				v=v and true or false if self.Value==v then return end self.Value=v Render()if silent then if idx then Lib.Flags[idx]=v end else self:_Fire()end
		end function obj:SetText(t)label.Text=t end function obj:SetDisabled(s)info.Disabled=s label.TextTransparency=s and 0.55 or 0 end
		function obj:AddColorPicker(i,inf)return Lib:_CreateColorPicker(self,i,inf)end function obj:AddKeyPicker(i,inf)return Lib:_CreateKeyPicker(self,i,inf)end
		local function Flip()if not info.Disabled then obj:SetValue(not obj.Value)end end hit.Activated:Connect(Flip)lhit.Activated:Connect(Flip)Lib:AddTooltip(row,info.Tooltip)return obj
end function Elements:AddButton(textOrInfo,func)
		local info=type(textOrInfo)=="table"and textOrInfo or {Text=textOrInfo,Func=func}info=Merge({Text="Button",Func=function ()end,DoubleClick=false,Disabled=false,Icon=nil},info)
		local row=self:_Row(H(28))local obj=NewObject("Button",nil,info,row,self,info.Text)
		local button=New("TextButton",{Text=info.Text,TextSize=13,Size=UDim2.fromScale(1,1),BackgroundTransparency=0,ClipsDescendants=true,TextTruncate=Enum.TextTruncate.AtEnd,
		Theme={BackgroundColor3="Field",TextColor3="SubText"},Parent=row})
		Corner(button,5)if info.Icon then
				button.TextXAlignment=LEFT Pad(button,30,3,10,3)
		else
				Pad(button,10,3,10,3)
		end Lib:_Glass(button,0.7)local stroke=Stroke(button,"Stroke",1,0.3)local padL,padT,padR,padB=info.Icon and 30 or 10,3,10,3
		local flash=New("Frame",{Size=UDim2.new(1,padL+padR,1,padT+padB),Position=UDim2.fromOffset(-padL,-padT),BackgroundTransparency=1,Theme={BackgroundColor3="Accent"},Parent=button})
		Corner(flash,5)if info.Icon then
				Lib.Icon(info.Icon,14,"SubText",{AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,-20,0.5,0),Parent=button})
		end if info.Locked then
				button.TextTransparency=0.32
				Lib.Icon("lock",12,"Warn",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,padR-8,0.5,0),ZIndex=3,Parent=button},"L")
		end button.MouseEnter:Connect(function ()if info.Disabled then return end Tween(button,{BackgroundColor3=Lib.Theme.FieldHover,TextColor3=Lib.Theme.Text},0.08)end)
		button.MouseLeave:Connect(function ()Tween(button,{BackgroundColor3=Lib.Theme.Field,TextColor3=Lib.Theme.SubText},0.12)end)AttachRipple(button,"Accent")local armed=false
		button.Activated:Connect(function ()if info.Disabled then return end if info.Locked then Safe(info.OnLocked or function ()Lib:ShowPremiumDialog(info.Text)end)return end if info.DoubleClick then if not armed then armed=true button.Text="Tap again to confirm"stroke.Color,
		stroke.Transparency=Lib.Theme.Warn,0 task.delay(2,function ()if armed then armed=false button.Text=info.Text stroke.Color,stroke.Transparency=Lib.Theme.Stroke,
		0.3 end end)return end armed=false button.Text=info.Text stroke.Color,stroke.Transparency=Lib.Theme.Stroke,0.3 end flash.BackgroundTransparency=0.86 Tween(flash,
		{BackgroundTransparency=1},0.3)Safe(info.Func)obj.Changed:Fire()end)
		function obj:SetText(t)info.Text=t button.Text=t end function obj:SetDisabled(s)info.Disabled=s button.TextTransparency=s and 0.6 or (info.Locked and 0.32 or 0)end function obj:Click()if info.Locked then Safe(info.OnLocked or function ()Lib:ShowPremiumDialog(info.Text)end)return end Safe(info.Func)end
		Lib:AddTooltip(row,info.Locked and ("Premium · "..tostring(info.Tooltip or info.Text))or info.Tooltip)return obj
end function Elements:AddButtonRow(buttons)
		local n=math.max(#buttons,1)local row=self:_Row(H(28))List(row,6,Enum.FillDirection.Horizontal)local out={}for i,bi in ipairs(buttons)do
				local b=New("TextButton",{Text=bi.Text or "Button",TextSize=12,Size=UDim2.new(1/n,-(6*(n-1))/n,1,0),LayoutOrder=i,BackgroundTransparency=0,
				TextTruncate=Enum.TextTruncate.AtEnd,Theme={BackgroundColor3="Field",TextColor3="SubText"},Parent=row})
				Corner(b,5)Stroke(b,"Stroke",1,0.3)Pad(b,8,2,8,2)Lib:_Glass(b,0.7)b.MouseEnter:Connect(function ()Tween(b,{BackgroundColor3=Lib.Theme.FieldHover,TextColor3=Lib.Theme.Text},0.08)end)
				b.MouseLeave:Connect(function ()Tween(b,{BackgroundColor3=Lib.Theme.Field,TextColor3=Lib.Theme.SubText},0.12)end)AttachRipple(b,"Accent")b.Activated:Connect(function ()Safe(bi.Func)end)out[i]=b
		end Static(self,row)return out
end function Elements:AddSlider(idx,info)
		info=Merge({Text=idx or "Slider",Min=0,Max=100,Default=0,Rounding=0,Prefix="",Suffix="",Display=nil,Disabled=false},info)local row=self:_Row(H(38))
		local obj=NewObject("Slider",idx,info,row,self,info.Text)obj.Min,obj.Max=info.Min,info.Max obj.Value=Clamp(info.Default,info.Min,info.Max)obj._def=obj.Value
		if idx then Lib.Flags[idx]=obj.Value end
		local label=New("TextLabel",{Text=info.Text,TextSize=13,Size=UDim2.new(1,-72,0,18),TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="SubText"},Parent=row})
		local valueBox=New("TextBox",{Text="",TextSize=12,Size=UDim2.fromOffset(66,18),AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,0,0,0),TextXAlignment=RIGHT,
		ClearTextOnFocus=true,Theme={BackgroundColor3="Field"},Parent=row})
		Corner(valueBox,4)Pad(valueBox,8,0,8,0)local vStroke=Stroke(valueBox,"Stroke",1,1)local th=Lib.Touch and 6 or 3
		local track=New("Frame",{Size=UDim2.new(1,0,0,th),AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,0,0,H(30)),Theme={BackgroundColor3="Field"},Parent=row})Corner(track,2)
		Lib:_Glass(track,0.7)local fill=New("Frame",{Size=UDim2.fromScale(0,1),Theme={BackgroundColor3="Accent"},Parent=track})Corner(fill,2)local ks=Lib.Touch and 14 or 10
		local knob=New("Frame",{Size=UDim2.fromOffset(ks,ks),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),ZIndex=2,BackgroundColor3=WHITE,Parent=track})Corner(knob,ks/2)
		local knobRing=Stroke(knob,"Accent",2,0.85)
		local hit=New("TextButton",{Text="",Size=UDim2.new(1,0,0,H(22)),Position=UDim2.fromOffset(0,H(19)),ZIndex=3,Parent=row})local function Format(v)
				if info.Display then return tostring(info.Display(v))end local s=info.Rounding>0 and string.format("%."..info.Rounding.."f",v)or tostring(math.floor(v+0.5))
				return info.Prefix..s..info.Suffix
		end local function Render()
				local ratio=Clamp(Map(obj.Value,obj.Min,obj.Max,0,1),0,1)if obj._drag then
						fill.Size=UDim2.fromScale(ratio,1)knob.Position=UDim2.fromScale(ratio,0.5)
				else
						Tween(fill,{Size=UDim2.fromScale(ratio,1)},0.1)Tween(knob,{Position=UDim2.fromScale(ratio,0.5)},0.1)
				end if not valueBox:IsFocused()then valueBox.Text=Format(obj.Value)end
		end function obj:SetValue(v,silent)
				v=tonumber(v)if not v then return end v=Clamp(Round(v,info.Rounding),self.Min,self.Max)if v==self.Value then Render()return end self.Value=v Render()
				if silent then if idx then Lib.Flags[idx]=v end else self:_Fire()end
		end function obj:SetMin(v)self.Min=v self:SetValue(self.Value,true)Render()end function obj:SetMax(v)self.Max=v self:SetValue(self.Value,true)Render()end
		function obj:SetText(t)label.Text=t end
		local restTrackPos=UDim2.new(0,0,0,H(30))
		local function FromPos(pos)
				local w=math.max(track.AbsoluteSize.X,1)
				local raw=(pos.X-track.AbsolutePosition.X)/w
				obj:SetValue(Lerp(obj.Min,obj.Max,Clamp(raw,0,1)))
				-- Elastic rubber-band overshoot at 0% and 100% edges (Dusk-style tactile give)
				local over=0
				if raw<0 then over=raw*w elseif raw>1 then over=(raw-1)*w end
				if over~=0 and AnimDur(0.1)>0 then
					local mag=math.abs(over)
					local pull=math.clamp(mag/(1+mag/18),0,6)*((over<0)and -1 or 1)
					track.Position=UDim2.new(0,pull,0,H(30))
				else
					track.Position=restTrackPos
				end
		end
		local knobScale=New("UIScale",{Scale=1,Parent=knob})
		hit.MouseEnter:Connect(function ()if not info.Disabled then Tween(knobRing,{Transparency=0.55},0.12)end end)
		hit.MouseLeave:Connect(function ()if not obj._drag then Tween(knobRing,{Transparency=0.85},0.14)end end)
		hit.InputBegan:Connect(function (input)if info.Disabled or not IsPress(input)then return end local isTouch=input.UserInputType==Enum.UserInputType.Touch obj._drag=true LockScroll(row,
		true)Tween(label,{TextColor3=Lib.Theme.Text},0.08)Tween(knobScale,{Scale=1.22},0.09,Enum.EasingStyle.Quint)Tween(knobRing,{Transparency=0.32},0.09)FromPos(Pointer(input))local mc,ec mc=UIS.InputChanged:Connect(function (i)if isTouch then if i==input then FromPos(Pointer(
		i))end elseif i.UserInputType==Enum.UserInputType.MouseMovement then FromPos(Pointer(i))end end)ec=UIS.InputEnded:Connect(function (i)local fin=isTouch and (i==input)or (not
		isTouch and i.UserInputType==Enum.UserInputType.MouseButton1)if fin then obj._drag=false LockScroll(row,false)Tween(label,{TextColor3=Lib.Theme.SubText},
		0.12)Tween(knobScale,{Scale=1},0.14,Enum.EasingStyle.Back)Tween(knobRing,{Transparency=0.85},0.14)Tween(track,{Position=restTrackPos},0.22,Enum.EasingStyle.Back)mc:Disconnect()ec:Disconnect()end end)end)
		valueBox.Focused:Connect(function ()valueBox.BackgroundTransparency=0 Tween(vStroke,{Transparency=0.2,Color=Lib.Theme.Accent},0.08)valueBox.Text=tostring(obj.Value)end)
		valueBox.FocusLost:Connect(function ()valueBox.BackgroundTransparency=1 Tween(vStroke,{Transparency=1},0.08)local n=tonumber(valueBox.Text:match("%-?[%d%.]+"))if n then obj:
		SetValue(n)end valueBox.Text=Format(obj.Value)end)
		Render()Lib:AddTooltip(row,info.Tooltip)return obj
end function Elements:AddRange(idx,info)
		info=Merge({Text=idx or "Range",Min=0,Max=100,Default={25,75},Rounding=0,Prefix="",Suffix="",Disabled=false},info)local row=self:_Row(H(38))
		local obj=NewObject("Range",idx,info,row,self,info.Text)obj.Min,obj.Max=info.Min,info.Max local lo,hi=tonumber(info.Default[1])or info.Min,tonumber(info.Default[2])or info.Max
		obj.Value={Min=Clamp(math.min(lo,hi),info.Min,info.Max),Max=Clamp(math.max(lo,hi),info.Min,info.Max)}obj._def={Min=obj.Value.Min,Max=obj.Value.Max}if idx then Lib.Flags[idx]=obj.Value end
		local label=New("TextLabel",{Text=info.Text,TextSize=13,Size=UDim2.new(1,-110,0,18),TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="SubText"},Parent=row})
		local vl=New("TextLabel",{Text="",TextSize=12,Size=UDim2.fromOffset(106,18),AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,0,0,0),TextXAlignment=RIGHT,Parent=row})
		local th=Lib.Touch and 6 or 3 local track=New("Frame",{Size=UDim2.new(1,0,0,th),AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,0,0,H(30)),Theme={BackgroundColor3="Field"},Parent=row})
		Corner(track,2)Lib:_Glass(track,0.7)local fill=New("Frame",{Size=UDim2.fromScale(1,1),Theme={BackgroundColor3="Accent"},Parent=track})Corner(fill,2)
		local ks=Lib.Touch and 14 or 10
		local k1=New("Frame",{Size=UDim2.fromOffset(ks,ks),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),ZIndex=2,BackgroundColor3=WHITE,Parent=track})
		local k2=New("Frame",{Size=UDim2.fromOffset(ks,ks),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(1,0.5),ZIndex=2,BackgroundColor3=WHITE,Parent=track})Corner(k1,ks/2)Corner(k2,ks/2)Stroke(k1,"Accent",2,0.85)Stroke(k2,"Accent",2,0.85)
		local hit=New("TextButton",{Text="",Size=UDim2.new(1,0,0,H(22)),Position=UDim2.fromOffset(0,H(19)),ZIndex=3,Parent=row})local function Fmt(v)
				local s=info.Rounding>0 and string.format("%."..info.Rounding.."f",v)or tostring(math.floor(v+0.5))return info.Prefix..s..info.Suffix
		end local function Render()
				local a=Clamp(Map(obj.Value.Min,obj.Min,obj.Max,0,1),0,1)local b=Clamp(Map(obj.Value.Max,obj.Min,obj.Max,0,1),0,1)fill.Position,fill.Size=UDim2.fromScale(a,0),UDim2.fromScale(b-a,1)
				k1.Position,k2.Position=UDim2.fromScale(a,0.5),UDim2.fromScale(b,0.5)vl.Text=Fmt(obj.Value.Min).." - "..Fmt(obj.Value.Max)
		end function obj:SetValue(v,silent)
				if type(v)~="table"then return end local a,b=tonumber(v.Min or v[1]),tonumber(v.Max or v[2])if not (a and b)then return end
				a,b=Clamp(Round(a,info.Rounding),self.Min,self.Max),Clamp(Round(b,info.Rounding),self.Min,self.Max)if a>b then a,b=b,a end self.Value={Min=a,Max=b}Render()
				if silent then if idx then Lib.Flags[idx]=self.Value end else self:_Fire()end
		end
		hit.InputBegan:Connect(function (input)if info.Disabled or not IsPress(input)then return end local isTouch=input.UserInputType==Enum.UserInputType.Touch LockScroll(row,
		true)local function Ratio(pos)return Clamp((pos.X-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)end local r=Ratio(Pointer(input))local ra,
		rb=Map(obj.Value.Min,obj.Min,obj.Max,0,1),Map(obj.Value.Max,obj.Min,obj.Max,0,1)local which if ra==rb then which=r<ra and "Min"or "Max"else which=(math.abs(r-ra)
		<=math.abs(r-rb))and "Min"or "Max"end local function Upd(pos)local v=Lerp(obj.Min,obj.Max,Ratio(pos))local a,b=obj.Value.Min,obj.Value.Max if which=="Min"then a=math
		.min(v,b)else b=math.max(v,a)end obj:SetValue({Min=a,Max=b})end Upd(Pointer(input))local mc,ec mc=UIS.InputChanged:Connect(function (i)if isTouch then if i==input
		then Upd(Pointer(i))end elseif i.UserInputType==Enum.UserInputType.MouseMovement then Upd(Pointer(i))end end)ec=UIS.InputEnded:Connect(function (i)local fin
		=isTouch and (i==input)or (not isTouch and i.UserInputType==Enum.UserInputType.MouseButton1)if fin then LockScroll(row,false)mc:Disconnect()ec:Disconnect()end end)end)
		Render()Lib:AddTooltip(row,info.Tooltip)return obj
end function Elements:AddInput(idx,info)
		info=Merge({Text=idx or "Input",Default="",Placeholder="",Numeric=false,Finished=false,MaxLength=200},info)local fh=H(26)local row=self:_Row(info.Text~=""and (fh+20)or fh)
		local obj=NewObject("Input",idx,info,row,self,info.Text)obj.Value=tostring(info.Default)obj._def=obj.Value if idx then Lib.Flags[idx]=obj.Value end local y=0 if info.Text~=""then
				New("TextLabel",{Text=info.Text,TextSize=13,Size=UDim2.new(1,0,0,16),TextXAlignment=LEFT,Theme={TextColor3="SubText"},Parent=row})y=20
		end local field=New("Frame",{Size=UDim2.new(1,0,0,fh),Position=UDim2.fromOffset(0,y),BackgroundTransparency=0,Theme={BackgroundColor3="Field"},Parent=row})Corner(field,5)
		Lib:_Glass(field,0.7)local stroke=Stroke(field,"Stroke",1,0.3)
		local box=New("TextBox",{Text=obj.Value,PlaceholderText=info.Placeholder,PlaceholderColor3=Lib.Theme.Dim,TextSize=13,Size=UDim2.new(1,-20,1,0),
		Position=UDim2.fromOffset(10,0),TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Parent=field})
		box.Focused:Connect(function ()Tween(stroke,{Color=Lib.Theme.Accent,Transparency=0.1},0.1)end)local function Clean(t)
				if info.Numeric then t=t:gsub("[^%d%.%-]","")end return t:sub(1,info.MaxLength)
		end
		box.FocusLost:Connect(function (enter)Tween(stroke,{Color=Lib.Theme.Stroke,Transparency=0.3},0.1)if info.Finished and not enter then return end box.Text=Clean(box.Text)obj.
		Value=box.Text obj:_Fire()end)
		if not info.Finished then
				box:GetPropertyChangedSignal("Text"):Connect(function ()if not box:IsFocused()then return end local c=Clean(box.Text)if c~=box.Text then box.Text=c return end obj.Value=c obj:_Fire()end)
		end function obj:SetValue(v,silent)
				v=tostring(v or "")self.Value=v box.Text=v if silent then if idx then Lib.Flags[idx]=v end else self:_Fire()end
		end Lib:AddTooltip(row,info.Tooltip)return obj
end function Elements:AddTextArea(idx,info)
		info=Merge({Text=idx or "Text",Default="",Placeholder="",Height=80,MaxLength=2000},info)local y=info.Text~=""and 20 or 0 local row=self:_Row(info.Height+y)
		local obj=NewObject("Input",idx,info,row,self,info.Text)obj.Value=tostring(info.Default)obj._def=obj.Value if idx then Lib.Flags[idx]=obj.Value end if info.Text~=""then
				New("TextLabel",{Text=info.Text,TextSize=13,Size=UDim2.new(1,0,0,16),TextXAlignment=LEFT,Theme={TextColor3="SubText"},Parent=row})
		end local field=New("Frame",{Size=UDim2.new(1,0,0,info.Height),Position=UDim2.fromOffset(0,y),BackgroundTransparency=0,Theme={BackgroundColor3="Field"},Parent=row})Corner(field,5)
		Lib:_Glass(field,0.7)local stroke=Stroke(field,"Stroke",1,0.3)
		local box=New("TextBox",{Text=obj.Value,PlaceholderText=info.Placeholder,PlaceholderColor3=Lib.Theme.Dim,TextSize=13,Size=UDim2.new(1,-20,1,-14),
		Position=UDim2.fromOffset(10,7),TextXAlignment=LEFT,TextYAlignment=Enum.TextYAlignment.Top,MultiLine=true,TextWrapped=true,ClipsDescendants=true,Parent=field})
		box.Focused:Connect(function ()Tween(stroke,{Color=Lib.Theme.Accent,Transparency=0.1},0.1)end)
		box.FocusLost:Connect(function ()Tween(stroke,{Color=Lib.Theme.Stroke,Transparency=0.3},0.1)box.Text=box.Text:sub(1,info.MaxLength)obj.Value=box.Text obj:_Fire()end)
		function obj:SetValue(v,silent)
				v=tostring(v or "")self.Value=v box.Text=v if silent then if idx then Lib.Flags[idx]=v end else self:_Fire()end
		end return obj
end function Elements:AddDropdown(idx,info)
		info=Merge({Text=idx or "Dropdown",Values={},Default=nil,Multi=false,AllowNull=false,MaxVisible=7,Searchable=nil,Placeholder="Select...",SpecialType=nil,
		ExcludeLocalPlayer=false,Disabled=false},info)
		local hasText=info.Text~=""local fh=H(26)local row=self:_Row(hasText and (fh+20)or fh)local obj=NewObject("Dropdown",idx,info,row,self,info.Text)local function PlayerValues()
				local out={}for _,p in ipairs(Players:GetPlayers())do
						if not (info.ExcludeLocalPlayer and p==LocalPlayer)then table.insert(out,p.Name)end
				end table.sort(out)return out
		end obj.Values=info.SpecialType=="Player"and PlayerValues()or info.Values if info.Searchable==nil then info.Searchable=info.SpecialType=="Player"or #obj.Values>7 end
		local function InitValue()
				local def=info.Default if info.Multi then
						local t={}if type(def)=="table"then
								for k,v in pairs(def)do
										if type(k)=="number"then t[type(v)=="number"and obj.Values[v]or v]=true elseif v then t[k]=true end
								end
						elseif type(def)=="string"then t[def]=true elseif type(def)=="number"and obj.Values[def]then t[obj.Values[def]]=true end return t
				end if type(def)=="number"then return obj.Values[def]end if type(def)=="string"then return def end if info.AllowNull then return nil end return obj.Values[1]
		end obj.Value=InitValue()if info.Multi then
				obj._def={}for k,v in pairs(obj.Value)do obj._def[k]=v end
		else
				obj._def=obj.Value
		end if idx then Lib.Flags[idx]=obj.Value end local y=0 if hasText then
				New("TextLabel",{Text=info.Text,TextSize=13,Size=UDim2.new(1,0,0,16),TextXAlignment=LEFT,Theme={TextColor3="SubText"},Parent=row})y=20
		end local field=New("TextButton",{Name="Field",Text="",Size=UDim2.new(1,0,0,fh),Position=UDim2.fromOffset(0,y),BackgroundTransparency=0,Theme={BackgroundColor3="Field"},Parent=row})
		Corner(field,5)Lib:_Glass(field,0.7)local fieldStroke=Stroke(field,"Stroke",1,0.3)
		local valueLabel=New("TextLabel",{Text="",TextSize=13,Size=UDim2.new(1,info.Locked and -52 or -34,1,0),Position=UDim2.fromOffset(10,0),TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Parent=field})
		local chevron=Lib.Icon("chevron-down",14,"Dim",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-8,0.5,0),Parent=field},"v")
		if info.Locked then valueLabel.TextTransparency=0.35 Lib.Icon("lock",12,"Warn",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-26,0.5,0),ZIndex=2,Parent=field},"L")end local function DisplayText()
				if info.Multi then
						local picked={}for _,v in ipairs(obj.Values)do if obj.Value[v]then table.insert(picked,v)end end if #picked==0 then return info.Placeholder,true end
						if #picked<=2 then return table.concat(picked,", "),false end return #picked.." selected",false
				end if obj.Value==nil then return info.Placeholder,true end return tostring(obj.Value),false
		end local panel=InlinePanel(row)local pf=panel.Frame local optH=H(26)local searchH=info.Searchable and 34 or 0 local search if info.Searchable then
				local sb=New("Frame",{Size=UDim2.new(1,-12,0,24),Position=UDim2.fromOffset(6,5),BackgroundTransparency=0,Theme={BackgroundColor3="Field"},Parent=pf})Corner(sb,4)
				search=New("TextBox",{Text="",PlaceholderText="Search...",PlaceholderColor3=Lib.Theme.Dim,TextSize=12,Size=UDim2.new(1,-16,1,0),Position=UDim2.fromOffset(8,0),
				TextXAlignment=LEFT,Parent=sb})
		end local scroll=New("ScrollingFrame",{Size=UDim2.new(1,-8,1,-(8+searchH)),Position=UDim2.fromOffset(4,4+searchH),AutomaticCanvasSize=Y,ScrollBarThickness=2,Parent=pf})List(scroll,2)
		local buttons={}local function IsSelected(v)if info.Multi then return obj.Value[v]==true end return obj.Value==v end local function PanelH()
				local count=0 for _,b in ipairs(buttons)do if b.Visible then count=count+1 end end return math.min(math.max(count,1),info.MaxVisible)*(optH+2)+8+searchH
		end local function Style(open)
				Tween(fieldStroke,{Color=open and Lib.Theme.Accent or Lib.Theme.Stroke,Transparency=open and 0.1 or 0.3},0.1)Tween(chevron,{Rotation=open and 180 or 0},0.12)
		end local function Select(v)
				if info.Multi then
						obj.Value[v]=(not obj.Value[v])or nil obj:_Refresh()obj:_Fire()
				else
						if obj.Value==v and info.AllowNull then obj.Value=nil else obj.Value=v end obj:_Refresh()obj:_Fire()obj:Close()
				end
		end local function BuildButtons()
				for _,b in ipairs(buttons)do b:Destroy()end buttons={}for i,v in ipairs(obj.Values)do
						local b=New("TextButton",{Name=tostring(v),Text="",Size=UDim2.new(1,0,0,optH),BackgroundTransparency=1,LayoutOrder=i,Theme={BackgroundColor3="Field"},Parent=scroll})Corner(b,4)
						New("TextLabel",{Name="T",Text=tostring(v),TextSize=13,Size=UDim2.new(1,-40,1,0),Position=UDim2.fromOffset(10,0),TextXAlignment=LEFT,
						TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="SubText"},Parent=b})
						if info.Multi then
								local box=New("Frame",{Name="Mark",Size=UDim2.fromOffset(13,13),AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-9,0.5,0),BackgroundTransparency=0,
								Theme={BackgroundColor3="Field"},Parent=b})
								Corner(box,3)Stroke(box,"Stroke",1,0.2)
								New("TextLabel",{Name="Tick",Text="✓",Font=Enum.Font.GothamBold,TextSize=10,Size=UDim2.fromScale(1,1),TextTransparency=1,Theme={TextColor3="OnAccent"},Parent=box})
						else
								local dot=New("Frame",{Name="Mark",Size=UDim2.fromOffset(6,6),AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-11,0.5,0),BackgroundTransparency=1,
								Theme={BackgroundColor3="Accent"},Parent=b})
								Corner(dot,3)
						end b.MouseEnter:Connect(function ()if not IsSelected(v)then Tween(b,{BackgroundTransparency=0.4},0.06)end end)
						b.MouseLeave:Connect(function ()if not IsSelected(v)then Tween(b,{BackgroundTransparency=1},0.06)end end)Press(b,function ()Select(v)end)table.insert(buttons,b)
				end obj:_Refresh()
		end if search then
				search:GetPropertyChangedSignal("Text"):Connect(function ()local q=search.Text:lower()for _,b in ipairs(buttons)do b.Visible=q==""or b.Name:lower():find(q,1,
				true)~=nil end panel:Resize(PanelH())end)
		end function obj:_Refresh()
				local t,empty=DisplayText()valueLabel.Text=t valueLabel.TextColor3=empty and Lib.Theme.Dim or Lib.Theme.Text for i,b in ipairs(buttons)do
						local v=obj.Values[i]local sel=IsSelected(v)b.BackgroundTransparency=sel and 0.5 or 1 local tl=b:FindFirstChild("T")
						if tl then tl.TextColor3=sel and Lib.Theme.Text or Lib.Theme.SubText end local m=b:FindFirstChild("Mark")if m then
								if info.Multi then
										m.BackgroundColor3=sel and Lib.Theme.Accent or Lib.Theme.Field local tk=m:FindFirstChild("Tick")if tk then tk.TextTransparency=sel and 0 or 1 end
								else
										m.BackgroundTransparency=sel and 0 or 1
								end
						end
				end
		end function obj:Open()
				if info.Disabled or panel.Open then return end if info.Locked then Safe(info.OnLocked or function ()Lib:ShowPremiumDialog(info.Text)end)return end BuildButtons()if search then search.Text=""end panel:Set(true,PanelH())Style(true)
		end function obj:Close()
				if not panel.Open then return end panel:Set(false)Style(false)
		end function obj:SetValue(v,silent)
				if info.Locked then return end
				if info.Multi then
						local t={}if type(v)=="table"then
								for k,val in pairs(v)do if type(k)=="number"then t[val]=true elseif val then t[k]=true end end
						end self.Value=t
				else
						self.Value=v
				end self:_Refresh()if silent then if idx then Lib.Flags[idx]=self.Value end else self:_Fire()end
		end function obj:SetValues(values)
				self.Values=values if info.Multi then
						for k in pairs(self.Value)do if not IndexOf(values,k)then self.Value[k]=nil end end
				elseif self.Value~=nil and not IndexOf(values,self.Value)then
						self.Value=(not info.AllowNull)and values[1]or nil
				end self:_Refresh()if panel.Open then BuildButtons()panel:Resize(PanelH())end
		end function obj:GetActive()
				local out={}if info.Multi then for _,v in ipairs(self.Values)do if self.Value[v]then table.insert(out,v)end end end return out
		end function obj:SetDisabled(s)info.Disabled=s valueLabel.TextTransparency=s and 0.6 or 0 end field.Activated:Connect(function ()if panel.Open then obj:Close()else obj:Open()end end)
		field.MouseEnter:Connect(function ()if not panel.Open then Tween(field,{BackgroundColor3=Lib.Theme.FieldHover},0.08)end end)
		field.MouseLeave:Connect(function ()Tween(field,{BackgroundColor3=Lib.Theme.Field},0.1)end)if info.SpecialType=="Player"then
				local function Update()obj:SetValues(PlayerValues())end Lib:Connect(Players.PlayerAdded,Update)Lib:Connect(Players.PlayerRemoving,function ()task.defer(Update)end)
		end obj:_Refresh()Lib:AddTooltip(row,info.Tooltip)return obj
end function Elements:AddSegmented(idx,info)
		info=Merge({Text=idx or "Segmented",Values={},Default=1,Disabled=false},info)local hasText=info.Text~=""local fh=H(26)local row=self:_Row(hasText and (fh+20)or fh)
		local obj=NewObject("Segmented",idx,info,row,self,info.Text)obj.Values=info.Values obj.Value=type(info.Default)=="number"and obj.Values[info.Default]or info.Default or obj.Values[1]
		obj._def=obj.Value if idx then Lib.Flags[idx]=obj.Value end local y=0 if hasText then
				New("TextLabel",{Text=info.Text,TextSize=13,Size=UDim2.new(1,0,0,16),TextXAlignment=LEFT,Theme={TextColor3="SubText"},Parent=row})y=20
		end local bar=New("Frame",{Size=UDim2.new(1,0,0,fh),Position=UDim2.fromOffset(0,y),BackgroundTransparency=0,Theme={BackgroundColor3="Field"},Parent=row})
		Corner(bar,5)Stroke(bar,"Stroke",1,0.3)Lib:_Glass(bar,0.7)local n=math.max(#obj.Values,1)
		local sel=New("Frame",{Size=UDim2.new(1/n,-4,1,-4),Position=UDim2.new(0,2,0,2),BackgroundTransparency=0.8,Theme={BackgroundColor3="Accent"},Parent=bar})Corner(sel,4)local buttons={}
		local function Render()
				local i=IndexOf(obj.Values,obj.Value)or 1 Tween(sel,{Position=UDim2.new((i-1)/n,2,0,2)},0.14,Enum.EasingStyle.Quint)
				for j,b in ipairs(buttons)do Tween(b,{TextColor3=(j==i)and Lib.Theme.Text or Lib.Theme.SubText},0.12)end
		end for i,v in ipairs(obj.Values)do
				local b=New("TextButton",{Text=tostring(v),TextSize=12,Size=UDim2.new(1/n,0,1,0),Position=UDim2.new((i-1)/n,0,0,0),ZIndex=2,
				TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="SubText"},Parent=bar})
				Pad(b,4,0,4,0)b.Activated:Connect(function ()if not info.Disabled then obj:SetValue(v)end end)buttons[i]=b
		end function obj:SetValue(v,silent)
				if not IndexOf(self.Values,v)or self.Value==v then return end self.Value=v Render()if silent then if idx then Lib.Flags[idx]=v end else self:_Fire()end
		end function obj:SetDisabled(s)info.Disabled=s end task.defer(Render)Lib:AddTooltip(row,info.Tooltip)return obj
end function Elements:AddStat(idx,info)
		info=Merge({Text=idx or "Stat",Default="-"},info)local row=self:_Row(H(20))local obj=NewObject("Stat",idx,info,row,self,info.Text)obj.Value=info.Default
		New("TextLabel",{Text=info.Text,TextSize=13,Size=UDim2.new(0.42,0,1,0),TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="SubText"},Parent=row})
		local v=New("TextLabel",{Text=tostring(obj.Value),TextSize=13,Size=UDim2.new(0.58,0,1,0),Position=UDim2.fromScale(0.42,0),TextXAlignment=RIGHT,
		TextTruncate=Enum.TextTruncate.AtEnd,Parent=row})
		function obj:SetValue(val,color)self.Value=val v.Text=tostring(val)v.TextColor3=color or Lib.Theme.Text end return obj
end function Elements:AddProgress(idx,info)
		info=Merge({Text=idx or "Progress",Min=0,Max=100,Default=0,Suffix="%",Rounding=0},info)local row=self:_Row(H(30))local obj=NewObject("Progress",idx,info,row,self,info.Text)
		obj.Value=Clamp(info.Default,info.Min,info.Max)New("TextLabel",{Text=info.Text,TextSize=13,Size=UDim2.new(1,-60,0,16),TextXAlignment=LEFT,Theme={TextColor3="SubText"},Parent=row})
		local vl=New("TextLabel",{Text="",TextSize=12,Size=UDim2.fromOffset(60,16),AnchorPoint=Vector2.new(1,0),Position=UDim2.fromScale(1,0),TextXAlignment=RIGHT,Parent=row})
		local back=New("Frame",{Size=UDim2.new(1,0,0,4),Position=UDim2.new(0,0,1,-6),Theme={BackgroundColor3="Field"},Parent=row})Corner(back,2)
		local fill=New("Frame",{Size=UDim2.fromScale(0,1),Theme={BackgroundColor3="Accent"},Parent=back})Corner(fill,2)local function Render()
				Tween(fill,{Size=UDim2.fromScale(Clamp(Map(obj.Value,info.Min,info.Max,0,1),0,1),1)},0.2)
				vl.Text=(info.Rounding>0 and string.format("%."..info.Rounding.."f",obj.Value)or tostring(math.floor(obj.Value+0.5)))..info.Suffix
		end function obj:SetValue(v)self.Value=Clamp(tonumber(v)or self.Value,info.Min,info.Max)Render()end Render()return obj
end function Elements:AddLog(idx,info)
		info=Merge({Text="",Height=110,MaxLines=100},info)local row=self:_Row(info.Height)local obj=NewObject("Log",idx,info,row,self,info.Text~=""and info.Text or nil)
		local scroll=New("ScrollingFrame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=0,AutomaticCanvasSize=Y,Theme={BackgroundColor3="Field"},Parent=row})
		Corner(scroll,5)Stroke(scroll,"Stroke",1,0.3)List(scroll,1)Pad(scroll,8,6,8,6)Lib:_Glass(scroll,0.7)local count=0 local colors={info="SubText",good="Good",warn="Warn",bad="Bad"}
		function obj:Log(text,kind)
				count=count+1
				local l=New("TextLabel",{Text=os.date("%H:%M:%S").." "..tostring(text),TextSize=11,Size=UDim2.new(1,0,0,13),TextXAlignment=LEFT,
				TextYAlignment=Enum.TextYAlignment.Top,LayoutOrder=count,Theme={TextColor3=colors[kind or "info"]or "SubText"},Parent=scroll})
				Wrap(l,nil,nil,13)local kids={}for _,c in ipairs(scroll:GetChildren())do if c:IsA("TextLabel")then table.insert(kids,c)end end
				if #kids>info.MaxLines then table.sort(kids,function (a,b)return a.LayoutOrder<b.LayoutOrder end)kids[1]:Destroy()end task.defer(function ()scroll.CanvasPosition=Vector2.new(0,1e6)end)
		end function obj:Clear()for _,c in ipairs(scroll:GetChildren())do if c:IsA("TextLabel")then c:Destroy()end end end return obj
end function Elements:AddAvatar3D(height)
		local S=height or 160 local row=self:_Row(S)Static(self,row)local sub=self.Groupbox.Sub
		local holder=New("Frame",{Name="Avatar3D",Size=UDim2.fromScale(1,1),BackgroundTransparency=0,ClipsDescendants=true,Theme={BackgroundColor3="Surface"},Parent=row})
		Corner(holder,8)Stroke(holder,"Stroke",1,0.3)
		local vp=New("ViewportFrame",{Size=UDim2.fromOffset(S,S),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),BackgroundTransparency=1,
		Ambient=Color3.fromRGB(165,165,178),LightColor=Color3.fromRGB(255,244,230),LightDirection=Vector3.new(-0.4,-0.6,-0.7),Parent=holder})
		local cam=Instance.new("Camera")cam.FieldOfView=30 cam.Parent=vp vp.CurrentCamera=cam
		local msg=New("TextLabel",{Text="Loading avatar...",TextSize=11,Size=UDim2.fromScale(1,1),Theme={TextColor3="Dim"},Parent=holder})
		local hint=New("TextLabel",{Text="drag to rotate",TextSize=10,AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(0.5,0,1,-5),Size=UDim2.new(1,0,0,12),ZIndex=4,
		Theme={TextColor3="Dim"},Parent=holder})
		task.delay(4,function ()if hint.Parent then Tween(hint,{TextTransparency=1},0.6)end end)local st={model=nil,angle=0.35,base=0,vel=0,dist=10,drag=false,idle=0}local function Build()
				if st.model then st.model:Destroy()st.model=nil end local char=LocalPlayer.Character
				if not (char and char:FindFirstChild("HumanoidRootPart"))then msg.Text="Loading avatar..."msg.Visible=true return end local clone=CloneChar(char)
				if not clone then msg.Text="Preview unavailable"msg.Visible=true return end for _,d in ipairs(clone:GetDescendants())do
						if d:IsA("BaseScript")or d:IsA("Sound")or d:IsA("Highlight")or d:IsA("BillboardGui")or d:IsA("SurfaceGui")or d:IsA("ForceField")
								or d:IsA("ParticleEmitter")or d:IsA("Fire")or d:IsA("Smoke")or d:IsA("Sparkles")or d:IsA("Beam")or d:IsA("Trail")then
								d:Destroy()
						elseif d:IsA("BasePart")then
								d.Anchored,d.CanCollide,d.Massless=true,false,true
						end
				end local hum=clone:FindFirstChildOfClass("Humanoid")if hum then
						hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None hum.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff
				end clone.Parent=vp local cf,size=clone:GetBoundingBox()local croot=clone:FindFirstChild("HumanoidRootPart")local look=croot and croot.CFrame.LookVector or Vector3.new(0,0,-1)
				st.base=math.atan2(look.X,look.Z)clone:PivotTo(CFrame.new(-cf.Position)*clone:GetPivot())st.dist=((size.Y/0.8)/2)/math.tan(math.rad(cam.FieldOfView)/2)+size.Z/2 st.model=clone
				msg.Visible=false
		end Build()Lib:Connect(LocalPlayer.CharacterAdded,function ()task.wait(1.5)if holder.Parent then Build()end end)
		task.delay(2,function ()if holder.Parent and not st.model then Build()end end)local hit=New("TextButton",{Text="",Size=UDim2.fromScale(1,1),ZIndex=5,Parent=holder})
		hit.InputBegan:Connect(function (input)if not IsPress(input)then return end local isTouch=input.UserInputType==Enum.UserInputType.Touch LockScroll(hit,
		true)st.drag=true if hint.TextTransparency<1 then Tween(hint,{TextTransparency=1},0.3)end local last,lastT=Pointer(input).X,os.clock()local mc,
		ec mc=UIS.InputChanged:Connect(function (i)if isTouch then if i~=input then return end elseif i.UserInputType~=Enum.UserInputType.MouseMovement then return end local x,t=Pointer(i).X,
		os.clock()local d=(x-last)/math.max(Lib.Scale,0.01)*0.014 st.angle=st.angle-d st.vel=Lerp(st.vel,Clamp(-d/math.max(t-lastT,1/240),-10,10),0.4)last,
		lastT=x,t end)ec=UIS.InputEnded:Connect(function (i)local fin=isTouch and (i==input)or (not isTouch and i.UserInputType==Enum.UserInputType.MouseButton1)if not fin then return end mc
		:Disconnect()ec:Disconnect()LockScroll(hit,false)st.drag=false if os.clock()-lastT>0.08 then st.vel=0 end st.idle=os.clock()+2 end)end)
		Lib:Connect(RunService.RenderStepped,function (dt)if not holder.Parent or not st.model then return end local w=Lib.MainWindow if not (Lib.Visible and sub.Frame.Visible and sub.Tab.Scroll.
		Visible and not (w and w.Minimized))then return end if not st.drag then st.angle=st.angle+st.vel*dt st.vel=st.vel*math.exp(-dt*3.5)if os.clock()>st.idle then st.angle=st
		.angle+0.55*dt end end local a=st.angle+st.base cam.CFrame=CFrame.lookAt(Vector3.new(math.sin(a),0.06,math.cos(a))*st.dist,Vector3.zero)end)
		return row
end local function DragArea(frame,fn,guard)
		frame.Active=true
		frame.InputBegan:Connect(function (input)if not IsPress(input)then return end if guard and not guard()then return end local isTouch=input.UserInputType==Enum.UserInputType.Touch LockScroll(
		frame,true)local function Update(pos)local p,s=frame.AbsolutePosition,frame.AbsoluteSize fn(Clamp((pos.X-p.X)/math.max(s.X,1),0,1),Clamp((pos.Y-p.Y)/math.
		max(s.Y,1),0,1))end Update(Pointer(input))local mc,ec mc=UIS.InputChanged:Connect(function (i)if isTouch then if i==input then Update(Pointer(i))end elseif i.UserInputType
		==Enum.UserInputType.MouseMovement then Update(Pointer(i))end end)ec=UIS.InputEnded:Connect(function (i)local fin=isTouch and (i==input)or (not isTouch and i.UserInputType==Enum.
		UserInputType.MouseButton1)if fin then mc:Disconnect()ec:Disconnect()LockScroll(frame,false)end end)end)
end
local Rainbow=ColorSequence.new({ColorSequenceKeypoint.new(0.00,Color3.fromHSV(0.00,1,1)),ColorSequenceKeypoint.new(0.17,Color3.fromHSV(0.17,1,1)),
ColorSequenceKeypoint.new(0.33,Color3.fromHSV(0.33,1,1)),ColorSequenceKeypoint.new(0.50,Color3.fromHSV(0.50,1,1)),ColorSequenceKeypoint.new(0.67,Color3.fromHSV(0.67,1,
1)),ColorSequenceKeypoint.new(0.83,Color3.fromHSV(0.83,1,1)),ColorSequenceKeypoint.new(1.00,Color3.fromHSV(1.00,1,1)),})
STAGE.Lib__CreateColorPicker_1=function (self,owner,idx,info)
		info=Merge({Default=Color3.new(1,1,1),Transparency=nil,Rainbow=true},info)local holder=AddonHolder(owner)local picker=NewObject("ColorPicker",idx,info,owner.Row)
		picker.Hue,picker.Sat,picker.Vib=info.Default:ToHSV()picker.Value,picker.Transparency,picker.RainbowOn=info.Default,info.Transparency,false picker._def=info.Default
		if idx then Lib.Flags[idx]=picker.Value end
		local swatch=New("TextButton",{Text="",Size=UDim2.fromOffset(Lib.Touch and 30 or 24,Lib.Touch and 18 or 14),BackgroundTransparency=0,BackgroundColor3=picker.Value,
		LayoutOrder=#holder:GetChildren(),Parent=holder})
		Corner(swatch,3)local swStroke=Stroke(swatch,"Stroke",1)local hasAlpha=info.Transparency~=nil local svH=110 local height=8+svH+8+12+8+(hasAlpha and 20 or 0)+24+10
		local panel=InlinePanel(owner.Row)local popup=panel.Frame local function Hit(parent)return New("TextButton",{Text="",Size=UDim2.fromScale(1,1),ZIndex=5,Parent=parent})end
		local sv=New("Frame",{Size=UDim2.new(1,-16,0,svH),Position=UDim2.fromOffset(8,8),BackgroundTransparency=0,BackgroundColor3=Color3.fromHSV(picker.Hue,1,1),Parent=popup})Corner(sv,4)
		local white=New("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=0,BackgroundColor3=WHITE,ZIndex=2,Parent=sv})Corner(white,4)
		New("UIGradient",{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,1)}),Parent=white})
		local black=New("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=0,BackgroundColor3=Color3.new(0,0,0),ZIndex=3,Parent=sv})Corner(black,4)
		New("UIGradient",{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,0)}),Parent=black})
		local svMarker=New("Frame",{Size=UDim2.fromOffset(10,10),AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,ZIndex=4,Parent=sv})Corner(svMarker,5)Stroke(svMarker,"Text",2)
		local svHit=Hit(sv)local hueBar=New("Frame",{Size=UDim2.new(1,-16,0,12),Position=UDim2.fromOffset(8,8+svH+8),BackgroundTransparency=0,BackgroundColor3=WHITE,Parent=popup})Corner(hueBar,3)
		New("UIGradient",{Color=Rainbow,Parent=hueBar})
		local hueMarker=New("Frame",{Size=UDim2.fromOffset(4,16),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),BackgroundTransparency=0,BackgroundColor3=WHITE,
		ZIndex=4,Parent=hueBar})
		Corner(hueMarker,2)Stroke(hueMarker,"Bg",1)local hueHit=Hit(hueBar)local nextY=8+svH+8+12+8 local alphaBar,alphaMarker,alphaHit if hasAlpha then
				alphaBar=New("Frame",{Size=UDim2.new(1,-16,0,12),Position=UDim2.fromOffset(8,nextY),BackgroundTransparency=0,BackgroundColor3=picker.Value,Parent=popup})Corner(alphaBar,3)
				New("UIGradient",{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,1)}),Parent=alphaBar})
				alphaMarker=New("Frame",{Size=UDim2.fromOffset(4,16),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),BackgroundTransparency=0,BackgroundColor3=WHITE,
				ZIndex=4,Parent=alphaBar})
				Corner(alphaMarker,2)Stroke(alphaMarker,"Bg",1)alphaHit=Hit(alphaBar)nextY=nextY+20
		end
		local hexBox=New("TextBox",{Text="",PlaceholderText="HEX",TextSize=12,Size=UDim2.new(1,-(16+(info.Rainbow and 74 or 0)),0,24),Position=UDim2.fromOffset(8,nextY),
		BackgroundTransparency=0,Theme={BackgroundColor3="Field"},Parent=popup})
		Corner(hexBox,4)Stroke(hexBox,"Stroke",1,0.3)
		local rbBtn=New("TextButton",{Text="Rainbow",TextSize=11,Size=UDim2.fromOffset(66,24),AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-8,0,nextY),
		BackgroundTransparency=0,Visible=info.Rainbow,Theme={BackgroundColor3="Field",TextColor3="SubText"},Parent=popup})
		Corner(rbBtn,4)local rbStroke=Stroke(rbBtn,"Stroke",1,0.3)local function Display()
				picker.Value=Color3.fromHSV(picker.Hue,picker.Sat,picker.Vib)swatch.BackgroundColor3=picker.Value sv.BackgroundColor3=Color3.fromHSV(picker.Hue,1,1)
				svMarker.Position=UDim2.fromScale(picker.Sat,1-picker.Vib)hueMarker.Position=UDim2.fromScale(picker.Hue,0.5)if hexBox~=UIS:GetFocusedTextBox()then hexBox.Text="#"..ToHex(picker.Value)end
				if alphaBar then alphaBar.BackgroundColor3=picker.Value alphaMarker.Position=UDim2.fromScale(picker.Transparency,0.5)end
				rbStroke.Color=picker.RainbowOn and Lib.Theme.Accent or Lib.Theme.Stroke
		end picker._Display=Display function picker:SetValue(color,transparency,silent)
				if typeof(color)~="Color3"then return end local h,s,v=color:ToHSV()if transparency~=nil and hasAlpha then self.Transparency=transparency end self.Hue,self.Sat,self.Vib=h,s,v Display()
				if silent then if idx then Lib.Flags[idx]=self.Value end else self:_Fire(self.Transparency)end
		end function picker:SetRainbow(s)
				self.RainbowOn=s and true or false Lib.Rainbows[self]=self.RainbowOn or nil Display()
		end DragArea(svHit,function (x,y)picker.Sat,picker.Vib=x,1-y Display()picker:_Fire(picker.Transparency)end)
		DragArea(hueHit,function (x)picker.Hue=x if picker.RainbowOn then picker:SetRainbow(false)end Display()picker:_Fire(picker.Transparency)end)
		if alphaHit then DragArea(alphaHit,function (x)picker.Transparency=x Display()picker:_Fire(picker.Transparency)end)end
		hexBox.FocusLost:Connect(function ()local c=FromHex(hexBox.Text)if c then picker:SetValue(c)else Display()end end)
		rbBtn.Activated:Connect(function ()picker:SetRainbow(not picker.RainbowOn)end)function picker:Close()
				if not panel.Open then return end panel:Set(false)swStroke.Color=Lib.Theme.Stroke
		end function picker:Open()
				if panel.Open then return end panel:Set(true,height)swStroke.Color=Lib.Theme.Accent
		end swatch.Activated:Connect(function ()if panel.Open then picker:Close()else picker:Open()end end)Display()return picker
end Lib._CreateColorPicker=STAGE.Lib__CreateColorPicker_1 local KeyModes={"Always","Toggle","Hold"}function Lib:_CreateKeyPicker(owner,idx,info)
		info=Merge({Default="None",Mode="Toggle",SyncToggleState=false,Callback=nil,ChangedCallback=nil},info)local holder=AddonHolder(owner)local picker=NewObject("KeyPicker",idx,info,owner.Row)
		picker.Key,picker.Mode=ResolveKey(info.Default),info.Mode picker.State=(picker.Mode=="Always")picker.Title=(owner.Info and owner.Info.Text)or owner.Text or idx or "Keybind"
		picker.Value={Key=KeyName(picker.Key),Mode=picker.Mode}if idx then Lib.Flags[idx]=picker.Value end
		local button=New("TextButton",{Text="",TextSize=11,AutomaticSize=X,Size=UDim2.fromOffset(0,H(18)),BackgroundTransparency=0,LayoutOrder=100,Theme={BackgroundColor3="Field",
		TextColor3="SubText"},Parent=holder})
		Corner(button,3)Pad(button,6,0,6,0)local binding,bindConn=false,nil local function Sync()
				picker.Value={Key=KeyName(picker.Key),Mode=picker.Mode}if idx then Lib.Flags[idx]=picker.Value end button.Text=binding and "..."or KeyName(picker.Key)
				button.TextColor3=binding and Lib.Theme.Accent or Lib.Theme.SubText
		end function picker:GetState()if self.Mode=="Always"then return true end return self.State end function picker:SetState(state,silent)
				self.State=state and true or false if info.SyncToggleState and owner.Type=="Toggle"then owner:SetValue(self.State)end
				if not silent then Safe(info.Callback,self.State)self.Changed:Fire(self.State)end
		end function picker:SetValue(data,silent)
				if type(data)=="table"then
						self.Key=ResolveKey(data.Key or data[1])self.Mode=data.Mode or data[2]or self.Mode
				else
						self.Key=ResolveKey(data)
				end if self.Mode=="Always"then self.State=true elseif self.Mode=="Hold"then self.State=false end Sync()if not silent then Safe(info.ChangedCallback,self.Key)end
		end function picker:SetMode(mode)
				if not IndexOf(KeyModes,mode)then return end self.Mode=mode self.State=(mode=="Always")Sync()Safe(info.ChangedCallback,self.Key)
		end local pinnable=picker.Index~=nil local MENU_W=100 local menuH=(#KeyModes+(pinnable and 1 or 0))*H(26)+6
		local menu=Sink(New("Frame",{Visible=false,Size=UDim2.fromOffset(MENU_W,menuH),BackgroundTransparency=0,ZIndex=80,Theme={BackgroundColor3="Surface"},Parent=Lib.Overlay}))
		Corner(menu,6)Stroke(menu,"Stroke",1,0)List(menu,0)Pad(menu,3,3,3,3)New("UIScale",{Scale=Lib.Scale,Parent=menu})local mbtn={}for i,mode in ipairs(KeyModes)do
				local b=New("TextButton",{Text=mode,TextSize=12,Size=UDim2.new(1,0,0,H(26)),LayoutOrder=i,ZIndex=81,Theme={TextColor3="SubText"},Parent=menu})
				Press(b,function ()picker:SetMode(mode)Lib:ClosePopup()end)mbtn[mode]=b
		end local pinBtn if pinnable then
				pinBtn=New("TextButton",{Text="",TextSize=12,Size=UDim2.new(1,0,0,H(26)),LayoutOrder=#KeyModes+1,ZIndex=81,Theme={TextColor3="SubText"},Parent=menu})
				Press(pinBtn,function ()if Lib:IsPinned(picker.Index)then Lib:Unpin(picker.Index)else Lib:Pin(picker)end Lib:ClosePopup()end)
		end local function OpenMenu()
				for mode,b in pairs(mbtn)do b.TextColor3=(picker.Mode==mode)and Lib.Theme.Accent or Lib.Theme.SubText end if pinBtn then
						local pinned=Lib:IsPinned(picker.Index)pinBtn.Text=pinned and "Unpin"or "Pin to screen"pinBtn.TextColor3=pinned and Lib.Theme.Accent or Lib.Theme.SubText
				end local pos=PlaceBelow(button,MENU_W*Lib.Scale,menuH*Lib.Scale,4,true,WinBounds())menu.Position=UDim2.fromOffset(pos.X,pos.Y)menu.UIScale.Scale=Lib.Scale menu.Visible=true
				Lib:OpenPopup(menu,function ()menu.Visible=false end,button)
		end button.MouseButton2Click:Connect(OpenMenu)
		button.InputBegan:Connect(function (input)if input.UserInputType~=Enum.UserInputType.Touch then return end local held,c=true,nil c=UIS.InputEnded:Connect(function (i)if i==input then
		held=false c:Disconnect()end end)task.delay(0.45,function ()if held then held=false OpenMenu()end end)end)
		button.Activated:Connect(function ()if binding then binding=false if bindConn then bindConn:Disconnect()bindConn=nil end Sync()return end binding=true Sync()task.wait(0.1)bindConn=UIS.
		InputBegan:Connect(function (input)local key if input.UserInputType==Enum.UserInputType.Keyboard then key=input.KeyCode elseif input.UserInputType==Enum.UserInputType.MouseButton2 or input.
		UserInputType==Enum.UserInputType.MouseButton3 then key=input.UserInputType else return end if bindConn then bindConn:Disconnect()bindConn=nil end binding=false if key==Enum.KeyCode.Escape or
		key==Enum.KeyCode.Backspace then key=nil end picker.Key=key Sync()Safe(info.ChangedCallback,key)end)end)
		table.insert(Lib.Keybinds,picker)Sync()return picker
end local function KeyMatches(p,input)
		if not p.Key then return false end if typeof(p.Key)=="EnumItem"and p.Key.EnumType==Enum.UserInputType then return input.UserInputType==p.Key end return input.KeyCode==p.Key
end
Lib:Connect(UIS.InputBegan,function (input)if UIS:GetFocusedTextBox()then return end for _,kb in ipairs(Lib.Keybinds)do if KeyMatches(kb,input)then if kb.Mode=="Toggle"then kb:
SetState(not kb.State)elseif kb.Mode=="Hold"then kb:SetState(true)end end end end)
Lib:Connect(UIS.InputEnded,function (input)for _,kb in ipairs(Lib.Keybinds)do if kb.Mode=="Hold"and KeyMatches(kb,input)then kb:SetState(false)end end end)
function Elements:AddColorPicker(idx,info)info=info or {}return self:AddLabel(info.Text or idx or "Color"):AddColorPicker(idx,info)end
function Elements:AddKeyPicker(idx,info)info=info or {}return self:AddLabel(info.Text or idx or "Keybind"):AddKeyPicker(idx,info)end STAGE.Lib_CreateWatermark_1=function (self,cfg)
		cfg=Merge({Title=nil,Position=UDim2.new(0.5,0,0,8),ShowGame=true,ShowFPS=true,ShowPing=true},cfg)
		local frame=New("Frame",{Name="Watermark",AnchorPoint=Vector2.new(0.5,0),Position=cfg.Position,Size=UDim2.fromOffset(0,26),AutomaticSize=X,Theme={BackgroundColor3="Bg"},Parent=self.Gui})
		Corner(frame,5)Stroke(frame)Pad(frame,12,0,12,0)
		New("Frame",{Size=UDim2.fromOffset(2,12),AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,-7,0.5,0),Theme={BackgroundColor3="Accent"},Parent=frame})
		local label=New("TextLabel",{RichText=true,Text="",TextSize=12,AutomaticSize=X,Size=UDim2.fromOffset(0,26),Parent=frame})local gameName=""if cfg.ShowGame then
				task.spawn(function ()local ok,r=pcall(function ()return Market:GetProductInfo(game.PlaceId).Name end)gameName=ok and r or ""end)
		end local wm={Frame=frame,Enabled=true}local acc=0
		Lib:Connect(RunService.RenderStepped,function (dt)acc=acc+dt if acc<0.25 or not wm.Enabled then return end acc=0 local parts={"<b>"..(cfg.Title or Lib.Name).."</b>"}if cfg.ShowGame
		and gameName~=""then table.insert(parts,(gameName:gsub("[<>&]","")))end if cfg.ShowFPS then table.insert(parts,Lib.FPS.." fps")end if cfg.ShowPing then table.insert(parts,
		Lib:GetPing().." ms")end label.Text=table.concat(parts," <font color='#5C5F6B'>|</font> ")end)
		self:MakeDraggable(frame,frame)function wm:SetVisible(s)self.Enabled=s and true or false frame.Visible=self.Enabled end Lib.Watermark=wm return wm
end Lib.CreateWatermark=STAGE.Lib_CreateWatermark_1 STAGE.Lib_CreateKeybindList_1=function (self,cfg)
		cfg=Merge({Position=UDim2.new(0,10,0.64,0)},cfg)
		local frame=New("Frame",{Name="KeybindList",Position=cfg.Position,Size=UDim2.fromOffset(160,0),AutomaticSize=Y,Visible=false,Theme={BackgroundColor3="Bg"},Parent=self.Gui})
		Corner(frame,5)Stroke(frame)Pad(frame,10,6,10,8)List(frame,2)
		New("TextLabel",{Text="Keybinds",Font=Lib.FontBold,TextSize=12,Size=UDim2.new(1,0,0,16),TextXAlignment=LEFT,LayoutOrder=0,Parent=frame})local lines={}local kl={Frame=frame,Enabled=true}
		local acc=0
		Lib:Connect(RunService.RenderStepped,function (dt)acc=acc+dt if acc<0.12 then return end acc=0 local n=0 local on,off=ToHex(Lib.Theme.Accent),ToHex(Lib.Theme.Dim)for _,
		kb in ipairs(Lib.Keybinds)do if kb.Key and kb.Mode~="Always"then n=n+1 local l=lines[n]if not l then l=New("TextLabel",{RichText=true,Text="",TextSize=12,
		Size=UDim2.new(1,0,0,14),TextXAlignment=LEFT,LayoutOrder=n,Parent=frame})lines[n]=l end l.Visible=true local title=(tostring(kb.Title):gsub("[<>&]",
		""))local active=kb:GetState()l.Text="<font color='#"..(active and on or off).."'>["..KeyName(kb.Key).."]</font> <font color='#"..(active and ToHex(Lib.Theme.Text)or off).."'>"
		..title.."</font>"end end for i=n+1,#lines do lines[i].Visible=false end frame.Visible=kl.Enabled and n>0 and not (Lib.MainWindow and Lib.MainWindow.Fullscreen)end)
		self:MakeDraggable(frame,frame)function kl:SetVisible(s)self.Enabled=s and true or false if not self.Enabled then frame.Visible=false end end Lib.KeybindList=kl return kl
end Lib.CreateKeybindList=STAGE.Lib_CreateKeybindList_1 do
		local holder local activeToasts={} local MAX_TOASTS=4 local stackHovered=false local unhoverToken=0 local loopStarted=false
		local Kinds={info="Accent",success="Good",error="Bad",warn="Warn"}
		local KindIcons={info="info",success="circle-check",error="circle-x",warn="triangle-alert"}
		local CORNER_R=9 local PERIM_INSET=0
		local function GetHolder()
				if holder and holder.Parent then return holder end
				holder=New("Frame",{Name="Notifications",AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-14,1,-14),Size=UDim2.fromOffset(296,360),BackgroundTransparency=1,ClipsDescendants=false,Parent=Lib.Overlay})
				return holder
		end
		-- 4 zero-overlap rounded-corner clips partitioning the toast perimeter clockwise:
		-- Top (0..W-R, 0..R), Right (W-R..W, 0..H-R), Bottom (R..W, H-R..H), Left (0..R, R..H)
		local function SetPerimeter(t,rem)
				rem=Clamp(rem,0,1)
				local p=t.perim
				if not p then return end
				local W,H=t.curW or t.width,t.height
				local R=CORNER_R
				local tMax=math.max(1,W-R)
				local rMax=math.max(1,H-R)
				local bMax=math.max(1,W-R)
				local lMax=math.max(1,H-R)
				local total=tMax+rMax+bMax+lMax
				local left=rem*total
				-- Consume from Left (bottom-left going up), then Bottom (going right), then Right (going up), then Top (going left)
				local lLen=Clamp(left,0,lMax) left=left-lLen
				local bLen=Clamp(left,0,bMax) left=left-bLen
				local rLen=Clamp(left,0,rMax) left=left-rLen
				local tLen=Clamp(left,0,tMax)
				-- Top segment drains left -> right toward top-right corner (2px outer bleed so Border stroke is never clipped)
				local pad=2
				p.topClip.Visible=(tLen>0.5)
				if p.topClip.Visible then
						local tx=tMax-tLen
						local ox=(tx<=0.5) and -pad or tx
						local ex=(tx<=0.5) and pad or 0
						p.topClip.Position=UDim2.fromOffset(ox,-pad)
						p.topClip.Size=UDim2.fromOffset(tLen+ex,R+pad)
						p.topIn.Position=UDim2.fromOffset(-ox,pad)
						p.topIn.Size=UDim2.fromOffset(W,H)
				end
				-- Right segment drains top -> bottom toward bottom-right corner
				p.rightClip.Visible=(rLen>0.5)
				if p.rightClip.Visible then
						local ry=rMax-rLen
						local oy=(ry<=0.5) and -pad or ry
						local ey=(ry<=0.5) and pad or 0
						p.rightClip.Position=UDim2.fromOffset(W-R,oy)
						p.rightClip.Size=UDim2.fromOffset(R+pad,rLen+ey)
						p.rightIn.Position=UDim2.fromOffset(-(W-R),-oy)
						p.rightIn.Size=UDim2.fromOffset(W,H)
				end
				-- Bottom segment drains right -> left toward bottom-left corner
				p.botClip.Visible=(bLen>0.5)
				if p.botClip.Visible then
						local eb=(bLen>=bMax-0.5) and pad or 0
						p.botClip.Position=UDim2.fromOffset(R,H-R)
						p.botClip.Size=UDim2.fromOffset(bLen+eb,R+pad)
						p.botIn.Position=UDim2.fromOffset(-R,-(H-R))
						p.botIn.Size=UDim2.fromOffset(W,H)
				end
				-- Left segment drains bottom -> top toward top-left corner
				p.leftClip.Visible=(lLen>0.5)
				if p.leftClip.Visible then
						local el=(lLen>=lMax-0.5) and pad or 0
						p.leftClip.Position=UDim2.fromOffset(-pad,R)
						p.leftClip.Size=UDim2.fromOffset(R+pad,lLen+el)
						p.leftIn.Position=UDim2.fromOffset(pad,-R)
						p.leftIn.Size=UDim2.fromOffset(W,H)
				end
		end
		local function LayoutStack()
				if type(setthreadidentity)=="function"then pcall(setthreadidentity,8)end
				local nScale=Clamp(tonumber(Lib.NotifyScale)or 1,0.6,1.5)
				-- Always stack vertically (newest at bottom, older cleanly stacked above — no collapsed hover-only deck)
				local yAccum=0
				for i,t in ipairs(activeToasts) do
						if t.dismissed or not t.wrapper or not t.wrapper.Parent then continue end
						local targetW=t.width
						local targetY=-yAccum
						local targetZ=120-i
						yAccum=yAccum+math.floor(t.height*nScale)+8
						t.curW=targetW
						pcall(function ()
								if t.perimRoot then t.perimRoot.Visible=true end
								SetPerimeter(t,1-(t.elapsed/t.dur))
								t.wrapper.ZIndex=targetZ
								t.card.ZIndex=targetZ
						end)
						local centerOff=math.floor(targetW*nScale*0.5)
						Tween(t.wrapper,{Position=UDim2.new(1,-centerOff,1,targetY),Size=UDim2.fromOffset(targetW,t.height)},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
						Tween(t.scale,{Scale=nScale},0.20,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
						Tween(t.dimCover,{BackgroundTransparency=1},0.18,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
				end
		end
		Lib._LayoutToasts=LayoutStack
		local function EnsureLoop()
				if loopStarted then return end loopStarted=true
				Lib:Connect(RunService.Heartbeat,function (dt)
						if #activeToasts==0 then return end
						if stackHovered then return end
						local i=1
						while i<=#activeToasts do
								local t=activeToasts[i]
								if t.dismissed or not t.wrapper.Parent then
										table.remove(activeToasts,i)
								else
										t.elapsed=t.elapsed+dt
										local rem=1-(t.elapsed/t.dur)
										if rem<=0 then
												SetPerimeter(t,0)
												t.dismiss()
												i=i+1
										else
												SetPerimeter(t,rem)
												i=i+1
										end
								end
						end
				end)
		end
		local function SetHoverState(on)
				if type(setthreadidentity)=="function"then pcall(setthreadidentity,8)end
				if on then
						unhoverToken=unhoverToken+1
						stackHovered=true
				else
						unhoverToken=unhoverToken+1
						local tok=unhoverToken
						task.delay(0.10,function ()
								if tok~=unhoverToken then return end
								stackHovered=false
						end)
				end
		end
		local function MakeEdgeClip(parent,key,thick)
				local clip=New("Frame",{BackgroundTransparency=1,ClipsDescendants=true,ZIndex=6,Parent=parent})
				local inner=New("Frame",{BackgroundTransparency=1,ZIndex=6,Parent=clip})
				Corner(inner,CORNER_R)
				local st=New("UIStroke",{Thickness=thick,Transparency=0.08,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Parent=inner})
				Lib:Themed(st,"Color",key)
				return clip,inner
		end
		STAGE.Lib_Notify_1=function (self,a,b,c)
				local info=type(a)=="table"and a or {Text=a,Duration=b,Type=c}
				info=Merge({Title=nil,Text="",Duration=4,Type="info"},info)
				if self.NotifyEnabled==false and info.Type~="error"then return end
				local key=Kinds[info.Type]or "Accent"
				local icoName=KindIcons[info.Type]or "info"
				local hold=GetHolder()
				EnsureLoop()
				-- Compute compact hug width (min 196, max 300) with generous padding so text never clips at the right edge
				local maxCardW=300 local minCardW=196 local padLeft=38 local padRight=16
				local titleStr=info.Title and tostring(info.Title) or ""
				local bodyStr=tostring(info.Text or "")
				local maxTextW=maxCardW-padLeft-padRight
				local tSize=(titleStr~="")and TextService:GetTextSize(titleStr,12,Lib.FontBold,Vector2.new(maxTextW,40))or Vector2.zero
				local bSize=(bodyStr~="")and TextService:GetTextSize(bodyStr,11,Lib.Font,Vector2.new(maxTextW,140))or Vector2.zero
				local needW=math.max(tSize.X,bSize.X)+padLeft+padRight+14
				local cardW=Clamp(math.ceil(needW),minCardW,maxCardW)
				local textH=(titleStr~="" and (tSize.Y+2) or 0)+(bodyStr~="" and bSize.Y or 0)
				local cardH=math.max(textH+20,46)
				local wrapper=New("Frame",{Name="Toast",AnchorPoint=Vector2.new(0.5,1),Position=UDim2.new(1,-math.floor(cardW*0.5),1,0),Size=UDim2.fromOffset(cardW,cardH),BackgroundTransparency=1,Parent=hold})
				local sc=New("UIScale",{Scale=1,Parent=wrapper})
				local card=New("Frame",{Size=UDim2.fromScale(1,1),Position=UDim2.fromOffset(cardW+28,0),Active=true,ClipsDescendants=false,Theme={BackgroundColor3="Card"},Parent=wrapper})
				Corner(card,CORNER_R)Stroke(card,"Stroke",1,0.58)self:_Glass(card,0.95)
				New("Frame",{Name="TopHighlight",Size=UDim2.new(1,-18,0,1),Position=UDim2.fromOffset(9,0),BackgroundColor3=WHITE,BackgroundTransparency=0.92,BorderSizePixel=0,ZIndex=4,Parent=card})
				-- Animated colored countdown border running smoothly around the entire toast perimeter
				local perimRoot=New("Frame",{Name="PerimeterRing",Size=UDim2.new(1,-PERIM_INSET*2,1,-PERIM_INSET*2),Position=UDim2.fromOffset(PERIM_INSET,PERIM_INSET),BackgroundTransparency=1,ZIndex=6,Parent=card})
				local topClip,topIn=MakeEdgeClip(perimRoot,key,1.6)
				local rightClip,rightIn=MakeEdgeClip(perimRoot,key,1.6)
				local botClip,botIn=MakeEdgeClip(perimRoot,key,1.6)
				local leftClip,leftIn=MakeEdgeClip(perimRoot,key,1.6)
				-- Bare Lucide status icon (no colored box or border around the icon)
				Lib.Icon(icoName,16,key,{Name="ToastIcon",AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,13,0.5,0),ZIndex=4,Parent=card})
				-- Content (clean title + body, vertically centered)
				local content=New("Frame",{AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,padLeft,0.5,0),Size=UDim2.new(1,-(padLeft+padRight),0,0),AutomaticSize=Y,BackgroundTransparency=1,ZIndex=3,Parent=card})
				List(content,2)
				if titleStr~="" then
						New("TextLabel",{Text=titleStr,Font=Lib.FontBold,TextSize=12,Size=UDim2.new(1,0,0,14),TextXAlignment=LEFT,LayoutOrder=1,ZIndex=3,Parent=content})
				end
				if bodyStr~="" then
						local body=New("TextLabel",{Text=bodyStr,TextSize=11,Size=UDim2.new(1,0,0,14),TextXAlignment=LEFT,TextYAlignment=Enum.TextYAlignment.Top,Theme={TextColor3=titleStr~="" and "SubText"or "Text"},LayoutOrder=2,ZIndex=3,Parent=content})
						Wrap(body)
				end
				-- Subtle depth fade cover for stacked older toasts (keeps text razor sharp, unlike CanvasGroup)
				local dimCover=New("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ZIndex=8,Theme={BackgroundColor3="Bg"},Parent=card})
				Corner(dimCover,CORNER_R)
				local dur=math.max(0.25,tonumber(info.Duration)or 4)
				local tObj={wrapper=wrapper,card=card,scale=sc,dimCover=dimCover,perimRoot=perimRoot,perim={topClip=topClip,topIn=topIn,rightClip=rightClip,rightIn=rightIn,botClip=botClip,botIn=botIn,leftClip=leftClip,leftIn=leftIn},width=cardW,curW=cardW,height=cardH,dur=dur,elapsed=0,dismissed=false}
				local function Dismiss()
						if tObj.dismissed or not card.Parent then return end
						tObj.dismissed=true
						local idx=IndexOf(activeToasts,tObj)
						if idx then table.remove(activeToasts,idx) end
						LayoutStack()
						Tween(card,{Position=UDim2.fromOffset(cardW+32,0)},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.In)
						Tween(sc,{Scale=0.94},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.In)
						task.delay(math.max(AnimDur(0.24),0.02),function ()if wrapper.Parent then wrapper:Destroy()end end)
				end
				tObj.dismiss=Dismiss
				card.MouseEnter:Connect(function ()SetHoverState(true)end)
				card.MouseLeave:Connect(function ()SetHoverState(false)end)
				-- Swipe right to dismiss (Dusk-style toast gesture)
				card.InputBegan:Connect(function (input)
						if tObj.dismissed or not IsPress(input)then return end
						local isTouch=input.UserInputType==Enum.UserInputType.Touch
						local startX=(isTouch and input.Position.X)or UIS:GetMouseLocation().X
						local lastDX=0
						local mc,ec
						mc=UIS.InputChanged:Connect(function (i)
								if tObj.dismissed then return end
								if isTouch then if i~=input then return end elseif i.UserInputType~=Enum.UserInputType.MouseMovement then return end
								local curX=(isTouch and i.Position.X)or UIS:GetMouseLocation().X
								local dx=math.max(-10,curX-startX)
								lastDX=dx
								card.Position=UDim2.fromOffset(dx,0)
						end)
						ec=UIS.InputEnded:Connect(function (i)
								local fin=isTouch and (i==input)or (not isTouch and i.UserInputType==Enum.UserInputType.MouseButton1)
								if fin then
										if mc then mc:Disconnect()end if ec then ec:Disconnect()end
										if lastDX>=56 then Dismiss()else Tween(card,{Position=UDim2.new()},0.18,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)end
								end
						end)
				end)
				-- Push newest to front & cap visible stack at MAX_TOASTS
				table.insert(activeToasts,1,tObj)
				while #activeToasts>MAX_TOASTS do
						local oldest=activeToasts[#activeToasts]
						table.remove(activeToasts,#activeToasts)
						if oldest and oldest.dismiss then oldest.dismiss() end
				end
				SetPerimeter(tObj,1)
				LayoutStack()
				Tween(card,{Position=UDim2.new()},0.28,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
				return {Close=Dismiss}
		end Lib.Notify=STAGE.Lib_Notify_1 Lib.Toast=Lib.Notify
end function Lib:Dialog(cfg)
		cfg=Merge({Title="Confirm",Text="",Buttons={{Text="OK",Primary=true}}},cfg)
		local dim=New("TextButton",{Text="",AutoButtonColor=false,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BackgroundColor3=Color3.new(0,0,0),ZIndex=100,Parent=self.Overlay})
		local card=Sink(New("Frame",{Size=UDim2.fromOffset(316,0),AutomaticSize=Y,AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(0.5,0,0.5,12),ZIndex=101,
		Theme={BackgroundColor3="Bg"},Parent=dim}))
		Corner(card,10)Stroke(card,"Stroke",1,0.2)Pad(card,16,14,16,14)List(card,8)AddShadow(card,10,76,0.20,6)
		local baseScale=math.min(1,Lib.Overlay.AbsoluteSize.X/346)
		local cScale=New("UIScale",{Scale=baseScale*0.90,Parent=card})
		New("TextLabel",{Text=cfg.Title,Font=Lib.FontBold,TextSize=14,Size=UDim2.new(1,0,0,20),TextXAlignment=LEFT,LayoutOrder=1,ZIndex=102,Parent=card})
		local body=New("TextLabel",{Text=cfg.Text,TextSize=12,Size=UDim2.new(1,0,0,16),TextXAlignment=LEFT,TextYAlignment=Enum.TextYAlignment.Top,LayoutOrder=2,ZIndex=102,
		Theme={TextColor3="SubText"},Parent=card})
		Wrap(body,nil,nil,16)local extra=cfg.Extra and cfg.Extra(card)or nil local bar=New("Frame",{Size=UDim2.new(1,0,0,H(28)),BackgroundTransparency=1,LayoutOrder=4,ZIndex=102,Parent=card})
		List(bar,6,Enum.FillDirection.Horizontal,Enum.HorizontalAlignment.Right,Enum.VerticalAlignment.Center)
		local closed=false
		local d={}
		function d:Close()
			if closed or not dim.Parent then return end closed=true
			Tween(dim,{BackgroundTransparency=1},0.14,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			Tween(cScale,{Scale=baseScale*0.92},0.14,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			Tween(card,{Position=UDim2.new(0.5,0,0.5,10)},0.14,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			task.delay(math.max(AnimDur(0.15),0.02),function ()if dim.Parent then dim:Destroy()end end)
		end
		dim.Activated:Connect(function ()if cfg.BackdropClose~=false then d:Close()if cfg.OnCancel then Safe(cfg.OnCancel)end end end)
		for i,bt in ipairs(cfg.Buttons)do
				local theme=bt.Danger and {BackgroundColor3="Bad",TextColor3="OnAccent"}
					or (bt.Primary and {BackgroundColor3="Accent",TextColor3="OnAccent"}
					or {BackgroundColor3="Field",TextColor3="Text"})
				local b=New("TextButton",{Text=bt.Text,Font=(bt.Primary or bt.Danger)and Lib.FontBold or Lib.Font,TextSize=12,AutomaticSize=X,Size=UDim2.fromOffset(0,H(28)),BackgroundTransparency=0,LayoutOrder=i,ZIndex=103,Theme=theme,Parent=bar})
				Corner(b,6)Pad(b,14,0,14,0)b.Activated:Connect(function ()d:Close()Safe(bt.Callback,extra and extra.Text or nil)end)
		end
		Tween(dim,{BackgroundTransparency=0.50},0.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		Tween(cScale,{Scale=baseScale},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		Tween(card,{Position=UDim2.new(0.5,0,0.5,0)},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		return d
end function Lib:Confirm(cfg)
		cfg=Merge({Title="Confirm",Text="Are you sure?",Confirm="Confirm",Cancel="Cancel",Danger=false},cfg)
		return self:Dialog({
			Title=cfg.Title,
			Text=cfg.Text,
			OnCancel=cfg.OnCancel,
			Buttons={
				{Text=cfg.Cancel,Callback=cfg.OnCancel},
				{Text=cfg.Confirm,Primary=not cfg.Danger,Danger=cfg.Danger,Callback=cfg.OnConfirm},
			},
		})
end function Lib:Prompt(cfg,cb)
		cfg=Merge({Title="Input",Text="",Default="",Placeholder="",Confirm="OK",Cancel="Cancel"},cfg)
		return self:Dialog({Title=cfg.Title,Text=cfg.Text,Extra=function (card)local f=New("Frame",{Size=UDim2.new(1,0,0,H(28)),LayoutOrder=3,ZIndex=102,
		Theme={BackgroundColor3="Field"},Parent=card})Corner(f,5)Stroke(f,"Stroke",1,0.3)return New("TextBox",{Text=cfg.Default,PlaceholderText=cfg.Placeholder,
		PlaceholderColor3=Lib.Theme.Dim,TextSize=13,Size=UDim2.new(1,-20,1,0),Position=UDim2.fromOffset(10,0),TextXAlignment=LEFT,ZIndex=103,Parent=f})end,
		Buttons={{Text=cfg.Cancel},{Text=cfg.Confirm,Primary=true,Callback=function (t)Safe(cb,t or "")end}}})
end function Lib:ShowPremiumDialog(featureName,discordUrl)
		local invite=tostring(discordUrl or "https://discord.gg/zXsAMNdFsB")
		local name=tostring(featureName or "This feature")
		return self:Dialog({
			Title="Zenth Premium Required",
			Text=name.." is a Premium feature.\nUpgrade on Discord to remove ads and unlock full AFK queues & automation.",
			Buttons={
				{Text="Close"},
				{Text="Copy Discord",Primary=true,Callback=function ()
					local ok=false
					if type(setclipboard)=="function" then ok=pcall(setclipboard,invite) elseif type(toclipboard)=="function" then ok=pcall(toclipboard,invite) end
					if self.Notify then
						self:Notify({Title=ok and "Discord Copied" or "Discord Invite",Text=ok and "Invite copied! Join to get a Premium key." or invite,Type=ok and "success" or "info",Duration=4})
					end
				end},
			},
		})
-- SECTION 5 - ESP PREVIEW
end local ESP={}ESP.__index=ESP
local R15={{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},{"UpperTorso","RightUpperArm"},
{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},
{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},}
local R6={{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}local FeetNames={"LeftFoot","RightFoot","Left Leg","Right Leg"}
local function SetLine(line,pa,pb,color,thick)
		local d=pb-pa line.Visible=true line.BackgroundColor3=color line.Size=UDim2.fromOffset(math.max(d.Magnitude,1),thick or 1)line.Position=UDim2.fromOffset((pa.X+pb.X)/2,(pa.Y+pb.Y)/2)
		line.Rotation=math.deg(math.atan2(d.Y,d.X))
end local function Pill(parent,size,z,color)
		local l=New("TextLabel",{Text="",TextSize=size,Font=Lib.FontBold,AutomaticSize=X,Size=UDim2.fromOffset(0,size+5),BackgroundTransparency=0.38,
		BackgroundColor3=Color3.fromRGB(8,8,12),TextColor3=color or WHITE,ZIndex=z,Parent=parent})
		Corner(l,4)Pad(l,5,0,5,0)return l
end
local StateNames={[Enum.HumanoidStateType.Jumping]="Jumping",[Enum.HumanoidStateType.Freefall]="Falling",[Enum.HumanoidStateType.Climbing]="Climbing",
[Enum.HumanoidStateType.Swimming]="Swimming",[Enum.HumanoidStateType.Dead]="Dead",[Enum.HumanoidStateType.Seated]="Seated"}
local function InBody(self,p)
		return p.X==p.X and p.Y==p.Y and p.X>-10 and p.X<self.BW+10 and p.Y>-10 and p.Y<self.BH+10
end
local ESPOptionNames={Box=true,BoxStyle=true,BoxColor=true,BoxFill=true,FillColor=true,FillTransparency=true,Name=true,NameColor=true,Health=true,Distance=true,Tool=true,
Skeleton=true,SkeletonColor=true,Flags=true,Chams=true,ChamsColor=true,Tracer=true,TracerColor=true,HeadDot=true,HeadDotColor=true,Rotate=true,RotateSpeed=true}
local ServiceAliases={workspace="Workspace",players="Players",lighting="Lighting",replicatedstorage="ReplicatedStorage",serverstorage="ServerStorage",teams="Teams",startergui="StarterGui",
coregui="CoreGui"}
local function ResolvePath(path)
		if typeof(path)=="Instance"then return path end if type(path)~="string"then return nil end local s=Trim(path)if s==""then return nil end local lower=s:lower()
		if lower=="localplayer"or lower=="local player"or lower=="me"or lower=="mycharacter"or lower=="my character"then return LocalPlayer end local segs
		if s:find("/",1,true)then segs=s:split("/")elseif s:find("\\",1,true)then segs=s:split("\\")else segs=s:split(".")end if segs[1]and segs[1]:lower()=="game"then table.remove(segs,1)end
		if #segs==0 then return nil end local cur for i,seg in ipairs(segs)do
				seg=Trim(seg):gsub("^%[",""):gsub("%]$","")if seg==""then return nil end if i==1 then
						if seg:lower()=="localplayer"then
								cur=LocalPlayer
						else
								local ok,svc=pcall(function ()return game:GetService(ServiceAliases[seg:lower()]or seg)end)if ok and svc then cur=svc else cur=game:FindFirstChild(seg)end
						end
				elseif cur==LocalPlayer then
						local segl=seg:lower()if segl=="character"then cur=cur.Character elseif segl=="backpack"then cur=cur.Backpack else cur=cur:FindFirstChild(seg)end
				elseif cur and cur:IsA("Player")and seg:lower()=="character"then
						cur=cur.Character
				else
						cur=cur and cur:FindFirstChild(seg)or nil
				end if not cur then return nil end
		end return cur
end
Lib.ResolvePath = ResolvePath -- ESP Preview & Chat removed in library_slim.lua
local function Short(s, n)
	s = tostring(s)
	if #s <= n then return s end
	return s:sub(1, n - 3) .. "..."
end
local function Copy(text,label)
	if type(setclipboard)=="function" then
		setclipboard(text) Lib:Notify({Title="Copied",Text=label,Type="success",Duration=2.5})
	else
		Lib:Notify({Text="Your executor has no clipboard function.",Type="warn"})
	end
end
function Lib:CreateESPPreview() return nil end
function Lib:SetPreviewData() return nil end
function Lib:SetPreviewTarget() return nil end
function Lib:HookESP() end
function Lib:UnhookESP() end
function Lib:CreateChat() return nil end
function Lib:LoadBlocks() end
function Lib:SaveBlocks() end
function Lib:IsBlocked() return false end
function Lib:Block() end
function Lib:Unblock() end
function Lib:_AfterBlockChange() end
function Lib:JoinServer() end
function Lib:ShareConfigToChat() end
local Reserve={Toggle=52,Button=64,Segmented=128,Dropdown=128,Slider=90} function Window:_BuildSearch(field,clear)
		local win,box=self,self.SearchBox local results=Sink(New("Frame",{Visible=false,BackgroundTransparency=0,ZIndex=90,Theme={BackgroundColor3="Surface"},Parent=Lib.Overlay}))
		Corner(results,6)Stroke(results)
		local rlist=New("ScrollingFrame",{Size=UDim2.new(1,-8,1,-8),Position=UDim2.fromOffset(4,4),ZIndex=91,ScrollBarThickness=2,AutomaticCanvasSize=Y,Parent=results})List(rlist,2)
		local first,live,total,pressAt=nil,{},8,0 local function Drop()for _,c in ipairs(live)do pcall(function ()c:Disconnect()end)end live={}end
		local function Hide()results.Visible=false rlist.ScrollingEnabled=true Drop()end local function Place()
				local w=Clamp(math.max(field.AbsoluteSize.X,290),220,Lib.Overlay.AbsoluteSize.X-8)local bounds if UIS.OnScreenKeyboardVisible then
						local kp=UIS.OnScreenKeyboardPosition if kp.Y>0 then
								local o,vp=OverlayOrigin(),Lib.Overlay.AbsoluteSize bounds={4,4,vp.X-4,math.max(140,kp.Y-o.Y-6)}
						end
				end local pos,hh=PlaceBelow(field,w,math.min(total,340),4,true,bounds)results.Size=UDim2.fromOffset(w,hh)results.Position=UDim2.fromOffset(pos.X,pos.Y)
		end local function Pick(gb,e)
				Hide()if Lib.Popup and Lib.Popup.Frame==results then Lib.Popup=nil end box.Text=""pcall(function ()box:ReleaseFocus()end)task.defer(function ()pcall(function ()win:Goto(gb,e.row)end)end)
		end local function Build(n,tab,sub,gb,e)
				local o=e.obj local kind,info=o.Type,o.Info or {}
				local can=not info.Disabled and (kind=="Toggle"or kind=="Slider"or kind=="Button"or kind=="Segmented"or (kind=="Dropdown"and not info.Multi))
				local hgt=(can and kind=="Slider")and 58 or 38 local reserve=can and Reserve[kind]or 12
				local b=New("TextButton",{Text="",Size=UDim2.new(1,0,0,hgt),LayoutOrder=n,ZIndex=92,Theme={BackgroundColor3="Field"},Parent=rlist})Corner(b,4)
				New("TextLabel",{Text=e.name,TextSize=13,Size=UDim2.new(1,-(8+reserve),0,16),Position=UDim2.fromOffset(8,3),TextXAlignment=LEFT,ZIndex=93,TextTruncate=Enum.TextTruncate.AtEnd,Parent=b})
				New("TextLabel",{Text=tab.Name.." › "..sub.Name.." › "..gb.Name,TextSize=10,Size=UDim2.new(1,-(8+reserve),0,12),Position=UDim2.fromOffset(8,20),
				TextXAlignment=LEFT,ZIndex=93,TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="Dim"},Parent=b})
				b.MouseEnter:Connect(function ()Tween(b,{BackgroundColor3=Lib.Theme.FieldHover},0.06)end)b.MouseLeave:Connect(function ()Tween(b,{BackgroundColor3=Lib.Theme.Field},0.08)end)
				local fired=false b.InputBegan:Connect(function (i)if IsPress(i)then pressAt=os.clock()end end)b.Activated:Connect(function ()if fired then return end fired=true Pick(gb,e)end)
				if not can then return hgt end if kind=="Toggle"then
						local tw,th=30,16 local kn=th-6 local sw=New("TextButton",{Text="",Size=UDim2.fromOffset(tw+12,26),AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-4,0.5,0),ZIndex=93,Parent=b})
						local tr=New("Frame",{Size=UDim2.fromOffset(tw,th),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=94,BackgroundColor3=Lib.Theme.Stroke,Parent=sw})
						Corner(tr,th/2)local kb=New("Frame",{Size=UDim2.fromOffset(kn,kn),AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,3,0.5,0),ZIndex=95,BackgroundColor3=Lib.Theme.Dim,Parent=tr})
						Corner(kb,kn/2)local function Paint(anim)
								local on=o.Value==true local tc=on and Lib.Theme.Accent or Lib.Theme.Stroke local kp=UDim2.new(0,on and (tw-kn-3)or 3,0.5,0)local kc=on and Lib.KnobOn()or Lib.Theme.Dim if anim then
										Tween(tr,{BackgroundColor3=tc},0.14)Tween(kb,{Position=kp,BackgroundColor3=kc},0.18,Enum.EasingStyle.Quint)
								else
										tr.BackgroundColor3,kb.Position,kb.BackgroundColor3=tc,kp,kc
								end
						end Paint(false)table.insert(live,o.Changed:Connect(function ()Paint(true)end))sw.InputBegan:Connect(function (i)if IsPress(i)then pressAt=os.clock()end end)
						sw.Activated:Connect(function ()o:SetValue(not o.Value)end)
				elseif kind=="Slider"then
						local vl=New("TextLabel",{Text="",TextSize=12,Size=UDim2.fromOffset(78,16),AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-8,0,3),TextXAlignment=RIGHT,ZIndex=93,Parent=b})
						local tr=New("Frame",{Size=UDim2.new(1,-16,0,4),Position=UDim2.new(0,8,1,-14),ZIndex=93,BackgroundColor3=Lib.Theme.Stroke,Parent=b})Corner(tr,2)
						local fl=New("Frame",{Size=UDim2.fromScale(0,1),ZIndex=94,Theme={BackgroundColor3="Accent"},Parent=tr})Corner(fl,2)
						local kn=New("Frame",{Size=UDim2.fromOffset(6,14),AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0,0.5),ZIndex=95,BackgroundColor3=WHITE,Parent=tr})Corner(kn,2)
						local function Paint(anim)
								local r=Clamp(Map(o.Value,o.Min,o.Max,0,1),0,1)local rnd=o.Rounding or 0 vl.Text=(rnd>0 and string.format("%."..rnd.."f",o.Value)or tostring(math.floor(o.Value+0.5)))..(o.Suffix or "")if anim then
										Tween(fl,{Size=UDim2.fromScale(r,1)},0.1)Tween(kn,{Position=UDim2.fromScale(r,0.5)},0.1)
								else
										fl.Size,kn.Position=UDim2.fromScale(r,1),UDim2.fromScale(r,0.5)
								end
						end Paint(false)table.insert(live,o.Changed:Connect(function ()Paint(true)end))
						local hit=New("TextButton",{Text="",Size=UDim2.new(1,-8,0,24),Position=UDim2.fromOffset(4,32),ZIndex=96,Parent=b})
						hit.InputBegan:Connect(function (input)if not IsPress(input)then return end pressAt=os.clock()local isTouch=input.UserInputType==Enum.UserInputType.Touch rlist.ScrollingEnabled=
						false local function From(pos)o:SetValue(Lerp(o.Min,o.Max,Clamp((pos.X-tr.AbsolutePosition.X)/math.max(tr.AbsoluteSize.X,1),0,1)))end From(Pointer(input))
						local mc,ec mc=UIS.InputChanged:Connect(function (i)pressAt=os.clock()if isTouch then if i==input then From(Pointer(i))end elseif i.UserInputType==Enum.UserInputType.
						MouseMovement then From(Pointer(i))end end)ec=UIS.InputEnded:Connect(function (i)local fin=isTouch and (i==input)or (not isTouch and i.UserInputType==Enum.UserInputType.
						MouseButton1)if fin then rlist.ScrollingEnabled=true mc:Disconnect()ec:Disconnect()end end)end)
				elseif kind=="Button"then
						local armed=false
						local rb=New("TextButton",{Text="Run",TextSize=12,Size=UDim2.fromOffset(52,22),AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-6,0.5,0),
						BackgroundTransparency=0,ZIndex=93,Theme={BackgroundColor3="Accent",TextColor3="OnAccent"},Parent=b})
						Corner(rb,4)rb.InputBegan:Connect(function (i)if IsPress(i)then pressAt=os.clock()end end)
						rb.Activated:Connect(function ()if info.DoubleClick and not armed then armed=true rb.Text="Sure?"task.delay(2,function ()if armed and rb.Parent then armed=false rb.Text="Run"end
						end)return end armed=false o:Click()rb.Text="Done"task.delay(0.9,function ()if rb.Parent then rb.Text="Run"end end)end)
				else
						local holder=New("Frame",{Size=UDim2.fromOffset(118,24),AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-6,0.5,0),BackgroundTransparency=1,ZIndex=93,Parent=b})
						local val=New("TextLabel",{Text="",TextSize=12,Size=UDim2.new(1,-44,1,0),Position=UDim2.fromOffset(22,0),ZIndex=94,TextTruncate=Enum.TextTruncate.AtEnd,Parent=holder})
						local function Paint()val.Text=o.Value~=nil and tostring(o.Value)or "-"end Paint()table.insert(live,o.Changed:Connect(Paint))local function Step(d)
								local list=o.Values or {}if #list==0 then return end local i=IndexOf(list,o.Value)or (d>0 and 0 or 1)o:SetValue(list[(i-1+d)%#list+1])
						end for _,def in ipairs({{"<",0,-1},{">",1,1}})do
								local sb=New("TextButton",{Text=def[1],TextSize=13,Size=UDim2.fromOffset(20,22),AnchorPoint=Vector2.new(def[2],0.5),Position=UDim2.new(def[2],0,0.5,0),
								BackgroundTransparency=0,ZIndex=94,Theme={BackgroundColor3="FieldHover",TextColor3="SubText"},Parent=holder})
								Corner(sb,4)sb.InputBegan:Connect(function (i)if IsPress(i)then pressAt=os.clock()end end)sb.Activated:Connect(function ()Step(def[3])end)
						end
				end return hgt
		end local function Rebuild()
				Drop()for _,c in ipairs(rlist:GetChildren())do if not c:IsA("UIListLayout")then c:Destroy()end end first=nil local q=box.Text:lower()clear.Visible=q~=""if q==""then Hide()return end
				local n=0 total=8 for _,tab in ipairs(win.Tabs)do for _,sub in ipairs(tab.Subs)do for _,gb in ipairs(sub.Groupboxes)do
						if type(gb.Entries)=="table" then
								local gbName=tostring(gb.Name or ""):lower()
								for _,e in ipairs(gb.Entries)do
										if n<12 and not e.static and (e.text:find(q,1,true)or gbName:find(q,1,true))then
												n=n+1 if not first then first={gb,e}end local hgt=Build(n,tab,sub,gb,e)if n<=7 then total=total+hgt+2 end
										end
								end
						end
				end end end if n==0 then
						New("TextLabel",{Text="No matches",TextSize=12,Size=UDim2.new(1,0,0,30),ZIndex=92,Theme={TextColor3="Dim"},Parent=rlist})total=46
				end Place()if not results.Visible then
						results.Visible=true Lib:OpenPopup(results,Hide,field,true)
				end
		end box:GetPropertyChangedSignal("Text"):Connect(Rebuild)box.FocusLost:Connect(function (enter)if enter and first then Pick(first[1],first[2])end end)local function Refit()
				task.delay(0.3,function ()if results.Visible and os.clock()-pressAt>0.8 then Place()end end)
		end Lib:Connect(UIS:GetPropertyChangedSignal("OnScreenKeyboardVisible"),Refit)Lib:Connect(UIS:GetPropertyChangedSignal("OnScreenKeyboardSize"),Refit)
end
local _ActiveSmoothDrags=Lib._ActiveSmoothDrags or {}
Lib._ActiveSmoothDrags=_ActiveSmoothDrags
Lib.SmoothDrag=false
function Lib:MakeDraggable(handle, target, opts)
	opts = opts or {}
	local function StopDrag(t)
		local st = _ActiveSmoothDrags[t]
		if st then
			if st.conn then pcall(function() st.conn:Disconnect() end) end
			if st.mc then pcall(function() st.mc:Disconnect() end) end
			if st.ec then pcall(function() st.ec:Disconnect() end) end
			_ActiveSmoothDrags[t] = nil
		end
	end
	local cBegan = handle.InputBegan:Connect(function(input)
		if not IsPress(input) then return end
		if opts.Check and not opts.Check() then return end
		StopDrag(target)
		local isTouch = input.UserInputType == Enum.UserInputType.Touch
		local function Raw(i)
			if isTouch then return Vector2.new(i.Position.X, i.Position.Y) end
			return UIS:GetMouseLocation()
		end
		local function GetScale()
			local sg = target:FindFirstAncestorOfClass("ScreenGui")
			local cur = target.Parent
			while cur and cur ~= sg do
				local us = cur:FindFirstChildOfClass("UIScale")
				if us and us.Scale > 0 then return us.Scale end
				cur = cur.Parent
			end
			return 1
		end
		local start, startPos, abs0 = Raw(input), target.Position, target.AbsolutePosition
		local hBot = (handle.AbsolutePosition.Y - abs0.Y) + handle.AbsoluteSize.Y
		local threshold = isTouch and 6 or 3
		local st = { moved = false, dragging = true, goal = startPos, conn = nil, mc = nil, ec = nil }
		_ActiveSmoothDrags[target] = st
		local sc = GetScale()
		if sc <= 0 then sc = 1 end
		local function EnsureLoop()
			if _ActiveSmoothDrags[target] ~= st or st.conn then return end
			st.lastT = os.clock()
			st.conn = RunService.RenderStepped:Connect(function()
				if Lib.Unloaded or _ActiveSmoothDrags[target] ~= st or not target or not target.Parent then
					if _ActiveSmoothDrags[target] == st then StopDrag(target) end
					return
				end
				local now = os.clock()
				local dt = math.clamp(now - (st.lastT or now), 0, 0.5)
				st.lastT = now
				local cur = target.Position
				local g = st.goal
				local dx, dy = g.X.Offset - cur.X.Offset, g.Y.Offset - cur.Y.Offset
				if math.abs(dx) <= 0.15 and math.abs(dy) <= 0.15 then
					target.Position = g
					if not st.dragging then
						if st.conn then pcall(function() st.conn:Disconnect() end) st.conn = nil end
						if not st.mc and not st.ec then _ActiveSmoothDrags[target] = nil end
					end
					return
				end
				local k = st.dragging and 30 or 20
				local a = 1 - math.exp(-k * dt)
				target.Position = UDim2.new(g.X.Scale, cur.X.Offset + dx * a, g.Y.Scale, cur.Y.Offset + dy * a)
			end)
		end
		local lastRaw,lastSampleT=start,os.clock()
		local vx,vy=0,0
		st.mc = UIS.InputChanged:Connect(function(i)
			if _ActiveSmoothDrags[target] ~= st or not st.dragging then return end
			if isTouch then
				if i ~= input then return end
			elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
				return
			end
			local curRaw = Raw(i)
			local now = os.clock()
			local dt = now - lastSampleT
			if dt > 0.002 then
				local ivx = (curRaw.X - lastRaw.X) / dt
				local ivy = (curRaw.Y - lastRaw.Y) / dt
				vx = vx * 0.45 + ivx * 0.55
				vy = vy * 0.45 + ivy * 0.55
				lastRaw, lastSampleT = curRaw, now
			end
			local d = curRaw - start
			if not st.moved then
				if d.Magnitude < threshold then return end
				st.moved = true
				if opts.OnMove then Safe(opts.OnMove) end
			end
			local vp, sz = GetViewport(), target.AbsoluteSize
			local nx = Clamp(abs0.X + d.X, 40 - sz.X, vp.X - 40)
			local ny = Clamp(abs0.Y + d.Y, 12 - hBot, vp.Y - 24)
			local goal = UDim2.new(startPos.X.Scale, startPos.X.Offset + (nx - abs0.X) / sc, startPos.Y.Scale, startPos.Y.Offset + (ny - abs0.Y) / sc)
			st.goal = goal
			if Lib.SmoothDrag then
				EnsureLoop()
			else
				-- Instant 1:1 hardware-direct drag (zero trailing lerp lag)
				target.Position = goal
			end
		end)
		st.ec = UIS.InputEnded:Connect(function(i)
			if _ActiveSmoothDrags[target] ~= st then return end
			local fin = isTouch and (i == input) or (not isTouch and i.UserInputType == Enum.UserInputType.MouseButton1)
			if fin then
				st.dragging = false
				if st.mc then st.mc:Disconnect() st.mc = nil end
				if st.ec then st.ec:Disconnect() st.ec = nil end
				if st.moved then
					local speed = math.sqrt(vx * vx + vy * vy)
					local stale = (os.clock() - lastSampleT) > 0.08
					if opts.Momentum and not stale and speed > 220 and AnimDur(0.1) > 0 then
						if st.conn then pcall(function() st.conn:Disconnect() end) st.conn = nil end
						local lastT = os.clock()
						local bvx = math.clamp(vx, -1800, 1800) / sc
						local bvy = math.clamp(vy, -1800, 1800) / sc
						st.conn = RunService.RenderStepped:Connect(function()
							if Lib.Unloaded or _ActiveSmoothDrags[target] ~= st or not target or not target.Parent then
								if _ActiveSmoothDrags[target] == st then StopDrag(target) end
								return
							end
							local now = os.clock()
							local dt = math.clamp(now - lastT, 0, 0.05)
							lastT = now
							local decay = math.exp(-7.5 * dt)
							bvx *= decay
							bvy *= decay
							local vp, sz = GetViewport(), target.AbsoluteSize
							local curAbs = target.AbsolutePosition
							local p = target.Position
							local nx = p.X.Offset + bvx * dt
							local ny = p.Y.Offset + bvy * dt
							local nextAbsX = curAbs.X + bvx * dt * sc
							local nextAbsY = curAbs.Y + bvy * dt * sc
							local minX, maxX = 40 - sz.X, vp.X - 40
							local minY, maxY = 12 - hBot, vp.Y - 24
							if nextAbsX < minX then
								nx = p.X.Offset + (minX - curAbs.X) / sc
								bvx = -bvx * 0.35
							elseif nextAbsX > maxX then
								nx = p.X.Offset + (maxX - curAbs.X) / sc
								bvx = -bvx * 0.35
							end
							if nextAbsY < minY then
								ny = p.Y.Offset + (minY - curAbs.Y) / sc
								bvy = -bvy * 0.35
							elseif nextAbsY > maxY then
								ny = p.Y.Offset + (maxY - curAbs.Y) / sc
								bvy = -bvy * 0.35
							end
							target.Position = UDim2.new(p.X.Scale, nx, p.Y.Scale, ny)
							if math.abs(bvx) < 18 and math.abs(bvy) < 18 then
								StopDrag(target)
								if opts.OnEnd then Safe(opts.OnEnd) end
							end
						end)
					elseif Lib.SmoothDrag then
						if opts.OnEnd then
							-- Hand control cleanly to OnEnd (SnapToEdge / TryAutoDock) so SmoothDrag never fights the snap tween
							StopDrag(target)
							Safe(opts.OnEnd)
						else
							EnsureLoop()
						end
					else
						target.Position = st.goal
						StopDrag(target)
						if opts.OnEnd then Safe(opts.OnEnd) end
					end
				else
					StopDrag(target)
					if opts.OnTap then Safe(opts.OnTap) end
				end
			end
		end)
	end)
	table.insert(self.Connections, cBegan)
	return cBegan
end
function Lib:_UiLayoutPath()
	local folder=tostring(self.ConfigFolder or self.Name or "Aether")
	return folder.."/ui_layout.json"
end
function Lib:_GetUiLayout()
	if self._uiLayout then return self._uiLayout end
	self._uiLayout={modals={}}
	if isfile and readfile then
		local path=self:_UiLayoutPath()
		local okE,ex=pcall(isfile,path)
		if okE and ex then
			local okR,raw=pcall(readfile,path)
			if okR and type(raw)=="string" then
				local okJ,data=pcall(HttpService.JSONDecode,HttpService,raw)
				if okJ and type(data)=="table" then
					if type(data.modals)~="table" then data.modals={}end
					self._uiLayout=data
				end
			end
		end
	end
	return self._uiLayout
end
function Lib:_SaveUiLayout()
	if not (writefile and HttpService) then return end
	self._uiSaveGen=(self._uiSaveGen or 0)+1
	local gen=self._uiSaveGen
	task.delay(0.25,function ()
		if self._uiSaveGen~=gen or not self._uiLayout then return end
		local okJ,enc=pcall(HttpService.JSONEncode,HttpService,self._uiLayout)
		if not okJ or type(enc)~="string" then return end
		if isfolder and makefolder then
			local folder=tostring(self.ConfigFolder or self.Name or "Aether")
			local okF,ex=pcall(isfolder,folder)
			if okF and not ex then pcall(makefolder,folder)end
		end
		pcall(function ()if makefolder and isfolder then local cur="" for seg in tostring(self.ConfigFolder or self.Name or "Aether"):gmatch("[^/\\]+")do cur=(cur=="")and seg or (cur.."/"..seg) if not isfolder(cur)then makefolder(cur)end end end end)
		pcall(writefile,self:_UiLayoutPath(),enc)
	end)
end
function Lib:CreateModal(cfg)
	cfg = Merge({Name="AetherModal",Title="Modal",Size=UDim2.fromOffset(260,160),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),DisplayOrder=940,HeaderHeight=30,Pinnable=false,Resettable=false,Resizable=true,MinSize=nil,CornerRadius=8,TitleSize=11},cfg)
	local parent=(self.Gui and self.Gui.Parent)or (gethui and gethui())or game:GetService("CoreGui")
	local gui=New("ScreenGui",{Name=cfg.Name,ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,DisplayOrder=cfg.DisplayOrder,Enabled=false,Parent=parent})
	local root=Sink(New("Frame",{Size=cfg.Size,Position=cfg.Position,AnchorPoint=cfg.AnchorPoint,BackgroundTransparency=0,Theme={BackgroundColor3="Bg"},Parent=gui}))
	Corner(root,cfg.CornerRadius)local stroke=Stroke(root,"Stroke",1,0)self:_Glass(root,1)AddShadow(root,cfg.CornerRadius)
	local hh=cfg.HeaderHeight
	local head=New("Frame",{Name="Header",Size=UDim2.new(1,0,0,hh),Active=true,Theme={BackgroundColor3="Surface"},Parent=root})
	Corner(head,cfg.CornerRadius)
	local hFix=New("Frame",{Size=UDim2.new(1,0,0,cfg.CornerRadius),Position=UDim2.new(0,0,1,-cfg.CornerRadius),Theme={BackgroundColor3="Surface"},Parent=head})
	local hDiv=New("Frame",{Name="HeaderDivider",Size=UDim2.new(1,0,0,1),Position=UDim2.new(0,0,1,-1),BackgroundTransparency=0.45,ZIndex=2,Theme={BackgroundColor3="Stroke"},Parent=head})
	local btnSz=math.max(20,hh-8)local rightPad=6
	local modal={Gui=gui,Root=root,Header=head,Stroke=stroke,HeaderDivider=hDiv,Pinned=false,DefaultPos=cfg.Position,DefaultAnchor=cfg.AnchorPoint}
	local closeBtn=New("TextButton",{Name="CloseBtn",Size=UDim2.fromOffset(btnSz,btnSz),AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-rightPad,0.5,0),Text="×",Font=Lib.FontBold,TextSize=math.max(13,btnSz-8),BackgroundTransparency=0,ZIndex=2,Theme={BackgroundColor3="Field",TextColor3="SubText"},Parent=head})
	Corner(closeBtn,5)
	closeBtn.MouseEnter:Connect(function ()closeBtn.BackgroundColor3=Lib.Theme.FieldHover closeBtn.TextColor3=Lib.Theme.Bad end)
	closeBtn.MouseLeave:Connect(function ()closeBtn.BackgroundColor3=Lib.Theme.Field closeBtn.TextColor3=Lib.Theme.SubText end)
	closeBtn.Activated:Connect(function ()if cfg.OnClose then Safe(cfg.OnClose,modal)else gui.Enabled=false end end)
	modal.CloseBtn=closeBtn rightPad=rightPad+btnSz+4
	local pinBtn,pinIcon
	if cfg.Pinnable then
		pinBtn=New("TextButton",{Name="PinBtn",Size=UDim2.fromOffset(btnSz,btnSz),AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-rightPad,0.5,0),Text="",BackgroundTransparency=0,ZIndex=2,Theme={BackgroundColor3="Field"},Parent=head})
		Corner(pinBtn,5)
		pinIcon=Lib.Icon("pin",math.max(11,btnSz-10),"SubText",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=3,Parent=pinBtn},"P")
		modal.PinBtn=pinBtn rightPad=rightPad+btnSz+4
		Lib:AddTooltip(pinBtn,"Pin (stay visible when hub is hidden)")
	end
	local resetBtn
	if cfg.Resettable then
		resetBtn=New("TextButton",{Name="ResetBtn",Size=UDim2.fromOffset(btnSz,btnSz),AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-rightPad,0.5,0),Text="",BackgroundTransparency=0,ZIndex=2,Theme={BackgroundColor3="Field"},Parent=head})
		Corner(resetBtn,5)
		Lib.Icon("rotate-ccw",math.max(11,btnSz-10),"SubText",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=3,Parent=resetBtn},"R")
		resetBtn.MouseEnter:Connect(function ()resetBtn.BackgroundColor3=Lib.Theme.FieldHover end)
		resetBtn.MouseLeave:Connect(function ()resetBtn.BackgroundColor3=Lib.Theme.Field end)
		resetBtn.Activated:Connect(function ()if cfg.OnReset then Safe(cfg.OnReset,modal)end end)
		modal.ResetBtn=resetBtn rightPad=rightPad+btnSz+4
		if cfg.ResetTooltip then Lib:AddTooltip(resetBtn,cfg.ResetTooltip)end
	end
	local headLeft=New("Frame",{Name="HeadLeft",Size=UDim2.new(1,-(rightPad+16),1,0),Position=UDim2.fromOffset(10,0),BackgroundTransparency=1,ClipsDescendants=true,ZIndex=2,Parent=head})
	New("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder,Parent=headLeft})
	local titleLbl=New("TextLabel",{LayoutOrder=1,BackgroundTransparency=1,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.new(0,0,1,0),Text=cfg.Title,Font=Lib.FontBold,TextSize=cfg.TitleSize,TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="Text"},Parent=headLeft})
	modal.TitleLabel=titleLbl
	local statusWrap=New("Frame",{Name="StatusWrap",LayoutOrder=2,BackgroundTransparency=1,Size=UDim2.fromOffset(0,hh),AutomaticSize=Enum.AutomaticSize.X,Visible=false,Parent=headLeft})
	New("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,5),SortOrder=Enum.SortOrder.LayoutOrder,Parent=statusWrap})
	local statusDot=New("Frame",{Name="Dot",LayoutOrder=1,Size=UDim2.fromOffset(7,7),BorderSizePixel=0,BackgroundColor3=Lib.Theme.Dim,Parent=statusWrap})
	Corner(statusDot,4)
	local statusLbl=New("TextLabel",{Name="Text",LayoutOrder=2,BackgroundTransparency=1,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.new(0,0,1,0),Text="",Font=Lib.Font,TextSize=10,TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="SubText"},Parent=statusWrap})
	modal.StatusDot=statusDot modal.StatusLabel=statusLbl
	local statusPulsing=false
	local statusPulseConn=nil
	local function ensureStatusPulse()
		if statusPulseConn then return end
		statusPulseConn=RunService.RenderStepped:Connect(function ()
			if not statusDot or not statusDot.Parent then
				if statusPulseConn then statusPulseConn:Disconnect()statusPulseConn=nil end
				return
			end
			if statusPulsing then
				local a=0.5+0.5*math.sin(os.clock()*4.2)
				statusDot.BackgroundTransparency=a*0.58
			else
				statusDot.BackgroundTransparency=0
			end
		end)
	end
	function modal:SetStatus(text,color,pulse,textColor)
		local s=tostring(text or "")
		if s==""then statusWrap.Visible=false statusPulsing=false return end
		statusWrap.Visible=true
		statusLbl.Text=s
		statusDot.BackgroundColor3=color or Lib.Theme.Dim
		if textColor then statusLbl.TextColor3=textColor
		elseif pulse then statusLbl.TextColor3=Lib.Theme.Text
		else statusLbl.TextColor3=Lib.Theme.SubText end
		statusPulsing=(pulse==true)
		if statusPulsing then ensureStatusPulse()else statusDot.BackgroundTransparency=0 end
	end
	local body=New("Frame",{Name="Body",Size=UDim2.new(1,0,1,-hh),Position=UDim2.fromOffset(0,hh),BackgroundTransparency=1,ClipsDescendants=true,Parent=root})
	modal.Body=body
	local modalButtons={} local modalTabs={} local modalDropdowns={} local modalScrollTitles={}
	function modal:AddHeaderButton(opts)
		opts=Merge({Name="HdrBtn",Text="",Icon=nil,IconSize=11,Width=nil,TextSize=10,Tooltip=nil,Variant="default"},opts)
		local bw=opts.Width or (opts.Text~=""and 60 or btnSz)
		local api=self:AddButton(head,{Name=opts.Name,Text=opts.Text,Icon=opts.Icon,IconSize=opts.IconSize,Size=UDim2.fromOffset(bw,btnSz),Variant=opts.Variant,TextSize=opts.TextSize,Radius=5,Tooltip=opts.Tooltip,Callback=opts.Callback})
		api.Button.AnchorPoint=Vector2.new(1,0.5)
		api.Button.Position=UDim2.new(1,-rightPad,0.5,0)
		api.Button.ZIndex=3
		rightPad=rightPad+bw+4
		headLeft.Size=UDim2.new(1,-(rightPad+16),1,0)
		return api
	end
	function modal:RefreshTheme()
		local p=self.Pinned==true
		if pinBtn then
			pinBtn.BackgroundColor3=p and Lib.Theme.Accent or Lib.Theme.Field
			if pinIcon then
				if pinIcon:IsA("ImageLabel")then pinIcon.ImageColor3=p and Lib.Theme.OnAccent or Lib.Theme.SubText
				elseif pinIcon:IsA("TextLabel")then pinIcon.TextColor3=p and Lib.Theme.OnAccent or Lib.Theme.SubText end
			end
		end
		stroke.Color=p and Lib.Theme.Accent or Lib.Theme.Stroke
		for i=#modalButtons,1,-1 do
			local b=modalButtons[i]
			if not b.Button or not b.Button.Parent then table.remove(modalButtons,i)
			else b:RefreshTheme()end
		end
		for i=#modalTabs,1,-1 do
			local t=modalTabs[i]
			if not t.Rail or not t.Rail.Parent then table.remove(modalTabs,i)
			else t:RefreshTheme()end
		end
		for i=#modalDropdowns,1,-1 do
			local d=modalDropdowns[i]
			if not d.Button or not d.Button.Parent then table.remove(modalDropdowns,i)
			else d:RefreshTheme()end
		end
		for i=#modalScrollTitles,1,-1 do
			local lbl=modalScrollTitles[i]
			if not lbl or not lbl.Parent then table.remove(modalScrollTitles,i)
			else lbl.TextColor3=Lib.Theme.SubText end
		end
	end
	function modal:SetPinned(v)
		self.Pinned=(v==true)self:RefreshTheme()
		if cfg.OnPinChanged then Safe(cfg.OnPinChanged,self.Pinned,self)end
	end
	function modal:IsPinned()return self.Pinned==true end
	function modal:SetTitle(t)titleLbl.Text=tostring(t or "")end
	function modal:SetSize(sz)root.Size=sz end
	function modal:ResetPosition(animate)
		local st=_ActiveSmoothDrags[root]
		if st then
			if st.conn then pcall(function ()st.conn:Disconnect()end)end
			if st.mc then pcall(function ()st.mc:Disconnect()end)end
			if st.ec then pcall(function ()st.ec:Disconnect()end)end
			_ActiveSmoothDrags[root]=nil
		end
		root.AnchorPoint=self.DefaultAnchor
		if animate~=false then
			TweenService:Create(root,TweenInfo.new(0.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=self.DefaultPos}):Play()
		else
			root.Position=self.DefaultPos
		end
	end
	-- Native themed, animated modal components (reusable across all Lib:CreateModal windows)
	local function ResolveModalVariant(v)
		local T=Lib.Theme
		-- Dusk-inspired restrained tint for primary/danger (calm dark tinted surface + crisp colored text & border)
		if v=="primary"then return T.Bg:Lerp(T.Good,0.16),T.Good,true,T.Good
		elseif v=="danger"then return T.Bg:Lerp(T.Bad,0.16),T.Bad,true,T.Bad
		elseif v=="accent"then return T.Accent,T.OnAccent,false,nil
		elseif v=="warn"then return T.Bg:Lerp(T.Warn,0.16),T.Warn,true,T.Warn
		elseif v=="info"then return T.Bg:Lerp(T.Accent,0.22),T.Accent:Lerp(Color3.new(1,1,1),0.25),true,T.Accent
		elseif v=="ghost"then return T.Field,T.SubText,false,nil
		end
		return T.Field,T.Text,true,nil
	end
	local function VariantKey(v)
		if v=="primary"then return "Good","OnAccent"
		elseif v=="danger"then return "Bad","OnAccent"
		elseif v=="accent"then return "Accent","OnAccent"
		elseif v=="warn"then return "Warn","OnAccent"
		elseif v=="info"then return "Accent","OnAccent"
		elseif v=="ghost"then return "Field","SubText"
		end
		return "Field","Text"
	end
	local function TintIcon(iconInst,col,dur)
		if not iconInst then return end
		if iconInst:IsA("ImageLabel")then Tween(iconInst,{ImageColor3=col},dur or 0.12)
		elseif iconInst:IsA("TextLabel")then Tween(iconInst,{TextColor3=col},dur or 0.12)end
		local sub=iconInst:FindFirstChildOfClass("TextLabel")
		if sub then Tween(sub,{TextColor3=col},dur or 0.12)end
	end

	-- Shared in-modal animated dropdown overlay (avoids overflow clipping inside modal body)
	local activePickerClose=nil
	function modal:ClosePicker()
		if activePickerClose then local fn=activePickerClose activePickerClose=nil fn()end
	end
	local pickerShade=New("TextButton",{Name="ModalPickerShade",Text="",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ZIndex=40,Visible=false,Parent=body})
	local pickerFrame=New("Frame",{Name="ModalPickerFrame",ZIndex=41,ClipsDescendants=true,BackgroundTransparency=0,Theme={BackgroundColor3="Bg"},Parent=pickerShade})
	Corner(pickerFrame,6)local pickerStroke=Stroke(pickerFrame,"Stroke",1,0.15)
	self:_Glass(pickerFrame,0.8)AddShadow(pickerFrame,6)
	local pickerScroll=New("ScrollingFrame",{Name="List",ZIndex=42,BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(4,4),Size=UDim2.new(1,-8,1,-8),ScrollBarThickness=3,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,Theme={ScrollBarImageColor3="Dim"},Parent=pickerFrame})
	New("UIListLayout",{Padding=UDim.new(0,2),SortOrder=Enum.SortOrder.LayoutOrder,Parent=pickerScroll})
	pickerShade.Activated:Connect(function ()modal:ClosePicker()end)
	local function ShowModalPicker(anchorBtn,options,selectedVal,onSelect,onCloseCb,menuWidth,holdInput)
		modal:ClosePicker()
		for _,c in ipairs(pickerScroll:GetChildren())do if c:IsA("TextButton")then c:Destroy()end end
		if not options or #options==0 then return end
		local aSz=anchorBtn.AbsoluteSize
		local pw=menuWidth or aSz.X
		local rowH=22
		local txtSz=(pw<120)and 10 or 11
		local optButtons={} local selIdx=nil
		for i,opt in ipairs(options)do
			local lbl=type(opt)=="table"and tostring(opt.label or opt.value)or tostring(opt)
			local val=type(opt)=="table"and opt.value or opt
			local optIcon=type(opt)=="table"and opt.icon or nil
			local optIconCol=type(opt)=="table"and opt.iconColor or nil
			local isSel=(selectedVal~=nil and val==selectedVal)
			if isSel then selIdx=i end
			local b=New("TextButton",{Name="Opt"..i,LayoutOrder=i,Size=UDim2.new(1,-4,0,rowH),Text="",AutoButtonColor=false,ZIndex=43,BackgroundTransparency=isSel and 0.15 or 1,Theme={BackgroundColor3=isSel and "Accent"or "Field"},Parent=pickerScroll})
			Corner(b,4)
			local xOff=6
			if optIcon and Lib.Icon then
				Lib.Icon(optIcon,12,isSel and "OnAccent"or (optIconCol or "Warn"),{AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,6,0.5,0),ZIndex=44,Parent=b},"")
				xOff=22
			end
			local t=New("TextLabel",{Text=lbl,RichText=true,Font=isSel and Lib.FontBold or Lib.Font,TextSize=txtSz,Size=UDim2.new(1,-(xOff+6),1,0),Position=UDim2.fromOffset(xOff,0),TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=44,Theme={TextColor3=isSel and "OnAccent"or "Text"},Parent=b})
			b.MouseEnter:Connect(function ()if not isSel then Tween(b,{BackgroundTransparency=0.2},0.08)end end)
			b.MouseLeave:Connect(function ()if not isSel then Tween(b,{BackgroundTransparency=1},0.08)end end)
			b.Activated:Connect(function ()
				modal:ClosePicker()
				Safe(onSelect,opt)
			end)
			table.insert(optButtons,{btn=b,opt=opt,isSel=isSel})
		end
		local sc=root:FindFirstChildOfClass("UIScale")
		local scVal=(sc and sc.Scale>0)and sc.Scale or 1
		local bAbs=body.AbsolutePosition local aAbs=anchorBtn.AbsolutePosition
		local bSz=body.AbsoluteSize/scVal
		local aSzU=aSz/scVal
		pw=Clamp(pw,math.min(aSzU.X,bSz.X-8),math.max(40,bSz.X-8))
		local targetH=math.min(#options*(rowH+2)+8,184)
		local px=Clamp((aAbs.X-bAbs.X)/scVal,4,math.max(4,bSz.X-pw-4))
		local py=((aAbs.Y-bAbs.Y)/scVal)+aSzU.Y+3
		if py+targetH>bSz.Y-4 then py=math.max(4,((aAbs.Y-bAbs.Y)/scVal)-targetH-3)end
		pickerFrame.Position=UDim2.fromOffset(px,py)
		pickerFrame.Size=UDim2.fromOffset(pw,0)
		pickerShade.Visible=true
		TweenService:Create(pickerFrame,TweenInfo.new(AnimDur(0.15),Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(pw,targetH)}):Play()
		if selIdx and selIdx>4 then
			task.defer(function ()
				if pickerScroll and pickerScroll.Parent then
					local wantY=math.max(0,(selIdx-3)*(rowH+2))
					pickerScroll.CanvasPosition=Vector2.new(0,wantY)
				end
			end)
		end
		-- Dusk-style "hold & slide to pick" (drag straight from trigger button onto an option and release)
		local mc,ec
		if holdInput then
			local lastHov=nil
			local isTouch=holdInput.UserInputType==Enum.UserInputType.Touch
			local function FindAt(pos)
				for _,entry in ipairs(optButtons)do
					local p,s=entry.btn.AbsolutePosition,entry.btn.AbsoluteSize
					if pos.X>=p.X and pos.X<=p.X+s.X and pos.Y>=p.Y and pos.Y<=p.Y+s.Y then
						return entry
					end
				end
				return nil
			end
			mc=UIS.InputChanged:Connect(function (i)
				if isTouch then if i~=holdInput then return end elseif i.UserInputType~=Enum.UserInputType.MouseMovement then return end
				local cur=FindAt(Lib.Pointer(i))
				if cur~=lastHov then
					if lastHov and not lastHov.isSel and lastHov.btn.Parent then Tween(lastHov.btn,{BackgroundTransparency=1},0.06)end
					lastHov=cur
					if lastHov and not lastHov.isSel and lastHov.btn.Parent then Tween(lastHov.btn,{BackgroundTransparency=0.2},0.06)end
				end
			end)
			ec=UIS.InputEnded:Connect(function (i)
				local fin=isTouch and (i==holdInput)or (not isTouch and i.UserInputType==Enum.UserInputType.MouseButton1)
				if fin then
					if mc then mc:Disconnect()mc=nil end
					if ec then ec:Disconnect()ec=nil end
					local chosen=lastHov
					if chosen then
						modal:ClosePicker()
						Safe(onSelect,chosen.opt)
					end
				end
			end)
		end
		activePickerClose=function ()
			if mc then mc:Disconnect()mc=nil end
			if ec then ec:Disconnect()ec=nil end
			pickerShade.Visible=false
			if onCloseCb then Safe(onCloseCb)end
		end
	end

	function modal:AddCard(parent,opts)
		opts=Merge({Name="Card",Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,100),Tone="Card",Radius=8,Border=true,Glass=0},opts)
		local f=New("Frame",{Name=opts.Name,Position=opts.Position,Size=opts.Size,BackgroundTransparency=0,Theme={BackgroundColor3=opts.Tone},Parent=parent or body})
		Corner(f,opts.Radius)
		local st=opts.Border and Stroke(f,"Stroke",1,opts.StrokeTransparency or 0.25)or nil
		if opts.Glass and opts.Glass>0 then self:_Glass(f,opts.Glass)end
		return f,st
	end

	function modal:AddMicroLabel(parent,text,opts)
		opts=Merge({Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,12),Align=LEFT,Upper=true,RichText=false},opts)
		local s=tostring(text or "")if opts.Upper then s=s:upper()end
		return New("TextLabel",{BackgroundTransparency=1,Position=opts.Position,Size=opts.Size,Text=s,RichText=opts.RichText,Font=Lib.FontBold,TextSize=9,TextXAlignment=opts.Align or LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="Dim"},Parent=parent or body})
	end

	function modal:AddButton(parent,opts)
		opts=Merge({Name="Btn",Text="",Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(72,26),Variant="default",Icon=nil,IconSize=11,Radius=5,TextSize=11,Font=Lib.FontBold,Tooltip=nil,Border=nil},opts)
		local bg,tc,defBorder,borderCol=ResolveModalVariant(opts.Variant)
		local useBorder=opts.Border~=nil and opts.Border or defBorder
		local b=New("TextButton",{Name=opts.Name,Position=opts.Position,Size=opts.Size,Text=opts.Text,Font=opts.Font,TextSize=opts.TextSize,TextTruncate=Enum.TextTruncate.AtEnd,AutoButtonColor=false,BackgroundColor3=bg,TextColor3=tc,BackgroundTransparency=0,Parent=parent or body})
		Corner(b,opts.Radius)
		local st=useBorder and Stroke(b,"Stroke",1,borderCol and 0.45 or 0.3)or nil
		if st and borderCol then st.Color=borderCol end
		local iconObj=nil
		local textLbl=nil
		local scale=New("UIScale",{Scale=1,Parent=b})
		if opts.Icon then
			local _,fgKey=VariantKey(opts.Variant)
			if opts.Text==""then
				iconObj=Lib.Icon(opts.Icon,opts.IconSize,fgKey,{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Parent=b},"")
			else
				b.Text=""
				local content=New("Frame",{Name="Content",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ClipsDescendants=true,Parent=b})
				New("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,HorizontalAlignment=Enum.HorizontalAlignment.Center,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder,Parent=content})
				iconObj=Lib.Icon(opts.Icon,opts.IconSize,fgKey,{LayoutOrder=1,Parent=content},"")
				textLbl=New("TextLabel",{Name="Label",LayoutOrder=2,BackgroundTransparency=1,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.fromOffset(0,opts.TextSize+3),Text=opts.Text,Font=opts.Font,TextSize=opts.TextSize,TextColor3=tc,TextTruncate=Enum.TextTruncate.AtEnd,Parent=content})
			end
			if iconObj then TintIcon(iconObj,tc,0)end
		end
		local curBg=bg local curTc=tc local curBdr=borderCol local hovered=false
		local function ApplyVisual(d)
			local targetBg=hovered and curBg:Lerp(Color3.new(1,1,1),0.09)or curBg
			Tween(b,{BackgroundColor3=targetBg,TextColor3=curTc},d or 0.10)
			if textLbl then Tween(textLbl,{TextColor3=curTc},d or 0.10)end
			if iconObj then TintIcon(iconObj,curTc,d or 0.10)end
			if st then Tween(st,{Color=curBdr and (hovered and curBdr:Lerp(Color3.new(1,1,1),0.2)or curBdr)or (hovered and Lib.Theme.Accent or Lib.Theme.Stroke),Transparency=curBdr and (hovered and 0.15 or 0.45)or 0.3},d or 0.12)end
		end
		b.MouseEnter:Connect(function ()hovered=true ApplyVisual(0.09)end)
		b.MouseLeave:Connect(function ()hovered=false ApplyVisual(0.11)end)
		b.InputBegan:Connect(function (i)
			if i.UserInputType==Enum.UserInputType.MouseButton1 then
				TweenService:Create(scale,TweenInfo.new(0.06,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=0.96}):Play()
			end
		end)
		b.InputEnded:Connect(function (i)
			if i.UserInputType==Enum.UserInputType.MouseButton1 then
				TweenService:Create(scale,TweenInfo.new(0.12,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
			end
		end)
		if opts.Callback then b.Activated:Connect(function ()Safe(opts.Callback)end)end
		AttachRipple(b,(opts.Variant=="primary"or opts.Variant=="danger"or opts.Variant=="accent"or opts.Variant=="info"or opts.Variant=="warn")and "OnAccent"or "Text")
		if opts.Tooltip then Lib:AddTooltip(b,opts.Tooltip)end
		local api={Button=b,Stroke=st,Icon=iconObj,Variant=opts.Variant}
		function api:SetText(t)if textLbl then textLbl.Text=tostring(t or "")else b.Text=tostring(t or "")end end
		function api:SetVariant(v)
			self.Variant=v local nbg,ntc,_,nbdr=ResolveModalVariant(v)
			curBg=nbg curTc=ntc curBdr=nbdr ApplyVisual(0.14)
		end
		function api:SetColors(nbg,ntc)curBg=nbg curTc=ntc or curTc ApplyVisual(0.14)end
		function api:RefreshTheme()local nbg,ntc,_,nbdr=ResolveModalVariant(self.Variant)curBg=nbg curTc=ntc curBdr=nbdr ApplyVisual(0)end
		table.insert(modalButtons,api)
		return api
	end

	function modal:AddDropdown(parent,opts)
		opts=Merge({Name="Dropdown",Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(120,26),Values={},Value=nil,Placeholder="Select...",Radius=5,TextSize=11,Tooltip=nil},opts)
		local b=New("TextButton",{Name=opts.Name,Position=opts.Position,Size=opts.Size,Text="",AutoButtonColor=false,BackgroundTransparency=0,Theme={BackgroundColor3="Field"},Parent=parent or body})
		Corner(b,opts.Radius)local st=Stroke(b,"Stroke",1,0.28)
		local leadIcon=nil local curIconName=nil
		local lbl=New("TextLabel",{Size=UDim2.new(1,-28,1,0),Position=UDim2.fromOffset(8,0),Text=tostring(opts.Value or opts.Placeholder),RichText=(opts.RichText~=false),Font=Lib.Font,TextSize=opts.TextSize,TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3=opts.Value and "Text"or "Dim"},Parent=b})
		local chev=Lib.Icon("chevron-down",13,"Dim",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-6,0.5,0),Parent=b},"v")
		local values=opts.Values or {} local curVal=opts.Value local isOpen=false
		local api={Button=b,Label=lbl,Value=curVal,Values=values}
		local function ApplyLeadIcon(iconName,iconColor)
			if not iconName or iconName==""then
				if leadIcon then leadIcon:Destroy()leadIcon=nil end
				curIconName=nil
				lbl.Position=UDim2.fromOffset(8,0)
				lbl.Size=UDim2.new(1,-28,1,0)
				return
			end
			if curIconName~=iconName or not leadIcon or not leadIcon.Parent then
				if leadIcon then leadIcon:Destroy()leadIcon=nil end
				curIconName=iconName
				leadIcon=Lib.Icon(iconName,12,iconColor or "Warn",{AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,7,0.5,0),Parent=b},"")
			elseif iconColor and Lib.Theme[iconColor]then
				Tint(leadIcon,Lib.Theme[iconColor],0.05)
			end
			lbl.Position=UDim2.fromOffset(23,0)
			lbl.Size=UDim2.new(1,-43,1,0)
		end
		local function SetChev(open)
			isOpen=open
			TweenService:Create(chev,TweenInfo.new(0.16,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Rotation=open and 180 or 0}):Play()
			Tween(st,{Color=open and Lib.Theme.Accent or Lib.Theme.Stroke},0.12)
			Tween(b,{BackgroundColor3=open and Lib.Theme.FieldHover or Lib.Theme.Field},0.10)
		end
		b.MouseEnter:Connect(function ()if not isOpen then Tween(b,{BackgroundColor3=Lib.Theme.FieldHover},0.09)end end)
		b.MouseLeave:Connect(function ()if not isOpen then Tween(b,{BackgroundColor3=Lib.Theme.Field},0.10)end end)
		function api:SetValues(vals)self.Values=vals or {}values=self.Values end
		function api:SetValue(v,displayText,iconName,iconColor)
			curVal=v self.Value=v
			lbl.Text=tostring(displayText or v or opts.Placeholder)
			lbl.TextColor3=(v~=nil or displayText~=nil)and Lib.Theme.Text or Lib.Theme.Dim
			if iconName~=nil or curIconName~=nil then ApplyLeadIcon(iconName,iconColor)end
		end
		function api:GetValue()return curVal end
		function api:RefreshTheme()
			b.BackgroundColor3=isOpen and Lib.Theme.FieldHover or Lib.Theme.Field
			st.Color=isOpen and Lib.Theme.Accent or Lib.Theme.Stroke
			lbl.TextColor3=(curVal~=nil or lbl.Text~=opts.Placeholder)and Lib.Theme.Text or Lib.Theme.Dim
		end
		table.insert(modalDropdowns,api)
		local openedByPress=false
		local function OpenDD(holdInput)
			local list=type(opts.GetOptions)=="function"and opts.GetOptions()or values
			SetChev(true)
			ShowModalPicker(b,list,curVal,function (opt)
				local v=type(opt)=="table"and opt.value or opt
				local d=type(opt)=="table"and opt.label or opt
				local ic=type(opt)=="table"and opt.icon or nil
				local icCol=type(opt)=="table"and opt.iconColor or nil
				api:SetValue(v,d,ic,icCol)
				if opts.Callback then Safe(opts.Callback,v,opt)end
			end,function ()SetChev(false)end,opts.MenuWidth,holdInput)
		end
		b.InputBegan:Connect(function (input)
			if not IsPress(input)then return end
			if isOpen then openedByPress=false modal:ClosePicker()return end
			openedByPress=true
			OpenDD(input)
		end)
		b.Activated:Connect(function ()
			if openedByPress then openedByPress=false return end
			if isOpen then modal:ClosePicker()return end
			OpenDD(nil)
		end)
		if opts.Tooltip then Lib:AddTooltip(b,opts.Tooltip)end
		return api
	end

	function modal:AddInput(parent,opts)
		opts=Merge({Name="Input",Position=UDim2.fromOffset(0,0),Size=UDim2.fromOffset(64,26),Text="0",Placeholder="",Numeric=false,Radius=5,TextSize=11},opts)
		local tb=New("TextBox",{Name=opts.Name,Position=opts.Position,Size=opts.Size,Text=tostring(opts.Text or ""),PlaceholderText=opts.Placeholder,Font=Lib.Font,TextSize=opts.TextSize,ClearTextOnFocus=false,BackgroundTransparency=0,Theme={BackgroundColor3="Bg",TextColor3="Text",PlaceholderColor3="Dim"},Parent=parent or body})
		Corner(tb,opts.Radius)local st=Stroke(tb,"Stroke",1,0.28)
		tb.Focused:Connect(function ()Tween(st,{Color=Lib.Theme.Accent},0.12)end)
		tb.FocusLost:Connect(function (enter)
			Tween(st,{Color=Lib.Theme.Stroke},0.14)
			local val=tb.Text
			if opts.Numeric then
				val=tostring(math.max(0,math.floor(tonumber(val)or 0)))
				tb.Text=val
			end
			if opts.Callback then Safe(opts.Callback,val,enter)end
		end)
		local api={Box=tb}
		function api:GetValue()return tb.Text end
		function api:SetValue(v)if not tb:IsFocused()then tb.Text=tostring(v or "")end end
		function api:IsFocused()return tb:IsFocused()end
		return api
	end

	-- Native animated pill badge (RichText + optional Lucide icon)
	function modal:AddBadge(parent,opts)
		opts=Merge({Name="Badge",Text="",Icon=nil,IconSize=10,TextSize=10,Color=nil,TextColor=nil,LayoutOrder=0,Radius=4,FillAlpha=0.80,StrokeAlpha=0.38,RichText=true,Bold=false},opts)
		local col=opts.Color or Lib.Theme.Stroke
		local tc=opts.TextColor or Lib.Theme.SubText
		local f=New("Frame",{Name=opts.Name,LayoutOrder=opts.LayoutOrder,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.new(0,0,0,19),BackgroundColor3=col,BackgroundTransparency=opts.FillAlpha,Parent=parent or body})
		Corner(f,opts.Radius)
		local st=Stroke(f,"Stroke",1,opts.StrokeAlpha)st.Color=col
		Pad(f,6,0,6,0)
		New("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder,Parent=f})
		local ico=nil
		if opts.Icon and Lib.Icon then
			ico=Lib.Icon(opts.Icon,opts.IconSize,nil,{LayoutOrder=1,Parent=f},"")
			if ico then TintIcon(ico,tc,0)end
		end
		local tl=New("TextLabel",{Name="Label",LayoutOrder=2,BackgroundTransparency=1,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.new(0,0,1,0),Text=tostring(opts.Text or ""),RichText=opts.RichText,Font=opts.Bold and Lib.FontBold or Lib.Font,TextSize=opts.TextSize,TextColor3=tc,TextXAlignment=LEFT,Parent=f})
		local api={Frame=f,Label=tl,Icon=ico,Stroke=st}
		function api:Update(text,newCol,newTc,fillA,strokeA)
			tl.Text=tostring(text or "")
			if newCol then Tween(f,{BackgroundColor3=newCol,BackgroundTransparency=fillA or opts.FillAlpha},0.16)Tween(st,{Color=newCol,Transparency=strokeA or opts.StrokeAlpha},0.16)end
			if newTc then Tween(tl,{TextColor3=newTc},0.16)if ico then TintIcon(ico,newTc,0.16)end end
		end
		return api
	end

	-- Native animated horizontal progress bar
	function modal:AddProgressBar(parent,opts)
		opts=Merge({Name="ProgressBar",Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,3),Progress=0,Color=nil,TrackColor=nil},opts)
		local bg=New("Frame",{Name=opts.Name,Position=opts.Position,Size=opts.Size,BackgroundColor3=opts.TrackColor or Lib.Theme.Field,BorderSizePixel=0,Parent=parent or body})
		Corner(bg,2)
		local pct=Clamp(tonumber(opts.Progress)or 0,0,1)
		local fill=New("Frame",{Name="Fill",Size=UDim2.new(pct,0,1,0),BackgroundColor3=opts.Color or Lib.Theme.Accent,BorderSizePixel=0,Parent=bg})
		Corner(fill,2)
		local api={Track=bg,Fill=fill}
		function api:SetProgress(p,newColor,instant)
			local np=Clamp(tonumber(p)or 0,0,1)
			local props={Size=UDim2.new(np,0,1,0)}
			if newColor then props.BackgroundColor3=newColor end
			if instant then fill.Size=props.Size if newColor then fill.BackgroundColor3=newColor end
			else Tween(fill,props,0.28,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)end
		end
		return api
	end

	-- Native horizontal multi-select chip bar with smooth scale/color animations
	function modal:AddChipBar(parent,opts)
		opts=Merge({Name="ChipBar",Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,24),Padding=5},opts)
		local sf=New("ScrollingFrame",{Name=opts.Name,Position=opts.Position,Size=opts.Size,BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.X,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new(),ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,Parent=parent or body})
		New("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,opts.Padding),VerticalAlignment=Enum.VerticalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder,Parent=sf})
		local chips={}
		local api={Frame=sf}
		function api:SetItems(items,selectedMap,accentColor)
			for _,c in ipairs(chips)do c:Destroy()end
			table.clear(chips)
			local acc=accentColor or Lib.Theme.Accent
			for i,it in ipairs(items or {})do
				local key=type(it)=="table"and it.key or tostring(it)
				local label=type(it)=="table"and (it.label or key)or key
				local isSel=(selectedMap and selectedMap[key]==true)or false
				local b=New("TextButton",{Name="Chip_"..key,LayoutOrder=i,AutoButtonColor=false,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.new(0,0,0,22),Text="",BackgroundColor3=isSel and acc or Lib.Theme.Field,BackgroundTransparency=isSel and 0.14 or 0.08,Parent=sf})
				Corner(b,5)
				local st=Stroke(b,"Stroke",1,isSel and 0.15 or 0.45)st.Color=isSel and acc or Lib.Theme.Stroke
				local sc=New("UIScale",{Scale=1,Parent=b})
				Pad(b,isSel and 6 or 9,0,9,0)
				New("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,VerticalAlignment=Enum.VerticalAlignment.Center,Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder,Parent=b})
				if isSel and Lib.Icon then
					local ck=Lib.Icon("check",10,nil,{LayoutOrder=1,Parent=b},"")
					if ck then TintIcon(ck,Lib.Theme.OnAccent,0)end
				end
				local tl=New("TextLabel",{LayoutOrder=2,BackgroundTransparency=1,AutomaticSize=Enum.AutomaticSize.X,Size=UDim2.new(0,0,1,0),Text=tostring(label),Font=isSel and Lib.FontBold or Lib.Font,TextSize=10,TextColor3=isSel and Lib.Theme.OnAccent or Lib.Theme.SubText,Parent=b})
				b.MouseEnter:Connect(function ()
					if not isSel then
						Tween(b,{BackgroundColor3=Lib.Theme.FieldHover},0.10)
						Tween(tl,{TextColor3=Lib.Theme.Text},0.10)
						Tween(st,{Color=acc,Transparency=0.35},0.12)
					end
				end)
				b.MouseLeave:Connect(function ()
					if not isSel then
						Tween(b,{BackgroundColor3=Lib.Theme.Field},0.12)
						Tween(tl,{TextColor3=Lib.Theme.SubText},0.12)
						Tween(st,{Color=Lib.Theme.Stroke,Transparency=0.45},0.14)
					end
				end)
				b.InputBegan:Connect(function (inp)
					if inp.UserInputType==Enum.UserInputType.MouseButton1 then
						TweenService:Create(sc,TweenInfo.new(0.06,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=0.93}):Play()
					end
				end)
				b.InputEnded:Connect(function (inp)
					if inp.UserInputType==Enum.UserInputType.MouseButton1 then
						TweenService:Create(sc,TweenInfo.new(0.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
					end
				end)
				b.Activated:Connect(function ()
					if opts.OnToggle then Safe(opts.OnToggle,key,not isSel)end
				end)
				table.insert(chips,b)
			end
		end
		return api
	end

	-- Native horizontal target dropdown strip (every mode gets a labeled RichText dropdown matching real game symbols!)
	function modal:AddTargetStrip(parent,opts)
		opts=Merge({Name="TargetStrip",Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,26),Padding=6},opts)
		local sf=New("ScrollingFrame",{Name=opts.Name,Position=opts.Position,Size=opts.Size,BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=0,ScrollingDirection=Enum.ScrollingDirection.X,AutomaticCanvasSize=Enum.AutomaticSize.X,CanvasSize=UDim2.new(),ElasticBehavior=Enum.ElasticBehavior.WhenScrollable,Parent=parent or body})
		New("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Padding=UDim.new(0,opts.Padding),VerticalAlignment=Enum.VerticalAlignment.Center,SortOrder=Enum.SortOrder.LayoutOrder,Parent=sf})
		local items={}
		local api={Frame=sf}
		function api:SetTargets(list,accentColor)
			for _,f in ipairs(items)do f:Destroy()end
			table.clear(items)
			local acc=accentColor or Lib.Theme.Accent
			for i,entry in ipairs(list or {})do
				local ddW=entry.menuWidth or 168
				local lblW=math.clamp(#tostring(entry.label or "")*6+10,42,74)
				local boxW=entry.width or (lblW+94)
				local wrap=New("Frame",{Name="Tgt_"..tostring(entry.key),LayoutOrder=i,Size=UDim2.fromOffset(boxW,24),BackgroundTransparency=0.06,Theme={BackgroundColor3="Surface"},Parent=sf})
				Corner(wrap,5)local st=Stroke(wrap,"Stroke",1,0.45)
				local sc=New("UIScale",{Scale=0.92,Parent=wrap})
				TweenService:Create(sc,TweenInfo.new(0.18,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
				New("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(7,0),Size=UDim2.fromOffset(lblW-4,24),Text=tostring(entry.label or entry.key),Font=Lib.FontBold,TextSize=10,TextColor3=acc,TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Parent=wrap})
				local dd=modal:AddDropdown(wrap,{
					Name="DD_"..tostring(entry.key),
					Position=UDim2.fromOffset(lblW,2),
					Size=UDim2.new(1,-(lblW+2),1,-4),
					Value=entry.value,
					Placeholder="Select...",
					RichText=true,
					TextSize=10,
					MenuWidth=ddW,
					GetOptions=entry.getOptions,
					Callback=function (v,opt)
						if entry.onChange then Safe(entry.onChange,v,opt)end
					end,
				})
				dd:SetValue(entry.value,entry.displayText)
				wrap.MouseEnter:Connect(function ()Tween(st,{Color=acc,Transparency=0.25},0.12)end)
				wrap.MouseLeave:Connect(function ()Tween(st,{Color=Lib.Theme.Stroke,Transparency=0.45},0.14)end)
				table.insert(items,wrap)
			end
		end
		return api
	end

	-- Native smooth drag-to-reorder order list (grip-vertical left handle, live sibling reflow tween, zero arrow buttons!)
	function modal:AddDragOrderList(parent,opts)
		opts=Merge({Name="DragOrderList",Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,1,0),Padding=5,EmptyTitle="No items",EmptySub=""},opts)
		local outer=New("Frame",{Name=opts.Name,Position=opts.Position,Size=opts.Size,BackgroundTransparency=0.05,Theme={BackgroundColor3="Bg"},Parent=parent or body})
		Corner(outer,7)Stroke(outer,"Stroke",1,0.45)
		local scroll=New("ScrollingFrame",{Name="Scroll",Size=UDim2.new(1,-4,1,-4),Position=UDim2.fromOffset(2,2),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageTransparency=0.55,CanvasSize=UDim2.new(),Theme={ScrollBarImageColor3="Stroke"},Parent=outer})
		local rows={} local dragging=nil local emptyWrap=nil
		local api={Frame=outer,Scroll=scroll,Rows=rows}

		local function ComputeY(idxList,overrideDrag)
			local y=4
			for pos,r in ipairs(idxList)do
				if overrideDrag and r==overrideDrag then
					-- drag row follows pointer
				else
					r._targetY=y
				end
				y=y+r._height+opts.Padding
			end
			return y+4
		end

		local function LayoutRows(ordered,instant,dragRow)
			local totalH=ComputeY(ordered,dragRow)
			scroll.CanvasSize=UDim2.fromOffset(0,totalH)
			for _,r in ipairs(ordered)do
				if r~=dragRow and r.Card and r.Card.Parent then
					local tgt=UDim2.fromOffset(4,r._targetY)
					if instant then r.Card.Position=tgt
					else Tween(r.Card,{Position=tgt},0.18,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)end
				end
			end
		end

		function api:IsDragging()return dragging~=nil end

		function api:SetItems(list)
			if dragging then return end
			for _,r in ipairs(rows)do if r.Card then r.Card:Destroy()end end
			table.clear(rows)
			if emptyWrap then emptyWrap:Destroy()emptyWrap=nil end
			if not list or #list==0 then
				scroll.CanvasSize=UDim2.fromOffset(0,110)
				emptyWrap=New("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,104),Parent=scroll})
				New("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(0,28),Size=UDim2.new(1,0,0,20),Font=Lib.FontBold,TextSize=13,Text=opts.EmptyTitle,Theme={TextColor3="SubText"},Parent=emptyWrap})
				New("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(0,50),Size=UDim2.new(1,0,0,18),Font=Lib.Font,TextSize=11,Text=opts.EmptySub,Theme={TextColor3="Dim"},Parent=emptyWrap})
				return
			end
			for i,item in ipairs(list)do
				local idx=i
				local rh=item.Height or 58
				local card=New("Frame",{Name="Row"..i,Size=UDim2.new(1,-10,0,rh),Position=UDim2.fromOffset(4,0),BackgroundTransparency=0,ZIndex=2,Theme={BackgroundColor3=(i%2==0)and "Surface"or "Card"},Parent=scroll})
				Corner(card,6)
				local st=Stroke(card,"Stroke",1,item.StrokeAlpha or 0.42)
				if item.StrokeColor then st.Color=item.StrokeColor end
				local sc=New("UIScale",{Scale=1,Parent=card})
				-- Subtle smooth hover highlight
				card.MouseEnter:Connect(function ()
					if not dragging then Tween(st,{Transparency=math.max(0.08,(item.StrokeAlpha or 0.42)-0.22)},0.12)end
				end)
				card.MouseLeave:Connect(function ()
					if not dragging then Tween(st,{Transparency=item.StrokeAlpha or 0.42},0.14)end
				end)
				-- Left drag handle (grip-vertical)
				local handle=New("TextButton",{Name="DragHandle",Text="",AutoButtonColor=false,BackgroundTransparency=1,Position=UDim2.fromOffset(0,0),Size=UDim2.new(0,22,1,0),ZIndex=4,Parent=card})
				local gIco=Lib.Icon and Lib.Icon("grip-vertical",13,"Dim",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=5,Parent=handle},"::")or nil
				handle.MouseEnter:Connect(function ()if gIco then TintIcon(gIco,item.Accent or Lib.Theme.Accent,0.10)end end)
				handle.MouseLeave:Connect(function ()if gIco and not dragging then TintIcon(gIco,Lib.Theme.Dim,0.12)end end)

				-- Column 1: # + dot + machine + sword (shifted right of drag handle)
				local col1X=24
				New("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(col1X,7),Size=UDim2.fromOffset(22,16),Font=Lib.FontBold,TextSize=11,TextXAlignment=LEFT,Text="#"..tostring(i),Theme={TextColor3="Dim"},Parent=card})
				local dot=New("Frame",{Position=UDim2.fromOffset(col1X+22,12),Size=UDim2.fromOffset(6,6),BorderSizePixel=0,BackgroundColor3=item.Accent or Lib.Theme.Accent,Parent=card})
				Corner(dot,3)
				New("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(col1X+32,7),Size=UDim2.fromOffset(112,16),Font=Lib.FontBold,TextSize=11,TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Text=tostring(item.Title or ""),TextColor3=item.Accent or Lib.Theme.Text,Parent=card})
				local subX=col1X
				if item.TitleIcon and Lib.Icon then
					Lib.Icon(item.TitleIcon,11,item.TitleIconColor or "Warn",{Position=UDim2.fromOffset(col1X,28),Parent=card},"")
					subX=col1X+14
				end
				New("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(subX,25),Size=UDim2.fromOffset(156-subX+20,18),Font=Lib.Font,TextSize=10,RichText=true,TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Text=tostring(item.Subtitle or ""),TextColor3=item.SubtitleColor or Lib.Theme.SubText,Parent=card})

				-- Column 2: Animated step badges + progress bar
				local stepsX=178
				local stepsW=-(stepsX+148)
				local stepsWrap=New("Frame",{BackgroundTransparency=1,Position=UDim2.fromOffset(stepsX,6),Size=UDim2.new(1,stepsW,0,rh-18),ClipsDescendants=true,Parent=card})
				New("UIListLayout",{FillDirection=Enum.FillDirection.Horizontal,Wraps=true,Padding=UDim.new(0,4),SortOrder=Enum.SortOrder.LayoutOrder,Parent=stepsWrap})
				for si,bd in ipairs(item.Badges or {})do
					modal:AddBadge(stepsWrap,{LayoutOrder=si,Text=bd.text,Icon=bd.icon,IconSize=9,TextSize=10,Color=bd.color,TextColor=bd.textColor,FillAlpha=bd.fillAlpha or 0.80,StrokeAlpha=bd.strokeAlpha or 0.35,Bold=bd.bold,RichText=true})
				end
				modal:AddProgressBar(card,{Position=UDim2.new(0,stepsX,1,-9),Size=UDim2.new(1,stepsW,0,3),Progress=item.Progress or 0,Color=item.ProgressColor or item.Accent or Lib.Theme.Accent})

				-- Column 3: Status label
				New("TextLabel",{BackgroundTransparency=1,AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-92,0.5,0),Size=UDim2.fromOffset(48,20),Font=Lib.FontBold,TextSize=10,TextXAlignment=Enum.TextXAlignment.Center,Text=tostring(item.StatusText or ""),TextColor3=item.StatusColor or Lib.Theme.SubText,Parent=card})

				-- Column 4: Compact icon actions (NO up/down arrows!)
				local ay=math.floor((rh-22)/2)
				local ax=8
				local acts=item.Actions or {}
				for ai=#acts,1,-1 do
					local act=acts[ai]
					modal:AddButton(card,{Name=act.Name or ("Act"..ai),Text="",Position=UDim2.new(1,-(ax+22),0,ay),Size=UDim2.fromOffset(22,22),Variant=act.Variant or "default",Icon=act.Icon,IconSize=10,Tooltip=act.Tooltip,Callback=act.Callback})
					ax=ax+26
				end

				local rec={Card=card,Stroke=st,Scale=sc,Index=idx,_height=rh,_targetY=0}
				table.insert(rows,rec)

				-- Drag-to-reorder handling on left grip handle
				handle.InputBegan:Connect(function (inp)
					if not IsPress(inp)or dragging or #rows<=1 then return end
					dragging=rec
					local startMouseY=inp.Position.Y
					local startCardY=rec.Card.Position.Y.Offset
					local origOrder={}
					for _,rr in ipairs(rows)do table.insert(origOrder,rr)end
					local liveOrder={}
					for _,rr in ipairs(rows)do table.insert(liveOrder,rr)end
					local scF=(Lib.Scale and Lib.Scale>0)and Lib.Scale or 1
					rec.Card.ZIndex=20
					TweenService:Create(rec.Scale,TweenInfo.new(0.12,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1.018}):Play()
					Tween(rec.Stroke,{Color=item.Accent or Lib.Theme.Accent,Transparency=0.05},0.10)
					if gIco then TintIcon(gIco,item.Accent or Lib.Theme.Accent,0.08)end

					local moveConn,endConn
					local function Finish()
						if moveConn then moveConn:Disconnect()moveConn=nil end
						if endConn then endConn:Disconnect()endConn=nil end
						local fromIdx=rec.Index
						local toIdx=table.find(liveOrder,rec)or fromIdx
						rec.Card.ZIndex=2
						TweenService:Create(rec.Scale,TweenInfo.new(0.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
						Tween(rec.Stroke,{Color=item.StrokeColor or Lib.Theme.Stroke,Transparency=item.StrokeAlpha or 0.42},0.16)
						if gIco then TintIcon(gIco,Lib.Theme.Dim,0.14)end
						dragging=nil
						rows=liveOrder
						LayoutRows(liveOrder,false,nil)
						if fromIdx~=toIdx and opts.OnReorder then
							Safe(opts.OnReorder,fromIdx,toIdx)
						end
					end
					moveConn=UIS.InputChanged:Connect(function (m)
						if m.UserInputType~=Enum.UserInputType.MouseMovement and m.UserInputType~=Enum.UserInputType.Touch then return end
						local dy=(m.Position.Y-startMouseY)/scF
						local newY=Clamp(startCardY+dy,0,math.max(0,scroll.CanvasSize.Y.Offset-rec._height))
						rec.Card.Position=UDim2.fromOffset(4,newY)
						-- Find new slot by comparing midY against live neighbors
						local midY=newY+rec._height*0.5
						local curPos=table.find(liveOrder,rec)or 1
						local targetPos=curPos
						for p,rr in ipairs(liveOrder)do
							if rr~=rec then
								local rMid=rr._targetY+rr._height*0.5
								if p<curPos and midY<rMid then targetPos=math.min(targetPos,p)
								elseif p>curPos and midY>rMid then targetPos=math.max(targetPos,p)end
							end
						end
						if targetPos~=curPos then
							table.remove(liveOrder,curPos)
							table.insert(liveOrder,targetPos,rec)
							LayoutRows(liveOrder,false,rec)
						end
					end)
					endConn=UIS.InputEnded:Connect(function (e)
						if e.UserInputType==Enum.UserInputType.MouseButton1 or e.UserInputType==Enum.UserInputType.Touch then
							Finish()
						end
					end)
				end)
			end
			LayoutRows(rows,true,nil)
		end
		return api
	end

	function modal:AddSegmentedTabs(parent,items,opts)
		opts=Merge({Name="Tabs",Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,30),Default=items[1]and items[1].Key or nil,Radius=7},opts)
		local rail=New("Frame",{Name=opts.Name,Position=opts.Position,Size=opts.Size,BackgroundTransparency=0,Theme={BackgroundColor3="Bg"},Parent=parent or body})
		Corner(rail,opts.Radius)Stroke(rail,"Stroke",1,0.4)
		local count=math.max(#items,1)
		local indicator=New("Frame",{Name="Indicator",ZIndex=1,Size=UDim2.new(1/count,-6,1,-6),Position=UDim2.new(0,3,0,3),BackgroundTransparency=0.05,Theme={BackgroundColor3="Accent"},Parent=rail})
		Corner(indicator,math.max(opts.Radius-2,3))
		local activeKey=opts.Default local btns={} local dots={} local dotPulse={} local metaMap={}
		local dotPulseConn=nil
		local function ensureTabDotPulse()
			if dotPulseConn then return end
			dotPulseConn=RunService.RenderStepped:Connect(function ()
				if not rail or not rail.Parent then
					if dotPulseConn then dotPulseConn:Disconnect()dotPulseConn=nil end
					return
				end
				local a=0.5+0.5*math.sin(os.clock()*4.2)
				for k,d in pairs(dots)do
					if d and d.Parent and d.Visible then
						d.BackgroundTransparency=dotPulse[k]and (a*0.58)or 0
					end
				end
			end)
		end
		for i,it in ipairs(items)do
			metaMap[it.Key]={idx=i,accent=it.Accent,label=it.Label}
			local b=New("TextButton",{Name=it.Key,ZIndex=2,Position=UDim2.new((i-1)/count,3,0,3),Size=UDim2.new(1/count,-6,1,-6),Text=it.Label,Font=Lib.FontBold,TextSize=11,AutoButtonColor=false,BackgroundTransparency=1,Theme={TextColor3="SubText"},Parent=rail})
			local d=New("Frame",{Name="Dot",ZIndex=3,AnchorPoint=Vector2.new(0,0.5),Position=UDim2.new(0,8,0.5,0),Size=UDim2.fromOffset(6,6),BorderSizePixel=0,BackgroundColor3=Lib.Theme.Good,Visible=false,Parent=b})
			Corner(d,3)Stroke(d,"Bg",1,0.35)
			dots[it.Key]=d dotPulse[it.Key]=false
			b.Activated:Connect(function ()
				modal:ClosePicker()
				if activeKey~=it.Key then
					activeKey=it.Key
					TweenService:Create(indicator,TweenInfo.new(0.20,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=UDim2.new((i-1)/count,3,0,3),BackgroundColor3=it.Accent or Lib.Theme.Accent}):Play()
					for k,ob in pairs(btns)do
						local isA=(k==activeKey)
						Tween(ob,{TextColor3=isA and Lib.Theme.OnAccent or Lib.Theme.SubText},0.14)
					end
					if opts.OnChange then Safe(opts.OnChange,it.Key)end
				end
			end)
			b.MouseEnter:Connect(function ()if activeKey~=it.Key then Tween(b,{TextColor3=Lib.Theme.Text},0.10)end end)
			b.MouseLeave:Connect(function ()if activeKey~=it.Key then Tween(b,{TextColor3=Lib.Theme.SubText},0.10)end end)
			btns[it.Key]=b
		end
		local api={Rail=rail,Indicator=indicator,Buttons=btns,Dots=dots}
		function api:SetActive(key,silent)
			local m=metaMap[key]if not m then return end
			activeKey=key
			TweenService:Create(indicator,TweenInfo.new(silent and 0.01 or 0.20,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=UDim2.new((m.idx-1)/count,3,0,3),BackgroundColor3=m.accent or Lib.Theme.Accent}):Play()
			for k,ob in pairs(btns)do
				ob.TextColor3=(k==key)and Lib.Theme.OnAccent or Lib.Theme.SubText
			end
			if not silent and opts.OnChange then Safe(opts.OnChange,key)end
		end
		function api:SetTabText(key,text)if btns[key]then btns[key].Text=tostring(text or "")end end
		function api:SetTabDot(key,visible,color,pulse)
			local d=dots[key]if not d then return end
			d.Visible=(visible==true)
			if color then d.BackgroundColor3=color end
			dotPulse[key]=(visible==true and pulse==true)
			if dotPulse[key]then ensureTabDotPulse()else d.BackgroundTransparency=0 end
		end
		function api:GetActive()return activeKey end
		function api:RefreshTheme()
			local m=activeKey and metaMap[activeKey]
			indicator.BackgroundColor3=(m and m.accent)or Lib.Theme.Accent
			for k,ob in pairs(btns)do
				ob.TextColor3=(k==activeKey)and Lib.Theme.OnAccent or Lib.Theme.SubText
			end
		end
		if activeKey then api:SetActive(activeKey,true)end
		table.insert(modalTabs,api)
		return api
	end

	function modal:AddScrollCard(parent,opts)
		opts=Merge({Name="ScrollCard",Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,0,0,120),Title=nil,TitleColor=nil,Padding=2,Tone="Bg"},opts)
		local box=self:AddCard(parent,opts)
		local top=6
		if opts.Title then
			local hdr=New("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(10,6),Size=UDim2.new(1,-20,0,14),Text=tostring(opts.Title):upper(),Font=Lib.FontBold,TextSize=10,TextXAlignment=LEFT,TextColor3=opts.TitleColor or Lib.Theme.SubText,Parent=box})
			if not opts.TitleColor then table.insert(modalScrollTitles,hdr)end
			top=24
		end
		local scroll=New("ScrollingFrame",{Name="List",BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(4,top),Size=UDim2.new(1,-8,1,-(top+4)),ScrollBarThickness=3,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,Theme={ScrollBarImageColor3="Dim"},Parent=box})
		New("UIListLayout",{Padding=UDim.new(0,opts.Padding),SortOrder=Enum.SortOrder.LayoutOrder,Parent=scroll})
		AttachOverscroll(scroll)
		return box,scroll
	end

	-- Smooth Pop + Slide + Fade animation on open & close (synced with Lib.Scale)
	local rootScale=New("UIScale",{Scale=Lib.Scale or 1,Parent=root})
	modal._rootScale=rootScale
	local mVisGen=0 local mShown=gui.Enabled local mAnimating=false local mTweens={}
	local mRestPos,mRestBg,mRestSt,mRestBlur=nil,nil,nil,nil
	function modal:ApplyScale(s)
		local target=Clamp(tonumber(s)or Lib.Scale or 1,0.5,1.5)
		if not mAnimating then
			rootScale.Scale=target
		end
	end
	local function GetModalBlur()
		local sh=root.Parent and root.Parent:FindFirstChild(root.Name.."_Shadow")
		return sh and sh:FindFirstChild("Blur")or nil
	end
	local function CancelModalTweens()
		for _,tw in ipairs(mTweens)do pcall(function ()tw:Cancel()end)end
		mTweens={}
	end
	local function MTrack(inst,props,dur,style,dir)
		local d=AnimDur(dur)
		if d<=0 then
			for k,v in pairs(props)do pcall(function ()inst[k]=v end)end
			return nil
		end
		local tw=TweenService:Create(inst,TweenInfo.new(d,style,dir or Enum.EasingDirection.Out),props)
		table.insert(mTweens,tw)tw:Play()return tw
	end
	local function RestoreModalVisuals(blur)
		if mRestPos then root.Position=mRestPos end
		rootScale.Scale=Lib.Scale or 1
		root.BackgroundTransparency=mRestBg or Clamp(Lib.GlassT,0,1)
		if stroke and mRestSt~=nil then stroke.Transparency=mRestSt end
		if blur and mRestBlur~=nil then blur.ImageTransparency=mRestBlur end
		mAnimating=false
	end
	function modal:SetVisible(v,instant)
		local on=(v==true)
		if on==mShown and gui.Enabled==on and not mAnimating then return end
		if on==mShown and mAnimating then return end
		mShown=on mVisGen=mVisGen+1 local gen=mVisGen
		local base=Lib.Scale or 1
		local blur=GetModalBlur()
		if not mAnimating then
			mRestPos=root.Position
			mRestBg=Clamp(Lib.GlassT,0,1)
			mRestSt=stroke and stroke.Transparency or 0
			mRestBlur=blur and blur.ImageTransparency or 0.22
		end
		CancelModalTweens()
		if instant or AnimDur(0.2)<=0 then
			if not on then self:ClosePicker()end
			gui.Enabled=on RestoreModalVisuals(blur)return
		end
		local restPos=mRestPos or root.Position
		local slidePos=UDim2.new(restPos.X.Scale,restPos.X.Offset,restPos.Y.Scale,restPos.Y.Offset+14)
		local restBg=mRestBg or 0
		local restSt=mRestSt or 0
		local restBlur=mRestBlur or 0.22
		mAnimating=true
		if on then
			if not gui.Enabled then
				gui.Enabled=true
				if self.Fit then pcall(self.Fit,self)end
				rootScale.Scale=base*0.92
				root.Position=slidePos
				root.BackgroundTransparency=math.min(restBg+0.35,0.95)
				if stroke then stroke.Transparency=math.min(restSt+0.55,0.95)end
				if blur then blur.ImageTransparency=0.95 end
			end
			MTrack(rootScale,{Scale=base},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
			MTrack(root,{Position=restPos,BackgroundTransparency=restBg},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
			if stroke then MTrack(stroke,{Transparency=restSt},0.20,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)end
			if blur then MTrack(blur,{ImageTransparency=restBlur},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)end
			task.delay(AnimDur(0.22)+0.02,function ()if mVisGen==gen then RestoreModalVisuals(blur)end end)
		else
			self:ClosePicker()
			MTrack(rootScale,{Scale=base*0.90},0.15,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			MTrack(root,{Position=slidePos,BackgroundTransparency=math.min(restBg+0.45,1)},0.15,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			if stroke then MTrack(stroke,{Transparency=1},0.13,Enum.EasingStyle.Quad,Enum.EasingDirection.In)end
			if blur then MTrack(blur,{ImageTransparency=1},0.14,Enum.EasingStyle.Quad,Enum.EasingDirection.In)end
			task.delay(AnimDur(0.15)+0.02,function ()if mVisGen==gen then gui.Enabled=false RestoreModalVisuals(blur)end end)
		end
	end

	-- Default bottom-right drag-resize grip (parity with main Aether window: scale-aware, Clamp, Fit, LockScroll)
	local defMin=cfg.MinSize or Vector2.new(math.min(cfg.Size.X.Offset,200),math.min(cfg.Size.Y.Offset,110))
	modal.W=cfg.Size.X.Offset modal.H=cfg.Size.Y.Offset
	modal.BaseW=modal.W modal.BaseH=modal.H modal.UserSized=false modal.MinSize=defMin
	function modal:Clamp(strict)
		local vp=GetViewport()
		local sc=(rootScale and rootScale.Scale>0)and rootScale.Scale or 1
		local abs,sz=root.AbsolutePosition,root.AbsoluteSize
		local nx,ny
		if strict then
			nx=Clamp(abs.X,4,math.max(4,vp.X-sz.X-4))
			ny=Clamp(abs.Y,4,math.max(4,vp.Y-sz.Y-4))
		else
			nx=Clamp(abs.X,44-sz.X,vp.X-44)
			ny=Clamp(abs.Y,12-hh,vp.Y-24)
		end
		if math.abs(nx-abs.X)>0.5 or math.abs(ny-abs.Y)>0.5 then
			local p=root.Position
			root.Position=UDim2.new(p.X.Scale,p.X.Offset+(nx-abs.X)/sc,p.Y.Scale,p.Y.Offset+(ny-abs.Y)/sc)
		end
	end
	function modal:Fit()
		if not gui.Enabled then return end
		local vp=GetViewport()
		local sc=(rootScale and rootScale.Scale>0)and rootScale.Scale or 1
		local maxW=math.max(200,(vp.X-16)/sc)
		local maxH=math.max(140,(vp.Y-16)/sc)
		local targetW=math.min(self.W,maxW)
		local targetH=math.min(self.H,maxH)
		if math.abs(targetW-root.Size.X.Offset)>0.5 or math.abs(targetH-root.Size.Y.Offset)>0.5 then
			self.W=targetW self.H=targetH
			root.Size=UDim2.fromOffset(targetW,targetH)
			if cfg.OnResize then Safe(cfg.OnResize,targetW,targetH)end
		end
		self:Clamp(true)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function ()
		if gui.Enabled then modal:Fit()end
	end)
	if cfg.Resizable~=false then
		local grip,gripStroke,SetGripActive=CreateCornerGrip(root,cfg.CornerRadius or 8,50)
		local resizing=false
		grip.MouseEnter:Connect(function ()SetGripActive(true)end)
		grip.MouseLeave:Connect(function ()if not resizing then SetGripActive(false)end end)
		grip.InputBegan:Connect(function (input)
			if not IsPress(input)then return end
			modal:ClosePicker()
			local isTouch=input.UserInputType==Enum.UserInputType.Touch
			local function Raw(i)
				if isTouch then return Vector2.new(i.Position.X,i.Position.Y)end
				return UIS:GetMouseLocation()
			end
			local sc=(rootScale and rootScale.Scale>0)and rootScale.Scale or 1
			local start=Raw(input)
			local size0=root.AbsoluteSize/sc
			local pos0=root.Position
			local ap=root.AnchorPoint
			local st=_ActiveSmoothDrags[root]
			if st then
				if st.conn then pcall(function ()st.conn:Disconnect()end)end
				if st.mc then pcall(function ()st.mc:Disconnect()end)end
				if st.ec then pcall(function ()st.ec:Disconnect()end)end
				_ActiveSmoothDrags[root]=nil
			end
			resizing=true
			SetGripActive(true)
			LockScroll(grip,true)
			local mc,ec
			mc=UIS.InputChanged:Connect(function (i)
				if isTouch then if i~=input then return end elseif i.UserInputType~=Enum.UserInputType.MouseMovement then return end
				local d=(Raw(i)-start)/sc
				local vp=GetViewport()
				local maxW=math.max(defMin.X,(vp.X-16)/sc)
				local maxH=math.max(defMin.Y,(vp.Y-16)/sc)
				local nw=Clamp(size0.X+d.X,math.min(defMin.X,maxW),maxW)
				local nh=Clamp(size0.Y+d.Y,math.min(defMin.Y,maxH),maxH)
				local dx=nw-size0.X local dy=nh-size0.Y
				modal.W,modal.H,modal.BaseW,modal.BaseH,modal.UserSized=nw,nh,nw,nh,true
				root.Size=UDim2.fromOffset(nw,nh)
				root.Position=UDim2.new(pos0.X.Scale,pos0.X.Offset+dx*ap.X,pos0.Y.Scale,pos0.Y.Offset+dy*ap.Y)
				if cfg.OnResize then Safe(cfg.OnResize,nw,nh)end
			end)
			ec=UIS.InputEnded:Connect(function (i)
				local fin=isTouch and (i==input)or (not isTouch and i.UserInputType==Enum.UserInputType.MouseButton1)
				if fin then
					resizing=false
					mc:Disconnect()ec:Disconnect()LockScroll(grip,false)
					SetGripActive(false)
					modal:Clamp(false)
					modal:SaveLayout()
				end
			end)
		end)
		modal.Grip=grip
	end

	-- Auto-dock onto MainWindow left/right edges + persistent position/size/dock JSON
	modal.DockedSide=nil
	local function SaveModalLayout()
		if not cfg.Name or cfg.PersistLayout==false then return end
		local l=Lib:_GetUiLayout()
		l.modals=l.modals or {}
		local gAbs=gui.AbsolutePosition
		local abs=root.AbsolutePosition-gAbs
		l.modals[cfg.Name]={
			x=math.floor(abs.X+0.5),
			y=math.floor(abs.Y+0.5),
			w=math.floor((modal.W or root.Size.X.Offset)+0.5),
			h=math.floor((modal.H or root.Size.Y.Offset)+0.5),
			dock=modal.DockedSide,
		}
		Lib:_SaveUiLayout()
	end
	modal.SaveLayout=SaveModalLayout
	function modal:PlaceDocked(side,animate)
		local win=Lib.MainWindow
		if not win or not win.Main or not win.Main.Parent then return false end
		local gAbs=gui.AbsolutePosition
		local gSz=(gui.AbsoluteSize.X>0)and gui.AbsoluteSize or GetViewport()
		local mAbs,mSz=win.Main.AbsolutePosition-gAbs,win.Main.AbsoluteSize
		local sc=Lib.Scale or 1
		local rSz=root.AbsoluteSize
		-- Guard against (0,0) AbsoluteSize when ScreenGui.Enabled is false during initial layout restore
		if rSz.X<=1 or rSz.Y<=1 then
			local lw=modal.W or root.Size.X.Offset
			local lh=modal.H or root.Size.Y.Offset
			rSz=Vector2.new(lw*sc,lh*sc)
		end
		if mSz.X<=1 or mSz.Y<=1 then
			mSz=Vector2.new((win.W or 600)*sc,(win.Minimized and 46 or (win.H or 400))*sc)
			mAbs=Vector2.new(win.Main.Position.X.Offset,win.Main.Position.Y.Offset)
		end
		local gap=10
		local tx=(side=="left")and (mAbs.X-gap-rSz.X)or (mAbs.X+mSz.X+gap)
		local ty=Clamp(mAbs.Y,10,math.max(10,gSz.Y-rSz.Y-10))
		tx=Clamp(tx,4,math.max(4,gSz.X-rSz.X-4))
		local ap=root.AnchorPoint
		local goal=UDim2.fromOffset(tx+rSz.X*ap.X,ty+rSz.Y*ap.Y)
		self.DockedSide=side
		if animate and AnimDur(0.1)>0 then
			Tween(root,{Position=goal},0.18,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		else
			root.Position=goal
		end
		return true
	end
	local function TryAutoDock()
		local win=Lib.MainWindow
		if not win or not win.Main or not win.Main.Parent or not win.Main.Visible then return false end
		local mAbs,mSz=win.Main.AbsolutePosition,win.Main.AbsoluteSize
		local rAbs,rSz=root.AbsolutePosition,root.AbsoluteSize
		local vOverlap=(rAbs.Y<mAbs.Y+mSz.Y)and (rAbs.Y+rSz.Y>mAbs.Y)
		if not vOverlap then return false end
		local gap=10 local snap=28
		local leftDist=math.abs((rAbs.X+rSz.X)-(mAbs.X-gap))
		local rightDist=math.abs(rAbs.X-(mAbs.X+mSz.X+gap))
		if leftDist<=snap then return modal:PlaceDocked("left",true)
		elseif rightDist<=snap then return modal:PlaceDocked("right",true)end
		return false
	end

	-- Restore persisted size / position / dock state if present
	do
		local saved=cfg.Name and cfg.PersistLayout~=false and Lib:_GetUiLayout().modals and Lib:_GetUiLayout().modals[cfg.Name]
		if type(saved)=="table" then
			if cfg.Resizable~=false and tonumber(saved.w) and tonumber(saved.h) then
				local nw=math.max(defMin.X,tonumber(saved.w))
				local nh=math.max(defMin.Y,tonumber(saved.h))
				modal.W,modal.H,modal.BaseW,modal.BaseH,modal.UserSized=nw,nh,nw,nh,true
				root.Size=UDim2.fromOffset(nw,nh)
			end
			if saved.dock=="left"or saved.dock=="right" then
				modal.DockedSide=saved.dock
				task.defer(function ()if gui.Parent then modal:PlaceDocked(saved.dock,false)end end)
			elseif tonumber(saved.x) and tonumber(saved.y) then
				local ap=root.AnchorPoint
				local sc=Lib.Scale or 1
				local sw=(modal.W or cfg.Size.X.Offset)*sc
				local sh=(modal.H or cfg.Size.Y.Offset)*sc
				local vp=GetViewport()
				local cx=Clamp(tonumber(saved.x),4,math.max(4,vp.X-sw-4))
				local cy=Clamp(tonumber(saved.y),4,math.max(4,vp.Y-sh-4))
				root.Position=UDim2.fromOffset(cx+sw*ap.X,cy+sh*ap.Y)
			end
		end
	end

	function modal:Destroy()pcall(function ()gui:Destroy()end)end
	if pinBtn then
		pinBtn.MouseEnter:Connect(function ()if not modal.Pinned then pinBtn.BackgroundColor3=Lib.Theme.FieldHover end end)
		pinBtn.MouseLeave:Connect(function ()modal:RefreshTheme()end)
		pinBtn.Activated:Connect(function ()modal:SetPinned(not modal.Pinned)end)
	end
	modal:RefreshTheme()
	self:MakeDraggable(head,root,{
		OnMove=function ()modal.DockedSide=nil end,
		OnEnd=function ()
			TryAutoDock()
			SaveModalLayout()
		end,
	})
	table.insert(self._Modals,modal)
	return modal
end
function Lib:_Metrics()
	local vp = GetViewport()
	local scale, w, h
	if self.Touch then
		scale = Clamp(math.min(vp.X / 820, vp.Y / 470), 0.65, 1)
		w = Clamp(vp.X * 0.82 / scale, 440, 780)
		h = Clamp(vp.Y * 0.86 / scale, 270, 500)
	else
		scale = Clamp(math.min(vp.X / 1920, vp.Y / 1080), 0.8, 1.4)
		w = Clamp(vp.X * 0.42 / scale, 560, 800)
		h = Clamp(vp.Y * 0.60 / scale, 380, 540)
	end
	return scale, w, h
end
function Lib:_SetFsScale(key, on)
	self._fsUsers = self._fsUsers or {}
	local had = next(self._fsUsers) ~= nil
	if on then
		if not had then self._fsBase = self.Scale end
		self._fsUsers[key] = true
		local vp = GetViewport()
		local want = Clamp(math.min(vp.X / 1280, vp.Y / 720), self._fsBase or self.Scale, 1.25)
		if math.abs(want - self.Scale) > 0.001 then self:_ApplyScale(want) end
	else
		self._fsUsers[key] = nil
		if next(self._fsUsers) == nil and self._fsBase then
			local b = self._fsBase
			self._fsBase = nil
			if math.abs(b - self.Scale) > 0.001 then self:_ApplyScale(b) end
		end
	end
end
Lib.HasFS=type(writefile)=="function"and type(readfile)=="function"and type(isfile)=="function"
		and type(listfiles)=="function"and type(makefolder)=="function"and type(isfolder)=="function"
local function Sanitize(n)return (tostring(n):gsub("[^%w%-_ ]",""):gsub("^%s+",""):gsub("%s+$",""))end local function Ensure()
		if not Lib.HasFS then return false end
		pcall(function ()local cur="" for seg in tostring(Lib.ConfigFolder):gmatch("[^/\\]+")do cur=(cur=="")and seg or (cur.."/"..seg) if not isfolder(cur)then makefolder(cur)end end if not isfolder(Lib.ConfigFolder.."/configs")then makefolder(Lib.ConfigFolder.."/configs")end end)
		return true
end local function CPath(n)return Lib.ConfigFolder.."/configs/"..n..".json"end function Lib:SerializeConfig()
		local data={}for idx,obj in pairs(self.Options)do
				if not (obj.Info and obj.Info.IgnoreConfig)and not tostring(idx):find("^__")then
						local t=obj.Type if t=="Toggle"or t=="Slider"or t=="Input"or t=="Segmented"then
								data[idx]={Type=t,Value=obj.Value}
						elseif t=="Range"then
								data[idx]={Type=t,Min=obj.Value.Min,Max=obj.Value.Max}
						elseif t=="Dropdown"then
								local v=obj.Value if obj.Info.Multi then
										local l={}for _,n in ipairs(obj.Values)do if v[n]then table.insert(l,n)end end v=l
								end data[idx]={Type=t,Value=v}
						elseif t=="ColorPicker"then
								data[idx]={Type=t,R=obj.Value.R,G=obj.Value.G,B=obj.Value.B,Transparency=obj.Transparency,Rainbow=obj.RainbowOn}
						elseif t=="KeyPicker"then
								data[idx]={Type=t,Key=KeyName(obj.Key),Mode=obj.Mode}
						end
				end
		end
		local win=self.MainWindow
		if win and win.BaseW and win.BaseH then
			data._WindowSize={Type="WindowSize",W=win.BaseW,H=win.BaseH,UserSized=win.UserSized==true}
		end
		return data
end function Lib:ApplyConfig(data)
		local prevApplying=self._applyingConfig
		self._applyingConfig=true
		local okErr,errMsg=pcall(function ()
		local function applyOne(idx,saved)
			if type(saved)~="table"then return end
			local obj=self.Options[idx]if obj and obj.Type==saved.Type then
				pcall(function ()local t=obj.Type if t=="Dropdown"then if saved.Value==nil and not obj.Info.AllowNull then return end obj:SetValue(saved.Value)elseif t=="Toggle"or t=="Slider"or t
				=="Input"or t=="Segmented"then obj:SetValue(saved.Value)elseif t=="Range"then obj:SetValue({Min=saved.Min,Max=saved.Max})elseif t=="ColorPicker"then obj:SetValue(Color3.
				new(saved.R,saved.G,saved.B),saved.Transparency)obj:SetRainbow(saved.Rainbow)elseif t=="KeyPicker"then obj:SetValue({Key=saved.Key,Mode=saved.Mode})end end)
			end
		end
		-- 1. Apply Theme FIRST so it doesn't overwrite custom AccentColor
		if data.Theme then applyOne("Theme",data.Theme)end
		-- 2. Apply AccentColor AFTER Theme
		if data.AccentColor then applyOne("AccentColor",data.AccentColor)end
		-- 3. Apply UiScale immediately (bypass 0.12s slider debounce)
		if data.UiScale and type(data.UiScale)=="table"and type(data.UiScale.Value)=="number"then
			applyOne("UiScale",data.UiScale)
			pcall(function ()self:SetScale(data.UiScale.Value/100)end)
		end
		-- 4. Apply Window size AFTER UiScale
		if data._WindowSize and type(data._WindowSize)=="table"then
			local saved=data._WindowSize
			local win=self.MainWindow
			if win and type(saved.W)=="number"and type(saved.H)=="number"then
				win.BaseW,win.BaseH,win.UserSized=saved.W,saved.H,saved.UserSized==true
				pcall(function ()win:_Fit()end)
			end
		end
		-- 5. Apply remaining options
		for idx,saved in pairs(data)do
			if idx~="Theme"and idx~="AccentColor"and idx~="UiScale"and idx~="_WindowSize"then
				applyOne(idx,saved)
			end
		end
		end)
		self._applyingConfig=prevApplying
		if not okErr then warn("[Aether] ApplyConfig error:",errMsg)end
end function Lib:ResetAll()
		for idx,obj in pairs(self.Options)do
				if obj._def~=nil and not (obj.Info and obj.Info.IgnoreConfig)and not tostring(idx):find("^__")then
						pcall(function ()if obj.Type=="ColorPicker"then obj:SetRainbow(false)obj:SetValue(obj._def)else obj:SetValue(obj._def)end end)
				end
		end
-- SECTION 7 - PERSISTENCE: CONFIGS, AUTOLOAD, PINS
end function Lib:SaveConfig(name)
		if not self.HasFS then return false,"Your executor has no file functions."end name=Sanitize(name or "")if name==""then return false,"Config name is empty."end Ensure()
		local ok,err=pcall(function ()writefile(CPath(name),HttpService:JSONEncode(self:SerializeConfig()))end)if not ok then return false,tostring(err)end return true
end function Lib:LoadConfig(name)
		if not self.HasFS then return false,"Your executor has no file functions."end name=Sanitize(name or "")
		local ok,content=pcall(function ()if isfile(CPath(name))then return readfile(CPath(name))end end)if not ok or not content then return false,"Config not found."end
		local dec,data=pcall(HttpService.JSONDecode,HttpService,content)if not dec or type(data)~="table"then return false,"Config file is corrupted."end self:ApplyConfig(data)return true
end function Lib:DeleteConfig(name)
		if not self.HasFS or type(delfile)~="function"then return false end name=Sanitize(name or "")return pcall(function ()if isfile(CPath(name))then delfile(CPath(name))end end)
end function Lib:ListConfigs()
		local out={}if not self.HasFS then return out end Ensure()local ok,files=pcall(listfiles,self.ConfigFolder.."/configs")if ok and files then
				for _,p in ipairs(files)do
						local n=tostring(p):match("([^/\\]+)%.json$")if n then table.insert(out,n)end
				end
		end table.sort(out)return out
end Lib.Pins={}do
		local PinCfg={Show=true,Lock=false,Size=40,Opacity=0.45}local PinPos={}local loaded,saveQueued=false,false local function PinFile()return Lib.ConfigFolder.."/pins.json"end
		local function ReadPins()
				if loaded then return end loaded=true if not Lib.HasFS then return end
				pcall(function ()if not isfile(PinFile())then return end local d=HttpService:JSONDecode(readfile(PinFile()))if type(d.cfg)=="table"then for k,v in pairs(PinCfg)do if type(d.
				cfg[k])==type(v)then PinCfg[k]=d.cfg[k]end end PinCfg.Size=math.clamp(PinCfg.Size,28,72)PinCfg.Opacity=math.clamp(PinCfg.Opacity,0.1,1)end if type(d.pins)==
				"table"then for id,p in pairs(d.pins)do if type(p)=="table"and tonumber(p.x)and tonumber(p.y)then PinPos[id]={x=tonumber(p.x),y=tonumber(p.y)}end end end end)
		end function Lib:_SavePins()
				if not self.HasFS or saveQueued then return end saveQueued=true
				task.delay(0.4,function ()saveQueued=false pcall(function ()Ensure()writefile(PinFile(),HttpService:JSONEncode({v=1,cfg=PinCfg,pins=PinPos}))end)end)
		end local function PinLabel(obj)
				return tostring((obj.Type=="KeyPicker"and obj.Title)or (obj.Info and obj.Info.Text)or obj.Index or "?")
		end local function PinOn(obj)
				if obj.Type=="KeyPicker"then return obj:GetState()end return obj.Value
		end local function PinFire(obj,down)
				if obj.Type=="KeyPicker"then
						if obj.Mode=="Hold"then obj:SetState(down)elseif obj.Mode=="Toggle"and down then obj:SetState(not obj.State)end
				elseif down then
						obj:SetValue(not obj.Value)
				end
		end function Lib:IsPinned(id)return id~=nil and PinPos[id]~=nil end function Lib:_BuildPin(id)
				local obj,pos=self.Options[id],PinPos[id]if not obj or not pos or self.Pins[id]then return end if obj.Type~="Toggle"and obj.Type~="KeyPicker"then return end
				local btn=New("TextButton",{Name="Pin_"..tostring(id),Text="",AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(pos.x,pos.y),
				Size=UDim2.fromOffset(PinCfg.Size,PinCfg.Size),BackgroundTransparency=0,BackgroundColor3=Lib.Theme.Surface,ZIndex=18,Visible=PinCfg.Show,Parent=self.Gui})
				Corner(btn,12)local st=Stroke(btn,"Accent",1.5,0.6)
				local lbl=New("TextLabel",{Text=Short(PinLabel(obj),14),TextSize=9,TextWrapped=true,TextTruncate=Enum.TextTruncate.AtEnd,Size=UDim2.new(1,-6,1,-6),
				Position=UDim2.fromOffset(3,3),ZIndex=19,TextColor3=Lib.Theme.SubText,Font=Lib.FontBold,Parent=btn})
				local dot=New("Frame",{Size=UDim2.fromOffset(6,6),Position=UDim2.new(1,-9,0,3),ZIndex=20,BackgroundColor3=Lib.Theme.Dim,Parent=btn})Corner(dot,3)
				self.Pins[id]={Obj=obj,Btn=btn,Stroke=st,Label=lbl,Dot=dot}local function Dragging()return Lib.Visible and not PinCfg.Lock end
				self:MakeDraggable(btn,btn,{Check=Dragging,OnTap=function ()Safe(PinFire,obj,true)Safe(PinFire,obj,false)end,OnEnd=function ()local g=Lib.Gui local c=btn.
				AbsolutePosition+btn.AbsoluteSize/2 local x=math.clamp((c.X-g.AbsolutePosition.X)/g.AbsoluteSize.X,0.02,0.98)local y=math.clamp((c.Y-g.AbsolutePosition.Y)/g.
				AbsoluteSize.Y,0.02,0.98)btn.Position=UDim2.fromScale(x,y)PinPos[id]={x=x,y=y}Lib:_SavePins()end,})
				btn.InputBegan:Connect(function (input)if Dragging()or not IsPress(input)then return end Safe(PinFire,obj,true)local c c=UIS.InputEnded:Connect(function (i)local fin=(i==input
				)or (input.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseButton1)if fin then c:Disconnect()Safe(PinFire,obj,false)end end)end)
		end function Lib:Pin(obj,silent)
				local id=obj and obj.Index if not id or (obj.Type~="Toggle"and obj.Type~="KeyPicker")then return false end ReadPins()if PinPos[id]then return true end local n=0
				for _ in pairs(PinPos)do n=n+1 end PinPos[id]={x=0.9,y=math.min(0.25+0.1*n,0.9)}self:_BuildPin(id)self:_SavePins()
				if not silent then self:Notify({Title="Pinned",Text=PinLabel(obj)..". Drag it while the menu is open.",Type="success",Duration=3})end return true
		end function Lib:Unpin(id)
				local p=self.Pins[id]if p then p.Btn:Destroy()self.Pins[id]=nil end PinPos[id]=nil self:_SavePins()
		end function Lib:_ApplyPins()
				for _,p in pairs(self.Pins)do
						p.Btn.Visible=PinCfg.Show p.Btn.Size=UDim2.fromOffset(PinCfg.Size,PinCfg.Size)p.Label.TextSize=math.max(8,math.floor(PinCfg.Size/4.4))
				end
		end function Lib:LoadPins()
				ReadPins()for id in pairs(PinPos)do self:_BuildPin(id)end self:_ApplyPins()
		end local acc=0
		Lib:Connect(RunService.RenderStepped,function (dt)acc=acc+dt if acc<0.1 then return end acc=0 local T=Lib.Theme for _,p in pairs(Lib.Pins)do local on=PinOn(p.Obj)and true or false
		local a=on and math.min(1,PinCfg.Opacity+0.35)or PinCfg.Opacity p.Btn.BackgroundTransparency=1-a p.Btn.BackgroundColor3=on and T.Accent or T.Surface p.Label.TextColor3=on and T.
		OnAccent or T.SubText p.Label.TextTransparency=1-math.min(1,a+0.3)p.Stroke.Transparency=on and 0.2 or 0.6 p.Dot.BackgroundColor3=on and T.Good or T.Dim end end)
		local pinMenu local function PinMenu()
				if pinMenu and pinMenu.Frame.Parent then return pinMenu end
				local f=Sink(New("Frame",{Visible=false,Size=UDim2.fromOffset(120,H(26)+6),BackgroundTransparency=0,ZIndex=80,Theme={BackgroundColor3="Surface"},Parent=Lib.Overlay}))
				Corner(f,6)Stroke(f,"Stroke",1,0)Pad(f,3,3,3,3)New("UIScale",{Scale=Lib.Scale,Parent=f})
				local b=New("TextButton",{Text="",TextSize=12,Size=UDim2.new(1,0,0,H(26)),ZIndex=81,Theme={TextColor3="SubText"},Parent=f})pinMenu={Frame=f,Btn=b}
				Press(b,function ()if pinMenu.Fn then pinMenu.Fn()end Lib:ClosePopup()end)return pinMenu
		end function Lib:_AttachPinMenu(btn,obj)
				local function Open(input)
						if not obj.Index then return end local m=PinMenu()local pinned=Lib:IsPinned(obj.Index)m.Btn.Text=pinned and "Unpin from screen"or "Pin to screen"
						m.Btn.TextColor3=pinned and Lib.Theme.Accent or Lib.Theme.SubText m.Fn=function ()if Lib:IsPinned(obj.Index)then Lib:Unpin(obj.Index)else Lib:Pin(obj)end end
						local pos=PlaceBelow(btn,120*Lib.Scale,(H(26)+6)*Lib.Scale,4,true,WinBounds())m.Frame.Position=UDim2.fromOffset(pos.X,pos.Y)m.Frame.UIScale.Scale=Lib.Scale m.Frame.Visible=true
						Lib:OpenPopup(m.Frame,function ()m.Frame.Visible=false end,btn)
				end btn.MouseButton2Click:Connect(function ()Open()end)
				btn.InputBegan:Connect(function (input)if input.UserInputType~=Enum.UserInputType.Touch then return end local held,c=true,nil c=UIS.InputEnded:Connect(function (i)if i==input then
				held=false c:Disconnect()end end)task.delay(0.45,function ()if not held then return end held=false Lib._PinHold=input UIS.InputEnded:Once(function ()task.delay(0.15,
				function ()Lib._PinHold=nil end)end)Open()end)end)
		end function Lib:BuildPinSettings(g)
				ReadPins()task.defer(function ()Lib:LoadPins()end)local function Changed()Lib:_ApplyPins()Lib:_SavePins()end
				g:AddToggle("__PinShow",{Text="Show pinned buttons",Default=PinCfg.Show,IgnoreConfig=true,Callback=function (v)PinCfg.Show=v Changed()end})
				g:AddToggle("__PinLock",{Text="Lock positions",Default=PinCfg.Lock,IgnoreConfig=true,Callback=function (v)PinCfg.Lock=v Changed()end})
				g:AddSlider("__PinSize",{Text="Button size",Min=28,Max=72,Default=PinCfg.Size,Rounding=0,IgnoreConfig=true,Callback=function (v)PinCfg.Size=v Changed()end})
				g:AddSlider("__PinOpacity",{Text="Idle opacity",Min=0.1,Max=1,Default=PinCfg.Opacity,Rounding=2,IgnoreConfig=true,Callback=function (v)PinCfg.Opacity=v Changed()end})
				g:AddButton({Text="Unpin all",DoubleClick=true,Func=function ()local ids={}for id in pairs(PinPos)do table.insert(ids,id)end for _,id in ipairs(ids)do Lib:Unpin(id)end end})
				g:AddLabel("Right-click (or long-press on mobile) a toggle or keybind to pin it. Drag pins while this menu is open.")
		end
end function Lib:ImportConfig(name,data)
		if not self.HasFS then return false,"Your executor has no file functions."end if type(data)~="table"then return false,"That isn't a valid config."end local clean,count={},0
		for k,v in pairs(data)do
				if type(k)=="string"and not k:find("^__")and type(v)=="table"and type(v.Type)=="string"then
						clean[k]=v count=count+1
				end
		end if count==0 then return false,"That config is empty."end name=Sanitize(name or ""):sub(1,40)if name==""then name="Imported"end local taken={}
		for _,n in ipairs(self:ListConfigs())do taken[n:lower()]=true end local final,i=name,2 while taken[final:lower()]do final=name.." "..i i=i+1 end Ensure()
		local ok,err=pcall(function ()writefile(CPath(final),HttpService:JSONEncode(clean))end)if not ok then return false,tostring(err)end
		pcall(function ()local dd=Lib.Options.__ConfigList if dd then dd:SetValues(Lib:ListConfigs())end end)return final
end STAGE.Lib__BuildConfigCard_1=function (self,chat,parent,cfg,order)
		local id=tostring(cfg.id or "")
		local card=New("Frame",{Name="ConfigCard",Size=UDim2.new(1,0,0,50),LayoutOrder=order,BackgroundTransparency=0.35,Theme={BackgroundColor3="Bg"},Parent=parent})Corner(card,6)
		New("Frame",{Size=UDim2.new(0,2,1,-10),Position=UDim2.fromOffset(5,5),Theme={BackgroundColor3="Accent"},Parent=card})
		New("TextLabel",{Text="CONFIG",TextSize=10,Size=UDim2.new(1,-86,0,13),Position=UDim2.fromOffset(14,5),TextXAlignment=LEFT,Theme={TextColor3="Dim"},Parent=card})
		New("TextLabel",{Text=Short(cfg.name or "Config",28),Font=Lib.FontBold,TextSize=12,Size=UDim2.new(1,-86,0,16),Position=UDim2.fromOffset(14,18),
		TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="Text"},Parent=card})
		local sub=New("TextLabel",{Text=tonumber(cfg.n)and (math.floor(cfg.n).." settings")or "Shared config",TextSize=10,Size=UDim2.new(1,-86,0,13),
		Position=UDim2.fromOffset(14,34),TextXAlignment=LEFT,TextTruncate=Enum.TextTruncate.AtEnd,Theme={TextColor3="SubText"},Parent=card})
		local btn=New("TextButton",{Text="Copy",Font=Lib.FontBold,TextSize=12,AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-8,0.5,0),Size=UDim2.fromOffset(58,
		28),BackgroundTransparency=0,Theme={BackgroundColor3="Accent",TextColor3="OnAccent"},Parent=card})
		Corner(btn,6)local busy,done=false,false
		Press(btn,function ()if busy or done then return end busy=true btn.Text="..."task.spawn(function ()local d=Decode(chat:_Do("/cfg",{id=id}))local data if d and d.ok and type(d.
		data)=="string"and #d.data<=60000 then local dec,t=pcall(HttpService.JSONDecode,HttpService,d.data)if dec and type(t)=="table"then data=t end end if not btn.Parent then return end if
		not data then busy=false btn.Text=(d and d.error=="expired")and "Expired"or "Retry"Lib:Notify({Title="Config",Text=(d and d.error=="expired")and "That config has expired."or ((d and
		d.error)or "Couldn't fetch that config."),Type="error"})return end if Lib.HasFS then local saved,err=Lib:ImportConfig(d.name or cfg.name,data)if saved then done=true btn.Text="Saved"
		sub.Text="Saved as "..saved Lib:Notify({Title="Config",Text="Added «"..saved.."» to your configs.",Type="success"})else busy=false btn.Text="Retry"Lib:Notify({Title="Config",
		Text=err or "Couldn't save it.",Type="error"})end elseif type(setclipboard)=="function"then setclipboard(HttpService:JSONEncode(data))done=true btn.Text="Copied"Lib:Notify({Title=
		"Config",Text="No file access, so it was copied as text. Paste it under Configs > Import.",Type="info",Duration=5})else busy=false btn.Text="Retry"Lib:Notify({Title="Config",
		Text="Your executor can neither save files nor copy text.",Type="error"})end end)end)
		Lib:AddTooltip(card,"Copy adds it to your saved configs. It doesn't apply it.")
end Lib._BuildConfigCard=STAGE.Lib__BuildConfigCard_1 function Lib:SetAutoload(name)
		if not self.HasFS then return false end Ensure()return pcall(function ()writefile(self.ConfigFolder.."/autoload.txt",Sanitize(name or ""))end)
end function Lib:GetAutoload()
		if not self.HasFS then return nil end local ok,c=pcall(function ()local p=self.ConfigFolder.."/autoload.txt"if isfile(p)then return readfile(p)end end)
		if ok and c and c~=""then return c end
end STAGE.Lib_LoadAutoload_1=function (self)
		local name=self:GetAutoload()if not name then return false end local ok=self:LoadConfig(name)if ok then self:Notify({Title="Config",Text="Autoloaded "..name,Type="success"})end return ok
end Lib.LoadAutoload=STAGE.Lib_LoadAutoload_1
-- SECTION 8 - SETTINGS TAB BUILDER (base) + UNLOAD
Lib.Presets={Blue=Color3.fromRGB(116,148,242),Teal=Color3.fromRGB(86,182,170),Violet=Color3.fromRGB(139,92,246),Rose=Color3.fromRGB(232,110,140),
Amber=Color3.fromRGB(226,170,80),Red=Color3.fromRGB(224,96,104),Green=Color3.fromRGB(92,184,128),Mono=Color3.fromRGB(200,202,210),}
STAGE.Lib_BuildSettingsTab_1=function (self,window)
		local tab=window:AddTab("Settings","settings")local ui=tab:AddSubTab("Interface")local menu=ui:AddLeftGroupbox("Menu",{Icon="layout-panel-left"})
		menu:AddLabel("Menu keybind"):AddKeyPicker("MenuKey",{Default=Lib.ToggleKey.Name,Mode="Always",ChangedCallback=function (k)Lib.ToggleKey=(typeof(k)==
		"EnumItem"and k.EnumType==Enum.KeyCode)and k or Enum.KeyCode.Unknown end})
		menu:AddLabel("Minimize keybind"):AddKeyPicker("MinimizeKey",{Default=(Lib.MinimizeKey and Lib.MinimizeKey~=Enum.KeyCode.Unknown)and Lib.MinimizeKey.Name or "None",Mode="Always",ChangedCallback=function (k)Lib.MinimizeKey=(typeof(k)==
		"EnumItem"and k.EnumType==Enum.KeyCode)and k or Enum.KeyCode.Unknown end})
		menu:AddToggle("NotifyOn",{Text="Notifications",Default=true,Callback=function (v)Lib.NotifyEnabled=v end})
		menu:AddSlider("NotifyScale",{Text="Notification size",Min=60,Max=150,Default=math.floor((tonumber(Lib.NotifyScale)or 1)*100+0.5),Suffix="%",Tooltip="Adjusts the size of pop-up notifications",Callback=function (v)
			Lib.NotifyScale=Clamp((tonumber(v)or 100)/100,0.6,1.5)
			if Lib._LayoutToasts then pcall(Lib._LayoutToasts)end
		end})
		menu:AddToggle("HideName",{Text="Hide my name",Default=false,Callback=function (v)window:SetNameHidden(v)end})
		menu:AddToggle("SmoothDrag",{Text="Smooth drag",Tooltip="Adds gentle glide when dragging (turn off for zero-latency 1:1 dragging)",Default=false,Callback=function (v)Lib.SmoothDrag=(v==true)end})
		local function applyPillVisibility(on)
			Lib.ShowPill=(on==true)
			local useMobile=(Lib.Touch or Lib.ForceMobileToggle)==true
			if on then
				if useMobile then
					local mb=Lib:CreateMobileButton()
					if mb then mb.Visible=true end
					if Lib.FloatingPill then Lib.FloatingPill.Visible=false end
				else
					local p=Lib:CreateFloatingPill()
					if p then p.Visible=true end
					if Lib.MobileButton then Lib.MobileButton.Visible=false end
				end
			else
				if Lib.FloatingPill then Lib.FloatingPill.Visible=false end
				if Lib.MobileButton then Lib.MobileButton.Visible=false end
			end
		end
		menu:AddToggle("ShowFloatingPill",{Text="Minimize pill",Tooltip="Shows the draggable button to reopen or minimize the menu. Keep this ON on mobile so you can reopen the menu.",Default=Lib.ShowPill~=false,Callback=function (v)
			if v then
				applyPillVisibility(true)
				return
			end
			local isMobileSide=(Lib.Touch or Lib.ForceMobileToggle)==true
			if isMobileSide and not Lib._applyingConfig and not Lib._pillWarnConfirmed then
				applyPillVisibility(true)
				Lib:Dialog({
					Title="Hide Minimize Pill?",
					Text="On mobile (or with Force mobile toggle ON), you don't have a keyboard shortcut. If you hide this button and close the menu, you won't be able to reopen it without re-running the script.",
					Buttons={
						{Text="Keep ON",Primary=true},
						{Text="Hide anyway",Callback=function ()
							Lib._pillWarnConfirmed=true
							applyPillVisibility(false)
							local opt=Lib.Options and Lib.Options.ShowFloatingPill
							if opt and opt.SetValue then pcall(opt.SetValue,opt,false)end
							Lib._pillWarnConfirmed=false
							Lib:Notify({Title="Minimize Pill Hidden",Text="Re-run the script if you close the menu without a keybind.",Type="warning",Duration=4})
						end},
					},
				})
				local opt=Lib.Options and Lib.Options.ShowFloatingPill
				if opt and opt.SetValue then
					Lib._pillWarnConfirmed=true
					pcall(opt.SetValue,opt,true)
					Lib._pillWarnConfirmed=false
				end
				return
			end
			applyPillVisibility(false)
		end})
		menu:AddToggle("ForceMobileToggle",{Text="Force mobile toggle",Tooltip="Always shows the draggable icon button instead of the desktop pill (useful on tablets with keyboards)",Default=false,Callback=function (v)
			Lib.ForceMobileToggle=(v==true)
			applyPillVisibility(Lib.ShowPill~=false)
		end})
		menu:AddSlider("PillSize",{Text="Pill size",Min=28,Max=64,Default=38,Suffix="px",Tooltip="Diameter of the floating pill when minimized/closed",Callback=function (v)Lib:SetPillSize(v)end})
		menu:AddDropdown("AnimMode",{Text="Animations",Values={"Full","Fast","Off"},Default=1,Callback=function (v)Lib.AnimMode=v or "Full"end})
		menu:AddSlider("AnimSpeed",{Text="Animation speed",Min=50,Max=200,Default=100,Suffix="%",Tooltip="Global speed multiplier for all UI animations",Callback=function (v)Lib.AnimSpeed=Clamp((tonumber(v)or 100)/100,0.5,2)end})
		menu:AddButton({Text="Replay intro",Icon="play",Tooltip="Replays the opening loader animation",Func=function ()Lib.Visible=true if window.PlayIntro then window:PlayIntro()end end})
		menu:AddButton({Text="Minimize window",Icon="minus",Func=function ()window:SetMinimized(true)end})
		menu:AddButtonRow({{Text="Re-dock panels",Func=function ()
			for _,p in pairs(Lib.Panels)do if p.Dock then p:Dock(true)end end
			for i=#Lib._Modals,1,-1 do
				local m=Lib._Modals[i]
				if not m or not m.Gui or not m.Gui.Parent then table.remove(Lib._Modals,i)
				elseif m.ResetPosition then pcall(m.ResetPosition,m,true)end
			end
			Lib:Notify({Title="Panels",Text="All panels and modals re-docked.",Type="success",Duration=2})
		end},{Text="Reset position",
		Func=function ()window:ResetPosition()end},})
		menu:AddDivider()
		menu:AddButton({Text="Reset all options",DoubleClick=true,Icon="rotate-ccw",Func=function ()Lib:ResetAll()Lib:Notify({Title="Options",Text="Everything is back to its default.",
		Type="success"})end})
		menu:AddButton({Text="Unload",Icon="power",Func=function ()Lib:Dialog({Title="Unload "..Lib.Name,Text="This removes the UI and stops everything it started.",
		Buttons={{Text="Cancel"},{Text="Unload",Primary=true,Callback=function ()Lib:Unload()end}}})end})
		local look=ui:AddRightGroupbox("Appearance",{Icon="palette"})
		look:AddDropdown("Theme",{Text="Theme",Values={"Dark","Midnight","Graphite","Mocha","Forest","Light","Glass"},Default=1,Callback=function (n)Lib:SetTheme(n)end})
		look:AddDropdown("__Preset",{Text="Accent preset",Values={"Blue","Teal","Violet","Rose","Amber","Red","Green","Mono"},Default=2,IgnoreConfig=true,
		Callback=function (n)if Lib.Presets[n]and Lib.Options.AccentColor then Lib.Options.AccentColor:SetValue(Lib.Presets[n])end end})
		look:AddLabel("Accent color"):AddColorPicker("AccentColor",{Default=Lib.Theme.Accent,Rainbow=false})Lib.Options.AccentColor:OnChanged(function (c)Lib:SetAccent(c)end)
		local pendingScale,pendingAt
		look:AddSlider("UiScale",{Text="UI size (applies on release)",Min=50,Max=150,Default=math.floor(Lib.Scale*100+0.5),Suffix="%",
		Tooltip="Sized automatically for your screen. Drag, then let go to apply.",Callback=function (v)pendingScale,pendingAt=v,os.clock()end})
		Lib:Connect(RunService.Heartbeat,function ()local sl=Lib.Options.UiScale if pendingScale and os.clock()-pendingAt>0.12 and not (sl and sl._drag)then local v=pendingScale pendingScale=
		nil Lib:SetScale(v/100)end end)
		look:AddButton({Text="Auto fit to my screen",Icon="maximize",Func=function ()Lib.UserScaled,window.UserSized=false,false window:AutoFit(true)end})
		look:AddSlider("WinOpacity",{Text="UI transparency",Min=0,Max=60,Default=0,Suffix="%",Callback=function (v)window:SetTransparency(v/100)end})
		look:AddToggle("LockWindow",{Text="Lock window position",Default=false,Callback=function (v)window:SetLocked(v)end})
		look:AddSlider("PtrOffset",{Text="Cursor offset (Y)",Min=-80,Max=80,Default=0,Suffix="px",IgnoreConfig=true,
		Tooltip="Only if clicks land away from your cursor. It auto-calibrates, this is a manual override.",Callback=function (v)Lib.PtrShift=Vector2.new(0,v)end})
	local cfgTab=tab:AddSubTab("Configs")
		local share=cfgTab:AddRightGroupbox("Share",{Icon="clipboard"})share:AddInput("__ImportText",{Text="Paste a config here",Placeholder="{...}",IgnoreConfig=true,MaxLength=100000})
		share:AddButton({Text="Import from text",Func=function ()local ok,data=pcall(HttpService.JSONDecode,HttpService,Lib.Options.__ImportText.Value)if ok and type(data)=="table"then
		Lib:ApplyConfig(data)Lib:Notify({Title="Config",Text="Imported.",Type="success"})else Lib:Notify({Title="Config",Text="That isn't a valid config.",Type="error"})end end})
		share:AddButton({Text="Copy current config",Func=function ()Copy(HttpService:JSONEncode(Lib:SerializeConfig()),"Config copied to clipboard")end})
		Lib:BuildPinSettings(cfgTab:AddRightGroupbox("Pinned buttons",{Icon="pin"}))local cfg=cfgTab:AddLeftGroupbox("Configuration",{Icon="save"})if not Lib.HasFS then
				cfg:AddCallout("Your executor doesn't expose file functions, so saving configs is disabled. Copy/paste still works.","warn")
				return tab
		end cfg:AddInput("__ConfigName",{Text="Config name",Placeholder="my config",IgnoreConfig=true})
		cfg:AddDropdown("__ConfigList",{Text="Saved configs",Values=Lib:ListConfigs(),AllowNull=true,Placeholder="Pick a config",IgnoreConfig=true})local function Picked()
				local n=Lib.Options.__ConfigList.Value if not n then Lib:Notify({Text="Pick a config from the list first.",Type="warn"})end return n
		end local function Refresh()Lib.Options.__ConfigList:SetValues(Lib:ListConfigs())end
		cfg:AddButton({Text="Create config",Icon="plus",Func=function ()local n=Sanitize(Lib.Options.__ConfigName.Value)local ok,err=Lib:SaveConfig(n)if ok then Lib:Notify({Title=
		"Config",Text="Saved "..n,Type="success"})Refresh()Lib.Options.__ConfigList:SetValue(n,true)else Lib:Notify({Title="Config",Text=err or "Could not save.",
		Type="error"})end end})
		local act=cfgTab:AddRightGroupbox("Actions",{Icon="folder-open"})
		act:AddButton({Text="Load selected",Func=function ()local n=Picked()if not n then return end local ok,err=Lib:LoadConfig(n)Lib:Notify({Title="Config",
		Text=ok and ("Loaded "..n)or err,Type=ok and "success"or "error"})end})
		act:AddButton({Text="Overwrite selected",DoubleClick=true,Func=function ()local n=Picked()if not n then return end local ok,err=Lib:SaveConfig(n)Lib:Notify({Title="Config",
		Text=ok and ("Overwrote "..n)or err,Type=ok and "success"or "error"})end})
		act:AddButton({Text="Delete selected",DoubleClick=true,Func=function ()local n=Picked()if not n then return end Lib:DeleteConfig(n)Refresh()Lib.Options.__ConfigList:SetValue(nil,true)end})
		act:AddButton({Text="Refresh list",Func=Refresh})act:AddDivider()local autoLabel=act:AddLabel("Autoload: "..(Lib:GetAutoload()or "none"))
		act:AddButton({Text="Set selected as autoload",Func=function ()local n=Picked()if not n then return end Lib:SetAutoload(n)autoLabel:SetText("Autoload: "..n)Lib:Notify({Title=
		"Config",Text="Autoload set to "..n,Type="success"})end})
		act:AddButton({Text="Clear autoload",Func=function ()Lib:SetAutoload("")autoLabel:SetText("Autoload: none")Lib:Notify({Title="Config",Text="Autoload cleared.",Type="success"})end})
		return tab
end Lib.BuildSettingsTab=STAGE.Lib_BuildSettingsTab_1 local function ExecutorName()
		local ok,n,v=pcall(function ()if identifyexecutor then return identifyexecutor()end end)if ok and n then return tostring(n)..(v and (" "..tostring(v))or "")end return "Unknown"
end local function PlatformName()
		if Lib.Touch then return "Mobile"end if UIS.GamepadEnabled and not UIS.KeyboardEnabled then return "Console"end return "PC"
end local function HopServer(small)
		Lib:Notify({Title="Server",Text="Looking for a server...",Type="info",Duration=2.5})
		task.spawn(function ()local url=string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100",game.PlaceId,small and "Asc"or "Desc")local body=Fetch(url)local ok
		,data=pcall(function ()return HttpService:JSONDecode(body or "")end)if not ok or type(data)~="table"or type(data.data)~="table"then Lib:Notify({Title="Server",
		Text="Couldn't read the server list.",Type="error"})return end local pool={}for _,s in ipairs(data.data)do if s.id~=game.JobId and s.playing and s.maxPlayers and s.playing<s.
		maxPlayers-1 and (not small or s.playing>0)then table.insert(pool,s)end end if #pool==0 then Lib:Notify({Title="Server",Text="No other servers found.",
		Type="warn"})return end local pick=pool[math.random(1,math.min(#pool,10))]Lib:JoinServer(game.PlaceId,pick.id,"a server with "..pick.playing.." players")end)
end function Lib:_BuildProfile(window)
		local tab=window:AddTab("Profile","user",true)local acc=tab:AddSubTab("Account")local me=acc:AddLeftGroupbox("Account",{Icon="user"})me:AddAvatar3D(160)
		local stDisp=me:AddStat(nil,{Text="Display name",Default=window.NameHidden and "Hidden"or LocalPlayer.DisplayName})
		local stUser=me:AddStat(nil,{Text="Username",Default=window.NameHidden and "@hidden"or ("@"..LocalPlayer.Name)})
		local stId=me:AddStat(nil,{Text="User ID",Default=window.NameHidden and "Hidden"or tostring(LocalPlayer.UserId)})
		window._ProfileStats={Display=stDisp,User=stUser,Id=stId}me:AddStat(nil,{Text="Account age",Default=LocalPlayer.AccountAge.." days"})
		me:AddStat(nil,{Text="Membership",Default=LocalPlayer.MembershipType.Name})local teamStat=me:AddStat(nil,{Text="Team",Default=LocalPlayer.Team and LocalPlayer.Team.Name or "None"})
		me:AddButtonRow({{Text="Copy username",Func=function ()Copy(LocalPlayer.Name,"Username")end},{Text="Copy user ID",Func=function ()Copy(tostring(LocalPlayer.UserId),"User ID")end},})
		local ses=acc:AddRightGroupbox("Session",{Icon="activity"})ses:AddStat(nil,{Text="Executor",Default=ExecutorName()})ses:AddStat(nil,{Text="Platform",Default=PlatformName()})
		local sTime=ses:AddStat(nil,{Text="Session",Default="0m 00s"})local sFps=ses:AddStat(nil,{Text="FPS",Default="-"})local sPing=ses:AddStat(nil,{Text="Ping",Default="-"})ses:AddDivider()
		ses:AddToggle("BuiltInAntiAFK",{Text="Anti AFK",Default=false,Tooltip="Stops Roblox from kicking you for idling."})do
				local ok,VU=pcall(function ()return Svc("VirtualUser")end)if ok and VU then
						Lib:Connect(LocalPlayer.Idled,function ()if Lib.Flags.BuiltInAntiAFK then pcall(function ()VU:CaptureController()VU:ClickButton2(Vector2.new())end)end end)
				end
		end if type(setfpscap)=="function"then
				ses:AddSlider("FpsCap",{Text="FPS cap (0 = unlimited)",Min=0,Max=240,Default=0,Callback=function (v)pcall(setfpscap,v)end})
		end
		local lic=acc:AddRightGroupbox("License",{Icon="key-round"})
		local function readKeyInfo()
			local ki=getgenv and getgenv().ZENTH_KEY_INFO
			if type(ki)=="table" then return ki end
			return nil
		end
		local function maskKey(k)
			k=tostring(k or "")
			if #k<=8 then return (k=="" and "-" or "••••") end
			local pfx=k:match("^([^%-]+)")or k:sub(1,4)
			local sfx=k:sub(-4)
			return pfx.."-••••-"..sfx
		end
		local function formatKeyStatus(ki)
			if not ki then return "Local / Dev",Lib.Theme.SubText end
			if ki.expiresAt==nil then return "Lifetime",Lib.Theme.Good end
			local rem=tonumber(ki.expiresAt)-os.time()
			if rem<=0 then return "Expired",Lib.Theme.Bad end
			if rem>=86400 then
				local d=math.floor(rem/86400)
				local h=math.floor((rem%86400)/3600)
				return string.format("%dd %dh left",d,h),Lib.Theme.Good
			elseif rem>=3600 then
				local h=math.floor(rem/3600)
				local m=math.floor((rem%3600)/60)
				return string.format("%dh %dm left",h,m),rem<7200 and Lib.Theme.Warn or Lib.Theme.Good
			else
				return string.format("%dm %ds left",math.floor(rem/60),rem%60),Lib.Theme.Warn
			end
		end
		local kInit=readKeyInfo()
		local kTierTxt=(kInit and kInit.tier=="premium" and "Premium")or (kInit and "Free")or "Unverified"
		local kTierCol=(kInit and kInit.tier=="premium" and Lib.Theme.Accent)or (kInit and Lib.Theme.Warn)or Lib.Theme.Dim
		local kStatTxt,kStatCol=formatKeyStatus(kInit)
		local licTier=lic:AddStat(nil,{Text="Tier",Default=kTierTxt})
		local licStat=lic:AddStat(nil,{Text="Status",Default=kStatTxt})
		local licCode=lic:AddStat(nil,{Text="Key",Default=kInit and maskKey(kInit.code)or "-"})
		pcall(function ()licTier:SetValue(kTierTxt,kTierCol)licStat:SetValue(kStatTxt,kStatCol)end)
		lic:AddButton({Text="Change Key",Icon="key-round",Tooltip="Clears your saved key (Zenth/key.txt) and closes Zenth so you can enter a new key",Func=function ()
			Lib:Dialog({
				Title="Change Key",
				Text="This removes your saved key (Zenth/key.txt) and closes Zenth. Re-run the loader afterwards to enter a new key.",
				Buttons={
					{Text="Cancel"},
					{Text="Change Key",Primary=true,Callback=function ()
						if delfile and isfile and isfile("Zenth/key.txt") then pcall(delfile,"Zenth/key.txt") end
						if getgenv then getgenv().ZENTH_KEY_INFO=nil end
						Lib:Notify({Title="Key Cleared",Text="Re-run the loader to enter a new key.",Type="info",Duration=3})
						task.delay(0.25,function ()if not Lib.Unloaded then Lib:Unload()end end)
					end},
				},
			})
		end})
		local srv=tab:AddSubTab("Server")local game_=srv:AddLeftGroupbox("Game",{Icon="gamepad-2"})local gName=game_:AddStat(nil,{Text="Game",Default="Loading..."})
		task.spawn(function ()local ok,r=pcall(function ()return Market:GetProductInfo(game.PlaceId).Name end)gName:SetValue(ok and Short(r,26)or "Unknown")end)
		game_:AddStat(nil,{Text="Place ID",Default=tostring(game.PlaceId)})game_:AddStat(nil,{Text="Job ID",Default=Short(game.JobId~=""and game.JobId or "Studio",14)})
		local gPlayers=game_:AddStat(nil,{Text="Players",Default="-"})local gUp=game_:AddStat(nil,{Text="Server uptime",Default="-"})
		game_:AddButtonRow({{Text="Copy PlaceId",Func=function ()Copy(tostring(game.PlaceId),"PlaceId")end},{Text="Copy JobId",Func=function ()Copy(tostring(game.JobId),"JobId")end},})
		game_:AddButton({Text="Copy join script",Icon="terminal",Func=function ()Copy(string.format("game:GetService('TeleportService'):TeleportToPlaceInstance(%d, '%s', game.Players.LocalPlayer)",
		game.PlaceId,game.JobId),"Join script")end})
		local act=srv:AddRightGroupbox("Server actions",{Icon="server"})
		act:AddButton({Text="Rejoin this server",Icon="refresh-cw",Func=function ()Lib:Dialog({Title="Rejoin",Text="Rejoin this server?",Buttons={{Text="Cancel"},{Text="Rejoin",
		Primary=true,Callback=function ()pcall(function ()if #Players:GetPlayers()<=1 then Teleport:Teleport(game.PlaceId,LocalPlayer)else Teleport:TeleportToPlaceInstance(game.PlaceId,
		game.JobId,LocalPlayer)end end)end}}})end})
		act:AddButton({Text="Join a new server",Icon="shuffle",Func=function ()pcall(function ()Teleport:Teleport(game.PlaceId,LocalPlayer)end)end})
		act:AddButton({Text="Join smallest server",Icon="users",Func=function ()HopServer(true)end})
		act:AddButton({Text="Join busiest server",Icon="users-round",Func=function ()HopServer(false)end})act:AddDivider()
		act:AddCallout("Server hopping reads the public server list, so it needs an executor with HTTP access.","info")local clock=0
		Lib:Connect(RunService.Heartbeat,function (dt)clock=clock+dt if clock<0.5 then return end clock=0 if window.ActiveTab~=tab then return end sTime:SetValue(Clock(os.clock()-Lib.
		StartTime))sFps:SetValue(tostring(Lib.FPS),Lib.FPS>=50 and Lib.Theme.Good or (Lib.FPS>=30 and Lib.Theme.Warn or Lib.Theme.Bad))local p=Lib:GetPing()sPing:SetValue(p..
		" ms",p<=80 and Lib.Theme.Good or (p<=160 and Lib.Theme.Warn or Lib.Theme.Bad))teamStat:SetValue(LocalPlayer.Team and LocalPlayer.Team.Name or "None")gPlayers:SetValue(#Players:
		GetPlayers().." / "..Players.MaxPlayers)gUp:SetValue(Clock(workspace.DistributedGameTime))
		local ki=readKeyInfo()
		local kt=(ki and ki.tier=="premium" and "Premium")or (ki and "Free")or "Unverified"
		local kc=(ki and ki.tier=="premium" and Lib.Theme.Accent)or (ki and Lib.Theme.Warn)or Lib.Theme.Dim
		local ks,ksc=formatKeyStatus(ki)
		licTier:SetValue(kt,kc)licStat:SetValue(ks,ksc)licCode:SetValue(ki and maskKey(ki.code)or "-")end)
		return tab
end
function Lib:CreateKeyGate(opts)
	opts=type(opts)=="table" and opts or {}
	local parent=self.Overlay or self.Gui
	if not parent or not parent.Parent then return nil end
	pcall(InitIcons)

	local Lighting=Svc("Lighting")
	pcall(function ()
		for _,c in ipairs(Lighting:GetChildren())do
			if c:IsA("BlurEffect") and c.Name=="ZenthKeyBlur" then c:Destroy() end
		end
	end)
	local blurFx=Instance.new("BlurEffect")
	blurFx.Name="ZenthKeyBlur"
	blurFx.Size=0
	blurFx.Enabled=true
	blurFx.Parent=Lighting
	self._KeyBlur=blurFx

	local rawTitle=tostring(opts.Title or (self.Name or "Zenth"))
	local brandName=rawTitle:gsub("%s*Key System%s*$",""):gsub("%s*Key Portal%s*$","")
	if brandName=="" then brandName="Zenth" end
	local logoUri=opts.Logo
	local defaultKey=tostring(opts.DefaultKey or "")
	local closed=false
	local busy=false
	local accepted=false
	local dotConn=nil
	local vpConn=nil
	local sheenAlive=true
	local keyState="idle" -- "idle" | "checking" | "error" | "accepted"

	local accent=Lib.Theme.Accent or Color3.fromRGB(86,182,170)
	local colGood=Lib.Theme.Good or Color3.fromRGB(79,209,139)
	local colBad=Lib.Theme.Bad or Color3.fromRGB(224,96,104)
	local colWarn=Lib.Theme.Warn or Color3.fromRGB(226,170,80)
	local colIdleA=Color3.fromRGB(232,236,242)
	local colIdleB=Color3.fromRGB(162,170,182)
	local colIdleC=Color3.fromRGB(108,116,128)
	local colBgTop=Color3.fromRGB(26,31,38)
	local colBgMid=Color3.fromRGB(13,16,21)
	local colBgBot=Color3.fromRGB(6,8,11)
	local colInput=Color3.fromRGB(7,9,12)
	local colBtnDark=Color3.fromRGB(18,21,26)
	local colBtnDarkH=Color3.fromRGB(28,32,40)
	local colToast=Color3.fromRGB(20,23,29)

	local function lerp3(cA,cB,cC,t)
		t=Clamp(t,0,1)
		if t<=0.5 then return cA:Lerp(cB,t*2) end
		return cB:Lerp(cC,(t-0.5)*2)
	end

	-- Temporarily hide noisy game ScreenGuis in PlayerGui so HUD text does not clutter
	-- behind the Key Gate (BlurEffect only blurs the 3D world, never 2D ScreenGuis).
	-- Watch Enabled so self-updating HUDs like TargetHud cannot pop back up while open.
	local hiddenGuis={}
	local hiddenConns={}
	local restoringGuis=false
	local function suppressGui(g)
		if not g:IsA("ScreenGui") or g==self.Gui or g==self.Overlay then return end
		if not g.Enabled then return end
		g.Enabled=false
		table.insert(hiddenGuis,g)
		local c=g:GetPropertyChangedSignal("Enabled"):Connect(function ()
			if not closed and not restoringGuis and g.Enabled then
				g.Enabled=false
			end
		end)
		table.insert(hiddenConns,c)
	end
	pcall(function ()
		local pg=LocalPlayer and LocalPlayer:FindFirstChild("PlayerGui")
		if pg then
			for _,g in ipairs(pg:GetChildren())do suppressGui(g) end
		end
	end)
	self._KeyHiddenGuis=hiddenGuis
	self._KeyHiddenConns=hiddenConns
	local function restoreHiddenGuis()
		restoringGuis=true
		for _,c in ipairs(hiddenConns)do
			pcall(function ()c:Disconnect()end)
		end
		table.clear(hiddenConns)
		for _,g in ipairs(hiddenGuis)do
			if g and g.Parent then pcall(function ()g.Enabled=true end) end
		end
		table.clear(hiddenGuis)
		if self._KeyHiddenGuis==hiddenGuis then self._KeyHiddenGuis=nil end
		if self._KeyHiddenConns==hiddenConns then self._KeyHiddenConns=nil end
	end

	-- Detect low Roblox graphics (Quality 1-2 disables/weakens GPU BlurEffect)
	local lowGfx=false
	pcall(function ()
		local ql=UserSettings():GetService("UserGameSettings").SavedQualityLevel
		if ql==Enum.SavedQualitySetting.QualityLevel1 or ql==Enum.SavedQualitySetting.QualityLevel2 then
			lowGfx=true
		end
	end)

	-- Full-screen frosted backdrop using UIGradient + Transparency + Lighting.BlurEffect
	-- High graphics: translucent top lets creamy BlurEffect bokeh shine through.
	-- Quality 1-2 (no GPU blur in Roblox): richer velvety studio gradient hides blocky artifacts.
	local root=Sink(New("Frame",{
		Name="ZenthKeyGate",
		Size=UDim2.fromScale(1,1),
		BackgroundColor3=WHITE,
		BackgroundTransparency=1,
		BorderSizePixel=0,
		ZIndex=600,
		Parent=parent,
	}))
	local bgGrad=New("UIGradient",{
		Rotation=90,
		Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,Color3.fromRGB(32,37,46)),
			ColorSequenceKeypoint.new(0.46,Color3.fromRGB(16,19,25)),
			ColorSequenceKeypoint.new(1,Color3.fromRGB(8,10,13)),
		}),
		Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,lowGfx and 0.14 or 0.34),
			NumberSequenceKeypoint.new(0.48,lowGfx and 0.06 or 0.22),
			NumberSequenceKeypoint.new(1,lowGfx and 0.02 or 0.10),
		}),
		Parent=root,
	})

	-- Soft full-width top atmospheric tint (pure UIGradient + Transparency)
	local accentWash=New("Frame",{
		Name="AtmosphereWash",
		Size=UDim2.fromScale(1,1),
		BackgroundColor3=accent,
		BackgroundTransparency=1,
		BorderSizePixel=0,
		ZIndex=601,
		Parent=root,
	})
	New("UIGradient",{
		Rotation=90,
		Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,0.12),
			NumberSequenceKeypoint.new(0.36,0.62),
			NumberSequenceKeypoint.new(0.68,1),
			NumberSequenceKeypoint.new(1,1),
		}),
		Parent=accentWash,
	})

	-- Helper: springy press scale + optional hover scale
	local function wirePressScale(btn,scObj,pressS,hoverS)
		pressS=pressS or 0.95
		local hovering=false
		btn.MouseEnter:Connect(function ()
			hovering=true
			if hoverS and not closed then
				Tween(scObj,{Scale=hoverS},0.14,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
			end
		end)
		btn.MouseLeave:Connect(function ()
			hovering=false
			if not closed then
				Tween(scObj,{Scale=1},0.14,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
			end
		end)
		btn.MouseButton1Down:Connect(function ()
			if not closed then
				Tween(scObj,{Scale=pressS},0.07,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
			end
		end)
		btn.MouseButton1Up:Connect(function ()
			if not closed then
				Tween(scObj,{Scale=(hovering and hoverS) or 1},0.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
			end
		end)
	end

	-- Top-right minimal close button (hover rotate 90° + red tint + press scale)
	local closeBtn=New("TextButton",{
		Name="CloseKeyGate",
		Text="",
		AutoButtonColor=false,
		AnchorPoint=Vector2.new(1,0),
		Position=UDim2.new(1,-16,0,16),
		Size=UDim2.fromOffset(36,36),
		BackgroundColor3=colBtnDark,
		BackgroundTransparency=0.58,
		ZIndex=620,
		Parent=root,
	})
	Corner(closeBtn,18)
	local closeScale=New("UIScale",{Scale=1,Parent=closeBtn})
	local closeStroke=New("UIStroke",{
		Thickness=1,
		Color=WHITE,
		Transparency=0.86,
		ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
		Parent=closeBtn,
	})
	local closeIco=Lib.Icon("x",16,"SubText",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=621,Parent=closeBtn},"×")
	closeBtn.MouseEnter:Connect(function ()
		Tween(closeBtn,{BackgroundTransparency=0.22},0.12)
		Tween(closeStroke,{Color=colBad,Transparency=0.45},0.12)
		Tween(closeIco,{Rotation=90},0.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
		Tint(closeIco,colBad,0.12)
	end)
	closeBtn.MouseLeave:Connect(function ()
		Tween(closeBtn,{BackgroundTransparency=0.58},0.14)
		Tween(closeStroke,{Color=WHITE,Transparency=0.86},0.14)
		Tween(closeIco,{Rotation=0},0.20,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		Tint(closeIco,Lib.Theme.SubText,0.14)
	end)
	wirePressScale(closeBtn,closeScale,0.88,1.06)

	-- =========================================================================
	-- TOP FLOATING TOAST PILL (fixed padding + dynamic Lucide icons per kind!)
	-- =========================================================================
	local toastPill=New("Frame",{
		Name="KeyToastPill",
		AnchorPoint=Vector2.new(0.5,0),
		Position=UDim2.new(0.5,0,0,-52),
		Size=UDim2.new(0,0,0,32),
		AutomaticSize=Enum.AutomaticSize.X,
		BackgroundColor3=colToast,
		BackgroundTransparency=0.06,
		ZIndex=630,
		Parent=root,
	})
	Corner(toastPill,16)
	local toastScale=New("UIScale",{Scale=0.90,Parent=toastPill})
	local toastStroke=New("UIStroke",{
		Thickness=1,
		Color=WHITE,
		Transparency=0.82,
		ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
		Parent=toastPill,
	})
	-- Fixed symmetric horizontal padding (Pad signature is l, t, r, b!)
	Pad(toastPill,13,0,14,0)
	List(toastPill,7,Enum.FillDirection.Horizontal,Enum.HorizontalAlignment.Center,Enum.VerticalAlignment.Center)
	local toastIcoSlot=New("Frame",{
		Name="ToastIconSlot",
		Size=UDim2.fromOffset(14,14),
		BackgroundTransparency=1,
		LayoutOrder=1,
		ZIndex=631,
		Parent=toastPill,
	})
	local toastIcons={
		success=Lib.Icon("circle-check",14,"Good",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=632,Visible=true,Parent=toastIcoSlot},"✓"),
		error=Lib.Icon("circle-x",14,"Bad",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=632,Visible=false,Parent=toastIcoSlot},"!"),
		warn=Lib.Icon("triangle-alert",14,"Warn",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=632,Visible=false,Parent=toastIcoSlot},"!"),
		info=Lib.Icon("info",14,"Accent",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=632,Visible=false,Parent=toastIcoSlot},"i"),
	}
	local toastLbl=New("TextLabel",{
		Text="Link copied",
		Font=Lib.FontBold,
		TextSize=12,
		AutomaticSize=Enum.AutomaticSize.X,
		Size=UDim2.new(0,0,1,0),
		TextYAlignment=Enum.TextYAlignment.Center,
		LayoutOrder=2,
		ZIndex=631,
		Theme={TextColor3="Text"},
		Parent=toastPill,
	})
	local toastGen=0
	local function showToast(msg,kind)
		if closed or not toastPill.Parent then return end
		toastGen=toastGen+1
		local g=toastGen
		local k=(kind=="error" or kind=="warn" or kind=="info" or kind=="success") and kind or "success"
		local tc=(k=="error" and colBad)or (k=="warn" and colWarn)or (k=="info" and accent)or colGood
		for nm,ic in pairs(toastIcons)do
			ic.Visible=(nm==k)
			if nm==k then Tint(ic,tc,0.05) end
		end
		toastLbl.Text=tostring(msg or "")
		toastScale.Scale=0.86
		Tween(toastStroke,{Color=tc:Lerp(WHITE,0.55),Transparency=0.68},0.16)
		Tween(toastPill,{Position=UDim2.new(0.5,0,0,22)},0.30,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
		Tween(toastScale,{Scale=1},0.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
		task.delay(2.0,function ()
			if toastGen==g and not closed and toastPill.Parent then
				Tween(toastScale,{Scale=0.92},0.18,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
				Tween(toastPill,{Position=UDim2.new(0.5,0,0,-52)},0.22,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			end
		end)
	end

	-- Responsive centered stage (scales cleanly on phones & tablets)
	local stage=New("Frame",{
		Name="Stage",
		AnchorPoint=Vector2.new(0.5,0.5),
		Position=UDim2.new(0.5,0,0.5,20),
		Size=UDim2.fromOffset(440,400),
		BackgroundTransparency=1,
		ZIndex=602,
		Parent=root,
	})
	local stageScale=New("UIScale",{Scale=1,Parent=stage})
	local function fitStage()
		local vp=GetViewport()
		local s=Clamp(math.min((vp.X-28)/468,(vp.Y-28)/420,1),0.56,1)
		stageScale.Scale=s
		return s
	end
	fitStage()
	vpConn=parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function ()
		if not closed then fitStage() end
	end)

	-- =========================================================================
	-- PROCEDURAL FORGED KEY GRAPHIC (wide flush contiguous teeth + blade fade)
	-- =========================================================================
	local keyArt=New("Frame",{
		Name="KeyGraphic",
		AnchorPoint=Vector2.new(0.5,0),
		Position=UDim2.new(0.5,0,0,8),
		Size=UDim2.fromOffset(308,76),
		BackgroundTransparency=1,
		ZIndex=604,
		Parent=stage,
	})
	local keyScale=New("UIScale",{Scale=0.90,Parent=keyArt})

	-- Blade (horizontal machined shaft behind bow)
	local blade=New("Frame",{
		Name="Blade",
		Position=UDim2.fromOffset(64,19),
		Size=UDim2.fromOffset(238,25),
		BackgroundColor3=WHITE,
		BackgroundTransparency=0,
		BorderSizePixel=0,
		ZIndex=604,
		Parent=keyArt,
	})
	Corner(blade,4)
	local bladeGrad=New("UIGradient",{
		Rotation=0,
		Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,colIdleA),
			ColorSequenceKeypoint.new(0.52,colIdleB),
			ColorSequenceKeypoint.new(1,colIdleC),
		}),
		Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,0.02),
			NumberSequenceKeypoint.new(0.58,0.10),
			NumberSequenceKeypoint.new(0.84,0.34),
			NumberSequenceKeypoint.new(1,0.68),
		}),
		Parent=blade,
	})
	-- Subtle top bevel & horizontal groove along blade
	New("Frame",{
		Position=UDim2.fromOffset(4,1),
		Size=UDim2.new(1,-14,0,2),
		BackgroundColor3=WHITE,
		BackgroundTransparency=0.68,
		BorderSizePixel=0,
		ZIndex=605,
		Parent=blade,
	})
	New("Frame",{
		Position=UDim2.fromOffset(6,12),
		Size=UDim2.new(1,-18,0,1),
		BackgroundColor3=Color3.new(0,0,0),
		BackgroundTransparency=0.80,
		BorderSizePixel=0,
		ZIndex=605,
		Parent=blade,
	})

	-- Wide, flush, contiguous teeth (14 touching 15px blocks, 0px gap!)
	local TOOTH_COUNT=14
	local TOOTH_W=15
	local TOOTH_X0=76
	local TOOTH_Y0=42 -- 2px overlap into blade (bottom of blade is 44) = seamless join
	local DEFAULT_CUTS={14,18,16,8,19,14,12,17,15,20,16,13,9,6}
	local teeth={}
	local toothColorPair={colIdleA,colIdleB,colIdleC}
	for i=1,TOOTH_COUNT do
		local tx=TOOTH_X0+(i-1)*TOOTH_W
		local u=(i-0.5)/TOOTH_COUNT
		local tooth=New("Frame",{
			Name="Tooth"..i,
			AnchorPoint=Vector2.new(0,0),
			Position=UDim2.fromOffset(tx,TOOTH_Y0),
			Size=UDim2.fromOffset(TOOTH_W,0),
			BackgroundColor3=lerp3(colIdleA,colIdleB,colIdleC,u),
			BackgroundTransparency=Clamp(0.06+u*0.42,0,0.85),
			BorderSizePixel=0,
			ZIndex=604,
			Parent=keyArt,
		})
		Corner(tooth,2)
		teeth[i]=tooth
	end

	-- One-shot sheen sweep across blade
	local bladeSheen=New("Frame",{
		Size=UDim2.fromScale(1,1),
		BackgroundColor3=WHITE,
		BackgroundTransparency=0,
		BorderSizePixel=0,
		ZIndex=606,
		Parent=blade,
	})
	Corner(bladeSheen,4)
	local bsGrad=New("UIGradient",{
		Rotation=22,
		Offset=Vector2.new(-1.1,0),
		Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,1),
			NumberSequenceKeypoint.new(0.40,1),
			NumberSequenceKeypoint.new(0.50,0.30),
			NumberSequenceKeypoint.new(0.60,1),
			NumberSequenceKeypoint.new(1,1),
		}),
		Parent=bladeSheen,
	})
	local function sweepKeySheen()
		if closed or not bsGrad.Parent then return end
		bsGrad.Offset=Vector2.new(-1.1,0)
		TweenService:Create(bsGrad,TweenInfo.new(0.78,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Offset=Vector2.new(1.1,0)}):Play()
	end

	-- Key Bow (chunky rounded head on the left holding the clean Zenth emblem)
	local bow=New("Frame",{
		Name="Bow",
		Position=UDim2.fromOffset(4,1),
		Size=UDim2.fromOffset(72,72),
		BackgroundColor3=WHITE,
		BackgroundTransparency=0,
		BorderSizePixel=0,
		ZIndex=607,
		Parent=keyArt,
	})
	Corner(bow,18)
	local bowGrad=New("UIGradient",{
		Rotation=135,
		Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,colIdleA),
			ColorSequenceKeypoint.new(1,colIdleB),
		}),
		Parent=bow,
	})
	New("UIStroke",{
		Thickness=1,
		Color=WHITE,
		Transparency=0.55,
		ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
		Parent=bow,
	}):SetAttribute("curvedRim",true)
	do
		local rim=bow:FindFirstChildOfClass("UIStroke")
		if rim then
			New("UIGradient",{
				Rotation=90,
				Transparency=NumberSequence.new({
					NumberSequenceKeypoint.new(0,0.18),
					NumberSequenceKeypoint.new(0.45,0.68),
					NumberSequenceKeypoint.new(1,0.92),
				}),
				Parent=rim,
			})
		end
	end
	local hasLogo=type(logoUri)=="string" and logoUri~=""
	if hasLogo then
		local li=New("ImageLabel",{
			Name="Logo",
			AnchorPoint=Vector2.new(0.5,0.5),
			Position=UDim2.fromScale(0.5,0.5),
			Size=UDim2.fromOffset(44,44),
			BackgroundTransparency=1,
			Image=logoUri,
			ZIndex=608,
			Parent=bow,
		})
		Corner(li,11)
	else
		New("TextLabel",{
			Text=brandName:sub(1,1):upper(),
			Font=Lib.FontBold,
			TextSize=32,
			Size=UDim2.fromScale(1,1),
			TextXAlignment=CENTER,
			TextColor3=Color3.fromRGB(16,20,24),
			ZIndex=608,
			Parent=bow,
		})
	end

	local function applyKeyVisualState(stateName)
		keyState=stateName
		local cA,cB,cC,washCol,washTr
		if stateName=="checking" then
			cA=accent:Lerp(WHITE,0.34)
			cB=accent
			cC=accent:Lerp(Color3.fromRGB(18,38,40),0.48)
			washCol=accent
			washTr=0.80
			sweepKeySheen()
		elseif stateName=="error" then
			cA=colBad:Lerp(WHITE,0.22)
			cB=colBad
			cC=Color3.fromRGB(108,36,42)
			washCol=colBad
			washTr=0.82
		elseif stateName=="accepted" then
			cA=colGood:Lerp(WHITE,0.32)
			cB=colGood
			cC=Color3.fromRGB(32,102,64)
			washCol=colGood
			washTr=0.78
			sweepKeySheen()
		else
			cA=colIdleA
			cB=colIdleB
			cC=colIdleC
			washCol=accent
			washTr=0.89
		end
		toothColorPair={cA,cB,cC}
		bowGrad.Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,cA),
			ColorSequenceKeypoint.new(1,cB),
		})
		bladeGrad.Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,cA),
			ColorSequenceKeypoint.new(0.52,cB),
			ColorSequenceKeypoint.new(1,cC),
		})
		for i=1,TOOTH_COUNT do
			local u=(i-0.5)/TOOTH_COUNT
			Tween(teeth[i],{BackgroundColor3=lerp3(cA,cB,cC,u)},0.20,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		end
		Tween(accentWash,{BackgroundColor3=washCol,BackgroundTransparency=washTr},0.32)
	end

	local function updateTeeth(txt,stagger)
		local clean=tostring(txt or ""):gsub("%s+","")
		local n=#clean
		for i=1,TOOTH_COUNT do
			local u=(i-0.5)/TOOTH_COUNT
			local h
			if n>0 then
				-- Blend deterministic character-driven silhouette with full solid tooth width
				local b=string.byte(clean,((i-1)%n)+1)
				local b2=string.byte(clean,((i*3-1)%n)+1)
				h=7+((b*7+b2*13+i*11)%16) -- 7..22px deep solid block
				if i==TOOTH_COUNT then h=math.min(h,10) end
				if i==TOOTH_COUNT-1 then h=math.min(h,14) end
			else
				h=DEFAULT_CUTS[i] or 12
			end
			local tr=Clamp((n>0 and 0.04 or 0.14)+u*0.42,0,0.82)
			local function applyOne()
				if closed or not teeth[i] or not teeth[i].Parent then return end
				Tween(teeth[i],{
					Size=UDim2.fromOffset(TOOTH_W,h),
					BackgroundTransparency=tr,
				},stagger and 0.24 or 0.18,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
			end
			if stagger then
				task.delay((i-1)*0.015,applyOne)
			else
				applyOne()
			end
		end
	end

	-- Centered brand title + dynamic subtitle
	local titleLbl=New("TextLabel",{
		Name="BrandTitle",
		Text=brandName,
		Font=Lib.FontBold,
		TextSize=29,
		Position=UDim2.fromOffset(0,104),
		Size=UDim2.new(1,0,0,34),
		TextXAlignment=CENTER,
		TextColor3=WHITE,
		TextTransparency=1,
		ZIndex=604,
		Parent=stage,
	})
	local subLbl=New("TextLabel",{
		Name="Subtitle",
		Text="Key required",
		Font=Lib.Font,
		TextSize=13,
		Position=UDim2.fromOffset(0,139),
		Size=UDim2.new(1,0,0,20),
		TextXAlignment=CENTER,
		TextTransparency=1,
		ZIndex=604,
		Theme={TextColor3="SubText"},
		Parent=stage,
	})

	-- =========================================================================
	-- FORM AREA (fades cleanly on "You're in")
	-- =========================================================================
	local formWrap=New("Frame",{
		Name="FormWrap",
		AnchorPoint=Vector2.new(0.5,0),
		Position=UDim2.new(0.5,0,0,188),
		Size=UDim2.fromOffset(378,200),
		BackgroundTransparency=1,
		ZIndex=604,
		Parent=stage,
	})

	-- Recessed obsidian input pill with animated focus stroke + inline Paste
	local boxWrap=New("Frame",{
		Name="InputBox",
		Position=UDim2.fromOffset(0,0),
		Size=UDim2.new(1,0,0,46),
		BackgroundColor3=colInput,
		BackgroundTransparency=0.06,
		ZIndex=604,
		Parent=formWrap,
	})
	Corner(boxWrap,12)
	local boxStroke=New("UIStroke",{
		Thickness=1,
		Color=WHITE,
		Transparency=0.80,
		ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
		Parent=boxWrap,
	})
	local keyBox=New("TextBox",{
		Text=defaultKey,
		PlaceholderText="Paste your key",
		PlaceholderColor3=Lib.Theme.Dim,
		Font=Lib.FontBold,
		TextSize=13,
		ClearTextOnFocus=false,
		Position=UDim2.fromOffset(16,0),
		Size=UDim2.new(1,-98,1,0),
		TextXAlignment=LEFT,
		ZIndex=605,
		Theme={TextColor3="Text"},
		Parent=boxWrap,
	})

	local pasteBtn=New("TextButton",{
		Text="",
		AutoButtonColor=false,
		AnchorPoint=Vector2.new(1,0.5),
		Position=UDim2.new(1,-7,0.5,0),
		Size=UDim2.fromOffset(70,32),
		BackgroundColor3=colBtnDark,
		BackgroundTransparency=0.14,
		ZIndex=606,
		Parent=boxWrap,
	})
	Corner(pasteBtn,8)
	local pasteScale=New("UIScale",{Scale=1,Parent=pasteBtn})
	local pasteStroke=New("UIStroke",{
		Thickness=1,
		Color=WHITE,
		Transparency=0.86,
		ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
		Parent=pasteBtn,
	})
	local pasteIcoSlot=New("Frame",{
		AnchorPoint=Vector2.new(0,0.5),
		Position=UDim2.new(0,9,0.5,0),
		Size=UDim2.fromOffset(13,13),
		BackgroundTransparency=1,
		ZIndex=607,
		Parent=pasteBtn,
	})
	local pasteIco=Lib.Icon("clipboard",13,"SubText",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=607,Parent=pasteIcoSlot})
	local pasteOkIco=Lib.Icon("clipboard-check",13,"Good",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Visible=false,ZIndex=607,Parent=pasteIcoSlot},"✓")
	local pasteClrIco=Lib.Icon("x",13,"SubText",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Visible=false,ZIndex=607,Parent=pasteIcoSlot},"×")
	local pasteTxt=New("TextLabel",{
		Text="Paste",
		Font=Lib.FontBold,
		TextSize=11,
		Position=UDim2.fromOffset(26,0),
		Size=UDim2.new(1,-30,1,0),
		TextXAlignment=LEFT,
		ZIndex=607,
		Theme={TextColor3="Text"},
		Parent=pasteBtn,
	})
	local pasteConfirming=false
	local function syncPasteMode()
		if pasteConfirming then return end
		local hasTxt=(keyBox.Text:gsub("%s+","")~="")
		pasteIco.Visible=not hasTxt
		pasteOkIco.Visible=false
		pasteClrIco.Visible=hasTxt
		pasteTxt.Text=hasTxt and "Clear" or "Paste"
		pasteTxt.TextColor3=hasTxt and Lib.Theme.SubText or Lib.Theme.Text
	end
	pasteBtn.MouseEnter:Connect(function ()
		local hasTxt=(keyBox.Text:gsub("%s+","")~="") and not pasteConfirming
		Tween(pasteBtn,{BackgroundColor3=colBtnDarkH,BackgroundTransparency=0.04},0.12)
		Tween(pasteStroke,{Color=hasTxt and colBad or WHITE,Transparency=hasTxt and 0.62 or 0.72},0.12)
		if hasTxt then
			Tint(pasteClrIco,colBad,0.12)
			Tween(pasteTxt,{TextColor3=colBad:Lerp(WHITE,0.25)},0.12)
		else
			Tint(pasteIco,WHITE,0.12)
		end
	end)
	pasteBtn.MouseLeave:Connect(function ()
		Tween(pasteBtn,{BackgroundColor3=colBtnDark,BackgroundTransparency=0.14},0.14)
		Tween(pasteStroke,{Color=WHITE,Transparency=0.86},0.14)
		Tint(pasteIco,Lib.Theme.SubText,0.14)
		Tint(pasteClrIco,Lib.Theme.SubText,0.14)
		syncPasteMode()
	end)
	wirePressScale(pasteBtn,pasteScale,0.92,1.03)

	-- =========================================================================
	-- FULL-PILL ACTION BUTTONS: Get key (glass)  |  Redeem (sheen + spinner)
	-- =========================================================================
	local btnRow=New("Frame",{Position=UDim2.fromOffset(0,60),Size=UDim2.new(1,0,0,44),BackgroundTransparency=1,ZIndex=604,Parent=formWrap})

	local getKeyBtn=New("TextButton",{
		Text="",
		AutoButtonColor=false,
		Size=UDim2.new(0.45,-6,1,0),
		BackgroundColor3=colBtnDark,
		BackgroundTransparency=0.36,
		ZIndex=604,
		Parent=btnRow,
	})
	Corner(getKeyBtn,22)
	local gkScale=New("UIScale",{Scale=1,Parent=getKeyBtn})
	local gkStroke=New("UIStroke",{
		Thickness=1,
		Color=WHITE,
		Transparency=0.68,
		ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
		Parent=getKeyBtn,
	})
	New("UIGradient",{
		Rotation=90,
		Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,0.22),
			NumberSequenceKeypoint.new(0.55,0.62),
			NumberSequenceKeypoint.new(1,0.88),
		}),
		Parent=gkStroke,
	})
	local gkWrap=New("Frame",{
		AnchorPoint=Vector2.new(0.5,0.5),
		Position=UDim2.fromScale(0.5,0.5),
		Size=UDim2.new(0,0,1,0),
		AutomaticSize=Enum.AutomaticSize.X,
		BackgroundTransparency=1,
		ZIndex=605,
		Parent=getKeyBtn,
	})
	List(gkWrap,6,Enum.FillDirection.Horizontal,Enum.HorizontalAlignment.Center,Enum.VerticalAlignment.Center)
	local gkLbl=New("TextLabel",{
		Text="Get key",
		Font=Lib.FontBold,
		TextSize=13,
		AutomaticSize=Enum.AutomaticSize.X,
		Size=UDim2.new(0,0,1,0),
		TextColor3=WHITE,
		LayoutOrder=1,
		ZIndex=605,
		Parent=gkWrap,
	})
	local gkArrowSlot=New("Frame",{Size=UDim2.fromOffset(14,14),BackgroundTransparency=1,LayoutOrder=2,ZIndex=605,Parent=gkWrap})
	local gkArrow=Lib.Icon("arrow-up-right",14,"Text",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=605,Parent=gkArrowSlot},"↗")
	local gkCheck=Lib.Icon("check",14,"Good",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Visible=false,ZIndex=605,Parent=gkArrowSlot},"✓")
	local gkCopied=false
	getKeyBtn.MouseEnter:Connect(function ()
		if gkCopied then return end
		Tween(getKeyBtn,{BackgroundColor3=colBtnDarkH,BackgroundTransparency=0.18},0.12)
		Tween(gkStroke,{Transparency=0.42},0.12)
		Tween(gkArrow,{Position=UDim2.new(0.5,2,0.5,-2)},0.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
		Tint(gkArrow,accent:Lerp(WHITE,0.35),0.12)
	end)
	getKeyBtn.MouseLeave:Connect(function ()
		if gkCopied then return end
		Tween(getKeyBtn,{BackgroundColor3=colBtnDark,BackgroundTransparency=0.36},0.14)
		Tween(gkStroke,{Transparency=0.68},0.14)
		Tween(gkArrow,{Position=UDim2.fromScale(0.5,0.5)},0.14,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		Tint(gkArrow,WHITE,0.14)
	end)
	if AttachRipple then pcall(AttachRipple,getKeyBtn) end
	wirePressScale(getKeyBtn,gkScale,0.95,1.02)

	-- Soft ambient shadow under Redeem when active
	local rdShadow=New("Frame",{
		Name="RedeemShadow",
		AnchorPoint=Vector2.new(1,0),
		Position=UDim2.new(1,0,0,4),
		Size=UDim2.new(0.55,-6,1,0),
		BackgroundColor3=accent,
		BackgroundTransparency=1,
		BorderSizePixel=0,
		ZIndex=603,
		Parent=btnRow,
	})
	Corner(rdShadow,22)

	local redeemBtn=New("TextButton",{
		Text="",
		AutoButtonColor=false,
		AnchorPoint=Vector2.new(1,0),
		Position=UDim2.fromScale(1,0),
		Size=UDim2.new(0.55,-6,1,0),
		BackgroundColor3=WHITE,
		BackgroundTransparency=0.04,
		ClipsDescendants=true,
		ZIndex=604,
		Parent=btnRow,
	})
	Corner(redeemBtn,22)
	local rdScale=New("UIScale",{Scale=1,Parent=redeemBtn})
	local rdGrad=New("UIGradient",{
		Rotation=0,
		Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,Color3.fromRGB(52,58,66)),
			ColorSequenceKeypoint.new(1,Color3.fromRGB(34,38,44)),
		}),
		Parent=redeemBtn,
	})
	local rdStroke=New("UIStroke",{
		Thickness=1,
		Color=WHITE,
		Transparency=0.72,
		ApplyStrokeMode=Enum.ApplyStrokeMode.Border,
		Parent=redeemBtn,
	})
	New("UIGradient",{
		Rotation=90,
		Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,0.18),
			NumberSequenceKeypoint.new(0.55,0.62),
			NumberSequenceKeypoint.new(1,0.90),
		}),
		Parent=rdStroke,
	})
	-- Diagonal sheen glint sweeping across Redeem on ready/hover
	local rdSheen=New("Frame",{
		Size=UDim2.fromScale(1,1),
		BackgroundColor3=WHITE,
		BackgroundTransparency=0,
		BorderSizePixel=0,
		ZIndex=605,
		Parent=redeemBtn,
	})
	Corner(rdSheen,22)
	local rdSheenGrad=New("UIGradient",{
		Rotation=22,
		Offset=Vector2.new(-1.2,0),
		Transparency=NumberSequence.new({
			NumberSequenceKeypoint.new(0,1),
			NumberSequenceKeypoint.new(0.38,1),
			NumberSequenceKeypoint.new(0.50,0.48),
			NumberSequenceKeypoint.new(0.62,1),
			NumberSequenceKeypoint.new(1,1),
		}),
		Parent=rdSheen,
	})
	local function sweepRedeemSheen()
		if closed or not rdSheenGrad.Parent then return end
		rdSheenGrad.Offset=Vector2.new(-1.2,0)
		TweenService:Create(rdSheenGrad,TweenInfo.new(0.62,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Offset=Vector2.new(1.2,0)}):Play()
	end

	local rdContent=New("Frame",{
		AnchorPoint=Vector2.new(0.5,0.5),
		Position=UDim2.fromScale(0.5,0.5),
		Size=UDim2.new(0,0,1,0),
		AutomaticSize=Enum.AutomaticSize.X,
		BackgroundTransparency=1,
		ZIndex=606,
		Parent=redeemBtn,
	})
	List(rdContent,7,Enum.FillDirection.Horizontal,Enum.HorizontalAlignment.Center,Enum.VerticalAlignment.Center)
	local rdSpinSlot=New("Frame",{Size=UDim2.fromOffset(14,14),BackgroundTransparency=1,Visible=false,LayoutOrder=1,ZIndex=606,Parent=rdContent})
	local rdSpinner=Lib.Icon("loader-circle",14,"OnAccent",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=606,Parent=rdSpinSlot},"↻")
	local redeemLbl=New("TextLabel",{
		Text="Redeem",
		Font=Lib.FontBold,
		TextSize=13,
		AutomaticSize=Enum.AutomaticSize.X,
		Size=UDim2.new(0,0,1,0),
		TextXAlignment=CENTER,
		TextColor3=WHITE,
		TextTransparency=0.45,
		LayoutOrder=2,
		ZIndex=606,
		Parent=rdContent,
	})
	local wasReady=false
	redeemBtn.MouseEnter:Connect(function ()
		if wasReady and not busy and not accepted then
			sweepRedeemSheen()
			Tween(rdShadow,{BackgroundTransparency=0.72},0.16)
		end
	end)
	redeemBtn.MouseLeave:Connect(function ()
		Tween(rdShadow,{BackgroundTransparency=wasReady and 0.84 or 1},0.18)
	end)
	if AttachRipple then pcall(AttachRipple,redeemBtn) end
	wirePressScale(redeemBtn,rdScale,0.95,1.02)

	local function setRedeemGrad(c1,c2)
		rdGrad.Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,c1),
			ColorSequenceKeypoint.new(1,c2),
		})
	end

	local function syncRedeemReady()
		if busy or accepted then return end
		local hasText=(keyBox.Text:gsub("%s+","")~="")
		if hasText then
			setRedeemGrad(accent:Lerp(WHITE,0.78),accent:Lerp(Color3.fromRGB(28,118,112),0.14))
			Tween(redeemBtn,{BackgroundTransparency=0},0.16)
			Tween(rdStroke,{Transparency=0.35},0.16)
			Tween(rdShadow,{BackgroundColor3=accent,BackgroundTransparency=0.84},0.20)
			Tween(redeemLbl,{TextColor3=Color3.fromRGB(10,16,18),TextTransparency=0},0.16)
			if not wasReady then
				wasReady=true
				sweepRedeemSheen()
			end
		else
			wasReady=false
			setRedeemGrad(Color3.fromRGB(52,58,66),Color3.fromRGB(34,38,44))
			Tween(redeemBtn,{BackgroundTransparency=0.22},0.16)
			Tween(rdStroke,{Transparency=0.72},0.16)
			Tween(rdShadow,{BackgroundTransparency=1},0.18)
			Tween(redeemLbl,{TextColor3=WHITE,TextTransparency=0.48},0.16)
		end
	end

	-- Centered helper/status line with vertical-centered Lucide icon
	local statusRow=New("Frame",{
		AnchorPoint=Vector2.new(0.5,0),
		Position=UDim2.new(0.5,0,0,120),
		Size=UDim2.new(0,0,0,18),
		AutomaticSize=Enum.AutomaticSize.X,
		BackgroundTransparency=1,
		ZIndex=604,
		Parent=formWrap,
	})
	List(statusRow,6,Enum.FillDirection.Horizontal,Enum.HorizontalAlignment.Center,Enum.VerticalAlignment.Center)
	local stIcoSlot=New("Frame",{Size=UDim2.fromOffset(13,13),BackgroundTransparency=1,LayoutOrder=1,ZIndex=604,Parent=statusRow})
	local stIcons={
		info=Lib.Icon("info",13,"Dim",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=604,Visible=true,Parent=stIcoSlot},"i"),
		success=Lib.Icon("circle-check",13,"Good",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=604,Visible=false,Parent=stIcoSlot},"✓"),
		error=Lib.Icon("circle-x",13,"Bad",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=604,Visible=false,Parent=stIcoSlot},"!"),
		warn=Lib.Icon("triangle-alert",13,"Warn",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),ZIndex=604,Visible=false,Parent=stIcoSlot},"!"),
	}
	local statusLbl=New("TextLabel",{
		Text="Get a key, paste it in, then redeem.",
		Font=Lib.Font,
		TextSize=11,
		AutomaticSize=Enum.AutomaticSize.X,
		Size=UDim2.new(0,0,1,0),
		TextXAlignment=CENTER,
		TextYAlignment=Enum.TextYAlignment.Center,
		LayoutOrder=2,
		ZIndex=604,
		Theme={TextColor3="Dim"},
		Parent=statusRow,
	})

	-- =========================================================================
	-- JOIN THE DISCORD (pure text link — NO pill box, NO border, NO icon!)
	-- Hover brightens + center-out animated Accent underline; press scales down.
	-- =========================================================================
	local discBtn=New("TextButton",{
		Name="JoinDiscordLink",
		Text="",
		AutoButtonColor=false,
		AnchorPoint=Vector2.new(0.5,0),
		Position=UDim2.new(0.5,0,0,154),
		Size=UDim2.new(0,0,0,28),
		AutomaticSize=Enum.AutomaticSize.X,
		BackgroundTransparency=1,
		ZIndex=604,
		Parent=formWrap,
	})
	Pad(discBtn,6,0,6,0)
	local discScale=New("UIScale",{Scale=1,Parent=discBtn})
	local discLbl=New("TextLabel",{
		Text="Join the Discord",
		Font=Lib.FontBold,
		TextSize=12,
		AutomaticSize=Enum.AutomaticSize.X,
		Size=UDim2.new(0,0,1,0),
		TextXAlignment=CENTER,
		TextYAlignment=Enum.TextYAlignment.Center,
		TextColor3=WHITE,
		ZIndex=605,
		Parent=discBtn,
	})
	local discGrad=New("UIGradient",{
		Rotation=0,
		Offset=Vector2.new(-1,0),
		Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,Lib.Theme.SubText),
			ColorSequenceKeypoint.new(0.42,Lib.Theme.SubText),
			ColorSequenceKeypoint.new(0.50,WHITE),
			ColorSequenceKeypoint.new(0.58,Lib.Theme.SubText),
			ColorSequenceKeypoint.new(1,Lib.Theme.SubText),
		}),
		Parent=discLbl,
	})
	local discLine=New("Frame",{
		Name="HoverUnderline",
		AnchorPoint=Vector2.new(0.5,1),
		Position=UDim2.new(0.5,0,1,-3),
		Size=UDim2.new(0,0,0,1.5),
		BackgroundColor3=accent,
		BackgroundTransparency=0.1,
		BorderSizePixel=0,
		ZIndex=605,
		Parent=discBtn,
	})
	Corner(discLine,1)
	discBtn.MouseEnter:Connect(function ()
		discGrad.Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,Lib.Theme.Text),
			ColorSequenceKeypoint.new(0.40,Lib.Theme.Text),
			ColorSequenceKeypoint.new(0.50,WHITE),
			ColorSequenceKeypoint.new(0.60,Lib.Theme.Text),
			ColorSequenceKeypoint.new(1,Lib.Theme.Text),
		})
		discGrad.Offset=Vector2.new(-1,0)
		TweenService:Create(discGrad,TweenInfo.new(0.55,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Offset=Vector2.new(1,0)}):Play()
		Tween(discLine,{Size=UDim2.new(1,0,0,1.5),BackgroundTransparency=0.05},0.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
	end)
	discBtn.MouseLeave:Connect(function ()
		discGrad.Color=ColorSequence.new({
			ColorSequenceKeypoint.new(0,Lib.Theme.SubText),
			ColorSequenceKeypoint.new(1,Lib.Theme.SubText),
		})
		Tween(discLine,{Size=UDim2.new(0,0,0,1.5),BackgroundTransparency=0.4},0.16,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
	end)
	wirePressScale(discBtn,discScale,0.93,1.04)

	-- Keep keyboard clear on mobile!
	keyBox.Focused:Connect(function ()
		Tween(boxStroke,{Color=accent,Transparency=0.22,Thickness=1.25},0.14)
		if Lib.Touch then
			Tween(stage,{Position=UDim2.new(0.5,0,0.34,0)},0.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		end
	end)
	keyBox:GetPropertyChangedSignal("Text"):Connect(function ()
		updateTeeth(keyBox.Text,false)
		syncRedeemReady()
		syncPasteMode()
		if keyState=="error" and not busy then
			applyKeyVisualState("idle")
		end
	end)

	local function shakeError()
		task.spawn(function ()
			Tween(boxStroke,{Color=colBad,Transparency=0.12,Thickness=1.25},0.08)
			setRedeemGrad(colBad:Lerp(WHITE,0.32),colBad)
			Tween(rdShadow,{BackgroundColor3=colBad,BackgroundTransparency=0.80},0.10)
			for _,ox in ipairs({-9,9,-7,7,-4,4,0})do
				if closed or not keyArt.Parent then break end
				Tween(keyArt,{Position=UDim2.new(0.5,ox,0,8)},0.042,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
				Tween(boxWrap,{Position=UDim2.fromOffset(ox,0)},0.042,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
				Tween(btnRow,{Position=UDim2.fromOffset(ox*0.6,60)},0.042,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut)
				task.wait(0.042)
			end
			if keyArt.Parent then keyArt.Position=UDim2.new(0.5,0,0,8) end
			if boxWrap.Parent then boxWrap.Position=UDim2.fromOffset(0,0) end
			if btnRow.Parent then btnRow.Position=UDim2.fromOffset(0,60) end
			task.delay(0.75,function ()
				if not closed and boxStroke.Parent and keyState=="error" then
					Tween(boxStroke,{Color=WHITE,Transparency=0.80,Thickness=1},0.22)
					syncRedeemReady()
				end
			end)
		end)
	end

	local function stopDotAnim()
		if dotConn then dotConn:Disconnect() dotConn=nil end
	end

	local api={}
	function api:Toast(msg,kind)
		showToast(msg,kind)
	end
	function api:SetStatus(msg,kind)
		if not statusLbl or not statusLbl.Parent then return end
		local sMsg=tostring(msg or "")
		local k=(kind=="success" or kind=="error" or kind=="warn" or kind=="info") and kind or "info"
		local col=(k=="success" and colGood)or (k=="error" and colBad)or (k=="warn" and colWarn)or (kind=="info" and accent)or Lib.Theme.Dim
		for nm,ic in pairs(stIcons)do
			ic.Visible=(nm==k)
			if nm==k then Tint(ic,col,0.08) end
		end
		statusLbl.Text=sMsg
		statusLbl.TextColor3=col
		statusLbl.TextTransparency=0.55
		Tween(statusLbl,{TextTransparency=0},0.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		if sMsg:lower():find("copied",1,true) then
			showToast(sMsg:gsub("!.*$",""),kind or "success")
		end
	end
	function api:SetBusy(state)
		busy=state==true
		stopDotAnim()
		redeemBtn.Active=not busy
		if busy then
			applyKeyVisualState("checking")
			setRedeemGrad(accent:Lerp(WHITE,0.52),accent)
			Tween(redeemBtn,{BackgroundTransparency=0.04},0.14)
			Tween(rdShadow,{BackgroundColor3=accent,BackgroundTransparency=0.78},0.16)
			Tween(redeemLbl,{TextColor3=Color3.fromRGB(10,16,18),TextTransparency=0},0.14)
			rdSpinSlot.Visible=true
			Tint(rdSpinner,Color3.fromRGB(10,16,18),0.05)
			redeemLbl.Text="Verifying"
			local t0=os.clock()
			dotConn=RunService.Heartbeat:Connect(function ()
				if closed or not busy or not rdSpinner.Parent then stopDotAnim() return end
				rdSpinner.Rotation=((os.clock()-t0)*290)%360
			end)
		else
			rdSpinSlot.Visible=false
			rdSpinner.Rotation=0
			redeemLbl.Text="Redeem"
			syncRedeemReady()
		end
	end
	function api:Destroy()
		if closed then return end
		closed=true
		sheenAlive=false
		stopDotAnim()
		restoreHiddenGuis()
		if vpConn then pcall(function ()vpConn:Disconnect()end) vpConn=nil end
		if blurFx and blurFx.Parent then
			TweenService:Create(blurFx,TweenInfo.new(0.24,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Size=0}):Play()
			task.delay(0.26,function () pcall(function ()blurFx:Destroy()end) end)
		end
		if Lib._KeyBlur==blurFx then Lib._KeyBlur=nil end
		if root and root.Parent then
			Tween(stageScale,{Scale=stageScale.Scale*0.93},0.20,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			Tween(accentWash,{BackgroundTransparency=1},0.18)
			Tween(root,{BackgroundTransparency=1},0.24,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
			task.delay(0.26,function ()if root and root.Parent then pcall(function ()root:Destroy()end)end end)
		end
	end

	local function fadeFormAndShowSuccess(msg)
		accepted=true
		rdSpinSlot.Visible=false
		applyKeyVisualState("accepted")
		redeemLbl.Text="Key accepted"
		setRedeemGrad(colGood:Lerp(WHITE,0.45),colGood)
		Tween(rdShadow,{BackgroundColor3=colGood,BackgroundTransparency=0.72},0.16)
		Tween(redeemBtn,{BackgroundTransparency=0},0.15)
		Tween(redeemLbl,{TextColor3=Color3.fromRGB(8,18,14),TextTransparency=0},0.15)
		task.delay(0.28,function ()
			if closed or not stage.Parent then return end
			for _,d in ipairs(formWrap:GetDescendants())do
				if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
					Tween(d,{TextTransparency=1},0.22)
				end
				if d:IsA("ImageLabel") then Tween(d,{ImageTransparency=1},0.22) end
				if d:IsA("UIStroke") then Tween(d,{Transparency=1},0.18) end
				if d:IsA("Frame") or d:IsA("TextButton") then
					if d.BackgroundTransparency<1 then Tween(d,{BackgroundTransparency=1},0.20) end
				end
			end
			Tween(keyArt,{Position=UDim2.new(0.5,0,0,82)},0.44,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
			Tween(keyScale,{Scale=1.08},0.44,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
			Tween(titleLbl,{Position=UDim2.fromOffset(0,174)},0.44,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
			Tween(subLbl,{Position=UDim2.fromOffset(0,210)},0.44,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
			titleLbl.Text="You're in"
			local cleanSub=tostring(msg or "Loading the script")
				:gsub("%s*[—%-]+%s*Launching.*$","")
				:gsub("^Premium%s*·%s*","Premium · ")
				:gsub("^Free%s*·%s*","Free · ")
			subLbl.Text=cleanSub..". Loading the script"
			subLbl.TextColor3=colGood:Lerp(Lib.Theme.Text,0.35)
		end)
	end

	local function doVerify()
		if busy or closed or accepted then return end
		local key=tostring(keyBox.Text or ""):gsub("^%s+",""):gsub("%s+$","")
		if key=="" then
			applyKeyVisualState("error")
			api:SetStatus("Please paste your key first.","warn")
			shakeError()
			return
		end
		if type(opts.OnVerify)~="function" then
			api:SetStatus("No key server configured yet.","warn")
			return
		end
		api:SetBusy(true)
		api:SetStatus("Checking your key...","info")
		task.spawn(function ()
			local okCall,okRes,msg=pcall(opts.OnVerify,key)
			if closed then return end
			api:SetBusy(false)
			if okCall and okRes then
				fadeFormAndShowSuccess(msg)
				task.wait(1.05)
				api:Destroy()
				if type(opts.OnSuccess)=="function" then pcall(opts.OnSuccess,key,msg) end
			else
				applyKeyVisualState("error")
				shakeError()
				api:SetStatus(tostring(okCall and (msg or "That key doesn't exist. Check it or get a new one.") or okRes),"error")
			end
		end)
	end

	keyBox.FocusLost:Connect(function (enterPressed)
		if keyState~="error" then
			Tween(boxStroke,{Color=WHITE,Transparency=0.80,Thickness=1},0.16)
		end
		if Lib.Touch then
			Tween(stage,{Position=UDim2.new(0.5,0,0.5,0)},0.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
		end
		if enterPressed then doVerify() end
	end)
	pasteBtn.Activated:Connect(function ()
		local hasTxt=(keyBox.Text:gsub("%s+","")~="")
		if hasTxt and not pasteConfirming then
			keyBox.Text=""
			pasteScale.Scale=0.92
			Tween(pasteScale,{Scale=1},0.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
			syncPasteMode()
			return
		end
		local okC,clip=pcall(function ()if getclipboard then return getclipboard()end end)
		if okC and type(clip)=="string" and clip~="" then
			pasteConfirming=true
			keyBox.Text=clip:gsub("%s+","")
			pasteTxt.Text="Done"
			pasteTxt.TextColor3=colGood
			pasteIco.Visible=false
			pasteClrIco.Visible=false
			pasteOkIco.Visible=true
			Tint(pasteOkIco,colGood,0.06)
			Tween(pasteStroke,{Color=colGood,Transparency=0.50},0.14)
			pasteScale.Scale=1.06
			Tween(pasteScale,{Scale=1},0.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
			showToast("Pasted from clipboard","success")
			task.delay(1.15,function ()
				pasteConfirming=false
				if pasteTxt and pasteTxt.Parent then
					Tween(pasteStroke,{Color=WHITE,Transparency=0.86},0.18)
					syncPasteMode()
				end
			end)
		else
			showToast("Clipboard is empty","warn")
		end
	end)
	redeemBtn.Activated:Connect(doVerify)
	getKeyBtn.Activated:Connect(function ()
		if type(opts.OnGetFreeKey)=="function" then
			pcall(opts.OnGetFreeKey,api)
			if not closed and gkLbl.Parent then
				gkCopied=true
				gkArrow.Visible=false
				gkCheck.Visible=true
				gkLbl.Text="Copied"
				Tween(gkLbl,{TextColor3=colGood:Lerp(WHITE,0.22)},0.12)
				Tween(gkStroke,{Color=colGood,Transparency=0.45},0.14)
				Tween(getKeyBtn,{BackgroundTransparency=0.22},0.14)
				task.delay(1.35,function ()
					gkCopied=false
					if closed or not gkLbl.Parent then return end
					gkCheck.Visible=false
					gkArrow.Visible=true
					gkArrow.Position=UDim2.fromScale(0.5,0.5)
					Tint(gkArrow,WHITE,0.14)
					gkLbl.Text="Get key"
					Tween(gkLbl,{TextColor3=WHITE},0.14)
					Tween(gkStroke,{Color=WHITE,Transparency=0.68},0.16)
					Tween(getKeyBtn,{BackgroundColor3=colBtnDark,BackgroundTransparency=0.36},0.16)
				end)
			end
		else
			showToast("Free key URL not configured","warn")
		end
	end)
	discBtn.Activated:Connect(function ()
		Tween(discLine,{BackgroundColor3=WHITE},0.08)
		task.delay(0.18,function ()
			if discLine and discLine.Parent then Tween(discLine,{BackgroundColor3=accent},0.22) end
		end)
		if type(opts.OnBuyPremium)=="function" then
			pcall(opts.OnBuyPremium,api)
		else
			showToast("Discord link not configured","warn")
		end
	end)
	closeBtn.Activated:Connect(function ()
		api:Destroy()
		if type(opts.OnClose)=="function" then pcall(opts.OnClose) end
	end)

	-- Staggered entrance (stronger Lighting.BlurEffect + airy UIGradient scrim + teeth cascade)
	syncRedeemReady()
	syncPasteMode()
	TweenService:Create(blurFx,TweenInfo.new(0.45,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=38}):Play()
	Tween(root,{BackgroundTransparency=0},0.34,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
	Tween(accentWash,{BackgroundTransparency=0.84},0.48,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
	Tween(stage,{Position=UDim2.new(0.5,0,0.5,0)},0.40,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
	Tween(keyScale,{Scale=1},0.44,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
	task.delay(0.08,function ()
		if closed then return end
		updateTeeth(defaultKey,true)
		Tween(titleLbl,{TextTransparency=0},0.28,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
	end)
	task.delay(0.16,function ()
		if closed then return end
		Tween(subLbl,{TextTransparency=0},0.26,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
		Tween(formWrap,{Position=UDim2.new(0.5,0,0,174)},0.34,Enum.EasingStyle.Quint,Enum.EasingDirection.Out)
	end)
	task.delay(0.40,sweepKeySheen)

	-- Subtle periodic sheen sweep so the forged key stays alive while idle
	task.spawn(function ()
		while sheenAlive and not closed do
			task.wait(5.8)
			if sheenAlive and not closed and not busy then
				sweepKeySheen()
			end
		end
	end)

	if defaultKey~="" and opts.AutoVerify~=false and type(opts.OnVerify)=="function" then
		task.defer(doVerify)
	end
	return api
end
STAGE.Lib_Unload_1=function (self)
		if self.Unloaded then return end self.Unloaded=true self:ClosePopup()if self.OnUnload then Safe(self.OnUnload)end if self.ChatObj then self.ChatObj.Alive=false end
		for t,st in pairs(_ActiveSmoothDrags)do
			if type(st)=="table" then
				if st.conn then pcall(function ()st.conn:Disconnect()end)end
				if st.mc then pcall(function ()st.mc:Disconnect()end)end
				if st.ec then pcall(function ()st.ec:Disconnect()end)end
			else pcall(function ()st:Disconnect()end)end
			_ActiveSmoothDrags[t]=nil
		end
		for _,m in ipairs(self._Modals)do if m and m.Destroy then pcall(m.Destroy,m)end end self._Modals={}
		if self._KeyHiddenConns then for _,c in ipairs(self._KeyHiddenConns)do pcall(function ()c:Disconnect()end)end self._KeyHiddenConns=nil end if self._KeyHiddenGuis then for _,g in ipairs(self._KeyHiddenGuis)do if g and g.Parent then pcall(function ()g.Enabled=true end)end end self._KeyHiddenGuis=nil end if self._KeyBlur then pcall(function ()self._KeyBlur:Destroy()end)self._KeyBlur=nil end if self.Preview then self.Preview.Alive=false end for _,c in ipairs(self.Connections)do pcall(function ()c:Disconnect()end)end self.Connections={}self.Rainbows={}
		pcall(function ()self.Gui:Destroy()end)pcall(function ()self.Overlay:Destroy()end)pcall(function ()if self.ProbeGui then self.ProbeGui:Destroy()end end)
		if getgenv and getgenv().__AetherUI==self then getgenv().__AetherUI=nil end
end
Lib.Unload = STAGE.Lib_Unload_1
return Lib
end
local ZenthLib = LoadZenthLibrary()
assert(type(ZenthLib) == "table", "Zenth UI 库加载失败")
-- 不拉取远端图标包（避免 loadstring 远端代码）；关闭常驻悬浮胶囊（菜单键由适配层接管）。
ZenthLib.IconSources = {}
ZenthLib.ShowPill = false
local Library = (function()
-- XGS ⇄ Zenth UI (Aether slim) 适配层。
-- 上层功能代码只使用 Lib:CreateWindow / OnUnload / Unload / Notify / Flush / Options 门面，
-- 控件在 Flush() 时才真正落到 Zenth 窗口；Zenth 窗口(含设置页/滑条/下拉/取色器/按键框)由内嵌库提供。
local Input = game:GetService("UserInputService")
local Http = game:GetService("HttpService")
local Lib: {[string]: any} = { Options = {}, Toggles = {}, _hooks = {}, _tabs = {}, _unloaded = false }
local Tab, Group = {}, {}
Tab.__index, Group.__index = Tab, Group
local Z = ZenthLib

-- UI 实例属于执行器入口身份；从游戏线程进入的回调改写控件前切回入口身份。
local function withUI(callback, ...)
    local identity = Runtime and Runtime.WithUIIdentity
    if type(identity) == "function" then
        local results = table.pack(identity(callback, ...))
        return table.unpack(results, 1, results.n)
    end
    return pcall(callback, ...)
end

local function invoke(flag, callback, ...)
    if Lib._unloaded or type(callback) ~= "function" then return end
    local allowed, reason = Runtime.Game:allowed(flag, select(1, ...))
    local control = Lib.Options[flag]
    if not allowed then
        if control and control.Kind == "toggle" then control:SetValue(false, true) end
        Lib:Notify({Title = "新版适配", Description = reason, Time = 5})
        return
    end
    local ok, message = withUI(callback, ...)
    if not ok then
        Runtime.Game:issue(tostring(flag), message)
        if control and control.Kind == "toggle" then
            pcall(callback, false)
            control:SetValue(false, true)
        end
        Lib:Notify({Title = "操作已暂停", Description = tostring(message), Time = 5})
        warn("[XGS UI " .. tostring(flag) .. "] " .. tostring(message))
    end
end

-- Zenth KeyPicker 用缩写键名（RShift/MB1/MB2…），适配层对外沿用旧名（RightShift/M1B/M2B…）。
local KEY_SHORT = { LeftControl = "LCtrl", RightControl = "RCtrl", LeftShift = "LShift", RightShift = "RShift",
    LeftAlt = "LAlt", RightAlt = "RAlt", Return = "Enter", Backspace = "Bksp", Escape = "Esc", Insert = "Ins",
    Delete = "Del", PageUp = "PgUp", PageDown = "PgDn", CapsLock = "Caps", Zero = "0", One = "1", Two = "2",
    Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9" }
local KEY_FULL = {}
for full, short in pairs(KEY_SHORT) do KEY_FULL[short] = full end

local function toZenthKey(value)
    if value == nil or value == "None" or value == "Unknown" then return "None" end
    if value == "M1B" or value == "MouseButton1" then return "MB1" end
    if value == "M2B" or value == "MouseButton2" then return "MB2" end
    if value == "M3B" or value == "MouseButton3" then return "MB3" end
    return KEY_SHORT[value] or value
end

local function fromZenthKey(key)
    if key == nil then return "None" end
    if typeof(key) == "EnumItem" then
        local name = key.Name
        if key.EnumType == Enum.UserInputType then
            if name == "MouseButton1" then return "M1B" end
            if name == "MouseButton2" then return "M2B" end
            if name == "MouseButton3" then return "M3B" end
            return name
        end
        if key.EnumType == Enum.KeyCode and name == "Unknown" then return "None" end
        return name
    end
    key = tostring(key)
    if key == "None" then return "None" end
    if key == "MB1" then return "M1B" end
    if key == "MB2" then return "M2B" end
    if key == "MB3" then return "M3B" end
    return KEY_FULL[key] or key
end

local function keyName(value)
    if typeof(value) == "EnumItem" then value = fromZenthKey(value) end
    if value == "MB1" or value == "MouseButton1" then return "M1B" end
    if value == "MB2" or value == "MouseButton2" then return "M2B" end
    if value == "MB3" or value == "MouseButton3" then return "M3B" end
    return value or "None"
end

local function inputKey(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then return "M1B" end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then return "M2B" end
    if input.UserInputType == Enum.UserInputType.MouseButton3 then return "M3B" end
    return input.KeyCode.Name
end

local function normalize(object, value)
    if object.Kind == "key" then return keyName(value) end
    if object.Kind == "toggle" then return value == true end
    if object.Kind == "slider" then
        local number = tonumber(value)
        assert(number and number == number and math.abs(number) < math.huge, "Invalid slider value")
        local precision = 10 ^ (object.Settings.Rounding or 0)
        return math.clamp(math.round(number * precision) / precision, object.Settings.Min, object.Settings.Max)
    end
    if object.Kind == "dropdown" and not table.find(object.Settings.Values, value) then
        return object.Settings.Values[1]
    end
    if object.Kind == "input" and not object.Settings.Numeric then return tostring(value or "") end
    return value
end

local function changed(object, value)
    object.Value = normalize(object, value)
    if object.Kind == "toggle" then Lib.Toggles[object.Flag] = object.Value end
    if object._setting or object._modeChanging or Lib._building then return end
    if object.Kind == "input" and object.Settings.Numeric then
        local number = tonumber(object.Value)
        if number then invoke(object.Flag, object.Settings.Callback, number) end
    else
        invoke(object.Flag, object.Settings.Callback, object.Value, object.Mode)
    end
    if Lib.Window then Lib.Window:RefreshFeatureList() end
end

local function register(group, flag, kind, settings, value)
    local reason = Runtime.Game.Unsupported and Runtime.Game.Unsupported[flag]
    if kind == "toggle" and reason then
        settings = table.clone(settings)
        settings.Text = (settings.Text or flag) .. "（暂停）"
        settings.Tooltip, value = reason, false
    end
    assert(not Lib.Options[flag], "Duplicate XGS option: " .. flag)
    local object = { Flag = flag, Kind = kind, Settings = settings, Mode = settings.Mode or "Toggle", Held = false }
    object.Value = normalize(object, value)
    function object:GetValue() return self.Value end
    function object:SetValue(nextValue, silent)
        if Lib._unloaded then return end
        self._setting = true
        if self.Kind == "toggle" and nextValue == true and Runtime.Game.Unsupported and Runtime.Game.Unsupported[self.Flag] then
            if not silent then invoke(self.Flag, self.Settings.Callback, true) end
            nextValue = false
        end
        self.Value = normalize(self, nextValue)
        if self.Control then self.Control:SetValue(self.Value) end
        self._setting = nil
        if self.Kind == "toggle" then Lib.Toggles[self.Flag] = self.Value end
        if not silent then
            local callbackValue = self.Settings.Numeric and tonumber(self.Value) or self.Value
            if callbackValue ~= nil then invoke(self.Flag, self.Settings.Callback, callbackValue, self.Mode) end
        end
        if Lib.Window then Lib.Window:RefreshFeatureList() end
    end
    function object:SetValues(values, silent)
        self.Settings.Values = table.clone(values)
        if self.Control then self.Control:SetValues(values) end
        self:SetValue(self.Value, silent)
    end
    function object:GetMode() return self.Mode end
    function object:SetMode(mode)
        assert(mode == "Toggle" or mode == "Hold" or mode == "Always", "Invalid key mode")
        self.Mode, self.Held = mode, false
        if self.ModeControl and self.ModeControl:GetValue() ~= mode then self.ModeControl:SetValue(mode) end
        local native = self.Control and rawget(self.Control, "Native")
        if native and type(native.SetMode) == "function" and native.Mode ~= mode then
            self._modeChanging = true
            pcall(native.SetMode, native, mode)
            self._modeChanging = nil
        end
        if self.Target and mode == "Always" then self.Target:SetValue(true) end
    end
    function object:GetState()
        if self.Mode == "Always" then return true end
        if self.Mode == "Hold" then return self.Held end
        return self.Target and self.Target.Value or self.Active == true
    end
    function object:BeginCapture()
        if self.Control and self.Control.BeginCapture then self.Control:BeginCapture() end
    end
    Lib.Options[flag] = object
    group.items[#group.items + 1] = object
    if kind == "toggle" then Lib.Toggles[flag] = object.Value end
    return object
end

function Group:AddToggle(flag, options) return register(self, flag, "toggle", options, options.Default == true) end
function Group:AddSlider(flag, options) return register(self, flag, "slider", options, options.Default or options.Min or 0) end
function Group:AddDropdown(flag, options)
    local value = type(options.Default) == "number" and options.Values[options.Default] or options.Default or options.Values[1]
    return register(self, flag, "dropdown", options, value)
end
function Group:AddInput(flag, options) return register(self, flag, "input", options, options.Default or "") end
function Group:AddColorPicker(flag, options) return register(self, flag, "color", options, options.Default) end
function Group:AddButton(title, callback) self.items[#self.items + 1] = { Kind = "button", Title = title, Callback = callback } end
function Group:AddDivider() self.items[#self.items + 1] = { Kind = "divider" } end
function Group:AddLabel(title)
    local item = { Kind = "label", Title = title }
    self.items[#self.items + 1] = item
    return { AddKeyPicker = function(_, flag, options)
        item.Skip = true
        options.Text = options.Text or title
        local binding = register(self, flag, "key", options, options.Default or "None")
        -- 显式热键（菜单键、第三人称等）也加入构建队列，生成可见的按键框；
        -- 自动生成的开关热键由 toggle 的 attachKeyPicker 负责，不会走到这里。
        self.items[#self.items + 1] = binding
        return binding
    end }
end
function Tab:AddLeftGroupbox(title)
    local group = setmetatable({ title = title, items = {}, tab = self, Position = "left" }, Group)
    self.groups[#self.groups + 1] = group
    return group
end
function Tab:AddRightGroupbox(title)
    local group = self:AddLeftGroupbox(title)
    group.Position = "right"
    return group
end
function Lib:CreateWindow(config)
    self.Config = config
    return { AddTab = function(_, title, icon)
        local tab = setmetatable({ title = title, icon = icon, groups = {} }, Tab)
        self._tabs[#self._tabs + 1] = tab
        return tab
    end }
end
function Lib:OnUnload(callback) self._hooks[#self._hooks + 1] = callback end
function Lib:Unload()
    if self._unloaded then return end
    self._unloaded = true
    for index = #self._hooks, 1, -1 do pcall(self._hooks[index]) end
    table.clear(self._hooks)
    if self.Window then
        self.Window._destroyed, self.Window.Visible = true, false
        for connection in pairs(self.Window._connections) do pcall(function() connection:Disconnect() end) end
    end
    pcall(function() Z:Unload() end)
    disconnectAll()
    local env = getgenv()
    if env.__XGSZenthUI == self.Window then env.__XGSZenthUI = nil end
    if env.__XGSLibrary == self then env.__XGSLibrary = nil end
end
function Lib:Notify(options)
    if self._unloaded then return end
    options = options or {}
    local kind = options.Type or "info"
    if kind == "warning" then kind = "warn" end
    if kind ~= "info" and kind ~= "success" and kind ~= "warn" and kind ~= "error" then kind = "info" end
    local payload = { Title = options.Title or "XGS", Text = tostring(options.Description or options.Content or ""),
        Duration = tonumber(options.Time or options.Duration or 4) or 4, Type = kind }
    withUI(function() pcall(Z.Notify, Z, payload) end)
end
function Lib:RestoreWindows() if self.Window then self.Window:SetVisible(true) end end

local function wrapElement(element, isColor)
    local shim = { Native = element }
    function shim:SetValue(value)
        if isColor then pcall(element.SetValue, element, value, nil, true)
        else pcall(element.SetValue, element, value, true) end
    end
    function shim:GetValue() return element.Value end
    function shim:SetValues(values) pcall(element.SetValues, element, values) end
    return shim
end

local function attachKeyPicker(host, object)
    local picker
    local ok, err = pcall(function()
        picker = host:AddKeyPicker(object.Flag, {
            Default = toZenthKey(object.Value),
            Mode = object.Mode or "Toggle",
            ChangedCallback = function(key)
                if Lib._unloading then return end
                changed(object, fromZenthKey(key))
            end,
        })
    end)
    if not ok or not picker then
        warn("[XGS UI] 创建按键框失败 " .. tostring(object.Flag) .. ": " .. tostring(err or picker))
        return nil
    end
    local rawSetMode = picker.SetMode
    function picker:SetMode(mode)
        object._modeChanging = true
        local modeOk, modeErr = pcall(rawSetMode, self, mode)
        object._modeChanging = nil
        if not modeOk then error(modeErr, 0) end
        if (mode == "Toggle" or mode == "Hold" or mode == "Always") and object.Mode ~= mode then
            object.Mode, object.Held = mode, false
            if object.Target and mode == "Always" then object.Target:SetValue(true) end
        end
    end
    local shim = {
        Native = picker,
        SetValue = function(_, value)
            Lib._settingMode = true
            pcall(picker.SetValue, picker, { Key = toZenthKey(keyName(value)), Mode = object.Mode or "Toggle" }, true)
            Lib._settingMode = nil
        end,
        GetValue = function() return object.Value end,
    }
    object.Control = shim
    return picker
end

function Lib:Flush()
    if self._flushed or self._unloaded then return end
    self._building = true
    local cfg = self.Config or {}
    local window = Z:CreateWindow({
        Title = cfg.Title or "拆除部门", Subtitle = "XGS · Zenth", Icon = "layout-grid",
        ToggleKey = Enum.KeyCode.Unknown, Folder = "XGS_Zenth", Accent = Color3.fromRGB(78, 127, 252),
        MinSize = Vector2.new(420, 300), Sidebar = "full", SearchPlaceholder = "搜索设置...",
    })
    assert(window, "Zenth UI 创建窗口失败")
    local ui = {}
    self.Window = ui
    ui.Visible, ui.UnlockMouse, ui._connections, ui._destroyed = true, true, {}, false
    ui.Zenth, ui.ZenthWindow = Z, window
    ui.Accent = Color3.fromRGB(78, 127, 252)
    getgenv().__XGSZenthUI = ui
    function ui:_listen(event, callback)
        local connection = event:Connect(callback)
        self._connections[connection] = true
        return connection
    end
    function ui:_viewport() return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720) end
    function ui:Dispatch(callback, ...) if not Lib._unloaded then return callback(...) end end
    function ui:SetVisible(value)
        value = value == true
        if self._destroyed or self.Visible == value then return end
        withUI(function() Z:SetVisible(value) end)
        self.Visible = value
    end
    function ui:Toggle() self:SetVisible(not self.Visible) end
    local savedMouse
    local mouseBinding = "XGS_ZenthMouse_" .. tostring(math.random(100000, 999999))
    local Run = game:GetService("RunService")
    local function updateMouse()
        if not Lib._unloaded and ui.Visible and ui.UnlockMouse then
            if not savedMouse then savedMouse = { Input.MouseBehavior, Input.MouseIconEnabled } end
            Input.MouseBehavior, Input.MouseIconEnabled = Enum.MouseBehavior.Default, true
        elseif savedMouse then
            Input.MouseBehavior, Input.MouseIconEnabled = savedMouse[1], savedMouse[2]
            savedMouse = nil
        end
    end
    Run:BindToRenderStep(mouseBinding, Enum.RenderPriority.Last.Value + 50, function()
        local ok, err = pcall(updateMouse)
        if not ok then pcall(function() Run:UnbindFromRenderStep(mouseBinding) end) end
    end)
    self:OnUnload(function()
        pcall(function() Run:UnbindFromRenderStep(mouseBinding) end)
        ui.Visible = false
        pcall(updateMouse)
    end)
    function ui:IsInputReserved(input)
        if Input:GetFocusedTextBox() then return false end
        local name = input and inputKey(input) or nil
        if name then
            for _, object in pairs(Lib.Options) do
                if object.Kind == "key" and object.Value ~= "None" and object.Value == name then return true end
            end
        end
        if not self.Visible then return false end
        local pos = input and input.Position
        if typeof(pos) ~= "Vector2" and typeof(pos) ~= "Vector3" then return false end
        local px, py = pos.X, pos.Y
        local function inside(frame)
            if not frame or not frame.Visible then return false end
            local ok, ap, as = pcall(function() return frame.AbsolutePosition, frame.AbsoluteSize end)
            if not ok or ap == nil or as == nil then return false end
            return px >= ap.X and px <= ap.X + as.X and py >= ap.Y and py <= ap.Y + as.Y
        end
        local win = Z.MainWindow
        if win and win.Main and inside(win.Main) then return true end
        for key, panel in pairs(Z.Panels or {}) do
            if key ~= "Window" and panel.Frame and inside(panel.Frame) then return true end
        end
        return false
    end
    function ui:SetAccent(color)
        if typeof(color) ~= "Color3" then return end
        ui.Accent = color
        withUI(function() pcall(Z.SetAccent, Z, color) end)
        self:RefreshFeatureList()
    end
    function ui:SetTransparency(value)
        value = tonumber(value) or 0
        withUI(function() pcall(window.SetTransparency, window, value) end)
    end
    function ui:SetWindowSize(name)
        local scales = { ["紧凑"] = 0.85, ["标准"] = 1, ["宽屏"] = 1.15 }
        withUI(function() pcall(Z.SetScale, Z, scales[name] or 1) end)
    end
    function ui:RefreshFeatureList()
        if not self.FeatureLabel then return end
        local lines = {}
        for _, object in pairs(Lib.Options) do
            if object.Kind == "toggle" and object.Value and not string.match(object.Flag, "^UI") then
                lines[#lines + 1] = object.Settings.Text or object.Flag
            end
        end
        table.sort(lines)
        local text, color = table.concat(lines, "\n"), self.Accent
        withUI(function()
            if self.FeatureLabel then
                self.FeatureLabel.Text = text
                self.FeatureLabel.TextColor3 = color
            end
        end)
    end
    function ui:SetFeatureList(config)
        config = config or {}
        if config.Enabled ~= nil then self.FeatureListEnabled = config.Enabled end
        self.FeatureListPosition = config.Position or self.FeatureListPosition or "TopRight"
        withUI(function()
            if not self.FeatureLabel then
                local label = Instance.new("TextLabel")
                label.Name, label.BackgroundTransparency, label.BorderSizePixel = "XGS_Enabled", 1, 0
                label.Font, label.TextSize = Enum.Font.SourceSans, 14
                label.TextYAlignment, label.Size = Enum.TextYAlignment.Top, UDim2.fromOffset(350, 500)
                label.ZIndex, label.Parent = 20000, (Z.Gui or Z.Overlay)
                self.FeatureLabel = label
            end
            local position = self.FeatureListPosition
            local left = position == "TopLeft"
            local bottom = position == "BottomRight" or position == "BottomCenter"
            local center = position == "TopCenter" or position == "BottomCenter"
            self.FeatureLabel.AnchorPoint = Vector2.new(center and 0.5 or left and 0 or 1, bottom and 1 or 0)
            self.FeatureLabel.Position = UDim2.new(center and 0.5 or left and 0 or 1, left and 14 or center and 0 or -14, bottom and 1 or 0, bottom and -14 or 70)
            self.FeatureLabel.TextXAlignment = left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
            self.FeatureLabel.Visible = self.FeatureListEnabled == true
        end)
        self:RefreshFeatureList()
    end

    local icons = { crosshair = "crosshair", skull = "skull", gun = "crosshair", eye = "eye", user = "user",
        move = "move", globe = "globe", brush = "palette", box = "box", settings = "settings", antiaim = "shield" }
    for _, tab in ipairs(self._tabs) do
        local ztab = window:AddTab(tab.title, icons[tab.icon] or "circle")
        tab.ZTab = ztab
        for _, group in ipairs(tab.groups) do
            local zbox = (group.Position == "right") and ztab:AddRightGroupbox(group.title) or ztab:AddLeftGroupbox(group.title)
            group.ZBox = zbox
            for _, object in ipairs(group.items) do
                if object.Skip then continue end
                local options = object.Settings or {}
                if object.Kind == "label" then
                    zbox:AddLabel(object.Title, true)
                elseif object.Kind == "divider" then
                    zbox:AddDivider()
                elseif object.Kind == "button" then
                    zbox:AddButton({ Text = object.Title, Func = function() invoke(object.Title, object.Callback) end })
                elseif object.Kind == "key" then
                    local zlabel = zbox:AddLabel(options.Text or object.Flag)
                    attachKeyPicker(zlabel, object)
                elseif object.Kind == "toggle" then
                    local element = zbox:AddToggle(object.Flag, { Text = options.Text or object.Flag, Default = object.Value == true,
                        Tooltip = options.Tooltip, Callback = function(value) changed(object, value) end })
                    object.Control = wrapElement(element, false)
                    local keyFlag = object.Flag == "ThirdPerson" and "TpHotkey" or object.Flag .. "Key"
                    if keyFlag == "AStopKey" then keyFlag = "AStopToggleKey" end
                    local binding = self.Options[keyFlag]
                    if not binding then binding = register({ items = {} }, keyFlag, "key", {}, "None") end
                    binding.Target = object
                    -- 显式按键行（TpHotkey/MenuKey 等）由自己的 key 项渲染，其余开关热键内嵌在开关行右侧。
                    if not binding.Settings.Text then attachKeyPicker(element, binding) end
                elseif object.Kind == "slider" then
                    local element = zbox:AddSlider(object.Flag, { Text = options.Text or object.Flag, Min = options.Min,
                        Max = options.Max, Default = object.Value, Rounding = options.Rounding or 0, Suffix = options.Suffix or "",
                        Tooltip = options.Tooltip, Callback = function(value) changed(object, value) end })
                    object.Control = wrapElement(element, false)
                elseif object.Kind == "dropdown" then
                    local element = zbox:AddDropdown(object.Flag, { Text = options.Text or object.Flag, Values = options.Values,
                        Default = object.Value, Tooltip = options.Tooltip, Callback = function(value) changed(object, value) end })
                    object.Control = wrapElement(element, false)
                elseif object.Kind == "input" then
                    local element = zbox:AddInput(object.Flag, { Text = options.Text or object.Flag, Default = object.Value,
                        Placeholder = options.Placeholder or "", Numeric = options.Numeric == true, MaxLength = 200,
                        Tooltip = options.Tooltip, Callback = function(value) changed(object, value) end })
                    object.Control = wrapElement(element, false)
                elseif object.Kind == "color" then
                    -- 回调闭包需引用 element 本身（Zenth 取色器回调首参是透明度）；先声明再赋值。
                    local element
                    element = zbox:AddColorPicker(object.Flag, { Text = options.Text or object.Flag, Default = object.Value,
                        Tooltip = options.Tooltip, Callback = function() changed(object, element.Value) end })
                    object.Control = wrapElement(element, true)
                end
            end
        end
    end

    function ui:ExportConfig()
        local values = {}
        for id, object in pairs(Lib.Options) do
            local color = typeof(object.Value) == "Color3"
            values[id] = { Type = object.Kind == "key" and "Keybind" or color and "Color3" or "Value",
                Value = color and { object.Value.R, object.Value.G, object.Value.B } or object.Value, Mode = object.Mode }
        end
        return { Version = 1, Values = values }
    end
    function ui:ImportConfig(data, silent)
        data = data.Config or data
        assert(type(data.Values) == "table", "Invalid config")
        local toggles, keys = {}, {}
        for id, entry in pairs(data.Values) do
            local object = Lib.Options[id]
            if object and type(entry) == "table" then
                local value = entry.Type == "Color3" and Color3.new(table.unpack(entry.Value)) or entry.Value
                if object.Kind == "toggle" then toggles[#toggles + 1] = { object, value }
                elseif object.Kind == "key" then keys[#keys + 1] = { object, value, entry.Mode }
                else object:SetValue(value, silent) end
            end
        end
        for _, item in ipairs(toggles) do item[1]:SetValue(item[2], silent) end
        for _, item in ipairs(keys) do
            item[1]:SetValue(item[2], true)
            if item[3] then item[1]:SetMode(item[3]) end
        end
        for id, entry in pairs(data.Keybinds or {}) do
            local object = Lib.Options[id]
            if object and object.Kind ~= "key" then object = Lib.Options[id == "ThirdPerson" and "TpHotkey" or id .. "Key"] end
            if object and object.Kind == "key" and type(entry) == "table" then
                object:SetValue(entry.Key, true)
                if entry.Mode then object:SetMode(entry.Mode) end
            end
        end
    end

    local lastTab = self._tabs[#self._tabs]
    local storage = lastTab.ZTab:AddLeftGroupbox("配置存档")
    local nameInput = storage:AddInput("XGSConfigName", { Text = "存档名称", Default = "default", Placeholder = "英文或数字", MaxLength = 48 })
    local function configName()
        return (tostring(nameInput.Value or ""):gsub("[^%w_%-]", "")):sub(1, 48)
    end
    local function configPath()
        local safe = configName()
        assert(#safe > 0, "请填写英文或数字存档名")
        return "xgs_waterfall_" .. safe .. ".json"
    end
    local function listConfigNames()
        local values = {}
        local lister = type(listfiles) == "function" and listfiles or nil
        if type(lister) ~= "function" then return values end
        local ok, files = pcall(lister, "")
        if not ok or type(files) ~= "table" then
            ok, files = pcall(lister, ".")
        end
        if ok and type(files) == "table" then
            for _, path in ipairs(files) do
                local base = tostring(path):match("([^/\\]+)$") or tostring(path)
                local saved = base:match("^xgs_waterfall_(.+)%.json$")
                if saved and #saved > 0 then values[#values + 1] = saved end
            end
        end
        table.sort(values)
        return values
    end
    local namesOk, namesList = pcall(listConfigNames)
    local savedNames = (namesOk and type(namesList) == "table") and namesList or {}
    if #savedNames == 0 then savedNames = {"（无配置）"} end
    local selectedSaved = savedNames[1]
    local savedDropdown
    local function refreshSaved(selectName)
        local values = listConfigNames()
        if #values == 0 then values = {"（无配置）"} end
        if selectName and selectName ~= "" and table.find(values, selectName) then
            selectedSaved = selectName
        end
        if not selectedSaved or not table.find(values, selectedSaved) then
            selectedSaved = values[1]
        end
        if savedDropdown then
            pcall(function()
                savedDropdown:SetValues(values)
                savedDropdown:SetValue(selectedSaved, true)
            end)
        end
    end
    local okDropdown, errDropdown = pcall(function()
        savedDropdown = storage:AddDropdown("XGSConfigSaved", {
            Text = "已保存配置", Values = savedNames, Default = selectedSaved,
            Callback = function(value)
                if value and value ~= "（无配置）" then
                    selectedSaved = value
                    pcall(function() nameInput:SetValue(value, true) end)
                end
            end,
        })
    end)
    if not okDropdown then Runtime.Game:issue("ConfigDropdown", errDropdown) end
    storage:AddButton({ Text = "保存配置", Func = function()
        invoke("保存配置", function()
            assert(type(writefile) == "function", "执行器未提供 writefile")
            local savedName = configName()
            writefile(configPath(), Http:JSONEncode(ui:ExportConfig()))
            refreshSaved(savedName)
            self:Notify({ Title = "配置", Description = "已保存" })
        end)
    end })
    storage:AddButton({ Text = "加载配置", Func = function()
        invoke("加载配置", function()
            assert(type(readfile) == "function", "执行器未提供 readfile")
            ui:ImportConfig(Http:JSONDecode(readfile(configPath())))
            self:Notify({ Title = "配置", Description = "已加载" })
        end)
    end })

    local function keyTarget(object)
        if object.Target then return object.Target end
        if object.Flag == "TpHotkey" then return self.Options.ThirdPerson end
        local base = object.Flag and object.Flag:match("^(.-)Key$")
        local target = base and self.Options[base]
        if target and target.Kind == "toggle" then return target end
        return nil
    end
    local down = {}
    ui:_listen(Input.InputBegan, function(input)
        if self._unloaded or Input:GetFocusedTextBox() then return end
        local key = inputKey(input)
        if down[key] then return end
        down[key] = true
        for _, object in pairs(self.Options) do
            if object.Kind == "key" then
                -- Zenth 按键框（或绑定回调）更新了控件按键时同步 object.Value，保证按下的键能命中。
                if object.Control and object.Control.Native and object.Control.Native.Key ~= nil then
                    local synced = normalize(object, fromZenthKey(object.Control.Native.Key))
                    if synced ~= nil then object.Value = synced end
                end
                if object.Value ~= "None" and object.Value == key then
                    local target = keyTarget(object)
                    -- Zenth 右键菜单切换按键模式时同步适配层记录，避免按键行为与框内模式不一致。
                    local native = object.Control and object.Control.Native
                    local nativeMode = native and native.Mode
                    if (nativeMode == "Toggle" or nativeMode == "Hold" or nativeMode == "Always") and object.Mode ~= nativeMode then
                        object.Mode, object.Held = nativeMode, false
                        if nativeMode == "Always" and target then target:SetValue(true) end
                    end
                    object.Held = true
                    local mode = object.Mode or "Toggle"
                    if object.Flag == "MenuKey" then ui:Toggle()
                    elseif mode == "Toggle" then
                        object.Active = not object.Active
                        if target then target:SetValue(not target.Value) end
                    elseif mode == "Hold" and target then target:SetValue(true) end
                end
            end
        end
    end)
    local function release(input)
        local key = inputKey(input)
        down[key] = nil
        for _, object in pairs(self.Options) do
            if object.Kind == "key" and object.Value == key and object.Held then
                object.Held = false
                local target = keyTarget(object)
                if (object.Mode or "Toggle") == "Hold" and target then target:SetValue(false) end
            end
        end
    end
    ui:_listen(Input.InputEnded, release)
    ui:_listen(Input.WindowFocusReleased, function()
        table.clear(down)
        for _, object in pairs(self.Options) do
            if object.Kind == "key" and object.Held then
                object.Held = false
                local target = keyTarget(object)
                if (object.Mode or "Toggle") == "Hold" and target then target:SetValue(false) end
            end
        end
    end)
    ui:SetWindowSize("标准")
    self._flushed, self._building = true, false
end

function Lib:ShowKeybinds()
    local lines = {}
    for id, object in pairs(self.Options) do
        if object.Kind == "key" and object.Value ~= "None" then lines[#lines + 1] = id .. "  " .. object.Value .. " / " .. object.Mode end
    end
    table.sort(lines)
    self:Notify({ Title = "快捷键", Description = #lines > 0 and table.concat(lines, "\n") or "点击控件旁的按键框设置快捷键。", Time = 8 })
end
getgenv().__XGSLibrary = Lib
return Lib
end)()
Library:OnUnload(function() Runtime.Game:destroy() end)
Runtime.UILibrary = Library
local Options = Library.Options
-- XGS_ZENTH_UI_END

-- ============================================================
-- 阵营判定
-- ============================================================
local function characterTeam(character)
    local team = Runtime.Game:team(character)
    return team == "T" and "土匪" or team == "CT" and "警察" or nil
end

-- ============================================================
-- 自瞄
-- ============================================================
local AIM = {
    Enabled = false, FOV = 150, Smooth = 3, Part = "头",
    TeamCheck = true, Penetrate = true, ShowFOV = true,
}
-- 目标穿透晚绑定到静默自瞄的 Auto Wall (SAU 在本块之后才定义):
-- 加载完成后填入 simulate/accept, 自瞄据此判断穿墙后是否仍可锁定。
local AIM_AW: {[string]: any} = {}
local AIM_PART_MAP = {
    ["头"]   = { Head = true, head = true },
    ["胸"]   = { UpperTorso = true, uppertorso = true, Torso = true },
    ["腹"]   = { LowerTorso = true, lowertorso = true, Torso = true },
    ["骨盆"] = { HumanoidRootPart = true },
    ["左手"] = { LeftHand = true, ["Left Arm"] = true },
    ["右手"] = { RightHand = true, ["Right Arm"] = true },
    ["左脚"] = { LeftFoot = true, LeftLeg = true, ["Left Leg"] = true },
    ["右脚"] = { RightFoot = true, RightLeg = true, ["Right Leg"] = true },
}

local moveMouseRel = mousemoverel
local RightHeld = false

--// 鼠标增量推进 (自瞄用)
--   mousemoverel 传进去的小数会被驱动截断成整数, 平滑度一大每帧位移就 < 1px,
--   于是永远推不过去, 目标一直差几个像素 -> 表现为"平滑 > 5 就不准"。
--   这里把不足 1px 的余量攒起来, 攒够 1px 再推, 就不再有死区。
--
--   ── 屏幕像素 → 鼠标像素的换算 ──
--   游戏的相机代码只有一行 (dump: controller/modules/cameraRotation.txt:89-108):
--       local MouseDelta = UserInputService:GetMouseDelta()
--       local v17 = 0.5 * ArgueSensitivity:ArgueSensitivity()   -- 默认灵敏度 = 1
--       u1 = u1 - MouseDelta.X * v17                            -- u1 是"角度(度)"
--   也就是 **1 鼠标像素 = 0.5°**。而屏幕上 1px 只有 FieldOfView/屏幕高 度
--   (70/1080 ≈ 0.065°) —— 差 7~8 倍。
--   以前把"离目标多少屏幕像素"直接当鼠标像素注入, 于是准星每次转过头 8 倍,
--   在目标两侧来回跳, 永远贴不上去 —— 表现就是"准星绕着人抖, 就是不停在他身上"。
--
--   DegPerPx 先按默认灵敏度给 0.5, 之后每帧拿"实际转了多少度 / 注入了多少像素"
--   反过来量(EMA 0.3)。用户改游戏内灵敏度、开镜改 FOV、切武器改倍镜, 都会自己跟上,
--   不需要在界面上再加一个"灵敏度"滑杆。
local MOUSE_REM = { X = 0, Y = 0, DegPerPx = 0.5, LastYaw = nil, LastPx = 0 }
local function aimReset() MOUSE_REM.X, MOUSE_REM.Y = 0, 0 end
local function aimMove(dx, dy, smooth)
    if not moveMouseRel then return 0, 0 end
    smooth = math.max(1, tonumber(smooth) or 1)

    -- 屏幕像素 → 鼠标像素。夹在 [0.02, 3]: 校准还没收敛时也不至于把视角甩飞
    local cam = Workspace.CurrentCamera
    local gain = 1
    if cam then
        local vs = cam.ViewportSize
        local perScreenPx = (cam.FieldOfView or 70) / math.max(vs.Y, 1)
        gain = math.clamp(perScreenPx / math.max(MOUSE_REM.DegPerPx or 0.5, 0.02), 0.02, 3)
    end

    local wantX, wantY = (dx or 0) * gain, (dy or 0) * gain
    MOUSE_REM.X = MOUSE_REM.X + wantX / smooth
    MOUSE_REM.Y = MOUSE_REM.Y + wantY / smooth
    -- 防过冲: 把累积余量夹在"当前缺口 ±1 鼠标像素"内。mousemoverel 只能整像素推进,
    -- 余量不夹的话会冲过缺口在目标两侧来回摆, 平滑度=1 也贴不死; 夹住后真正咬住目标。
    local limX, limY = math.abs(wantX) + 1, math.abs(wantY) + 1
    MOUSE_REM.X = math.clamp(MOUSE_REM.X, -limX, limX)
    MOUSE_REM.Y = math.clamp(MOUSE_REM.Y, -limY, limY)
    local mx, my = 0, 0
    if MOUSE_REM.X <= -1 then mx = math.ceil(MOUSE_REM.X)
    elseif MOUSE_REM.X >= 1 then mx = math.floor(MOUSE_REM.X) end
    if MOUSE_REM.Y <= -1 then my = math.ceil(MOUSE_REM.Y)
    elseif MOUSE_REM.Y >= 1 then my = math.floor(MOUSE_REM.Y) end
    if mx ~= 0 or my ~= 0 then
        MOUSE_REM.X = MOUSE_REM.X - mx
        MOUSE_REM.Y = MOUSE_REM.Y - my
        moveMouseRel(mx, my)
    end

    -- 灵敏度自校准: 上一次注入的 mx 实际让镜头转了多少度。
    -- 只认 0.01~3 °/px 的样本(超出多半是玩家自己在甩鼠标), 一次只挪 30%
    if cam then
        local l = cam.CFrame.LookVector
        local yaw = math.deg(math.atan2(l.X, -l.Z))
        local lp = MOUSE_REM.LastPx or 0
        local ly = MOUSE_REM.LastYaw
        if ly and math.abs(lp) > 2 then
            local d = yaw - ly
            if d > 180 then d = d - 360 elseif d < -180 then d = d + 360 end
            local meas = math.abs(d) / math.abs(lp)
            if meas > 0.01 and meas < 3 then
                -- 夹在 [0.02, 2] °/px: 样本有噪声, 不让它一路漂到极端值
                -- (漂太小 → gain 撞上限 3 → 来回摆; 漂太大会变成慢慢挪)
                MOUSE_REM.DegPerPx = math.clamp(
                    (MOUSE_REM.DegPerPx or 0.5) * 0.7 + meas * 0.3, 0.02, 2)
            end
        end
        MOUSE_REM.LastYaw, MOUSE_REM.LastPx = yaw, mx
    end
    return mx, my
end

reg(UserInputService.InputBegan:Connect(function(input)
    if Runtime.InputBlocked(input) then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then RightHeld = true end
end))
reg(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        RightHeld = false
        aimReset()
    end
end))

-- ============================================================
-- 颜色中心 (设置页可调)
--   所有 Drawing / Highlight / 雷达的颜色都从这张表读, 设置页的取色器
--   只改这张表 + 立刻刷新已存在的实例。加新颜色 = 表里加一项 + 一行引用。
--   UI_COLOR_DEFAULTS 是出厂值, 设置页的「恢复所有颜色」按它回滚。
-- ============================================================
local UI_COLOR_DEFAULTS = {
    aimFOV    = Color3.fromRGB(255, 90, 90),   -- 自瞄 FOV 圈
    silentFOV = Color3.fromRGB(90, 255, 120),  -- 静默 FOV 圈
    atFOV     = Color3.fromRGB(255, 170, 60),  -- 自动扳机 FOV 圈
    hlTerror  = Color3.fromRGB(255, 80, 80),   -- 高亮: 土匪
    hlPolice  = Color3.fromRGB(80, 150, 255),  -- 高亮: 警察
    hlDrop    = Color3.fromRGB(255, 255, 255), -- 高亮: 地面物资
    radarT    = Color3.fromRGB(255, 80, 80),   -- 雷达点: 土匪
    radarCT   = Color3.fromRGB(80, 150, 255),  -- 雷达点: 警察
}
local UI_COLORS = {}
for k, v in pairs(UI_COLOR_DEFAULTS) do UI_COLORS[k] = v end

local aimCircle = Drawing.new("Circle")
aimCircle.Thickness = 1.5
aimCircle.NumSides = 64
aimCircle.Filled = false
aimCircle.Color = UI_COLORS.aimFOV
aimCircle.Transparency = 0.6
aimCircle.Visible = false

local function isBlockedByMap(originPos, targetPos, rayParams, character, part, meter)
    -- 目标穿透 = 与静默自瞄相同的 Auto Wall: 用原生弹道模拟穿墙伤害,
    -- 预计伤害 >= 静默页「Auto Wall 最低伤害」才视为可锁定, 否则当作被挡。
    if AIM.Penetrate and AIM_AW.simulate and AIM_AW.accept and character and part then
        local result = AIM_AW.simulate(originPos, targetPos, character, part, meter)
        return not AIM_AW.accept(result)
    end
    if not rayParams then return false end
    local direction = targetPos - originPos
    local remaining = direction.Magnitude
    if remaining < 0.01 then return false end
    local hit = Workspace:Raycast(originPos, direction.Unit * remaining, rayParams)
    return hit ~= nil
end

local function pickAimTarget(camera)
    local originPos = Runtime.NativeOrigin() or camera.CFrame.Position
    local mousePos = UserInputService:GetMouseLocation()
    local myCharacter = LocalPlayer.Character
    local map = Workspace:FindFirstChild("Map")
    local rayParams
    if map then
        rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Include
        rayParams.FilterDescendantsInstances = { map }
    end
    local bestPart, bestDist
    local meter = {budget = 6} -- 每帧穿墙模拟预算, 避免逐部件重射线拖慢渲染
    local list = PL.enemies(AIM.TeamCheck)
    for _, marker in ipairs(list) do
        local character = marker.char
        if character and character.Parent and character ~= myCharacter then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then
                local mine = characterTeam(myCharacter)
                local theirs = characterTeam(character)
                local sameTeam = mine ~= nil and theirs ~= nil and mine == theirs
                if not AIM.TeamCheck or not sameTeam then
                    local wantedSet = AIM_PART_MAP[AIM.Part]
                    for _, part in ipairs(character:GetDescendants()) do
                        if part:IsA("BasePart") then
                            if wantedSet and wantedSet[part.Name] then
                                local point, onScreen = camera:WorldToViewportPoint(part.Position)
                                if onScreen and point.Z > 0 then
                                    local dist = (Vector2.new(point.X, point.Y) - mousePos).Magnitude
                                    if dist <= AIM.FOV and (not bestDist or dist < bestDist) then
                                        if not isBlockedByMap(originPos, part.Position, rayParams, character, part, meter) then
                                            bestPart, bestDist = part, dist
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return bestPart
end

reg(RunService.RenderStepped:Connect(function()
    aimCircle.Position = UserInputService:GetMouseLocation()
    aimCircle.Radius = AIM.FOV
    aimCircle.Visible = AIM.Enabled and AIM.ShowFOV
    if not AIM.Enabled or not RightHeld or not moveMouseRel then return end
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local target = pickAimTarget(camera)
    if not target then aimReset(); return end
    local point, onScreen = camera:WorldToViewportPoint(target.Position)
    if not onScreen or point.Z <= 0 then aimReset(); return end
    local delta = Vector2.new(point.X, point.Y) - UserInputService:GetMouseLocation()
    -- 已经贴上: 保留余量直接返回(不清零), 目标再动下一帧立刻跟上, 避免重启抖动
    if delta.Magnitude <= 2 then return end
    aimMove(delta.X, delta.Y, AIM.Smooth)
end))

-- ============================================================
-- 墙壁删除
-- ============================================================
local WD = { Enabled = false, Deleted = {} }
local WD_MAX = 5000
local destroyInstance = game.Destroy

local function wdRestoreAll()
    for i = #WD.Deleted, 1, -1 do
        local record = WD.Deleted[i]
        if record.parent and record.parent.Parent then
            record.template:Clone().Parent = record.parent
        end
        WD.Deleted[i] = nil
    end
end

local function wdDeletePart(part)
    local parent = part.Parent
    local template = part:Clone()
    destroyInstance(part)
    table.insert(WD.Deleted, { parent = parent, template = template })
end

local function wdDeleteAtCrosshair()
    local camera = Workspace.CurrentCamera
    local map = Workspace:FindFirstChild("Map")
    if not camera or not map then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character, Workspace:FindFirstChild("Camera") }
    local hit = Workspace:Raycast(Runtime.NativeOrigin() or camera.CFrame.Position, camera.CFrame.LookVector * 500, params)
    if not hit then return end
    local part = hit.Instance
    if not part:IsA("BasePart") then return end
    if not part:IsDescendantOf(map) then return end
    if #WD.Deleted >= WD_MAX then return end
    wdDeletePart(part)
end

local wdKeyConnection
local function wdSetKeybinds(enabled)
    if enabled then
        wdKeyConnection = reg(UserInputService.InputBegan:Connect(function(input)
    if Runtime.InputBlocked(input) then return end
            if input.KeyCode == Enum.KeyCode.V then wdDeleteAtCrosshair()
            elseif input.KeyCode == Enum.KeyCode.C then wdRestoreAll() end
        end))
    else
        if wdKeyConnection then wdKeyConnection:Disconnect(); wdKeyConnection = nil end
        wdRestoreAll()
    end
end

-- ============================================================
-- 高亮系统
-- ============================================================
local playerHighlights, dropHighlights = {}, {}
local HighlightContainer = Instance.new("Folder")
HighlightContainer.Name = TAG
HighlightContainer.Archivable = false
HighlightContainer.Parent = HUI

local TERROR_HL = { OutlineColor = UI_COLORS.hlTerror, OutlineTransparency = 0, FillColor = UI_COLORS.hlTerror, FillTransparency = 0.7 }
local POLICE_HL = { OutlineColor = UI_COLORS.hlPolice, OutlineTransparency = 0, FillColor = UI_COLORS.hlPolice, FillTransparency = 0.7 }
local DROP_HL   = { OutlineColor = UI_COLORS.hlDrop, OutlineTransparency = 0.75, FillColor = UI_COLORS.hlDrop, FillTransparency = 0.2 }

local function makeHL(attachTo, config, store)
    local hl = Instance.new("Highlight")
    hl.OutlineColor = config.OutlineColor
    hl.OutlineTransparency = config.OutlineTransparency
    hl.FillColor = config.FillColor
    hl.FillTransparency = config.FillTransparency
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Adornee = attachTo
    hl.Parent = HighlightContainer
    store[attachTo] = hl
end

local function isCharacterModel(model)
    if not model:IsA("Model") or model == LocalPlayer.Character then return false end
    return model:FindFirstChild("head") ~= nil or model:FindFirstChild("Head") ~= nil
end

local PlayerHL, DropHL = true, true
local function scanCharacter(child)
    if PlayerHL and isCharacterModel(child) and not playerHighlights[child] then
        local config = characterTeam(child) == "土匪" and TERROR_HL or POLICE_HL
        makeHL(child, config, playerHighlights)
    end
end

local function highlightDrop(item)
    if not DropHL then return end
    if dropHighlights[item] then return end
    if item:IsA("Model") or item:IsA("BasePart") then
        makeHL(item, DROP_HL, dropHighlights)
    end
end

for _, child in ipairs(Workspace:GetChildren()) do scanCharacter(child) end
local dropsFolder = Workspace:FindFirstChild("DroppedWeapons")
if dropsFolder then
    for _, item in ipairs(dropsFolder:GetChildren()) do highlightDrop(item) end
    reg(dropsFolder.ChildAdded:Connect(highlightDrop))
    reg(dropsFolder.ChildRemoved:Connect(function(item)
        if dropHighlights[item] then dropHighlights[item]:Destroy(); dropHighlights[item] = nil end
    end))
end
reg(Workspace.ChildAdded:Connect(function(child)
    scanCharacter(child)
    if child:IsA("Folder") and child.Name == "DroppedWeapons" then
        dropsFolder = child
        for _, item in ipairs(child:GetChildren()) do highlightDrop(item) end
        reg(child.ChildAdded:Connect(highlightDrop))
    end
end))
reg(Workspace.ChildRemoved:Connect(function(child)
    if playerHighlights[child] then playerHighlights[child]:Destroy(); playerHighlights[child] = nil end
end))

Runtime.Spawn(function()
    while true do
        task.wait(2)
        if PlayerHL then
            for _, child in ipairs(Workspace:GetChildren()) do scanCharacter(child) end
        end
        for model, hl in pairs(playerHighlights) do
            if not model.Parent then
                hl:Destroy(); playerHighlights[model] = nil
            else
                local cfg = characterTeam(model) == "土匪" and TERROR_HL or POLICE_HL
                hl.OutlineColor = cfg.OutlineColor
                hl.FillColor = cfg.FillColor
            end
        end
        if DropHL and dropsFolder and dropsFolder.Parent then
            for _, item in ipairs(dropsFolder:GetChildren()) do highlightDrop(item) end
        end
    end
end)

-- ============================================================
-- 枪械美化
-- ============================================================
local _WEAPON_NAMES = {
    ak47=true,aug=true,awp=true,bayonet=true,bizon=true,bowie=true,butterflyknife=true,
    canis=true,ctknife=true,cz75=true,deserteagle=true,duaelites=true,famas=true,
    ["five-seven"]=true,galil=true,glock=true,gut=true,karambit=true,kukri=true,
    m4a1=true,m4a4=true,mac10=true,mag7=true,mp5=true,mp7=true,mp9=true,nova=true,
    p2000=true,p250=true,p90=true,push=true,r8=true,scar20=true,sg553=true,
    skeleton=true,ssg08=true,stiletto=true,tactical=true,talon=true,tec9=true,
    thousanddemondagg=true,tknife=true,ump=true,unicornblaster=true,ursus=true,
    usp=true,xm1014=true,zeus=true,
}
local CHAM_MODES = {"全息填充", "纯轮廓", "半透填充", "X射线"}
-- 【2026-11-16】颜色从"预设名下拉"改成视觉页的取色器 (AIgui ColorPicker):
--   chamColor   = 自定义颜色 (默认 = 原来的"霓虹粉")
--   chamRainbow = 炫彩开关, 开了每帧 HSV 转一圈 (chamSetRainbow)
local chamColor = Color3.fromRGB(255, 0, 128)
local CHAM_COLOR_DEFAULT = Color3.fromRGB(255, 0, 128)  -- 恢复按钮用
local chamRainbow = false
local chamModeIdx = 1
local weaponChamEnabled = false
local weaponChams = {}
local chamRainbowConn

local function chamApplyConfig(hl)
    local c = chamRainbow and Color3.fromHSV((os.clock()%2)/2, 1, 1) or chamColor
    local mode = CHAM_MODES[chamModeIdx]
    if mode == "全息填充" then
        hl.FillColor = c
        hl.OutlineColor = c
        hl.FillTransparency = 0.3
        hl.OutlineTransparency = 0
    elseif mode == "纯轮廓" then
        hl.FillColor = c
        hl.OutlineColor = c
        hl.FillTransparency = 1
        hl.OutlineTransparency = 0
    elseif mode == "半透填充" then
        hl.FillColor = c
        hl.OutlineColor = Color3.new(1,1,1)
        hl.FillTransparency = 0.65
        hl.OutlineTransparency = 0.2
    elseif mode == "X射线" then
        hl.FillColor = c
        hl.OutlineColor = c
        hl.FillTransparency = 0.15
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    end
end

local function chamSetRainbow(enabled)
    if enabled and not chamRainbowConn then
        chamRainbowConn = reg(RunService.Heartbeat:Connect(function()
            local c = Color3.fromHSV((os.clock()%2)/2, 1, 1)
            for _, hl in pairs(weaponChams) do
                hl.FillColor = c
                hl.OutlineColor = c
            end
        end))
    elseif not enabled and chamRainbowConn then
        chamRainbowConn:Disconnect(); chamRainbowConn = nil
    end
end

local function weaponChamScan()
    local active = {}
    for _, model in ipairs(Runtime.Game:viewmodels()) do
        active[model] = true
        if not weaponChams[model] then
            local hl = Instance.new("Highlight")
            hl.DepthMode, hl.Adornee, hl.Parent = Enum.HighlightDepthMode.AlwaysOnTop, model, HighlightContainer
            chamApplyConfig(hl)
            weaponChams[model] = hl
        end
    end
    for model, hl in pairs(weaponChams) do
        if not active[model] then hl:Destroy(); weaponChams[model] = nil end
    end
end

local function weaponChamRefresh()
    chamSetRainbow(chamRainbow)
    if not chamRainbow then
        for _, hl in pairs(weaponChams) do chamApplyConfig(hl) end
    end
end

local function weaponChamSetEnabled(value)
    weaponChamEnabled = value
    if value then
        weaponChamRefresh()
        Runtime.Spawn(function()
            while weaponChamEnabled do
                weaponChamScan()
                task.wait(0.5)
            end
        end)
    else
        chamSetRainbow(false)
        for _, hl in pairs(weaponChams) do hl:Destroy() end
        weaponChams = {}
    end
end

-- ============================================================
-- 武器增强: 无后坐力 + 无散布
-- ============================================================

-- ============================================================
-- 无后坐力 (2026-11-16 重写)
--   dump: Recoil.txt 的 KickBack(:35)/AimPunch(:87) 把每次开火的踢动写进
--   CFrameValue, 经 GetPropertyChangedSignal -> setCameraRotationOffset:Fire
--   打进相机; construct_fire.txt:482/882/993... 每个开火分支都调
--   u8.Recoil:KickBack+AimPunch (u8 是 shared 注册表, 和 require 同一张表)。
--   GetKickBackCFrame/Reset 刻意不动: GetKickBackCFrame 返回累计踢动 CFrame,
--   GunWork_Client.txt:2077 每帧拿它算 viewmodel 摆动 —— 上游 KickBack 断供后
--   它自然恒定, 覆盖成恒等反而可能被消费端的插值算出 NaN。
--   另把 v_weapon 的 Recoil_* 输入字段归零 (Recoil 算法的原料, RecoilFetch/
--   Spring 只是平滑器, 上游断供后不起作用)。
--   字段备份和无散布各用各的: 以前共用一张 saved, 先关后坐力会把散布压的
--   零写回原值 —— 两个开关互踩。
-- ============================================================
local _recoilSavedFn = nil
local recoilSavedTbl = {}
local RECOIL_FIELDS = {
    Recoil_Amount = true,
    Recoil_Angle_Variance = true,
    Recoil_Amount_Variance = true,
    Recoil_Pattern = true,
}

local function _recoilZeroFields(vw)
    for _, data in pairs(vw) do
        if type(data) == "table" then
            local rec
            for f in pairs(RECOIL_FIELDS) do
                if data[f] ~= nil then
                    rec = rec or { tbl = data, values = {} }
                    rec.values[f] = data[f]
                    data[f] = 0.000001
                end
            end
            if rec then table.insert(recoilSavedTbl, rec) end
        end
    end
end

local function recoilApply(on)
    Runtime.Game:setRecoil(on, Runtime.Game.RecoilControl and (1 - Runtime.Game.RecoilStrength) or 1)
end

-- ============================================================
-- 无散布: 直接改新版 Weapons 的定义字段（Modes[].Spread / Inaccuracy*），
-- 关闭时通过 Runtime.Game:setSpread(false) 还原。
-- ============================================================
local function spreadApply(on)
    Runtime.Game:setSpread(on)
end



local SA_SET = {
    FOV         = 150,     -- FOV 半径(像素)
    WallCheck   = true,    -- 隔墙不打
    TeamCheck   = true,    -- 队友不打
    ShowFOV     = true,    -- 画 FOV 圈
    ThreeSixty  = false,   -- 360 度(无视 FOV)
    -- 自动扳机的 AutoTrigger / HoldFire 已经挪到 AT 表(「枪械」页), 静默这里不再持有
    HitPart     = "头",    -- 优先部位
    Chance      = 100,     -- 静默概率(%): 每发独立掷骰, 没中就整发放行(打回准星原方向)
    Layer1      = true,    -- 弹道层: 改写子弹 raycast (主通道)
    BulletTP    = false,   -- 子弹穿透: 开火前删除路径上的建造(同世界页删墙), 子弹穿过, 射完还原
    TPOff       = 2.0,     -- (旧传送偏移, 已弃用; 穿透层数见 Restored.PenWalls)
    AutoWall    = false,   -- Auto Wall: validate once, steer the native pellet direction
    MinDamage   = 20,      -- Auto Wall 最低预计伤害（20–99）
    TracerLife  = 0.12,    -- 曳光弹存在时间(秒)
    TracerWidth = 0.06,    -- 曳光弹粗细
}

--- 静默自瞄内部工具收进一张表: Luau 单函数上限 200 个寄存器
local SAU: {[string]: any} = {}
local SilentOn = false

local saPressing = false    -- 脚本自己是否按着鼠标键(现在由独立自动扳机 AT 写)
local saPressAlt = false    -- 当前按下的是右键(R8 左轮的快速开火)
local _saPressClock = 0      -- 按下的时刻, 方向层用它卡"按下后 0.10s"的时间窗
local SAFireOn = false       -- 静默页自动开火: 只监控静默锁定(saFresh), 不做自己的索敌

--- R8 左轮：右键是快速开火(fan the hammer)，左键是 0.234s 延迟的精确射击。
--- 自动开火/自动扳机对 R8 改按右键；其他枪仍按左键。返回 nil 表示武器尚未就绪。
local function saNeedsAltFire()
    local ok, weapon = pcall(Runtime.Game.weapon, Runtime.Game)
    if not ok or type(weapon) ~= "table" then return nil end
    local alt = weapon.AltMode == "Revolver"
    if alt and (type(mouse2press) ~= "function" or type(mouse2release) ~= "function") then
        return false
    end
    return alt
end

local function saFirePress(alt)
    if alt then
        if type(mouse2press) == "function" and pcall(mouse2press) then
            saPressing, saPressAlt, _saPressClock = true, true, os.clock()
            return true
        end
        saPressing, saPressAlt = false, false
        return false
    end
    if type(mouse1press) == "function" and pcall(mouse1press) then
        saPressing, saPressAlt, _saPressClock = true, false, os.clock()
        return true
    end
    saPressing, saPressAlt = false, false
    return false
end

local function saFireRelease()
    if not saPressing then saPressAlt = false; return end
    local alt = saPressAlt
    saPressing, saPressAlt = false, false
    if alt then
        if type(mouse2release) == "function" then pcall(mouse2release) end
    elseif type(mouse1release) == "function" then
        pcall(mouse1release)
    end
end

local silentCircle = Drawing.new("Circle")
silentCircle.Thickness = 1.5
silentCircle.NumSides = 64
silentCircle.Filled = false
silentCircle.Color = UI_COLORS.silentFOV
silentCircle.Transparency = 0.75
silentCircle.Visible = false


-- Shared recursion guard, ray budget and Auto Wall scan cursor.
local SA_RC = {
    busy = false, budget = 0, awRotate = 0,
}

-- XGS_SHOT_TRACERS_BEGIN
local SA_TR: {[string]: any} = { Enabled = false, Live = {}, Seen = setmetatable({}, { __mode = "k" }), Generation = 0 }
do
    local function finite(value)
        return type(value) == "number" and value == value and math.abs(value) < math.huge
    end
    function SA_TR.Purge()
        SA_TR.Generation += 1
        for part in pairs(SA_TR.Live) do pcall(function() part:Destroy() end) end
        table.clear(SA_TR.Live)
        SA_TR.Seen = setmetatable({}, { __mode = "k" })
    end
    function SA_TR.Snapshot(pkt)
        if type(pkt) ~= "table" or type(pkt[3]) ~= "table" or type(pkt[6]) ~= "table" then return nil end
        local o = pkt[3]
        if not finite(o[1]) or not finite(o[2]) or not finite(o[3]) then return nil end
        local points = {}
        for i = 1, math.min(#pkt[6], 8) do
            local p = pkt[6][i]
            if type(p) == "table" then
                local x, y, z = p.X or p[1], p.Y or p[2], p.Z or p[3]
                if finite(x) and finite(y) and finite(z) then points[#points + 1] = Vector3.new(x, y, z) end
            end
        end
        if #points == 0 then return nil end
        return { Origin = Vector3.new(o[1], o[2], o[3]), Points = points }
    end
    function SA_TR.Draw(shot)
        if not Runtime.Alive or not SA_TR.Enabled then return end
        local count = 0
        for _ in pairs(SA_TR.Live) do count += 1 end
        if count + #shot.Points > 160 then SA_TR.Purge() end
        local life = math.clamp(SA_SET.TracerLife or 0.12, 0.05, 2)
        local width = math.clamp(SA_SET.TracerWidth or 0.06, 0.01, 0.5)
        for _, position in ipairs(shot.Points) do
            local delta = position - shot.Origin
            if delta.Magnitude > 0.05 then
                local part = Instance.new("Part")
                part.Name = TAG
                part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
                part.CastShadow, part.Material = false, Enum.Material.Neon
                part.Color, part.Transparency = Color3.fromRGB(255, 210, 90), 0.1
                part.Size = Vector3.new(width, width, delta.Magnitude)
                part.CFrame = CFrame.lookAt(shot.Origin + delta * 0.5, position)
                part.Parent = VIS.get()
                SA_TR.Live[part] = true
                Runtime.Delay(life, function()
                    SA_TR.Live[part] = nil
                    if part.Parent then part:Destroy() end
                end)
            end
        end
    end
    function Runtime.RecordShot(pkt)
        if not Runtime.Alive or not SA_TR.Enabled then return end
        local shot = SA_TR.Snapshot(pkt)
        if not shot then return end
        local sequence = type(pkt[5]) == "table" and pkt[5][2] or nil
        local previous = SA_TR.Seen[pkt]
        if previous and previous.Time == pkt[1] and previous.Sequence == sequence then return end
        SA_TR.Seen[pkt] = { Time = pkt[1], Sequence = sequence }
        local generation = SA_TR.Generation
        Runtime.Defer(function()
            if SA_TR.Enabled and generation == SA_TR.Generation then SA_TR.Draw(shot) end
        end)
    end
end
-- XGS_SHOT_TRACERS_END

-- XGS_AUTO_WALL_BEGIN
-- Per-target estimate through the native Ballistics module (read-only).
do
    function SAU.awSimulate(origin, position, character, part, meter)
        if meter and meter.budget then
            if meter.budget <= 0 then return nil end
            meter.budget -= 1
        end
        return Runtime.Game:estimate(origin, position, character, part)
    end
    function SAU.awAccept(result)
        return result ~= nil and result.Damage >= math.clamp(SA_SET.MinDamage or 20, 20, 99)
    end
    function SAU.awShot(origin, position)
        local target = SAU.awLast
        if not target then return false end
        local aimPart = target.AimPart or target.Part
        local point = position
        if aimPart and aimPart.Parent and target.Offset then
            point = aimPart.CFrame:PointToWorldSpace(target.Offset)
        end
        local result = SAU.awSimulate(origin, point, target.Character, aimPart, {budget = 4})
        if not SAU.awAccept(result) then SAU.awLast = nil; return false end
        SAU.awLast = result
        return true, point
    end
    function SAU.awRestore()
        SAU.awLast = nil
    end
end
-- 自瞄「目标穿透」复用静默 Auto Wall 的模拟与判定 (含最低伤害阈值)
AIM_AW.simulate, AIM_AW.accept = SAU.awSimulate, SAU.awAccept
-- XGS_AUTO_WALL_END

--- 取某角色的「可打部件」列表(缓存)。
--- 以前每个目标每帧都 ch:GetDescendants() —— 一次遍历一整个角色模型(几十个实例)
--- 只为了挑 6-13 个 BasePart, 而且结果每帧完全一样。改成按角色缓存:

--- 每帧缓存的目标点: 开火路径里绝不做重活(遍历所有玩家 + 射线查询), 只查表
local saAimPos, saAimAt, saAimCool = nil, 0, 0

--- 缓存是否还新鲜(0.3 秒)
function SAU.saFresh()
    local p = saAimPos
    if not p then return nil end
    if (os.clock() - saAimAt) > 0.3 then return nil end
    return p
end

--- 弹道方向与自动开火共用的判定。任何会让 Shot 钩子放行原方向的
--- 条件（弹道层关闭、菜单/输入占用、角色失效、无锁定点）都直接返回 nil，
--- 避免自动开火在没有可改写方向时仍然扣扳机。
function SAU.saShotPoint()
    if not Runtime.Alive or not SilentOn or not SA_SET.Layer1 then return nil end
    if UserInputService:GetFocusedTextBox() then return nil end
    local ui = getgenv().__XGSZenthUI
    if Runtime.Game.Unfocused or ui and ui.Visible then return nil end
    local ch = LocalPlayer.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return nil end
    local point = SAU.saFresh()
    if not point then return nil end
    if SA_SET.AutoWall and not SA_SET.BulletTP and not SAU.awLast then return nil end
    return point
end

--- 静默页「自动开火」: 不自己索敌, 每帧只查与方向钩子相同的 SAU.saShotPoint()。
--- 锁到目标就按住鼠标键走原生射速（R8 左轮用右键快速开火）；
--- 目标失去/方向钩子会放行时立即松手，不再用宽限期继续按住，
--- 避免在 saAimPos 已清空后继续打出未修改方向的子弹。
local SAF = { conn = nil }
function SAU.autoFireSet(on)
    on = on and true or false
    if SAFireOn == on then return end
    SAFireOn = on
    if on then
        if not SAF.conn then
            SAF.conn = reg(RunService.RenderStepped:Connect(function()
                if not SAFireOn then return end
                local locked = SAU.saShotPoint() ~= nil
                if locked then
                    local alt = saNeedsAltFire()
                    if not saPressing then
                        saFirePress(alt == true)
                    elseif alt ~= nil and saPressAlt ~= alt then
                        -- 切枪到/离开 R8: 把旧的鼠标键松开，再按当前武器需要的键
                        saFireRelease()
                        saFirePress(alt)
                    end
                elseif saPressing and not SAU.atOn then
                    saFireRelease()
                end
            end))
        end
    else
        if SAF.conn then
            pcall(function() SAF.conn:Disconnect() end)
            SAF.conn = nil
        end
        if saPressing and not SAU.atOn then saFireRelease() end
    end
end


-- XGS_ANTI_KICK_BEGIN
function SAU.needed()
    return SilentOn or Runtime.Restored and Runtime.Restored:needsShot()
end
function SAU.release(force)
    if not force and SAU.needed() then return false end
    local restored = Runtime.Game:releaseShot()
    if restored then SAU.hooked = false end
    return restored
end
-- XGS_ANTI_KICK_END

-- 自己的可见性检查也会发 ShootCast 长射线, 用 SA_RC.busy 把它们挡在弹道层之外
function SAU.saInstall()
    local ok, message = pcall(function()
        Runtime.Game:installShot(function(origin, original)
            local point = SAU.saShotPoint()
            if not point or math.random(1, 100) > math.clamp(SA_SET.Chance, 0, 100) then return original end
            if SA_SET.AutoWall and not SA_SET.BulletTP then
                local ok, updated = SAU.awShot(origin, point)
                if not ok then return original end
                point = updated or point
            end
            local delta = point - origin
            return delta.Magnitude > 0.001 and delta.Unit or original
        end)
    end)
    SAU.hooked = ok
    if not ok then Runtime.Game:issue("Shot", message); error(message, 0) end
end

-- 钩子自愈 (修「静默自瞄时好时坏」):
--   共享钩子由静默、静步、压枪和防踢共同持有，仅在没有使用者时释放。
--   而 saInstall 里第一行是 `if SAU.hooked then return end`, 一旦状态和真实
--   元表对不上, 就再也不会重装了 —— 表现就是"打着打着突然不锁了"。
--   每 0.5 秒对一次账: 栈顶不是我们的函数, 就重装。
function SAU.ensure()
    -- Never stack wrappers over a different owner's callback.
    local hook = Runtime.Game.ShotHook
    if not SAU.needed() or not hook then return end
    local ok, values = pcall(Runtime.Game.values, Runtime.Game, hook.Fire)
    if not ok or values[18] ~= hook.Wrapper then
        SilentOn, SAU.hooked, saAimPos = false, false, nil
        hook.Enabled = false
        Runtime.Game:issue("Shot", "射击回调所有权已改变，静默暂停；请关闭后重试")
        Runtime.UISet("SilentAim", false)
    end
end

-- 0.5 秒对账一次 (修「功能用着用着突然失效」):
--   1) 静默钩子被还原了 → 重装
--   2) 一枪多杀: 游戏重建网络对象后 Send 会指回原函数, 补包就静默失效
reg(RunService.Heartbeat:Connect(function(dt)
    SAU._w = (SAU._w or 0) + dt
    if SAU._w < 0.5 then return end
    SAU._w = 0
    pcall(SAU.ensure)
end))


reg(RunService.RenderStepped:Connect(function()
    pcall(function()
        local cam = Workspace.CurrentCamera
        if not cam then return end
        silentCircle.Position = cam.ViewportSize / 2
        silentCircle.Radius = SA_SET.FOV
        silentCircle.Visible = SilentOn and SA_SET.ShowFOV and not SA_SET.ThreeSixty

        if not SilentOn then
            saAimPos = nil
            -- 这里刻意不再顺手松开 saPressing: 自动扳机已经拆成独立功能(「枪械」页),
            -- 左键的按压状态归它管。在这里松手会把「静默关着 + 自动扳机开着」的那次
            -- 按压掐掉 —— 表现就是自动扳机一亮一灭、打不出连发。
            return
        end


        -- 目标缓存。ugc 那套没有预测/插值, 点越新越准, 所以这里按帧刷新
        -- (原来是 30Hz —— 移动目标会差出好几格)
            local now = os.clock()
            if now - saAimCool >= (SA_SET.AutoWall and 0.05 or 0.012) then
                saAimCool = now
                local pok, p = pcall(SAU.ugPick, cam, cam.ViewportSize / 2)
                saAimPos = pok and p or nil
                SA_RC.busy = false
                saAimAt = now
            end

        -- 自动扳机已从这里拆出去, 独立成「枪械」页的 AT 模块 (见 AT.Init)。
        -- 留在静默循环里有两个问题:
        --   1. 它挂在 `if not SilentOn then return end` 后面 —— 不开静默就完全没有
        --      自动扳机, 但"合成左键"和"改写弹道"本来就是两件事;
        --   2. 它的目标来自 saAimPos(静默的点云选点), 而点云是给"改写子弹"用的,
        --      开销远大于自动扳机本身需要的"屏幕投影 + 一条视线射线"。
        -- 现在 saPressing / saPressClock 那组状态仍由 AT 写, 静默这边只读
        -- (方向层要用它卡"按下后 0.10s"的时间窗), 所以两边不会互相松手。
    end)
end))

function SA_TR.Set(on)
    if SA_TR.Connection then SA_TR.Connection:Disconnect(); SA_TR.Connection = nil end
    SA_TR.Enabled = false
    SA_TR.Purge()
    if not on then return end
    Runtime.Game:must("Weapons")
    Runtime.Game:must("Ballistics")
    SA_TR.Connection = Runtime.Game:connectSignal("gun_fired", function(origin, direction, name)
        if not SA_TR.Enabled then return end
        local weapons = Runtime.Game:module("Weapons")
        local ballistics = Runtime.Game:module("Ballistics")
        local weapon = weapons and weapons.get(name)
        if not weapon or not ballistics then return end
        local hits = ballistics.trace(origin, direction, weapon, {LocalPlayer.Character, Workspace.CurrentCamera})
        local points = {}
        for _, hit in ipairs(hits) do if hit.Position then points[#points + 1] = hit.Position end end
        if #points == 0 then points[1] = origin + direction * weapon.Range end
        SA_TR.Draw({Origin = origin, Points = points})
    end)
    SA_TR.Enabled = true
end

local function setSilentAim(on)
    if on then SAU.saInstall(); SilentOn = true
    else
        SilentOn = false
        saAimPos, saAimAt, saAimCool = nil, 0, 0
        SAU.awRestore()
        SAU.release()
    end
end

-- ============================================================
-- 快速换弹/换枪
-- ============================================================
local RC = { Reload = false, Switch = false, Mult = 3, Target = 0.1, _origReload = 3 }
local _rcSavedInst, _rcSavedTable = {}, {}

-- 把「快速换弹/换枪」压过的数值写回原值。
-- 以前 rcSavedInst / rcSavedTable 只被用来查重, 从来没有写回的那一半 ——
-- 于是关掉开关之后 ReloadTime 还停在 0.1, 表现就是「开关明明关了, 换弹还是
-- 瞬间完成」, 只能重进战局才恢复。按字段名分开还原: 只关「快速换枪」时,
-- 「快速换弹」压下去的那半必须留着。
-- 还原函数放在 rcPatch 内部而不是顶层: 主 chunk 已经贴到 Luau 的 200 local
-- 上限, 这里不再新增顶层名字 (rcPatch 只在点开关时调用, 建两个闭包可以忽略)。
local function rcPatch()
    Runtime.Game:setTiming(RC.Reload, RC.Switch, RC.Target)
end

-- 新版在 Weapons 定义表读取换弹计时，不再扫描旧 Gun / Arms.Guy。

-- ============================================================
-- 第三人称
-- ============================================================
-- 相机管线（新版 Client/Camera + Client/Context/CameraController 核对）:
--   initCamera():1947-1971    Import.FirstPerson.Value == false -> CameraType=Custom, 否则 Scriptable
--   updateCamera():1612-1630  CurrentCamera.CFrame = CFrame.new(u8) * cameraRotation.getCameraRotation()
--   cameraRenderStep():1876   :1882 updateCamera(); :1915 把 HRP BulkMoveTo 到相机点（角色模型跟着相机走）
--   main.txt:2117             BindToRenderStep("customCamera", Enum.RenderPriority.Camera.Value, cameraRenderStep)
--
-- 两个关键结论：
-- 1) 游戏每帧在 Camera 优先级(200) 重写相机 CFrame。用 RenderStepped 改会在同一帧被覆盖，
--    必须 BindToRenderStep 到更晚的槽位才压得住 —— 这就是老实现"抖/不生效"的根因。
--    现在用 Last(2000)：201 (Camera.Value+1) 只能压过游戏自己的 customCamera，
--    压不过其它同样注册在 200 之后的回调；Last 在同一帧最后执行，彻底不会被覆盖。
-- 2) 弹道原点是新版 Gun.update 在 CameraController 阶段捕获的相机帧位置，
--    不是 RenderPriority.Last 之后写出的第三人称相机位置；TP 只改画面。
--    选点/模拟的子弹原点统一用 Runtime.NativeOrigin()（Camera+2 捕获）。
-- 3) 【千万不要把 CameraType 改成 Scriptable】
--    这是"第三人称开起来鼠标不能转视角"的根因。证据：
--      CameraModule.txt:333-337 OnCameraTypeChanged:  CameraType 变成 Scriptable 且鼠标正锁着时，
--                                              立刻 CameraUtils.restoreMouseBehavior() —— 主动释放鼠标锁
--      CameraModule.txt:218-231 ActivateCameraController: CameraType == Scriptable 时直接
--                                              Enable(false) 停掉整个默认相机控制器并 return，
--                                              此后再没有任何代码去调 UpdateMouseBehavior 设 LockCenter
--      cameraRotation.txt:89/:102              视角 yaw/pitch 的唯一来源是 GetMouseDelta()，
--                                              而它只在 MouseBehavior == LockCenter 时才非零 ->
--                                              鼠标一解锁，MouseDelta 恒为 0，onInput 直接 return，视角彻底锁死
--    而我们的写入已经绑在 RenderPriority.Last(2000)，同帧最后执行，天然压得住游戏在 Camera(200) 的写入，
--    根本不需要动 CameraType。游戏自己的相机写入也与 CameraType 无关（main.txt:1629 直接赋 CFrame）。
--    所以这里保持游戏原生的 CameraType（Custom）不动，鼠标锁、默认相机控制器全部照常工作。
-- 整段收进 do 块：主 chunk 的 local 上限只有 200 个，裸铺会报
-- "Out of local registers when trying to allocate ... exceeded limit 200"
local TP, tpSetEnabled, tpRestoreParts, tpInvalidateParts
do
TP = {
    On      = false,
    Dist    = 8,      -- 后拉距离
    Side    = 0.8,    -- 越肩偏移（右正左负）
    Height  = 0.35,   -- 高度偏移
    Collide = true,   -- 防穿模
    Radius  = 0.35,   -- 防穿模探测半径（0 = 纯射线）
    Smooth  = 20,     -- 位置平滑（每秒收敛速率，0 = 瞬移）
    HideArms= true,   -- 隐藏第一人称手臂
    ShowSelf= true,   -- 显示自己的角色部件
    Flip    = false,  -- 180° 翻转: 相机绕到角色正前方、回头看自己
                      -- (看皮肤/看正面用; V 键快速翻转)
}
local tpBound = false
local tpArms, tpArmsParts = nil, nil
local tpPartList, tpPartChar, tpPartAt = {}, nil, 0
local tpSaved = {}   -- [BasePart] = 开启前的 LocalTransparencyModifier
local tpFilterChar, tpFilterCam, tpCanSphere = nil, nil, nil
local tpCurLen = nil -- 平滑量：沿 offset 方向的长度（不是世界坐标）
local tpParams = RaycastParams.new()
tpParams.FilterType = Enum.RaycastFilterType.Exclude
tpParams.IgnoreWater = true
-- RespectCanCollide 是新属性，老执行器没有，赋值会抛错
pcall(function() tpParams.RespectCanCollide = false end)

local function tpChar()
    local char = LocalPlayer.Character
    if char and char.Parent then return char end
    return nil
end

-- 【Z = 左右换肩】把越肩偏移的正负翻转（1.8 -> -1.8 -> 1.8）。
-- 滑杆对象要到 UI 段才创建，所以用 TP.Slider 存一个引用，
-- 这样既能把面板上的数字同步成 -1.8，又不用在顶层多占一个 local
-- （这个文件顶层 local 已经顶到 200 上限了）。
local tpKeyConn = nil
local function tpFlipSide()
    local s = TP.Side or 0
    -- 偏移为 0 时翻转没有意义（-0 还是 0），给一个右肩默认值
    if math.abs(s) < 1e-3 then s = 0.8 end
    local ns = -s
    TP.Side = ns
    local sl = TP.Slider
    if sl then pcall(function() sl:SetValue(ns) end) end
end

-- 【180° 翻转】相机绕到角色正前方、回头看自己（看皮肤 / 看正面）。
-- 和 Z 换肩一样，只翻转 TP.Flip 并把面板上的开关状态同步过来。
local function tpFlip180()
    TP.Flip = not TP.Flip
    local tg = TP.FlipToggle
    if tg then pcall(function() tg:SetValue(TP.Flip) end) end
end

-- 还原所有被改过的部件透明度
function tpRestoreParts()
    for p, v in pairs(tpSaved) do
        if p and p.Parent then
            pcall(function() p.LocalTransparencyModifier = v end)
        end
    end
    tpSaved = {}
end

-- 强制下一帧重建部件清单（切开关时用）
function tpInvalidateParts()
    tpPartChar, tpPartAt = nil, 0
    tpPartList = {}
end

-- 角色部件显形 / 相机手臂隐藏。清单每秒最多重建一次，其余帧直接复用
local function tpApplyVisibility()
    if not TP.On then return end
    local char = tpChar()
    if not char then return end

    if char ~= tpPartChar or (os.clock() - tpPartAt) > 1 then
        tpPartChar, tpPartAt = char, os.clock()
        tpPartList = {}
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("BasePart") then tpPartList[#tpPartList + 1] = obj end
        end
        tpArmsParts = nil
    end

    local want = TP.ShowSelf and 0 or 1
    for _, p in ipairs(tpPartList) do
        if tpSaved[p] == nil then tpSaved[p] = p.LocalTransparencyModifier end
        if p.LocalTransparencyModifier ~= want then p.LocalTransparencyModifier = want end
    end

    if TP.HideArms then
        local _camera = Workspace.CurrentCamera
        if not tpArms or not tpArms.Parent then
            tpArms = Runtime.Game:viewmodel()
            tpArmsParts = nil
        end
        if tpArms then
            if not tpArmsParts then
                tpArmsParts = {}
                for _, obj in ipairs(tpArms:GetDescendants()) do
                    if obj:IsA("BasePart") then tpArmsParts[#tpArmsParts + 1] = obj end
                end
            end
            for _, p in ipairs(tpArmsParts) do
                if tpSaved[p] == nil then tpSaved[p] = p.LocalTransparencyModifier end
                if p.LocalTransparencyModifier ~= 1 then p.LocalTransparencyModifier = 1 end
            end
        end
    end
end

local function tpStep(dt)
    if not TP.On then return end
    local camera = Workspace.CurrentCamera
    local char = tpChar()
    if not (camera and char) then tpCurLen = nil; return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then tpCurLen = nil; return end

    -- 【不要碰 CameraType】曾经在这里每帧强设 Scriptable，结果鼠标锁被释放、鼠标转不动视角：
    -- CameraModule.txt:335 Scriptable+LockCenter -> restoreMouseBehavior() 解锁鼠标；
    -- CameraModule.txt:222 Scriptable -> 停掉默认相机控制器，再没人设回 LockCenter；
    -- 而 cameraRotation.txt:102 一旦 MouseDelta 为 0 就直接 return，视角彻底冻结。
    -- 我们是 Last(2000)，本来就在游戏 Camera(200) 之后，不改 CameraType 也能压住。

    local base  = camera.CFrame            -- 这一帧游戏刚写好的（眼睛位置 + 朝向）
    local pivot = base.Position            -- 游戏把相机放在 u8（眼睛）上，直接当枢轴
    local rot   = base.Rotation
    -- 相机空间：X = 右，Y = 上，Z = 后（LookVector 是 -Z），所以 +Z 就是往后拉
    -- 【180° 翻转】把偏移绕 Y 转 180°（相机到角色正前方），视角本身也转 180°
    -- 回望 —— 于是相机看着自己的正面。防穿模方向跟着翻，贴墙判定依旧成立。
    local off = Vector3.new(TP.Side, TP.Height, TP.Dist)
    if TP.Flip then
        off = Vector3.new(-TP.Side, TP.Height, -TP.Dist)
    end
    local len = off.Magnitude
    if len < 0.05 then return end
    local dir = rot:VectorToWorldSpace(off).Unit

    local dist = len
    if TP.Collide then
        -- 过滤表只在角色/相机变化时重建，避免每帧 alloc 一张表
        if char ~= tpFilterChar or camera ~= tpFilterCam then
            tpFilterChar, tpFilterCam = char, camera
            tpParams.FilterDescendantsInstances = { char, camera }
        end
        local hit
        -- Spherecast 是新 API，老执行器里可能不存在，退化成多点扇形射线。
        -- 能力探测只做一次（每帧做 type() 比较纯属浪费）
        if tpCanSphere == nil then tpCanSphere = type(Workspace.Spherecast) == "function" end
        local canSphere = TP.Radius > 0.01 and tpCanSphere
        if canSphere then
            local ok, r = pcall(function() return Workspace:Spherecast(pivot, TP.Radius, dir * len, tpParams) end)
            if ok then hit = r else tpCanSphere = false; canSphere = false end
        end
        if not canSphere then
            hit = Workspace:Raycast(pivot, dir * len, tpParams)
            if TP.Radius > 0.01 then
                -- 用四条平行射线近似球的粗细，取最近的接触点
                local right = rot.RightVector * TP.Radius
                local up    = rot.UpVector * TP.Radius
                local h
                h = Workspace:Raycast(pivot + right, dir * len, tpParams)
                if h and (not hit or h.Distance < hit.Distance) then hit = h end
                h = Workspace:Raycast(pivot - right, dir * len, tpParams)
                if h and (not hit or h.Distance < hit.Distance) then hit = h end
                h = Workspace:Raycast(pivot + up, dir * len, tpParams)
                if h and (not hit or h.Distance < hit.Distance) then hit = h end
                h = Workspace:Raycast(pivot - up, dir * len, tpParams)
                if h and (not hit or h.Distance < hit.Distance) then hit = h end
            end
        end
        -- Spherecast/Raycast 的 Distance 已经是"沿 dir 到接触点"的距离，只留一点余量
        if hit then
            dist = math.max(0.4, hit.Distance - 0.2)
        end
    end

    -- 平滑的是"沿 offset 方向拉多远"这个标量，而不是世界坐标点。
    -- 平滑世界坐标会在转身时把相机甩出一条弧线（相机绕过角色侧面），
    -- 而且防穿模回拉后相机会从墙里缓慢"渗"回来；平滑标量两个问题都没有。
    if TP.Smooth > 0 then
        if tpCurLen then
            local a = 1 - math.exp(-TP.Smooth * math.clamp(dt or 0.016, 0, 0.2))
            -- 往回拉（变短）要更快，否则贴墙时相机会有一两帧还在墙里
            if dist < tpCurLen then a = math.min(1, a * 2.5) end
            tpCurLen = tpCurLen + (dist - tpCurLen) * a
        else
            tpCurLen = dist
        end
    else
        tpCurLen = dist
    end

    local look = rot
    if TP.Flip then
        -- 绕相机自身 Y 轴转 180°: 相机在角色正前方, 回头看自己
        look = rot * CFrame.Angles(0, math.pi, 0)
    end
    camera.CFrame = CFrame.new(pivot + dir * tpCurLen) * look

    tpApplyVisibility()
end

function tpSetEnabled(v)
    TP.On = (v == true)
    if TP.On then
        tpCurLen, tpArms, tpArmsParts = nil, nil, nil
        tpPartChar, tpPartAt, tpSaved = nil, 0, {}
        -- 不再改 CameraType（见 tpStep 顶部注释）：强设 Scriptable 会让游戏解锁鼠标并停掉
        -- 默认相机控制器，导致第三人称开着时鼠标转不动视角。
        tpApplyVisibility()
        -- Z 换肩 / V 180°翻转 只在第三人称开着时生效，免得平时按 Z/V 把滑杆改了
        if not tpKeyConn then
            tpKeyConn = reg(UserInputService.InputBegan:Connect(function(input)
    if Runtime.InputBlocked(input) then return end
                if UserInputService:GetFocusedTextBox() or not TP.On then return end
                if input.KeyCode == Enum.KeyCode.Z then
                    tpFlipSide()
                elseif input.KeyCode == Enum.KeyCode.V then
                    tpFlip180()
                end
            end))
        end
        if not tpBound then
            -- Last(2000) 比 Camera(200) 更晚，能保证排在游戏相机、默认 PlayerModule
            -- 以及玩家自带的 RenderStepped 之后，绝不会被同帧覆盖
            RunService:BindToRenderStep("xgsTP", Enum.RenderPriority.Last.Value, tpStep)
            tpBound = true
        end
    else
        if tpBound then
            pcall(function() RunService:UnbindFromRenderStep("xgsTP") end)
            tpBound = false
        end
        if tpKeyConn then tpKeyConn:Disconnect(); tpKeyConn = nil end
        tpCurLen, tpArms, tpArmsParts = nil, nil, nil
        tpRestoreParts()
        tpPartList, tpPartChar = {}, nil
    end
end
end -- do 块结束（第三人称）

-- XGS_SMOOTH_CAMERA_BEGIN
-- Restore our last visual transform before native controllers read the next frame.
-- Smooth third-person rotation while preserving its collision-tested position.
do
    local smooth = { Enabled = false, TimeMs = 80, Bound = false }
    Runtime.SmoothCamera = smooth
    local beforeName, afterName = TAG .. "_smoothCameraBefore", TAG .. "_smoothCameraAfter"
    function smooth:Release()
        local camera, native, output = self.Camera, self.Native, self.Output
        self.Native, self.Output = nil, nil
        if camera and native and output and camera.CFrame == output then camera.CFrame = native end
        local arms, pivot, applied = self.Arms, self.ArmsNative, self.ArmsOutput
        self.Arms, self.ArmsNative, self.ArmsOutput = nil, nil, nil
        if arms and arms.Parent and pivot and applied then
            pcall(function() if arms:GetPivot() == applied then arms:PivotTo(pivot) end end)
        end
    end
    function smooth:Reset()
        self:Release()
        self.Camera, self.Rotation, self.Position, self.Character = nil, nil, nil, nil
        self.Subject, self.CameraType, self.ThirdPerson, self.Flipped = nil, nil, nil, nil
    end
    function smooth:Step(dt)
        if not self.Enabled or not Runtime.Alive then return end
        local camera = Workspace.CurrentCamera
        if not camera then self:Reset(); return end
        local target = camera.CFrame
        local position, rotation = target.Position, target.Rotation
        local thirdPerson, flipped = TP.On, TP.Flip
        local character, subject, cameraType = LocalPlayer.Character, camera.CameraSubject, camera.CameraType
        local seconds = tonumber(dt)
        local reset = self.Camera ~= camera or self.Character ~= character or self.Subject ~= subject
            or self.CameraType ~= cameraType or self.ThirdPerson ~= thirdPerson or self.Flipped ~= flipped
            or not self.Rotation or not seconds or seconds ~= seconds or seconds < 0 or seconds > 0.25
            or self.Position and (position - self.Position).Magnitude > 32
        -- Reset on discontinuities rather than dragging the old viewpoint through a respawn or teleport.
        if reset or self.TimeMs <= 0 then
            self.Rotation = rotation
        elseif seconds > 0 then
            local alpha = 1 - math.exp(-seconds / (math.clamp(self.TimeMs, 1, 250) / 1000))
            self.Rotation = self.Rotation:Lerp(rotation, alpha)
            -- Bound angular lag even during a fast 180-degree turn.
            local _, angle = self.Rotation:ToObjectSpace(rotation):ToAxisAngle()
            if angle > math.rad(60) then self.Rotation = self.Rotation:Lerp(rotation, 1 - math.rad(60) / angle) end
        end
        self.Camera, self.Position, self.Character = camera, position, character
        self.Subject, self.CameraType = subject, cameraType
        self.ThirdPerson, self.Flipped = thirdPerson, flipped
        local output = CFrame.new(position) * self.Rotation
        self.Native, self.Output = target, output
        camera.CFrame = output
        -- Rebase only this camera's viewmodel, preserving its own aim/recoil/animation offsets.
        if not thirdPerson and output ~= target then
            local arms = Runtime.Game:viewmodel()
            if arms and arms:IsA("Model") then
                local ok, pivot, applied = pcall(function()
                    local original = arms:GetPivot()
                    local transformed = output * target:Inverse() * original
                    arms:PivotTo(transformed)
                    return original, arms:GetPivot()
                end)
                if ok then self.Arms, self.ArmsNative, self.ArmsOutput = arms, pivot, applied end
            end
        end
    end
    function smooth:Set(enabled)
        enabled = enabled == true and Runtime.Alive and not Library._unloaded
        if self.Enabled == enabled then return true end
        self.Enabled = enabled
        if not enabled then
            if self.Bound then
                RunService:UnbindFromRenderStep(beforeName)
                RunService:UnbindFromRenderStep(afterName)
            end
            self.Bound = false
            self:Reset()
            return true
        end
        self:Reset()
        local ok, message = pcall(function()
            RunService:BindToRenderStep(beforeName, Enum.RenderPriority.First.Value - 2, function() self:Release() end)
            RunService:BindToRenderStep(afterName, Enum.RenderPriority.Last.Value + 3, function(dt) self:Step(dt) end)
        end)
        if not ok then
            RunService:UnbindFromRenderStep(beforeName)
            RunService:UnbindFromRenderStep(afterName)
            self.Enabled = false
            if Options.SmoothCamera then Options.SmoothCamera:SetValue(false, true) end
            Library:Notify({Title="平滑相机",Description="无法接入相机更新：" .. tostring(message),Type="error"})
            return false
        end
        self.Bound = true
        return true
    end
    Library:OnUnload(function() smooth:Set(false) end)
end
-- XGS_SMOOTH_CAMERA_END

-- ============================================================
-- 连跳 (BunnyHop)
-- ============================================================
-- 这游戏的移动是**完全自定义**控制器（不是原版 Humanoid），跳跃靠一个局部标志 u15：
--   main.txt:503-527 updateInput        :511 jump 的 Begin/Change
--                                       :512 u16 + 0.03(冷却) 挡住则 return
--                                       :516-518 u16 = os.clock(); u15 = true
--                                       :523-525 jump 的 End → u15 = false
--   main.txt:1732-1734 onTick(Heartbeat, 64Hz 累积)  u19 = false; tryJump(); u15 = false
--   main.txt:1061-1115 tryJump         :1067 距上次起跳 <0.1s 直接 return
--                                       :1078 必须 u17(着地)
--                                       :1106-1112 成功 → u29=clock; u17=false;
--                                                  u19=true; u20=true; 给 u3 加竖直速度
--   main.txt:2014-2017 getIsGrounded → u17，由 bindableManager.txt:38/62 导出成
--                                       CharacterController.is_grounded()
--   main.txt:946-949   requestJump() 只置 u15，但全库没有任何调用点，拿不到
--
-- 旧实现为什么「没效果」：按下和松开都写在同一个 PreSimulation 里，
-- End 会在 onTick 之前把 u15 清掉，tryJump 永远读到 false。
-- 旧实现为什么「一开一关就整体卡死」：关闭时无条件调
-- VirtualInputManager:SendKeyEvent(false, Space) —— 这条会把客户端冻住好几秒，
-- 卡的时候整帧都停，连 print 都出不来（所以日志里一条 [BH] 都没有）。
-- 不是"空格键残留按住"，是 VIM 这条注入通道本身有毒。
--
-- 现在的硬规则：
--   1) 首选 firesignal 手机端跳跃按钮（main.txt:31/2118 → updateJumpMobile → u15=true），
--      它直接调函数、不经过按键状态机，天生没有"按住不放"的问题，也不碰输入管线。
--   2) 退化到执行器自带的 keypress（不是 VIM）；只有真的按下过才需要释放。
--   3) 落地判定用游戏自己的 getIsGrounded，比射线准。
--   4) 关闭时先断开连接、先打印，再做收尾；收尾全部 pcall，任何一步出事都不影响后续。
--   5) 完全不用 VirtualInputManager。要在 xgs.lua 里合成键盘输入，一律走执行器的 keypress/keyrelease。
-- 顶层 local 只剩 200 个名额, 所以实现收进 do 块, 只留 BH / bhSetEnabled 露在外。
local BH, bhSetEnabled
do
local bhLast, bhConn = 0, nil
local bhApi = nil            -- "signal" | "press" | nil(未知)
local bhState = 0            -- 0=空闲 1=已发请求等离地回执 2=空中
local bhDownAt, bhFails, bhWarned = 0, 0, false
local bhWasHeld = false
local bhRetryGap = 0.04
local bhHeld = false         -- 只有"合成按键"路径才需要记这个
local bhParams = RaycastParams.new()
bhParams.FilterType = Enum.RaycastFilterType.Exclude
BH = {
    On = false, Gap = 0.01, Reach = 0.75, Timeout = 0.15, HoldOnly = true,
    -- ── 连跳增强 ───────────────────────────────────────────────
    -- 兔子跳"快不起来"的真正原因不是跳得不够勤, 而是这三处:
    --   ① frictionAmount=5: 每着地一 tick 就扣 |v|*5*dt ≈ 7.8% 速度。
    --      以前 Gap=0.06s ≈ 4 tick, 一跳就掉 27%, 攒的速度全喂给它了。
    --   ② stamina.jumpCost=0.3125 (上限 1): 只能连跳 3 下, 之后必须在地上
    --      等 0.4s 回体力 —— 那段时间摩擦照样在扣, 越等越慢。
    --   ③ maxSpeed.air=30 units=2.25 studs: 空中加速的"目标投影速度"只有 2.25,
    --      控制器每 tick 最多补 (目标-当前投影), 所以再怎么甩鼠标也涨不动。
    -- 这里只放开关, 真正写 config 的是 MOVE.apply()。
    Boost      = true,   -- 总开关: 开着才动下面三项
    Friction   = 0,      -- 落地摩擦 (原版 5), 0 = 着陆一点速度都不掉
    AirMax     = 30,     -- 空中最大速度 (studs/s), 原版 2.25, 0 = 不动
    InfStamina = true,   -- 连跳不扣体力 (不然 3 下就得在地上干等)
}

--- 只走"按下"这一半。返回 true 表示请求确实发出去了。
--- 首选新版 CharacterController.touch_action("jump", true)，与触控按钮走同一条原生入口；
--- 执行器不支持时回落到 keypress（不走 VirtualInputManager，避免卡死）。
local function bhPress()
    local move = Runtime.Game:module("Move")
    if move and type(move.touch_action) == "function" then
        if pcall(move.touch_action, "jump", true) then
            bhApi, bhHeld = "touch", true
            return true
        end
    end
    -- 执行器自带的 keypress（走真实按键，但由执行器而不是 VIM 注入）
    if type(keypress) == "function" and type(keyrelease) == "function" then
        if pcall(keypress, 0x20) then bhApi = "press"; bhHeld = true; return true end
    end
    return false
end

--- 松开。只有真的按下过（bhHeld）才需要，且用和按下同一条 API。
local function bhRelease()
    if not bhHeld then return end
    bhHeld = false
    if bhApi == "touch" then
        local move = Runtime.Game:module("Move")
        if move and type(move.touch_action) == "function" then
            if not pcall(move.touch_action, "jump", false) then bhApi = nil end
        else
            bhApi = nil
        end
    elseif bhApi == "press" then
        if type(keyrelease) == "function" then
            if not pcall(keyrelease, 0x20) then bhApi = nil end
        else
            bhApi = nil
        end
    end
end

--- 关闭/卸载时的兜底释放。只碰"自己真的按下过"的那条通道，
--- 不再无脑调 VIM —— 那正是之前"一关就整体卡死"的元凶。
local function bhForceRelease()
    local wasHeld, usedApi = bhHeld, bhApi
    bhHeld = false
    if wasHeld and usedApi == "touch" then
        local move = Runtime.Game:module("Move")
        if move and type(move.touch_action) == "function" then
            pcall(move.touch_action, "jump", false)
        end
    elseif wasHeld and usedApi == "press" and type(keyrelease) == "function" then
        pcall(keyrelease, 0x20)
    end
end

--- 跳跃键是不是按着。
--- 先看 Space, 再看手柄 A; 最后读游戏自己的按键表 (config.txt: jump = Space/ButtonA),
--- 玩家改过键位也能跟得上。注意 tryJump 的 u15 只会被消费一次,
--- 所以"按住空格"本身不会连跳 —— 每回落一次还得我们补一发请求。
local _bhJumpKeys = nil
local function bhJumpHeld()
    local keys = Runtime.Game:module("Keys")
    local list = keys and keys.get_keybind("jump") or {Enum.KeyCode.Space, Enum.KeyCode.ButtonA}
    for _, key in ipairs(list) do
        if typeof(key) == "EnumItem" and tostring(key.EnumType) == "Enum.KeyCode" then
            if UserInputService:IsKeyDown(key) then return true end
            for _, pad in ipairs(UserInputService:GetConnectedGamepads()) do
                if UserInputService:IsGamepadButtonDown(pad, key) then return true end
            end
        end
    end
    return false
end

--- 是否着地。优先问游戏：main.txt:2014-2017 的 u17 经 getIsGrounded 导出。
local function bhGrounded(char, hrp)
    local controller = Runtime.Game:module("Move")
    return controller and controller.is_grounded() == true or false
end

--- 有没有按着移动键。连跳增强要靠它决定"摩擦要不要归零" ——
--- 摩擦一旦长期为 0，松开方向键后人会一直滑不停，所以只在真的在走的时候才关。
local bhMoveKeys = { Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D }
local function bhMoveHeld()
    local uis = UserInputService
    for i = 1, 4 do
        if uis:IsKeyDown(bhMoveKeys[i]) then return true end
    end
    return false
end

local function bhStep()
    if not BH.On then return end
    -- Held / Move 每帧刷新，MOVE.apply() 读它们决定摩擦（见那边的说明）
    local held = bhJumpHeld()
    local pressed = held and not bhWasHeld
    bhWasHeld = held
    BH.Held = held
    BH.Move = bhMoveHeld()
    if BH.HoldOnly and not held then
        -- 松开跳跃键: 立刻停手, 把可能残留的合成按键放掉
        if bhState == 1 then bhRelease() end
        bhState, bhLast = 0, 0
        return
    end
    if UserInputService:GetFocusedTextBox() then
        bhRelease()
        BH.Held, BH.Move = false, false
        bhState = 0
        return
    end
    local ch = LocalPlayer.Character
    if not ch or not ch.Parent then
        bhRelease(); bhState = 0
        return
    end
    local hum = ch:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        bhRelease(); bhState = 0
        return
    end
    local hrp = ch.PrimaryPart or ch:FindFirstChild("HumanoidRootPart")
    local now = os.clock()
    local grounded = bhGrounded(ch, hrp)

    -- A physical press already queued the controller's jump request. The mobile
    -- callback clears that request when called during jumpRequestCooldown.
    -- Observe the native request first instead of firing a duplicate button click.
    if pressed and grounded then
        bhRelease()
        bhState, bhDownAt, bhLast = 1, now, now
        return
    end

    if bhState == 1 then
        -- 请求已发出，用"是否真的离地"当回执
        if not grounded then
            -- 离地了 = tryJump 成功，u15 已被 onTick 消费，此时松开绝对安全
            bhRelease()
            bhState = 2
            bhFails, bhWarned = 0, false
        elseif now - bhLast >= math.max(bhRetryGap, math.clamp(BH.Gap, 0.01, 1)) then
            -- Retry after the game's 30 ms request cooldown, not the 150 ms
            -- diagnostic timeout. Do not release a synthetic press until the
            -- next physics frame, so its End event cannot erase the new Begin.
            if bhHeld then
                bhRelease()
                bhState = 0
                return
            end
            bhLast = now
            bhPress()
            if now - bhDownAt >= math.clamp(BH.Timeout, 0.05, 1) then
                bhDownAt = now
                bhFails = bhFails + 1
            end
            if bhFails >= 20 and not bhWarned then
                bhWarned = true
                print("[BH] 连续 " .. tostring(bhFails) .. " 次没起跳，执行器的按键注入可能没进游戏输入管线（" .. tostring(bhApi) .. "）")
            end
        end
        return
    end

    if not grounded then
        -- 空中（自己跳的或被人顶起来），等落回地面，顺手确保键已松开
        bhState = 2
        bhRelease()
        return
    end

    -- Landing: queue the next jump immediately once the configured gap allows it.
    if bhState == 2 then bhState = 0 end
    if now - bhLast < math.clamp(BH.Gap, 0.01, 1) then return end

    bhLast = now
    bhDownAt = now
    if bhPress() then
        bhState = 1
    end
end

function bhSetEnabled(v)
    local on = (v == true)
    BH.On = on
    if on then
        if not bhConn then
            bhState, bhFails, bhWarned, bhWasHeld, bhLast = 0, 0, false, false, 0
        end
        if not bhConn then
            -- PreSimulation 在物理步与 Heartbeat 的 onTick 之前，
            -- 所以按下一定能被本帧的 tryJump 看到
            bhConn = reg(RunService.PreSimulation:Connect(function()
                pcall(bhStep)
            end))
        end
        print(string.format("[BH] 连跳开启  间距 %.2fs  增强=%s(摩擦 %s / 空中上限 %s / 免体力 %s)",
            BH.Gap, tostring(BH.Boost), tostring(BH.Friction), tostring(BH.AirMax), tostring(BH.InfStamina)))
        return
    end
    -- 关闭：先无条件把自己的开关和连接摘干净，保证不管后面出什么事都不会再发包
    if bhConn then
        pcall(function() bhConn:Disconnect() end)
        bhConn = nil
    end
    bhState, bhLast, bhWasHeld = 0, 0, false
    BH.Held, BH.Move = false, false
    bhFails, bhWarned = 0, false
    -- 先打印再收尾，这样万一收尾出问题，日志也能证明走到这里了
    print("[BH] 连跳关闭")
    pcall(bhRelease)
    pcall(bhForceRelease)
end
end -- do 块结束（连跳）

-- ============================================================
-- 圆形雷达
-- ============================================================
local INF: {[string]: any} = {
    RadarOn=false, RadarRadius=140,
    -- 雷达升级项 (2026-11-17)
    RadarSize = 180,      -- 直径 (px)
    RadarArrow = true,    -- 敌人朝向箭头
    RadarName = false,    -- 名字 + 距离 (雷达点上)
    RadarHeight = true,   -- 高差标记 ↑/↓
    RadarAllies = true,   -- 显示队友
    RadarDrag = true,     -- 可拖动
}
local espGui = Instance.new("ScreenGui")
espGui.Name = TAG
espGui.DisplayOrder = 953
espGui.ResetOnSpawn = false
espGui.Archivable = false
espGui.Parent = HUI


local radar = Instance.new("Frame")
radar.Size = UDim2.fromOffset(INF.RadarSize, INF.RadarSize)
radar.Position = UDim2.new(0,24,1,-204)
radar.BackgroundColor3 = Color3.fromRGB(12,14,18)
radar.BackgroundTransparency = 0.35
radar.Visible = false
radar.Active = true
radar.Parent = espGui
Instance.new("UICorner", radar).CornerRadius = UDim.new(0.5,0)
local rs = Instance.new("UIStroke", radar)
rs.Color = Color3.fromRGB(120,200,255)
rs.Thickness = 1.5

-- 中心点 + 正前方刻度: 雷达随视角旋转, 没有参考物时很难判断"哪边是前"
do
    local c = Instance.new("Frame")
    c.Size = UDim2.fromOffset(3,3)
    c.AnchorPoint = Vector2.new(0.5,0.5)
    c.Position = UDim2.fromScale(0.5,0.5)
    c.BackgroundColor3 = Color3.fromRGB(160, 200, 255)
    c.BorderSizePixel = 0
    c.Parent = radar
    Instance.new("UICorner", c).CornerRadius = UDim.new(1,0)
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(2,10)
    f.AnchorPoint = Vector2.new(0.5,0)
    f.Position = UDim2.new(0.5,0,0,3)
    f.BackgroundColor3 = Color3.fromRGB(120,200,255)
    f.BackgroundTransparency = 0.25
    f.BorderSizePixel = 0
    f.Parent = radar
end

--- 尺寸变更时统一走这里 (UI 滑条 / 初始化)
local function radarApplySize()
    local s = math.clamp(INF.RadarSize or 180, 120, 320)
    radar.Size = UDim2.fromOffset(s, s)
end
radarApplySize()

-- 拖拽: 按住雷达往哪拖往哪走, 松手停在原地 (夹在屏幕内)
local radarDragging, radarDragOff
local function radarGuiMouse()
    local m = UserInputService:GetMouseLocation()
    local ok, inset = pcall(function() return game:GetService("GuiService"):GetGuiInset() end)
    if ok and inset then m = Vector2.new(m.X - inset.X, m.Y - inset.Y) end
    return m
end
reg(radar.InputBegan:Connect(function(input)
    if INF.RadarDrag == false then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        radarDragging = true
        local m = radarGuiMouse()
        local gp = radar.AbsolutePosition
        radarDragOff = Vector2.new(m.X - gp.X, m.Y - gp.Y)
    end
end))
reg(UserInputService.InputChanged:Connect(function(input)
    if not radarDragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local m = radarGuiMouse()
    local size = radar.AbsoluteSize
    local x = math.clamp(m.X - (radarDragOff and radarDragOff.X or size.X / 2), 0, cam.ViewportSize.X - size.X)
    local y = math.clamp(m.Y - (radarDragOff and radarDragOff.Y or size.Y / 2), 0, cam.ViewportSize.Y - size.Y)
    radar.Position = UDim2.fromOffset(x, y)
end))
reg(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then radarDragging = false end
end))

local radarBlips = {}
local radarC4 = nil

--- 一个雷达点 = 容器(定位) + 圆点(队伍色) + 朝向箭头 + 文字标签(名字/距离/高差)
local function makeBlip()
    local root = Instance.new("Frame")
    root.Size = UDim2.fromOffset(0, 0)
    root.BackgroundTransparency = 1
    root.AnchorPoint = Vector2.new(0.5, 0.5)
    root.Parent = radar

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(9, 9)
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.Position = UDim2.fromScale(0.5, 0.5)
    dot.BorderSizePixel = 0
    dot.Parent = root
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    -- 朝向箭头: 默认指向"上"(远离你), Rotation 按敌人真实朝向转
    local arrow = Instance.new("Frame")
    arrow.Size = UDim2.fromOffset(3, 11)
    arrow.AnchorPoint = Vector2.new(0.5, 1)
    arrow.Position = UDim2.fromScale(0.5, 0.5)
    arrow.BorderSizePixel = 0
    arrow.Parent = root
    Instance.new("UICorner", arrow).CornerRadius = UDim.new(1, 0)

    local tag = Instance.new("TextLabel")
    tag.Size = UDim2.fromOffset(120, 12)
    tag.AnchorPoint = Vector2.new(0.5, 0)
    tag.Position = UDim2.new(0.5, 0, 0.5, 8)
    tag.BackgroundTransparency = 1
    tag.TextSize = 10
    tag.Font = Enum.Font.GothamMedium
    tag.TextStrokeTransparency = 0.4
    tag.Text = ""
    tag.Visible = false
    tag.Parent = root

    return { root = root, dot = dot, arrow = arrow, tag = tag }
end

local function teamColor(char)
    local t = characterTeam(char)
    if t == "土匪" then return UI_COLORS.radarT end
    if t == "警察" then return UI_COLORS.radarCT end
    return Color3.fromRGB(200,200,200)
end

reg(Runtime.UIConnect("Radar", 0.025, function()
    -- Radar owns its blips; player labels are rendered by the unified ESP.
    if not INF.RadarOn then
        for plr, blip  in pairs(radarBlips) do blip.root:Destroy(); radarBlips[plr] = nil end
        if radarC4 then radarC4.root.Visible = false end
        return
    end

    local camera = Workspace.CurrentCamera
    if not camera then return end
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local look = camera.CFrame.LookVector
    local right = camera.CFrame.RightVector
    local fwdXZ = Vector3.new(look.X, 0, look.Z).Unit
    local rightXZ = Vector3.new(right.X, 0, right.Z).Unit

    local seen = {}
    -- 自动缩放: 取最远敌人, 让所有人都落在圆里 (等于取消距离限制)
    local effR = INF.RadarRadius
    if INF.RadarOn and INF.RadarAuto and myRoot then
        local far = 0
        for _, entry in ipairs(PL.enemies(false)) do
            local r2, h2 = entry.root, entry.hum
            if r2 and h2 and h2.Health > 0 then
                far = math.max(far, (r2.Position - myRoot.Position).Magnitude)
            end
        end
        effR = math.max(INF.RadarRadius, far * 1.08)
    end
    INF.EffR = effR
    for _, entry in ipairs(PL.enemies(false)) do
        local plr = entry.plr
        local char = entry.char
        local hum = entry.hum
        local head = char and (char:FindFirstChild("Head") or char:FindFirstChild("head"))
        local root = entry.root
        if char and hum and head and root and hum.Health > 0 then
                seen[plr] = true
                local color = teamColor(char)
                if INF.RadarOn and myRoot then
                    local ally = false
                    do
                        local mine = characterTeam(myChar)
                        local theirs = characterTeam(char)
                        ally = mine ~= nil and theirs ~= nil and mine == theirs
                    end
                    local blip = radarBlips[plr]
                    if blip and (INF.RadarAllies == false and ally) then
                        -- 关了"显示队友": 直接藏, 不销毁 (再打开立刻回来)
                        blip.root.Visible = false
                    else
                        if not blip then blip = makeBlip(); radarBlips[plr] = blip end
                        local rel = root.Position - myRoot.Position
                        local fx = rel.X*fwdXZ.X + rel.Z*fwdXZ.Z
                        local rx = rel.X*rightXZ.X + rel.Z*rightXZ.Z
                        local half = math.max(30, (INF.RadarSize or 180) / 2 - 10)
                        local sx = (rx/effR)*half
                        local sy = (-fx/effR)*half
                        local d = math.sqrt(sx*sx + sy*sy)
                        if d > half then sx = sx/d*half; sy = sy/d*half end
                        blip.root.Position = UDim2.new(0.5, sx, 0.5, sy)
                        blip.root.Visible = true
                        blip.dot.BackgroundColor3 = color

                        -- 朝向箭头: 把敌人看向的方向换算到"相机坐标系"里
                        --   前向分量 efx + 右向分量 erx → atan2 得出屏幕上的朝向角
                        --   0° = 背对你跑, 90° = 横着, 180° = 朝你冲
                        local eLook = root.CFrame.LookVector
                        local efx = eLook.X*fwdXZ.X + eLook.Z*fwdXZ.Z
                        local erx = eLook.X*rightXZ.X + eLook.Z*rightXZ.Z
                        if INF.RadarArrow == false then
                            blip.arrow.Visible = false
                        else
                            blip.arrow.Visible = true
                            blip.arrow.Rotation = math.deg(math.atan2(erx, efx))
                            blip.arrow.BackgroundColor3 = color
                        end

                        -- 名字 / 距离 / 高差
                        if INF.RadarName then
                            local dist = math.sqrt(rel.X*rel.X + rel.Z*rel.Z)
                            local hTxt = ""
                            if INF.RadarHeight and math.abs(rel.Y) >= 3 then
                                hTxt = rel.Y > 0 and " ↑" or " ↓"
                            end
                            blip.tag.Text = string.format("%s %dm%s", entry.displayName or plr.Name, math.floor(dist + 0.5), hTxt)
                            blip.tag.TextColor3 = color
                            blip.tag.Visible = true
                        else
                            blip.tag.Visible = false
                        end
                    end
                end
            end
    end
    for plr, blip in pairs(radarBlips) do
        if not seen[plr] then blip.root:Destroy(); radarBlips[plr] = nil end
    end
    -- C4 位置 (雷达上单独一个橙点)
    if INF.RadarOn and INF.RadarC4 ~= false and myRoot then
        local c4 = Workspace:FindFirstChild("PlantedC4")
        local match = Runtime.Game:module("Match")
        local position = c4 and match and match.get_planted_bomb_center()
        radarC4 = radarC4 or makeBlip()
        if position then
            local rel = position - myRoot.Position
            local fx = rel.X*fwdXZ.X + rel.Z*fwdXZ.Z
            local rx = rel.X*rightXZ.X + rel.Z*rightXZ.Z
            local half = math.max(30, (INF.RadarSize or 180) / 2 - 10)
            local rr = INF.EffR or INF.RadarRadius
            local sx = (rx/rr)*half
            local sy = (-fx/rr)*half
            local d = math.sqrt(sx*sx + sy*sy)
            if d > half then sx = sx/d*half; sy = sy/d*half end
            radarC4.root.Position = UDim2.new(0.5, sx, 0.5, sy)
            radarC4.dot.BackgroundColor3 = Color3.fromRGB(255,180,60)
            radarC4.dot.Size = UDim2.fromOffset(10,10)
            radarC4.arrow.Visible = false
            radarC4.tag.Visible = false
            radarC4.root.Visible = true
        else
            radarC4.root.Visible = false
        end
    elseif radarC4 then
        radarC4.root.Visible = false
    end

    radar.Visible = INF.RadarOn and myRoot ~= nil
end))

-- ============================================================
-- 默认刀换皮 (手持默认刀时, 本地视角显示成指定刀, 如爪子刀)
-- ============================================================
-- 注意: 整段包在 do...end 里, 避免主 chunk 局部寄存器超过 Luau 的 200 上限
local DK = {On = false, Clear = function() end}

-- 整个增强包收进一个函数: 主 chunk 只留 PL 一个局部,
-- 里面几十个模块变量占的是 PL.Init 自己的 200 寄存器池,
-- 不再和主 chunk 叠加 (实测执行器在 GRN 的 nextCalc 处顶爆过)。
function PL.Init()

function PL.addCleanup(fn)
    table.insert(PL.cleanups, fn)
end

-- ---------- 0. 公共工具 ----------
do
    PL.Sound       = game:GetService("SoundService")
    PL.Tween       = game:GetService("TweenService")

    function PL.mb(name)
        return Runtime.Game:bindable(name)
    end

    function PL.notify(title, desc)
        pcall(function() Library:Notify({Title = title, Description = desc, Time = 4}) end)
    end

    -- 屏幕尺寸 / 垂直 FOV
    function PL.viewport()
        local cam = Workspace.CurrentCamera
        if not cam then return 1280, 720, 70 end
        local v = cam.ViewportSize
        return v.X, v.Y, cam.FieldOfView
    end

    -- 我手上那把枪的模型 (Character.Gun) 与名字
    function PL.myGun()
        return Runtime.Game:worldModel(LocalPlayer.Character), Runtime.Game:weaponName()
    end

    -- 队伍以 PlayerStates.Team 为准 (全 dump 都这么判, 比看 Backpack 可靠)
    --
    -- ★ 缓存 0.2 秒: 调用点有 6 处, 其中几处在每帧循环里 (雷达 / 自瞄 / ESP),
    --   每次都是 2 次 FindFirstChild + 1 次 .Value。换队是低频事件,
    --   200ms 的延迟肉眼看不出, 但 namecall 少掉一大半。
    function PL.teamOf(plr)
        return Runtime.Game:team(plr)
    end

    -- 敌方玩家列表 (只排除队友和观战)
    --
    -- ★ 性能热点 (2026-11-15 重写):
    --   这条被 6 个渲染循环各自每帧调用 (7159 / 7241 / 7804 / 7889 / 7959 / 8383)。
    --   原实现每次调用都要 GetPlayers() + 每人 4~6 次实例查找
    --   (Character / Humanoid / HumanoidRootPart / PlayerStates / Team)，
    --   12 人一局就是每帧 ~500 次 namecall —— 而这一帧里 6 次扫的是同一批人。
    --   现在改成: 扫描结果按"时间片"缓存, 同一片内所有调用方共用一次扫描，
    --   namecall 直接降到 1/6; 返回的仍是每人一份新表，调用方语义完全不变
    --   (谁要拿去做长期引用、谁要改字段都不会影响到别人)。
    local scanStamp = nil
    local scanMyTeam
    local sPlr, sChar, sHum, sRoot, sTeam, sDisplay = {}, {}, {}, {}, {}, {}
    local sCount = 0

    -- 时间片 1/120 秒: 60fps 下一帧最多扫 1~2 次 (原来固定 6 次),
    -- 120fps 以上正好一帧一次。取不到更细的帧号时不冒险 —— 宁可多扫。
    local SCAN_GRAIN = 120

    local function scanFrame()
        local stamp = math.floor(os.clock() * SCAN_GRAIN)
        if scanStamp == stamp then return end
        scanStamp = stamp

        scanMyTeam = PL.teamOf(LocalPlayer)
        local match = Runtime.Game:module("Match")
        local n = 0
        -- 玩家优先走旧版 Character / Team 路径；只有直接读取失败时才回落到 Match。
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local ch  = plr.Character
                if not ch and match and type(match.get_character) == "function" then
                    local ok, value = pcall(match.get_character, plr)
                    if ok and typeof(value) == "Instance" then ch = value end
                end
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                local root = ch and ch:FindFirstChild("HumanoidRootPart")
                local tm = PL.teamOf(plr)
                if tm ~= "T" and tm ~= "CT" and match and type(match.get_team) == "function" then
                    local ok, value = pcall(match.get_team, plr)
                    if ok then tm = value end
                end
                -- 队伍属性拿不到时也保留存活玩家，避免整块玩家信息 ESP 一起消失；
                -- PL.enemies(true) 仍会按能读到的队伍过滤队员。
                if ch and hum and root and hum.Health > 0 then
                    n = n + 1
                    sPlr[n], sChar[n], sHum[n], sRoot[n], sTeam[n] = plr, ch, hum, root, tm
                    sDisplay[n] = plr.Name
                end
            end
        end
        -- Bots 单独一轮，每个 Bot 用 pcall 隔离；单个 Bot 数据异常不会影响玩家信息。
        if match then
            local bots
            if type(match.get_bots) == "function" then
                local ok, list = pcall(match.get_bots)
                if ok and type(list) == "table" then bots = list end
            elseif type(match.get_participants) == "function" then
                local ok, list = pcall(match.get_participants)
                if ok and type(list) == "table" then
                    bots = {}
                    for _, entity in ipairs(list) do
                        if typeof(entity) == "Instance" and not entity:IsA("Player") then
                            bots[#bots + 1] = entity
                        end
                    end
                end
            end
            for _, bot in ipairs(bots or {}) do
                if typeof(bot) == "Instance" and not bot:IsA("Player") then
                    local ok, values = pcall(function()
                        local ch
                        if type(match.get_character) == "function" then
                            local cok, value = pcall(match.get_character, bot)
                            if cok and typeof(value) == "Instance" then ch = value end
                        end
                        if not ch then
                            local cv = bot:FindFirstChild("CharacterValue")
                            if cv and cv.Value and cv.Value:IsA("Model") then ch = cv.Value end
                        end
                        if not ch and bot:IsA("Model") then ch = bot end
                        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                        local root = ch and ch:FindFirstChild("HumanoidRootPart")
                        local tm
                        if type(match.get_team) == "function" then
                            local tok, team = pcall(match.get_team, bot)
                            if tok then tm = team end
                        end
                        if tm ~= "T" and tm ~= "CT" then
                            local tok, team = pcall(PL.teamOf, bot)
                            if tok then tm = team end
                        end
                        if not (ch and hum and root and hum.Health > 0) then
                            return nil
                        end
                        local display = bot.Name
                        if type(match.get_display_name) == "function" then
                            local dok, name = pcall(match.get_display_name, bot)
                            if dok and type(name) == "string" then display = name end
                        end
                        return { ch, hum, root, tm, display }
                    end)
                    if ok and type(values) == "table" then
                        n = n + 1
                        sPlr[n], sChar[n], sHum[n], sRoot[n], sTeam[n], sDisplay[n] =
                            bot, values[1], values[2], values[3], values[4], values[5]
                    end
                end
            end
        end
        -- 清掉上一轮多出来的槽位, 否则上把的玩家会一直挂在表尾
        for i = n + 1, sCount do
            sPlr[i], sChar[i], sHum[i], sRoot[i], sTeam[i], sDisplay[i] = nil, nil, nil, nil, nil, nil
        end
        sCount = n
    end

    function PL.enemies(checkTeam)
        scanFrame()
        local out = {}
        local myTeam = scanMyTeam
        for i = 1, sCount do
            local tm = sTeam[i]
            if not (checkTeam and myTeam and tm and tm == myTeam) then
                out[#out + 1] = {
                    plr = sPlr[i], char = sChar[i], hum = sHum[i], root = sRoot[i], team = tm,
                    displayName = sDisplay[i],
                }
            end
        end
        return out
    end

    -- ============================================================
    -- 静默选点 —— 直接移植 ugc.lua 的版本 (2026-11-15 替换原来的点云)
    --   ugc 那套只有两种打法:
    --     · 指定部位: 取该部位中心, 一条射线验可见
    --     · 漏打: 每个部位切 n³ 个点 (n=10 → 1000 点), 部位按"中心离准星多远"
    --       排队, 中心露着就打中心; 中心被挡才在格子里找露出来的那一块,
    --       游标跨帧推进, 所以几帧下去能扫到很深的位置
    --   为什么换掉点云: 点云要预测/插值/自适应铺点, 参数多、路径长,
    --   出问题时很难判断是哪一层吃掉的; ugc 这套只有"选人 → 选点 → 改方向"。
    -- ============================================================
    do
        local PARTS = {
            "Head", "UpperTorso", "LowerTorso",
            "RightUpperArm", "RightLowerArm", "RightHand",
            "LeftUpperArm", "LeftLowerArm", "LeftHand",
            "RightUpperLeg", "RightLowerLeg", "RightFoot",
            "LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
            "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg",
        }
        -- UI 上的部位名 → 真实 R15/R6 部件名
        local WANT = {
            ["头"]     = { "Head" },
            ["胸"]     = { "UpperTorso", "Torso" },
            ["腹"]     = { "LowerTorso", "Torso" },
            ["骨盆"]   = { "HumanoidRootPart", "Torso" },
        }

        local GRID, CURS = {}, {}      -- char -> { [部件名] = {...} } / 游标
        local held, heldAt = nil, 0    -- 漏打扫到的点缓存 (预算用完时撑住)
        local losP

        function SAU.saSet360(enabled)
            SA_SET.ThreeSixty = enabled == true
            saAimPos, saAimAt, saAimCool = nil, 0, 0
            held, heldAt = nil, 0
            if SA_SET.ThreeSixty then silentCircle.Visible = false end
        end

        function SAU.awSet(enabled)
            if enabled == true then
                local ok, reason = pcall(function() Runtime.Game:must("Ballistics") end)
                if not ok then
                    enabled = false
                    if Options.SilentAW then Options.SilentAW:SetValue(false, true) end
                    PL.notify("Auto Wall", tostring(reason))
                end
            end
            SA_SET.AutoWall = enabled == true
            SAU.awRestore()
            saAimPos, saAimAt, saAimCool = nil, 0, 0
            held, heldAt = nil, 0
        end

        function SAU.awMinDamage(value)
            local number = tonumber(value)
            if not number or number ~= number then number = 20 end
            SA_SET.MinDamage = math.clamp(math.floor(number + 0.5), 20, 99)
            SAU.awRestore()
            saAimPos, saAimAt, saAimCool = nil, 0, 0
            held, heldAt = nil, 0
        end

        -- A 360-degree view has no finite screen radius. Rank it by angular
        -- distance from the camera's look direction, including sides and rear.
        function SAU.saPointScore(cam, center, position)
            local delta = position - cam.CFrame.Position
            local distance = delta.Magnitude
            if distance ~= distance or distance == math.huge or distance < 1e-5 then return nil end
            if SA_SET.ThreeSixty then
                local look = cam.CFrame.LookVector
                if look.Magnitude < 1e-5 then return nil end
                local dot = look.Unit:Dot(delta / distance)
                return math.acos(math.clamp(dot, -1, 1)), distance
            end
            local point = cam:WorldToViewportPoint(position)
            if point.Z <= 0 then return nil end
            local pixels = (Vector2.new(point.X, point.Y) - center).Magnitude
            if pixels == pixels and pixels <= SA_SET.FOV then return pixels, distance end
            return nil
        end

        local function losParams()
            if not losP then
                losP = RaycastParams.new()
                losP.FilterType = Enum.RaycastFilterType.Exclude
                losP.IgnoreWater = false
            end
            return losP
        end

        -- 只让地图几何挡: 角色/相机/尸体全排掉, 否则队友站前面就判成"看不见"
        local function refreshExclude()
            local ex = {}
            local own = LocalPlayer.Character
            if own then ex[#ex + 1] = own end
            for _, entry in ipairs(PL.enemies(false)) do
                if entry.char then ex[#ex + 1] = entry.char end
            end
            local cam = Workspace.CurrentCamera
            if cam then ex[#ex + 1] = cam end
            local rag = Workspace:FindFirstChild("Ragdolls")
            if rag then ex[#ex + 1] = rag end
            losParams().FilterDescendantsInstances = ex
        end

        -- All Auto Wall modes use the same current-weapon damage gate.
        local function visible(origin, pos, character, part)
            if SA_SET.BulletTP then return true end
            if SA_SET.AutoWall then
                local result = SAU.awSimulate(origin, pos, character, part, SA_RC)
                if not SAU.awAccept(result) then return false end
                SAU.awLast = result
                return true
            end
            if not SA_SET.WallCheck then return true end
            if SA_RC.budget <= 0 then return false end
            local direction = pos - origin
            if direction.Magnitude < 1 then return true end
            SA_RC.budget -= 1
            local busy = SA_RC.busy
            SA_RC.busy = true
            local ok, hit = pcall(function() return Workspace:Raycast(origin, direction, losParams()) end)
            SA_RC.busy = busy
            return ok and hit == nil
        end

        local function gridOf(char, name)
            local cache = GRID[char]
            if not cache then cache = {}; GRID[char] = cache end
            local g = cache[name]
            if g ~= nil then return g or nil end
            local part = char:FindFirstChild(name)
            if not (part and part:IsA("BasePart")) then
                cache[name] = false
                return nil
            end
            g = { part = part, n = 10, total = 1000 }
            cache[name] = g
            return g
        end

        -- 第 i 个采样点的局部坐标 —— 纯算术, 不建 15000 个 table
        local function gridLocal(g, i)
            local n = g.n
            local x = (i - 1) % n
            local y = math.floor((i - 1) / n) % n
            local z = math.floor((i - 1) / (n * n))
            local sz = g.part.Size
            return Vector3.new(
                (x + 0.5) / n * sz.X - sz.X * 0.5,
                (y + 0.5) / n * sz.Y - sz.Y * 0.5,
                (z + 0.5) / n * sz.Z - sz.Z * 0.5)
        end

        local function orderOf(char, cam, center)
            local order = {}
            for _, name in ipairs(PARTS) do
                local part = char:FindFirstChild(name)
                if part and part:IsA("BasePart") then
                    local d, distance = SAU.saPointScore(cam, center, part.Position)
                    if d then order[#order + 1] = { name = name, char = char, part = part, d = d, distance = distance } end
                end
            end
            table.sort(order, function(a, b)
                return a.d < b.d or a.d == b.d and a.distance < b.distance
            end)
            return order
        end

        -- 漏打: 露哪打哪
        local function exposed(char, origin, cam, center)
            local order = orderOf(char, cam, center)
            local curs = CURS[char]
            if not curs then curs = {}; CURS[char] = curs end
            local count = #order
            if count == 0 then return nil end

            -- ① 各部位中心：AutoWall 预算只有 4，分一半轮转，避免永远只测前几个部位。
            if SA_SET.AutoWall then
                local start = ((curs.__center or 0) % count) + 1
                local cap = math.max(1, math.floor(SA_RC.budget * 0.5))
                local tried = 0
                for k = 0, count - 1 do
                    if tried >= cap or SA_RC.budget <= 0 then break end
                    local o = order[(start + k - 1) % count + 1]
                    local g = gridOf(char, o.name)
                    if g and g.part.Parent then
                        tried += 1
                        if visible(origin, g.part.Position, char, g.part) then
                            curs[o.name] = 1
                            curs.__center = (start - 1 + k) % count
                            return g.part.Position, g.part, Vector3.zero
                        end
                    end
                end
                if tried > 0 then curs.__center = (start - 1 + tried) % count end
            else
                for _, o in ipairs(order) do
                    local g = gridOf(char, o.name)
                    if g and g.part.Parent then
                        if visible(origin, g.part.Position, char, g.part) then
                            curs[o.name] = 1
                            return g.part.Position, g.part, Vector3.zero
                        end
                    end
                end
            end

            -- ② 逐部位扫格子。AutoWall 下每次轮转起始部位，每部位只取 1 点。
            local gridStart = 1
            if SA_SET.AutoWall then gridStart = ((curs.__grid or 0) % count) + 1 end
            local gridTried = 0
            for step = 0, count - 1 do
                if SA_RC.budget <= 0 then break end
                local o = order[(gridStart + step - 1) % count + 1]
                local g = gridOf(char, o.name)
                if g and g.part.Parent then
                    gridTried += 1
                    local quota = math.max(6, math.floor(SA_RC.budget * 0.5))
                    if SA_SET.AutoWall then quota = 1 end
                    local i = curs[o.name] or 1
                    while quota > 0 and SA_RC.budget > 0 do
                        local lp = gridLocal(g, i)
                        local w = g.part.CFrame:PointToWorldSpace(lp)
                        i = i % g.total + 1
                        quota = quota - 1
                        if visible(origin, w, char, g.part) then
                            curs[o.name] = i
                            if SA_SET.AutoWall then curs.__grid = (gridStart - 1 + step) % count end
                            return w, g.part, lp
                        end
                    end
                    curs[o.name] = i
                end
            end
            if SA_SET.AutoWall and gridTried > 0 then
                curs.__grid = (gridStart - 1 + gridTried) % count
            end
            return nil
        end

        -- 每 30Hz 调一次 (由下面的静默循环驱动), 返回世界坐标或 nil
        function SAU.ugPick(cam, center)
            SAU.awRestore()
            if not cam then return nil end
            local origin = Runtime.NativeOrigin() or cam.CFrame.Position
            refreshExclude()

            local list = PL.enemies(SA_SET.TeamCheck)
            if #list == 0 then return nil end
            SA_RC.budget = SA_SET.AutoWall and 4 or 60
            -- Score body parts across all players, including parts whose head is outside FOV.
            if SA_SET.HitPart == "准星最近" then
                local parts = {}
                for _, enemy in ipairs(list) do
                    for _, entry in ipairs(orderOf(enemy.char, cam, center)) do
                        parts[#parts + 1] = entry
                    end
                end
                table.sort(parts, function(a, b)
                    return a.d < b.d or a.d == b.d and a.distance < b.distance
                end)
                local total = #parts
                if total == 0 then return nil end
                local start = SA_SET.AutoWall and ((SA_RC.awRotate % total) + 1) or 1
                local tried = 0
                for step = 0, total - 1 do
                    if (SA_SET.WallCheck or SA_SET.AutoWall) and SA_RC.budget <= 0 then break end
                    local entry = parts[((start + step - 1) % total) + 1]
                    tried += 1
                    if visible(origin, entry.part.Position, entry.char, entry.part) then
                        return entry.part.Position
                    end
                end
                if SA_SET.AutoWall and tried > 0 then
                    SA_RC.awRotate = (start - 1 + tried) % total
                end
                return nil
            end

            -- Normal FOV uses projected pixels; 360 uses the full 3D direction.
            local cands = {}
            for _, e in ipairs(list) do
                local head = e.char:FindFirstChild("Head") or e.char:FindFirstChild("UpperTorso")
                if head then
                    local d, distance = SAU.saPointScore(cam, center, head.Position)
                    if d then cands[#cands + 1] = { e = e, d = d, distance = distance } end
                end
            end
            if #cands == 0 then return nil end
            table.sort(cands, function(a, b)
                return a.d < b.d or a.d == b.d and a.distance < b.distance
            end)

            local mode = SA_SET.HitPart
            -- Candidate checks, body centers and grid samples share sixty rays per tick.
            -- AutoWall only has four simulations, so rotate the candidate window across ticks.
            local limit = math.min(#cands, SA_SET.ThreeSixty and 60 or 6)
            local rotate = SA_SET.AutoWall
            local start = rotate and ((SA_RC.awRotate % limit) + 1) or 1
            local tried = 0
            for step = 0, limit - 1 do
                local i = rotate and (((start + step - 1) % limit) + 1) or (step + 1)
                if (SA_SET.WallCheck or SA_SET.AutoWall) and SA_RC.budget <= 0 then break end
                tried += 1
                local e = cands[i].e
                local char = e.char

                if mode == "漏打" then
                    local w, part, lp = exposed(char, origin, cam, center)
                    if w then
                        held, heldAt = { char = char, part = part, lp = lp }, os.clock()
                        return w
                    end
                    -- Recheck a cached point; a newly closed wall invalidates it.
                    if held and held.char == char and held.part and held.part.Parent
                        and os.clock() - heldAt < 0.35 then
                        local cached = held.part.CFrame:PointToWorldSpace(held.lp)
                        if visible(origin, cached, char, held.part) then return cached end
                    end
                else
                    -- 指定部位：被挡时回退上胸。
                    local names = WANT[mode] or { "Head" }
                    local part
                    for _, nm in ipairs(names) do
                        local p = char:FindFirstChild(nm)
                        if p and p:IsA("BasePart") then part = p; break end
                    end
                    if part then
                        if visible(origin, part.Position, char, part) then
                            return part.Position
                        end
                        -- 指定的部位被挡: 退一步打上胸, 再不行就换下一个人
                        local up = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
                        if up and up ~= part and visible(origin, up.Position, char, up) then
                            return up.Position
                        end
                    end
                end
            end
            if rotate and tried > 0 then
                SA_RC.awRotate = (start - 1 + tried) % limit
            end
            return nil
        end
    end

    function PL.fmtTime(sec)
        sec = math.max(0, math.floor(sec))
        return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
    end
end

-- ---------- 0b. 统一 GUI 容器 ----------
do
    local g = Instance.new("ScreenGui")
    g.Name         = TAG .. "_pl"
    g.DisplayOrder = 951
    g.ResetOnSpawn = false
    g.Archivable   = false
    g.IgnoreGuiInset = true
    g.Parent       = HUI
    PL.gui = g
end

-- ============================================================
-- 1. 真实弹道预览 (实测轨迹)
--    Gun.get_crosshair_state().offset 返回当前累计后坐力偏移，
--    每次开火采样一次 -> 得到"这一发实际偏了多少度"。
-- ============================================================
do
    local BAL = { On = false, Max = 40, Flip = false, Size = 3 }
    PL.BAL = BAL

    local layer = Instance.new("Frame")
    layer.BackgroundTransparency = 1
    layer.Size = UDim2.fromScale(1, 1)
    layer.Visible = false
    layer.Parent = PL.gui

    local dots   = {}
    local points = {}   -- { pitchDeg, yawDeg }
    local lastAmmo, lastShot, lastGun = nil, 0, nil

    local function getDot(i)
        local d = dots[i]
        if not d then
            d = Instance.new("Frame")
            d.BorderSizePixel = 0
            d.AnchorPoint = Vector2.new(0.5, 0.5)
            d.BackgroundColor3 = Color3.fromRGB(120, 200, 255)
            d.Visible = false
            d.Parent = layer
            local c = Instance.new("UICorner", d)
            c.CornerRadius = UDim.new(1, 0)
            dots[i] = d
        end
        return d
    end

    local function clear()
        points = {}
        for _, d in ipairs(dots) do d.Visible = false end
        layer.Visible = BAL.On
    end

    local function recoilGun()
        local gun = Runtime.Game:module("Gun")
        if gun and type(gun.get_crosshair_state) == "function" then return gun end
        return nil
    end

    local function sample()
        local m = recoilGun()
        if not m then return end
        local ok, state = pcall(m.get_crosshair_state)
        if not ok or type(state) ~= "table" then return end
        local punch = state.offset
        if typeof(punch) ~= "Vector2" then return end
        table.insert(points, { punch.Y, -punch.X })
        while #points > BAL.Max do table.remove(points, 1) end
    end

    -- 开火检测: 弹匣数字变小
    local function watchAmmo()
        local gun = PL.myGun()
        if not gun then lastAmmo, lastGun = nil, nil; return end
        if gun ~= lastGun then
            lastGun, lastAmmo = gun, nil
            clear()
        end
        local n = Runtime.Game:ammo()
        if type(n) ~= "number" then return end
        if lastAmmo and n < lastAmmo then sample(); lastShot = os.clock() end
        if lastAmmo and n > lastAmmo then clear() end     -- 换弹/换枪 -> 重置
        lastAmmo = n
    end

    local function draw()
        if not BAL.On then
            if layer.Visible then layer.Visible = false end
            return
        end
        layer.Visible = true
        local vx, vy, fov = PL.viewport()
        local scale = (vy * 0.5) / math.tan(math.rad(fov) * 0.5)
        local cx, cy = vx * 0.5, vy * 0.5
        local sign = BAL.Flip and -1 or 1

        for i, p in ipairs(points) do
            local d = getDot(i)
            local dx = -math.tan(math.rad(p[2])) * scale * sign
            local dy = -math.tan(math.rad(p[1])) * scale * sign
            local sz = BAL.Size + (i == #points and 2 or 0)
            d.Size = UDim2.fromOffset(sz, sz)
            d.Position = UDim2.fromOffset(cx + dx, cy + dy)
            d.Visible = true
            d.BackgroundTransparency = 0.15 + 0.55 * (1 - i / math.max(1, #points))
        end
        for i = #points + 1, #dots do dots[i].Visible = false end

        -- 停火 1.2 秒后淡出, 避免一直糊在屏幕上
        if os.clock() - lastShot > 1.2 and #points > 0 then clear() end
    end

    reg(Runtime.UIConnect("BAL/RenderStepped", 0.025, function()
        if not BAL.On then return end
        watchAmmo()
        draw()
    end))

    function BAL.Set(on)
        BAL.On = on
        if not on then clear() end
        if on and not recoilGun() then
            PL.notify("弹道预览", "取不到 Recoil 模块, 轨迹将是空的")
        end
    end
    PL.addCleanup(function() BAL.Set(false); layer:Destroy() end)
end

-- ============================================================
-- 2. 压枪: 通过 Runtime.Game:setRecoil 缩放新版 RecoilPattern 的后坐力
--    get_offset / VIEW_PUNCH_SCALE；视角与弹道共用同一份偏移，无需钩子。
-- ============================================================
do
    local RCL = { On = false, Strength = 0.85 }
    PL.RCL = RCL
    function RCL.SetStrength(v)
        RCL.Strength = math.clamp(tonumber(v) or 0.85, 0, 1)
        Runtime.Game.RecoilStrength = RCL.Strength
        if RCL.On then Runtime.Game:setRecoil(Runtime.Game.NoRecoil, 1 - RCL.Strength) end
    end
    function RCL.Set(on)
        Runtime.Game:setRecoil(Runtime.Game.NoRecoil, on and (1 - RCL.Strength) or 1)
        RCL.On, Runtime.Game.RecoilControl = on == true, on == true
        Runtime.Game.RecoilStrength = RCL.Strength
    end
    PL.addCleanup(function() RCL.Set(false) end)
end

-- ============================================================
-- 3. C4 计时 + 能不能拆
--    拆包 10 秒 / 带包 5 秒; 预警/锁定由新版 Match 状态与 can_defuse_at 判断
-- ============================================================
do
    local C4T = { On = true, Fuse = 40, KitTime = 5, NoKitTime = 10, Margin = 0.4 }
    PL.C4T = C4T

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.AnchorPoint = Vector2.new(0.5, 0)
    lbl.Position = UDim2.new(0.5, 0, 0.06, 0)
    lbl.Size = UDim2.fromOffset(460, 34)
    lbl.Font = Enum.Font.GothamBlack
    lbl.TextSize = 24
    lbl.TextStrokeTransparency = 0.4
    lbl.TextColor3 = Color3.fromRGB(255, 90, 90)
    lbl.Text = ""
    lbl.Visible = false
    lbl.Parent = PL.gui

    local _plantedAt, lastC4 = nil, nil

    reg(Runtime.UIConnect("C4T/Heartbeat", 0.1, function()
        if not C4T.On then
            if lbl.Visible then lbl.Visible = false end
            return
        end
        local c4 = Workspace:FindFirstChild("PlantedC4")
        if not c4 then
            if lbl.Visible then lbl.Visible = false end
            _plantedAt, lastC4 = nil, nil
            return
        end
        if c4 ~= lastC4 then
            _plantedAt, lastC4 = os.clock(), c4
        end

        local deadline = Runtime.Game:state("BombExplodes")
        if type(deadline) ~= "number" then lbl.Visible = true; lbl.Text = "C4：等待服务器时间"; return end
        local left = deadline - Workspace:GetServerTimeNow()
        local ch = LocalPlayer.Character
        local kit = ch and ch:GetAttribute("DefuseKit") == true
        local need = kit and C4T.KitTime or C4T.NoKitTime
        local defused = Runtime.Game:state("BombDefused") == true
        local dead = defused

        lbl.Visible = true
        if dead then
            lbl.Text = defused and "已拆除" or "已爆炸"
            lbl.TextColor3 = Color3.fromRGB(180, 180, 180)
            return
        end
        if left <= 0 then
            lbl.Text = "C4 已到时间"
            lbl.TextColor3 = Color3.fromRGB(255, 60, 60)
            return
        end

        -- 新版没有 Undefusable/Exploded 属性；用当前阵营和原生可达性判断拆包条件。
        local match = Runtime.Game:module("Match")
        local reachable = Runtime.Game:team(LocalPlayer) == "CT"
        if reachable and match and type(match.can_defuse_at) == "function" and ch then
            local ok, value = pcall(match.can_defuse_at, ch)
            if ok then reachable = value == true end
        end
        local okTime = reachable and (left - need - C4T.Margin) > 0
        if okTime then
            lbl.TextColor3 = Color3.fromRGB(90, 255, 140)
            lbl.Text = string.format("C4 %.1fs   预计能拆 (按设置 %.0fs%s)", left, need, kit and " · 带包" or "")
        elseif not reachable then
            lbl.TextColor3 = Color3.fromRGB(255, 60, 60)
            lbl.Text = string.format("C4 %.1fs   当前位置/视线无法拆包", left)
        else
            lbl.TextColor3 = Color3.fromRGB(255, 180, 60)
            lbl.Text = string.format("C4 %.1fs   预计拆不完 (按设置差 %.1fs)", left, need + C4T.Margin - left)
        end
    end))
    PL.addCleanup(function() pcall(function() lbl:Destroy() end) end)
end

-- ============================================================
-- 4. 高级投掷预测: 使用新版 GrenadePhysics.get_throw / simulate。
-- ============================================================
do
    local GRN: {[string]: any} = {
        On = false,
        Dots = 90,
        ShowFuse = true,
        Hz = 10,
    }
    PL.GRN = GRN
    local folder = Instance.new("Folder")
    folder.Name = TAG
    folder.Archivable = false
    folder.Parent = VIS.get()

    local pool, used = {}, 0

    local function getDot(i)
        local p = pool[i]
        if not p then
            p = Instance.new("Part")
            p.Shape = Enum.PartType.Block
            p.Size = Vector3.new(0.06, 0.06, 1)
            p.Material = Enum.Material.Neon
            p.Color = Color3.fromRGB(90, 220, 255)
            p.Anchored = true
            p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
            p.CastShadow = false
            p.Transparency = 0.2
            p.Parent = folder
            pool[i] = p
        end
        return p
    end

    local impact = Instance.new("Part")
    impact.Shape = Enum.PartType.Ball
    impact.Size = Vector3.new(0.9, 0.9, 0.9)
    impact.Material = Enum.Material.Neon
    impact.Color = Color3.fromRGB(255, 140, 60)
    impact.Anchored = true
    impact.CanCollide = false; impact.CanQuery = false; impact.CanTouch = false
    impact.CastShadow = false
    impact.Transparency = 1
    impact.Parent = folder

    -- 爆炸/生效范围圈: 一个压扁的圆柱, 只在地面落点上显示
    local ring = Instance.new("Part")
    ring.Shape = Enum.PartType.Cylinder
    ring.Size = Vector3.new(0.08, 1, 1)
    ring.Material = Enum.Material.ForceField
    ring.Color = Color3.fromRGB(255, 120, 60)
    ring.Anchored = true
    ring.CanCollide = false; ring.CanQuery = false; ring.CanTouch = false
    ring.CastShadow = false
    ring.Transparency = 1
    ring.Parent = folder

    local bill = Instance.new("BillboardGui")
    bill.Size = UDim2.fromOffset(150, 40)
    bill.AlwaysOnTop = true
    bill.StudsOffsetWorldSpace = Vector3.new(0, 1.6, 0)
    bill.Enabled = false
    bill.Parent = impact

    local btxt = Instance.new("TextLabel")
    btxt.BackgroundTransparency = 1
    btxt.Size = UDim2.fromScale(1, 1)
    btxt.Font = Enum.Font.GothamBold
    btxt.TextSize = 16
    btxt.TextStrokeTransparency = 0.3
    btxt.TextColor3 = Color3.fromRGB(255, 190, 90)
    btxt.Text = ""
    btxt.Parent = bill

    local function hideAll()
        -- pool 是惰性创建的, 理论上 pool[i] 都可能不存在 (n 超上限 / 容器被重建),
        -- 所以这里逐个判空, 不能让一个 nil 把整个 RenderStepped 回调打断
        for i = 1, used do
            local p = pool[i]
            if p then p.Transparency = 1 end
        end
        used = 0
        if impact then impact.Transparency = 1 end
        if ring then ring.Transparency = 1 end
        if bill then bill.Enabled = false end
    end

    local function update()
        if not GRN.On then hideAll(); return end
        local adapter = Runtime.Game
        local physics, gun, move = adapter:module("Physics"), adapter:module("Gun"), adapter:module("Move")
        local weapon = adapter:weapon()
        if not physics or not gun or not move or not weapon or weapon.Kind ~= "Grenade" then hideAll(); return end
        local camera = Workspace.CurrentCamera
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not camera or not humanoid or humanoid.Health <= 0 then hideAll(); return end
        local ok, trajectory = pcall(function()
            local smoke = adapter:module("Smoke")
            local excluded = {character, camera}
            if smoke and smoke.get_folder then excluded[#excluded + 1] = smoke.get_folder() end
            local params = physics.make_params(excluded)
            -- Native strengths are 1 / 0.5 / 0. The game's transition between
            -- strengths is smoothed; this preview represents the held input.
            local right = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            local left = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
            local strength = right and (left and 0.5 or 0) or 1
            local aim, movement = gun.get_aim_cframe(), move.get_velocity()
            local previous = GRN.NativePreview
            if previous and previous.Weapon == weapon and previous.Strength == strength
                and os.clock() - previous.At < 0.3 and (aim.Position - previous.Aim.Position).Magnitude < 0.03
                and aim.LookVector:Dot(previous.Aim.LookVector) > 0.99999 and (movement - previous.Movement).Magnitude < 0.05 then
                return previous.Trajectory
            end
            local origin, velocity = physics.get_throw(aim, strength, movement, weapon, params)
            local value = physics.simulate(origin, velocity, weapon, params)
            GRN.NativePreview = {Weapon = weapon, Strength = strength, At = os.clock(), Aim = aim, Movement = movement, Trajectory = value}
            return value
        end)
        if not ok then hideAll(); adapter:issue("Trajectory", trajectory); return end
        local positions = trajectory.positions or {}
        if #positions == 0 then hideAll(); return end
        local cap = math.clamp(GRN.Dots, 2, 160)
        local n = math.min(#positions, cap)
        -- 取 n 个采样点, 用 n-1 条细线段首尾相连画轨迹(取代原来的小球)
        local pts = {}
        for i = 1, n do
            local index = 1 + math.floor((i - 1) * (#positions - 1) / math.max(n - 1, 1))
            pts[i] = positions[index]
        end
        used = n - 1
        for i = 1, used do
            local a, b = pts[i], pts[i + 1]
            local seg = getDot(i)
            local len = (b - a).Magnitude
            if len < 1e-3 then
                seg.Transparency = 1
            else
                seg.Size = Vector3.new(0.06, 0.06, len)
                seg.CFrame = CFrame.new((a + b) * 0.5, b)
                seg.Transparency = 0.2
            end
        end
        for i = used + 1, #pool do pool[i].Transparency = 1 end
        impact.Position, impact.Transparency = trajectory.position or positions[#positions], 0.45
        -- No guessed blast radius from the removed framework.
        ring.Transparency = 1
        bill.Enabled = GRN.ShowFuse
        if GRN.ShowFuse then
            btxt.Text = string.format("%s · %.2fs · 预测落点%s", weapon.Name, trajectory.detonate_time or 0,
                trajectory.lost and "（超出模拟范围）" or "")
        end
    end

    function GRN.Set(on)
        GRN.On = on
        if not on then hideAll() end
    end

    -- 球体扫掠比射线贵得多, 每帧跑满 Steps 次会明显掉帧。
    -- 提到 20Hz 后轨迹照样跟手, CPU 只剩 1/3。
    local nextCalc = 0
    reg(RunService.RenderStepped:Connect(function()
        if not GRN.On then return end
        local now = os.clock()
        if now < nextCalc then return end
        nextCalc = now + 1 / (GRN.Hz or 20)
        update()
    end))
    PL.addCleanup(function()
        GRN.On = false
        pcall(function() folder:Destroy() end)
    end)
end

-- ============================================================
-- 4b. 解除回合准备移动限制: 新版由 Match.is_frozen() 计算冻结状态，客户端
--     调用 CharacterController.set_frozen()。开启后拦截 true 转为 false；
--     只改本地客户端状态, 不向服务端写; 服务端是否放行移动需实测。
-- ============================================================
do
    local FRZ = { On = false }
    PL.FRZ = FRZ
    local function frozenNow()
        local match = Runtime.Game:module("Match")
        return match and type(match.is_frozen) == "function" and match.is_frozen() == true
    end
    local function controller()
        local move = Runtime.Game:module("Move")
        if not move or type(move.set_frozen) ~= "function" then
            return nil, "CharacterController.set_frozen 不可用"
        end
        return move
    end
    function FRZ.Set(on)
        on = on == true
        if on == FRZ.On then return true end
        local move, reason = controller()
        if not move then
            PL.notify("准备时间移动", reason)
            if Options.NoPrepFreeze then Options.NoPrepFreeze:SetValue(false, true) end
            return false
        end
        if on then
            if Runtime.Game.Changes.prep_freeze then
                PL.notify("准备时间移动", "旧的冻结接口尚未恢复，请重新载入脚本")
                if Options.NoPrepFreeze then Options.NoPrepFreeze:SetValue(false, true) end
                return false
            end
            local original = move.set_frozen
            local ok, message = pcall(function()
                Runtime.Game:change("prep_freeze", move, "set_frozen", function(value, ...)
                    -- 只忽略准备期冻结; 下包/拆包的 set_frozen(true) 保持原样。
                    FRZ.Requested = value
                    if FRZ.On and value == true and frozenNow() then
                        return original(false, ...)
                    end
                    return original(value, ...)
                end)
            end)
            if not ok then
                Runtime.Game:issue("PrepFreeze", message)
                PL.notify("准备时间移动", tostring(message))
                if Options.NoPrepFreeze then Options.NoPrepFreeze:SetValue(false, true) end
                return false
            end
            FRZ.On = true
            FRZ.Requested = nil
            -- 当前已经在准备期: 直接放开一次; 之后游戏再传 true 会被忽略。
            if frozenNow() then move.set_frozen(false) end
        else
            FRZ.On = false
            local restoreValue = FRZ.Requested
            if restoreValue == nil then restoreValue = frozenNow() end
            local ok, message = pcall(function()
                assert(Runtime.Game:restore("prep_freeze"), "准备期冻结接口已被其他代码修改")
                move.set_frozen(restoreValue == true)
            end)
            FRZ.Requested = nil
            if not ok then
                Runtime.Game:issue("PrepFreeze", message)
                PL.notify("准备时间移动", tostring(message))
                return false
            end
        end
        return true
    end
    PL.addCleanup(function() pcall(FRZ.Set, false) end)
end

-- ============================================================
-- 5. 比赛信息面板: 比分 / 回合 / 时钟 / 买枪 / 经济 / 武器数据
--    MatchState: ScoreT ScoreCT PhaseEnds Round BombPlanted Gamemode NextLossBonusT/CT
-- ============================================================
do
    local INFO: {[string]: any} = { On = false, Econ = false, Wep = false, Team = true }
    PL.INFO = INFO

    local panel = Instance.new("Frame")
    panel.BackgroundColor3 = Color3.fromRGB(14, 16, 20)
    panel.BackgroundTransparency = 0.25
    panel.AnchorPoint = Vector2.new(1, 0)
    panel.Position = UDim2.new(1, -14, 0, 96)
    panel.Size = UDim2.fromOffset(300, 20)
    panel.Visible = false
    panel.Parent = PL.gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 6)
    local pad = Instance.new("UIPadding", panel)
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    local lay = Instance.new("UIListLayout", panel)
    lay.Padding = UDim.new(0, 3)
    lay.SortOrder = Enum.SortOrder.LayoutOrder

    local rows = {}
    local function row(i, color, size)
        local t = rows[i]
        if not t then
            t = Instance.new("TextLabel")
            t.BackgroundTransparency = 1
            t.Size = UDim2.new(1, 0, 0, (size or 15) + 2)
            t.Font = Enum.Font.GothamSemibold
            t.TextSize = size or 15
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.TextColor3 = color or Color3.fromRGB(220, 225, 235)
            t.Text = ""
            t.Parent = panel
            rows[i] = t
        end
        t.Size = UDim2.new(1, 0, 0, (size or 15) + 2)
        t.TextSize = size or 15
        t.TextColor3 = color or Color3.fromRGB(220, 225, 235)
        return t
    end
    for index = 1, 8 do row(index).Visible = false end

    local function msval(name)
        return Runtime.Game:state(name)
    end

    local function update()
        if not INFO.On then
            if panel.Visible then panel.Visible = false end
            return
        end
        panel.Visible = true
        local i = 0
        local function push(text, color, size)
            i = i + 1
            local t = row(i, color, size)
            t.Visible = true
            t.Text = text
        end

        local ts, cts = msval("TScore"), msval("CTScore")
        local rnd = msval("CurrentRound")
        local clock = msval("Clock")
        local planted = msval("BombIsPlanted")
        push(string.format("T %s : %s CT", tostring(ts or "-"), tostring(cts or "-")), nil, 17)
        push(string.format("第 %s 回合   时钟 %s%s",
            tostring(rnd or "-"), clock and PL.fmtTime(clock) or "-",
            planted and "   ● 已下包" or ""), planted and Color3.fromRGB(255,140,90) or nil, 14)

        -- 买枪时间
        local match = Runtime.Game:module("Match")
        local bt = match and match.get_buy_time_left()
        local pistol = match and match.get("PistolRound")
        local gm = Runtime.Game:state("Gamemode")
        local buy = "买枪 关闭"
        if bt == math.huge then buy = "买枪 无限时"
        elseif type(bt) == "number" and bt > 0 then buy = string.format("买枪 %ds", math.floor(bt)) end
        push(buy .. (pistol and "  · 手枪局" or "") .. (gm and ("  · " .. tostring(gm)) or ""),
            (type(bt) == "number" and bt > 0) and Color3.fromRGB(120, 220, 255) or nil, 13)

        -- 敌方经济
        if INFO.Econ then
            local list = PL.enemies(true)
            local total, known, alive = 0, 0, 0
            local richest = 0
            for _, e in ipairs(list) do
                alive = alive + 1
                local money = Runtime.Game:money(e.plr)
                if type(money) == "number" then
                    known += 1
                    total += money
                    richest = math.max(richest, money)
                end
            end
            local tl, ctl = match and match.get("NextLossBonusT"), match and match.get("NextLossBonusCT")
            if known > 0 then
                push(string.format("敌方 %d 人 · $%d · 最富 $%d", alive, total, richest), Color3.fromRGB(255, 130, 130), 13)
            else
                push(string.format("敌方 %d 人 (钱不可见)", alive), Color3.fromRGB(255, 130, 130), 13)
            end
            if tl or ctl then
                push(string.format("连败补偿  T %s / CT %s", tostring(tl or "-"), tostring(ctl or "-")),
                    Color3.fromRGB(170, 175, 185), 12)
            end
        end

        -- 当前武器数据
        if INFO.Wep then
            local w = Runtime.Game:weapon()
            if type(w) == "table" then
                local rpm = "-"
                local mode = w.Modes and w.Modes[1]
                if mode and type(mode.CycleTime) == "number" and mode.CycleTime > 0 then
                    rpm = string.format("%.0f", 60 / mode.CycleTime)
                end
                push(string.format("%s  %s伤害 · %sRPM · 穿甲%s · $%s",
                    tostring(w.DisplayName or w.Name or "-"),
                    tostring(w.Damage or "-"), rpm,
                    tostring(w.Penetration or "-"), tostring(w.Price or "-")),
                    Color3.fromRGB(150, 220, 160), 13)
            end
        end

        for j = i + 1, #rows do rows[j].Text = ""; rows[j].Visible = false end
        panel.Size = UDim2.fromOffset(300, 16 + i * 18 + 8)
    end

    function INFO.Set(on) INFO.On = on end
    reg(Runtime.UIConnect("INFO/Heartbeat", 0.2, function()
        update()
    end))
    PL.addCleanup(function() pcall(function() panel:Destroy() end) end)
end

-- ============================================================
-- 6. ESP 增强: 敌人武器 / 弹药 / 距离
--    Character.Gun.GunName.Value 全员可见; Ammo / AmmoReserve 能读到就显示
-- ============================================================
-- XGS_PLAYER_ESP_BEGIN
do
    local ESPX = { On = false, Name = true, Health = true, Weapon = true, Ammo = false,
        Dist = true, Team = true, TextSize = 13 }
    PL.ESPX = ESPX
    local labels, textAt, revision = {}, -math.huge, 0
    local espTick
    local function startTick()
        -- 玩家信息标签的位置/显隐尽量逐帧跟随；0.01s 允许高刷屏更快刷新。
        espTick = reg(Runtime.UIConnect("ESPX/RenderStepped", 0.01, ESPX.Tick))
    end
    function ESPX.Clear()
        for player, item in pairs(labels) do item.Root:Destroy(); labels[player] = nil end
    end
    function ESPX.Set(on)
        ESPX.On = on == true
        revision += 1
        if ESPX.On then
            -- UIConnect 遇到一次回调错误会永久断开该 worker；重新打开开关时补建。
            if not espTick or not espTick.Connected then startTick() end
        else
            ESPX.Clear()
        end
    end
    function ESPX.Configure(field, value)
        ESPX[field] = value
        revision += 1
    end
    function ESPX.BuildText(entry, myRoot)
        local health = math.max(0, tonumber(entry.hum.Health) or 0)
        local maximum = math.max(1, tonumber(entry.hum.MaxHealth) or 100)
        local name = ESPX.Name and (entry.displayName or entry.plr.Name) or ""
        local hpText = ESPX.Health and string.format("%d", math.floor(health + 0.5)) or ""
        local parts = {}
        if ESPX.Weapon then
            local wname = Runtime.Game:weaponNameOf(entry.char)
            if wname then parts[#parts + 1] = wname end
        end
        -- 新版不向客户端复制敌人的 Ammo/AmmoReserve，弹药栏保持不可用。
        if ESPX.Dist and myRoot then
            parts[#parts + 1] = string.format("%d格", math.floor((entry.root.Position - myRoot.Position).Magnitude + 0.5))
        end
        return name, hpText, table.concat(parts, " · "), math.clamp(health / maximum, 0, 1)
    end
    local function create()
        local root = Instance.new("Frame")
        root.Name, root.BackgroundTransparency = "PlayerESP", 1
        root.AnchorPoint, root.Size = Vector2.new(0.5, 1), UDim2.fromOffset(220, 52)
        root.Visible, root.Parent = false, espGui

        -- 深色半透明圆角底板: 沙色/亮背景下也能看清
        local panel = Instance.new("Frame")
        panel.Name = "Panel"
        panel.BackgroundColor3, panel.BackgroundTransparency = Color3.fromRGB(12, 14, 18), 0.32
        panel.BorderSizePixel, panel.Size = 0, UDim2.new(1, 0, 1, 0)
        panel.Parent = root
        local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 6); pc.Parent = panel
        local ps = Instance.new("UIStroke"); ps.Color = Color3.fromRGB(0, 0, 0); ps.Transparency = 0.55; ps.Thickness = 1; ps.Parent = panel

        -- 队伍色左侧标识条
        local accent = Instance.new("Frame")
        accent.Name = "Accent"
        accent.BorderSizePixel, accent.BackgroundColor3 = 0, Color3.fromRGB(200, 200, 200)
        accent.Size, accent.Position = UDim2.fromOffset(3, 1), UDim2.fromOffset(0, 0)
        accent.Parent = panel
        local ac = Instance.new("UICorner"); ac.CornerRadius = UDim.new(0, 3); ac.Parent = accent

        local function textLabel(name, font, size, color, align)
            local item = Instance.new("TextLabel")
            item.Name = name
            item.BackgroundTransparency, item.TextStrokeTransparency = 1, 1
            item.Font, item.TextSize, item.TextColor3 = font, size, color
            item.TextXAlignment, item.TextTruncate = align, Enum.TextTruncate.AtEnd
            item.TextWrapped, item.Parent = false, panel
            return item
        end
        local name = textLabel("Name", Enum.Font.GothamBold, 14, Color3.fromRGB(240, 242, 245), Enum.TextXAlignment.Left)
        name.Size, name.Position = UDim2.new(1, -64, 0, 16), UDim2.fromOffset(10, 5)
        local hp = textLabel("Health", Enum.Font.GothamBold, 13, Color3.fromRGB(120, 230, 140), Enum.TextXAlignment.Right)
        hp.Size, hp.Position = UDim2.fromOffset(46, 16), UDim2.new(1, -56, 0, 5)

        local bar = Instance.new("Frame")
        bar.Name = "HealthBar"
        bar.BorderSizePixel, bar.BackgroundColor3 = 0, Color3.fromRGB(42, 46, 52)
        bar.Size, bar.Position = UDim2.new(1, -20, 0, 4), UDim2.fromOffset(10, 24)
        bar.Parent = panel
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = bar
        local fill = Instance.new("Frame")
        fill.Name = "Fill"
        fill.BorderSizePixel, fill.Size, fill.Parent = 0, UDim2.fromScale(1, 1), bar
        local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill

        local details = textLabel("Details", Enum.Font.GothamMedium, 12, Color3.fromRGB(172, 178, 188), Enum.TextXAlignment.Left)
        details.Size, details.Position = UDim2.new(1, -20, 0, 14), UDim2.fromOffset(10, 31)

        return { Root = root, Panel = panel, Accent = accent, Name = name, Health = hp,
            Bar = bar, Fill = fill, Details = details, Revision = -1 }
    end
    function ESPX.Tick()
        if not ESPX.On then return end
        local camera = Workspace.CurrentCamera
        if not camera then
            for _, item in pairs(labels) do item.Root.Visible = false end
            return
        end
        local character = LocalPlayer.Character
        local myRoot = character and character:FindFirstChild("HumanoidRootPart")
        local now, seen = os.clock(), {}
        local refresh = now - textAt >= 0.03
        if refresh then textAt = now end
        -- 玩家信息 ESP 自己保证玩家条目：直接扫描存活玩家，不再完全依赖 PL.enemies；
        -- 然后再补 PL.enemies 返回的 Bots（以及任何直接扫描漏掉的条目）。
        local myTeam = PL.teamOf(LocalPlayer)
        local list, present = {}, {}
        local function addEntry(entry)
            if not (entry and entry.plr and entry.char and entry.root and entry.hum) then return end
            if present[entry.plr] then return end
            if not (entry.char.Parent and entry.root.Parent and entry.hum.Health > 0) then return end
            if ESPX.Team and myTeam and entry.team and entry.team == myTeam then return end
            present[entry.plr] = true
            list[#list + 1] = entry
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local ch = plr.Character
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                local root = ch and ch:FindFirstChild("HumanoidRootPart")
                if ch and hum and root and hum.Health > 0 then
                    addEntry({plr = plr, char = ch, hum = hum, root = root,
                        team = PL.teamOf(plr), displayName = plr.Name})
                end
            end
        end
        local ok, others = pcall(PL.enemies, ESPX.Team)
        if ok and type(others) == "table" then
            for _, entry in ipairs(others) do addEntry(entry) end
        end
        for _, entry in ipairs(list) do
            local okEntry, errEntry = pcall(function()
            if entry.char.Parent and entry.root.Parent and entry.hum.Health > 0 then
                seen[entry.plr] = true
                local item = labels[entry.plr]
                if not item then item = create(); labels[entry.plr] = item end
                local anchor = entry.char:FindFirstChild("Head") or entry.char:FindFirstChild("head") or entry.root
                local screen, onScreen = camera:WorldToViewportPoint(anchor.Position + Vector3.new(0, 2.4, 0))
                local visible = onScreen and screen.Z > 0
                if visible then
                    item.Root.Position = UDim2.fromOffset(screen.X, screen.Y)
                    if refresh or item.Revision ~= revision or item.Character ~= entry.char then
                        local name, hpText, details, fraction = ESPX.BuildText(entry, myRoot)
                        local size = math.clamp(ESPX.TextSize, 10, 20)
                        item.Name.Text, item.Health.Text, item.Details.Text = name, hpText, details
                        item.Name.TextSize = size
                        item.Health.TextSize = math.max(size - 1, 10)
                        item.Details.TextSize = math.max(size - 2, 9)
                        item.Name.Visible, item.Health.Visible, item.Details.Visible = name ~= "", hpText ~= "", details ~= ""
                        item.Bar.Visible = ESPX.Health
                        local y = 5
                        if item.Name.Visible or item.Health.Visible then
                            item.Name.Position = UDim2.fromOffset(10, y)
                            item.Health.Position = UDim2.new(1, -56, 0, y)
                            y += size + 3
                        end
                        if item.Bar.Visible then
                            item.Bar.Position = UDim2.fromOffset(10, y)
                            y += 7
                        end
                        if item.Details.Visible then
                            item.Details.Position = UDim2.fromOffset(10, y)
                            y += size
                        end
                        item.Root.Size = UDim2.fromOffset(220, math.max(y + 4, 12))
                        item.Accent.Size, item.Accent.Position = UDim2.new(0, 3, 1, -8), UDim2.fromOffset(0, 4)
                        item.Fill.Size = UDim2.fromScale(fraction, 1)
                        -- 血量渐变: 满血绿 -> 半血黄 -> 残血红
                        local rr = math.clamp(2 * (1 - fraction), 0, 1)
                        local gg = math.clamp(2 * fraction, 0, 1)
                        local hpColor = Color3.fromRGB(math.floor(255 * rr), math.floor(200 * gg + 55), 70)
                        item.Fill.BackgroundColor3, item.Health.TextColor3 = hpColor, hpColor
                        item.Content = name ~= "" or hpText ~= "" or details ~= "" or ESPX.Health
                        item.Revision, item.Character = revision, entry.char
                    end
                    item.Accent.BackgroundColor3 = teamColor(entry.char)
                end
                item.Root.Visible = visible and item.Content == true
            end
            end)
            if not okEntry and Runtime.Game then Runtime.Game:issue("ESPX/Entry", errEntry) end
        end
        for player, item in pairs(labels) do
            if not seen[player] then item.Root:Destroy(); labels[player] = nil end
        end
    end
    startTick()
    PL.addCleanup(function() ESPX.Set(false) end)
end
-- XGS_PLAYER_ESP_END

-- ============================================================
-- 7. 反干扰: 抗闪光 / 抗耳鸣 / 去烟 / 灭火
--    闪光: Reactions.txt:500 FlashScreen 建 PlayerGui 下 "Flash<n>" 的 ScreenGui +
--          PlayerGui 下的 "Ring" 音效 (Reactions.txt:536) —— 纯客户端, 删掉即可
--    烟:   Initialize.txt:249 Model.Name = "SmokeCloud", 父级 workspace.SmokeDebugParts
--    火:   Reactions.ClearFire() = ReactionHolder:ClearAllChildren() (Reactions.txt:94)
-- ============================================================
do
    local CL = {Flash = false, Ring = false, Smoke = false, Fire = false, Vol = false}
    PL.CLEAN = CL
    local records = {Flash = {}, Ring = {}, Smoke = {}}
    local smokeRoot, smokeAdded, smokeRemoving
    local function restore(name)
        for object, record in pairs(records[name]) do
            pcall(function() if object[record.Key] == record.Applied then object[record.Key] = record.Original end end)
            records[name][object] = nil
        end
    end
    local function hold(name, object, key, value)
        if records[name][object] then return end
        records[name][object] = {Key = key, Original = object[key], Applied = value}
        object[key] = value
    end
    local function hideSmoke(object)
        if not object.Parent or not CL.Smoke then return end
        if object:IsA("BasePart") then hold("Smoke", object, "LocalTransparencyModifier", 1)
        elseif object:IsA("ParticleEmitter") or object:IsA("Beam") or object:IsA("Trail")
            or object:IsA("SurfaceGui") or object:IsA("BillboardGui") then hold("Smoke", object, "Enabled", false) end
    end
    local function watchSmoke(folder)
        if folder == smokeRoot then return end
        if smokeAdded then smokeAdded:Disconnect(); smokeAdded = nil end
        if smokeRemoving then smokeRemoving:Disconnect(); smokeRemoving = nil end
        restore("Smoke")
        smokeRoot = folder
        if not folder then return end
        smokeAdded = folder.DescendantAdded:Connect(function(object)
            if Runtime.Alive and CL.Smoke then hideSmoke(object) end
        end)
        smokeRemoving = folder.DescendantRemoving:Connect(function(object)
            local record = records.Smoke[object]
            if not record then return end
            pcall(function() if object[record.Key] == record.Applied then object[record.Key] = record.Original end end)
            records.Smoke[object] = nil
        end)
        Runtime.Spawn(function()
            for index, object in ipairs(folder:GetDescendants()) do
                if not CL.Smoke or smokeRoot ~= folder then break end
                if object:IsDescendantOf(folder) then hideSmoke(object) end
                if index % 256 == 0 then task.wait() end
            end
        end)
    end
    local elapsed = 0
    reg(RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.15 then return end
        elapsed = 0
        for name, items in pairs(records) do
            if not CL[name] then restore(name)
            elseif name ~= "Smoke" then for object in pairs(items) do if not object.Parent then items[object] = nil end end end
        end
        if CL.Flash or CL.Ring then
            local gui = LocalPlayer:FindFirstChild("PlayerGui")
            if gui then
                for _, object in ipairs(gui:GetChildren()) do
                    if CL.Flash and object:IsA("ScreenGui") and (object.Name == "Flashbang" or object.Name:match("^Flash%d+$")) then
                        hold("Flash", object, "Enabled", false)
                    elseif CL.Ring and object:IsA("Sound") and object.Name == "Ring" then hold("Ring", object, "Volume", 0) end
                end
            end
            if CL.Ring then
                local ring = Runtime.Game:find("Assets/GrenadeEffects/Sounds/Flashbang/Ring")
                if ring and ring:IsA("Sound") then hold("Ring", ring, "Volume", 0) end
            end
        end
        watchSmoke(CL.Smoke and Workspace:FindFirstChild("Smokes") or nil)
    end))
    PL.addCleanup(function()
        watchSmoke(nil)
        for name in pairs(records) do CL[name] = false; restore(name) end
    end)
end

-- ============================================================
-- 8. 移动调节
--    Import.Player.config 每帧现读 (main.txt:500/1043/1110/1111),
--    原地改字段即可; 必须原地改, table.clone 无效。
--    staminaMax 在 main.txt:59 被提前捕获, 改 config 不影响体力条 UI。
-- ============================================================
do
    local MOVE = {
        Speed = 0, Jump = 0, InfJump = false, Slope = 0, Step = 0, Air = 0, Gravity = 0, GAcc = 0,
        TpOn = false, TpKey = Enum.KeyCode.X,
    }
    PL.MOVE = MOVE

    local function apply()
        Runtime.Game:applyMove(MOVE, BH)
    end

    -- 低重力会被服务端属性同步刷回, 所以每帧补写。
    -- 全部归零时不能直接 return: 滑杆拖回 0 的还原走的就是 apply() 的
    -- elseif 分支, 提前退出会导致"0=原版"永远写不回去。
    -- 改成记住上一帧是否处于激活状态, 归零的瞬间补跑一次还原。
    local wasActive = false
    reg(RunService.Heartbeat:Connect(function()
        -- 连跳增强也走这条 apply: 打开/关闭连跳、或改连跳参数时都要现写一次,
        -- 否则关了连跳 friction 还是 0, 一直滑
        local active = MOVE.Speed ~= 0 or MOVE.Jump ~= 0 or MOVE.Slope ~= 0
            or MOVE.Step ~= 0 or MOVE.Air ~= 0 or MOVE.Gravity ~= 0 or MOVE.GAcc ~= 0 or MOVE.InfJump
            or (BH and BH.On and BH.Boost)
        if not active then
            if wasActive then apply() end   -- 全部归零的瞬间: 补一次还原
            wasActive = false
            return
        end
        wasActive = true
        apply()
    end))

    function MOVE.Reset()
        MOVE.Speed, MOVE.Jump, MOVE.InfJump, MOVE.Slope, MOVE.Step, MOVE.Air, MOVE.Gravity, MOVE.GAcc = 0, 0, false, 0, 0, 0, 0, 0
        for key in pairs(Runtime.Game.Changes) do
            if key:sub(1, 5) == "move_" then Runtime.Game:restore(key) end
        end
        Runtime.Game:gravity(nil)
    end

    -- 传送: 新版 CharacterController.set_position 直接改控制器内部位置
    function MOVE.Teleport()
        local mb = PL.mb("setPosition")
        if not mb then PL.notify("传送", "找不到 setPosition"); return end
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local ex = { cam }
        if LocalPlayer.Character then table.insert(ex, LocalPlayer.Character) end
        params.FilterDescendantsInstances = ex
        local hit = Workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * 400, params)
        local target = hit and (hit.Position + hit.Normal * 3) or (cam.CFrame.Position + cam.CFrame.LookVector * 60)
        pcall(function() mb:Fire(target + Vector3.new(0, 1.5, 0)) end)
    end

    -- 开关打开后按 X 传送 (X 不在游戏的默认按键表里, 不会抢键)
    local tpConn = reg(UserInputService.InputBegan:Connect(function(input, processed)
    if Runtime.InputBlocked(input) then return end
        if not MOVE.TpOn then return end
        if processed then return end                     -- 正在聊天/UI 里打字
        if input.KeyCode ~= MOVE.TpKey then return end
        pcall(MOVE.Teleport)
    end))

    function MOVE.SetTp(on)
        MOVE.TpOn = on
        if on then
            local mb = PL.mb("setPosition")
            if not mb then PL.notify("传送", "找不到 setPosition, 这个功能用不了") end
        end
    end

    -- 【随机敌人闪现】跳到随机一个活着的敌人"面前 5 格", 停留 hold 秒再撤回原位。
    -- 走的是同一条 setPosition 绑桥 (main.txt:2141), 和 X 键传送同一路径,
    -- 区别只是目标点由敌人位置算出来 + 自动回撤, 所以不会把人长期丢在别人脸上。
    function MOVE.TeleportRandomEnemy(hold)
        hold = hold or 0.1
        local mb = PL.mb("setPosition")
        if not mb then PL.notify("随机敌人传送", "找不到 setPosition"); return end
        local myChar = LocalPlayer.Character
        local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not (myChar and myHrp) then return end
        local origin = myHrp.Position
        local mine = characterTeam(myChar)

        -- 收集敌人 (跳过自己 / 队友 / 尸体；包含 Bots)
        local enemies = {}
        for _, entry in ipairs(PL.enemies(false)) do
            local c, h, hrp = entry.char, entry.hum, entry.root
            if c and hrp and h and h.Health > 0 then
                local theirs = entry.team or characterTeam(c)
                if not (mine and theirs and mine == theirs) then
                    enemies[#enemies + 1] = hrp
                end
            end
        end
        if #enemies == 0 then
            PL.notify("随机敌人传送", "没有活着的敌人")
            return
        end

        local target = enemies[math.random(1, #enemies)]
        -- "面前 5 格": 沿敌人自己的朝向往前 5 studs (高度沿用敌人 HRP 高度)
        local pos = target.Position + target.CFrame.LookVector * 5
        local okFire, err = pcall(function() mb:Fire(pos) end)
        if not okFire then
            PL.notify("随机敌人传送", "传送失败: " .. tostring(err))
            return
        end
        PL.notify("随机敌人传送", string.format("已闪到 %s 面前 5 格 (%d 毫秒后撤回)",
            tostring(target.Parent and target.Parent.Name), math.floor(hold * 1000 + 0.5)))

        -- 0.1 秒后撤回原位: 只站一瞬, 不做长时间暴露
        Runtime.Delay(hold, function()
            local mb2 = PL.mb("setPosition")
            if mb2 then
                pcall(function() mb2:Fire(origin + Vector3.new(0, 0.5, 0)) end)
            end
        end)
    end

    PL.addCleanup(function()
        if tpConn then tpConn:Disconnect(); tpConn = nil end
        MOVE.Reset()
    end)
end

-- ============================================================
-- 8.5 空中急停
--    原理 (main.txt:917-921): 控制器每帧 updateVelocity 里
--      if not u2 (movementEnabled) or getIsFreezeTime() then
--          u3 = util.getVerticalVector3(u3)   -- 水平速度清零, 只留竖直
--          return
--      end
--    这是游戏在冻结时间自己用的机制。setMovementEnabled (BindableEvent,
--    main.txt:2154) 无校验, Fire(false) 即进入该分支。
--    按住急停键且在空中 → 每帧禁用移动 → 原地垂直下落; 落地或松开 → 恢复。
--    直接调 EquipGun 那种调用方校验在这里不存在, BindableEvent 外部 Fire 合法。
-- ============================================================
do
    local ASTOP = { On = false, Key = Enum.KeyCode.LeftAlt }
    PL.ASTOP = ASTOP
    local aConn = nil
    local wasStop = false

    local function setEnabled(v)
        local ev = PL.mb("setMovementEnabled")
        if ev then pcall(function() ev:Fire(v) end) end
    end

    local function grounded()
        local f = PL.mb("getIsGrounded")
        if not f then return false end
        local ok, r = pcall(function() return f:Invoke() end)
        return ok and r == true
    end

    -- UI 的 KeyPicker (Mode="Hold") 自带按住检测, 还支持把急停键设成 MB1/MB2
    local function held()
        local kp = rawget(Options, "AStopKey")
        if kp and kp.GetState then
            local ok, r = pcall(kp.GetState, kp)
            return ok and r == true
        end
        return UserInputService:IsKeyDown(ASTOP.Key)
    end

    local function unbind()
        if aConn then aConn:Disconnect(); aConn = nil end
    end

    local function bind()
        unbind()
        wasStop = false
        -- 每帧: 空中按住急停键 → 禁用移动 (水平清零, 垂直下落); 松开/落地 → 恢复
        -- 只在状态变化时发事件, 不每帧空发
        aConn = reg(RunService.Heartbeat:Connect(function()
            if not ASTOP.On then return end
            local wantStop = held() and not grounded()
            if wantStop ~= wasStop then
                wasStop = wantStop
                setEnabled(not wantStop)
            end
        end))
    end

    function ASTOP.Set(on)
        on = on and true or false
        if ASTOP.On == on then return end
        ASTOP.On = on
        if on then
            bind()
        else
            unbind()
            wasStop = false
            setEnabled(true)   -- 兜底恢复, 防止关开关时角色被锁在禁用状态
        end
    end

    PL.addCleanup(function()
        ASTOP.Set(false)
    end)
end

-- ============================================================
-- 9. 绘制子弹射线 + 人物判定盒
--    射线: 与 construct_fire 同一套过滤 (Clips/DefuseParts/IgnoreParts/
--          MiscStorage/ReactionHolder/Ragdolls/SmokeDebugParts, 组 ShootCast),
--          最多穿 4 层 (u22.max_walls_penetrated = 4, construct_fire.txt:42)
--    判定盒: config.collision.characterSize (2,4.7,2) / hitboxLength.standing 5
-- ============================================================
do
    local V2 = { Boxes = false }
    PL.VIS2 = V2

    local rayFolder = Instance.new("Folder")
    rayFolder.Name = TAG .. "_hitboxes"
    rayFolder.Archivable = false
    rayFolder.Parent = VIS.get()

    -- 判定盒
    local boxes = {}
    local function makeBox()
        local p = Instance.new("Part")
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.CastShadow = false
        p.Transparency = 1
        p.Size = Vector3.new(2, 5, 2)
        p.Parent = rayFolder
        local sb = Instance.new("SelectionBox")
        sb.Adornee = p
        sb.SurfaceTransparency = 1
        sb.LineThickness = 0.015
        sb.Color3 = Color3.fromRGB(255, 90, 90)
        sb.Parent = p
        return p, sb
    end

    reg(RunService.RenderStepped:Connect(function()
        if not V2.Boxes then
            for _, b in pairs(boxes) do b[1]:Destroy() end
            boxes = {}
            return
        end
        local seen = {}
        for _, e in ipairs(PL.enemies(true)) do
            seen[e.plr] = true
            local b = boxes[e.plr]
            if not b then
                local p, sb = makeBox()
                b = { p, sb, head = nil }
                boxes[e.plr] = b
            end
            local crouch
            if e.char == LocalPlayer.Character then
                local move = Runtime.Game:module("Move")
                crouch = move ~= nil and type(move.is_crouching) == "function" and move.is_crouching() == true
            else
                crouch = e.char:GetAttribute("Crouching") == true
            end
            local h = crouch and 3.8 or 4.7
            local rootPos = e.root.Position
            b[1].Size = Vector3.new(2, h, 2)
            b[1].CFrame = CFrame.new(rootPos + (crouch and Vector3.new(0, -0.6, 0) or Vector3.new(0, 0.6, 0)))
            b[1].Transparency = 1
            b[2].Color3 = e.team == "T" and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(90, 150, 255)
        end
        for p, b in pairs(boxes) do
            if not seen[p] then b[1]:Destroy(); boxes[p] = nil end
        end
    end))

    function V2.SetBoxes(on) V2.Boxes = on end
    PL.addCleanup(function()
        V2.Boxes = false
        pcall(function() rayFolder:Destroy() end)
    end)
end

-- ============================================================
-- 10. 敌人瞄准方向 (准星线)
--    依据: main.txt:1915  cameraRenderStep 里每一帧都在做
--        workspace:BulkMoveTo({Character.HumanoidRootPart},
--            {CFrame.new(位置) * cameraRotation.getCameraRotation()})
--    cameraRotation.getCameraRotation() 返回的是"yaw+pitch(+后坐力偏移)"的完整旋转
--    (cameraRotation.txt:180)，而角色是客户端所有权的，HRP 的 CFrame 会同步给
--    服务器和其他客户端 —— 所以别人 HRP 的 LookVector 就是他的真实准星方向。
--    这是全 dump 里唯一能拿到"别人在瞄哪"的东西(相机本身是纯本地的)。
--    注意: 复制频率大概 10-20Hz, 所以要插值, 否则线会一格一格跳。
-- ============================================================
do
    local AL = { On = false, Len = 40, Thick = 0.05, Warn = true }
    PL.AIMLINE = AL

    local folder = Instance.new("Folder")
    folder.Name = TAG .. "_aim"
    folder.Archivable = false
    folder.Parent = VIS.get()

    local pool = {}     -- [player] = { part = Part, dir = Vector3 }

    local function recFor(plr)
        local rec = pool[plr]
        if not rec then
            local p = Instance.new("Part")
            p.Anchored = true
            p.CanCollide = false
            p.CanQuery = false
            p.CanTouch = false
            p.CastShadow = false
            p.Material = Enum.Material.Neon
            p.Size = Vector3.new(AL.Thick, AL.Thick, AL.Len)
            p.Transparency = 1
            p.Parent = folder
            rec = { part = p, dir = Vector3.zero }
            pool[plr] = rec
        end
        return rec
    end

    function AL.Set(on)
        AL.On = on
        if not on then
            for _, r in pairs(pool) do r.part.Transparency = 1 end
        end
    end

    reg(RunService.RenderStepped:Connect(function()
        if not AL.On then return end
        local seen = {}
        local myChar = LocalPlayer.Character
        local myHead = myChar and (myChar:FindFirstChild("Head") or myChar:FindFirstChild("head"))
        for _, e in ipairs(PL.enemies(true)) do
            seen[e.plr] = true
            local rec = recFor(e.plr)
            local root = e.root
            local dir = root.CFrame.LookVector
            -- 复制不是每帧到位, 线性插值一下才像"瞄准"
            if rec.dir.Magnitude < 0.1 then
                rec.dir = dir
            else
                rec.dir = rec.dir:Lerp(dir, 0.5)
                if rec.dir.Magnitude > 0.01 then rec.dir = rec.dir.Unit end
            end

            local head = e.char:FindFirstChild("Head") or e.char:FindFirstChild("head") or root
            local origin = head.Position
            local len = AL.Len
            local p = rec.part
            p.Size = Vector3.new(AL.Thick, AL.Thick, len)
            p.CFrame = CFrame.lookAt(origin + rec.dir * (len * 0.5), origin + rec.dir * (len * 0.5 + 1))

            -- 这条线有没有指着我 (点到射线距离)
            local aimingMe = false
            if AL.Warn and myHead then
                local toMe = myHead.Position - origin
                local along = toMe:Dot(rec.dir)
                if along > 0 and along < len * 2 then
                    if (toMe - rec.dir * along).Magnitude < 2.5 then aimingMe = true end
                end
            end
            p.Color = aimingMe and Color3.fromRGB(255, 60, 60)
                or (e.team == "T" and Color3.fromRGB(255, 150, 90) or Color3.fromRGB(120, 200, 255))
            p.Transparency = aimingMe and 0.1 or 0.45
        end
        for plr, r in pairs(pool) do
            if not seen[plr] then r.part.Transparency = 1 end
        end
    end))

    PL.addCleanup(function()
        AL.On = false
        pcall(function() folder:Destroy() end)
    end)
end
-- XGS_COPY_ANTI_AIM_BEGIN
do
(function()
-- Snapshot: Place_112757576021097, MovementReplication + AimState.
-- Plain native module APIs only; camera, position, timestamps and packet layout
-- remain owned by the game. No global metamethod hook or root-part writes.
return function(C)
    local R, A, PL = C.Runtime, C.Runtime.Game, C.PL
    local player, input = C.LocalPlayer, C.UserInputService
    local AA: {[string]: any} = {On=false, Active=false, Dead=false, YawMode="背身", PitchMode="关闭", YawBase="本地视角",
        YawOffset=180, PitchAngle=85, JitterAngle=90, JitterInterval=0.12, SpinSpeed=360,
        Animations=false, PauseFire=true, Tracks={}, Phase=1, PhaseAt=0, SpinYaw=0,
        LastAngleAt=nil, LastShot=-math.huge, Target=nil, TargetAt=0,
        MovementCount=0, AimCount=0, LastAimAt=-math.huge, Status="未启用"}
    PL.AA = AA
    R.AntiAimStatus = function() return {enabled=AA.On, active=AA.Active, status=AA.Status, movementWrites=AA.MovementCount, aimWrites=AA.AimCount} end
    local paths = {Packet="Shared/Movement/MovementPacket", Aim="Shared/InverseKinematics/AimState"}
    for _, path in pairs(paths) do A:module(path) end
    local function finite(n) return type(n)=="number" and n==n and math.abs(n)<math.huge end
    local function wrap(degrees) return (degrees + 180) % 360 - 180 end
    function AA.RestoreTracks()
        for track, speed in pairs(AA.Tracks) do
            pcall(function() if track.Parent and track.Speed == 0 then track:AdjustSpeed(speed) end end)
        end
        table.clear(AA.Tracks)
    end
    local function freezeTracks(character)
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
        if not animator then AA.RestoreTracks(); return end
        local playing = {}
        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            playing[track] = true
            if AA.Tracks[track] == nil then
                local speed = track.Speed
                local ok = pcall(track.AdjustSpeed, track, 0)
                if ok then AA.Tracks[track] = speed end
            end
        end
        for track in pairs(AA.Tracks) do if not playing[track] then AA.Tracks[track] = nil end end
    end
    function AA.Paused()
        local reason
        local character = player.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not AA.On or AA.Dead or not R.Alive then reason="未启用"
        elseif not (root and humanoid) or humanoid.Health <= 0 then reason="等待存活角色"
        elseif A:team(player) == nil then reason="观战或等待队伍"
        elseif C.environment().__XGSZenthUI and C.environment().__XGSZenthUI.Visible then reason="菜单打开"
        elseif input:GetFocusedTextBox() then reason="正在输入"
        elseif A.Unfocused then reason="窗口失焦"
        elseif AA.PauseFire then
            local gun = A:module("Gun")
            if input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                or input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
                or os.clock()-AA.LastShot < 0.18
                or gun and type(gun.get_zoom_level)=="function" and gun.get_zoom_level()>0 then
                reason="开火或开镜"
            end
        end
        if character ~= AA.Character then
            AA.RestoreTracks()
            AA.Character, AA.Phase, AA.PhaseAt, AA.SpinYaw, AA.LastAngleAt = character, 1, 0, 0, nil
            AA.Target, AA.TargetAt = nil, 0
        end
        AA.Root = root
        if reason then
            AA.Active, AA.Status, AA.LastAngleAt = false, reason, nil
            AA.RestoreTracks()
            return true
        end
        return false
    end
    local function enemyYaw(root)
        local now = os.clock()
        if now >= AA.TargetAt or not (AA.Target and AA.Target.Parent) then
            AA.Target, AA.TargetAt = nil, now + 0.1
            local distance = math.huge
            for _, enemy in ipairs(PL.enemies(true)) do
                local length = (enemy.root.Position-root.Position).Magnitude
                if length>0.05 and length<distance then AA.Target, distance=enemy.root, length end
            end
        end
        if AA.Target then
            local delta = AA.Target.Position-root.Position
            if delta.Magnitude>0.05 then return math.deg(math.atan2(-delta.X,-delta.Z)) end
        end
        return nil
    end
    local function moveYaw()
        local move = A:module("Move")
        if move and type(move.get_velocity) == "function" then
            local ok, velocity = pcall(move.get_velocity)
            if ok and typeof(velocity) == "Vector3" then
                local flat = Vector3.new(velocity.X, 0, velocity.Z)
                if flat.Magnitude > 0.5 then
                    return math.deg(math.atan2(-flat.X, -flat.Z))
                end
            end
        end
        return nil
    end
    local function advanceJitter(now)
        if AA.YawMode=="抖动" or AA.PitchMode=="抖动" then
            if now-AA.PhaseAt>=math.max(0.05,AA.JitterInterval) then AA.PhaseAt,AA.Phase=now,-AA.Phase end
        end
    end
    function AA.Pitch(value)
        if AA.PitchMode=="朝下" then return -85 end
        if AA.PitchMode=="朝上" then return 85 end
        if AA.PitchMode=="自定义" then return math.clamp(AA.PitchAngle,-85,85) end
        if AA.PitchMode=="抖动" then
            advanceJitter(os.clock())
            return math.clamp(AA.Phase*math.clamp(AA.JitterAngle,10,85),-85,85)
        end
        return math.clamp(value,-85,85)
    end
    function AA.Angles(yaw, pitch)
        assert(finite(yaw) and finite(pitch), "原生朝向不是有效数值")
        local now = os.clock()
        local dt = AA.LastAngleAt and math.clamp(now-AA.LastAngleAt,0,0.2) or 0
        AA.LastAngleAt = now
        advanceJitter(now)
        local base = yaw
        if AA.YawMode ~= "关闭" then
            if AA.YawBase == "朝向敌人" then
                base = enemyYaw(AA.Root) or base
            elseif AA.YawBase == "移动方向 (Move AA)" then
                base = moveYaw() or base
            end
        end
        if AA.YawMode=="背身" then yaw=base+180
        elseif AA.YawMode=="自定义" then yaw=base+AA.YawOffset
        elseif AA.YawMode=="抖动" then yaw=base+AA.Phase*AA.JitterAngle
        elseif AA.YawMode=="旋转" then AA.SpinYaw=wrap(AA.SpinYaw+AA.SpinSpeed*dt);yaw=base+AA.SpinYaw end
        if AA.PitchMode=="朝下" then pitch=-85
        elseif AA.PitchMode=="朝上" then pitch=85
        elseif AA.PitchMode=="自定义" then pitch=math.clamp(AA.PitchAngle,-85,85)
        elseif AA.PitchMode=="抖动" then pitch=AA.Phase*math.clamp(AA.JitterAngle,10,85) end
        return AA.YawMode=="关闭" and yaw or wrap(yaw), AA.PitchMode=="关闭" and pitch or math.clamp(pitch,-85,85)
    end
    -- Local third-person body sync: report-only AA would leave the visible own
    -- character facing the real camera direction.
    local visualStep = "XGS_AntiAimLocal_" .. TAG
    local function visualStepFn()
        if not AA.On or not AA.Active or not AA.VisualYaw then return end
        if not TP or not TP.On or not TP.ShowSelf then return end
        if os.clock() - (AA.VisualAt or 0) > 0.3 then return end
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not (humanoid and humanoid.Health > 0 and root and root.Parent) then return end
        root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, math.rad(AA.VisualYaw), 0)
    end
    local function bindVisual()
        if AA.VisualBound then return end
        local ok = pcall(function()
            C.RunService:BindToRenderStep(visualStep, Enum.RenderPriority.Camera.Value + 5, visualStepFn)
        end)
        AA.VisualBound = ok == true
    end
    local function unbindVisual()
        if not AA.VisualBound then return end
        pcall(function() C.RunService:UnbindFromRenderStep(visualStep) end)
        AA.VisualBound = false
    end
    function AA.Release()
        local ok = A:restore("anti_aim")
        AA.Hook, AA.Active = nil, false
        unbindVisual()
        AA.RestoreTracks()
        return ok
    end
    function AA.Fail(message)
        AA.On, AA.Status = false, "已停止："..tostring(message)
        AA.Release()
        A:issue("AntiAim", message)
        R.UISet("AntiAim", false)
    end
    local function owned()
        local h=AA.Hook
        return h and h.Packet.write_client==h.Writer and h.Network.FireUnreliable==h.Send
    end
    local function desired(yaw,pitch)
        if AA.Paused() then return yaw,pitch,false end
        if not owned() then AA.Fail("朝向接口已被其他代码修改");return yaw,pitch,false end
        local ok,y,p = pcall(AA.Angles,yaw,pitch)
        if not ok then AA.Fail(y);return yaw,pitch,false end
        AA.Active, AA.Status, AA.LastPitch = true,"原生朝向已接入；其他客户端效果待确认",p
        return y,p,true
    end
    local function safeDesired(yaw,pitch)
        local ok,y,p,active=pcall(desired,yaw,pitch)
        if not ok then AA.Fail(y);return yaw,pitch,false end
        return y,p,active
    end
    local function desiredPitch(pitch)
        if AA.Paused() then return pitch,false end
        if not owned() then AA.Fail("朝向接口已被其他代码修改");return pitch,false end
        local ok,p=pcall(AA.Pitch,pitch)
        if not ok then AA.Fail(p);return pitch,false end
        AA.Active, AA.Status = true, "原生朝向已接入；其他客户端效果待确认"
        return p,true
    end
    local function safePitch(pitch)
        local ok,p,active=pcall(desiredPitch,pitch)
        if not ok then AA.Fail(p);return pitch,false end
        return p,active
    end
    function AA.Set(on)
        on=on==true
        if on and AA.On and owned() then return end
        AA.On=false
        assert(AA.Release(),"旧反瞄接口尚未恢复")
        if not on then AA.Status="未启用";return end
        assert(not AA.Dead,"反瞄已卸载")
        local packet,aim,network = A:must(paths.Packet),A:must(paths.Aim),A:must("Network")
        assert(packet.CLIENT_SIZE==37 and type(packet.write_client)=="function", "MovementPacket 接口版本不符")
        assert(aim.SIGNAL=="ik_aim_state" and aim.MAX_PITCH==85 and type(aim.pack)=="function", "AimState 接口版本不符")
        assert(type(network.FireUnreliable)=="function", "缺少原生 FireUnreliable")
        local writer,send=packet.write_client,network.FireUnreliable
        local h={Packet=packet,Network=network}
        h.Writer=function(crouched,position,yaw,pitch,timestamp,crouchAmount,punch,...)
            local y,p,active=safeDesired(yaw,pitch)
            local result=writer(crouched,position,y,p,timestamp,crouchAmount,punch,...)
            if active then
                AA.MovementCount+=1
                AA.VisualYaw, AA.VisualPitch, AA.VisualAt = y, p, os.clock()
            end
            return result
        end
        h.Send=function(name,...)
            if name==aim.SIGNAL then
                local pitch,flags=...
                if finite(pitch) and finite(flags) then
                    local p,active=safePitch(pitch)
                    if active and AA.PitchMode~="关闭" then pitch=math.floor(p+0.5);AA.AimCount+=1 end
                    AA.LastAimPitch,AA.LastAimFlags,AA.LastAimAt=pitch,flags,os.clock()
                    return send(name,pitch,flags,select(3,...))
                end
            end
            local result=table.pack(send(name,...))
            -- Native IK sender deduplicates its real pitch for up to a second.
            -- Reuse its last flags; only refresh a changed spoof pitch at <=10Hz.
            if name=="movement_update" and AA.On and AA.PitchMode~="关闭" and finite(AA.LastAimFlags)
                and AA.Active and os.clock()-AA.LastAimAt>=0.1 and not AA.Paused() then
                local pitch=math.floor(AA.LastPitch+0.5)
                if pitch~=AA.LastAimPitch then
                    local ok,message=pcall(send,aim.SIGNAL,pitch,AA.LastAimFlags)
                    if not ok then AA.Fail(message)
                    else AA.LastAimPitch,AA.LastAimAt=pitch,os.clock();AA.AimCount+=1 end
                end
            end
            return table.unpack(result,1,result.n)
        end
        local ok,message=pcall(function()
            A:change("anti_aim",packet,"write_client",h.Writer)
            A:change("anti_aim",network,"FireUnreliable",h.Send)
        end)
        if not ok then AA.Release();error(message,0) end
        AA.Hook,AA.On,AA.Status=h,true,"等待原生移动上报"
        AA.LastAngleAt,AA.LastAimFlags,AA.LastAimPitch=nil,nil,nil
        AA.LastAimAt=-math.huge
        AA.VisualYaw,AA.VisualPitch,AA.VisualAt=nil,nil,0
        bindVisual()
        A.Issues.AntiAim=nil
    end
    local elapsed=0
    C.reg(C.RunService.Heartbeat:Connect(function(dt)
        elapsed+=dt
        if elapsed<0.1 then return end
        elapsed=0
        if not AA.On then return end
        local ok,message=pcall(function()
            if not owned() then AA.Fail("朝向接口所有权改变");return end
            if not AA.Paused() and AA.Animations then freezeTracks(AA.Character)
            elseif not AA.Animations then AA.RestoreTracks() end
        end)
        if not ok then AA.Fail(message) end
    end))
    local retryAt=0
    C.reg(C.RunService.Heartbeat:Connect(function()
        if AA.Dead or AA.ShotConn or os.clock()<retryAt then return end
        retryAt=os.clock()+1
        local ok,connection=pcall(function() return A:shotSignal():Connect(function() AA.LastShot=os.clock() end) end)
        if ok then AA.ShotConn=connection end
    end))
    PL.addCleanup(function()
        AA.On,AA.Dead=false,true
        AA.Release()
        if AA.ShotConn then AA.ShotConn:Disconnect();AA.ShotConn=nil end
    end)
    return AA
end
end)()({Runtime=Runtime, PL=PL, LocalPlayer=LocalPlayer, UserInputService=UserInputService, Workspace=Workspace, RunService=RunService, reg=reg, environment=getgenv})
end
-- XGS_COPY_ANTI_AIM_END

-- ============================================================
-- 11. 躲子弹: 有人把准星压在我身上时, 直接闪到他背后
--    判定复用第 10 块的原理: 敌人 HRP 的 LookVector = 他的准星方向。
--    命中条件 = 我的头到"他的准星射线"的垂直距离 < Angle 截距, 且投影为正
--    (也就是他正对着我这条线上)。满足就把他身后 Back 格的位置写进控制器。
-- ============================================================


-- ============================================================
-- 11.5 敌人弹道侦测 (纯下行事件重建, 不碰上行包)
--   这个游戏的子弹是 hitscan (射手客户端 Raycast + Send("Shot") 上报, 服务端结算),
--   没有飞行过程, 所以"预判"要拆成两件事看:
--
--   ① 复原弹道 —— 完全可行, 因为服务端会把每一枪都广播给其他客户端:
--        Client.txt:6031  u65.TracerServer.OnClientEvent:Connect(function(p713, p714, p715)
--            u716.Attachment.WorldCFrame = Gun.Flash.CFrame   -- 起点 = 射手枪口
--            u716.Attachment1.WorldPosition = p713            -- 终点 = 这一枪的落点
--        也就是说**起点和落点都是公开信息**, 方向和距离都能精确算出来。
--        (另外 WallbangTracer.OnClientEvent(a, b) 是穿墙段的两个世界点, Client.txt:5823)
--
--   ② 躲开 —— 只能躲"下一发"。TracerServer 是服务端**结算完之后**才广播的,
--      收到时这一枪的伤害已经落到你身上了。连发武器第一发之后还有 5~10 发,
--      挨了第一发立刻横移, 后面几发就打空 —— 这是唯一有实战意义的时序。
--
--   所以这个模块做三件事:
--      · 画出每一枪的真实弹道, 颜色区分"冲我/近失/偏离"
--      · 统计每个敌人: 开枪数 / 冲我数 / 平滑射速 (90/60/gap)
--      · 可选: 收到"冲我"的那一枪立刻垂直于弹道侧移 (Guard)
-- ============================================================


-- ============================================================
-- 11.6 穿墙判定 (wallbang 可行性)
--    穿透算法照抄游戏自己的 construct_fire.txt:2158-2160:
--        budget = MaxRange
--        budget = clamp(budget * (材质距离系数 × 枪穿透力/250) - 本段飞行距离, 1, 1000)
--        伤害   = 伤害 × 材质伤害系数
--    材质系数在 v_surfaceproperties.txt:7-24 (只有 4 种):
--        Concrete 0.1/0.25   Metal 0.05/0.2   Wood 0.5/0.8   Flesh 0.7/0.7
--    预算被 clamp 到 1 就等于打不动了; 层数上限 4 (u22.max_walls_penetrated=4, :42)。
--    枪的 Penetration_Power / Bullet_Range 从 Import.v_weapon 取。
-- ============================================================
do
    local WL = { On = false, Hz = 4 }
    PL.WALL = WL

    local labels = setmetatable({}, { __mode = "k" })
    local function tagFor(ch)
        local g = labels[ch]
        if g and g.Parent then return g end
        local host = ch:FindFirstChild("Head") or ch:FindFirstChild("HumanoidRootPart")
        if not host then return nil end
        g = Instance.new("BillboardGui")
        g.Name = TAG .. "_wall"
        g.Size = UDim2.fromOffset(250, 18)
        g.StudsOffsetWorldSpace = Vector3.new(0, 1.15, 0)
        g.AlwaysOnTop = true
        g.MaxDistance = 600
        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Size = UDim2.fromScale(1, 1)
        t.Font = Enum.Font.GothamBold
        t.TextSize = 13
        t.TextStrokeTransparency = 0.45
        t.Text = ""
        t.Parent = g
        g.Parent = host
        labels[ch] = g
        return g
    end

    local acc = 0
    reg(RunService.Heartbeat:Connect(function(dt)
        if not WL.On then return end
        acc = acc + dt
        if acc < 1 / WL.Hz then return end
        acc = 0
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local origin = Runtime.NativeOrigin() or cam.CFrame.Position

        for _, e in ipairs(PL.enemies(true)) do
            local head = e.char:FindFirstChild("Head") or e.root
            local g = head and tagFor(e.char)
            if g and head then
                local estimate = SAU.awSimulate(origin, head.Position, e.char, head, {budget = 4})
                local t = g:FindFirstChildWhichIsA("TextLabel")
                if t then
                    if estimate then
                        t.Text = string.format("%d 墙 · 伤害 %.1f · 余血 %.1f", estimate.Walls, estimate.Damage, estimate.HealthLeft)
                        t.TextColor3 = SAU.awAccept(estimate) and Color3.fromRGB(120, 255, 160) or Color3.fromRGB(255, 180, 80)
                    else
                        t.Text = "无法命中 / 数据未就绪"
                        t.TextColor3 = Color3.fromRGB(150, 150, 150)
                    end
                end
            end
        end
    end))

    function WL.Set(on)
        WL.On = on
        if not on then
            for ch, g in pairs(labels) do
                if g then pcall(function() g:Destroy() end) end
                labels[ch] = nil
            end
        end
    end
    PL.addCleanup(function() WL.Set(false) end)
end

-- ============================================================
-- 11.7 扫射弹道图 (预演这一梭子会飘到哪)
--    每把枪的弹道曲线是固定的, 数据在 Import/GunWork/Client/CSSpread/Seed:
--      Seed[CWeaponId] = { {x像素,y像素}, ... }   -- 1920x1080 基准, y 向上为正
--    CWeaponId 从 WeaponIndexClient[武器名].CWeaponId 拿
--    (WeaponIndexClient.txt:9 `AK47 = { CWeaponId = 223, ... }`)。
--    用 CSSpread:GenerateRecoilPattern(id) 取表 (CSSpread.txt:11 -> Seed.txt:635)。
--    绘制: 把每个像素偏移按当前 FOV 折算到相机前方 Dist 格的平面上, 连成一串小球。
-- ============================================================


-- ============================================================
-- 12. 秒拆包 / 秒下包
--    拆包: 客户端是纯本地计时 —— Defuse.txt:143 拿 DefuseKit 决定 10s/5s,
--          :229-246 本地 tick() 数到 0 才 FireServer。FinishDefuse 不带任何参数,
--          服务器拿不到"你拆了多久"这个信息, 所以拆秒与否全看服务端自己有没有计时。
--          RequestDefuse:FireServer(C4)  ->  FinishDefuse:FireServer()
--    下包: Client.txt:5336  Begin -> 本地等 3.2 秒 -> :5372 Stop + :5373 BombPlanted(位置, 朝向)
--          这里只跳过那 3.2 秒, 位置仍然取脚下的 DefusePart(包点)。
--          (试过"全图下包"——服务端不认, 已移除)
--    所有请求都包 pcall: 服务端不认的时候只是没反应, 不会把客户端搞崩。
--
--    【实测 2026-10-25】T 阵营也能拆包 → 服务端不校验阵营。
--         客户端的 requestDefuse (Client.txt:5230) 自己查了五个条件, 一个都没同步到服务端:
--           ① u45 (正在拆/正在下包)  ② C4 的 Undefusable 属性  ③ 有 Handle
--           ④ 活着 + HumanoidRootPart + PlayerStates.Team.Value == "CT"
--           ⑤ Raycast 的 Include 只有 {Map.Geometry, Handle}, 必须第一个命中 Handle
--              (等于"有视线"), 且 Distance <= 10
--         我们绕过的是这一层: 服务端只认 FinishDefuse 这个无参消息。
--         → 【实测 2026-10-25】服务端**有**距离验证, 远程拆包不成立(拉到 300 无效)。
--           15 格能成、300 格不行, 真实阈值没二分出来 —— 客户端自己的门槛是 10 格
--           (Client.txt:5265 `if v622.Distance > 10`), 服务端比它宽一点点。
--           所以这个功能的实际价值只剩"跳过 10 秒计时", 别指望隔墙隔半张图拆。
--           SkipRequest 保留: 还能用来判断服务端是不是靠 RequestDefuse 建状态。
-- ============================================================


-- ============================================================
-- 15. 静步 (复用 __namecall 钩子, 不另装一条链)
--     (编号沿用的是旧版; 原 15 换边出生 和 15.5 HurtSelf 探针已按需求移除)
-- ============================================================


-- ============================================================
-- 17. 自定义准星 (纯本地绘制, 与游戏准星互不影响)
--     编号跳过 16: 旧版 16 号功能已从本脚本移除, 没留下可考证的记录。
--     这里不擅自补一个顶上, 也不重排后续编号 —— 一旦重排, 15~20 段里所有
--     交叉引用的注释、和外部面板 (xgs_external) 的对照表会全部错位。
--     留空号 + 这一行说明, 比编一个功能占位要好。
-- ============================================================
do
    local X = { On = false, Len = 7, Gap = 4, Thick = 2, Dot = true, ColorName = "绿色", HideGame = false }
    PL.XHAIR = X

    X.Colors = {
        ["绿色"] = Color3.fromRGB(70, 255, 110),
        ["红色"] = Color3.fromRGB(255, 80, 80),
        ["青色"] = Color3.fromRGB(80, 230, 255),
        ["白色"] = Color3.fromRGB(240, 240, 240),
        ["黄色"] = Color3.fromRGB(255, 230, 80),
        ["品红"] = Color3.fromRGB(255, 90, 220),
    }

    local layer = Instance.new("Frame")
    layer.BackgroundTransparency = 1
    layer.Size = UDim2.fromScale(1, 1)
    layer.Visible = false
    layer.Parent = PL.gui

    local bars = {}
    for i = 1, 4 do
        local b = Instance.new("Frame")
        b.BorderSizePixel = 0
        b.Visible = false
        b.Parent = layer
        bars[i] = b
    end
    local dot = Instance.new("Frame")
    dot.BorderSizePixel = 0
    dot.Visible = false
    dot.Parent = layer

    local function color() return X.Colors[X.ColorName] or Color3.new(1, 1, 1) end

    reg(Runtime.UIConnect("XHAIR/RenderStepped", 0.025, function()
        if not X.On then
            if layer.Visible then layer.Visible = false end
            return
        end
        layer.Visible = true
        local vx, vy = PL.viewport()
        local cx, cy = vx * 0.5, vy * 0.5
        local L, G, T = X.Len, X.Gap, X.Thick
        local c = color()
        bars[1].Size = UDim2.fromOffset(T, L); bars[1].Position = UDim2.fromOffset(cx - T / 2, cy - G - L)
        bars[2].Size = UDim2.fromOffset(T, L); bars[2].Position = UDim2.fromOffset(cx - T / 2, cy + G)
        bars[3].Size = UDim2.fromOffset(L, T); bars[3].Position = UDim2.fromOffset(cx - G - L, cy - T / 2)
        bars[4].Size = UDim2.fromOffset(L, T); bars[4].Position = UDim2.fromOffset(cx + G, cy - T / 2)
        for _, b in ipairs(bars) do
            b.BackgroundColor3 = c
            b.Visible = true
        end
        if X.Dot then
            dot.Size = UDim2.fromOffset(T, T)
            dot.Position = UDim2.fromOffset(cx - T / 2, cy - T / 2)
            dot.BackgroundColor3 = c
            dot.Visible = true
        else
            dot.Visible = false
        end
    end))

    -- 隐藏游戏自带准星: 只按名字猜, 尽量少碰
    local hidden = {}
    local function setGameCross(visible)
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if not pg then return end
        if visible then
            for inst, was in pairs(hidden) do
                if inst and inst.Parent then pcall(function() inst.Visible = was end) end
            end
            hidden = {}
            return
        end
        for _, d in ipairs(pg:GetDescendants()) do
            if d:IsA("GuiObject") and d.Visible
                and string.find(string.lower(d.Name), "crosshair", 1, true) then
                hidden[d] = d.Visible
                d.Visible = false
            end
        end
    end

    function X.Set(on)
        X.On = on
        layer.Visible = on
        setGameCross(on and X.HideGame or false)
        if not on then
            for _, b in ipairs(bars) do b.Visible = false end
            dot.Visible = false
        end
    end
    function X.SetHideGame(on)
        X.HideGame = on
        setGameCross(X.On and on or false)
    end
    PL.addCleanup(function()
        X.On = false
        pcall(function() setGameCross(true) end)
        pcall(function() layer:Destroy() end)
    end)
end

-- ============================================================
-- 18. 敌人报点 (Remotes.Alert 是通用的 ping: 位置+队伍, 服务端只转发给同队)
--    Client_2.txt:708 接收端只判 `Team.Value == p115`, 不校验你看得见看不见。
-- ============================================================


-- ============================================================
-- 19. 命中统计 HUD
--    数据源全部是服务端回执, 不是本地猜的:
--      · 开火数: BindableEvents.ClientFired (construct_fire.txt:2468, 每枪一发)
--      · 命中数/伤害: Remotes.PlayerHurt.OnClientEvent(受害者, 伤害, 是否子弹)
--        (DamageIndicator.txt:312, 服务器确认后才会发 -> 命中率是真命中率)
--      · 击杀: 我打中过的目标 1.2 秒内 PlayerStates.Alive 翻 false
--    回合重置: BindableEvents.RoundStart + CharacterAdded。
-- ============================================================
do
    local ST = {
        On = false,
        Shots = 0, Hits = 0, Damage = 0, Kills = 0,
        rShots = 0, rHits = 0, rDamage = 0, rKills = 0,   -- 本回合
        lastHitName = "-",
    }
    PL.STATS = ST

    local statsConnections, statsReady, lastRound, retryAt = {}, false, nil, 0
    local function resetRound()
        ST.rShots, ST.rHits, ST.rDamage, ST.rKills = 0, 0, 0, 0
    end
    local function connectStats()
        local made = {}
        local ok, message = pcall(function()
            made[#made + 1] = Runtime.Game:connectSignal("gun_fired", function(_, _, _, pellet)
                if pellet ~= 1 then return end
                ST.Shots += 1; ST.rShots += 1
            end)
            made[#made + 1] = Runtime.Game:connectSignal("hit_confirmed", function(hits)
                if type(hits) ~= "table" then return end
                for _, hit in ipairs(hits) do
                    if type(hit.Damage) == "number" and hit.Damage > 0 then
                        ST.Hits += 1; ST.rHits += 1
                        ST.Damage += hit.Damage; ST.rDamage += hit.Damage
                        ST.lastHitName = hit.Humanoid and hit.Humanoid.Parent and hit.Humanoid.Parent.Name or "-"
                        if hit.Killed then ST.Kills += 1; ST.rKills += 1 end
                    end
                end
            end)
        end)
        if not ok then
            for _, connection in ipairs(made) do connection:Disconnect() end
            Runtime.Game:issue("Stats", message)
            return false
        end
        statsConnections = made
        Runtime.Game.Issues.Stats = nil
        return true
    end
    reg(Runtime.UIConnect("STATS/Heartbeat", 0.05, function()
        if not ST.On then return end
        if not statsReady and os.clock() >= retryAt then
            retryAt = os.clock() + 3
            statsReady = connectStats()
        end
        local round = Runtime.Game:state("Round")
        if round ~= lastRound then lastRound = round; resetRound() end
    end))
    PL.addCleanup(function()
        for _, connection in ipairs(statsConnections) do connection:Disconnect() end
    end)

    -- HUD: 一行总, 一行本回合, 0.2s 刷一次
    local lbl = Instance.new("TextLabel")
    lbl.Name = TAG .. "_stats"
    lbl.BackgroundTransparency = 0.35
    lbl.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
    lbl.BorderSizePixel = 0
    lbl.TextColor3 = Color3.fromRGB(180, 255, 190)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    lbl.Size = UDim2.fromOffset(300, 64)
    lbl.Position = UDim2.new(0.008, 0, 0.24, 0)
    lbl.Visible = false
    lbl.Parent = PL.gui

    local acc = 0
    reg(Runtime.UIConnect("STATS/RenderStepped", 0.05, function(dt)
        if not ST.On then
            if lbl.Visible then lbl.Visible = false end
            return
        end
        acc = acc + dt
        if acc < 0.2 then return end
        acc = 0
        local function pct(a, b) return b > 0 and math.floor(a / b * 100 + 0.5) or 0 end
        lbl.Text = string.format(
            "射 %d  中 %d  (%d%%)\n伤 %d  杀 %d  [%s]\n回合: %d发 %d中 %d%%  伤%d 杀%d",
            ST.Shots, ST.Hits, pct(ST.Hits, ST.Shots),
            ST.Damage, ST.Kills, ST.lastHitName,
            ST.rShots, ST.rHits, pct(ST.rHits, ST.rShots), ST.rDamage, ST.rKills)
        lbl.Visible = true
    end))

    function ST.Set(on) ST.On = on end
    function ST.Reset()
        ST.Shots, ST.Hits, ST.Damage, ST.Kills = 0, 0, 0, 0
        resetRound()
    end
    PL.addCleanup(function() ST.On = false; pcall(function() lbl:Destroy() end) end)
end

-- ============================================================
-- 19.5 无限手雷 —— 游戏自带官方开关
--    workspace 的 "InfiniteGrenades" 属性为 true 时:
--      ① DestroyGrenade 处理器跳过扣减/移除 (Client_2.txt:1577),
--         loadout 里手雷永远在, 扔完按 4 重新装备 → 无限扔;
--      ② 购买菜单也跳过 "Bought_X" 次数限制 (BuyMenu.txt:1906)。
--    属性是客户端本地 Set 的, 服务端感知不到;
--    投掷上行包走游戏原流程, 和真包一模一样。
-- ============================================================



-- ---------- 总卸载 ----------
function PL.Unload()
    for _, fn in ipairs(PL.cleanups) do pcall(fn) end
    PL.cleanups = {}
    pcall(function() if PL.gui then PL.gui:Destroy() end end)
end


-- ============================================================
-- 兜底: 重生/换角色时松开可能残留的左键
--   自动扳机是 mouse1press 按住不放, 如果这一瞬间角色死了/过场了,
--   游戏侧会一直以为左键按着 —— 表现就是"人站着自动开枪 / 点不了东西"。
-- ============================================================
do
    reg(LocalPlayer.CharacterAdded:Connect(function()
        saFireRelease()
    end))
end

end
PL.Init()

-- ============================================================
-- 独立自动扳机 AT: 表在这里声明, 实现见下面的 AT.Init
--   声明必须放在这里而不是实现旁边: UI 段 / 卸载都要读 AT.On, 而它们在
--   Luau 里只看"词法上前面出现过"的 local —— 放到后面会静默变成全局 nil。
-- ============================================================
local AT = {
    On = false,
    -- 开火方式固定成"按住不放"(交给游戏原生射速): 原来的「按住不放」开关已经去掉。
    -- 点射那套 press->0.08s->release 反而更差 —— 前半段白等, 而且按下那一刻
    -- 经常正好撞在游戏自己的射击冷却里(AttemptFire 提前 return 不清 u334),
    -- 那一发会被锁存到松手之后才打出去, 打的时候目标早就不在原地了。
    Scope = false,    -- 自动开镜: 识别枪械可否开镜+是否已开镜, 没开镜才右键
    ScopeDelay = 60,  -- 自己按下右键后等多少毫秒才扣左键(默认 60ms)
    Team = true,      -- 队友不打（射线模式）
    ShowFOV = false,  -- 画出"判定角"对应的屏幕圈
}

-- 自动扳机的 FOV 圈: 静默模式下画与静默自瞄一致的 FOV 半径 (颜色在设置页调)
local atCircle = Drawing.new("Circle")
atCircle.Thickness = 1.5
atCircle.NumSides = 64
atCircle.Filled = false
atCircle.Color = UI_COLORS.atFOV
atCircle.Transparency = 0.6
atCircle.Visible = false


-- ============================================================
-- 独立自动扳机 (从静默自瞄里拆出来, 放在「枪械」页)
-- ------------------------------------------------------------
-- 只做一件事: 看见目标就按住开火键(可选先按住右键开镜；R8 左轮用右键快速开火)。
-- 判据跟随瞄准模式: 自瞄开=准星射线打到敌人; 静默开=直接使用静默自瞄的同一份
-- saShotPoint() 锁定结果；没有锁定点就不扣扳机。每 50ms 刷新一次。
--
-- saPressing 是静默那一段的顶层 local, 这里共用；下一次按压前先确认锁定仍然有效。
-- ============================================================
function AT.Init()
local conn
local pickCool = 0
local aimPos = nil

local function atAlive(ch)
    local h = ch and ch:FindFirstChildOfClass("Humanoid")
    return h ~= nil and h.Health > 0
end

local function atTeamOK(ch, myChar)
    if not AT.Team then return true end
    local mine, theirs = characterTeam(myChar), characterTeam(ch)
    -- 拿不到队伍(自定义角色 / 队伍模块没加载)时不拦: 宁可偶尔打到队友,
    -- 也不要整个功能不触发 —— 那种"开了没反应"比误伤更难排查
    if mine == nil or theirs == nil then return true end
    return mine ~= theirs
end

local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.IgnoreWater = true

local function atPick(cam)
    local myChar = LocalPlayer.Character
    local origin = Runtime.NativeOrigin() or cam.CFrame.Position
    local look = cam.CFrame.LookVector
    if myChar then
        rp.FilterDescendantsInstances = { myChar, cam }
    else
        rp.FilterDescendantsInstances = { cam }
    end

    -- 跟随当前开启的瞄准模式: 自瞄=准星射线模式; 静默=与静默自瞄一致的 FOV/360。
    -- 两者都没开时自动扳机不扣扳机(没有瞄准辅助就不自动开火)。
    local rayMode = AIM.Enabled
    local silentMode = (not rayMode) and SilentOn
    if not rayMode and not silentMode then return nil end

    if rayMode then
        -- 射线模式: 准星射线打到敌人即开火, 不再用夹角圆锥
        local hit = Workspace:Raycast(origin, look * 2000, rp)
        if hit then
            local model = hit.Instance:FindFirstAncestorOfClass("Model")
            if model and model ~= myChar and atAlive(model) and atTeamOK(model, myChar) then
                return hit.Position
            end
        end
        return nil
    end

    -- 静默模式: 必须使用与静默自瞄同一份锁定点；没有锁定点就不扣扳机，
    -- 避免自动扳机自己选目标、Shot 钩子却因 saAimPos 为空而放行原方向。
    return SAU.saShotPoint()
end

-- ---- 自动开镜 ----
-- 按住右键开镜; 目标丢失 / 角色死亡 / 开关关掉 / 卸载时松开。
-- 用 mouse2press / mouse2release (执行器注入的窗口消息, 和 mouse1 同一族)。
-- 没有这两个函数的执行器上自动开镜直接不可用 —— 那种情况退回"不开镜照打",
-- 不能因为开不了镜就把整个自动扳机打成哑巴。
local scoped = false
local scopeAt = 0

local function hasScopeAPI()
    return type(mouse2press) == "function" and type(mouse2release) == "function"
end

local function scopeOn()
    if scoped or not hasScopeAPI() then return end
    pcall(mouse2press)
    scoped = true
    scopeAt = os.clock()
end

local function scopeOff()
    if not scoped then return end
    scoped = false
    -- 右键可能正被 R8 自动开火用着，别把它的按压一起松掉。
    if not (saPressing and saPressAlt) then pcall(mouse2release) end
end

-- 枪械是否具备开镜条件: 新版 Gun.get_weapon() 的 AltMode == "Zoom" 且带 Zoom 表。
local function weaponCanScope()
    local gun = Runtime.Game:module("Gun")
    local weapon = gun and type(gun.get_weapon) == "function" and gun.get_weapon()
    return weapon ~= nil and weapon.Kind == "Gun" and weapon.AltMode == "Zoom" and weapon.Zoom ~= nil
end

-- 是否正在开镜: 直接读原生 Gun.get_zoom_level()。
local function isScopedNow()
    local gun = Runtime.Game:module("Gun")
    return gun ~= nil and type(gun.get_zoom_level) == "function" and gun.get_zoom_level() > 0
end

local function atTick()
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local ui = getgenv().__XGSZenthUI
    if Runtime.Game.Unfocused or ui and ui.Visible or UserInputService:GetFocusedTextBox() then
        saFireRelease()
        scopeOff()
        aimPos = nil
        atCircle.Visible = false
        return
    end

    -- FOV 圈: 把"与视线夹角 ≤ Angle°"换算成像素半径 ——
    -- 焦距 px = 0.5*屏高 / tan(fovY/2), 半径 = tan(判定角) * 焦距。
    -- 开镜时 fovY 变小 -> 焦距变大 -> 圈跟着变大, 和夹角判据始终保持一致
    -- FOV 圈: 静默模式画与静默自瞄一致的 FOV 半径(跟随鼠标); 射线模式无圆锥不画
    if AT.ShowFOV and not AIM.Enabled and SilentOn and not SA_SET.ThreeSixty then
        atCircle.Position = UserInputService:GetMouseLocation()
        atCircle.Radius = SA_SET.FOV
        atCircle.Visible = true
    else
        atCircle.Visible = false
    end

    local myChar = LocalPlayer.Character
    -- 死了 / 过场 / 角色被删: 立刻松手。按住不放的模式下漏这一步, 游戏侧会一直
    -- 以为鼠标键按着 —— 复活后开局自动开枪、点不了 UI
    if not myChar or not atAlive(myChar) then
        saFireRelease()
        scopeOff()
        aimPos = nil
        return
    end

    local now = os.clock()

    -- 20Hz 选目标: 判据是角度级的, 每帧重算纯浪费; 开火状态机仍按帧走
    if now - pickCool >= 0.05 then
        pickCool = now
        aimPos = atPick(cam)
    end

    local target = aimPos
    if not target then
        saFireRelease()
        scopeOff()
        return
    end

    -- ---- 自动开镜: 识别枪械可否开镜 + 是否已开镜 ----
    -- 能开镜且还没开镜 -> 按一下右键并等 ScopeDelay; 已经开镜 -> 不再右键直接开火;
    -- 当前枪械不能开镜 -> 松开可能按住的右键, 避免永久开镜压移速。
    if AT.Scope and hasScopeAPI() then
        if weaponCanScope() then
            if not isScopedNow() then
                scopeOn()
                if (now - scopeAt) * 1000 < (AT.ScopeDelay or 60) then return end
            end
        else
            scopeOff()
        end
    elseif scoped then
        scopeOff()
    end

    -- ---- 开火: 按住不放(固定实现) ----
    -- 游戏自己的开火循环在 Client.txt:625 的 RenderStepped 里
    --     if u106 == true and u83 == false then u6() end   -- u106 = 鼠标是否按住
    -- u6() -> AttemptFire, 内部再用时间戳 u333 卡武器原生射速
    --     :1788 local v344 = u333 < time()   :2469 u333 = time() + fire_rate
    -- 所以"一直按住"打出来的就是枪的原始射速, 一发不多一发不少, 而且是游戏
    -- 自己在按下期间挑时机打出去的 —— 每一发都拿到最新的目标位置。
    --
    -- 旧的 press -> 按住 0.08s -> release -> 再等一个射速, 前半段纯粹白等;
    -- 更糟的是按下那一刻经常正好撞在游戏自己的冷却里: AttemptFire 会在 :1794
    -- 提前 return 而不清 u334, 这一发被锁存、推到我们松手之后才打出去。
    local alt = saNeedsAltFire()
    if not saPressing then
        saFirePress(alt == true)
    elseif alt ~= nil and saPressAlt ~= alt then
        saFireRelease()
        saFirePress(alt)
    end
end

function AT.Set(on)
    on = on and true or false
    if AT.On == on then return end
    AT.On = on
    SAU.atOn = on   -- 供静默自动开火判断"AT 是否正按着左键", 避免互相松手
    if on then
        aimPos, pickCool = nil, 0
        if not conn then
            conn = reg(RunService.RenderStepped:Connect(function()
                local ok, err = pcall(atTick)
                if not ok then
                    AT.Set(false)
                    warn("[AT] " .. tostring(err))
                end
            end))
        end
        -- 开镜是靠 mouse2press 合成的; 没有它的执行器上只能不开镜照打,
        -- 提前说一声, 免得以为是"开了没效果"
        if AT.Scope and not hasScopeAPI() then
            pcall(function()
                Library:Notify({
                    Title = "自动扳机",
                    Description = "执行器没有 mouse2press, 自动开镜不可用 (仍会开火)",
                    Time = 6,
                })
            end)
        end
    else
        if conn then
            pcall(function() conn:Disconnect() end)
            conn = nil
        end
        aimPos = nil
        saFireRelease()
        scopeOff()   -- 关掉时右键必须一起松, 否则留下永久开镜
        atCircle.Visible = false
    end
end
end   -- AT.Init
AT.Init()

-- UI 段 (Obsidian 形状 → AIgui 后端)
-- ============================================================
-- 整个 UI 段也收进函数: 这一段光局部变量就有 25 个上下, 留在主 chunk
-- 里会继续撞 200 上限。控件对象由 UI 后端自己持有引用, 出函数不会丢。
-- 注意: AIgui 后端下这里只是「登记」, 真正的窗口和控件要等末尾的
-- Library:Flush() 才建出来。
-- XGS_HIT_SOUND_BEGIN
do
    local Audio = {Loading = false, Voices = {}, Enabled = false, Volume = 1}
    Runtime.HitAudio = Audio
    local path = "killsou.mp3"
    local url = "https://raw.githubusercontent.com/Klua-svgrob/bjuncujygy/main/killsou.mp3"
    function Audio:Status(status, detail)
        Runtime.HitSound = {Status = status, Detail = detail, File = path}
    end
    function Audio:Cancel(thread)
        if thread ~= coroutine.running() and coroutine.status(thread) ~= "dead" then pcall(task.cancel, thread) end
        Runtime.Tasks[thread] = nil
    end
    function Audio:SetVolume(value)
        self.Volume = value
        for sound in pairs(self.Voices) do sound.Volume = value end
    end
    function Audio:DropVoice(sound)
        local voice = self.Voices[sound]
        if not voice then return end
        self.Voices[sound] = nil
        if voice.Timer then self:Cancel(voice.Timer) end
        if voice.Ended then
            voice.Ended:Disconnect()
        end
        if self.Sound == sound then self.Sound = nil end
        pcall(function() sound:Stop(); sound:Destroy() end)
    end
    function Audio:NewVoice()
        local sound = Instance.new("Sound")
        local voice = {}
        self.Voices[sound] = voice
        sound.Name, sound.SoundId, sound.Looped, sound.Volume = "XGSHitSound", self.AssetId, false, self.Volume
        sound.Parent = game:GetService("SoundService")
        voice.Ended = sound.Ended:Connect(function() self:DropVoice(sound) end)
        return sound
    end
    function Audio:Retire(sound)
        local voice = self.Voices[sound]
        if not voice or voice.Timer then return end
        local remaining = math.max(0, 0.25 - (tick() - voice.Started))
        if remaining == 0 then self:DropVoice(sound)
        else voice.Timer = Runtime.Delay(remaining, function() self:DropVoice(sound) end) end
    end
    function Audio:Release()
        if self.Connection then
            self.Connection:Disconnect()
            self.Connection = nil
        end
        for sound in pairs(self.Voices) do self:DropVoice(sound) end
        self.Sound, self.AssetId = nil, nil
    end
    function Audio:Fail(message)
        self:Release()
        if not Runtime.Alive or not self.Enabled then return end
        self.Enabled = false
        if Library.Options.HitSound then Library.Options.HitSound:SetValue(false, true) end
        self:Status("error", tostring(message))
        Library:Notify({Title="击中音效", Description=tostring(message), Time=5})
    end
    function Audio:Resolve()
        Runtime.Game:must("Signal")
        return Runtime.Game:hitSignal()
    end
    function Audio:Asset()
        if type(isfile) ~= "function" then error("执行器缺少 isfile，无法检查工作区文件", 0) end
        local asset = type(getcustomasset) == "function" and getcustomasset or getsynasset
        if type(asset) ~= "function" then error("执行器不支持本地音频资源", 0) end
        if not isfile(path) then
            if type(writefile) ~= "function" then error("执行器缺少 writefile，无法缓存音效", 0) end
            self:Status("downloading", path)
            local bytes = game:HttpGet(url)
            local first, second = type(bytes) == "string" and bytes:byte(1), type(bytes) == "string" and bytes:byte(2)
            local mp3 = type(bytes) == "string" and #bytes > 3
                and (bytes:sub(1, 3) == "ID3" or (first == 255 and second and second >= 224))
            if not mp3 then error("下载结果不是 MP3，请检查网络后重试", 0) end
            writefile(path, bytes)
            if not isfile(path) then error("音效写入失败", 0) end
        end
        local id = asset(path)
        if type(id) ~= "string" or id == "" then error("音效资源注册失败", 0) end
        return id
    end
    function Audio:OnHit(victim, damage, isBullet)
        if not Runtime.Alive or not self.Enabled or not self.AssetId or isBullet == false
            or type(damage) ~= "number" or damage ~= damage or damage <= 0 or damage == math.huge
            or typeof(victim) ~= "Instance" then return end
        local target
        if victim:IsA("Player") then target = victim
        elseif victim:IsA("Model") then target = Players:GetPlayerFromCharacter(victim) end
        if not target or target == LocalPlayer then return end
        local ok, message = pcall(function()
            local previous = self.Sound
            local voice = previous and self.Voices[previous]
            local sound = voice and not voice.Started and previous or self:NewVoice()
            sound.TimePosition = 0
            sound:Play()
            self.Voices[sound].Started = tick()
            self.Sound = sound
            -- Start the new hit immediately; retire each older voice only after
            -- its own 0.25-second minimum, without extending previous timers.
            if previous and previous ~= sound then self:Retire(previous) end
        end)
        if not ok then self:Fail(message) end
    end
    function Audio:SetEnabled(enabled)
        self.Enabled = enabled == true and Runtime.Alive
        if not self.Enabled then self:Release(); self:Status("disabled"); return end
        if self.Connection and self.Connection.Connected then return end
        -- A quick off/on shares the in-flight download instead of writing the same file twice.
        if self.Loading then return end
        self.Loading = true
        self:Status("loading")
        Runtime.Spawn(function()
            local ok, message = pcall(function()
                local signal = self:Resolve()
                local id = self:Asset()
                if not Runtime.Alive or not self.Enabled then return end
                -- Dependencies may have changed while HttpGet yielded.
                signal = self:Resolve()
                self.AssetId = id
                self.Sound = self:NewVoice()
                self.Connection = signal:Connect(function(victim, damage, isBullet) self:OnHit(victim, damage, isBullet) end)
                self:Status("ready")
            end)
            self.Loading = false
            if not ok then self:Fail(message) end
        end)
    end
    function Audio:Destroy()
        self.Enabled = false
        self:Release()
        self:Status("disabled")
    end
end
-- XGS_HIT_SOUND_END



-- XGS_MODEL_APPEARANCE_BEGIN
function Runtime.InstallModelAppearance()
    local A = { Version = "1.0.0", Records = {}, Stored = {}, Targets = {}, Config = {},
        Binding = "XGS_ModelAppearance_" .. TAG, Dead = false, Dirty = true, NextScan = 0, ErrorAt = 0 }
    Runtime.ModelAppearance = A
    local order = { "Gun", "Arms", "Self", "Enemy" }
    local labels = { Gun = "枪械", Arms = "手臂", Self = "自身角色", Enemy = "敌人" }
    local defaults = { Gun = Color3.fromRGB(180, 105, 255), Arms = Color3.fromRGB(90, 195, 255),
        Self = Color3.fromRGB(120, 225, 170), Enemy = Color3.fromRGB(255, 100, 110) }
    local materials = { "保持原材质", "光滑塑料", "霓虹", "力场", "玻璃", "金属", "箔片", "冰", "木材", "大理石" }
    local materialMap = { ["光滑塑料"] = Enum.Material.SmoothPlastic, ["霓虹"] = Enum.Material.Neon,
        ["力场"] = Enum.Material.ForceField, ["玻璃"] = Enum.Material.Glass, ["金属"] = Enum.Material.Metal,
        ["箔片"] = Enum.Material.Foil, ["冰"] = Enum.Material.Ice, ["木材"] = Enum.Material.Wood,
        ["大理石"] = Enum.Material.Marble }
    for _, role in ipairs(order) do
        A.Config[role] = { Enabled = false, Material = "霓虹", Color = defaults[role], ColorEnabled = true,
            Transparency = 0, Reflectance = 0, RemoveTextures = false }
    end
    -- Nil-parented storage keeps original SurfaceAppearance and clothing instances for restoration.
    A.Storage = Instance.new("Folder")
    A.Storage.Name = TAG .. "_AppearanceBackup"
    A.Rules = {}
    function A.Rules.normal(name) return tostring(name):lower():gsub("[%s_%-%.]", "") end
    local armNames = { leftarm = true, leftarm2 = true, rightarm = true, rightarm2 = true,
        leftupperarm = true, leftlowerarm = true, lefthand = true, rightupperarm = true,
        rightlowerarm = true, righthand = true, weaponhandl = true, weaponhandr = true }
    function A.Rules.arm(part, root)
        local node = part
        while node and node ~= root do
            if node.Name == "TeamArms" or armNames[A.Rules.normal(node.Name)] then return true end
            node = node.Parent
        end
        return false
    end
    function A.Rules.excluded(part, root, role)
        local name = A.Rules.normal(part.Name)
        if name == "humanoidrootpart" or name == "rootpart" or name == "root" or name == "camera" then return true end
        local node = part
        while node and node ~= root do
            if node:IsA("Tool") or role ~= "Gun" and (node.Name == "Gun" or node.Name == "WeaponModel") then return true end
            node = node.Parent
        end
        return false
    end
    function A:IsEnemy(other)
        if other == LocalPlayer then return false end
        local mine, theirs = characterTeam(LocalPlayer.Character), characterTeam(other.Character)
        if mine ~= nil and theirs ~= nil then return mine ~= theirs end
        return not LocalPlayer.Neutral and not other.Neutral and LocalPlayer.Team ~= nil and other.Team ~= nil
            and LocalPlayer.Team ~= other.Team
    end
    function A:Warn(message)
        if os.clock() < self.ErrorAt then return end
        self.ErrorAt = os.clock() + 5
        warn("[XGS 模型外观] " .. tostring(message))
    end
    function A:Write(object, record, property, value)
        local state = record.Properties[property]
        local current = object[property]
        if not state then state = { Original = current }; record.Properties[property] = state
        elseif current ~= state.Last then state.Original = current end
        if current ~= value then object[property] = value end
        state.Last = value
    end
    function A:RestoreProperty(object, record, property)
        local state = record.Properties[property]
        if not state then return end
        pcall(function()
            if object.Parent and object[property] == state.Last then object[property] = state.Original end
        end)
        record.Properties[property] = nil
    end
    function A:Store(object, role, root)
        if self.Stored[object] then return end
        local parent = object.Parent
        if not parent then return end
        object.Parent = self.Storage
        self.Stored[object] = { Parent = parent, Role = role, Root = root }
    end
    function A:RestoreStored(role)
        for object, state in pairs(self.Stored) do
            if not role or state.Role == role then
                local ok = pcall(function()
                    if object.Parent == self.Storage then
                        if state.Parent.Parent then object.Parent = state.Parent
                        else object:Destroy() end
                    end
                end)
                if ok then self.Stored[object] = nil end
            end
        end
    end
    function A:RestoreObject(object)
        local record = self.Records[object]
        if not record then return end
        local keys = {}
        for property in pairs(record.Properties) do keys[#keys + 1] = property end
        for _, property in ipairs(keys) do self:RestoreProperty(object, record, property) end
        self.Records[object] = nil
    end
    function A:Clear(role)
        for object, record in pairs(self.Records) do
            if not role or record.Role == role then self:RestoreObject(object) end
        end
        self:RestoreStored(role)
        self.Dirty = true
    end
    function A:Track(object, role, root, kind)
        local record = self.Records[object]
        if record and (record.Role ~= role or record.Root ~= root) then self:RestoreObject(object); record = nil end
        if not record then
            record = { Role = role, Root = root, Kind = kind or "Part", Properties = {} }
            self.Records[object] = record
        end
        return record
    end
    function A:PartRole(part, root, viewmodel)
        if viewmodel then return self.Rules.arm(part, root) and "Arms" or "Gun" end
    	return
    end
    function A:Collect(root, role, viewmodel, wanted, activeRoots)
        if not root or not root.Parent then return end
        local list = root:GetDescendants()
        for _, item in ipairs(list) do
            if item:IsA("BasePart") then
                local targetRole = viewmodel and self:PartRole(item, root, true) or role
                local config = self.Config[targetRole]
                local record = self.Records[item]
                local baseline = record and record.Properties.Transparency and record.Properties.Transparency.Original or item.Transparency
                if config and config.Enabled and not self.Rules.excluded(item, root, targetRole) and baseline < 1 then
                    wanted[item] = true
                    activeRoots[root] = activeRoots[root] or {}
                    activeRoots[root][targetRole] = true
                    self:Track(item, targetRole, root)
                    if config.RemoveTextures then
                        for _, child in ipairs(item:GetDescendants()) do
                            if child:IsA("SurfaceAppearance") then self:Store(child, targetRole, root)
                            elseif child:IsA("Decal") or child:IsA("Texture") then
                                wanted[child] = true; self:Track(child, targetRole, root, "Decal")
                            elseif child:IsA("SpecialMesh") then
                                wanted[child] = true; self:Track(child, targetRole, root, "Mesh")
                            end
                        end
                    end
                end
            elseif (item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic"))
                and (role == "Self" or role == "Enemy") and self.Config[role].Enabled and self.Config[role].RemoveTextures then
                self:Store(item, role, root)
            end
        end
    end
    function A:Scan()
        self.NextScan, self.Dirty = os.clock() + 0.25, false
        local wanted, activeRoots = {}, {}
        local _camera3 = Workspace.CurrentCamera
        if self.Config.Gun.Enabled or self.Config.Arms.Enabled then
            local arms = Runtime.Game:viewmodel()
            if arms then self:Collect(arms, nil, true, wanted, activeRoots) end
        end
        local character = LocalPlayer.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if self.Config.Self.Enabled and humanoid and humanoid.Health > 0 then self:Collect(character, "Self", false, wanted, activeRoots) end
        if self.Config.Enemy.Enabled then
            for _, other in ipairs(Players:GetPlayers()) do
                local model = other.Character
                local hum = model and model:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 and self:IsEnemy(other) then self:Collect(model, "Enemy", false, wanted, activeRoots) end
            end
        end
        for object in pairs(self.Records) do if not wanted[object] then self:RestoreObject(object) end end
        for object, state in pairs(self.Stored) do
            local config = self.Config[state.Role]
            if not state.Parent.Parent or not config.Enabled or not config.RemoveTextures or not activeRoots[state.Root] or not activeRoots[state.Root][state.Role] then
                pcall(function()
                    if object.Parent == self.Storage then
                        if state.Parent.Parent then object.Parent = state.Parent else object:Destroy() end
                    end
                end)
                self.Stored[object] = nil
            end
        end
        self.Targets = activeRoots
    end
    function A:Apply(object, record)
        local config = self.Config[record.Role]
        if record.Kind == "Decal" then self:Write(object, record, "Transparency", 1); return end
        if record.Kind == "Mesh" then self:Write(object, record, "TextureId", ""); return end
        local material = materialMap[config.Material]
        if material then
            self:Write(object, record, "Material", material)
            self:Write(object, record, "MaterialVariant", "")
        else
            self:RestoreProperty(object, record, "Material")
            self:RestoreProperty(object, record, "MaterialVariant")
        end
        if config.ColorEnabled then self:Write(object, record, "Color", config.Color)
        else self:RestoreProperty(object, record, "Color") end
        self:Write(object, record, "Transparency", math.clamp(config.Transparency, 0, 100) / 100)
        self:Write(object, record, "Reflectance", math.clamp(config.Reflectance, 0, 100) / 100)
        if object:IsA("MeshPart") then
            if config.RemoveTextures then self:Write(object, record, "TextureID", "")
            else self:RestoreProperty(object, record, "TextureID") end
        end
    end
    function A:Step()
        if self.Dead then return end
        local any = false
        for _, role in ipairs(order) do if self.Config[role].Enabled then any = true; break end end
        if not any then if next(self.Records) or next(self.Stored) then self:Clear() end; return end
        if self.Dirty or os.clock() >= self.NextScan then self:Scan() end
        for object, record in pairs(self.Records) do
            if not object.Parent or not record.Root.Parent or not self.Config[record.Role].Enabled then self:RestoreObject(object)
            else self:Apply(object, record) end
        end
    end
    function A:Changed(role, textures)
        self.Dirty = true
        if textures then self:Clear(role) end
    end
    function A:Destroy()
        if self.Dead then return end
        self.Dead = true
        RunService:UnbindFromRenderStep(self.Binding)
        self:Clear()
        self.Storage:Destroy()
    end
    function A:Start()
        if self.Started or self.Dead then return end
        self.Started = true
        RunService:BindToRenderStep(self.Binding, Enum.RenderPriority.Last.Value + 6, function()
            if not Runtime.Alive or self.Dead then return end
            local ok, message = pcall(self.Step, self)
            if not ok then self:Warn(message) end
        end)
    end
    function A:BuildUI(tab)
        for index, role in ipairs(order) do
            local config = self.Config[role]
            local section = index % 2 == 1 and tab:AddLeftGroupbox(labels[role] .. "外观") or tab:AddRightGroupbox(labels[role] .. "外观")
            local prefix = "Appearance" .. role
            section:AddToggle(prefix .. "Enabled", { Text = "启用" .. labels[role] .. "外观", Default = false, Callback = function(value)
                config.Enabled = value == true
                if not value then self:Clear(role) else self:Changed(role) end
            end })
            section:AddDropdown(prefix .. "Material", { Text = "材质", Values = materials, Default = 3,
                Callback = function(value) config.Material = value; self:Changed(role) end })
            section:AddToggle(prefix .. "ColorEnabled", { Text = "覆盖颜色", Default = true, FeatureList = false,
                Callback = function(value) config.ColorEnabled = value; self:Changed(role) end })
            section:AddColorPicker(prefix .. "Color", { Text = "颜色", Default = defaults[role],
                Callback = function(value) config.Color = value; self:Changed(role) end })
            section:AddSlider(prefix .. "Transparency", { Text = "透明度（0 不透明 / 100 隐藏）",
                Min = 0, Max = 100, Default = 0, Rounding = 0, Suffix = "%",
                Callback = function(value) config.Transparency = value; self:Changed(role) end })
            section:AddSlider(prefix .. "Reflectance", { Text = "反光度", Min = 0, Max = 100, Default = 0, Rounding = 0, Suffix = "%",
                Callback = function(value) config.Reflectance = value; self:Changed(role) end })
            section:AddToggle(prefix .. "RemoveTextures", { Text = "隐藏原贴图与表面外观", Default = false, FeatureList = false,
                Callback = function(value) config.RemoveTextures = value == true; self:Changed(role, true) end })
            section:AddButton("恢复" .. labels[role] .. "外观", function() Library.Options[prefix .. "Enabled"]:SetValue(false) end)
        end
        local help = tab:AddLeftGroupbox("说明")
        help:AddLabel("材质、颜色、透明度、反光度分组独立设置；只在本地显示。")
        help:AddLabel("枪械 / 手臂控制第一人称模型；自身角色 / 敌人控制人物外观。")
        help:AddLabel("关闭或卸载恢复原值；换枪、重生和换队后自动更新。")
        help:AddLabel("材质被皮肤遮盖时，可开启“隐藏原贴图与表面外观”。")
        help:AddButton("恢复全部外观", function()
            for _, role in ipairs(order) do Library.Options["Appearance" .. role .. "Enabled"]:SetValue(false) end
        end)
        Library:OnUnload(function() self:Destroy() end)
    end
    return A
end
Runtime.InstallModelAppearance()
-- XGS_MODEL_APPEARANCE_END


-- XGS_FRAMEWORK_INTEGRATION_BEGIN
do
(function()
return function(C)
    local gameAdapter, library = C.Runtime.Game, C.Library
    gameAdapter.Unsupported = {}
    gameAdapter.Removed = {}
    for _, flag in ipairs({"BulletPen", "KnifeRange", "SilentL2", "FastDefuse", "FastPlant", "PickCT", "SkipReq",
        "InfGrenades", "StepSilent", "EnemyReport", "ETROn", "ETRGuard", "PatShow", "NoFire", "ThrowCircle", "AntiKick", "Dodge"}) do
        gameAdapter.Removed[flag] = true
        gameAdapter.Unsupported[flag] = "该功能已按要求删除"
    end
    gameAdapter.RecoilStrength = 0.85
    C.reg(C.UserInputService.WindowFocusReleased:Connect(function() gameAdapter.Unfocused = true end))
    C.reg(C.UserInputService.WindowFocused:Connect(function() gameAdapter.Unfocused = false end))
    function gameAdapter:buildUI(tab)
        local box = tab:AddLeftGroupbox("新版适配 · " .. self.Version)
        box:AddLabel("Client / Shared 框架 · 112757576021097")
        box:AddLabel("已恢复选定功能；其余 17 个旧暂停入口已删除")
        box:AddLabel("射击与移动改动需在 Potassium 中实测")
        box:AddButton("查看模块状态", function()
            local ready, waiting = 0, {}
            for name, state in pairs(self:diagnostics().modules) do
                if state == "ready" then ready += 1 else waiting[#waiting + 1] = name .. ": " .. state end
            end
            table.sort(waiting)
            library:Notify({Title = "适配状态", Description = string.format("%d 个模块就绪\n%s\n%s", ready,
                self.HookStatus, table.concat(waiting, "\n")), Time = 10})
        end)
        box:AddButton("重新读取失败模块", function()
            self:retry()
            library:Notify({Title = "模块", Description = "已重试失败项；仍在读取的模块不会重复 require", Time = 4})
        end)
        box:AddButton("复制诊断信息", function()
            local value = game:GetService("HttpService"):JSONEncode(self:diagnostics())
            if type(setclipboard) == "function" then setclipboard(value)
            else print("[XGS 适配诊断] " .. value) end
            library:Notify({Title = "诊断", Description = type(setclipboard) == "function" and "已复制" or "已输出至控制台", Time = 4})
        end)
    end
    library:OnUnload(function()
        C.SA_TR.Set(false)
        gameAdapter:destroy()
    end)
end
end)()({Runtime=Runtime, Library=Library, UserInputService=UserInputService, reg=reg, SA_TR=SA_TR, PL=PL})
end
-- XGS_FRAMEWORK_INTEGRATION_END

-- XGS_RESTORED_BEGIN
do
(function()
-- Current-snapshot extensions. Every high-frequency feature defaults off.
return function(C)
    local A, R, PL, L = C.Runtime.Game, C.Runtime, C.PL, C.Library
    local Players, WS, RS, Input = C.Players, C.Workspace, C.RunService, C.UserInputService
    local destroyInstance = game.Destroy -- 与世界页墙壁删除一致: 用原生 Destroy 删墙
    local F: {[string]: any} = {Settings = {MultiShot = false, MultiShotOther = false, MultiShotAuto = false, MultiKill = false, MultiKillSingle = false,
        MultiKillWall = false, BulletTP = false, DefaultKnife = false, FullAuto = false}, Count = 3, KillN = 3, Range = 250,
        Knife = "Karambit", SniperRate = 8, PenWalls = 4, PenPending = {}, Sent = 0, WindowAt = 0, WindowCount = 0, Dead = false}
    R.Restored = F
    -- 兜底: 脚本卸载时无论是否还有未还原的删墙, 一律克隆还原。
    PL.addCleanup(function() pcall(F.restorePathParts, F) end)
    function F:fullAuto(on)
        on = on == true
        if self.Settings.FullAuto == on then return end
        assert(not self.Dead, "脚本已卸载")
        if not on then
            assert(A:restore("full_auto"), "全枪自动状态尚未恢复")
            self.Settings.FullAuto = false
            return
        end
        assert(A:restore("full_auto"), "旧全枪自动状态尚未恢复")
        local weapons = A:must("Weapons")
        assert(type(weapons.all) == "function", "Weapons.all 不匹配")
        local count = 0
        local ok, message = pcall(function()
            for _, definition in pairs(weapons.all()) do
                if definition.Kind == "Gun" then
                    assert(type(definition.Modes) == "table" and definition.Modes[1], "枪械模式缺失：" .. tostring(definition.Name))
                    A:change("full_auto", definition, "Auto", true)
                    for _, mode in ipairs(definition.Modes) do
                        A:change("full_auto", mode, "Auto", true)
                        if definition.WeaponType == "SNIPER_RIFLE" then
                            assert(type(mode.CycleTime) == "number" and mode.CycleTime > 0, "狙击枪射击间隔不匹配")
                            A:change("full_auto", mode, "CycleTime", 1 / self.SniperRate)
                        end
                    end
                    if definition.WeaponType == "SNIPER_RIFLE" and definition.Zoom then
                        A:change("full_auto", definition.Zoom, "UnzoomAfterShot", false)
                    end
                    -- These branches run before the Auto check in update_trigger.
                    -- Temporarily use the regular trigger path for burst/R8 too.
                    if definition.AltMode == "Burst" or definition.AltMode == "Revolver" then
                        A:change("full_auto", definition, "AltMode", nil)
                    end
                    count += 1
                end
            end
            assert(count > 0, "未找到新版枪械定义")
            local viewmodel, gun = A:must("Viewmodel"), A:must("Gun")
            local originalPlay, owner = viewmodel.play_any, self
            assert(type(originalPlay) == "function" and type(gun.get_weapon) == "function", "狙击枪动画接口不匹配")
            A:change("full_auto", viewmodel, "play_any", function(model, names, ...)
                local current = gun.get_weapon()
                if owner.Settings.FullAuto and current and current.WeaponType == "SNIPER_RIFLE"
                    and model.assets == current.Assets and model.model and model.model.Parent == WS.CurrentCamera
                    and type(names) == "table" and (names[1] == "fire" or names[1] == "aimfire") then
                    -- Bolt cycling is baked into the native fire/aimfire clip.
                    -- Muzzle effects, recoil, sounds and ammo are handled by fire.
                    return nil
                end
                return originalPlay(model, names, ...)
            end)
        end)
        if not ok then A:restore("full_auto"); error(message, 0) end
        self.Settings.FullAuto, self.AutoCount = true, count
    end
    local function finite(n) return type(n) == "number" and n == n and math.abs(n) < math.huge end
    local function vector(v)
        return typeof(v) == "Vector3" and finite(v.X) and finite(v.Y) and finite(v.Z)
    end
    local function defaults(name)
        return type(name) == "string" and (name:lower() == "ctknife" or name:lower() == "tknife")
    end
    function F:needsShot()
        return not self.Dead and (self.Settings.MultiShot or self.Settings.MultiKill or self.Settings.BulletTP)
    end
    function F:budget()
        local now = os.clock()
        if now - self.WindowAt >= 1 then self.WindowAt, self.WindowCount = now, 0 end
        if self.WindowCount >= 32 then self.Status = "补包达到每秒 32 次预算"; return false end
        self.WindowCount += 1
        return true
    end
    -- 弹丸总数: 手动=Count 滑杆; 自动=按射程内敌人数量(2~5), 让每发各打一个目标。
    function F:shotCount(origin)
        local manual = math.clamp(self.Count, 2, 5)
        if not self.Settings.MultiShotAuto then return manual end
        local n = 0
        for _, enemy in ipairs(PL.enemies(true)) do
            local part = enemy.char:FindFirstChild("Head") or enemy.root
            if part and vector(part.Position) and (part.Position - origin).Magnitude <= self.Range then
                n += 1
            end
        end
        return math.clamp(n, 2, 5)
    end
    function F:targets(origin)
        local result = {}
        if not (self.Settings.MultiKill or self.Settings.MultiShotOther) then return result end
        for _, enemy in ipairs(PL.enemies(true)) do
            local part = enemy.char:FindFirstChild("Head") or enemy.char:FindFirstChild("UpperTorso") or enemy.root
            if part and vector(part.Position) then
                local distance = (part.Position - origin).Magnitude
                if distance > 0.01 and distance <= self.Range then
                    result[#result + 1] = {Character = enemy.char, Part = part, Position = part.Position, Distance = distance}
                end
            end
        end
        table.sort(result, function(a, b) return a.Distance < b.Distance end)
        local cap = math.clamp(self.KillN, 2, 6)
        if self.Settings.MultiShotOther then cap = math.max(cap, self:shotCount(origin)) end
        while #result > cap do table.remove(result) end
        return result
    end
    function F:targetTrace(context, target)
        if not target.Part.Parent then return nil end
        local position, origin = target.Part.Position, context.Origin
        local delta = position - origin
        if delta.Magnitude < 0.01 then return nil end
        local direction = delta.Unit
        if self.Settings.MultiKillWall then origin = position - direction * 2 end
        local hits = context.Ballistics.trace(origin, direction, context.Weapon, context.Ignore)
        for _, hit in ipairs(hits) do
            if not hit.Exit and hit.Humanoid and hit.Humanoid.Parent == target.Character then
                return {Origin = origin, Direction = direction, Hits = hits, Character = target.Character}
            end
        end
        return nil
    end
    -- 取静默锁定的目标角色: 用静默瞄准点反查最近的敌人部件。
    function F:silentTargetChar()
        local point = C.silentTarget()
        if not vector(point) then return nil end
        local best, bestD = nil, 4
        for _, enemy in ipairs(PL.enemies(true)) do
            local part = enemy.char:FindFirstChild("Head") or enemy.char:FindFirstChild("UpperTorso") or enemy.root
            if part and part.Parent then
                local d = (part.Position - point).Magnitude
                if d < bestD then
                    best, bestD = {Character = enemy.char, Part = part, Position = part.Position}, d
                end
            end
        end
        return best
    end
    -- 强制穿墙追踪: 起点(包内)留枪口, 方向朝目标。先按原生弹道试, 打不动就
    -- 逐层把"追踪起点"挪到挡路墙之后, 无视材质/穿透预算, 直到原生弹道命中目标
    -- 或达到墙层上限。命中链交给原生 build_claims 构造, 保留全程飞行距离。
    -- 子弹穿透 = 删除子弹路径上的建造 (参考世界页"墙壁删除" WD 的做法):
    -- 从枪口朝静默目标逐段射线, 把挡路的 Map 部件克隆成模板后用 game.Destroy 删掉,
    -- 原生子弹射线即可穿过直达目标; 射完立即把模板克隆回原父级还原。
    -- 只删 Workspace.Map 下的建造, 不碰任何玩家部件。滑条 0=无限 (内部 128 段安全上限)。
    function F:deletePathCollision(origin)
        local target = self:silentTargetChar()
        if not target then return nil end
        local map = WS:FindFirstChild("Map")
        if not map then return nil end
        local position = target.Position
        local delta = position - origin
        if delta.Magnitude < 0.1 then return nil end
        local direction = delta.Unit
        local maxParts = (self.PenWalls == 0) and 128 or math.clamp(self.PenWalls or 4, 1, 5)
        local exclude = {Players.LocalPlayer.Character, WS.CurrentCamera}
        local deleted, cursor, count = self.PenPending, origin, 0
        while count < maxParts do
            local remaining = position - cursor
            if remaining.Magnitude < 0.1 then break end
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = exclude
            local ok, result = pcall(function() return WS:Raycast(cursor, remaining, params) end)
            if not ok or not result then break end
            local inst = result.Instance
            if inst and inst:IsDescendantOf(target.Character) then break end
            if inst and inst:IsA("BasePart") and inst.Parent and inst:IsDescendantOf(map) then
                local ownedByPlayer = false
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr.Character and inst:IsDescendantOf(plr.Character) then ownedByPlayer = true; break end
                end
                if not ownedByPlayer then
                    local parent = inst.Parent
                    local okc, template = pcall(function() return inst:Clone() end)
                    if okc and template then
                        deleted[#deleted + 1] = {parent = parent, template = template}
                        pcall(destroyInstance, inst)
                        count += 1
                    end
                end
            end
            cursor = result.Position + direction * 0.15
        end
        return deleted
    end
    function F:restorePathParts()
        local pending = self.PenPending
        for i = #pending, 1, -1 do
            local rec = pending[i]
            if rec.parent and rec.parent.Parent and rec.template then
                pcall(function() rec.template:Clone().Parent = rec.parent end)
            end
            pending[i] = nil
        end
    end
    function F:extraAmmo(context, pellet)
        local gun, weapon = context.Gun, context.Weapon
        assert(gun and gun.get_ammo == context.AmmoGet and gun.set_ammo == context.AmmoSet
            and gun.get_weapon == context.WeaponGet, "弹药接口已改变，停止追加射击")
        if context.WeaponGet() ~= weapon then self.Status = "已切换武器，停止追加射击"; return nil end
        -- Recharge timestamps are managed inside native fire, not set_ammo.
        if weapon.RechargeTime then self.Status = "充能武器保留原生开火"; return nil end
        local count = math.max(weapon.NumBullets or 1, 1)
        assert(pellet >= 1 and pellet <= count and pellet % 1 == 0, "额外弹丸编号不匹配")
        if pellet > 1 then assert(context.ExtraPelletNext == pellet, "额外弹丸序列不完整") end
        local infinite = weapon.InfiniteAmmo or context.Match.get("InfiniteAmmo")
        local ammo, reserve = context.AmmoGet()
        assert(finite(ammo) and finite(reserve), "无法读取原生弹药数量")
        if pellet == 1 and not infinite and ammo < 1 then
            self.Status = "弹匣已空，停止追加射击"
            return nil
        end
        return {Ammo = ammo, Reserve = reserve, Debit = pellet == 1 and not infinite, Count = count}
    end
    function F:emit(context, shot)
        local pellet = shot.Pellet or 1
        local claims = context.Claims(shot.Hits)
        local plan = self:extraAmmo(context, pellet)
        if not plan or not self:budget() then return false end
        local id = context.Prediction.next_shot_id()
        context.Network.Fire("gun_fire", context.Weapon.Name, context.Mode, shot.Origin, shot.Direction, id, claims, pellet)
        self.Sent += 1
        -- This is local prediction after dispatch, not a server acknowledgement.
        -- Never repeat a dispatched shot when a subsequent UI/prediction step fails.
        if plan.Debit then
            assert(context.WeaponGet() == context.Weapon, "追加已发送但武器改变，停止弹药预测")
            local ammo, reserve = context.AmmoGet()
            assert(ammo == plan.Ammo and reserve == plan.Reserve, "追加已发送但弹药已被更新，停止重复扣弹")
            context.AmmoSet(context.Weapon.Name, math.max(0, ammo - 1), reserve)
            local updated, remaining = context.AmmoGet()
            assert(updated == math.max(0, ammo - 1) and remaining == reserve, "追加弹药预测回读失败")
        end
        context.ExtraPelletNext = pellet < plan.Count and pellet + 1 or nil
        context.Signal.Fire("gun_fired", shot.Origin, shot.Direction, context.Weapon.Name, pellet)
        context.Prediction.handle_local_shot(id, shot.Hits, shot.Direction, context.Weapon)
        return true
    end
    function F:afterFire(context)
        if #context.Pellets == 0 or self.Dead or not R.Alive then return end
        if self.Settings.MultiShot then
            local total = self:shotCount(context.Origin)
            local extra = total - 1
            if self.Settings.MultiShotOther then
                -- 多发换目标: 主弹打静默锁定目标, 额外子弹各挑一个"别人"。
                -- 排除已被原射命中的角色, 逐个取其他目标做弹道追踪后补发;
                -- 没有更多别人可打时回退复制原方向, 保证多发数量不变。
                local seen = {}
                for _, pellet in ipairs(context.Pellets) do
                    for _, hit in ipairs(pellet.Hits) do if hit.Humanoid then seen[hit.Humanoid.Parent] = true end end
                end
                local candidates = {}
                for _, target in ipairs(context.Targets) do
                    if not seen[target.Character] then candidates[#candidates + 1] = target end
                end
                local ci = 1
                for _ = 1, extra do
                    local shot
                    while ci <= #candidates do
                        local target = candidates[ci]; ci += 1
                        shot = self:targetTrace(context, target)
                        if shot then seen[target.Character] = true; break end
                    end
                    if shot then
                        if not self:emit(context, shot) then return end
                    else
                        local pellet = context.Pellets[1]
                        if pellet then
                            if not self:emit(context, {Origin = context.Origin, Direction = pellet.Direction, Hits = pellet.Hits, Pellet = 1}) then return end
                        end
                    end
                end
            else
                for _ = 2, total do
                    for index, pellet in ipairs(context.Pellets) do
                        if not self:emit(context, {Origin = context.Origin, Direction = pellet.Direction, Hits = pellet.Hits, Pellet = index}) then return end
                    end
                end
            end
        end
        if self.Settings.MultiKill and not self.Settings.MultiKillSingle then
            local seen = {}
            for _, pellet in ipairs(context.Pellets) do
                for _, hit in ipairs(pellet.Hits) do if hit.Humanoid then seen[hit.Humanoid.Parent] = true end end
            end
            for _, target in ipairs(context.Targets) do
                if not seen[target.Character] then
                    local shot = self:targetTrace(context, target)
                    if shot then if not self:emit(context, shot) then return end; seen[target.Character] = true end
                end
            end
        end
    end
    function F:releaseNative()
        local hook = self.NativeHook
        if not hook then return true end
        hook.Enabled = false
        local ok = pcall(function()
            for _, reference in ipairs(hook.References) do
                if A:values(reference.Function)[reference.Index] == hook.Wrapper then
                    debug.setupvalue(reference.Function, reference.Index, hook.Fire)
                    assert(A:values(reference.Function)[reference.Index] == hook.Fire, "原生 fire 引用恢复失败")
                end
            end
            if A:values(hook.Fire)[22] == hook.ClaimsWrapper then
                debug.setupvalue(hook.Fire, 22, hook.Claims)
                assert(A:values(hook.Fire)[22] == hook.Claims, "命中构造器恢复失败")
            end
        end)
        A.NativeContext = nil
        if ok then self.NativeHook = nil else A:issue("NativeFire", "原生射击引用尚未恢复") end
        return ok
    end
    function F:installNative()
        if self.NativeHook then return end
        local gun = A:must("Gun")
        local match = A:must("Match")
        assert(type(gun.get_ammo) == "function" and type(gun.set_ammo) == "function"
            and type(gun.get_weapon) == "function" and type(match.get) == "function", "新版弹药接口不匹配")
        local fire = assert(A.ShotHook and A.ShotHook.Fire, "方向层尚未接入")
        local captured = A:values(fire)
        assert(type(captured[22]) == "function", "新版 build_claims 布局不匹配")
        local hook = {Fire = fire, Claims = captured[22], Enabled = true, References = {}}
        local queue, seen, cursor = {}, {}, 1
        local function enqueue(fn, depth)
            if type(fn) == "function" and not seen[fn] then seen[fn] = true; queue[#queue + 1] = {fn, depth} end
        end
        for _, fn in pairs(gun) do enqueue(fn, 0) end
        while cursor <= #queue and cursor <= 600 do
            local fn, depth = queue[cursor][1], queue[cursor][2]
            cursor += 1
            local ok, values = pcall(A.values, A, fn)
            if ok then
                for index, value in pairs(values) do
                    if value == fire then hook.References[#hook.References + 1] = {Function = fn, Index = index}
                    elseif depth < 5 then enqueue(value, depth + 1) end
                end
            end
        end
        assert(cursor > #queue and #hook.References > 0 and #hook.References <= 12, "原生 fire 引用不匹配，未修改任何引用")
        local function augmentedClaims(hits)
            local context = A.NativeContext
            if not hook.Enabled or self.Dead or not context then return hook.Claims(hits) end
            local direction = context.Direction or context.Frame.LookVector
            context.Pellets[#context.Pellets + 1] = {Direction = direction, Hits = hits}
            if not self.Settings.MultiKill or not self.Settings.MultiKillSingle or context.Merged then return hook.Claims(hits) end
            context.Merged = true
            local merged, seenCharacters = table.clone(hits), {}
            for _, hit in ipairs(hits) do if hit.Humanoid then seenCharacters[hit.Humanoid.Parent] = true end end
            for _, target in ipairs(context.Targets) do
                if not seenCharacters[target.Character] then
                    local shot = self:targetTrace(context, target)
                    if shot then
                        for _, hit in ipairs(shot.Hits) do
                            if hit.Humanoid and hit.Humanoid.Parent == target.Character and not hit.Exit then
                                merged[#merged + 1] = hit; seenCharacters[target.Character] = true; break
                            end
                        end
                    end
                end
            end
            -- Native constructor keeps its four-character cap and native view time.
            return hook.Claims(merged)
        end
        hook.ClaimsWrapper = function(hits)
            local ok, value = pcall(augmentedClaims, hits)
            if ok then return value end
            self.Settings.MultiKill = false
            R.UISet("MultiKill", false)
            A:issue("MergedClaims", value)
            return hook.Claims(hits)
        end
        hook.Wrapper = function(frame, shotTime, mode)
            if not hook.Enabled or self.Dead or not R.Alive or not self:needsShot() or A.NativeContext then return fire(frame, shotTime, mode) end
            local character = Players.LocalPlayer.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if not humanoid or humanoid.Health <= 0 then return fire(frame, shotTime, mode) end
            local ui = getgenv().__XGSZenthUI
            if A.Unfocused or ui and ui.Visible or Input:GetFocusedTextBox() then return fire(frame, shotTime, mode) end
            local values = A:values(fire)
            local weapon = values[1]
            if type(weapon) ~= "table" or weapon.Kind ~= "Gun" then return fire(frame, shotTime, mode) end
            local rangeOrigin = frame.Position
            -- 子弹穿透: 开火前删除枪口到静默目标路径上的建造并登记到 PenPending;
            -- 开火段无论成败, 末尾都强制还原 (出错/卸载另有兜底)。起点仍留枪口, 不传送。
            if self.Settings.BulletTP then
                pcall(self.deletePathCollision, self, frame.Position)
            end
            local context = {Frame = frame, Origin = frame.Position, Weapon = weapon, Mode = mode, Claims = hook.Claims,
                Ballistics = values[19], Network = values[21], Prediction = values[12], Signal = values[23],
                Gun = gun, Match = match, AmmoGet = gun.get_ammo, AmmoSet = gun.set_ammo, WeaponGet = gun.get_weapon,
                Pellets = {}, Targets = self:targets(rangeOrigin)}
            local okAll, ret = pcall(function()
                context.Ignore = context.Prediction.get_ignore({character, WS.CurrentCamera})
                A.NativeContext = context
                local result = table.pack(pcall(fire, frame, shotTime, mode))
                A.NativeContext = nil
                if not result[1] then error(result[2], 0) end
                local ok, message = pcall(self.afterFire, self, context)
                if not ok then
                    self.Settings.MultiShot, self.Settings.MultiKill = false, false
                    for _, name in ipairs({"MultiShot", "MultiKill"}) do R.UISet(name, false) end
                    A:issue("Supplement", message)
                end
                return table.pack(table.unpack(result, 2, result.n))
            end)
            -- 兜底还原: 开火段任何异常都不会把删掉的墙漏掉。
            pcall(self.restorePathParts, self)
            if not okAll then error(ret, 0) end
            return table.unpack(ret, 1, ret.n)
        end
        self.NativeHook = hook
        local ok, message = pcall(function()
            debug.setupvalue(fire, 22, hook.ClaimsWrapper)
            assert(A:values(fire)[22] == hook.ClaimsWrapper, "命中构造器写入失败")
            for _, reference in ipairs(hook.References) do
                debug.setupvalue(reference.Function, reference.Index, hook.Wrapper)
                assert(A:values(reference.Function)[reference.Index] == hook.Wrapper, "原生 fire 引用写入失败")
            end
        end)
        if not ok then self:releaseNative(); error(message, 0) end
    end
    function F:set(name, value)
        local old = self.Settings[name]
        self.Settings[name] = value == true
        C.SA_SET.BulletTP = self.Settings.BulletTP
        if name == "BulletTP" and not self.Settings.BulletTP then pcall(self.restorePathParts, self) end
        if self:needsShot() then
            local ok, message = pcall(function() C.SAU.saInstall(); self:installNative() end)
            if not ok then self.Settings[name] = old; C.SA_SET.BulletTP = self.Settings.BulletTP; error(message, 0) end
        else self:releaseNative(); C.SAU.release() end
    end
    function F:knifeApply()
        local melee = A:must("Melee")
        local current = melee.get_weapon()
        if current and self.KnifeOriginals then current = self.KnifeOriginals[current] or current end
        if current then melee.set_weapon(current) end
    end
    function F:visualName()
        local weapon = A:weapon()
        return weapon and weapon.Kind == "Melee" and defaults(weapon.Name) and self.VisualWeapon or nil
    end
    function F:knife(on)
        local melee, weapons = A:must("Melee"), A:must("Weapons")
        if not on then
            self.Settings.DefaultKnife = false
            assert(A:restore("knife"), "默认刀接口尚未恢复")
            local current = melee.get_weapon()
            local original = self.KnifeOriginals and self.KnifeOriginals[current]
            if original then melee.set_weapon(original) end
            self.VisualWeapon = nil
            return
        end
        local target = weapons.get(self.Knife)
        assert(target and target.Kind == "Melee" and target.Assets and target.Assets:FindFirstChild("Viewmodel"), "目标刀具模型未就绪")
        if self.Settings.DefaultKnife then self:knife(false) end
        self.KnifeOriginals = setmetatable({}, {__mode = "k"})
        local originalSet = melee.set_weapon
        self.Settings.DefaultKnife = true
        A:change("knife", melee, "set_weapon", function(definition)
            local base = self.KnifeOriginals[definition] or definition
            if self.Settings.DefaultKnife and base and defaults(base.Name) then
                local chosen = weapons.get(self.Knife)
                assert(chosen and chosen.Kind == "Melee", "所选刀具已不可用")
                local copy = table.clone(base)
                copy.Assets = chosen.Assets
                copy.Animations = chosen.Animations
                copy.ThirdPersonAnimations = chosen.ThirdPersonAnimations
                self.KnifeOriginals[copy] = base
                self.VisualWeapon = chosen.Name
                return originalSet(copy)
            end
            self.VisualWeapon = nil
            return originalSet(base)
        end)
        local ok, message = pcall(self.knifeApply, self)
        if not ok then self:knife(false); error(message, 0) end
    end
    function F:buildUI(tabs)
        local automatic = tabs.Weapon:AddLeftGroupbox("全枪自动")
        automatic:AddToggle("FullAuto", {Text="全枪自动（含 SSG08 / AWP）",Default=false,Callback=function(v) self:fullAuto(v) end})
        automatic:AddSlider("FullAutoSniperRate", {Text="狙击连发速度（发/秒）",Min=2,Max=15,Default=8,Rounding=0,Callback=function(v)
            self.SniperRate = math.clamp(v, 2, 15)
            if self.Settings.FullAuto then self:fullAuto(false); self:fullAuto(true) end
        end})
        automatic:AddLabel("狙击跳过拉栓等待及动画，射后保持开镜")
        automatic:AddLabel("其余枪械保留原生射速；服务端射速校验待实测")
        local left, right = tabs.Weapon:AddLeftGroupbox("多重射击 / 补包"), tabs.Weapon:AddRightGroupbox("补包参数")
        for _, spec in ipairs({{"MultiShot", "多重射击（一枪多发）"}, {"MultiShotOther", "多发换目标（额外子弹打别人）"}}) do
            local flag = spec[1]
            left:AddToggle(flag, {Text = spec[2], Default = false, Callback = function(v) self:set(flag, v) end})
        end
        left:AddToggle("MultiShotAuto", {Text="自动弹丸数量 (按目标数)", Default=false,
            Tooltip="开启后弹丸数自动等于射程内敌人数量(2~5)，忽略下方手动数量滑条；配合多发换目标可一人一发。",
            Callback=function(v) self:set("MultiShotAuto", v) end})
        right:AddSlider("MultiCount", {Text="每次发射数量 (手动)",Min=2,Max=5,Default=3,Rounding=0,Callback=function(v) self.Count=v end})
        left:AddLabel("额外开火同步扣弹；余弹不足停止追加；最多 32 次/秒")
        left:AddLabel("客户端预测扣弹；服务端拒绝或其他校正仍需实测")
        left:AddLabel("多发换目标需同时开多重射击+静默: 主弹打锁定目标, 额外弹各打一个别人")
        local teleport = tabs.Rage:AddLeftGroupbox("子弹穿透")
        teleport:AddToggle("SilentTP", {Text="子弹穿透（强制穿墙·跟随静默目标）",Default=false,Callback=function(v) self:set("BulletTP",v) end})
        teleport:AddSlider("PenWalls", {Text="删除墙体部件数 (0=无限)",Min=0,Max=5,Default=4,Rounding=0,Callback=function(v) self.PenWalls=math.clamp(v,0,5) end})
        teleport:AddLabel("开火前删除路径建造(同世界页删墙), 子弹穿过; 射完/出错/关闭/卸载都会克隆还原")
        teleport:AddLabel("只删 Map 建造不碰玩家; 服务端是否接受穿墙命中需实测")
    end
    function F:destroy()
        if self.Dead then return end
        pcall(self.restorePathParts, self)
        pcall(self.knife, self, false)
        pcall(self.fullAuto, self, false)
        for name in pairs(self.Settings) do self.Settings[name] = false end
        self:releaseNative()
        self.Dead = true
    end
    local elapsed = 0
    C.reg(RS.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 0.5 then return end
        elapsed = 0
        if F.Settings.FullAuto then
            for _, entry in ipairs(A.Changes.full_auto or {}) do
                if entry.Object[entry.Key] ~= entry.Applied then
                    local ok, message = pcall(F.fullAuto, F, false)
                    R.UISet("FullAuto", false)
                    A:issue("FullAuto", ok and "枪械定义已被其他代码修改，已停用全枪自动" or message)
                    break
                end
            end
        end
        if F.NativeHook then
            local hook, owned = F.NativeHook, true
            local ok = pcall(function()
                for _, reference in ipairs(hook.References) do
                    if A:values(reference.Function)[reference.Index] ~= hook.Wrapper then owned = false end
                end
                if A:values(hook.Fire)[22] ~= hook.ClaimsWrapper then owned = false end
            end)
            if not ok or not owned then
                F.Settings.MultiShot, F.Settings.MultiKill, F.Settings.BulletTP = false, false, false
                C.SA_SET.BulletTP = false
                pcall(F.restorePathParts, F)
                F:releaseNative()
                for _, name in ipairs({"MultiShot", "MultiKill", "SilentTP"}) do R.UISet(name, false) end
                A:issue("NativeFire", "原生回调所有权改变，已停止补包与子弹穿透")
            end
        end
    end))
    L:OnUnload(function() F:destroy() end)
    A.ReleaseExtraShot = function() return F:releaseNative() end
    return F
end
end)()({Runtime=Runtime, Library=Library, PL=PL, SAU=SAU, SA_SET=SA_SET, Players=Players, Workspace=Workspace, RunService=RunService, UserInputService=UserInputService, reg=reg, silentTarget=function() return SilentOn and SAU.saFresh() or nil end})
end
-- XGS_RESTORED_END

function Library.InitUI()
local Window = Library:CreateWindow({
    Title = "拆除部门", Footer = "cheat", Icon = 95816097006870, NotifySide = "Right",
})

-- 页签按调用顺序排列在现代化 UI 侧边栏。
-- 枪械页紧跟静默页，集中放置武器参数。
local T = {
    Aimbot    = Window:AddTab("自瞄", "crosshair"),
    Rage      = Window:AddTab("静默", "skull"),
    Weapon    = Window:AddTab("枪械", "gun"),
    Visuals   = Window:AddTab("视觉", "eye"),
    Function  = Window:AddTab("功能", "user"),
    Motion    = Window:AddTab("移动", "move"),
    World     = Window:AddTab("世界", "globe"),
    AntiAim   = Window:AddTab("反瞄", "antiaim"),
    Settings  = Window:AddTab("设置", "settings"),
}
Runtime.Game:buildUI(T.Settings)
Runtime.Restored:buildUI(T)

-- ===== 自瞄页: 普通自瞄 (对应外部 Aimbot 页) =====
local cL = T.Aimbot:AddLeftGroupbox("自瞄")
local cR = T.Aimbot:AddRightGroupbox("自瞄参数")
cL:AddToggle("Aimbot", {Text="自瞄 (右键按住)", Default=false, Callback=function(v) AIM.Enabled=v end})
cL:AddToggle("ShowFOV", {Text="显示 FOV 圈", Default=true, Callback=function(v) AIM.ShowFOV=v end})
cL:AddToggle("TeamCheck", {Text="队伍检测", Default=true, Callback=function(v) AIM.TeamCheck=v end})
cL:AddToggle("Penetrate", {Text="目标穿透 (Auto Wall)", Default=true,
    Tooltip="与静默自瞄同一套穿墙判定：按当前枪械/材质/射程/部位/护甲模拟，预计伤害达到静默页「Auto Wall 最低伤害」才锁定墙后目标。",
    Callback=function(v) AIM.Penetrate=v end})
cR:AddSlider("FOV", {Text="FOV 半径", Min=30, Max=400, Default=150, Rounding=0, Callback=function(v) AIM.FOV=v end})
cR:AddDropdown("AimPart", {Text="命中部位", Values={"头","胸","腹","骨盆","左手","右手","左脚","右脚"}, Default=1, Callback=function(v) AIM.Part=v end})
cR:AddSlider("Smooth", {Text="平滑度", Min=1, Max=50, Default=3, Rounding=0, Callback=function(v) AIM.Smooth=v end})
cL:AddDivider()
-- 武器增强/射速换弹/压枪都挪到「枪械」页了; 弹道预览在视觉页

-- ===== 静默页 (对应外部 Rage 页) =====
local sL = T.Rage:AddLeftGroupbox("静默自瞄")
local sR = T.Rage:AddRightGroupbox("静默参数")
sL:AddToggle("SilentAim", {Text="静默自瞄", Default=false, Callback=setSilentAim})
sL:AddToggle("SilentFOV", {Text="显示 FOV 圈", Default=true, Callback=function(v) SA_SET.ShowFOV=v end})
sL:AddToggle("SilentWall", {Text="墙壁检测", Default=true, Callback=function(v) SA_SET.WallCheck=v end})
sL:AddToggle("SilentTeam", {Text="队伍检测", Default=true, Callback=function(v) SA_SET.TeamCheck=v end})
sL:AddToggle("Silent360", {Text="360° FOV", Default=false,
    Tooltip="覆盖身后及屏幕外，按视角夹角选人；队伍与墙壁检测继续生效。", Callback=SAU.saSet360})
-- 自动开火 = 直接监控静默自瞄的锁定缓存(SAU.saFresh), 不做独立索敌:
-- 静默锁到谁就打谁, 锁定消失即松手; 与枪械页 AT 互不联动
sL:AddToggle("SilentAutoFire", {Text="自动开火（锁定即开火）", Default=false,
    Tooltip="监控静默自瞄的锁定状态：锁到目标就按住开火键（原生射速，R8 左轮自动用右键快速开火），锁定消失松手。判据完全跟随静默页的 FOV/360、墙壁、队伍与 Auto Wall 设置；需开启静默自瞄。",
    Callback=SAU.autoFireSet})
sL:AddDivider()
sL:AddToggle("SilentL1", {Text="弹道层(主)", Default=true, Callback=function(v) SA_SET.Layer1=v end})
sL:AddDivider()
sL:AddToggle("SilentAW", {Text="Auto Wall（穿墙伤害检测）", Default=false,
    Tooltip="按当前枪械、墙体材质、射程、部位与护甲模拟，预计伤害达到最低值才锁定。", Callback=SAU.awSet})
sR:AddSlider("SilentFOVRad", {Text="FOV 半径", Min=30, Max=500, Default=150, Rounding=0, Callback=function(v) SA_SET.FOV=v end})
sR:AddDropdown("SilentPart", {Text="优先部位", Values={"头","胸","腹","骨盆","准星最近","漏打"}, Default=1, Callback=function(v) SA_SET.HitPart=v end})
sR:AddSlider("SilentChance", {Text="静默概率(%)", Min=0, Max=100, Default=100, Rounding=0, Suffix="%", Callback=function(v) SA_SET.Chance=v end})
sR:AddDivider()
sR:AddSlider("SilentAWDamage", {Text="Auto Wall 最低伤害", Min=20, Max=99, Default=20, Rounding=0, Callback=SAU.awMinDamage})
sR:AddLabel("预计伤害 ≥ 最低伤害才锁定；重新计算当前枪械与遮挡")

-- 拆/下包拆到世界页

-- ===== 枪械页 (静默右边): 自动扳机 + 武器增强 + 射速/换弹 + 压枪 =====
do -- 枪械 UI
-- 自动扳机: 从静默页拆出来的独立功能, 不依赖静默是否开启。
-- 只负责"合成左键"(可选连右键一起按), 弹道该不该改是静默/压枪的事 ——
-- 所以这里没有概率、没有点云, 判据就是"目标与视线差多少度"。
local atL = T.Weapon:AddLeftGroupbox("自动扳机")
local atR = T.Weapon:AddRightGroupbox("自动扳机参数")
atL:AddToggle("AutoTrigger", {Text="自动扳机", Default=false, Callback=AT.Set})
-- 开火方式固定为"按住不放(原生射速)", 原来那个开关去掉了; 这一行换成自动开镜
atL:AddToggle("ATScope", {Text="自动开镜 (没开镜才右键)", Default=false,
    Tooltip="识别新版当前武器 AltMode == \"Zoom\" 且带 Zoom 表；用 Gun.get_zoom_level() 判断是否已开镜，能开镜且未开镜才按右键。",
    Callback=function(v) AT.Scope=v end})
atL:AddToggle("ATTeam", {Text="队伍检测", Default=true, Callback=function(v) AT.Team=v end})
atL:AddLabel("自瞄开=准星射线模式; 静默开=与静默同 FOV; 都没开不扣扳机")
atR:AddToggle("ATShowFOV", {Text="显示 FOV 圈 (静默模式)", Default=false, Callback=function(v) AT.ShowFOV=v end})
atR:AddSlider("ATScopeDelay", {Text="开镜后延迟开火 (ms)", Min=0, Max=300, Default=60, Rounding=0, Callback=function(v) AT.ScopeDelay=v end})

local hs = T.Weapon:AddRightGroupbox("击中音效")
hs:AddToggle("HitSound", {Text="击中音效", Default=false, Callback=function(v) Runtime.HitAudio:SetEnabled(v) end})
hs:AddSlider("HitSoundVolume", {Text="音效音量", Min=0, Max=3, Default=1, Rounding=1, Callback=function(v) Runtime.HitAudio:SetVolume(v) end})
hs:AddLabel("缺少 killsou.mp3 自动下载到执行器工作区")
hs:AddLabel("新命中立即播放，旧音效播满 0.25 秒后停止")
hs:AddButton("查看击中音效状态", function()
    local state = Runtime.HitSound or {Status="disabled"}
    local labels = {disabled="未开启",loading="正在加载",downloading="正在下载",ready="已就绪",error="加载失败"}
    Library:Notify({Title="击中音效", Description=(labels[state.Status] or state.Status) .. (state.Detail and (" | " .. tostring(state.Detail)) or ""), Time=5})
end)

local wL = T.Weapon:AddLeftGroupbox("武器增强")
local wR = T.Weapon:AddRightGroupbox("换弹 / 换枪")
wL:AddToggle("NoRecoil", {Text="无后坐力", Default=false, Callback=recoilApply})
wL:AddToggle("NoSpread", {Text="无散布", Default=false, Callback=spreadApply})
wL:AddLabel("关掉开关会把游戏原值写回")
wL:AddLabel("后坐力/散布字段已拆开, 两个开关互不影响")
wR:AddToggle("FastReload", {Text="快速换弹", Default=false, Callback=function(v) RC.Reload=v; rcPatch() end})
wR:AddToggle("FastSwitch", {Text="快速换枪", Default=false, Callback=function(v) RC.Switch=v; rcPatch() end})
wR:AddSlider("ReloadTarget", {Text="换弹目标时长", Min=0.05, Max=1, Default=0.1, Rounding=2, Suffix="s",
    Callback=function(v) RC.Target=v; if RC.Reload then rcPatch() end end})

-- ===== 范围刀 (近战包重造) =====
end -- 枪械 UI


-- ===== 反瞄页: 伪装别人看到的朝向 (独立实现, 见 PL.AA) =====
do
local aaL = T.AntiAim:AddLeftGroupbox("反瞄 (伪装朝向)")
local aaR = T.AntiAim:AddRightGroupbox("反瞄参数")
aaL:AddToggle("AntiAim", {Text="反瞄总开关", Default=false, Callback=function(v) PL.AA.Set(v) end})
aaL:AddDropdown("AAYawMode", {Text="水平模式", Values={"关闭","背身","自定义","抖动","旋转"}, Default=2,
    Callback=function(v) PL.AA.YawMode=v end})
aaL:AddDropdown("AAPitchMode", {Text="俯仰模式", Values={"关闭","朝下","朝上","自定义","抖动"}, Default=1,
    Callback=function(v) PL.AA.PitchMode=v end})
aaL:AddDropdown("AAYawBase", {Text="水平基准", Values={"本地视角","朝向敌人","移动方向 (Move AA)"}, Default=1,
    Callback=function(v) PL.AA.YawBase=v end})
aaL:AddToggle("AAAnimations", {Text="动画抑制 (冻结本机动作)", Default=false,
    Callback=function(v) PL.AA.Animations=v; if not v then PL.AA.RestoreTracks() end end})
aaL:AddToggle("AAPauseFire", {Text="开火 / 开镜时暂停", Default=true, Callback=function(v) PL.AA.PauseFire=v end})
aaL:AddLabel("修改原生朝向字段；服务端接受及他人视角待实测")
aaL:AddLabel("新版移动朝向 + IK 俯仰同步；本机镜头保持原样")
aaL:AddLabel("移动方向 (Move AA): 水平基准取角色水平速度方向；静止时回退本地视角")
aaL:AddLabel("收起菜单后运行；他人视角需另一客户端确认")
aaL:AddButton("查看反瞄状态", function()
    local aa=PL.AA
    PL.notify("反瞄状态", string.format("%s · 移动朝向 %d 次 · IK 俯仰 %d 次", aa.Status, aa.MovementCount, aa.AimCount))
end)
aaL:AddLabel("死亡 / 观战 / 菜单 / 聊天 / 失焦自动暂停; 关闭即还原")
aaL:AddLabel("开关旁按键框可绑定快捷键 (Toggle / Hold / Always)")
aaR:AddSlider("AAyawOffset", {Text="自定义水平角 (°)", Min=-180, Max=180, Default=180, Rounding=0,
    Callback=function(v) PL.AA.YawOffset=v end})
aaR:AddSlider("AAPitchAngle", {Text="自定义俯仰角 (°)", Min=-85, Max=85, Default=85, Rounding=0,
    Callback=function(v) PL.AA.PitchAngle=v end})
aaR:AddSlider("AAJitterAngle", {Text="抖动幅度 (°)", Min=10, Max=180, Default=90, Rounding=0,
    Callback=function(v) PL.AA.JitterAngle=v end})
aaR:AddSlider("AAJitterInterval", {Text="抖动间隔 (s)", Min=0.05, Max=0.5, Default=0.12, Rounding=2,
    Callback=function(v) PL.AA.JitterInterval=v end})
aaR:AddSlider("AASpinSpeed", {Text="旋转速度 (°/s)", Min=30, Max=1080, Default=360, Rounding=0,
    Callback=function(v) PL.AA.SpinSpeed=v end})
end -- 反瞄 UI

-- ===== 视觉页 (对应外部 Visuals 页) =====
local vL = T.Visuals:AddLeftGroupbox("高亮")
vL:AddToggle("PlayerHL", {Text="玩家高亮", Default=true, Callback=function(v)
    PlayerHL = v
    if not v then for _, hl in pairs(playerHighlights) do hl:Destroy() end; playerHighlights = {} end
end})
vL:AddToggle("DropHL", {Text="掉落物高亮", Default=true, Callback=function(v)
    DropHL = v
    if not v then for _, hl in pairs(dropHighlights) do hl:Destroy() end; dropHighlights = {} end
end})

-- 玩家信息 ESP
vL:AddDivider()
do
    local esp = T.Visuals:AddLeftGroupbox("玩家信息 ESP")
    local fields = T.Visuals:AddRightGroupbox("ESP 显示内容")
    esp:AddToggle("PlayerInfo", {Text="玩家信息 ESP", Default=false, Callback=PL.ESPX.Set})
    esp:AddToggle("EspTeam", {Text="隐藏队友", Default=true, Callback=function(v) PL.ESPX.Configure("Team", v) end})
    esp:AddSlider("EspTextSize", {Text="文字大小", Min=10, Max=20, Default=13, Rounding=0, Callback=function(v) PL.ESPX.Configure("TextSize", v) end})
    fields:AddToggle("EspName", {Text="玩家名字", Default=true, Callback=function(v) PL.ESPX.Configure("Name", v) end})
    fields:AddToggle("EspHealth", {Text="血量与血条", Default=true, Callback=function(v) PL.ESPX.Configure("Health", v) end})
    fields:AddToggle("EspWeapon", {Text="武器名称", Default=true, Callback=function(v) PL.ESPX.Configure("Weapon", v) end})
    fields:AddToggle("EspAmmo", {Text="弹匣与备弹（新版未同步）", Default=false,
    Tooltip="新版客户端不复制敌人的弹药数值，当前不会显示弹药。",
    Callback=function(v) PL.ESPX.Configure("Ammo", v) end})
    fields:AddToggle("EspDist", {Text="距离（格）", Default=true, Callback=function(v) PL.ESPX.Configure("Dist", v) end})
end

-- 比赛信息
do -- 比赛信息 UI
local iL = T.Visuals:AddLeftGroupbox("比赛信息")
iL:AddToggle("InfoPanel", {Text="信息面板 (比分/经济/武器)", Default=false, Callback=function(v) PL.INFO.Set(v) end})
iL:AddToggle("C4Timer", {Text="C4 计时 + 能否拆", Default=true, Callback=function(v) PL.C4T.On=v end})
end -- 比赛信息 UI


-- 反干扰拆到世界页 (对应外部 World 页 SCREEN 卡)

-- 判定 / 射线
do -- 判定射线 UI
local dL = T.Visuals:AddLeftGroupbox("判定 / 射线")
dL:AddToggle("SilentTracer", {Text="射击轨迹（曳光弹）", Default=false, Callback=SA_TR.Set})
dL:AddSlider("SilentTrW", {Text="轨迹粗细", Min=0.01, Max=0.5, Default=0.06, Rounding=2, Callback=function(v) SA_SET.TracerWidth=v end})
dL:AddSlider("SilentTrLife", {Text="轨迹停留(s)", Min=0.05, Max=2, Default=0.12, Rounding=2, Callback=function(v) SA_SET.TracerLife=v end})
dL:AddLabel("显示本机发送的射击轨迹，可独立于静默使用")
end -- 判定射线 UI

do -- 穿墙判定 / 弹道图 UI (真弹道预览并入这里, 对应外部 Visuals 页)
local wL = T.Visuals:AddLeftGroupbox("穿墙判定 / 弹道图")
local wR = T.Visuals:AddRightGroupbox("参数")
wL:AddToggle("WallShow", {Text="穿墙预计伤害 / 目标剩余血量", Default=false, Callback=function(v) PL.WALL.Set(v) end})
wL:AddToggle("Ballistic", {Text="真弹道预览 (实测轨迹)", Default=false, Callback=function(v) PL.BAL.Set(v) end})
wL:AddLabel("按客户端枪械、材质、距离与护甲数据估算")
wL:AddLabel("绿=达到最低伤害 橙=伤害不足 灰=无法命中")
wL:AddLabel("弹道按准星方向重算, 视角自动下压")
wR:AddSlider("WallHz", {Text="穿墙判定频率 (Hz)", Min=1, Max=20, Default=4, Rounding=0, Callback=function(v) PL.WALL.Hz=v end})
wR:AddSlider("BallisticMax", {Text="最多记录发数", Min=5, Max=80, Default=40, Rounding=0, Callback=function(v) PL.BAL.Max=v end})
wR:AddSlider("BallisticSize", {Text="点大小", Min=1, Max=8, Default=3, Rounding=0, Callback=function(v) PL.BAL.Size=v end})
wR:AddToggle("BallisticFlip", {Text="轨迹上下翻转", Default=false, Callback=function(v) PL.BAL.Flip=v end})
wR:AddLabel("弹道点随着武器自动切换")
end -- 穿墙判定 / 弹道图 UI


-- 功能
local fgL = T.Function:AddLeftGroupbox("功能")
fgL:AddToggle("ThirdPerson", {Text="第三人称", Default=false, Callback=tpSetEnabled})
fgL:AddLabel("第三人称快捷键"):AddKeyPicker("TpHotkey", {Default="T", NoUI=true, Text="第三人称开关"})
fgL:AddSlider("TPDist", {Text="后拉距离", Min=1, Max=30, Default=8, Rounding=1, Callback=function(v) TP.Dist=v end})
-- 记下 TPSide 滑杆对象，Z 换肩时要同步面板上的数字（只是存引用，不占新 local）
TP.Slider = fgL:AddSlider("TPSide", {Text="越肩偏移 (右正左负, Z 换肩)", Min=-6, Max=6, Default=0.8, Rounding=1, Callback=function(v) TP.Side=v end})
fgL:AddSlider("TPHeight", {Text="高度偏移", Min=-4, Max=6, Default=0.35, Rounding=1, Callback=function(v) TP.Height=v end})
fgL:AddSlider("TPSmooth", {Text="跟随平滑 (0=瞬移)", Min=0, Max=60, Default=20, Rounding=0, Callback=function(v) TP.Smooth=v end})
fgL:AddToggle("TPCollide", {Text="防穿模 (贴墙自动回拉)", Default=true, Callback=function(v) TP.Collide=v end})
fgL:AddSlider("TPRadius", {Text="防穿模粗细 (0=纯射线)", Min=0, Max=1.5, Default=0.35, Rounding=2, Callback=function(v) TP.Radius=v end})
fgL:AddToggle("TPShowSelf", {Text="显示自己角色", Default=true, Callback=function(v) TP.ShowSelf=v; tpRestoreParts(); tpInvalidateParts() end})
fgL:AddToggle("TPHideArms", {Text="隐藏持枪手臂", Default=true, Callback=function(v) TP.HideArms=v; if not v then tpRestoreParts(); tpInvalidateParts() end end})
-- 180° 翻转: 相机绕到角色正前方回头看自己 (V 键快速切换)
TP.FlipToggle = fgL:AddToggle("TPFlip", {Text="180° 翻转 (正面看自己, V 键)", Default=false,
    Callback=function(v) TP.Flip = v end})
fgL:AddLabel("翻转后相机在角色正前方: 看皮肤 / 看正面用")
fgL:AddDivider()
fgL:AddToggle("NoPrepFreeze", {Text="准备时间移动 (回合开始可移动)", Default=false,
    Tooltip="仅在 Match.is_frozen() 为准备期冻结时忽略 CharacterController.set_frozen(true)；下包/拆包冻结保持原样，关闭时恢复最后一次请求的冻结状态。仅本地生效，服务端是否放行需实测。",
    Callback=function(v) PL.FRZ.Set(v) end})
-- 无限手雷拆到世界页投掷卡

-- ===== 移动页: 移动参数调节 (对应外部 Motion 页) =====
-- 最上面单独一组: 随机敌人闪现 (按钮)
do -- 移动调节 UI (直接改 Import.Player.config, 控制器每帧现读)
local mL = T.Motion:AddLeftGroupbox("移动调节")
local mR = T.Motion:AddRightGroupbox("移动参数")
mL:AddSlider("MoveSpeed", {Text="移速 (0=原版 17.25)", Min=0, Max=60, Default=0, Rounding=1, Callback=function(v) PL.MOVE.Speed=v end})
mL:AddSlider("MoveJump", {Text="跳力 (0=原版 21.75)", Min=0, Max=120, Default=0, Rounding=1, Callback=function(v) PL.MOVE.Jump=v end})
mL:AddSlider("MoveSlope", {Text="可爬坡度 (0=原版 45)", Min=0, Max=89, Default=0, Rounding=0, Suffix="°", Callback=function(v) PL.MOVE.Slope=v end})
mR:AddSlider("MoveStep", {Text="上台阶高度 (0=原版 1.5)", Min=0, Max=8, Default=0, Rounding=1, Callback=function(v) PL.MOVE.Step=v end})
mR:AddSlider("MoveAir", {Text="空中加速 (0=原版 60)", Min=0, Max=5000, Default=0, Rounding=0, Callback=function(v) PL.MOVE.Air=v end})
mR:AddSlider("MoveGAcc", {Text="地面加速 (0=原版 110, 5000+≈一帧拉满)", Min=0, Max=20000, Default=0, Rounding=0, Callback=function(v) PL.MOVE.GAcc=v end})
mR:AddSlider("MoveGravity", {Text="重力 (0=原版 60)", Min=0, Max=200, Default=0, Rounding=0, Callback=function(v) PL.MOVE.Gravity=v end})
mL:AddDivider()
mR:AddButton("还原全部移动参数", function()
    PL.MOVE.Reset()
    for _, flag in ipairs({"MoveSpeed", "MoveJump", "MoveSlope", "MoveStep", "MoveAir", "MoveGAcc", "MoveGravity"}) do
        if Options[flag] then Options[flag]:SetValue(0, true) end
    end
    if Options.MoveInfJump then Options.MoveInfJump:SetValue(false, true) end
    PL.notify("移动调节", "已还原全部移动参数")
end)
end -- 移动调节 UI



-- ===== 世界页: 拆下包 + 反干扰 + 投掷 + 预设 + 雷达 (对应外部 World 页) =====
local wdL = T.World:AddLeftGroupbox("墙壁删除")
wdL:AddToggle("WallDelete", {Text="墙壁删除 (V删/C恢复)", Default=false, Callback=function(v)
    WD.Enabled = v
    wdSetKeybinds(v)
end})

wdL:AddDivider()

do -- 反干扰 UI (从视觉页挪来, 对应外部 World 页 SCREEN 卡)
local cIL = T.World:AddLeftGroupbox("反干扰")
cIL:AddToggle("NoFlash", {Text="抗闪光 (白屏)", Default=false, Callback=function(v) PL.CLEAN.Flash=v end})
cIL:AddToggle("NoRing", {Text="抗耳鸣", Default=false, Callback=function(v) PL.CLEAN.Ring=v; PL.CLEAN.Vol=v end})
cIL:AddToggle("NoSmoke", {Text="去烟", Default=false, Callback=function(v) PL.CLEAN.Smoke=v end})
cIL:AddLabel("仅隐藏本地效果；关闭或卸载恢复本脚本持有的修改")
end -- 反干扰 UI

-- 高级投掷预测 (新版 GrenadePhysics)
do -- 投掷 UI 已挪到「视觉」页 (投掷参数组已按需求去掉, 全部用内置默认值)
local gL = T.Visuals:AddLeftGroupbox("投掷物预测 (烟雾/燃烧/闪光)")
gL:AddToggle("ThrowAdv", {Text="原生投掷预测（当前按键力度）", Default=false, Callback=function(v) PL.GRN.Set(v) end})
gL:AddLabel("反弹与引信使用新版原生模拟；力度切换期间有过渡误差")
gL:AddLabel("俯仰补偿、反弹及引信均读取新版 GrenadePhysics")
gL:AddLabel("左键=1 / 双键=0.5 / 右键=0；过渡期间待实测")
end -- 投掷 UI




-- 设置
local sL2 = T.Settings:AddLeftGroupbox("菜单")
sL2:AddButton("查看当前快捷键", function() Library:ShowKeybinds() end)
sL2:AddLabel("菜单按键"):AddKeyPicker("MenuKey", {Default="RightShift", NoUI=true, Text="菜单按键"})
sL2:AddButton("显示主窗口", function() Library:RestoreWindows() end)
sL2:AddButton("卸载脚本", function() Library:Unload() end)
sL2:AddLabel("Zenth UI · Aether")
sL2:AddLabel("点击按键框绑键；右键按键框切换 Toggle / Hold / Always；Esc 取消绑定")

do
    local appearance = T.Settings:AddLeftGroupbox("Zenth 界面")
    appearance:AddDropdown("UIWindowSize", {Text="窗口尺寸", Values={"紧凑","标准","宽屏"}, Default="标准", Callback=function(v) Library.Window:SetWindowSize(v) end})
    appearance:AddSlider("UITransparency", {Text="背景透明度", Min=0, Max=60, Default=0, Rounding=0, Suffix="%", Callback=function(v) Library.Window:SetTransparency(v/100) end})
    appearance:AddColorPicker("UIAccent", {Text="强调色", Default=Color3.fromRGB(78,127,252), Callback=function(v) Library.Window:SetAccent(v) end})
    local overlay = T.Settings:AddLeftGroupbox("已开启功能")
    overlay:AddToggle("UIFeatureList", {Text="显示已开启功能", Default=false, Callback=function(v) Library.Window:SetFeatureList({Enabled=v}) end})
    local positions = {["右下角"]="BottomRight", ["左上角"]="TopLeft", ["右上角"]="TopRight", ["中下"]="BottomCenter", ["中上"]="TopCenter"}
    overlay:AddDropdown("UIFeaturePosition", {Text="显示位置", Values={"右下角","左上角","右上角","中下","中上"}, Default=3, Callback=function(v) Library.Window:SetFeatureList({Position=positions[v]}) end})
end

-- 颜色: 所有可见元素的颜色集中在这张表 (UI_COLORS), 回调里除了改表,
-- 还要当场刷新已经画出来的实例 —— Highlight 有 2s 巡检会自己同步,
-- Drawing(F OV 圈)和已存在的 Highlight 必须手动写
local sC = T.Settings:AddRightGroupbox("颜色")
sC:AddColorPicker("ColAimFOV", {Text = "自瞄 FOV 圈", Default = UI_COLORS.aimFOV,
    Callback = function(c) UI_COLORS.aimFOV = c; aimCircle.Color = c end})
sC:AddColorPicker("ColSilentFOV", {Text = "静默 FOV 圈", Default = UI_COLORS.silentFOV,
    Callback = function(c) UI_COLORS.silentFOV = c; silentCircle.Color = c end})
sC:AddColorPicker("ColATFOV", {Text = "自动扳机 FOV 圈", Default = UI_COLORS.atFOV,
    Callback = function(c) UI_COLORS.atFOV = c; atCircle.Color = c end})
sC:AddDivider()
sC:AddColorPicker("ColHLT", {Text = "高亮 · 土匪", Default = UI_COLORS.hlTerror,
    Callback = function(c)
        UI_COLORS.hlTerror = c
        TERROR_HL.OutlineColor, TERROR_HL.FillColor = c, c
        for m, hl in pairs(playerHighlights) do
            if m.Parent and characterTeam(m) == "土匪" then
                hl.OutlineColor, hl.FillColor = c, c
            end
        end
    end})
sC:AddColorPicker("ColHLP", {Text = "高亮 · 警察", Default = UI_COLORS.hlPolice,
    Callback = function(c)
        UI_COLORS.hlPolice = c
        POLICE_HL.OutlineColor, POLICE_HL.FillColor = c, c
        for m, hl in pairs(playerHighlights) do
            if m.Parent and characterTeam(m) ~= "土匪" then
                hl.OutlineColor, hl.FillColor = c, c
            end
        end
    end})
sC:AddColorPicker("ColHLD", {Text = "高亮 · 地面物资", Default = UI_COLORS.hlDrop,
    Callback = function(c)
        UI_COLORS.hlDrop = c
        DROP_HL.OutlineColor, DROP_HL.FillColor = c, c
        for _, hl in pairs(dropHighlights) do
            hl.OutlineColor, hl.FillColor = c, c
        end
    end})
sC:AddDivider()
sC:AddColorPicker("ColRadT", {Text = "雷达 · 土匪", Default = UI_COLORS.radarT,
    Callback = function(c) UI_COLORS.radarT = c end})
sC:AddColorPicker("ColRadC", {Text = "雷达 · 警察", Default = UI_COLORS.radarCT,
    Callback = function(c) UI_COLORS.radarCT = c end})
sC:AddLabel("点击色块展开可视化调色盘")

-- 恢复所有颜色: 表回出厂值 + 刷新所有已存在的实例 + 同步取色器色块
local function restoreUIColors()
    for k, v in pairs(UI_COLOR_DEFAULTS) do UI_COLORS[k] = v end

    aimCircle.Color = UI_COLORS.aimFOV
    silentCircle.Color = UI_COLORS.silentFOV
    atCircle.Color = UI_COLORS.atFOV
    TERROR_HL.OutlineColor, TERROR_HL.FillColor = UI_COLORS.hlTerror, UI_COLORS.hlTerror
    POLICE_HL.OutlineColor, POLICE_HL.FillColor = UI_COLORS.hlPolice, UI_COLORS.hlPolice
    DROP_HL.OutlineColor, DROP_HL.FillColor = UI_COLORS.hlDrop, UI_COLORS.hlDrop

    -- 已存在的角色/物资 Highlight 当场刷新 (2s 巡检也会兜底, 这里要的是即时)
    for m, hl in pairs(playerHighlights) do
        if m.Parent then
            local cfg = characterTeam(m) == "土匪" and TERROR_HL or POLICE_HL
            hl.OutlineColor = cfg.OutlineColor
            hl.FillColor = cfg.FillColor
        end
    end
    for _, hl in pairs(dropHighlights) do
        hl.OutlineColor, hl.FillColor = DROP_HL.OutlineColor, DROP_HL.FillColor
    end

    -- 枪械美化: 颜色回默认 + 关炫彩
    chamColor = CHAM_COLOR_DEFAULT
    if chamRainbow then
        chamRainbow = false
        pcall(function() if Options.ChamRainbow then Options.ChamRainbow:SetValue(false) end end)
    end
    weaponChamRefresh()

    -- 同步 8 个取色器的色块 (obj.SetValue 是 buildItem 装上的, 落地前不存在)
    pcall(function() if Options.ColAimFOV    then Options.ColAimFOV:SetValue(UI_COLORS.aimFOV) end end)
    pcall(function() if Options.ColSilentFOV then Options.ColSilentFOV:SetValue(UI_COLORS.silentFOV) end end)
    pcall(function() if Options.ColATFOV     then Options.ColATFOV:SetValue(UI_COLORS.atFOV) end end)
    pcall(function() if Options.ColHLT       then Options.ColHLT:SetValue(UI_COLORS.hlTerror) end end)
    pcall(function() if Options.ColHLP       then Options.ColHLP:SetValue(UI_COLORS.hlPolice) end end)
    pcall(function() if Options.ColHLD       then Options.ColHLD:SetValue(UI_COLORS.hlDrop) end end)
    pcall(function() if Options.ColRadT      then Options.ColRadT:SetValue(UI_COLORS.radarT) end end)
    pcall(function() if Options.ColRadC      then Options.ColRadC:SetValue(UI_COLORS.radarCT) end end)
    pcall(function() if Options.ChamColor    then Options.ChamColor:SetValue(chamColor) end end)
end

sC:AddButton("恢复所有颜色", function()
    restoreUIColors()
    pcall(function()
        Library:Notify({Title = "颜色", Description = "已恢复全部默认颜色", Time = 2})
    end)
end)

Library.ToggleKeybind = Options.MenuKey
-- 注册完成后统一创建现代化界面。
Library:Flush()
Runtime.ModelAppearance:Start()
end   -- Library.InitUI
--// 卸载时清理所有痕迹
Library:OnUnload(function()
    if Runtime.HitAudio then Runtime.HitAudio:Destroy() end
    -- 关功能
    PlayerHL, DropHL = false, false
    AIM.Enabled = false
    pcall(bhSetEnabled, false)
    SA_TR.Enabled = false; pcall(SA_TR.Purge)
    pcall(tpSetEnabled, false)
    -- 第三人称的 T 热键是常驻连接(不随开关断)，卸载必须自己摘，
    -- 否则关掉脚本后按 T 还会去动一个已经没人维护的 TP 状态
    if TP.hotkeyConn then pcall(function() TP.hotkeyConn:Disconnect() end); TP.hotkeyConn = nil end
    pcall(wdRestoreAll)
    SilentOn = false
    -- 自动扳机: 先走它的关闭入口(断连接 + 松左键 + 清目标), 再兜底松一次
    pcall(AT.Set, false)
    pcall(SAU.autoFireSet, false)
    saFireRelease()
    if SAU.hooked then
        pcall(SAU.release, true)
    end
    pcall(weaponChamSetEnabled, false)
    pcall(recoilApply, false)
    pcall(spreadApply, false)
    -- 换弹/换枪改的是游戏实例里的原始数值, 不比开关状态 ——
    -- 卸载时不写回, 关掉脚本之后枪还挂着 0.1s 换弹, 只能重进。
    -- 放在这里而不是各 UI 回调里: 卸载路径本来就要做完整的还原。
    RC.Reload, RC.Switch = false, false; pcall(rcPatch)
    -- 增强包 (弹道/压枪/C4/投掷/信息/反干扰/移动/射线/判定盒)
    pcall(PL.Unload)
    if Runtime.NativeOriginStep then
        pcall(function() RunService:UnbindFromRenderStep(Runtime.NativeOriginStep) end)
        Runtime.NativeOriginStep = nil
    end
    DK.On = false; pcall(DK.Clear)
    -- 删实例
    if HighlightContainer then pcall(function() HighlightContainer:Destroy() end) end
    if espGui then pcall(function() espGui:Destroy() end) end
    -- 3D 视觉容器（曳光弹等）在 Camera 底下，必须自己清，否则留一整个 TAG 文件夹
    pcall(VIS.clear)
    if aimCircle then pcall(function() aimCircle:Remove() end) end
    if silentCircle then pcall(function() silentCircle:Remove() end) end
    -- 断开脚本连接并取消尚未结束的异步任务。
    disconnectAll()
end)

do
    local ok, message = pcall(Library.InitUI)
    if not ok then Library:Unload(); error(message, 0) end
end

Library:Notify({Title="加载成功", Description="新版框架适配已加载 · RightShift 菜单；设置页可查看诊断", Time=5})