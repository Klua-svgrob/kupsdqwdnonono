--[[
    拆除部门 / XGS — Neverlose
    UI: sadia4ek/Neverlose-REUPLOAD-4lpaca · 内嵌源码 · RightShift 菜单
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
    local ui = environment.__XGSNeverloseUI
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

-- XGS_NEVERLOSE_UI_BEGIN
local NeverloseUI = (function()
--[[
MIT License

Copyright (c) 2026 4lpacaLoL

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.

Vendored from https://github.com/sadia4ek/Neverlose-REUPLOAD-4lpaca
UI integration changes are local to this copy.
]]
--[[
                          Neverlose.cc UI Library
    Author: 4lpaca
	License: MIT
    Discord: https://arceney.win/discord
    Other-Projects: https://4lpaca.win
]]

local OwnedInstances = {}
local RobloxInstance = Instance
local UIInstance = { new = function(...)
    local object = RobloxInstance.new(...)
    OwnedInstances[#OwnedInstances + 1] = object
    return object
end }
local OwnedThreads = {}
local RobloxTask = task
local UITask = setmetatable({}, { __index = RobloxTask })
for _, method in ipairs({ "spawn", "defer", "delay" }) do
    UITask[method] = function(...)
        local thread = RobloxTask[method](...)
        OwnedThreads[thread] = true
        return thread
    end
end

local LPH_NO_VIRTUALIZE = getfenv()["LPH_NO_VIRTUALIZE"] or function(f) return f end;

local innerCloneref = cloneref or function(i) return i end;
local _gethui = gethui or get_hidden_gui;
local innerGetcustomasset = getcustomasset or getsynasset;
local innerGetgenv = getgenv or getfenv;

local LOAD_ENV = LPH_NO_VIRTUALIZE(function()
	if game:GetService('RunService'):IsStudio() then
		local BaseWorkspace = game:GetService("ReplicatedFirst"):FindFirstChild('PRI_WORKSPACE') or UIInstance.new('Folder',game:GetService("ReplicatedFirst"));

		BaseWorkspace.Name = 'PRI\0.'..tostring(string.char(math.random(50,120)))..tostring(string.char(math.random(50,120)))..tostring(string.char(math.random(50,120)))..tostring(string.char(math.random(50,120)))..tostring(string.char(math.random(50,120)))..tostring(string.char(math.random(50,120)));

		local __get_path_c = function(path)
			return (string.find(path,'/',1,true) and string.split(path,'/')) or (string.find(path,'\\',1,true) and string.split(path,'\\')) or {path};
		end;

		local __get_path = function(path)
			local main = __get_path_c(path);

			local block = BaseWorkspace;

			for i,v in next , main do
				block = block[v];
			end;

			return block;
		end;

		innerGetgenv().readfile = function(path)
			local resolvedPath : StringValue = __get_path(path);

			return resolvedPath.Value;
		end;

		innerGetgenv().isfile = function(path)
			local success , message = pcall(function()
				return __get_path(path);
			end);

			if success and not message:IsA("Folder") then
				return true;
			end;

			return false;
		end;

		innerGetgenv().isfolder = function(path)
			local success , message = pcall(function()
				return __get_path(path);
			end);

			if success and message:IsA("Folder") then
				return true;
			end;

			return false;
		end;

		innerGetgenv().writefile = function(path,content)
			local main = __get_path_c(path);

			local block = BaseWorkspace;

			for i,v in next , main do
				local item = block:FindFirstChild(v);
				if not item then
					local c = UIInstance.new('StringValue',block);

					c.Name = tostring(v);
					c.Value = content;
				else
					if item:IsA('StringValue') and tostring(item) == v then
						item.Name = tostring(v);
						item.Value = content;
					end;

					block = item;
				end;
			end;
		end;

		innerGetgenv().listfiles = function(path)
			local fold = __get_path(path);
			local pa = {};

			for i,v in next , fold:GetChildren() do
				if v:IsA('StringValue') then
					table.insert(pa,path..'/'..tostring(v));
				end;
			end;

			return pa;
		end;

		innerGetgenv().makefolder = function(path)
			local main = __get_path_c(path);

			local block = BaseWorkspace;

			for i,v in next , main do
				local item = block:FindFirstChild(v);
				if not item then
					local c = UIInstance.new('Folder',block);

					c.Name = tostring(v);
				else
					block = item;
				end;
			end;
		end;

		innerGetgenv().delfile = function(path)
			local main = __get_path_c(path);

			local block = BaseWorkspace;

			for i,v in next , main do
				local item = block:FindFirstChild(v);
				if item and item:IsA('StringValue') then
					item:Destroy();
				else
					block = item;
				end;
			end;
		end;
	end;
end)

LOAD_ENV();

local innerWritefile = writefile or innerGetgenv().writefile;
local innerMakefolder = makefolder or innerGetgenv().makefolder;
local innerReadfile = readfile or innerGetgenv().readfile;
local _delfolder = delfolder or innerGetgenv().delfolder;
local innerDelfile = delfile or innerGetgenv().delfile;
local innerListfiles = listfiles or innerGetgenv().listfiles;
local innerIsfolder = isfolder or innerGetgenv().isfolder;
local innerIsfile = isfile or innerGetgenv().isfile;

local NeverLose: {[string]: any} = {};
NeverLose.OwnedInstances = OwnedInstances;

NeverLose.BuiltInRegular = Font.new('rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json',Enum.FontWeight.Regular,Enum.FontStyle.Normal);
NeverLose.BuiltInBold = Font.new('rbxasset://LuaPackages/Packages/_Index/BuilderIcons/BuilderIcons/BuilderIcons.json',Enum.FontWeight.Bold,Enum.FontStyle.Normal);
NeverLose.GlobalSignals = {};
NeverLose.UnloadEnabled = true;

-- Reuse the local executor compatibility alias declared above.
local TweenService: TweenService = innerCloneref(game:GetService('TweenService'));
local UserInputService: UserInputService = innerCloneref(game:GetService('UserInputService'));
local TextService: TextService = innerCloneref(game:GetService('TextService'));
local RunService: RunService = innerCloneref(game:GetService('RunService'));
local Players: Players = innerCloneref(game:GetService('Players'));
local HttpService: HttpService = innerCloneref(game:GetService('HttpService'));
local LocalPlayer: Player = Players.LocalPlayer;
local CoreGui = HUI;
local Mouse: Mouse = LocalPlayer:GetMouse();
local CurrentCamera: Camera = innerCloneref(workspace.CurrentCamera);
local ProtectGui = protect_gui or protectgui or (syn and syn.protect_gui) or function(s) return s; end;
local GlobalWindow = UIInstance.new('ScreenGui');
local ManualTween = TweenInfo.new(0.1);
local SlowyTween = TweenInfo.new(0.175);
local _FastTween = TweenInfo.new(0.05);
local VSlowTween = TweenInfo.new(0.5,Enum.EasingStyle.Quint);
local Encryption = {};

NeverLose.UserProfile = ""
pcall(function()
    NeverLose.UserProfile = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
end)
NeverLose.RandomString = LPH_NO_VIRTUALIZE(function()
	return string.rep(string.char(math.random(1,7)),math.random(1,4))..string.rep(string.char(math.random(1,7)),math.random(1,4))..string.rep(string.char(math.random(1,7)),math.random(1,4))..string.rep(string.char(math.random(1,7)),math.random(1,4))..string.rep(string.char(math.random(1,7)),math.random(1,4))..string.rep(string.char(math.random(1,7)),math.random(1,4))..string.rep(string.char(math.random(1,7)),math.random(1,4))..string.rep(string.char(math.random(1,7)),math.random(1,4))..string.rep(string.char(math.random(1,7)),math.random(1,4))..string.rep(string.char(math.random(1,7)),math.random(1,4))..string.rep(string.char(math.random(1,7)),math.random(1,4));
end);

ProtectGui(GlobalWindow);

GlobalWindow.Name = NeverLose.RandomString();
GlobalWindow.IgnoreGuiInset = true;
GlobalWindow.ZIndexBehavior = Enum.ZIndexBehavior.Global;
GlobalWindow.ResetOnSpawn = false;
GlobalWindow.Parent = CoreGui;

NeverLose.Scales = {
	Small = UDim2.fromOffset(540,380),
	Mobile = UDim2.fromOffset(640,385),
	Default = UDim2.fromOffset(640 , 480),
	Large = UDim2.fromOffset(800 , 600)
};

NeverLose.IconColor = Color3.fromRGB(255, 255, 255);
NeverLose.ScreenGui = GlobalWindow;
NeverLose.Flags = {};
NeverLose.AccentColor = Color3.fromRGB(78, 127, 252);
NeverLose.MainColor = Color3.fromRGB(8, 8, 13);
NeverLose.RegisiteryColor = {};
NeverLose.NameRegisitry = {};
NeverLose.IsMosueOverOtherFrame = false;
NeverLose.GlobalLogo = "rbxassetid://120358385035996";
NeverLose.ImageColorMapping = "rbxassetid://4155801252";

if innerGetcustomasset and innerIsfolder and innerMakefolder and innerIsfile and innerWritefile then
	local link = "https://raw.githubusercontent.com/sadia4ek/Neverlose-REUPLOAD-4lpaca/main/assets/%s";
	local dir = 'NLAssets';

	if not innerIsfolder(dir) then
		innerMakefolder(dir);
	end;

	pcall(function()
		if not innerIsfile(dir..'/'..'logo.png') then
			local byte = game:HttpGet(string.format(link,'logo.png'));

			innerWritefile(dir..'/'..'logo.png' , byte);
			UITask.wait();
		end;

		if innerIsfile(dir..'/'..'logo.png') then
			NeverLose.GlobalLogo = innerGetcustomasset(dir..'/'..'logo.png')
		end;
	end);

	pcall(function()
		if not innerIsfile(dir..'/'..'saturation_value_gradient.png') then
			local byte = game:HttpGet(string.format(link,'saturation_value_gradient.png'));

			innerWritefile(dir..'/'..'saturation_value_gradient.png' , byte);
			UITask.wait();
		end;

		if innerIsfile(dir..'/'..'saturation_value_gradient.png') then
			NeverLose.ImageColorMapping = innerGetcustomasset(dir..'/'..'saturation_value_gradient.png')
		end;
	end);
end;

function NeverLose:AddSignal(RBXSignal)
	if NeverLose.UnloadEnabled then
		table.insert(NeverLose.GlobalSignals,RBXSignal);
	end;

	return RBXSignal;
end;

function NeverLose:AddQuery(ItemRoot: Frame , Name : string)
	table.insert(NeverLose.NameRegisitry , {
		Root = ItemRoot,
		Idx = Name,
	});
end;

function Encryption.new(data: string)
	local bytes = {};
	local encrypt_seed = ((#data + 3782) % 111) + 1;

	string.gsub(data , '.', LPH_NO_VIRTUALIZE(function(dt)
		table.insert(bytes , tostring(dt:byte() + encrypt_seed));
	end));

	local concatbyte = table.concat(bytes,'?');

	table.clear(bytes);

	return "{"..tostring(encrypt_seed + 72667).."}?"..concatbyte;
end;

function Encryption.reverse(data: string)
	local main_data = string.split(data,'?');
	local seed_str = main_data[1]:gsub('{',''):gsub('}','');
	local seed = tonumber(seed_str);

	local ks = {};
	local real_seed = seed - 72667;

	for i,v in next , main_data do
		if i > 1 then
			local fake_byte = tonumber(v);
			table.insert(ks , string.char(fake_byte - real_seed))	
		end;
	end;

	local decodedValue = table.concat(ks);

	table.clear(ks);

	return decodedValue;
end;

do
	local b='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';

	NeverLose.Base64Encode = LPH_NO_VIRTUALIZE(function(data)
		return ((data:gsub('.', function(x) 
			local r,b='',x:byte()
			for i=8,1,-1 do r=r..(b%2^i-b%2^(i-1)>0 and '1' or '0') end
			return r;
		end)..'0000'):gsub('%d%d%d?%d?%d?%d?', function(x)
			if (#x < 6) then return '' end
			local c=0
			for i=1,6 do c=c+(x:sub(i,i)=='1' and 2^(6-i) or 0) end
			return b:sub(c+1,c+1)
		end)..({ '', '==', '=' })[#data%3+1])
	end);

	NeverLose.Base64Decode = LPH_NO_VIRTUALIZE(function(data)
		data = string.gsub(data, '[^'..b..'=]', '')
		return (data:gsub('.', function(x)
			if (x == '=') then return '' end
			local r,f='',(b:find(x)-1)
			for i=6,1,-1 do r=r..(f%2^i-f%2^(i-1)>0 and '1' or '0') end
			return r;
		end):gsub('%d%d%d?%d?%d?%d?%d?%d?', function(x)
			if (#x ~= 8) then return '' end
			local c=0
			for i=1,8 do c=c+(x:sub(i,i)=='1' and 2^(8-i) or 0) end
			return string.char(c)
		end))
	end);
end;

NeverLose.LoadIcon = LPH_NO_VIRTUALIZE(function()
	NeverLose.RobloxIcon = {
		["3d-cube-arrow-left"] = "3d-cube-arrow-left",
		["amazon"] = "amazon",
		["arm-left"] = "arm-left",
		["arm-right"] = "arm-right",
		["arrow-curl-to-left"] = "arrow-curl-to-left",
		["arrow-curl-to-right"] = "arrow-curl-to-right",
		["arrow-down-to-line"] = "arrow-down-to-line",
		["arrow-large-down"] = "arrow-large-down",
		["arrow-large-left"] = "arrow-large-left",
		["arrow-large-right"] = "arrow-large-right",
		["arrow-large-up"] = "arrow-large-up",
		["arrow-right-from-portrait-rectangle"] = "arrow-right-from-portrait-rectangle",
		["arrow-right-to-portrait-rectangle"] = "arrow-right-to-portrait-rectangle",
		["arrow-rotate-down-dashed"] = "arrow-rotate-down-dashed",
		["arrow-rotate-right"] = "arrow-rotate-right",
		["arrow-rotate-right-dashed"] = "arrow-rotate-right-dashed",
		["arrow-small-down"] = "arrow-small-down",
		["arrow-small-left"] = "arrow-small-left",
		["arrow-small-right"] = "arrow-small-right",
		["arrow-small-up"] = "arrow-small-up",
		["arrow-spin-clockwise"] = "arrow-spin-clockwise",
		["arrow-spin-clockwise-10"] = "arrow-spin-clockwise-10",
		["arrow-spin-clockwise-15"] = "arrow-spin-clockwise-15",
		["arrow-spin-clockwise-30"] = "arrow-spin-clockwise-30",
		["arrow-spin-counter-clockwise-10"] = "arrow-spin-counter-clockwise-10",
		["arrow-spin-counter-clockwise-15"] = "arrow-spin-counter-clockwise-15",
		["arrow-spin-counter-clockwise-30"] = "arrow-spin-counter-clockwise-30",
		["arrow-thick-to-left"] = "arrow-thick-to-left",
		["arrow-thick-to-right"] = "arrow-thick-to-right",
		["arrow-up-from-landscape-rectangle"] = "arrow-up-from-landscape-rectangle",
		["arrow-up-right-from-square"] = "arrow-up-right-from-square",
		["arrow-wide-short-down"] = "arrow-wide-short-down",
		["arrow-wide-short-left"] = "arrow-wide-short-left",
		["arrow-wide-short-right"] = "arrow-wide-short-right",
		["arrow-wide-short-up"] = "arrow-wide-short-up",
		["arrows-small-directional"] = "arrows-small-directional",
		["audio-wave-dotted-line"] = "audio-wave-dotted-line",
		["backpack"] = "backpack",
		["beard"] = "beard",
		["bell"] = "bell",
		["bell-clock"] = "bell-clock",
		["bell-plus"] = "bell-plus",
		["bell-slash"] = "bell-slash",
		["belt"] = "belt",
		["binoculars"] = "binoculars",
		["book-closed"] = "book-closed",
		["bookmark"] = "bookmark",
		["bow-tie"] = "bow-tie",
		["building-store"] = "building-store",
		["bullet-flying"] = "bullet-flying",
		["butterfly-wings"] = "butterfly-wings",
		["calendar"] = "calendar",
		["calendar-plus"] = "calendar-plus",
		["calendar-star"] = "calendar-star",
		["camera-small"] = "camera-small",
		["caret-small-down"] = "caret-small-down",
		["caret-small-left"] = "caret-small-left",
		["caret-small-right"] = "caret-small-right",
		["caret-small-up"] = "caret-small-up",
		["chain-link"] = "chain-link",
		["chart-four-vertical-bars"] = "chart-four-vertical-bars",
		["chart-line"] = "chart-line",
		["chart-pie"] = "chart-pie",
		["chart-scatter-plot"] = "chart-scatter-plot",
		["chart-three-vertical-bars"] = "chart-three-vertical-bars",
		["check"] = "check",
		["check-large"] = "check-large",
		["check-small"] = "check-small",
		["chevron-large-down"] = "chevron-large-down",
		["chevron-large-down-to-line"] = "chevron-large-down-to-line",
		["chevron-large-left"] = "chevron-large-left",
		["chevron-large-left-to-line"] = "chevron-large-left-to-line",
		["chevron-large-right"] = "chevron-large-right",
		["chevron-large-right-to-line"] = "chevron-large-right-to-line",
		["chevron-large-up"] = "chevron-large-up",
		["chevron-large-up-to-line"] = "chevron-large-up-to-line",
		["chevron-small-down"] = "chevron-small-down",
		["chevron-small-down-to-line"] = "chevron-small-down-to-line",
		["chevron-small-left"] = "chevron-small-left",
		["chevron-small-left-to-line"] = "chevron-small-left-to-line",
		["chevron-small-right"] = "chevron-small-right",
		["chevron-small-right-to-line"] = "chevron-small-right-to-line",
		["chevron-small-up"] = "chevron-small-up",
		["chevron-small-up-to-line"] = "chevron-small-up-to-line",
		["circle-check"] = "circle-check",
		["circle-i"] = "circle-i",
		["circle-minus"] = "circle-minus",
		["circle-person"] = "circle-person",
		["circle-person-three-horizontal-bars-wrapping-right"] = "circle-person-three-horizontal-bars-wrapping-right",
		["circle-play"] = "circle-play",
		["circle-plus"] = "circle-plus",
		["circle-question"] = "circle-question",
		["circle-slash"] = "circle-slash",
		["circle-star"] = "circle-star",
		["circle-three-dots-horizontal"] = "circle-three-dots-horizontal",
		["circle-three-dots-vertical"] = "circle-three-dots-vertical",
		["circle-x"] = "circle-x",
		["clock"] = "clock",
		["clock-dashed"] = "clock-dashed",
		["clock-spin-reverse"] = "clock-spin-reverse",
		["clock-spin-reverse-dashed"] = "clock-spin-reverse-dashed",
		["clothes-hanger"] = "clothes-hanger",
		["cloud"] = "cloud",
		["cloud-arrow-down"] = "cloud-arrow-down",
		["code"] = "code",
		["compact-makeup-brush"] = "compact-makeup-brush",
		["compass"] = "compass",
		["controller-with-cog"] = "controller-with-cog",
		["crop"] = "crop",
		["crosshairs"] = "crosshairs",
		["crosshairs-slash"] = "crosshairs-slash",
		["cube-vertexes"] = "cube-vertexes",
		["curved-rectangle-megaphone"] = "curved-rectangle-megaphone",
		["diagonal-line-pattern"] = "diagonal-line-pattern",
		["diagonal-line-pattern-sticker"] = "diagonal-line-pattern-sticker",
		["diamond-simplified"] = "diamond-simplified",
		["discord"] = "discord",
		["disguise-nose-glasses"] = "disguise-nose-glasses",
		["document-circle-slash"] = "document-circle-slash",
		["document-list-heart"] = "document-list-heart",
		["door-open-arrow-to-bottom-right"] = "door-open-arrow-to-bottom-right",
		["dress"] = "dress",
		["dual-arrows-horizontal"] = "dual-arrows-horizontal",
		["dual-arrows-to-corners"] = "dual-arrows-to-corners",
		["dual-arrows-vertical"] = "dual-arrows-vertical",
		["envelope"] = "envelope",
		["eraser"] = "eraser",
		["eye"] = "eye",
		["eye-slash"] = "eye-slash",
		["eye-with-eyeliner"] = "eye-with-eyeliner",
		["eyebrows"] = "eyebrows",
		["eyelashes"] = "eyelashes",
		["face-winking"] = "face-winking",
		["facebook"] = "facebook",
		["file-box"] = "file-box",
		["fingerprint"] = "fingerprint",
		["flag"] = "flag",
		["flame"] = "flame",
		["folder"] = "folder",
		["fountain-pen-nib"] = "fountain-pen-nib",
		["four-bars-horizontal-center-aligned"] = "four-bars-horizontal-center-aligned",
		["four-bars-horizontal-chevron-left"] = "four-bars-horizontal-chevron-left",
		["four-bars-horizontal-chevron-right"] = "four-bars-horizontal-chevron-right",
		["four-bars-horizontal-justified-aligned"] = "four-bars-horizontal-justified-aligned",
		["four-bars-horizontal-left-aligned"] = "four-bars-horizontal-left-aligned",
		["four-bars-horizontal-right-aligned"] = "four-bars-horizontal-right-aligned",
		["frame-bubble-slash"] = "frame-bubble-slash",
		["frame-bubble-soundwave"] = "frame-bubble-soundwave",
		["frame-camera"] = "frame-camera",
		["frame-camera-center"] = "frame-camera-center",
		["frame-collapsed"] = "frame-collapsed",
		["frame-corners"] = "frame-corners",
		["frame-expanded"] = "frame-expanded",
		["frame-face"] = "frame-face",
		["frame-person-torso"] = "frame-person-torso",
		["frame-record"] = "frame-record",
		["frame-single-bar-horizontal"] = "frame-single-bar-horizontal",
		["frame-soundwave"] = "frame-soundwave",
		["frame-video-camera"] = "frame-video-camera",
		["gear"] = "gear",
		["generic-dpad"] = "generic-dpad",
		["gift-box"] = "gift-box",
		["gift-card"] = "gift-card",
		["glasses"] = "glasses",
		["globe-detailed"] = "globe-detailed",
		["globe-simplified"] = "globe-simplified",
		["globe-simplipfied-speech-bubble"] = "globe-simplipfied-speech-bubble",
		["grid"] = "grid",
		["guilded"] = "guilded",
		["hack-week"] = "hack-week",
		["hammer-code"] = "hammer-code",
		["hand-curved-arrow-left"] = "hand-curved-arrow-left",
		["hand-dual-arrows"] = "hand-dual-arrows",
		["hand-ellipse"] = "hand-ellipse",
		["hand-half-ellipse"] = "hand-half-ellipse",
		["hand-two-arrows-horizontal"] = "hand-two-arrows-horizontal",
		["hashtag"] = "hashtag",
		["hat-fedora"] = "hat-fedora",
		["hat-toque"] = "hat-toque",
		["head-blank"] = "head-blank",
		["head-blush"] = "head-blush",
		["head-female"] = "head-female",
		["head-freckles"] = "head-freckles",
		["head-lips"] = "head-lips",
		["head-male"] = "head-male",
		["headphones"] = "headphones",
		["headphones-arrow-up"] = "headphones-arrow-up",
		["headphones-arrow-up-lock"] = "headphones-arrow-up-lock",
		["headphones-slash"] = "headphones-slash",
		["headphones-x"] = "headphones-x",
		["headphones-x-lock"] = "headphones-x-lock",
		["heart"] = "heart",
		["house"] = "house",
		["image"] = "image",
		["image-stacked"] = "image-stacked",
		["instagram"] = "instagram",
		["jacket"] = "jacket",
		["key"] = "key",
		["key-alt"] = "key-alt",
		["key-apostrophe"] = "key-apostrophe",
		["key-arrow-down"] = "key-arrow-down",
		["key-arrow-right"] = "key-arrow-right",
		["key-arrow-up"] = "key-arrow-up",
		["key-asterisk"] = "key-asterisk",
		["key-backspace"] = "key-backspace",
		["key-caps-lock"] = "key-caps-lock",
		["key-caret"] = "key-caret",
		["key-comma"] = "key-comma",
		["key-command"] = "key-command",
		["key-control"] = "key-control",
		["key-grave-accent"] = "key-grave-accent",
		["key-period"] = "key-period",
		["key-return"] = "key-return",
		["key-shift"] = "key-shift",
		["key-space"] = "key-space",
		["key-tab"] = "key-tab",
		["language-characters"] = "language-characters",
		["leg-left"] = "leg-left",
		["leg-right"] = "leg-right",
		["lightning-bolt"] = "lightning-bolt",
		["linkedin"] = "linkedin",
		["lips"] = "lips",
		["lipstick"] = "lipstick",
		["list-bulleted"] = "list-bulleted",
		["location-pin"] = "location-pin",
		["location-pin-map"] = "location-pin-map",
		["lock-closed"] = "lock-closed",
		["lollipop"] = "lollipop",
		["magnifying-glass"] = "magnifying-glass",
		["magnifying-glass-minus"] = "magnifying-glass-minus",
		["magnifying-glass-plus"] = "magnifying-glass-plus",
		["mascara"] = "mascara",
		["megaphone"] = "megaphone",
		["memory-card"] = "memory-card",
		["messenger"] = "messenger",
		["microphone"] = "microphone",
		["microphone-slash"] = "microphone-slash",
		["microphone-text-box"] = "microphone-text-box",
		["microphone-triangle-exclamation"] = "microphone-triangle-exclamation",
		["minus"] = "minus",
		["minus-small"] = "minus-small",
		["mirror-standing"] = "mirror-standing",
		["moments"] = "moments",
		["moon"] = "moon",
		["mouse-button-left"] = "mouse-button-left",
		["mouse-button-right"] = "mouse-button-right",
		["mouse-scrollwheel"] = "mouse-scrollwheel",
		["music-note"] = "music-note",
		["nebula"] = "nebula",
		["necklace"] = "necklace",
		["nine-dots-grid"] = "nine-dots-grid",
		["ninja"] = "ninja",
		["nose"] = "nose",
		["page"] = "page",
		["paint-brush"] = "paint-brush",
		["paint-bucket"] = "paint-bucket",
		["pants"] = "pants",
		["pants-2d-text"] = "pants-2d-text",
		["paper-airplane"] = "paper-airplane",
		["parrot"] = "parrot",
		["pause-large"] = "pause-large",
		["pause-small"] = "pause-small",
		["pencil"] = "pencil",
		["pencil-square"] = "pencil-square",
		["person"] = "person",
		["person-arrow-from-bottom-right"] = "person-arrow-from-bottom-right",
		["person-check"] = "person-check",
		["person-circle-slash"] = "person-circle-slash",
		["person-climbing"] = "person-climbing",
		["person-clock"] = "person-clock",
		["person-falling"] = "person-falling",
		["person-graduate"] = "person-graduate",
		["person-jumping"] = "person-jumping",
		["person-magnifying-glass"] = "person-magnifying-glass",
		["person-photo-camera"] = "person-photo-camera",
		["person-play"] = "person-play",
		["person-play-clock"] = "person-play-clock",
		["person-plus"] = "person-plus",
		["person-racing"] = "person-racing",
		["person-running"] = "person-running",
		["person-standing"] = "person-standing",
		["person-standing-arrow-reverse"] = "person-standing-arrow-reverse",
		["person-standing-dual-arrows-vertical"] = "person-standing-dual-arrows-vertical",
		["person-standing-gear"] = "person-standing-gear",
		["person-swimming"] = "person-swimming",
		["person-teleport"] = "person-teleport",
		["person-trash-can"] = "person-trash-can",
		["person-walking"] = "person-walking",
		["person-with-smaller-person"] = "person-with-smaller-person",
		["phone"] = "phone",
		["phone-down"] = "phone-down",
		["phone-plus"] = "phone-plus",
		["phone-volume"] = "phone-volume",
		["phone-x"] = "phone-x",
		["photo-camera"] = "photo-camera",
		["photo-camera-face"] = "photo-camera-face",
		["photo-camera-slash"] = "photo-camera-slash",
		["picture-in-picture"] = "picture-in-picture",
		["pig"] = "pig",
		["pin"] = "pin",
		["pin-slash"] = "pin-slash",
		["play-large"] = "play-large",
		["play-small"] = "play-small",
		["plus-large"] = "plus-large",
		["plus-small"] = "plus-small",
		["premium"] = "premium",
		["ps-circle"] = "ps-circle",
		["ps-dpad-down"] = "ps-dpad-down",
		["ps-dpad-left"] = "ps-dpad-left",
		["ps-dpad-right"] = "ps-dpad-right",
		["ps-dpad-up"] = "ps-dpad-up",
		["ps-l1"] = "ps-l1",
		["ps-l2"] = "ps-l2",
		["ps-l3"] = "ps-l3",
		["ps-r1"] = "ps-r1",
		["ps-r2"] = "ps-r2",
		["ps-r3"] = "ps-r3",
		["ps-square"] = "ps-square",
		["ps-stick-left"] = "ps-stick-left",
		["ps-stick-right"] = "ps-stick-right",
		["ps-triagle"] = "ps-triagle",
		["ps-x"] = "ps-x",
		["ps4-options"] = "ps4-options",
		["ps4-share"] = "ps4-share",
		["ps4-touchpad"] = "ps4-touchpad",
		["ps5-options"] = "ps5-options",
		["ps5-share"] = "ps5-share",
		["ps5-touchpad"] = "ps5-touchpad",
		["pumpkin"] = "pumpkin",
		["purse"] = "purse",
		["rectangle-list"] = "rectangle-list",
		["rectangle-numbers-counting"] = "rectangle-numbers-counting",
		["rectangle-person-with-three-horizontal-lines"] = "rectangle-person-with-three-horizontal-lines",
		["robux"] = "robux",
		["rosette-seven-point"] = "rosette-seven-point",
		["rosette-ten-point"] = "rosette-ten-point",
		["seven-point-rosette"] = "seven-point-rosette",
		["shield-check"] = "shield-check",
		["shield-lock"] = "shield-lock",
		["shirt"] = "shirt",
		["shirt-2d-text"] = "shirt-2d-text",
		["shirt-pants"] = "shirt-pants",
		["shoe-left"] = "shoe-left",
		["shoe-right"] = "shoe-right",
		["shopping-basket"] = "shopping-basket",
		["shopping-basket-check"] = "shopping-basket-check",
		["shopping-cart"] = "shopping-cart",
		["shorts"] = "shorts",
		["sidebar"] = "sidebar",
		["signal-exclamation"] = "signal-exclamation",
		["six-dots-two-column-grid"] = "six-dots-two-column-grid",
		["skip-end-large"] = "skip-end-large",
		["skip-end-small"] = "skip-end-small",
		["skip-next-large"] = "skip-next-large",
		["skip-next-small"] = "skip-next-small",
		["skip-previous-large"] = "skip-previous-large",
		["skip-previous-small"] = "skip-previous-small",
		["skip-start-large"] = "skip-start-large",
		["skip-start-small"] = "skip-start-small",
		["smartphone-portrait"] = "smartphone-portrait",
		["speaker"] = "speaker",
		["speaker-slash"] = "speaker-slash",
		["speaker-triangle-exclamation"] = "speaker-triangle-exclamation",
		["speaker-x"] = "speaker-x",
		["speech-bubble-align-center"] = "speech-bubble-align-center",
		["speech-bubble-align-left"] = "speech-bubble-align-left",
		["speech-bubble-exclamation"] = "speech-bubble-exclamation",
		["speech-bubble-round"] = "speech-bubble-round",
		["square-bone"] = "square-bone",
		["square-books"] = "square-books",
		["square-check"] = "square-check",
		["square-code"] = "square-code",
		["square-dashed-person-standing"] = "square-dashed-person-standing",
		["square-dual-arrows-horizontal"] = "square-dual-arrows-horizontal",
		["square-dual-arrows-to-corner"] = "square-dual-arrows-to-corner",
		["square-face-sound"] = "square-face-sound",
		["square-face-waving-hand"] = "square-face-waving-hand",
		["square-face-winking"] = "square-face-winking",
		["square-minus"] = "square-minus",
		["square-person"] = "square-person",
		["squares-grid-plus"] = "squares-grid-plus",
		["squares-grid-qr"] = "squares-grid-qr",
		["stacked-squares-arrow-down-left"] = "stacked-squares-arrow-down-left",
		["stacked-squares-arrow-up-right"] = "stacked-squares-arrow-up-right",
		["stacked-squares-plus"] = "stacked-squares-plus",
		["star"] = "star",
		["stop-large"] = "stop-large",
		["stop-small"] = "stop-small",
		["studio"] = "studio",
		["sun"] = "sun",
		["sweater"] = "sweater",
		["sword"] = "sword",
		["tag-sparkle"] = "tag-sparkle",
		["teletype"] = "teletype",
		["tencent-qq"] = "tencent-qq",
		["text-b-bold"] = "text-b-bold",
		["text-box-microphone"] = "text-box-microphone",
		["text-h-subscript-1"] = "text-h-subscript-1",
		["text-h-subscript-2"] = "text-h-subscript-2",
		["text-h-subscript-3"] = "text-h-subscript-3",
		["text-i-italic"] = "text-i-italic",
		["text-s-strikethrough"] = "text-s-strikethrough",
		["text-u-underline"] = "text-u-underline",
		["text-uppercase-a-lowercase-a"] = "text-uppercase-a-lowercase-a",
		["text-x-subscript-2"] = "text-x-subscript-2",
		["text-x-superscript-2"] = "text-x-superscript-2",
		["three-bars-horizontal"] = "three-bars-horizontal",
		["three-bars-horizontal-chevron-left"] = "three-bars-horizontal-chevron-left",
		["three-bars-horizontal-narrowing"] = "three-bars-horizontal-narrowing",
		["three-bars-horizontal-triangles-vertical"] = "three-bars-horizontal-triangles-vertical",
		["three-bars-vertical-triangles-horizontal"] = "three-bars-vertical-triangles-horizontal",
		["three-chevrons-enlarging-down"] = "three-chevrons-enlarging-down",
		["three-chevrons-enlarging-up"] = "three-chevrons-enlarging-up",
		["three-dots-horizontal"] = "three-dots-horizontal",
		["three-dots-vertical"] = "three-dots-vertical",
		["three-horizontal-bars-wrapping-right"] = "three-horizontal-bars-wrapping-right",
		["three-people"] = "three-people",
		["three-ring-note"] = "three-ring-note",
		["three-sliders-horizontal"] = "three-sliders-horizontal",
		["three-stacked-squares-tilted"] = "three-stacked-squares-tilted",
		["thumb-down"] = "thumb-down",
		["thumb-up"] = "thumb-up",
		["tik-tok"] = "tik-tok",
		["tilt"] = "tilt",
		["torso"] = "torso",
		["trash-can"] = "trash-can",
		["triangle-exclamation"] = "triangle-exclamation",
		["trophy"] = "trophy",
		["tshirt"] = "tshirt",
		["tshirt-2d-text"] = "tshirt-2d-text",
		["tshirt-dual-arrows"] = "tshirt-dual-arrows",
		["twitch"] = "twitch",
		["twitter"] = "twitter",
		["two-arrows-down-and-up"] = "two-arrows-down-and-up",
		["two-arrows-from-center"] = "two-arrows-from-center",
		["two-arrows-left-right"] = "two-arrows-left-right",
		["two-arrows-loop-clockwise"] = "two-arrows-loop-clockwise",
		["two-arrows-loop-clockwise-1"] = "two-arrows-loop-clockwise-1",
		["two-arrows-loop-clockwise-infinity"] = "two-arrows-loop-clockwise-infinity",
		["two-arrows-spin-clockwise"] = "two-arrows-spin-clockwise",
		["two-arrows-spin-clockwise-plus"] = "two-arrows-spin-clockwise-plus",
		["two-arrows-switch-right"] = "two-arrows-switch-right",
		["two-arrows-to-center"] = "two-arrows-to-center",
		["two-folders"] = "two-folders",
		["two-location-pins-connecting-arrow"] = "two-location-pins-connecting-arrow",
		["two-makeup-brushes"] = "two-makeup-brushes",
		["two-people"] = "two-people",
		["two-people-speech-bubble"] = "two-people-speech-bubble",
		["two-stacked-squares"] = "two-stacked-squares",
		["two-switches-horizontal"] = "two-switches-horizontal",
		["verified-backplate"] = "verified-backplate",
		["verified-check"] = "verified-check",
		["verified-mono"] = "verified-mono",
		["video-camera"] = "video-camera",
		["video-camera-arrow-to-bottom-left"] = "video-camera-arrow-to-bottom-left",
		["video-camera-arrow-to-top-right"] = "video-camera-arrow-to-top-right",
		["video-camera-slash"] = "video-camera-slash",
		["video-camera-triangle-exclamation"] = "video-camera-triangle-exclamation",
		["video-camera-x"] = "video-camera-x",
		["wallet"] = "wallet",
		["we-chat"] = "we-chat",
		["whatsapp"] = "whatsapp",
		["x"] = "x",
		["x-small"] = "x-small",
		["xbox-a"] = "xbox-a",
		["xbox-a-pressed"] = "xbox-a-pressed",
		["xbox-a-unpressed"] = "xbox-a-unpressed",
		["xbox-b"] = "xbox-b",
		["xbox-dpad"] = "xbox-dpad",
		["xbox-dpad-down"] = "xbox-dpad-down",
		["xbox-dpad-left"] = "xbox-dpad-left",
		["xbox-dpad-right"] = "xbox-dpad-right",
		["xbox-dpad-up"] = "xbox-dpad-up",
		["xbox-lb"] = "xbox-lb",
		["xbox-lt"] = "xbox-lt",
		["xbox-menu"] = "xbox-menu",
		["xbox-rb"] = "xbox-rb",
		["xbox-rt"] = "xbox-rt",
		["xbox-stick-left"] = "xbox-stick-left",
		["xbox-stick-left-directional"] = "xbox-stick-left-directional",
		["xbox-stick-left-horizontal"] = "xbox-stick-left-horizontal",
		["xbox-stick-left-vertical"] = "xbox-stick-left-vertical",
		["xbox-stick-right"] = "xbox-stick-right",
		["xbox-stick-right-directional"] = "xbox-stick-right-directional",
		["xbox-stick-right-horizontal"] = "xbox-stick-right-horizontal",
		["xbox-stick-right-vertical"] = "xbox-stick-right-vertical",
		["xbox-view"] = "xbox-view",
		["xbox-x"] = "xbox-x",
		["xbox-y"] = "xbox-y",
		["xr-headset"] = "xr-headset",
		["youtube"] = "youtube"
	};
end);

NeverLose.IsMouseOverFrame = LPH_NO_VIRTUALIZE(function(self , Frame)
	if not Frame then
		return;
	end;

	if NeverLose.Global3DRenderMode then
		if Frame.GuiState == Enum.GuiState.Hover or Frame.GuiState == Enum.GuiState.Press then
			return true;
		end;

		return false;
	end;

	local AbsPos: Vector2, AbsSize: Vector2 = Frame.AbsolutePosition, Frame.AbsoluteSize;

	if Mouse.X >= AbsPos.X and Mouse.X <= AbsPos.X + AbsSize.X and Mouse.Y >= AbsPos.Y and Mouse.Y <= AbsPos.Y + AbsSize.Y then
		return true;
	end;
	return
end);

NeverLose.CreateSignal = LPH_NO_VIRTUALIZE(function(self , DefaultValue)
	local __cache = UIInstance.new('BindableEvent');
	local bind = {
		Value = DefaultValue,
		__event = __cache
	};

	function bind:GetValue()
		return bind.Value;
	end;

	function bind:SetValue(f)
		bind.Value = f;

		return __cache:Fire(f);
	end;

	function bind:Connect(f)
		local signal = __cache.Event:Connect(f);

		NeverLose:AddSignal(signal);

		return signal;
	end;

	return bind;
end);

NeverLose.SetIconMode = LPH_NO_VIRTUALIZE(function(self , Label: TextLabel , Icon: string)
	local useBold = string.lower(string.sub(Icon , -5)) == '-bold';

	if useBold then
		Label.Text = Icon:sub(1,-6);
		Label.FontFace = NeverLose.BuiltInBold;
	else
		Label.Text = Icon;
		Label.FontFace = NeverLose.BuiltInRegular;
	end;
end);

function NeverLose:GetIconFont(icon: string)
	local useBold = string.lower(string.sub(icon , -5)) == '-bold';

	if useBold then
		return NeverLose.BuiltInBold;
	end;

	return NeverLose.BuiltInRegular;
end;

function NeverLose:MoreThanHalfY(Value: number)
	return (NeverLose.ScreenGui.AbsoluteSize.Y / 2) < Value
end;

NeverLose.IsStudio = RunService:IsStudio();
NeverLose.IsMobile = UserInputService.TouchEnabled;

NeverLose.CreateInput = LPH_NO_VIRTUALIZE(function(self , Frame , Callback)
	local Button = UIInstance.new('ImageButton',Frame);

	Button.ZIndex = Frame.ZIndex + 10;
	Button.Size = UDim2.fromScale(1,1);
	Button.BackgroundTransparency = 1;
	Button.ImageTransparency = 1;
	Button.Image = "rbxasset://textuers/translateIcon.png";

	if Callback then
		local bth_signal = Button.MouseButton1Click:Connect(Callback);

		return Button , bth_signal;
	end;

	return Button;
end);

NeverLose.PlayAnimate = LPH_NO_VIRTUALIZE(function(Self , Info , Property)
	local Tween = TweenService:Create(Self , Info or TweenInfo.new(0.25) , Property);

	Tween:Play();

	return Tween;
end);

NeverLose.Drag = LPH_NO_VIRTUALIZE(function(InputFrame: Frame, MoveFrame: Frame, Speed : number)
	local dragToggle: boolean = false;
	local dragStart: Vector3 = nil;
	local startPos: UDim2 = nil;
	local Tween = TweenInfo.new(Speed);

	local updateInput = function(input)
		local delta = input.Position - dragStart;
		local position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
			startPos.Y.Scale, startPos.Y.Offset + delta.Y);

		if NeverLose.Global3DRenderMode then
			NeverLose.PlayAnimate(MoveFrame,Tween,{
				Position = UDim2.fromScale(0.5,0.5)
			});
		else
			NeverLose.PlayAnimate(MoveFrame,Tween,{
				Position = position
			});
		end;
	end;

	NeverLose:AddSignal(InputFrame.InputBegan:Connect(function(input)
		if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then 
			dragToggle = true;
			dragStart = input.Position;
			startPos = MoveFrame.Position;

			local input_end;
			input_end = input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragToggle = false;

					input_end:Disconnect();
				end
			end)
		end
	end));

	NeverLose:AddSignal(UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			if dragToggle then
				updateInput(input)
			end
		end
	end));
end);

NeverLose.Rounding = LPH_NO_VIRTUALIZE(function(num, numDecimalPlaces)
	local mult = 10 ^ (numDecimalPlaces or 0);
	return math.floor(num * mult + 0.5) / mult;
end);

NeverLose.ProcessParams = LPH_NO_VIRTUALIZE(function(self , Params , Fixed)
	Params = Params or {};

	local k = Params or {};

	for i,v in next , Fixed do
		k[i] = Params[i] or v;
	end;

	table.clear(Fixed);

	return k;
end);

NeverLose.EnabledBlur = true;
NeverLose.BlurModuleParent = workspace.CurrentCamera;

NeverLose.GetCalculatePosition = LPH_NO_VIRTUALIZE(function(planePos, planeNormal, rayOrigin, rayDirection)
	local n = planeNormal;
	local d = rayDirection;
	local v = rayOrigin - planePos;

	local num = (n.x * v.x) + (n.y * v.y) + (n.z * v.z);
	local den = (n.x * d.x) + (n.y * d.y) + (n.z * d.z);
	local a = -num / den;

	return rayOrigin + (a * rayDirection);
end);

NeverLose.CreateBlurModule = LPH_NO_VIRTUALIZE(function(self , Frame , Signal)
	if not NeverLose.EnabledBlur then
		return NeverLose:AddSignal(UIInstance.new('BindableEvent').Event:Connect(function() return "nl"; end));	
	end;

	local Part = UIInstance.new('Part',NeverLose.BlurModuleParent);
	local DepthOfField = UIInstance.new('DepthOfFieldEffect',innerCloneref(game:GetService('Lighting')));
	local BlockMesh = UIInstance.new("BlockMesh");

	BlockMesh.Parent = Part;

	Part.Material = Enum.Material.Glass;
	Part.Transparency = 1;
	Part.Reflectance = 1;
	Part.CastShadow = false;
	Part.Anchored = true;
	Part.CanCollide = false;
	Part.CanQuery = false;
	Part.CollisionGroup = NeverLose.RandomString();
	Part.Size = Vector3.new(1, 1, 1) * 0.01;
	Part.Color = Color3.fromRGB(0,0,0);

	DepthOfField.Enabled = true;
	DepthOfField.FarIntensity = 0;
	DepthOfField.FocusDistance = 0;
	DepthOfField.InFocusRadius = 1000;
	DepthOfField.NearIntensity = 1;
	DepthOfField.Name = NeverLose.RandomString();

	Part.Name = NeverLose.RandomString();

	local disconnect;

	local UpdateFunction = function()
		local IsWindowActive = Signal:GetValue();

		if IsWindowActive and not NeverLose.Global3DRenderMode then

			NeverLose.PlayAnimate(DepthOfField,TweenInfo.new(0.1),{
				NearIntensity = 1
			})

			NeverLose.PlayAnimate(Part,TweenInfo.new(0.1),{
				Transparency = 0.97,
				Size = Vector3.new(1, 1, 1) * 0.01;
			})

			Part.Parent = NeverLose.BlurModuleParent;
		else
			NeverLose.PlayAnimate(DepthOfField,TweenInfo.new(0.1),{
				NearIntensity = 0
			})

			NeverLose.PlayAnimate(Part,TweenInfo.new(0.1),{
				Size = Vector3.zero,
				Transparency = 1.5,
			})

			Part.Parent = nil;

			return false;
		end;

		if IsWindowActive then
			local corner0 = Frame.AbsolutePosition;
			local corner1 = corner0 + Frame.AbsoluteSize;

			local ray0 = CurrentCamera.ScreenPointToRay(CurrentCamera,corner0.X, corner0.Y, 1);
			local ray1 = CurrentCamera.ScreenPointToRay(CurrentCamera,corner1.X, corner1.Y, 1);

			local planeOrigin = CurrentCamera.CFrame.Position + CurrentCamera.CFrame.LookVector * (0.05 - CurrentCamera.NearPlaneZ);

			local planeNormal = CurrentCamera.CFrame.LookVector;

			local pos0 = NeverLose.GetCalculatePosition(planeOrigin, planeNormal, ray0.Origin, ray0.Direction);
			local pos1 = NeverLose.GetCalculatePosition(planeOrigin, planeNormal, ray1.Origin, ray1.Direction);

			pos0 = CurrentCamera.CFrame:PointToObjectSpace(pos0);
			pos1 = CurrentCamera.CFrame:PointToObjectSpace(pos1);

			local size   = pos1 - pos0;
			local center = (pos0 + pos1) / 2;

			BlockMesh.Offset = center
			BlockMesh.Scale  = size / 0.0101;
			Part.CFrame = CurrentCamera.CFrame;
		end;
		return
	end;

	local rbxsignal = NeverLose:AddSignal(CurrentCamera:GetPropertyChangedSignal('CFrame'):Connect(UpdateFunction))
	local loopThread = NeverLose:AddSignal(UserInputService.InputChanged:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
			pcall(UpdateFunction);
		end;
	end));

	local THREAD = UITask.spawn(function()
		while true do UITask.wait(0.1)
			pcall(UpdateFunction);
		end;
	end);

	disconnect = function()
		rbxsignal:Disconnect();
		loopThread:Disconnect();
		UITask.cancel(THREAD);
		Part:Destroy();
		DepthOfField:Destroy();
	end;

	Frame.Destroying:Connect(disconnect);

	return rbxsignal;
end);

local EmptyFunction = function() end;

function NeverLose:RollingEffect(parent)
	local UIGradient = UIInstance.new("UIGradient")

	UIGradient.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0.00, 0.4), NumberSequenceKeypoint.new(1.00, 0.00)}
	UIGradient.Parent = parent

	return UIGradient;
end;

function NeverLose:CreateShadow(parent , RollingEffect)
	local Shadow = {};

	local UIShadowSafe85 = UIInstance.new("UIStroke")
	local UIShadowSafe65 = UIInstance.new("UIStroke")
	local UIShadowSafe50 = UIInstance.new("UIStroke")
	local UIShadowSafe45 = UIInstance.new("UIStroke")

	UIShadowSafe85.Thickness = 6.000
	UIShadowSafe85.Transparency = 1
	UIShadowSafe85.Parent = parent

	UIShadowSafe65.Thickness = 5.000
	UIShadowSafe65.Transparency = 1
	UIShadowSafe65.Parent = parent

	UIShadowSafe50.Thickness = 4.000
	UIShadowSafe50.Transparency = 1
	UIShadowSafe50.Parent = parent

	UIShadowSafe45.Thickness = 3.000
	UIShadowSafe45.Transparency = 1
	UIShadowSafe45.Parent = parent

	local RollingEffectThread;
	local r1,r2,r3,r4;

	if RollingEffect then
		r1 = NeverLose:RollingEffect(UIShadowSafe85);
		r2 = NeverLose:RollingEffect(UIShadowSafe65);
		r3 = NeverLose:RollingEffect(UIShadowSafe50);
		r4 = NeverLose:RollingEffect(UIShadowSafe45);
	end;

	Shadow.Render = LPH_NO_VIRTUALIZE(function(self , value)
		if RollingEffectThread then
			UITask.cancel(RollingEffectThread);
			RollingEffectThread = nil;
		end;

		if value then
			NeverLose.PlayAnimate(UIShadowSafe85 , SlowyTween , {
				Transparency = 0.900
			})

			NeverLose.PlayAnimate(UIShadowSafe65 , SlowyTween , {
				Transparency = 0.900
			})

			NeverLose.PlayAnimate(UIShadowSafe50 , SlowyTween , {
				Transparency = 0.900
			})

			NeverLose.PlayAnimate(UIShadowSafe45 , SlowyTween , {
				Transparency = 0.900
			})

			if RollingEffect then
				RollingEffectThread = UITask.spawn(function()
					local level = 20;
					while true do UITask.wait(0.025)
						NeverLose.PlayAnimate(r1 , SlowyTween , {
							Rotation = r1.Rotation + level
						});

						NeverLose.PlayAnimate(r2 , SlowyTween , {
							Rotation = r2.Rotation + level
						});

						NeverLose.PlayAnimate(r3 , SlowyTween , {
							Rotation = r3.Rotation + level
						});

						NeverLose.PlayAnimate(r4 , SlowyTween , {
							Rotation = r4.Rotation + level
						});
					end;
				end);
			end;
		else
			NeverLose.PlayAnimate(UIShadowSafe85 , SlowyTween , {
				Transparency = 1
			})

			NeverLose.PlayAnimate(UIShadowSafe65 , SlowyTween , {
				Transparency = 1
			})

			NeverLose.PlayAnimate(UIShadowSafe50 , SlowyTween , {
				Transparency = 1
			})

			NeverLose.PlayAnimate(UIShadowSafe45 , SlowyTween , {
				Transparency = 1
			})
		end;
	end);

	return Shadow;
end;

function NeverLose:CreateOptionWindow(Frame: Frame , Zindex)
	Zindex = Zindex or 9;

	local Window: {[string]: any} = {
		Signal = NeverLose:CreateSignal(false),
	};

	local OptionHandler = UIInstance.new("Frame")
	local UICorner = UIInstance.new("UICorner")
	local UIListLayout = UIInstance.new("UIListLayout")
	local UIStroke = UIInstance.new("UIStroke")
	local shadow = NeverLose:CreateShadow(OptionHandler);

	OptionHandler.Name = NeverLose.RandomString();
	OptionHandler.Parent = NeverLose.ScreenGui
	OptionHandler.AnchorPoint = Vector2.new(0, 0)
	OptionHandler.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
	OptionHandler.BackgroundTransparency = 0.035
	OptionHandler.BorderColor3 = Color3.fromRGB(0, 0, 0)
	OptionHandler.BorderSizePixel = 0
	OptionHandler.ClipsDescendants = true
	OptionHandler.Position = UDim2.new(255,255,255,255)
	OptionHandler.Size = UDim2.new(0, 220, 0, 75)
	OptionHandler.ZIndex = Zindex + 9

	UICorner.CornerRadius = UDim.new(0, 10)
	UICorner.Parent = OptionHandler

	UIListLayout.Parent = OptionHandler
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

	UIStroke.Transparency = 0.650
	UIStroke.Color = Color3.fromRGB(45, 48, 58)
	UIStroke.Parent = OptionHandler

	NeverLose:AddSignal(UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(LPH_NO_VIRTUALIZE(function()
		NeverLose.PlayAnimate(OptionHandler , SlowyTween , {
			Size = UDim2.new(0, 220, 0, UIListLayout.AbsoluteContentSize.Y - 1)
		})
	end)));

	NeverLose:AddSignal(OptionHandler:GetPropertyChangedSignal('BackgroundTransparency'):Connect(LPH_NO_VIRTUALIZE(function()
		if OptionHandler.BackgroundTransparency > 0.9 then
			OptionHandler.Visible = false;
			UIListLayout.Parent = nil;
			OptionHandler.Parent = nil;
		else
			OptionHandler.Visible = true;
			UIListLayout.Parent = OptionHandler

			if NeverLose.Global3DRenderMode then
				OptionHandler.Parent = NeverLose.GlobalSurfaceGui;
			else
				OptionHandler.Parent = NeverLose.ScreenGui;
			end;
		end
	end)));

	local FollowingThread;
	local SetPosition = LPH_NO_VIRTUALIZE(function()
		if NeverLose:MoreThanHalfY(Frame.AbsolutePosition.Y + 65) then
			OptionHandler.AnchorPoint = Vector2.new(0,1)
		else
			OptionHandler.AnchorPoint = Vector2.new(0,0)
		end;

		OptionHandler.Position = UDim2.fromOffset(Frame.AbsolutePosition.X + 18 , Frame.AbsolutePosition.Y + 65);
	end);

	Window.SetRender = LPH_NO_VIRTUALIZE(function(value)
		if FollowingThread then
			UITask.cancel(FollowingThread);
			FollowingThread = nil;
		end;

		if value then
			SetPosition();

			NeverLose.PlayAnimate(OptionHandler , SlowyTween , {
				BackgroundTransparency = 0.035
			})

			NeverLose.PlayAnimate(UIStroke , SlowyTween , {
				Transparency = 0.650
			})

			shadow:Render(true);

			if NeverLose.Global3DRenderMode then
				OptionHandler.Parent = NeverLose.GlobalSurfaceGui;
			else
				OptionHandler.Parent = NeverLose.ScreenGui;
			end;

			FollowingThread = UITask.spawn(function()
				while true do UITask.wait()
					SetPosition();
				end
			end)
		else
			NeverLose.PlayAnimate(OptionHandler , SlowyTween , {
				BackgroundTransparency = 1
			})

			NeverLose.PlayAnimate(UIStroke , SlowyTween , {
				Transparency = 1
			})

			shadow:Render(false);
		end;
	end);

	Window.SetRender(false);
	Window.Signal:Connect(Window.SetRender)

	local Payback = NeverLose:RegisiterItem(OptionHandler , Window.Signal);

	Payback.Winbdow = Window;
	Payback.Root = OptionHandler;
	Payback.Signal = Window.Signal;

	return Payback;
end;

function NeverLose:CreateColorPicker(HandleFrame: Frame)
	local ZIndex = HandleFrame.ZIndex;

	local ColorPickerLib = {};

	local ColorPickerHandler = UIInstance.new("Frame")
	local UICorner = UIInstance.new("UICorner")
	local UIStroke = UIInstance.new("UIStroke")
	local SaViMap = UIInstance.new("ImageLabel")
	local UICorner_2 = UIInstance.new("UICorner")
	local ColorZoneSelection = UIInstance.new("Frame")
	local UICorner_3 = UIInstance.new("UICorner")
	local UIStroke_2 = UIInstance.new("UIStroke")
	local ColorMap = UIInstance.new("Frame")
	local UIGradient = UIInstance.new("UIGradient")
	local UICorner_4 = UIInstance.new("UICorner")
	local ColorMapSelection = UIInstance.new("Frame")
	local UIStroke_3 = UIInstance.new("UIStroke")
	local UICorner_5 = UIInstance.new("UICorner")
	local RGBLabel = UIInstance.new("TextLabel")
	local UICorner_6 = UIInstance.new("UICorner")
	local Shadow = NeverLose:CreateShadow(ColorPickerHandler);

	ColorPickerHandler.Name = NeverLose.RandomString();
	ColorPickerHandler.Parent = NeverLose.ScreenGui
	ColorPickerHandler.AnchorPoint = Vector2.new(0, 0)
	ColorPickerHandler.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
	ColorPickerHandler.BackgroundTransparency = 0.035
	ColorPickerHandler.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorPickerHandler.BorderSizePixel = 0
	ColorPickerHandler.ClipsDescendants = true
	ColorPickerHandler.Position = UDim2.new(255, 0, 255, 20)
	ColorPickerHandler.Size = UDim2.new(0, 200, 0, 240)
	ColorPickerHandler.ZIndex = ZIndex + 125

	NeverLose:AddSignal(ColorPickerHandler:GetPropertyChangedSignal('BackgroundTransparency'):Connect(LPH_NO_VIRTUALIZE(function()
		if ColorPickerHandler.BackgroundTransparency > 0.9 then
			ColorPickerHandler.Visible = false;
			ColorPickerHandler.Parent = nil
		else
			ColorPickerHandler.Visible = true;

			if NeverLose.Global3DRenderMode then
				ColorPickerHandler.Parent = NeverLose.GlobalSurfaceGui;
			else
				ColorPickerHandler.Parent = NeverLose.ScreenGui;
			end;
		end;
	end)));

	UICorner.CornerRadius = UDim.new(0, 10)
	UICorner.Parent = ColorPickerHandler

	UIStroke.Transparency = 0.650
	UIStroke.Color = Color3.fromRGB(45, 48, 58)
	UIStroke.Parent = ColorPickerHandler

	SaViMap.Name = NeverLose.RandomString();
	SaViMap.Parent = ColorPickerHandler
	SaViMap.AnchorPoint = Vector2.new(0.5, 0)
	SaViMap.BackgroundColor3 = Color3.fromRGB(255, 0, 4)
	SaViMap.BorderColor3 = Color3.fromRGB(0, 0, 0)
	SaViMap.BorderSizePixel = 0
	SaViMap.Position = UDim2.new(0.5, 0, 0, 5)
	SaViMap.Size = UDim2.new(0, 185, 0, 185)
	SaViMap.ZIndex = ZIndex + 126
	SaViMap.Image = NeverLose.ImageColorMapping -- UNSAFE IMAGE

	UICorner_2.CornerRadius = UDim.new(0, 5)
	UICorner_2.Parent = SaViMap

	ColorZoneSelection.Name = NeverLose.RandomString();
	ColorZoneSelection.Parent = SaViMap
	ColorZoneSelection.AnchorPoint = Vector2.new(0.5, 0.5)
	ColorZoneSelection.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ColorZoneSelection.BackgroundTransparency = 1.000
	ColorZoneSelection.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorZoneSelection.BorderSizePixel = 0
	ColorZoneSelection.Position = UDim2.new(0.5, 0, 0.5, 0)
	ColorZoneSelection.Size = UDim2.new(0, 10, 0, 10)
	ColorZoneSelection.ZIndex = ZIndex + 127

	UICorner_3.CornerRadius = UDim.new(1, 0)
	UICorner_3.Parent = ColorZoneSelection

	UIStroke_2.Color = Color3.fromRGB(255, 255, 255)
	UIStroke_2.Parent = ColorZoneSelection

	ColorMap.Name = NeverLose.RandomString();
	ColorMap.Parent = ColorPickerHandler
	ColorMap.AnchorPoint = Vector2.new(0.5, 0)
	ColorMap.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ColorMap.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorMap.BorderSizePixel = 0
	ColorMap.Position = UDim2.new(0.5, 0, 0, 200)
	ColorMap.Size = UDim2.new(1, -15, 0, 10)
	ColorMap.ZIndex = ZIndex + 126

	UIGradient.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)), ColorSequenceKeypoint.new(0.10, Color3.fromRGB(255, 153, 0)), ColorSequenceKeypoint.new(0.20, Color3.fromRGB(203, 255, 0)), ColorSequenceKeypoint.new(0.30, Color3.fromRGB(50, 255, 0)), ColorSequenceKeypoint.new(0.40, Color3.fromRGB(0, 255, 102)), ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)), ColorSequenceKeypoint.new(0.60, Color3.fromRGB(0, 101, 255)), ColorSequenceKeypoint.new(0.70, Color3.fromRGB(50, 0, 255)), ColorSequenceKeypoint.new(0.80, Color3.fromRGB(204, 0, 255)), ColorSequenceKeypoint.new(0.90, Color3.fromRGB(255, 0, 153)), ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))}
	UIGradient.Parent = ColorMap

	UICorner_4.CornerRadius = UDim.new(0, 3)
	UICorner_4.Parent = ColorMap

	ColorMapSelection.Name = NeverLose.RandomString();
	ColorMapSelection.Parent = ColorMap
	ColorMapSelection.AnchorPoint = Vector2.new(0.5, 0.5)
	ColorMapSelection.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ColorMapSelection.BackgroundTransparency = 1.000
	ColorMapSelection.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ColorMapSelection.BorderSizePixel = 0
	ColorMapSelection.Position = UDim2.new(0, 0, 0.5, 0)
	ColorMapSelection.Size = UDim2.new(0, 5, 1, 0)
	ColorMapSelection.ZIndex = ZIndex + 126

	UIStroke_3.Thickness = 2.000
	UIStroke_3.Color = Color3.fromRGB(255, 255, 255)
	UIStroke_3.Parent = ColorMapSelection

	UICorner_5.CornerRadius = UDim.new(0, 3)
	UICorner_5.Parent = ColorMapSelection

	RGBLabel.Name = NeverLose.RandomString();
	RGBLabel.Parent = ColorPickerHandler
	RGBLabel.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
	RGBLabel.BackgroundTransparency = 0.750
	RGBLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
	RGBLabel.BorderSizePixel = 0
	RGBLabel.Position = UDim2.new(0, 10, 0, 217)
	RGBLabel.Size = UDim2.new(1, -20, 0, 15)
	RGBLabel.ZIndex = ZIndex + 127
	RGBLabel.Font = Enum.Font.GothamBold
	RGBLabel.Text = "#FFFFFF"
	RGBLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	RGBLabel.TextSize = 12.000
	RGBLabel.TextTransparency = 0.400
	RGBLabel.TextXAlignment = Enum.TextXAlignment.Left

	UICorner_6.CornerRadius = UDim.new(0, 4)
	UICorner_6.Parent = RGBLabel

	ColorPickerLib.SetRender = LPH_NO_VIRTUALIZE(function(value)
		if value then
			ColorPickerHandler.Position = UDim2.new(0,HandleFrame.AbsolutePosition.X + 20 , 0 ,HandleFrame.AbsolutePosition.Y + 75);

			NeverLose.PlayAnimate(ColorPickerHandler,SlowyTween , {
				BackgroundTransparency = 0.035
			})

			NeverLose.PlayAnimate(UIStroke,SlowyTween , {
				Transparency = 0.650
			})

			NeverLose.PlayAnimate(SaViMap,SlowyTween , {
				BackgroundTransparency = 0,
				ImageTransparency = 0
			})

			NeverLose.PlayAnimate(UIStroke_2,SlowyTween , {
				Transparency = 0
			})

			NeverLose.PlayAnimate(ColorMap,SlowyTween , {
				BackgroundTransparency = 0
			})

			NeverLose.PlayAnimate(UIStroke_3,SlowyTween , {
				Transparency = 0
			})

			NeverLose.PlayAnimate(RGBLabel,SlowyTween , {
				BackgroundTransparency = 0.750,
				TextTransparency = 0.400
			})

			Shadow:Render(true)
		else
			NeverLose.PlayAnimate(ColorPickerHandler,SlowyTween , {
				BackgroundTransparency = 1
			})

			NeverLose.PlayAnimate(UIStroke,SlowyTween , {
				Transparency = 1
			})

			NeverLose.PlayAnimate(SaViMap,SlowyTween , {
				BackgroundTransparency = 1,
				ImageTransparency = 1
			})

			NeverLose.PlayAnimate(UIStroke_2,SlowyTween , {
				Transparency = 1
			})

			NeverLose.PlayAnimate(ColorMap,SlowyTween , {
				BackgroundTransparency = 1
			})

			NeverLose.PlayAnimate(UIStroke_3,SlowyTween , {
				Transparency = 1
			})

			NeverLose.PlayAnimate(RGBLabel,SlowyTween , {
				BackgroundTransparency = 1,
				TextTransparency = 1
			})

			Shadow:Render(false)
		end;
	end);

	ColorPickerLib.SetRender(false);
	ColorPickerLib.Root = ColorPickerHandler;
	ColorPickerLib.H = 1;
	ColorPickerLib.S = 1;
	ColorPickerLib.V = 1;
	ColorPickerLib.Callback = EmptyFunction;

	function ColorPickerLib:Update()
		local RealColor = Color3.fromHSV(ColorPickerLib.H , ColorPickerLib.S , ColorPickerLib.V);

		NeverLose.PlayAnimate(ColorZoneSelection,ManualTween,{
			Position = UDim2.fromScale(ColorPickerLib.S , 1 - ColorPickerLib.V)
		});

		NeverLose.PlayAnimate(SaViMap,ManualTween,{
			BackgroundColor3 = Color3.fromHSV(ColorPickerLib.H , 1 , 1)
		});

		NeverLose.PlayAnimate(ColorMapSelection,ManualTween,{
			Position = UDim2.fromScale(ColorPickerLib.H,0.5)
		});

		RGBLabel.Text = "#"..RealColor:ToHex();

		ColorPickerLib.Callback(RealColor);
	end;

	function ColorPickerLib:SetValue(Color)
		if typeof(Color) == 'string' then
			Color = Color3.fromHex(Color);
		end;

		local H , S , V = Color:ToHSV();

		ColorPickerLib.H = H;
		ColorPickerLib.S = S;
		ColorPickerLib.V = V;

		ColorPickerLib:Update();
	end;

	ColorPickerLib.IsHold = false;

	NeverLose:AddSignal(ColorPickerHandler.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			ColorPickerLib.IsHold = true;
		end;
	end));

	NeverLose:AddSignal(ColorPickerHandler.InputEnded:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			ColorPickerLib.IsHold = false;
		end;
	end));

	NeverLose:AddSignal(ColorMap.InputBegan:Connect(LPH_NO_VIRTUALIZE(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			ColorPickerLib.IsHold = true;

			while (UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or ColorPickerLib.IsHold) do UITask.wait()
				local ColorY = ColorMap.AbsolutePosition.X
				local ColorYM = ColorY + ColorMap.AbsoluteSize.X;
				local Value = math.clamp(Mouse.X, ColorY, ColorYM)
				local Code = ((Value - ColorY) / (ColorYM - ColorY));

				ColorPickerLib.H = Code;
				ColorPickerLib:Update();
			end;
		end;
	end)));

	NeverLose:AddSignal(SaViMap.InputBegan:Connect(LPH_NO_VIRTUALIZE(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			ColorPickerLib.IsHold = true;

			while (UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) or ColorPickerLib.IsHold) do UITask.wait();
				local PosX = SaViMap.AbsolutePosition.X;
				local ScaleX = PosX + SaViMap.AbsoluteSize.X;
				local Value, PosY = math.clamp(Mouse.X, PosX, ScaleX), SaViMap.AbsolutePosition.Y;
				local ScaleY = PosY + SaViMap.AbsoluteSize.Y;
				local Vals = math.clamp(Mouse.Y, PosY, ScaleY);

				ColorPickerLib.S = (Value - PosX) / (ScaleX - PosX);
				ColorPickerLib.V = (1 - ((Vals - PosY) / (ScaleY - PosY)));
				ColorPickerLib:Update();
			end
		end
	end)));

	return ColorPickerLib;
end;

NeverLose.KeyEnum = {
	One = '1',
	Two = '2',
	Three = '3',
	Four = '4',
	Five = '5',
	Six = '6',
	Seven = '7',
	Eight = '8',
	Nine = '9',
	Zero = '0',
	['Minus'] = "-",
	['Plus'] = "+",
	BackSlash = "\\",
	Slash = "/",
	Period = '.',
	Semicolon = ';',
	Colon = ":",
	LeftControl = "LCtrl",
	RightControl = "RCtrl",
	LeftShift = "LShift",
	RightShift = "RShift",
	Return = "Enter",
	LeftBracket = "[",
	RightBracket = "]",
	Quote = "'",
	Comma = ",",
	Equals = "=",
	LeftSuper = "Super",
	RightSuper = "Super",
	LeftAlt = "LAlt",
	RightAlt = "RAlt",
	Escape = "Esc",
};

NeverLose.EnumReverse = {};

for i,v in next , NeverLose.KeyEnum do
	NeverLose.EnumReverse[v] = i;
end;

function NeverLose:KeyCodeToStr(K: EnumItem | string)
	if typeof(K) == 'string' then
		if NeverLose.KeyEnum[K] then
			return NeverLose.KeyEnum[K];
		end;

		return K;
	end;

	return (NeverLose.KeyEnum[K.Name] or K.Name);
end;

function NeverLose:StrToKeyCode(str: string)
	if NeverLose.EnumReverse[str] then
		return Enum.KeyCode[NeverLose.EnumReverse[str]];
	end;

	return Enum.KeyCode[str];
end;

function NeverLose:RegisiterHandler(Handler: Frame , Signal)
	local handle = {};
	local ZINdex = Handler.ZIndex;

	function handle:AddToggle(Config)
		Config = NeverLose:ProcessParams(Config , {
			Default = false,
			Flag = nil,
			Callback = EmptyFunction,
		});

		local Toggle = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local Circle = UIInstance.new("Frame")
		local UICorner_2 = UIInstance.new("UICorner")

		Toggle.Name = NeverLose.RandomString();
		Toggle.Parent = Handler
		Toggle.BackgroundColor3 = Color3.fromRGB(10, 13, 21)
		Toggle.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Toggle.BorderSizePixel = 0
		Toggle.ClipsDescendants = true
		Toggle.Size = UDim2.new(0, 30, 0, 18)
		Toggle.ZIndex = ZINdex + 13
		Toggle.LayoutOrder = -(#Handler:GetChildren() + 5);

		UICorner.CornerRadius = UDim.new(1, 0)
		UICorner.Parent = Toggle

		Circle.Name = NeverLose.RandomString();
		Circle.Parent = Toggle
		Circle.AnchorPoint = Vector2.new(0.5, 0.5)
		Circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Circle.BackgroundTransparency = 0.500
		Circle.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Circle.BorderSizePixel = 0
		Circle.Position = UDim2.new(0.300000012, 0, 0.5, 0)
		Circle.Size = UDim2.new(0, 16, 0, 16)
		Circle.ZIndex = ZINdex + 14

		UICorner_2.CornerRadius = UDim.new(1, 0)
		UICorner_2.Parent = Circle

		local ToggleLib = {
			Root = Toggle	
		};

		ToggleLib.SetUI = LPH_NO_VIRTUALIZE(function(value)
			if value then
				NeverLose.PlayAnimate(Toggle,SlowyTween,{
					BackgroundTransparency = 0,
					BackgroundColor3 = NeverLose.AccentColor
				})

				NeverLose.PlayAnimate(Circle,SlowyTween,{
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0,
					Position = UDim2.new(0.7, 0, 0.5, 0)
				})
			else
				NeverLose.PlayAnimate(Toggle,SlowyTween,{
					BackgroundTransparency = 0,
					BackgroundColor3 = Color3.fromRGB(10, 13, 21)
				})

				NeverLose.PlayAnimate(Circle,SlowyTween,{
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 0.500,
					Position = UDim2.new(0.300000012, 0, 0.5, 0)
				})
			end;
		end);

		ToggleLib.SetVisible = LPH_NO_VIRTUALIZE(function(value)
			if value then
				ToggleLib.SetUI(Config.Default);
			else
				NeverLose.PlayAnimate(Toggle,SlowyTween,{
					BackgroundTransparency = 1,
					BackgroundColor3 = Color3.fromRGB(10, 13, 21)
				})

				NeverLose.PlayAnimate(Circle,SlowyTween,{
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.new(0.300000012, 0, 0.5, 0)
				})
			end;
		end);

		ToggleLib.SetUI(Config.Default);
		ToggleLib.SetVisible(Signal:GetValue());

		NeverLose:CreateInput(Toggle , LPH_NO_VIRTUALIZE(function()
			Config.Default = not Config.Default;

			ToggleLib.SetUI(Config.Default);

			Config.Callback(Config.Default)
		end))

		ToggleLib.Signal = Signal:Connect(ToggleLib.SetVisible);

		function ToggleLib:GetValue()
			return Config.Default;
		end;

		function ToggleLib:SetValue(v)
			Config.Default = v;

			if Signal:GetValue() then
				ToggleLib.SetUI(Config.Default);
			end;

			Config.Callback(Config.Default)
		end;

		if Config.Flag then
			NeverLose.Flags[Config.Flag] = ToggleLib;
		end;

		return ToggleLib;
	end;

	function handle:AddSlider(Config)
		Config = NeverLose:ProcessParams(Config , {
			Default = 50,
			Min = 0,
			Max = 10,
			Type = "",
			Rounding = 0,
			Nums = {},
			Flag = nil,
			Size = 125,
			Callback = EmptyFunction,
		});

		local SliderLib = {};

		SliderLib.GetSize = LPH_NO_VIRTUALIZE(function()
			return (Config.Default - Config.Min) / (Config.Max - Config.Min);
		end);

		local FullNumSize = TextService:GetTextSize(string.rep("0",(Config.Rounding + #tostring(Config.Max))+1)..tostring(Config.Type),10,Enum.Font.GothamMedium,Vector2.new(math.huge,math.huge));

		SliderLib.MaximumSize = FullNumSize.X;

		if Config.Nums then
			local nszie = 0;

			for i,ns in next , Config.Nums do
				local size = TextService:GetTextSize(string.rep("m",string.len(tostring(ns))),10,Enum.Font.GothamMedium,Vector2.new(math.huge,math.huge));

				if nszie < size.X then
					nszie = size.X;
				end
			end;

			if SliderLib.MaximumSize < nszie then
				SliderLib.MaximumSize = nszie;
			end;
		end;

		local Slider = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local ValueFrame = UIInstance.new("Frame")
		local UICorner_2 = UIInstance.new("UICorner")
		local UIStroke = UIInstance.new("UIStroke")
		local ValueLabel = UIInstance.new("TextBox")
		local SlideMain = UIInstance.new("Frame")
		local SlideFrame = UIInstance.new("Frame")
		local UICorner_3 = UIInstance.new("UICorner")
		local SlideMoving = UIInstance.new("Frame")
		local UICorner_4 = UIInstance.new("UICorner")
		local Frame = UIInstance.new("Frame")
		local UICorner_5 = UIInstance.new("UICorner")
		local boxSize = 2;

		Slider.Name = NeverLose.RandomString();
		Slider.Parent = Handler
		Slider.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
		Slider.BackgroundTransparency = 1.000
		Slider.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Slider.BorderSizePixel = 0
		Slider.ClipsDescendants = false
		Slider.Size = UDim2.new(0, Config.Size, 0, 18)
		Slider.ZIndex = ZINdex + 13
		Slider.LayoutOrder = -(#Handler:GetChildren() + 5);

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = Slider

		ValueFrame.Name = NeverLose.RandomString();
		ValueFrame.Parent = Slider
		ValueFrame.AnchorPoint = Vector2.new(1, 0)
		ValueFrame.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
		ValueFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ValueFrame.BorderSizePixel = 0
		ValueFrame.ClipsDescendants = true
		ValueFrame.Position = UDim2.new(1, 0, 0, 0)
		ValueFrame.Size = UDim2.new(0, SliderLib.MaximumSize + boxSize, 0, 18)
		ValueFrame.ZIndex = ZINdex + 13

		UICorner_2.CornerRadius = UDim.new(0, 4)
		UICorner_2.Parent = ValueFrame

		UIStroke.Transparency = 0.650
		UIStroke.Color = Color3.fromRGB(45, 48, 58)
		UIStroke.Parent = ValueFrame

		ValueLabel.Name = NeverLose.RandomString();
		ValueLabel.Parent = ValueFrame
		ValueLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		ValueLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ValueLabel.BackgroundTransparency = 1.000
		ValueLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ValueLabel.BorderSizePixel = 0
		ValueLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		ValueLabel.Size = UDim2.new(1, 0, 1, 0)
		ValueLabel.ZIndex = ZINdex + 14
		ValueLabel.Font = Enum.Font.GothamMedium
		ValueLabel.Text = tostring(Config.Default)..tostring(Config.Type);
		ValueLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		ValueLabel.TextSize = 10.000
		ValueLabel.ClearTextOnFocus = false;
		ValueLabel.TextTransparency = 0.350

		SlideMain.Name = NeverLose.RandomString();
		SlideMain.Parent = Slider
		SlideMain.AnchorPoint = Vector2.new(0, 0.5)
		SlideMain.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		SlideMain.BackgroundTransparency = 1.000
		SlideMain.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SlideMain.BorderSizePixel = 0
		SlideMain.Position = UDim2.new(0, 0, 0.5, 0)
		SlideMain.Size = UDim2.new(1, -((SliderLib.MaximumSize + 11)), 0, 18)
		SlideMain.ZIndex = ZINdex + 13

		SlideFrame.Name = NeverLose.RandomString();
		SlideFrame.Parent = SlideMain
		SlideFrame.AnchorPoint = Vector2.new(0, 0.5)
		SlideFrame.BackgroundColor3 = Color3.fromRGB(30, 29, 36)
		SlideFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SlideFrame.BorderSizePixel = 0
		SlideFrame.Position = UDim2.new(0, 0, 0.5, 0)
		SlideFrame.Size = UDim2.new(1, 0, 0, 5)
		SlideFrame.ZIndex = ZINdex + 13

		UICorner_3.CornerRadius = UDim.new(1, 0)
		UICorner_3.Parent = SlideFrame

		SlideMoving.Name = NeverLose.RandomString();
		SlideMoving.Parent = SlideFrame
		SlideMoving.BackgroundColor3 = NeverLose.AccentColor
		SlideMoving.BorderColor3 = Color3.fromRGB(0, 0, 0)
		SlideMoving.BorderSizePixel = 0
		SlideMoving.Size = UDim2.new(SliderLib.GetSize(), 0, 1, 0)
		SlideMoving.ZIndex = ZINdex + 14

		UICorner_4.CornerRadius = UDim.new(1, 0)
		UICorner_4.Parent = SlideMoving

		Frame.Parent = SlideMoving
		Frame.AnchorPoint = Vector2.new(1, 0.5)
		Frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Frame.BorderSizePixel = 0
		Frame.Position = UDim2.new(1, 5, 0.5, 0)
		Frame.Size = UDim2.new(0, 10, 0, 10)
		Frame.ZIndex = ZINdex + 15

		UICorner_5.CornerRadius = UDim.new(1, 0)
		UICorner_5.Parent = Frame

		local LoadText = LPH_NO_VIRTUALIZE(function()
			if Config.Nums[Config.Default] then
				ValueLabel.Text = Config.Nums[Config.Default]

			else
				ValueLabel.Text = tostring(Config.Default)..tostring(Config.Type);

			end;
		end);

		ValueLabel.FocusLost:Connect(LPH_NO_VIRTUALIZE(function()
			local OutVal = NeverLose:ParseInput(ValueLabel.Text , true);
			if OutVal then
				local rx = math.clamp(OutVal , Config.Min , Config.Max);
				local Value = NeverLose.Rounding(rx,Config.Rounding);

				if Value then
					Config.Default = Value;

					TweenService:Create(SlideMoving , ManualTween ,{
						Size = UDim2.new(SliderLib.GetSize(), 0, 1, 0)
					}):Play();

					LoadText();

					Config.Callback(Config.Default)
				else
					LoadText();
				end;

			else
				LoadText()
			end;
		end));

		SliderLib.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				NeverLose.PlayAnimate(ValueFrame,SlowyTween,{
					BackgroundTransparency = 0,
					Size = UDim2.new(0, SliderLib.MaximumSize + boxSize, 0, 18)
				});

				NeverLose.PlayAnimate(UIStroke,SlowyTween,{
					Transparency = 0.650
				});

				NeverLose.PlayAnimate(ValueLabel,SlowyTween,{
					TextTransparency = 0.350
				});

				NeverLose.PlayAnimate(SlideFrame,SlowyTween,{
					BackgroundTransparency = 0
				});

				NeverLose.PlayAnimate(SlideMoving,SlowyTween,{
					BackgroundTransparency = 0,
					Size = UDim2.new(SliderLib.GetSize(), 0, 1, 0)
				});

				NeverLose.PlayAnimate(Frame,SlowyTween,{
					BackgroundTransparency = 0
				});
			else
				NeverLose.PlayAnimate(ValueFrame,SlowyTween,{
					BackgroundTransparency = 1,
				});

				NeverLose.PlayAnimate(UIStroke,SlowyTween,{
					Transparency = 1
				});

				NeverLose.PlayAnimate(ValueLabel,SlowyTween,{
					TextTransparency = 1
				});

				NeverLose.PlayAnimate(SlideFrame,SlowyTween,{
					BackgroundTransparency = 1
				});

				NeverLose.PlayAnimate(SlideMoving,SlowyTween,{
					BackgroundTransparency = 1,
					Size = UDim2.new(0, 0, 1, 0)
				});

				NeverLose.PlayAnimate(Frame,SlowyTween,{
					BackgroundTransparency = 1
				});
			end;
		end);

		SliderLib.SetRender(Signal:GetValue());
		SliderLib.Signal = Signal:Connect(SliderLib.SetRender);

		local Update = function(Input)
			local SizeScale = math.clamp((((Input.Position.X) - SlideMain.AbsolutePosition.X) / SlideMain.AbsoluteSize.X), 0, 1);
			local Main = ((Config.Max - Config.Min) * SizeScale) + Config.Min;
			local Value = NeverLose.Rounding(Main,Config.Rounding);
			local _PositionX = UDim2.fromScale(SizeScale, 1);
			local _Size = ((Value - Config.Min) / (Config.Max - Config.Min)) + 0.02;

			Config.Default = Value;

			TweenService:Create(SlideMoving , ManualTween ,{
				Size = UDim2.new(SliderLib.GetSize(), 0, 1, 0)
			}):Play();

			LoadText()


			Config.Callback(Value)
		end;

		local IsHold = false;

		do
			SlideMain.InputBegan:Connect(LPH_NO_VIRTUALIZE(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
					IsHold = true
					Update(Input)
				end
			end))

			SlideMain.InputEnded:Connect(LPH_NO_VIRTUALIZE(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
					if UserInputService.TouchEnabled then
						if not NeverLose:IsMouseOverFrame(SlideMain) then
							IsHold = false
						end;
					else
						IsHold = false
					end;
				end
			end))

			NeverLose:AddSignal(UserInputService.InputChanged:Connect(LPH_NO_VIRTUALIZE(function(Input)
				if IsHold then
					if (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)  then
						if UserInputService.TouchEnabled then
							if not NeverLose:IsMouseOverFrame(SlideMain) then
								IsHold = false
							else
								Update(Input)
							end;
						else
							Update(Input)
						end;
					end;
				end;
			end)));
		end;

		function SliderLib:GetValue()
			return Config.Default;
		end;

		function SliderLib:SetValue(v)
			Config.Default = v;

			if Signal:GetValue() then
				NeverLose.PlayAnimate(SlideMoving,SlowyTween,{
					BackgroundTransparency = 0,
					Size = UDim2.new(SliderLib.GetSize(), 0, 1, 0)
				});
			end;

			LoadText()

			Config.Callback(Config.Default);
		end;

		if Config.Flag then
			NeverLose.Flags[Config.Flag] = SliderLib;
		end;

		return SliderLib;
	end;

	function handle:AddOption(GearIcon)
		local Option = UIInstance.new("Frame")
		local Icon = UIInstance.new("TextLabel")
		local UICorner = UIInstance.new("UICorner")

		Option.Name = NeverLose.RandomString();
		Option.Parent = Handler
		Option.BackgroundColor3 = Color3.fromRGB(39, 40, 49)
		Option.BackgroundTransparency = 1.000
		Option.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Option.BorderSizePixel = 0
		Option.ClipsDescendants = true
		Option.Size = UDim2.new(0, 20, 0, 18)
		Option.ZIndex = ZINdex + 13
		Option.LayoutOrder = -(#Handler:GetChildren() + 5);

		Icon.Name = NeverLose.RandomString();
		Icon.Parent = Option
		Icon.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Icon.BackgroundTransparency = 1.000
		Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Icon.BorderSizePixel = 0
		Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
		Icon.Size = UDim2.new(1, 0, 1, 0)
		Icon.ZIndex = ZINdex + 14
		Icon.FontFace = NeverLose.BuiltInBold
		Icon.Text = (GearIcon == 1 and 'gear') or (GearIcon == 2 and 'chevron-large-right') or "three-dots-horizontal";
		Icon.TextColor3 = Color3.fromRGB(223, 223, 223)
		Icon.TextSize = 16.000
		Icon.TextTransparency = 0.400
		Icon.TextWrapped = true

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = Option

		local Window = NeverLose:CreateOptionWindow(Option , ZINdex + 13);
		local reciveSignal;

		Window.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				NeverLose.PlayAnimate(Icon , SlowyTween , {
					TextTransparency = 0.400
				})
			else
				NeverLose.PlayAnimate(Icon , SlowyTween , {
					TextTransparency = 1
				})
			end;
		end);

		Window.SetRender(Signal:GetValue());
		Signal:Connect(Window.SetRender);

		local bthg = NeverLose:CreateInput(Option , LPH_NO_VIRTUALIZE(function()
			if reciveSignal then
				reciveSignal:Disconnect();
				reciveSignal = nil;	
			end;

			Window.Signal:SetValue(true);

			reciveSignal = UserInputService.InputBegan:Connect(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
					if not NeverLose:IsMouseOverFrame(Window.Root) and not NeverLose:IsMouseOverFrame(Option) then
						if reciveSignal then
							reciveSignal:Disconnect();
							reciveSignal = nil;	
						end;

						Window.Signal:SetValue(false);
					end
				end
			end)
		end));

		NeverLose:AddSignal(bthg.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(Option , SlowyTween , {
				BackgroundTransparency = 0.5
			})

			NeverLose.PlayAnimate(Icon , SlowyTween , {
				TextTransparency = 0.25
			})
		end)));

		NeverLose:AddSignal(bthg.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(Option , SlowyTween , {
				BackgroundTransparency = 1.000
			})

			NeverLose.PlayAnimate(Icon , SlowyTween , {
				TextTransparency = 0.400
			})
		end)));

		return Window;
	end;

	function handle:AddColorPicker(Config)
		Config = NeverLose:ProcessParams(Config , {
			Default = Color3.fromRGB(255, 255, 255),
			Callback  = EmptyFunction,
		});

		if typeof(Config.Default) == 'string' then
			Config.Default = Color3.fromHex((Config.Default:gsub('#','')));
		end;

		local ColorPickerLib = {};
		local ColorPicker = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local UIStroke = UIInstance.new("UIStroke")
		local ImageLabel = UIInstance.new("ImageLabel")
		local UICorner_2 = UIInstance.new("UICorner")

		ColorPicker.Name = NeverLose.RandomString();
		ColorPicker.Parent = Handler
		ColorPicker.BackgroundColor3 = Config.Default;
		ColorPicker.BackgroundTransparency = 0
		ColorPicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ColorPicker.BorderSizePixel = 0
		ColorPicker.ClipsDescendants = true
		ColorPicker.Size = UDim2.new(0, 18, 0, 18)
		ColorPicker.ZIndex = ZINdex + 13
		ColorPicker.LayoutOrder = -(#Handler:GetChildren() + 5);

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = ColorPicker

		UIStroke.Transparency = 0.650
		UIStroke.Color = Color3.fromRGB(45, 48, 58)
		UIStroke.Parent = ColorPicker

		ImageLabel.Parent = ColorPicker
		ImageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ImageLabel.BorderSizePixel = 0
		ImageLabel.Size = UDim2.new(1, 0, 1, 0)
		ImageLabel.ZIndex = ZINdex + 11
		ImageLabel.Image = "rbxasset://textures/meshPartFallback.png"
		ImageLabel.ImageTransparency = 0.9
		ImageLabel.BackgroundTransparency = 1;
		ImageLabel.ScaleType = Enum.ScaleType.Crop

		UICorner_2.CornerRadius = UDim.new(0, 4)
		UICorner_2.Parent = ImageLabel

		local BackendM = NeverLose:CreateColorPicker(ColorPicker);

		BackendM:SetValue(Config.Default)
		BackendM.Callback = function(color)
			ColorPicker.BackgroundColor3 = color;
			Config.Default = color;
			Config.Callback(Config.Default);
		end;

		local signal;
		NeverLose:CreateInput(ColorPicker , LPH_NO_VIRTUALIZE(function()
			if signal then
				signal:Disconnect();
				signal = nil;
			end;

			BackendM.SetRender(true);

			signal = UserInputService.InputBegan:Connect(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
					if not NeverLose:IsMouseOverFrame(ColorPicker) and not NeverLose:IsMouseOverFrame(BackendM.Root) then
						if signal then
							signal:Disconnect();
							signal = nil;
						end;

						BackendM.SetRender(false);
					end;
				end;
			end)
		end));

		ColorPickerLib.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				NeverLose.PlayAnimate(ColorPicker , SlowyTween , {
					BackgroundTransparency = 0
				})

				NeverLose.PlayAnimate(UIStroke , SlowyTween , {
					Transparency = 0.650
				})

				NeverLose.PlayAnimate(ImageLabel , SlowyTween , {
					ImageTransparency = 0.9
				})
			else
				NeverLose.PlayAnimate(ColorPicker , SlowyTween , {
					BackgroundTransparency = 1
				})

				NeverLose.PlayAnimate(UIStroke , SlowyTween , {
					Transparency = 1
				})

				NeverLose.PlayAnimate(ImageLabel , SlowyTween , {
					ImageTransparency = 1
				})
			end;
		end);

		ColorPickerLib.SetRender(Signal:GetValue());
		Signal:Connect(ColorPickerLib.SetRender);

		function ColorPickerLib:GetValue()
			return Config.Default;
		end;

		function ColorPickerLib:SetValue(v)
			Config.Default = v;
			BackendM:SetValue(Config.Default)
		end;

		if Config.Flag then
			NeverLose.Flags[Config.Flag] = ColorPickerLib;
		end;

		return ColorPickerLib;
	end;

	function handle:AddKeybind(Config)
		Config = NeverLose:ProcessParams(Config,{
			Default = nil,
			Blacklist = {},
			Callback = EmptyFunction,
			Flag = nil
		});

		local KeybindLib = {};

		local Keybind = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local UIStroke = UIInstance.new("UIStroke")
		local ValueLabel = UIInstance.new("TextLabel")

		Keybind.Name = NeverLose.RandomString();
		Keybind.Parent = Handler
		Keybind.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
		Keybind.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Keybind.BorderSizePixel = 0
		Keybind.ClipsDescendants = true
		Keybind.Size = UDim2.new(0, 45, 0, 18)
		Keybind.ZIndex = ZINdex + 13
		Keybind.LayoutOrder = -(#Handler:GetChildren() + 5);

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = Keybind

		UIStroke.Transparency = 0.650
		UIStroke.Color = Color3.fromRGB(45, 48, 58)
		UIStroke.Parent = Keybind

		ValueLabel.Name = NeverLose.RandomString();
		ValueLabel.Parent = Keybind
		ValueLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		ValueLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ValueLabel.BackgroundTransparency = 1.000
		ValueLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ValueLabel.BorderSizePixel = 0
		ValueLabel.ClipsDescendants = true
		ValueLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		ValueLabel.Size = UDim2.new(1, 0, 1, 0)
		ValueLabel.ZIndex = ZINdex + 14
		ValueLabel.Font = Enum.Font.GothamMedium
		ValueLabel.Text = NeverLose:KeyCodeToStr(Config.Default or "None")
		ValueLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		ValueLabel.TextSize = 10.000
		ValueLabel.TextTransparency = 0.500

		KeybindLib.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				NeverLose.PlayAnimate(Keybind,SlowyTween, {
					BackgroundTransparency = 0
				})

				NeverLose.PlayAnimate(UIStroke,SlowyTween, {
					Transparency = 0.650
				})

				NeverLose.PlayAnimate(ValueLabel,SlowyTween, {
					TextTransparency = 0.500
				})
			else
				NeverLose.PlayAnimate(Keybind,SlowyTween, {
					BackgroundTransparency = 1
				})

				NeverLose.PlayAnimate(UIStroke,SlowyTween, {
					Transparency = 1
				})

				NeverLose.PlayAnimate(ValueLabel,SlowyTween, {
					TextTransparency = 1
				})
			end;
		end);

		function KeybindLib:Update()
			local size = TextService:GetTextSize(ValueLabel.Text,ValueLabel.TextSize,ValueLabel.Font,Vector2.new(math.huge,math.huge));

			NeverLose.PlayAnimate(Keybind , SlowyTween , {
				Size = UDim2.new(0, size.X + 7, 0, 18)
			})
		end;

		local IsBlacklist = LPH_NO_VIRTUALIZE(function(v)
			return Config.Blacklist and (Config.Blacklist[v] or table.find(Config.Blacklist,v))
		end);

		KeybindLib:Update()

		KeybindLib.SetRender(Signal:GetValue());
		Signal:Connect(KeybindLib.SetRender);

		local captureConnection
        function KeybindLib:CancelCapture()
            if captureConnection then captureConnection:Disconnect(); captureConnection = nil end
            if NeverLose.CapturingKey == self then NeverLose.CapturingKey = nil end
            ValueLabel.Text = NeverLose:KeyCodeToStr(Config.Default or "None")
            self:Update()
        end
        function KeybindLib:BeginCapture()
            if NeverLose.CapturingKey then NeverLose.CapturingKey:CancelCapture() end
            NeverLose.CapturingKey = self
            ValueLabel.Text = "..."
            self:Update()
            captureConnection = NeverLose:AddSignal(UserInputService.InputBegan:Connect(function(input)
                if input.KeyCode == Enum.KeyCode.Escape then
                    NeverLose.CapturedInput = input
                    self:CancelCapture()
                    return
                end
                local selected
                if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then selected = "None"
                elseif input.KeyCode ~= Enum.KeyCode.Unknown and not IsBlacklist(input.KeyCode) and not IsBlacklist(input.KeyCode.Name) then selected = input.KeyCode.Name
                elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not IsBlacklist("M1B") then selected = "M1B"
                elseif input.UserInputType == Enum.UserInputType.MouseButton2 and not IsBlacklist("M2B") then selected = "M2B" end
                if not selected then return end
                NeverLose.CapturedInput = input
                self:CancelCapture()
                self:SetValue(selected)
            end))
        end
        NeverLose:CreateInput(Keybind, function() KeybindLib:BeginCapture() end)

		function KeybindLib:GetValue()
			return Config.Default;
		end;

		function KeybindLib:SetValue(v)
			Config.Default = v;
			ValueLabel.Text = NeverLose:KeyCodeToStr(v);
			KeybindLib:Update();
			Config.Callback(Config.Default);
		end;

		if Config.Flag then
			NeverLose.Flags[Config.Flag] = KeybindLib;
		end;

		return KeybindLib;
	end;

	function handle:AddTextInput(Config)
		Config = NeverLose:ProcessParams(Config , {
			Default = "",
			Placeholder = "Placeholder",
			Callback = print,
			Flag = nil,
			Size = 100,
			Numeric = false,
		});

		local TextBoxLib = {};

		local TextInput = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local UIStroke = UIInstance.new("UIStroke")
		local TextBox = UIInstance.new("TextBox")

		TextInput.Name = NeverLose.RandomString();
		TextInput.Parent = Handler
		TextInput.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
		TextInput.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextInput.BorderSizePixel = 0
		TextInput.ClipsDescendants = true
		TextInput.Size = UDim2.new(0, Config.Size, 0, 18)
		TextInput.ZIndex = ZINdex + 13
		TextInput.LayoutOrder = -(#Handler:GetChildren() + 5);

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = TextInput

		UIStroke.Transparency = 0.650
		UIStroke.Color = Color3.fromRGB(45, 48, 58)
		UIStroke.Parent = TextInput

		TextBox.Parent = TextInput
		TextBox.AnchorPoint = Vector2.new(0, 0.5)
		TextBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TextBox.BackgroundTransparency = 1.000
		TextBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextBox.BorderSizePixel = 0
		TextBox.Position = UDim2.new(0, 5, 0.5, 0)
		TextBox.Size = UDim2.new(1, -5, 0, 17)
		TextBox.ZIndex = ZINdex + 14
		TextBox.ClearTextOnFocus = false
		TextBox.Font = Enum.Font.GothamMedium
		TextBox.PlaceholderText = Config.Placeholder
		TextBox.Text = tostring(Config.Default)
		TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
		TextBox.TextSize = 11.000
		TextBox.TextTransparency = 0.350
		TextBox.TextXAlignment = Enum.TextXAlignment.Left

		TextBoxLib.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				NeverLose.PlayAnimate(TextInput , SlowyTween ,{
					BackgroundTransparency = 0
				})	

				NeverLose.PlayAnimate(UIStroke , SlowyTween ,{
					Transparency = 0.650
				})	

				NeverLose.PlayAnimate(TextBox , SlowyTween ,{
					TextTransparency = 0.350
				})	
			else
				NeverLose.PlayAnimate(TextInput , SlowyTween ,{
					BackgroundTransparency = 1
				})	

				NeverLose.PlayAnimate(UIStroke , SlowyTween ,{
					Transparency = 1
				})	

				NeverLose.PlayAnimate(TextBox , SlowyTween ,{
					TextTransparency = 1
				})
			end;
		end);

		NeverLose:AddSignal(TextBox:GetPropertyChangedSignal('Text'):Connect(LPH_NO_VIRTUALIZE(function()
			local valout = NeverLose:ParseInput(TextBox.Text , Config.Numeric);

			if Config.Numeric then
				TextBox.Text = string.gsub(TextBox.Text , '[^0-9.]','')
			end;

			if valout then
				Config.Default = valout;
				Config.Callback(valout);
			end
		end)));

		TextBoxLib.SetRender(Signal:GetValue());
		Signal:Connect(TextBoxLib.SetRender);

		function TextBoxLib:GetValue()
			return Config.Default;
		end;

		function TextBoxLib:SetValue(v)
			Config.Default = v;
			TextBox.Text = tostring(v);
			Config.Callback(Config.Default);
		end;

		if Config.Flag then
			NeverLose.Flags[Config.Flag] = TextBoxLib;
		end;

		return TextBoxLib;
	end;

	function handle:AddDropdown(Config)
		Config = NeverLose:ProcessParams(Config , {
			Default = nil,
			Values = {},
			Multi = false,
			Callback = EmptyFunction,
			AutoUpdate = false,
			Flag = nil,
			Size = 100
		})

		Config.Default = NeverLose.ProcessDropdown(Config.Default);

		local Dropdown = UIInstance.new("Frame")
		local DropdownIcon = UIInstance.new("TextLabel")
		local UICorner = UIInstance.new("UICorner")
		local UIStroke = UIInstance.new("UIStroke")
		local BasedLabel = UIInstance.new("TextLabel")

		Dropdown.Name = NeverLose.RandomString();
		Dropdown.Parent = Handler
		Dropdown.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
		Dropdown.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Dropdown.BorderSizePixel = 0
		Dropdown.ClipsDescendants = true
		Dropdown.Size = UDim2.new(0, Config.Size, 0, 18)
		Dropdown.ZIndex = ZINdex + 13
		Dropdown.LayoutOrder = -(#Handler:GetChildren() + 5);

		DropdownIcon.Name = NeverLose.RandomString();
		DropdownIcon.Parent = Dropdown
		DropdownIcon.AnchorPoint = Vector2.new(1, 0.5)
		DropdownIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		DropdownIcon.BackgroundTransparency = 1.000
		DropdownIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		DropdownIcon.BorderSizePixel = 0
		DropdownIcon.Position = UDim2.new(1, -2, 0.5, 0)
		DropdownIcon.Size = UDim2.new(0, 18, 0, 18)
		DropdownIcon.ZIndex = ZINdex + 14
		DropdownIcon.FontFace = NeverLose.BuiltInBold
		DropdownIcon.Text = "chevron-small-down"
		DropdownIcon.TextColor3 = Color3.fromRGB(223, 223, 223)
		DropdownIcon.TextSize = 16.000
		DropdownIcon.TextTransparency = 0.250
		DropdownIcon.TextWrapped = true

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = Dropdown

		UIStroke.Transparency = 0.650
		UIStroke.Color = Color3.fromRGB(45, 48, 58)
		UIStroke.Parent = Dropdown

		BasedLabel.Name = NeverLose.RandomString();
		BasedLabel.Parent = Dropdown
		BasedLabel.AnchorPoint = Vector2.new(0, 0.5)
		BasedLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		BasedLabel.BackgroundTransparency = 1.000
		BasedLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BasedLabel.BorderSizePixel = 0
		BasedLabel.ClipsDescendants = true
		BasedLabel.Position = UDim2.new(0, 5, 0.5, 0)
		BasedLabel.Size = UDim2.new(1, -25, 0, 15)
		BasedLabel.ZIndex = ZINdex + 14
		BasedLabel.Font = Enum.Font.GothamMedium
		BasedLabel.Text = NeverLose.ParseDropdown(Config.Default);
		BasedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		BasedLabel.TextSize = 12.000
		BasedLabel.TextTransparency = 0.5
		BasedLabel.TextXAlignment = Enum.TextXAlignment.Left

		do
			local UIGradient = UIInstance.new("UIGradient")

			UIGradient.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0.00, 0.00), NumberSequenceKeypoint.new(0.85, 0.23), NumberSequenceKeypoint.new(1.00, 1.00)}
			UIGradient.Parent = BasedLabel;
		end;

		NeverLose:AddSignal(Dropdown.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
				TextTransparency = 0.200
			})
		end)));

		NeverLose:AddSignal(Dropdown.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
				TextTransparency = 0.5
			})
		end)));

		local DropdownLib: {[string]: any} = {
			OpenSignal = NeverLose:CreateSignal(false),
			Signals = {},
			Refuse = {},
		};

		DropdownLib.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				NeverLose.PlayAnimate(Dropdown , SlowyTween , {
					BackgroundTransparency = 0
				});

				NeverLose.PlayAnimate(DropdownIcon , SlowyTween , {
					TextTransparency = 0.250
				});

				NeverLose.PlayAnimate(UIStroke , SlowyTween , {
					Transparency = 0.650
				});

				NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
					TextTransparency = 0.5
				});
			else
				NeverLose.PlayAnimate(Dropdown , SlowyTween , {
					BackgroundTransparency = 1
				});

				NeverLose.PlayAnimate(DropdownIcon , SlowyTween , {
					TextTransparency = 1
				});

				NeverLose.PlayAnimate(UIStroke , SlowyTween , {
					Transparency = 1
				});

				NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
					TextTransparency = 1
				});
			end
		end);

		DropdownLib.SetRender(Signal:GetValue())
		Signal:Connect(DropdownLib.SetRender);
		DropdownLib.ExtentSize = 0;

		do
			local DropdownHandler = UIInstance.new("Frame")
			local nestedCorner = UIInstance.new("UICorner")
			local nestedStroke = UIInstance.new("UIStroke")
			local DropdownScrollFrame = UIInstance.new("ScrollingFrame")
			local UIListLayout = UIInstance.new("UIListLayout")
			local Shadow = NeverLose:CreateShadow(DropdownHandler);

			DropdownHandler.Name = NeverLose.RandomString();
			DropdownHandler.Parent = NeverLose.ScreenGui;
			DropdownHandler.AnchorPoint = Vector2.new(0.5, 0)
			DropdownHandler.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
			DropdownHandler.BackgroundTransparency = 0.5
			DropdownHandler.BorderColor3 = Color3.fromRGB(0, 0, 0)
			DropdownHandler.BorderSizePixel = 0
			DropdownHandler.ClipsDescendants = true
			DropdownHandler.Position = UDim2.new(255,255,255,255)
			DropdownHandler.Size = UDim2.new(0, 125, 0, 50)
			DropdownHandler.ZIndex = ZINdex + 125
			DropdownLib.BlockRoot = DropdownHandler;

			NeverLose:AddSignal(DropdownHandler:GetPropertyChangedSignal('BackgroundTransparency'):Connect(function()
				if DropdownHandler.BackgroundTransparency > 0.9 then
					DropdownHandler.Visible = false;
					DropdownHandler.Parent = nil;
				else
					DropdownHandler.Visible = true;

					if NeverLose.Global3DRenderMode then
						DropdownHandler.Parent = NeverLose.GlobalSurfaceGui;
					else
						DropdownHandler.Parent = NeverLose.ScreenGui;
					end;
				end;
			end));

			nestedCorner.CornerRadius = UDim.new(0, 10)
			nestedCorner.Parent = DropdownHandler

			nestedStroke.Transparency = 0.650
			nestedStroke.Color = Color3.fromRGB(45, 48, 58)
			nestedStroke.Parent = DropdownHandler

			DropdownScrollFrame.Name = NeverLose.RandomString();
			DropdownScrollFrame.Parent = DropdownHandler
			DropdownScrollFrame.Active = true
			DropdownScrollFrame.AnchorPoint = Vector2.new(0.5, 0.5)
			DropdownScrollFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			DropdownScrollFrame.BackgroundTransparency = 1.000
			DropdownScrollFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			DropdownScrollFrame.BorderSizePixel = 0
			DropdownScrollFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
			DropdownScrollFrame.Size = UDim2.new(1, -5, 1, -5)
			DropdownScrollFrame.ZIndex = ZINdex + 127
			DropdownScrollFrame.ScrollBarThickness = 0

			DropdownLib.RootItem = DropdownScrollFrame;

			UIListLayout.Parent = DropdownScrollFrame
			UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

			NeverLose:AddSignal(UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(LPH_NO_VIRTUALIZE(function()
				DropdownScrollFrame.CanvasSize = UDim2.fromOffset(0,UIListLayout.AbsoluteContentSize.Y)
				NeverLose.PlayAnimate(DropdownHandler , SlowyTween , {
					Size = UDim2.new(0, (Dropdown.AbsoluteSize.X + 5) + DropdownLib.ExtentSize, 0, math.min(UIListLayout.AbsoluteContentSize.Y + 5, 250));
				})
			end)));

			local SetPosition = LPH_NO_VIRTUALIZE(function()
				if NeverLose:MoreThanHalfY(Dropdown.AbsolutePosition.Y + 85) then
					DropdownHandler.AnchorPoint = Vector2.new(0.5,1)
				else
					DropdownHandler.AnchorPoint = Vector2.new(0.5,0)
				end;

				DropdownHandler.Position = UDim2.fromOffset(Dropdown.AbsolutePosition.X + (DropdownHandler.AbsoluteSize.X / 2), Dropdown.AbsolutePosition.Y + 85);

			end);

			DropdownLib.SetFrameRender = LPH_NO_VIRTUALIZE(function(value)
				DropdownLib.OpenSignal:SetValue(value);

				if value then
					Shadow:Render(true);

					DropdownHandler.Size = UDim2.new(0, (Dropdown.AbsoluteSize.X + 5) + DropdownLib.ExtentSize, 0, math.min(UIListLayout.AbsoluteContentSize.Y + 5, 250));

					SetPosition();

					NeverLose.PlayAnimate(DropdownHandler , SlowyTween , {
						BackgroundTransparency = 0.035
					})

					if Config.AutoUpdate then
						DropdownLib:Generate();
					end;
				else

					NeverLose.PlayAnimate(DropdownHandler , SlowyTween , {
						BackgroundTransparency = 1
					})

					Shadow:Render(false);
				end;
			end);

			DropdownLib.SetFrameRender(false);
		end;

		local SecureSignal;
		NeverLose:CreateInput(Dropdown , LPH_NO_VIRTUALIZE(function()
			if SecureSignal then
				SecureSignal:Disconnect();
				SecureSignal = nil;
			end;

			DropdownLib.SetFrameRender(true);
			NeverLose.IsMosueOverOtherFrame = true;

			SecureSignal = UserInputService.InputBegan:Connect(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
					if not NeverLose:IsMouseOverFrame(DropdownLib.BlockRoot) and not NeverLose:IsMouseOverFrame(Dropdown) then
						if SecureSignal then
							SecureSignal:Disconnect();
							SecureSignal = nil;
						end;

						NeverLose.IsMosueOverOtherFrame = false;
						DropdownLib.SetFrameRender(false);
					end;
				end
			end)
		end))

		DropdownLib.IsMatch = LPH_NO_VIRTUALIZE(function(v1)
			if typeof(Config.Default) =='table' then
				if Config.Default[v1] or table.find(Config.Default , v1) then
					return true;
				end
			end

			if Config.Default == v1 then
				return true;
			end;
			return
		end);

		function DropdownLib:Generate()
			for i,v in next , DropdownLib.RootItem:GetChildren() do
				if v:IsA('Frame') then
					v:Destroy();
				end;
			end;

			for i,v in next , DropdownLib.Signals do
				v:Disconnect();
			end;

			table.clear(DropdownLib.Signals);
			table.clear(DropdownLib.Refuse);

			local _Lastone;
			for i,Value in next , Config.Values do
				local ItemFrame = UIInstance.new("Frame")
				local ItemLabel = UIInstance.new("TextLabel")
				local UICorner = UIInstance.new("UICorner")

				ItemFrame.Name = NeverLose.RandomString();
				ItemFrame.Parent = DropdownLib.RootItem
				ItemFrame.BackgroundColor3 = Color3.fromRGB(29, 31, 38)
				ItemFrame.BackgroundTransparency = 1.000
				ItemFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
				ItemFrame.BorderSizePixel = 0
				ItemFrame.Size = UDim2.new(1, 0, 0, 25)
				ItemFrame.ZIndex = ZINdex + 1258

				ItemLabel.Name = NeverLose.RandomString();
				ItemLabel.Parent = ItemFrame
				ItemLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				ItemLabel.BackgroundTransparency = 1.000
				ItemLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
				ItemLabel.BorderSizePixel = 0
				ItemLabel.Position = UDim2.new(0, 15, 0, 4)
				ItemLabel.Size = UDim2.new(0,1, 0, 15)
				ItemLabel.ZIndex = ZINdex + 1258
				ItemLabel.Font = Enum.Font.GothamMedium
				ItemLabel.Text = tostring(Value);
				ItemLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
				ItemLabel.TextSize = 13.000
				ItemLabel.TextTransparency = 0.200
				ItemLabel.TextXAlignment = Enum.TextXAlignment.Left

				UICorner.CornerRadius = UDim.new(0, 10)
				UICorner.Parent = ItemFrame
				local sizetext = TextService:GetTextSize(ItemLabel.Text , ItemLabel.TextSize,ItemLabel.Font,Vector2.new(math.huge,math.huge));

				DropdownLib.ExtentSize = math.max(DropdownLib.ExtentSize , sizetext.X);

				local MIcon , MarkItem = nil , nil;

				if Config.Multi then
					local Icon = UIInstance.new("TextLabel")

					Icon.Parent = ItemFrame;
					Icon.AnchorPoint = Vector2.new(0, 0.5)
					Icon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					Icon.BackgroundTransparency = 1.000
					Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
					Icon.BorderSizePixel = 0
					Icon.Position = UDim2.new(0, 5, 0.5, 0)
					Icon.Size = UDim2.new(0, 20, 0, 20)
					Icon.ZIndex = ZINdex + 1259
					Icon.FontFace = NeverLose.BuiltInBold;
					Icon.Text = "check"
					Icon.TextColor3 = Color3.fromRGB(223, 223, 223)
					Icon.TextSize = 18.000
					Icon.TextTransparency = 1
					Icon.TextWrapped = true;

					local VisiblewOfMult = LPH_NO_VIRTUALIZE(function()
						if DropdownLib.IsMatch(Value) then
							NeverLose.PlayAnimate(ItemLabel , VSlowTween , {
								TextTransparency = 0.200,
								Position = UDim2.new(0, 30, 0, 4)
							})

							NeverLose.PlayAnimate(Icon , VSlowTween , {
								TextTransparency = 0.250
							})

							_Lastone = ItemLabel;
						else

							NeverLose.PlayAnimate(Icon , SlowyTween , {
								TextTransparency = 1
							})

							NeverLose.PlayAnimate(ItemLabel , VSlowTween , {
								TextTransparency = 0.5,
								Position = UDim2.new(0, 15, 0, 4)
							})
						end;
					end);

					MIcon = Icon;
					MarkItem = VisiblewOfMult;
				else
					local DefaultVisible = LPH_NO_VIRTUALIZE(function()
						if DropdownLib.IsMatch(Value) then
							NeverLose.PlayAnimate(ItemLabel , SlowyTween , {
								TextTransparency = 0.200
							})

							_Lastone = ItemLabel;
						else
							NeverLose.PlayAnimate(ItemLabel , SlowyTween , {
								TextTransparency = 0.5
							})
						end;
					end);

					MarkItem = DefaultVisible;
				end;

				MarkItem();

				table.insert(DropdownLib.Refuse , MarkItem)

				table.insert(DropdownLib.Signals,ItemFrame.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
					NeverLose.PlayAnimate(ItemFrame , SlowyTween , {
						BackgroundTransparency = 0.1
					})
				end)));

				table.insert(DropdownLib.Signals,ItemFrame.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
					NeverLose.PlayAnimate(ItemFrame , SlowyTween , {
						BackgroundTransparency = 1
					})
				end)));

				table.insert(DropdownLib.Signals , DropdownLib.OpenSignal:Connect(LPH_NO_VIRTUALIZE(function(val)
					if val then
						MarkItem();
					else
						NeverLose.PlayAnimate(ItemLabel , SlowyTween , {
							TextTransparency = 1
						})

						if MIcon then
							NeverLose.PlayAnimate(MIcon , SlowyTween , {
								TextTransparency = 1
							})
						end;
					end;
				end)));

				if Config.Multi then
					local _,bth_signal = NeverLose:CreateInput(ItemFrame , LPH_NO_VIRTUALIZE(function()
						Config.Default[Value] = not Config.Default[Value];

						MarkItem();

						BasedLabel.Text = NeverLose.ParseDropdown(Config.Default);

						Config.Callback(Config.Default);
					end));

					table.insert(DropdownLib.Signals , bth_signal);
				else
					local _,bth_signal = NeverLose:CreateInput(ItemFrame , LPH_NO_VIRTUALIZE(function()
						Config.Default = Value;

						for i,v in next , DropdownLib.Refuse do
							UITask.spawn(v);
						end;

						BasedLabel.Text = NeverLose.ParseDropdown(Config.Default);

						Config.Callback(Config.Default);
					end));

					table.insert(DropdownLib.Signals , bth_signal);
				end;
			end;
		end;

		DropdownLib:Generate();

		function DropdownLib:GetValue()
			return Config.Default;
		end;

		function DropdownLib:SetValue(v)
			Config.Default = v;

			BasedLabel.Text = NeverLose.ParseDropdown(Config.Default);

			for i,v in next , DropdownLib.Refuse do
				UITask.spawn(v);
			end;

			Config.Callback(Config.Default);
		end;

		function DropdownLib:SetValues(a)
			Config.Values = a;

			if not Config.AutoUpdate then
				DropdownLib:Generate();
			end;
		end;

		if Config.Flag then
			NeverLose.Flags[Config.Flag] = DropdownLib;
		end;

		return DropdownLib;
	end;

	return handle;
end;

NeverLose.ProcessDropdown = LPH_NO_VIRTUALIZE(function(value)
	if typeof(value) == 'table' then
		local data = {};

		for i,v in next , value do
			if typeof(v) == 'boolean' and typeof(i) ~= 'number' then
				data[i] = v;
			else
				data[v] = true;
			end;
		end;

		return data;
	else
		return value;
	end;
end);

NeverLose.ParseDropdown = LPH_NO_VIRTUALIZE(function(value)
	if not value then return 'Select'; end;

	local Out;

	if typeof(value) == 'table' then
		if #value > 0 then
			local x = {};

			for i,v in next , value do
				table.insert(x , tostring(v))
			end;

			Out = table.concat(x,' , ');

			table.clear(x);
		else
			local x = {};

			for i,v in next , value do
				if v == true then
					table.insert(x , tostring(i));
				end			
			end;

			Out = table.concat(x,' , ');

			table.clear(x)

			if not Out:byte() then
				Out = 'Select';
			end
		end;
	else
		Out = tostring(value or 'Select');
	end;

	return Out;
end);

function NeverLose:ParseInput(Value , Numeric)
	if not Value then
		return (Numeric and nil) or "";	
	end;

	if Numeric then
		local out = string.gsub(tostring(Value), '[^0-9.%-]', '')

		if tonumber(out) then
			return tonumber(out);
		end;

		return nil;
	end;

	return Value;
end;

function NeverLose:CreateToolTips(Container: Frame , Name: string , Content: string)
	local Tooltips = UIInstance.new("Frame")
	local UICorner = UIInstance.new("UICorner")
	local UIStroke = UIInstance.new("UIStroke")
	local TooltipName = UIInstance.new("TextLabel")
	local TooltipContent = UIInstance.new("TextLabel")
	local Shadow = NeverLose:CreateShadow(Tooltips);

	Tooltips.Name = NeverLose.RandomString();
	Tooltips.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
	Tooltips.BackgroundTransparency = 0.075
	Tooltips.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Tooltips.BorderSizePixel = 0
	Tooltips.ClipsDescendants = true
	Tooltips.Position = UDim2.new(255,255,255,255)
	Tooltips.Size = UDim2.new(0,0,0,0)
	Tooltips.ZIndex = 130

	UICorner.CornerRadius = UDim.new(0, 10)
	UICorner.Parent = Tooltips

	UIStroke.Transparency = 0.650
	UIStroke.Color = Color3.fromRGB(45, 48, 58)
	UIStroke.Parent = Tooltips

	TooltipName.Name = NeverLose.RandomString();
	TooltipName.Parent = Tooltips
	TooltipName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	TooltipName.BackgroundTransparency = 1.000
	TooltipName.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TooltipName.BorderSizePixel = 0
	TooltipName.Position = UDim2.new(0, 15, 0, 5)
	TooltipName.Size = UDim2.new(0, 1, 0, 20)
	TooltipName.ZIndex = 132
	TooltipName.Font = Enum.Font.GothamBold
	TooltipName.Text = Name
	TooltipName.TextColor3 = Color3.fromRGB(255, 255, 255)
	TooltipName.TextSize = 15.000
	TooltipName.TextXAlignment = Enum.TextXAlignment.Left

	TooltipContent.Name = NeverLose.RandomString();
	TooltipContent.Parent = Tooltips
	TooltipContent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	TooltipContent.BackgroundTransparency = 1.000
	TooltipContent.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TooltipContent.BorderSizePixel = 0
	TooltipContent.Position = UDim2.new(0, 15, 0, 30)
	TooltipContent.Size = UDim2.new(0, 1, 0, 15)
	TooltipContent.ZIndex = 132
	TooltipContent.Font = Enum.Font.GothamBold
	TooltipContent.Text = Content
	TooltipContent.TextColor3 = Color3.fromRGB(255, 255, 255)
	TooltipContent.TextSize = 12.000
	TooltipContent.TextTransparency = 0.650
	TooltipContent.TextXAlignment = Enum.TextXAlignment.Left
	TooltipContent.TextYAlignment = Enum.TextYAlignment.Top

	local ToolTip = {};

	ToolTip.Update = LPH_NO_VIRTUALIZE(function()
		local SizeName = TextService:GetTextSize(TooltipName.Text , TooltipName.TextSize , TooltipName.Font , Vector2.new(math.huge,math.huge));
		local SizeContent = TextService:GetTextSize(TooltipContent.Text , TooltipContent.TextSize , TooltipContent.Font , Vector2.new(math.huge,math.huge));

		local MaxX = math.max(SizeName.X , SizeContent.X) + 65;
		local MaxY = SizeName.Y + SizeContent.Y + 30;

		NeverLose.PlayAnimate(Tooltips,SlowyTween , {
			Size = UDim2.new(0,MaxX,0,MaxY)
		})
	end)

	NeverLose:AddSignal(Tooltips:GetPropertyChangedSignal('BackgroundTransparency'):Connect(LPH_NO_VIRTUALIZE(function()
		if Tooltips.BackgroundTransparency > 0.9 then
			Tooltips.Visible = false;
			Tooltips.Parent = nil;
		else
			Tooltips.Visible = true;

			if NeverLose.Global3DRenderMode then
				Tooltips.Parent = NeverLose.GlobalSurfaceGui;
			else
				Tooltips.Parent = NeverLose.ScreenGui;
			end;
		end
	end)));

	ToolTip.SetRender = LPH_NO_VIRTUALIZE(function(value)
		if value then
			Tooltips.Position = UDim2.fromOffset(Container.AbsolutePosition.X + Container.AbsoluteSize.X , Container.AbsolutePosition.Y + (Container.AbsoluteSize.Y + 25));

			NeverLose.PlayAnimate(Tooltips , SlowyTween , {
				BackgroundTransparency = 0.075
			})

			NeverLose.PlayAnimate(UIStroke , SlowyTween , {
				Transparency = 0.650
			})

			NeverLose.PlayAnimate(TooltipName , SlowyTween , {
				TextTransparency = 0
			})

			NeverLose.PlayAnimate(TooltipContent , SlowyTween , {
				TextTransparency = 0.650
			})

			ToolTip.Update();
			Shadow:Render(true);
		else
			NeverLose.PlayAnimate(Tooltips , SlowyTween , {
				BackgroundTransparency = 1
			})

			NeverLose.PlayAnimate(UIStroke , SlowyTween , {
				Transparency = 1
			})

			NeverLose.PlayAnimate(TooltipName , SlowyTween , {
				TextTransparency = 1
			})

			NeverLose.PlayAnimate(TooltipContent , SlowyTween , {
				TextTransparency = 1
			})

			Shadow:Render(false);
		end;
	end);

	ToolTip.SetRender(false);
	ToolTip.Update();

	local DelayThread;
	NeverLose:AddSignal(Container.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
		if DelayThread then
			UITask.cancel(DelayThread);
			DelayThread = nil;
		end;

		DelayThread = UITask.delay(1,ToolTip.SetRender,true);
	end)));

	NeverLose:AddSignal(Container.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
		if DelayThread then
			UITask.cancel(DelayThread);
			DelayThread = nil;
		end;

		ToolTip.SetRender(false);
		ToolTip.Update();
	end)))

	return ToolTip;
end;

function NeverLose:RegisiterItem(Frame: Frame , Signel)
	local idx = {};
	local LayerIndex = Frame.ZIndex;

	function idx:AddLabel(Name: string,Warp: boolean)
		local BasedFrame = UIInstance.new("Frame")
		local BasedLabel = UIInstance.new("TextLabel")
		local LineFrame = UIInstance.new("Frame")
		local BasedHandler = UIInstance.new("Frame")
		local UIListLayout = UIInstance.new("UIListLayout")
		local UICorner = UIInstance.new("UICorner")

		BasedFrame.Name = NeverLose.RandomString();
		BasedFrame.Parent = Frame
		BasedFrame.BackgroundColor3 = Color3.fromRGB(25, 27, 33)
		BasedFrame.BackgroundTransparency = 1.000
		BasedFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BasedFrame.BorderSizePixel = 0
		BasedFrame.Size = UDim2.new(1, 0, 0, 30)
		BasedFrame.ZIndex = LayerIndex + 8

		NeverLose:AddQuery(BasedFrame , Name);

		BasedLabel.Name = NeverLose.RandomString();
		BasedLabel.Parent = BasedFrame
		BasedLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		BasedLabel.BackgroundTransparency = 1.000
		BasedLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BasedLabel.BorderSizePixel = 0
		BasedLabel.Position = UDim2.new(0, 11, 0, 6)
		BasedLabel.Size = UDim2.new(0,1, 0, 15)
		BasedLabel.ZIndex = LayerIndex + 9
		BasedLabel.Font = Enum.Font.GothamMedium
		BasedLabel.Text = Name
		BasedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		BasedLabel.TextSize = 13.000
		BasedLabel.TextTransparency = 0.35
		BasedLabel.TextXAlignment = Enum.TextXAlignment.Left

		LineFrame.Name = NeverLose.RandomString();
		LineFrame.Parent = BasedFrame
		LineFrame.AnchorPoint = Vector2.new(0.5, 1)
		LineFrame.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
		LineFrame.BackgroundTransparency = 0.650
		LineFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LineFrame.BorderSizePixel = 0
		LineFrame.Position = UDim2.new(0.5, 0, 1, 0)
		LineFrame.Size = UDim2.new(1, -20, 0, 1)
		LineFrame.ZIndex = LayerIndex + 11

		BasedHandler.Name = NeverLose.RandomString();
		BasedHandler.Parent = BasedFrame
		BasedHandler.AnchorPoint = Vector2.new(1, 0)
		BasedHandler.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		BasedHandler.BackgroundTransparency = 1.000
		BasedHandler.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BasedHandler.BorderSizePixel = 0
		BasedHandler.Position = UDim2.new(1, -11, 0, 2)
		BasedHandler.Size = UDim2.new(1, -20, 0, 25)
		BasedHandler.ZIndex = LayerIndex + 12

		UIListLayout.Parent = BasedHandler
		UIListLayout.FillDirection = Enum.FillDirection.Horizontal
		UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		UIListLayout.Padding = UDim.new(0, 5)

		UICorner.CornerRadius = UDim.new(0, 10)
		UICorner.Parent = BasedFrame

		local UpdateWarp = LPH_NO_VIRTUALIZE(function()
			local size = TextService:GetTextSize(BasedLabel.Text , BasedLabel.TextSize , BasedLabel.Font , Vector2.new(math.huge,math.huge));
			NeverLose.PlayAnimate(BasedFrame , SlowyTween , {
				Size = UDim2.new(1, 0, 0, size.Y + 13);
			})

			BasedLabel.Size = UDim2.new(1, -35, 1, 0)
			BasedLabel.TextYAlignment = Enum.TextYAlignment.Top;
		end);

		if Warp then
			UpdateWarp();
		end;

		local handle = NeverLose:RegisiterHandler(BasedHandler , Signel);

		handle.Root = BasedFrame;
		handle.TextLabel = BasedLabel;
		handle.Handler = BasedHandler;

		handle.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				NeverLose.PlayAnimate(BasedFrame , SlowyTween , {
					BackgroundTransparency = 1
				});

				NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
					TextTransparency = 0.35
				})

				NeverLose.PlayAnimate(LineFrame , SlowyTween , {
					BackgroundTransparency = 0.650
				})
			else
				NeverLose.PlayAnimate(BasedFrame , SlowyTween , {
					BackgroundTransparency = 1
				});

				NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
					TextTransparency = 1
				})

				NeverLose.PlayAnimate(LineFrame , SlowyTween , {
					BackgroundTransparency = 1
				})
			end;
		end);

		function handle:SetVisible(val)
			BasedFrame.Visible = val;
		end;

		NeverLose:AddSignal(BasedFrame.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(BasedFrame , SlowyTween , {
				BackgroundTransparency = 0.35
			});

			NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
				TextTransparency = 0.25
			})

		end)))

		NeverLose:AddSignal(BasedFrame.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(BasedFrame , SlowyTween , {
				BackgroundTransparency = 1
			});

			NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
				TextTransparency = 0.35
			})
		end)))

		function handle:SetText(t)
			local oldtxt = BasedLabel.Text;

			BasedLabel.Text = t;

			if Warp and oldtxt ~= t then
				UpdateWarp();
			end;
		end;

		function handle:ToolTip(Content: string)
			handle.ToolTip = NeverLose:CreateToolTips(BasedFrame , Name , Content);

			return handle;
		end;

		handle.SetRender(Signel:GetValue());
		Signel:Connect(handle.SetRender);

		return handle;
	end;

	function idx:AddButton(Config)
		Config = NeverLose:ProcessParams(Config , {
			Icon = 'chevron-large-left',
			Name = "Button",
			Callback = EmptyFunction,
			ToolTip = nil,
		});

		local Button = {};
		local ButtonFrame = UIInstance.new("Frame")
		local BasedLabel = UIInstance.new("TextLabel")
		local LineFrame = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local Icon = UIInstance.new("TextLabel")

		NeverLose:AddQuery(ButtonFrame , Config.Name);

		ButtonFrame.Name = NeverLose.RandomString();
		ButtonFrame.Parent = Frame
		ButtonFrame.BackgroundColor3 = Color3.fromRGB(25, 27, 33)
		ButtonFrame.BackgroundTransparency = 1.000
		ButtonFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ButtonFrame.BorderSizePixel = 0
		ButtonFrame.Size = UDim2.new(1, 0, 0, 30)
		ButtonFrame.ZIndex = LayerIndex + 8

		BasedLabel.Name = NeverLose.RandomString();
		BasedLabel.Parent = ButtonFrame
		BasedLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		BasedLabel.BackgroundTransparency = 1.000
		BasedLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BasedLabel.BorderSizePixel = 0
		BasedLabel.Position = UDim2.new(0, 35, 0, 6)
		BasedLabel.Size = UDim2.new(0,1, 0, 15)
		BasedLabel.ZIndex = LayerIndex + 9
		BasedLabel.Font = Enum.Font.GothamMedium
		BasedLabel.Text = Config.Name;
		BasedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		BasedLabel.TextSize = 13.000
		BasedLabel.TextTransparency = 0.200
		BasedLabel.TextXAlignment = Enum.TextXAlignment.Left

		LineFrame.Name = NeverLose.RandomString();
		LineFrame.Parent = ButtonFrame
		LineFrame.AnchorPoint = Vector2.new(0.5, 1)
		LineFrame.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
		LineFrame.BackgroundTransparency = 0.650
		LineFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LineFrame.BorderSizePixel = 0
		LineFrame.Position = UDim2.new(0.5, 0, 1, 0)
		LineFrame.Size = UDim2.new(1, -20, 0, 1)
		LineFrame.ZIndex = LayerIndex + 11

		UICorner.CornerRadius = UDim.new(0, 10)
		UICorner.Parent = ButtonFrame

		Icon.Name = NeverLose.RandomString();
		Icon.Parent = ButtonFrame
		Icon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Icon.BackgroundTransparency = 1.000
		Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Icon.BorderSizePixel = 0
		Icon.Position = UDim2.new(0, 11, 0, 5)
		Icon.Size = UDim2.new(0, 18, 0, 18)
		Icon.ZIndex = LayerIndex + 9
		Icon.FontFace = NeverLose.BuiltInBold
		Icon.Text = Config.Icon
		Icon.TextColor3 = Color3.fromRGB(223, 223, 223)
		Icon.TextSize = 16.000
		Icon.TextTransparency = 0.250
		Icon.TextWrapped = true

		function Button:SetText(t)
			BasedLabel.Text = t;
		end;

		function Button:SetIcon(t)
			Icon.Text = t
		end;

		local bth = NeverLose:CreateInput(ButtonFrame , LPH_NO_VIRTUALIZE(function()
			Config.Callback();
		end));

		NeverLose:AddSignal(bth.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(ButtonFrame , SlowyTween , {
				BackgroundTransparency = 0.35
			});
		end)))

		NeverLose:AddSignal(bth.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(ButtonFrame , SlowyTween , {
				BackgroundTransparency = 1
			});
		end)))

		Button.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				NeverLose.PlayAnimate(ButtonFrame , SlowyTween , {
					BackgroundTransparency = 1
				});

				NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
					TextTransparency = 0.200
				});

				NeverLose.PlayAnimate(LineFrame , SlowyTween , {
					BackgroundTransparency = 0.650
				});

				NeverLose.PlayAnimate(Icon , SlowyTween , {
					TextTransparency = 0.250
				});
			else
				NeverLose.PlayAnimate(ButtonFrame , SlowyTween , {
					BackgroundTransparency = 1
				});

				NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
					TextTransparency = 1
				});

				NeverLose.PlayAnimate(LineFrame , SlowyTween , {
					BackgroundTransparency = 1
				});

				NeverLose.PlayAnimate(Icon , SlowyTween , {
					TextTransparency = 1
				});
			end;
		end);

		if Config.ToolTip then
			Button.ToolTip = NeverLose:CreateToolTips(ButtonFrame , Config.Name , Config.ToolTip);
		end;

		Button.SetRender(Signel:GetValue())
		Signel:Connect(Button.SetRender);

		Button.Root = ButtonFrame;
		Button.Object = bth;
		return Button;
	end;

	function idx:AddUserFrame(Name : string , Profile: string , Expires : string)
		local UserFrame = UIInstance.new("Frame")
		local UserLabel = UIInstance.new("TextLabel")
		local LineFrame = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local LogoImage = UIInstance.new("ImageLabel")
		local UICorner_2 = UIInstance.new("UICorner")
		local UserStatusLabel = UIInstance.new("TextLabel")

		UserFrame.Name = NeverLose.RandomString();
		UserFrame.Parent = Frame
		UserFrame.BackgroundColor3 = Color3.fromRGB(25, 27, 33)
		UserFrame.BackgroundTransparency = 1.000
		UserFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		UserFrame.BorderSizePixel = 0
		UserFrame.Size = UDim2.new(1, 0, 0, 60)
		UserFrame.ZIndex = LayerIndex + 8

		UserLabel.Name = NeverLose.RandomString();
		UserLabel.Parent = UserFrame
		UserLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		UserLabel.BackgroundTransparency = 1.000
		UserLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		UserLabel.BorderSizePixel = 0
		UserLabel.Position = UDim2.new(0, 65, 0, 10)
		UserLabel.Size = UDim2.new(1, -35, 0, 15)
		UserLabel.ZIndex = LayerIndex + 9
		UserLabel.Font = Enum.Font.GothamMedium
		UserLabel.Text = Name or 'User'
		UserLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		UserLabel.TextSize = 13.000
		UserLabel.TextTransparency = 0.200
		UserLabel.TextXAlignment = Enum.TextXAlignment.Left

		LineFrame.Name = NeverLose.RandomString();
		LineFrame.Parent = UserFrame
		LineFrame.AnchorPoint = Vector2.new(0.5, 1)
		LineFrame.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
		LineFrame.BackgroundTransparency = 0.650
		LineFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LineFrame.BorderSizePixel = 0
		LineFrame.Position = UDim2.new(0.5, 0, 1, 0)
		LineFrame.Size = UDim2.new(1, -20, 0, 1)
		LineFrame.ZIndex = LayerIndex + 11

		UICorner.CornerRadius = UDim.new(0, 10)
		UICorner.Parent = UserFrame

		LogoImage.Name = NeverLose.RandomString();
		LogoImage.Parent = UserFrame
		LogoImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		LogoImage.BackgroundTransparency = 1.000
		LogoImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LogoImage.BorderSizePixel = 0
		LogoImage.Position = UDim2.new(0, 10, 0, 5)
		LogoImage.Size = UDim2.new(0, 45, 0, 45)
		LogoImage.ZIndex = LayerIndex + 9
		LogoImage.Image = Profile or "rbxasset://textures/ui/clb_robux_20@3x.png";

		UICorner_2.CornerRadius = UDim.new(1, 0)
		UICorner_2.Parent = LogoImage

		UserStatusLabel.Name = NeverLose.RandomString();
		UserStatusLabel.Parent = UserFrame
		UserStatusLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		UserStatusLabel.BackgroundTransparency = 1.000
		UserStatusLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		UserStatusLabel.BorderSizePixel = 0
		UserStatusLabel.Position = UDim2.new(0, 65, 0, 25)
		UserStatusLabel.Size = UDim2.new(1, -35, 0, 15)
		UserStatusLabel.ZIndex = LayerIndex + 9
		UserStatusLabel.Font = Enum.Font.GothamMedium
		UserStatusLabel.Text = Expires or 'Never'
		UserStatusLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		UserStatusLabel.TextSize = 13.000
		UserStatusLabel.TextTransparency = 0.200
		UserStatusLabel.TextXAlignment = Enum.TextXAlignment.Left

		local UserFrameItem = {};

		UserFrameItem.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				NeverLose.PlayAnimate(UserLabel,SlowyTween,{
					TextTransparency = 0.200
				})

				NeverLose.PlayAnimate(LineFrame,SlowyTween,{
					BackgroundTransparency = 0.650
				})

				NeverLose.PlayAnimate(LogoImage,SlowyTween,{
					ImageTransparency = 0
				})

				NeverLose.PlayAnimate(UserStatusLabel,SlowyTween,{
					TextTransparency = 0.200
				})
			else
				NeverLose.PlayAnimate(UserLabel,SlowyTween,{
					TextTransparency = 1
				})

				NeverLose.PlayAnimate(LineFrame,SlowyTween,{
					BackgroundTransparency = 1
				})

				NeverLose.PlayAnimate(LogoImage,SlowyTween,{
					ImageTransparency = 1
				})

				NeverLose.PlayAnimate(UserStatusLabel,SlowyTween,{
					TextTransparency = 1
				})
			end;
		end);

		UserFrameItem.SetRender(Signel:GetValue())
		Signel:Connect(UserFrameItem.SetRender);

		function UserFrameItem:SetUsername(name)
			UserLabel.Text = name or 'User'
		end;

		function UserFrameItem:SetProfile(Profile)
			LogoImage.Image = Profile or "rbxasset://textures/ui/clb_robux_20@3x.png";
		end;

		function UserFrameItem:SetExpires(Exp)
			UserStatusLabel.Text = Exp or 'Never';
		end;

		return UserFrameItem;
	end;

	return idx;
end;

function NeverLose:CreateWindow(Config)
	Config = NeverLose:ProcessParams(Config , {
		Logo = NeverLose.GlobalLogo,
		Name = "Neverlose",
		Content = "Counter-Strike 2",
		Size = UDim2.new(0, 640, 0, 480),
		ConfigFolder = "NeverLoseConfigs",
		Enable3DRenderer = false,
		Keybind = "Insert"
	});

	local Window: {[string]: any} = {
		Logo = Config.Logo,
		Name = Config.Name,
		Content = Config.Content,
		Size = Config.Size,
		ConfigFolder = Config.ConfigFolder,
		Signal = NeverLose:CreateSignal(true),
		Tabs = {},
		CurrentTab = 1,
		Keybind = Config.Keybind,
		Enable3DRenderer = Config.Enable3DRenderer
	};

	NeverLose.GlobalLogo = Window.Logo;

	local Logging = NeverLose:CreateLogger();
	-- Configuration storage is supplied by the XGS UI adapter.

	local WindowFrame = UIInstance.new("Frame")
	local UICorner = UIInstance.new("UICorner")
	local LeftMenuFrame = UIInstance.new("Frame")
	local HeadFrame = UIInstance.new("Frame")
	local LogoImage = UIInstance.new("ImageLabel")
	local UICorner_2 = UIInstance.new("UICorner")
	local WindowName = UIInstance.new("TextLabel")
	local WindowContent = UIInstance.new("TextLabel")
	local LineFrame = UIInstance.new("Frame")
	local LeftScrollingFrame = UIInstance.new("ScrollingFrame")
	local UIListLayout = UIInstance.new("UIListLayout")
	local BottomFrame = UIInstance.new("Frame")
	local AccountProfile = UIInstance.new("ImageLabel")
	local UICorner_3 = UIInstance.new("UICorner")
	local AccountName = UIInstance.new("TextLabel")
	local ExpireLabel = UIInstance.new("TextLabel")
	local LineFrame_2 = UIInstance.new("Frame")
	local UserSettingButton = UIInstance.new("TextLabel")
	local RightMenuFrame = UIInstance.new("Frame")
	local UIStroke = UIInstance.new("UIStroke")
	local UICorner_4 = UIInstance.new("UICorner")
	local RightHeader = UIInstance.new("Frame")
	local LineFrame_3 = UIInstance.new("Frame")
	local ConfigFrame = UIInstance.new("Frame")
	local UIStroke_2 = UIInstance.new("UIStroke")
	local UICorner_5 = UIInstance.new("UICorner")
	local ConfigIcon = UIInstance.new("TextLabel")
	local LineFrame_4 = UIInstance.new("Frame")
	local ConfigName = UIInstance.new("TextLabel")
	local ConfigBthIcon = UIInstance.new("TextLabel")
	local SearchFrame = UIInstance.new("Frame")
	local SearchIcon = UIInstance.new("TextLabel")
	local SearchBox = UIInstance.new("TextBox")
	local TabContainer = UIInstance.new("Frame")

	WindowFrame.Name = NeverLose.RandomString();
	WindowFrame.Parent = NeverLose.ScreenGui;
	WindowFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	WindowFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 13)
	WindowFrame.BackgroundTransparency = 0.055
	WindowFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	WindowFrame.BorderSizePixel = 0
	WindowFrame.ClipsDescendants = true
	WindowFrame.Position = UDim2.new(255, 0, 255, 0)
	WindowFrame.Size = Window.Size
	WindowFrame.Active = true;

	if not NeverLose.EnabledBlur then
		WindowFrame.BackgroundTransparency = 0.0255
	end;

	local renderParentWindow = LPH_NO_VIRTUALIZE(function()
		if Window.__3DRender then
			if WindowFrame.BackgroundTransparency > 0.9 then
				WindowFrame.Visible = false;
				WindowFrame.Parent = nil
			else
				WindowFrame.Visible = true;

				NeverLose.PlayAnimate(WindowFrame,VSlowTween , {
					Position = UDim2.fromScale(0.5,0.5);
				});

				WindowFrame.Parent = Window.SurfaceGui;
			end;
		else
			if WindowFrame.BackgroundTransparency > 0.9 then
				WindowFrame.Visible = false;
				WindowFrame.Parent = nil
			else
				WindowFrame.Visible = true;
				WindowFrame.Parent = NeverLose.ScreenGui


			end;
		end;
	end);

	NeverLose:AddSignal(WindowFrame:GetPropertyChangedSignal('BackgroundTransparency'):Connect(renderParentWindow))

	Window.SetRender = LPH_NO_VIRTUALIZE(function(self , value)
		if value then
			NeverLose.PlayAnimate(WindowFrame , SlowyTween , {
				BackgroundTransparency = (NeverLose.EnabledBlur and 0.055) or 0.0255,
				Size = Window.Size
			})

			NeverLose.PlayAnimate(LogoImage , SlowyTween , {
				ImageTransparency = 0
			})

			NeverLose.PlayAnimate(WindowName , SlowyTween , {
				TextTransparency = 0
			})

			NeverLose.PlayAnimate(WindowContent , SlowyTween , {
				TextTransparency = 0.650
			})

			NeverLose.PlayAnimate(LineFrame , SlowyTween , {
				BackgroundTransparency = 0.650
			})

			NeverLose.PlayAnimate(AccountProfile , SlowyTween , {
				ImageTransparency = 0
			})

			NeverLose.PlayAnimate(AccountName , SlowyTween , {
				TextTransparency = 0
			})

			NeverLose.PlayAnimate(ExpireLabel , SlowyTween , {
				TextTransparency = 0.650
			})

			NeverLose.PlayAnimate(LineFrame_2 , SlowyTween , {
				BackgroundTransparency = 0.650
			})

			NeverLose.PlayAnimate(UserSettingButton , SlowyTween , {
				TextTransparency = 0.5
			})

			NeverLose.PlayAnimate(RightMenuFrame , SlowyTween , {
				BackgroundTransparency = 0.600
			})

			NeverLose.PlayAnimate(UIStroke , SlowyTween , {
				Transparency = 0.650
			})

			NeverLose.PlayAnimate(LineFrame_3 , SlowyTween , {
				BackgroundTransparency = 0.650
			})

			NeverLose.PlayAnimate(ConfigFrame , SlowyTween , {
				BackgroundTransparency = 0.750
			})

			NeverLose.PlayAnimate(UIStroke_2 , SlowyTween , {
				Transparency = 0.650
			})

			NeverLose.PlayAnimate(ConfigIcon , SlowyTween , {
				TextTransparency = 0.250
			})

			NeverLose.PlayAnimate(LineFrame_4 , SlowyTween , {
				BackgroundTransparency = 0.650
			})

			NeverLose.PlayAnimate(ConfigName , SlowyTween , {
				TextTransparency = 0.350
			})

			NeverLose.PlayAnimate(ConfigBthIcon , SlowyTween , {
				TextTransparency = 0.250
			})

			NeverLose.PlayAnimate(SearchIcon , SlowyTween , {
				TextTransparency = 0.250
			})

			NeverLose.PlayAnimate(SearchBox , SlowyTween , {
				TextTransparency = 0.350
			})

			Window.Shadow:Render(true);
		else

			NeverLose.PlayAnimate(WindowFrame , SlowyTween , {
				BackgroundTransparency = 1,
				Size = Window.Size + UDim2.fromOffset(-15,-15)
			})

			NeverLose.PlayAnimate(LogoImage , SlowyTween , {
				ImageTransparency = 1
			})

			NeverLose.PlayAnimate(WindowName , SlowyTween , {
				TextTransparency = 1
			})

			NeverLose.PlayAnimate(WindowContent , SlowyTween , {
				TextTransparency = 1
			})

			NeverLose.PlayAnimate(LineFrame , SlowyTween , {
				BackgroundTransparency = 1
			})

			NeverLose.PlayAnimate(AccountProfile , SlowyTween , {
				ImageTransparency = 1
			})

			NeverLose.PlayAnimate(AccountName , SlowyTween , {
				TextTransparency = 1
			})

			NeverLose.PlayAnimate(ExpireLabel , SlowyTween , {
				TextTransparency = 1
			})

			NeverLose.PlayAnimate(LineFrame_2 , SlowyTween , {
				BackgroundTransparency = 1
			})

			NeverLose.PlayAnimate(UserSettingButton , SlowyTween , {
				TextTransparency = 1
			})

			NeverLose.PlayAnimate(RightMenuFrame , SlowyTween , {
				BackgroundTransparency = 1
			})

			NeverLose.PlayAnimate(UIStroke , SlowyTween , {
				Transparency = 1
			})

			NeverLose.PlayAnimate(LineFrame_3 , SlowyTween , {
				BackgroundTransparency = 1
			})

			NeverLose.PlayAnimate(ConfigFrame , SlowyTween , {
				BackgroundTransparency = 1
			})

			NeverLose.PlayAnimate(UIStroke_2 , SlowyTween , {
				Transparency = 1
			})

			NeverLose.PlayAnimate(ConfigIcon , SlowyTween , {
				TextTransparency = 1
			})

			NeverLose.PlayAnimate(LineFrame_4 , SlowyTween , {
				BackgroundTransparency = 1
			})

			NeverLose.PlayAnimate(ConfigName , SlowyTween , {
				TextTransparency = 1
			})

			NeverLose.PlayAnimate(ConfigBthIcon , SlowyTween , {
				TextTransparency = 1
			})

			NeverLose.PlayAnimate(SearchIcon , SlowyTween , {
				TextTransparency = 1
			})

			NeverLose.PlayAnimate(SearchBox , SlowyTween , {
				TextTransparency = 1
			})

			Window.Shadow:Render(false);
		end;
	end);

	Window.Shadow = NeverLose:CreateShadow(WindowFrame);
	Window.Shadow:Render(false);

	UITask.delay(0.25,function()
		WindowFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		Window:SetRender(true);
		NeverLose:AddSignal(Window.Signal:Connect(LPH_NO_VIRTUALIZE(function(...)
			Window:SetRender(...);
		end)))
	end)

	if NeverLose.EnabledBlur then
		NeverLose:CreateBlurModule(WindowFrame,Window.Signal);
	end;

	do
		local Frame = UIInstance.new("Frame")

		Frame.Parent = WindowFrame
		Frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Frame.BorderSizePixel = 0
		Frame.Size = UDim2.new(1, 0, 0, 50)
		Frame.ZIndex = 7
		Frame.BackgroundTransparency = 1;

		NeverLose.Drag(Frame , WindowFrame , 0.15)
	end

	UICorner.Parent = WindowFrame

	LeftMenuFrame.Name = NeverLose.RandomString();
	LeftMenuFrame.Parent = WindowFrame
	LeftMenuFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	LeftMenuFrame.BackgroundTransparency = 1.000
	LeftMenuFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LeftMenuFrame.BorderSizePixel = 0
	LeftMenuFrame.Size = UDim2.new(0, 175, 1, 0)

	HeadFrame.Name = NeverLose.RandomString();
	HeadFrame.Parent = LeftMenuFrame
	HeadFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	HeadFrame.BackgroundTransparency = 1.000
	HeadFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	HeadFrame.BorderSizePixel = 0
	HeadFrame.Size = UDim2.new(1, 0, 0, 50)
	HeadFrame.ZIndex = 7

	LogoImage.Name = NeverLose.RandomString();
	LogoImage.Parent = HeadFrame
	LogoImage.AnchorPoint = Vector2.new(0, 0.5)
	LogoImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	LogoImage.BackgroundTransparency = 1.000
	LogoImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LogoImage.BorderSizePixel = 0
	LogoImage.Position = UDim2.new(0, 10, 0.5, 0)
	LogoImage.Size = UDim2.new(0, 35, 0, 35)
	LogoImage.ZIndex = 7
	LogoImage.Image = Window.Logo
	LogoImage.ImageColor3 = NeverLose.IconColor

	UICorner_2.CornerRadius = UDim.new(0, 7)
	UICorner_2.Parent = LogoImage

	WindowName.Name = NeverLose.RandomString();
	WindowName.Parent = HeadFrame
	WindowName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	WindowName.BackgroundTransparency = 1.000
	WindowName.BorderColor3 = Color3.fromRGB(0, 0, 0)
	WindowName.BorderSizePixel = 0
	WindowName.Position = UDim2.new(0, 55, 0, 4)
	WindowName.Size = UDim2.new(0, 200, 0, 25)
	WindowName.ZIndex = 7
	WindowName.Font = Enum.Font.GothamBold
	WindowName.Text = Window.Name
	WindowName.TextColor3 = Color3.fromRGB(255, 255, 255)
	WindowName.TextSize = 18.000
	WindowName.TextXAlignment = Enum.TextXAlignment.Left

	WindowContent.Name = NeverLose.RandomString();
	WindowContent.Parent = HeadFrame
	WindowContent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	WindowContent.BackgroundTransparency = 1.000
	WindowContent.BorderColor3 = Color3.fromRGB(0, 0, 0)
	WindowContent.BorderSizePixel = 0
	WindowContent.Position = UDim2.new(0, 55, 0, 25)
	WindowContent.Size = UDim2.new(0, 200, 0, 15)
	WindowContent.ZIndex = 7
	WindowContent.Font = Enum.Font.GothamBold
	WindowContent.Text = Window.Content
	WindowContent.TextColor3 = Color3.fromRGB(255, 255, 255)
	WindowContent.TextSize = 9.000
	WindowContent.TextTransparency = 0.650
	WindowContent.TextXAlignment = Enum.TextXAlignment.Left

	LineFrame.Name = NeverLose.RandomString();
	LineFrame.Parent = HeadFrame
	LineFrame.AnchorPoint = Vector2.new(0.5, 1)
	LineFrame.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
	LineFrame.BackgroundTransparency = 0.650
	LineFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LineFrame.BorderSizePixel = 0
	LineFrame.Position = UDim2.new(0.5, 0, 1, 0)
	LineFrame.Size = UDim2.new(1, -10, 0, 1)
	LineFrame.ZIndex = 5

	LeftScrollingFrame.Name = NeverLose.RandomString();
	LeftScrollingFrame.Parent = LeftMenuFrame
	LeftScrollingFrame.Active = true
	LeftScrollingFrame.AnchorPoint = Vector2.new(0.5, 0)
	LeftScrollingFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	LeftScrollingFrame.BackgroundTransparency = 1.000
	LeftScrollingFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LeftScrollingFrame.BorderSizePixel = 0
	LeftScrollingFrame.Position = UDim2.new(0.5, 0, 0, 60)
	LeftScrollingFrame.Size = UDim2.new(1, -10, 1, -115)
	LeftScrollingFrame.ZIndex = 7
	LeftScrollingFrame.ScrollBarThickness = 0

	UIListLayout.Parent = LeftScrollingFrame
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, 5)

	NeverLose:AddSignal(UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(LPH_NO_VIRTUALIZE(function()
		LeftScrollingFrame.CanvasSize = UDim2.fromOffset(0,UIListLayout.AbsoluteContentSize.Y + 1)
	end)))

	BottomFrame.Name = NeverLose.RandomString();
	BottomFrame.Parent = LeftMenuFrame
	BottomFrame.AnchorPoint = Vector2.new(0, 1)
	BottomFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	BottomFrame.BackgroundTransparency = 1.000
	BottomFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	BottomFrame.BorderSizePixel = 0
	BottomFrame.Position = UDim2.new(0, 0, 1, 0)
	BottomFrame.Size = UDim2.new(1, 0, 0, 50)
	BottomFrame.ZIndex = 7

	AccountProfile.Name = NeverLose.RandomString();
	AccountProfile.Parent = BottomFrame
	AccountProfile.AnchorPoint = Vector2.new(0, 0.5)
	AccountProfile.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	AccountProfile.BackgroundTransparency = 1.000
	AccountProfile.BorderColor3 = Color3.fromRGB(0, 0, 0)
	AccountProfile.BorderSizePixel = 0
	AccountProfile.Position = UDim2.new(0, 10, 0.5, 0)
	AccountProfile.Size = UDim2.new(0, 35, 0, 35)
	AccountProfile.ZIndex = 7
	AccountProfile.Image = NeverLose.UserProfile or ""

	UICorner_3.CornerRadius = UDim.new(1, 0)
	UICorner_3.Parent = AccountProfile

	AccountName.Name = NeverLose.RandomString();
	AccountName.Parent = BottomFrame
	AccountName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	AccountName.BackgroundTransparency = 1.000
	AccountName.BorderColor3 = Color3.fromRGB(0, 0, 0)
	AccountName.BorderSizePixel = 0
	AccountName.Position = UDim2.new(0, 55, 0, 5)
	AccountName.Size = UDim2.new(0, 100, 0, 25)
	AccountName.ZIndex = 7
	AccountName.Font = Enum.Font.GothamBold
	AccountName.Text = ""
	AccountName.TextColor3 = Color3.fromRGB(255, 255, 255)
	AccountName.TextSize = 14.000
	AccountName.TextXAlignment = Enum.TextXAlignment.Left
	AccountName.TextTruncate = Enum.TextTruncate.SplitWord;

	ExpireLabel.Name = NeverLose.RandomString();
	ExpireLabel.Parent = BottomFrame
	ExpireLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ExpireLabel.BackgroundTransparency = 1.000
	ExpireLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ExpireLabel.BorderSizePixel = 0
	ExpireLabel.Position = UDim2.new(0, 55, 0, 25)
	ExpireLabel.Size = UDim2.new(0, 200, 0, 15)
	ExpireLabel.ZIndex = 7
	ExpireLabel.Font = Enum.Font.GothamBold
	ExpireLabel.Text = "never"
	ExpireLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	ExpireLabel.TextSize = 10.000
	ExpireLabel.TextTransparency = 0.650
	ExpireLabel.TextXAlignment = Enum.TextXAlignment.Left

	LineFrame_2.Name = NeverLose.RandomString();
	LineFrame_2.Parent = BottomFrame
	LineFrame_2.AnchorPoint = Vector2.new(0.5, 0)
	LineFrame_2.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
	LineFrame_2.BackgroundTransparency = 0.650
	LineFrame_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LineFrame_2.BorderSizePixel = 0
	LineFrame_2.Position = UDim2.new(0.5, 0, 0, 0)
	LineFrame_2.Size = UDim2.new(1, -10, 0, 1)
	LineFrame_2.ZIndex = 5

	UserSettingButton.Name = NeverLose.RandomString();
	UserSettingButton.Parent = BottomFrame
	UserSettingButton.AnchorPoint = Vector2.new(1, 0.5)
	UserSettingButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	UserSettingButton.BackgroundTransparency = 1.000
	UserSettingButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
	UserSettingButton.BorderSizePixel = 0
	UserSettingButton.Position = UDim2.new(1, -7, 0.5, 0)
	UserSettingButton.Size = UDim2.new(0, 25, 0, 25)
	UserSettingButton.ZIndex = 7
	UserSettingButton.FontFace = NeverLose.BuiltInBold
	UserSettingButton.Text = "chevron-large-right"
	UserSettingButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	UserSettingButton.TextSize = 13.000
	UserSettingButton.TextTransparency = 0.5

	NeverLose:AddSignal(BottomFrame.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
		NeverLose.PlayAnimate(UserSettingButton,SlowyTween , {
			TextTransparency = 0.25
		})		
	end)))

	NeverLose:AddSignal(BottomFrame.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
		NeverLose.PlayAnimate(UserSettingButton,SlowyTween , {
			TextTransparency = 0.5
		})		
	end)))

	RightMenuFrame.Name = NeverLose.RandomString();
	RightMenuFrame.Parent = WindowFrame
	RightMenuFrame.BackgroundColor3 = Color3.fromRGB(8, 8, 13)
	RightMenuFrame.BackgroundTransparency = 0.600
	RightMenuFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	RightMenuFrame.BorderSizePixel = 0
	RightMenuFrame.ClipsDescendants = true
	RightMenuFrame.Position = UDim2.new(0, 176, 0, 0)
	RightMenuFrame.Size = UDim2.new(1, -176, 1, 0)
	RightMenuFrame.ZIndex = 8

	UIStroke.Transparency = 0.650
	UIStroke.Color = Color3.fromRGB(45, 48, 58)
	UIStroke.Parent = RightMenuFrame

	UICorner_4.CornerRadius = UDim.new(0, 13)
	UICorner_4.Parent = RightMenuFrame

	RightHeader.Name = NeverLose.RandomString();
	RightHeader.Parent = RightMenuFrame
	RightHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	RightHeader.BackgroundTransparency = 1.000
	RightHeader.BorderColor3 = Color3.fromRGB(0, 0, 0)
	RightHeader.BorderSizePixel = 0
	RightHeader.Size = UDim2.new(1, 0, 0, 50)
	RightHeader.ZIndex = 9

	LineFrame_3.Name = NeverLose.RandomString();
	LineFrame_3.Parent = RightHeader
	LineFrame_3.AnchorPoint = Vector2.new(0.5, 1)
	LineFrame_3.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
	LineFrame_3.BackgroundTransparency = 0.650
	LineFrame_3.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LineFrame_3.BorderSizePixel = 0
	LineFrame_3.Position = UDim2.new(0.5, 0, 1, 0)
	LineFrame_3.Size = UDim2.new(1, -10, 0, 1)
	LineFrame_3.ZIndex = 9

	ConfigFrame.Name = NeverLose.RandomString();
	ConfigFrame.Parent = RightHeader
	ConfigFrame.AnchorPoint = Vector2.new(0, 0.5)
	ConfigFrame.BackgroundColor3 = Color3.fromRGB(13, 17, 22)
	ConfigFrame.BackgroundTransparency = 0.750
	ConfigFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ConfigFrame.BorderSizePixel = 0
	ConfigFrame.Position = UDim2.new(0, 10, 0.5, 0)
	ConfigFrame.Size = UDim2.new(0, 115, 0, 30)
	ConfigFrame.ZIndex = 9

	UIStroke_2.Transparency = 0.650
	UIStroke_2.Color = Color3.fromRGB(45, 48, 58)
	UIStroke_2.Parent = ConfigFrame

	UICorner_5.CornerRadius = UDim.new(0, 4)
	UICorner_5.Parent = ConfigFrame

	ConfigIcon.Name = NeverLose.RandomString();
	ConfigIcon.Parent = ConfigFrame
	ConfigIcon.AnchorPoint = Vector2.new(0, 0.5)
	ConfigIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ConfigIcon.BackgroundTransparency = 1.000
	ConfigIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ConfigIcon.BorderSizePixel = 0
	ConfigIcon.Position = UDim2.new(0, 2, 0.5, 0)
	ConfigIcon.Size = UDim2.new(0, 25, 0, 25)
	ConfigIcon.ZIndex = 9
	ConfigIcon.FontFace = NeverLose.BuiltInBold
	ConfigIcon.Text = "floppy-disk"
	ConfigIcon.TextColor3 = Color3.fromRGB(223, 223, 223)
	ConfigIcon.TextSize = 16.000
	ConfigIcon.TextTransparency = 0.250
	ConfigIcon.TextWrapped = true

	LineFrame_4.Name = NeverLose.RandomString();
	LineFrame_4.Parent = ConfigFrame
	LineFrame_4.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
	LineFrame_4.BackgroundTransparency = 0.650
	LineFrame_4.BorderColor3 = Color3.fromRGB(0, 0, 0)
	LineFrame_4.BorderSizePixel = 0
	LineFrame_4.Position = UDim2.new(0, 30, 0, 0)
	LineFrame_4.Size = UDim2.new(0, 1, 1, 0)

	ConfigName.Name = NeverLose.RandomString();
	ConfigName.Parent = ConfigFrame
	ConfigName.AnchorPoint = Vector2.new(0, 0.5)
	ConfigName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ConfigName.BackgroundTransparency = 1.000
	ConfigName.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ConfigName.BorderSizePixel = 0
	ConfigName.Position = UDim2.new(0, 40, 0.5, 0)
	ConfigName.Size = UDim2.new(1, -7, 0, 15)
	ConfigName.ZIndex = 9
	ConfigName.Font = Enum.Font.GothamMedium
	ConfigName.Text = "Default"
	ConfigName.TextColor3 = Color3.fromRGB(255, 255, 255)
	ConfigName.TextSize = 12.000
	ConfigName.TextTransparency = 0.350
	ConfigName.TextXAlignment = Enum.TextXAlignment.Left

	ConfigBthIcon.Name = NeverLose.RandomString();
	ConfigBthIcon.Parent = ConfigFrame
	ConfigBthIcon.AnchorPoint = Vector2.new(1, 0.5)
	ConfigBthIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	ConfigBthIcon.BackgroundTransparency = 1.000
	ConfigBthIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
	ConfigBthIcon.BorderSizePixel = 0
	ConfigBthIcon.Position = UDim2.new(1, -2, 0.5, 0)
	ConfigBthIcon.Size = UDim2.new(0, 25, 0, 25)
	ConfigBthIcon.ZIndex = 9
	ConfigBthIcon.FontFace = NeverLose.BuiltInBold
	ConfigBthIcon.Text = "chevron-small-down"
	ConfigBthIcon.TextColor3 = Color3.fromRGB(223, 223, 223)
	ConfigBthIcon.TextSize = 16.000
	ConfigBthIcon.TextTransparency = 0.250
	ConfigBthIcon.TextWrapped = true

	SearchFrame.Name = NeverLose.RandomString();
	SearchFrame.Parent = RightHeader
	SearchFrame.AnchorPoint = Vector2.new(1, 0.5)
	SearchFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	SearchFrame.BackgroundTransparency = 1.000
	SearchFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	SearchFrame.BorderSizePixel = 0
	SearchFrame.ClipsDescendants = true
	SearchFrame.Position = UDim2.new(1, -10, 0.5, 0)
	SearchFrame.Size = UDim2.new(0, 30, 0, 30)
	SearchFrame.ZIndex = 12

	SearchIcon.Name = NeverLose.RandomString();
	SearchIcon.Parent = SearchFrame
	SearchIcon.AnchorPoint = Vector2.new(0, 0.5)
	SearchIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	SearchIcon.BackgroundTransparency = 1.000
	SearchIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
	SearchIcon.BorderSizePixel = 0
	SearchIcon.Position = UDim2.new(0, 2, 0.5, 0)
	SearchIcon.Size = UDim2.new(0, 25, 0, 25)
	SearchIcon.ZIndex = 12
	SearchIcon.FontFace = NeverLose.BuiltInBold
	SearchIcon.Text = "magnifying-glass"
	SearchIcon.TextColor3 = Color3.fromRGB(223, 223, 223)
	SearchIcon.TextSize = 14.000
	SearchIcon.TextTransparency = 0.45
	SearchIcon.TextWrapped = true

	SearchBox.Name = NeverLose.RandomString();
	SearchBox.Parent = SearchFrame
	SearchBox.AnchorPoint = Vector2.new(0, 0.5)
	SearchBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	SearchBox.BackgroundTransparency = 1.000
	SearchBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
	SearchBox.BorderSizePixel = 0
	SearchBox.Position = UDim2.new(0, 35, 0.5, 0)
	SearchBox.Size = UDim2.new(1, -35, 0, 25)
	SearchBox.ZIndex = 12
	SearchBox.ClearTextOnFocus = false
	SearchBox.Font = Enum.Font.GothamMedium
	SearchBox.PlaceholderText = "Search"
	SearchBox.Text = ""
	SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
	SearchBox.TextSize = 13.000
	SearchBox.TextTransparency = 1
	SearchBox.TextXAlignment = Enum.TextXAlignment.Left

	TabContainer.Name = NeverLose.RandomString();
	TabContainer.Parent = RightMenuFrame
	TabContainer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	TabContainer.BackgroundTransparency = 1.000
	TabContainer.BorderColor3 = Color3.fromRGB(0, 0, 0)
	TabContainer.BorderSizePixel = 0
	TabContainer.ClipsDescendants = true
	TabContainer.Position = UDim2.new(0, 0, 0, 50)
	TabContainer.Size = UDim2.new(1, 0, 1, -50)
	TabContainer.ZIndex = 5

	do
		Window.Searching = false;
		local Input = NeverLose:CreateInput(SearchIcon , LPH_NO_VIRTUALIZE(function()
			Window.Searching = not Window.Searching;

			if Window.Searching then
				NeverLose.PlayAnimate(SearchFrame , VSlowTween , {
					Size = UDim2.new(0, 220, 0, 30)
				})

				NeverLose.PlayAnimate(SearchIcon , SlowyTween , {
					TextTransparency = 0.25
				})

				NeverLose.PlayAnimate(SearchBox , VSlowTween , {
					TextTransparency = 0.350
				})
			else
				NeverLose.PlayAnimate(SearchFrame , VSlowTween , {
					Size = UDim2.new(0, 30, 0, 30)
				})

				NeverLose.PlayAnimate(SearchIcon , SlowyTween , {
					TextTransparency = 0.45
				})

				NeverLose.PlayAnimate(SearchBox , SlowyTween , {
					TextTransparency = 1
				})

				SearchBox.Text = "";
			end;
		end));	

		local wati_for_finish = tick();
		local last_thread;
		local max_time = 0.2;

		NeverLose:AddSignal(SearchBox:GetPropertyChangedSignal('Text'):Connect(LPH_NO_VIRTUALIZE(function()
			if not SearchBox.Text:byte() then
				for i,v in next , NeverLose.NameRegisitry do
					v.Root.Visible = true;
				end;

				return;	
			end;

			wati_for_finish = tick();

			if last_thread then
				UITask.cancel(last_thread);
				last_thread = nil;
			end;

			last_thread = UITask.delay(max_time,function()
				if SearchBox.Text:byte() and (tick() - wati_for_finish) > max_time then
					for i,v in next , NeverLose.NameRegisitry do
						if string.find(string.lower(v.Idx) , string.lower(SearchBox.Text), 1, true) then
							v.Root.Visible = true;
						else
							v.Root.Visible = false;
						end;
					end;
				end;
			end);
		end)));

		NeverLose:AddSignal(Input.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(SearchIcon , SlowyTween , {
				TextTransparency = 0.25
			})
		end)))

		NeverLose:AddSignal(Input.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
			if Window.Searching then
				NeverLose.PlayAnimate(SearchIcon , SlowyTween , {
					TextTransparency = 0.25
				})
			else
				NeverLose.PlayAnimate(SearchIcon , SlowyTween , {
					TextTransparency = 0.45
				})
			end;
		end)));
	end;

	if Window.Enable3DRenderer then
		local Part = UIInstance.new('Part');

		Part.Name = NeverLose.RandomString();
		Part.Anchored = true;
		Part.Transparency = 1;
		Part.CanCollide = false;
		Part.CanTouch = false;
		Part.AudioCanCollide = false;
		Part.CollisionGroup = NeverLose.RandomString();
		Part.CFrame = CFrame.new(0,0,0);
		Part.Size = Vector3.zero;

		local SurfaceGui = UIInstance.new("SurfaceGui")

		SurfaceGui.Parent = NeverLose.ScreenGui;
		SurfaceGui.Adornee = Part;
		SurfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		SurfaceGui.AlwaysOnTop = true
		SurfaceGui.LightInfluence = 1.000
		SurfaceGui.ZIndexBehavior = Enum.ZIndexBehavior.Global;
		SurfaceGui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize;
		SurfaceGui.PixelsPerStud = 40;

		Window.SurfaceGui = SurfaceGui;
		NeverLose.GlobalSurfaceGui = SurfaceGui;

		local PerfectScale = Vector2.new(1920 , 1080 + 300)

		Window.Load3DBlock = LPH_NO_VIRTUALIZE(function()
			if not Window.Signal:GetValue() then
				local _,OnScreen = CurrentCamera:WorldToViewportPoint(Part.Position);

				if OnScreen then
					NeverLose.PlayAnimate(Part,VSlowTween , {
						CFrame = CurrentCamera.CFrame * CFrame.new(0,0,-15) * CFrame.Angles(0,math.rad(180),0);
					});
				end;

				return
			end;

			local Dimensions = 50;

			local XY_Incom = Vector2.new(PerfectScale.X + 5, PerfectScale.Y * 1.35) / (Dimensions / 2);
			local PerfectDistance = XY_Incom.Magnitude;
			local SizeIndicator = PerfectDistance / 1.35;

			Part.Parent = NeverLose.BlurModuleParent or workspace;

			NeverLose.PlayAnimate(Part,VSlowTween , {
				CFrame = (CurrentCamera.CFrame * CFrame.new(0,0,-25)) * CFrame.Angles(0,math.rad(180),0);
			});

			Part.Size = Vector3.new(PerfectScale.X / SizeIndicator,PerfectScale.Y / SizeIndicator,0);
		end);

		function Window:Set3DRender(val)
			Window.__3DRender = val;
			NeverLose.Global3DRenderMode = val;

			if val then
				Window.Load3DBlock();
			else


				Part.Parent = nil;
			end;

			renderParentWindow();
		end;
	end;

	function Window:AddTabLabel(Name: string)
		local TabLabel = UIInstance.new("TextLabel")

		TabLabel.Name = NeverLose.RandomString()
		TabLabel.Parent = LeftScrollingFrame
		TabLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TabLabel.BackgroundTransparency = 1.000
		TabLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabLabel.BorderSizePixel = 0
		TabLabel.Size = UDim2.new(1, -7, 0, 15)
		TabLabel.ZIndex = 8
		TabLabel.Font = Enum.Font.GothamMedium
		TabLabel.Text = Name
		TabLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		TabLabel.TextSize = 11.000
		TabLabel.TextTransparency = 0.500
		TabLabel.TextXAlignment = Enum.TextXAlignment.Left

		local SetRender = LPH_NO_VIRTUALIZE(function(val)
			if val then
				NeverLose.PlayAnimate(TabLabel , SlowyTween,{
					TextTransparency = 0.500
				})
			else
				NeverLose.PlayAnimate(TabLabel , SlowyTween,{
					TextTransparency = 1
				})
			end
		end)

		SetRender(Window.Signal:GetValue());

		return Window.Signal:Connect(SetRender);
	end;

	function Window:AddTab(Config)
		Config = NeverLose:ProcessParams(Config , {
			Icon = "crosshairs",
			Name = "Tab",
			Type = "Double"
		});

		local Tab = {
			Signal = NeverLose:CreateSignal(false);
		};

		local TabButton = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local TabIcon = UIInstance.new("TextLabel")
		local TabContentLabel = UIInstance.new("TextLabel")

		Tab.Idx = TabButton;

		TabButton.Name = NeverLose.RandomString();
		TabButton.Parent = LeftScrollingFrame
		TabButton.BackgroundColor3 = Color3.fromRGB(41, 45, 49)
		TabButton.BackgroundTransparency = 0.500
		TabButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabButton.BorderSizePixel = 0
		TabButton.Size = UDim2.new(1, -1, 0, 30)
		TabButton.ZIndex = 8

		UICorner.CornerRadius = UDim.new(0, 6)
		UICorner.Parent = TabButton

		TabIcon.Name = NeverLose.RandomString();
		TabIcon.Parent = TabButton
		TabIcon.AnchorPoint = Vector2.new(0, 0.5)
		TabIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TabIcon.BackgroundTransparency = 1.000
		TabIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabIcon.BorderSizePixel = 0
		TabIcon.Position = UDim2.new(0, 2, 0.5, 0)
		TabIcon.Size = UDim2.new(0, 25, 0, 25)
		TabIcon.ZIndex = 9
		TabIcon.FontFace = NeverLose.BuiltInBold
		TabIcon.Text = Config.Icon;
		TabIcon.TextColor3 = NeverLose.AccentColor
		TabIcon.TextSize = 16.000
		TabIcon.TextWrapped = true

		TabContentLabel.Name = NeverLose.RandomString();
		TabContentLabel.Parent = TabButton
		TabContentLabel.AnchorPoint = Vector2.new(0, 0.5)
		TabContentLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TabContentLabel.BackgroundTransparency = 1.000
		TabContentLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabContentLabel.BorderSizePixel = 0
		TabContentLabel.Position = UDim2.new(0, 30, 0.5, 0)
		TabContentLabel.Size = UDim2.new(1, -7, 0, 15)
		TabContentLabel.ZIndex = 9
		TabContentLabel.Font = Enum.Font.GothamMedium
		TabContentLabel.Text = Config.Name
		TabContentLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		TabContentLabel.TextSize = 12.000
		TabContentLabel.TextXAlignment = Enum.TextXAlignment.Left

		local TabFrame = UIInstance.new("Frame")
		local LeftScroll = UIInstance.new("ScrollingFrame")
		local UIListLayout = UIInstance.new("UIListLayout")
		local RightScroll = UIInstance.new("ScrollingFrame")
		local UIListLayout_2 = UIInstance.new("UIListLayout")

		TabFrame.Name = NeverLose.RandomString();
		TabFrame.Parent = TabContainer
		TabFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		TabFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TabFrame.BackgroundTransparency = 1.000
		TabFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TabFrame.BorderSizePixel = 0
		TabFrame.ClipsDescendants = true
		TabFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		TabFrame.Size = UDim2.new(1, 0, 1, 0)
		TabFrame.Visible = true;

		LeftScroll.Name = NeverLose.RandomString();
		LeftScroll.Parent = TabFrame
		LeftScroll.Active = true
		LeftScroll.AnchorPoint = Vector2.new(0.5, 0.5)
		LeftScroll.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		LeftScroll.BackgroundTransparency = 1.000
		LeftScroll.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LeftScroll.BorderSizePixel = 0
		LeftScroll.ClipsDescendants = false
		LeftScroll.Position = UDim2.new(0.25, 0, 0.5, 0)
		LeftScroll.Size = UDim2.new(0.5, 0, 1, -5)
		LeftScroll.ScrollBarThickness = 0

		UIListLayout.Parent = LeftScroll
		UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout.Padding = UDim.new(0, 5)

		NeverLose:AddSignal(UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(LPH_NO_VIRTUALIZE(function()
			LeftScroll.CanvasSize = UDim2.fromOffset(0,UIListLayout.AbsoluteContentSize.Y + 1)
		end)))

		RightScroll.Name = NeverLose.RandomString();
		RightScroll.Parent = TabFrame
		RightScroll.Active = true
		RightScroll.AnchorPoint = Vector2.new(0.5, 0.5)
		RightScroll.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		RightScroll.BackgroundTransparency = 1.000
		RightScroll.BorderColor3 = Color3.fromRGB(0, 0, 0)
		RightScroll.BorderSizePixel = 0
		RightScroll.ClipsDescendants = false
		RightScroll.Position = UDim2.new(0.75, 0, 0.5, 0)
		RightScroll.Size = UDim2.new(0.5, 0, 1, -5)
		RightScroll.ScrollBarThickness = 0

		UIListLayout_2.Parent = RightScroll
		UIListLayout_2.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout_2.Padding = UDim.new(0, 5)

		if Config.Type == "Single" then
			UIListLayout_2:Destroy();
			RightScroll:Destroy();
			RightScroll = LeftScroll;
			UIListLayout_2 = UIListLayout;
			LeftScroll.Size = UDim2.new(1, 0, 1, -5);
			LeftScroll.Position = UDim2.new(0.5, 0, 0.5, 0)
		else
			NeverLose:AddSignal(UIListLayout_2:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(LPH_NO_VIRTUALIZE(function()
				RightScroll.CanvasSize = UDim2.fromOffset(0,UIListLayout_2.AbsoluteContentSize.Y + 1)
			end)))
		end;

		NeverLose:AddSignal(TabIcon:GetPropertyChangedSignal('TextTransparency'):Connect(LPH_NO_VIRTUALIZE(function()
			if TabIcon.TextTransparency > 0.4 then
				UIListLayout.Parent = nil;
				UIListLayout_2.Parent = nil;
				TabFrame.Visible = false;
				TabFrame.Parent = nil
			else
				UIListLayout.Parent = LeftScroll;
				UIListLayout_2.Parent = RightScroll;
				TabFrame.Visible = true;
				TabFrame.Parent = TabContainer;
			end;
		end)));

		Tab.SetValue = LPH_NO_VIRTUALIZE(function(value)
			Tab.Signal:SetValue(value);

			if value then
				NeverLose.PlayAnimate(TabButton , SlowyTween , {
					BackgroundTransparency = 0.500
				})

				NeverLose.PlayAnimate(TabIcon , SlowyTween , {
					TextTransparency = 0,
					TextColor3 = NeverLose.AccentColor
				})

				NeverLose.PlayAnimate(TabContentLabel , SlowyTween , {
					TextTransparency = 0
				})
			else
				NeverLose.PlayAnimate(TabButton , SlowyTween , {
					BackgroundTransparency = 1
				})

				NeverLose.PlayAnimate(TabIcon , SlowyTween , {
					TextTransparency = 0.5,
					TextColor3 = Color3.fromRGB(252, 252, 252)
				})

				NeverLose.PlayAnimate(TabContentLabel , SlowyTween , {
					TextTransparency = 0.5
				})
			end;
		end);

		table.insert(Window.Tabs,Tab);

		if Window.Tabs[Window.CurrentTab] == Tab then
			Tab.SetValue(true)
		else
			Tab.SetValue(false);
		end;

		local over = NeverLose:CreateInput(TabButton,LPH_NO_VIRTUALIZE(function()
			for i,v in next , Window.Tabs do
				if v.Idx == TabButton then
					v.SetValue(true);
					Window.CurrentTab = i;
				else
					v.SetValue(false);
				end;
			end;
		end));

		NeverLose:AddSignal(over.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
			if Window.Tabs[Window.CurrentTab] == Tab then
				NeverLose.PlayAnimate(TabButton , SlowyTween , {
					BackgroundTransparency = 0.500
				})
			else
				NeverLose.PlayAnimate(TabButton , SlowyTween , {
					BackgroundTransparency = 0.8
				})
			end;
		end)))

		NeverLose:AddSignal(over.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
			if Window.Tabs[Window.CurrentTab] == Tab then
				NeverLose.PlayAnimate(TabButton , SlowyTween , {
					BackgroundTransparency = 0.500
				})
			else
				NeverLose.PlayAnimate(TabButton , SlowyTween , {
					BackgroundTransparency = 1
				})
			end;
		end)))

		Window.Signal:Connect(LPH_NO_VIRTUALIZE(function(value)
			if value then
				if Window.Tabs[Window.CurrentTab] == Tab then
					Tab.SetValue(true)
				else
					Tab.SetValue(false);
				end;
			else
				Tab.SetValue(false);

				NeverLose.PlayAnimate(TabButton , SlowyTween , {
					BackgroundTransparency = 1
				})

				NeverLose.PlayAnimate(TabIcon , SlowyTween , {
					TextTransparency = 1,
				})

				NeverLose.PlayAnimate(TabContentLabel , SlowyTween , {
					TextTransparency = 1
				})
			end;
		end));

		function Tab:AddSection(Config)
			Config = NeverLose:ProcessParams(Config , {
				Name = "SECTION",
				Position = 'left'
			});

			local SectionFrame = UIInstance.new("Frame")
			local SectionLabel = UIInstance.new("TextLabel")
			local SectionHandler = UIInstance.new("Frame")
			local UIStroke = UIInstance.new("UIStroke")
			local UICorner = UIInstance.new("UICorner")
			local UIListLayout = UIInstance.new("UIListLayout")

			SectionFrame.Name = NeverLose.RandomString();
			SectionFrame.Parent = (string.lower(Config.Position) == 'left' and LeftScroll) or RightScroll
			SectionFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			SectionFrame.BackgroundTransparency = 1.000
			SectionFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			SectionFrame.BorderSizePixel = 0
			SectionFrame.ClipsDescendants = true
			SectionFrame.Size = UDim2.new(1, -5, 0, 0)
			SectionFrame.ZIndex = 9

			SectionLabel.Name = NeverLose.RandomString();
			SectionLabel.Parent = SectionFrame
			SectionLabel.AnchorPoint = Vector2.new(0.5, 0)
			SectionLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			SectionLabel.BackgroundTransparency = 1.000
			SectionLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
			SectionLabel.BorderSizePixel = 0
			SectionLabel.Position = UDim2.new(0.5, 0, 0, 0)
			SectionLabel.Size = UDim2.new(1, -35, 0, 15)
			SectionLabel.ZIndex = 9
			SectionLabel.Font = Enum.Font.GothamMedium
			SectionLabel.Text = Config.Name
			SectionLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			SectionLabel.TextSize = 11.000
			SectionLabel.TextTransparency = 0.500
			SectionLabel.TextXAlignment = Enum.TextXAlignment.Left

			SectionHandler.Name = NeverLose.RandomString();
			SectionHandler.Parent = SectionFrame
			SectionHandler.AnchorPoint = Vector2.new(0.5, 0)
			SectionHandler.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
			SectionHandler.BackgroundTransparency = 0.500
			SectionHandler.BorderColor3 = Color3.fromRGB(0, 0, 0)
			SectionHandler.BorderSizePixel = 0
			SectionHandler.ClipsDescendants = true
			SectionHandler.Position = UDim2.new(0.5, 0, 0, 20)
			SectionHandler.Size = UDim2.new(1, -10, 1, -21)
			SectionHandler.ZIndex = 9

			UIStroke.Transparency = 0.650
			UIStroke.Color = Color3.fromRGB(45, 48, 58)
			UIStroke.Parent = SectionHandler

			UICorner.CornerRadius = UDim.new(0, 10)
			UICorner.Parent = SectionHandler

			UIListLayout.Parent = SectionHandler
			UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
			UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder

			UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(LPH_NO_VIRTUALIZE(function()


				if UIListLayout.AbsoluteContentSize.Y <= 1 then
					NeverLose.PlayAnimate(SectionFrame , VSlowTween , {
						Size = UDim2.new(1, -5, 0, 0)
					})
				else
					NeverLose.PlayAnimate(SectionFrame , VSlowTween , {
						Size = UDim2.new(1, -5, 0, UIListLayout.AbsoluteContentSize.Y + 19.5)
					})
				end;
			end));

			local Section = NeverLose:RegisiterItem(SectionHandler , Tab.Signal);
			Section.Root = SectionHandler;

			Section.SetRender = LPH_NO_VIRTUALIZE(function(value)
				if value then
					NeverLose.PlayAnimate(SectionLabel,SlowyTween,{
						TextTransparency = 0.500
					})

					NeverLose.PlayAnimate(SectionHandler,SlowyTween,{
						BackgroundTransparency = 0.500
					})

					NeverLose.PlayAnimate(UIStroke,SlowyTween,{
						Transparency = 0.650
					})
				else
					NeverLose.PlayAnimate(SectionLabel,SlowyTween,{
						TextTransparency = 1
					})

					NeverLose.PlayAnimate(SectionHandler,SlowyTween,{
						BackgroundTransparency = 1
					})

					NeverLose.PlayAnimate(UIStroke,SlowyTween,{
						Transparency = 1
					})
				end;
			end);

			Section.SetRender(Tab.Signal:GetValue());
			Tab.Signal:Connect(Section.SetRender);

			return Section;
		end;

		return Tab;
	end;

	function Window:_InitConfig()
		local ConfigSignal = NeverLose:CreateSignal(false);
		local ConfigLib = {
			Signals = {},
		};

		local ConfigMenu = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local UIListLayout = UIInstance.new("UIListLayout")
		local UIStroke = UIInstance.new("UIStroke")
		local InputFrame = UIInstance.new("Frame")
		local BasedLabel = UIInstance.new("TextLabel")
		local LineFrame = UIInstance.new("Frame")
		local BasedHandler = UIInstance.new("Frame")
		local UIListLayout_2 = UIInstance.new("UIListLayout")
		local TextInput = UIInstance.new("Frame")
		local UICorner_2 = UIInstance.new("UICorner")
		local UIStroke_2 = UIInstance.new("UIStroke")
		local TextBox = UIInstance.new("TextBox")
		local LoadConfig = UIInstance.new("Frame")
		local Icon = UIInstance.new("TextLabel")
		local UICorner_3 = UIInstance.new("UICorner")
		local UICorner_4 = UIInstance.new("UICorner")

		local shadow = NeverLose:CreateShadow(ConfigMenu);

		ConfigLib.SetRender = LPH_NO_VIRTUALIZE(function(value)
			if value then
				ConfigMenu.Position = UDim2.fromOffset(ConfigFrame.AbsolutePosition.X + 110 , ConfigFrame.AbsolutePosition.Y + 96)

				NeverLose.PlayAnimate(ConfigMenu , SlowyTween , {
					BackgroundTransparency = 0.035,
					Position = UDim2.fromOffset(ConfigFrame.AbsolutePosition.X + 110 , ConfigFrame.AbsolutePosition.Y + 95)
				})	

				NeverLose.PlayAnimate(UIStroke , SlowyTween , {
					Transparency = 0.650
				})
				NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
					TextTransparency = 0.200
				})	

				NeverLose.PlayAnimate(UIStroke_2 , SlowyTween , {
					Transparency = 0.65
				})	

				NeverLose.PlayAnimate(LineFrame , SlowyTween , {
					BackgroundTransparency = 0.650
				})	
				NeverLose.PlayAnimate(TextInput , SlowyTween , {
					BackgroundTransparency = 0
				})	
				NeverLose.PlayAnimate(TextBox , SlowyTween , {
					TextTransparency = 0.350
				})	
				NeverLose.PlayAnimate(Icon , SlowyTween , {
					TextTransparency = 0.350
				})	

				NeverLose.PlayAnimate(ConfigBthIcon , SlowyTween , {
					Rotation = 180
				})	

				shadow:Render(true)
			else
				NeverLose.PlayAnimate(ConfigBthIcon , SlowyTween , {
					Rotation = 0
				})

				NeverLose.PlayAnimate(ConfigMenu , SlowyTween , {
					BackgroundTransparency = 1,
					Position = UDim2.fromOffset(ConfigFrame.AbsolutePosition.X + 110 , ConfigFrame.AbsolutePosition.Y + 96)
				})	

				NeverLose.PlayAnimate(UIStroke_2 , SlowyTween , {
					Transparency = 1
				})	

				NeverLose.PlayAnimate(UIStroke , SlowyTween , {
					Transparency = 1
				})
				NeverLose.PlayAnimate(BasedLabel , SlowyTween , {
					TextTransparency = 1
				})	
				NeverLose.PlayAnimate(LineFrame , SlowyTween , {
					BackgroundTransparency = 1
				})	
				NeverLose.PlayAnimate(TextInput , SlowyTween , {
					BackgroundTransparency = 1
				})	
				NeverLose.PlayAnimate(TextBox , SlowyTween , {
					TextTransparency = 1
				})	
				NeverLose.PlayAnimate(Icon , SlowyTween , {
					TextTransparency = 1
				})	

				shadow:Render(false)
			end;
		end);

		NeverLose:AddSignal(ConfigMenu:GetPropertyChangedSignal('BackgroundTransparency'):Connect(LPH_NO_VIRTUALIZE(function()
			if ConfigMenu.BackgroundTransparency > 0.9 then
				ConfigMenu.Visible = false;
				UIListLayout.Parent = nil;
				ConfigMenu.Parent = nil;
			else

				ConfigMenu.Visible = true;
				UIListLayout.Parent = ConfigMenu

				if NeverLose.Global3DRenderMode then
					ConfigMenu.Parent = NeverLose.GlobalSurfaceGui;
				else
					ConfigMenu.Parent = NeverLose.ScreenGui;
				end;
			end
		end)))

		ConfigMenu.Name = NeverLose.RandomString();
		ConfigMenu.Parent = NeverLose.ScreenGui;
		ConfigMenu.AnchorPoint = Vector2.new(0.5, 0)
		ConfigMenu.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
		ConfigMenu.BackgroundTransparency = 0.035
		ConfigMenu.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ConfigMenu.BorderSizePixel = 0
		ConfigMenu.ClipsDescendants = true
		ConfigMenu.Position = UDim2.new(255,255,255,255)
		ConfigMenu.Size = UDim2.new(0, 220,0, 110)
		ConfigMenu.ZIndex = 151

		UICorner.CornerRadius = UDim.new(0, 10)
		UICorner.Parent = ConfigMenu

		UIListLayout.Parent = ConfigMenu
		UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout.Padding = UDim.new(0, 4)

		UIStroke.Transparency = 0.650
		UIStroke.Color = Color3.fromRGB(45, 48, 58)
		UIStroke.Parent = ConfigMenu

		InputFrame.Name = NeverLose.RandomString();
		InputFrame.Parent = ConfigMenu
		InputFrame.BackgroundColor3 = Color3.fromRGB(25, 27, 33)
		InputFrame.BackgroundTransparency = 1.000
		InputFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		InputFrame.BorderSizePixel = 0
		InputFrame.Size = UDim2.new(1, 0, 0, 30)
		InputFrame.ZIndex = 154

		BasedLabel.Name = NeverLose.RandomString();
		BasedLabel.Parent = InputFrame
		BasedLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		BasedLabel.BackgroundTransparency = 1.000
		BasedLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BasedLabel.BorderSizePixel = 0
		BasedLabel.Position = UDim2.new(0, 11, 0, 6)
		BasedLabel.Size = UDim2.new(0,1, 0, 15)
		BasedLabel.ZIndex = 154
		BasedLabel.Font = Enum.Font.GothamMedium
		BasedLabel.Text = "Config"
		BasedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		BasedLabel.TextSize = 13.000
		BasedLabel.TextTransparency = 0.200
		BasedLabel.TextXAlignment = Enum.TextXAlignment.Left

		LineFrame.Name = NeverLose.RandomString();
		LineFrame.Parent = InputFrame
		LineFrame.AnchorPoint = Vector2.new(0.5, 1)
		LineFrame.BackgroundColor3 = Color3.fromRGB(45, 48, 58)
		LineFrame.BackgroundTransparency = 0.650
		LineFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LineFrame.BorderSizePixel = 0
		LineFrame.Position = UDim2.new(0.5, 0, 1, 0)
		LineFrame.Size = UDim2.new(1, -20, 0, 1)
		LineFrame.ZIndex = 154

		BasedHandler.Name = NeverLose.RandomString();
		BasedHandler.Parent = InputFrame
		BasedHandler.AnchorPoint = Vector2.new(1, 0)
		BasedHandler.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		BasedHandler.BackgroundTransparency = 1.000
		BasedHandler.BorderColor3 = Color3.fromRGB(0, 0, 0)
		BasedHandler.BorderSizePixel = 0
		BasedHandler.Position = UDim2.new(1, -11, 0, 2)
		BasedHandler.Size = UDim2.new(1, -20, 0, 25)
		BasedHandler.ZIndex = 154

		UIListLayout_2.Parent = BasedHandler
		UIListLayout_2.FillDirection = Enum.FillDirection.Horizontal
		UIListLayout_2.HorizontalAlignment = Enum.HorizontalAlignment.Right
		UIListLayout_2.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout_2.VerticalAlignment = Enum.VerticalAlignment.Center
		UIListLayout_2.Padding = UDim.new(0, 5)

		NeverLose:AddSignal(UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(LPH_NO_VIRTUALIZE(function()
			if #ConfigLib.Signals <= 0 then
				NeverLose.PlayAnimate(ConfigMenu , SlowyTween , {
					Size = UDim2.new(0, 220,0, UIListLayout.AbsoluteContentSize.Y + 0);
				})
			else
				NeverLose.PlayAnimate(ConfigMenu , SlowyTween , {
					Size = UDim2.new(0, 220,0, UIListLayout.AbsoluteContentSize.Y + 5);
				})
			end;

		end)));

		TextInput.Name = NeverLose.RandomString();
		TextInput.Parent = BasedHandler
		TextInput.BackgroundColor3 = Color3.fromRGB(26, 28, 36)
		TextInput.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextInput.BorderSizePixel = 0
		TextInput.ClipsDescendants = true
		TextInput.Size = UDim2.new(0, 100, 0, 18)
		TextInput.ZIndex = 154

		UICorner_2.CornerRadius = UDim.new(0, 4)
		UICorner_2.Parent = TextInput

		UIStroke_2.Transparency = 0.650
		UIStroke_2.Color = Color3.fromRGB(45, 48, 58)
		UIStroke_2.Parent = TextInput

		TextBox.Parent = TextInput
		TextBox.AnchorPoint = Vector2.new(0, 0.5)
		TextBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TextBox.BackgroundTransparency = 1.000
		TextBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
		TextBox.BorderSizePixel = 0
		TextBox.Position = UDim2.new(0, 5, 0.5, 0)
		TextBox.Size = UDim2.new(1, -5, 0, 17)
		TextBox.ZIndex = 154
		TextBox.ClearTextOnFocus = false
		TextBox.Font = Enum.Font.GothamMedium
		TextBox.PlaceholderText = "Config Name ..."
		TextBox.Text = ""
		TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
		TextBox.TextSize = 11.000
		TextBox.TextTransparency = 0.350
		TextBox.TextXAlignment = Enum.TextXAlignment.Left

		LoadConfig.Name = NeverLose.RandomString();
		LoadConfig.Parent = BasedHandler
		LoadConfig.BackgroundColor3 = Color3.fromRGB(39, 40, 49)
		LoadConfig.BackgroundTransparency = 1.000
		LoadConfig.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LoadConfig.BorderSizePixel = 0
		LoadConfig.ClipsDescendants = true
		LoadConfig.Size = UDim2.new(0, 20, 0, 18)
		LoadConfig.ZIndex = 153

		Icon.Name = NeverLose.RandomString();
		Icon.Parent = LoadConfig
		Icon.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Icon.BackgroundTransparency = 1.000
		Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Icon.BorderSizePixel = 0
		Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
		Icon.Size = UDim2.new(1, 0, 1, 0)
		Icon.ZIndex = 153
		Icon.FontFace = NeverLose.BuiltInBold
		Icon.Text = "plus-large"
		Icon.TextColor3 = Color3.fromRGB(223, 223, 223)
		Icon.TextSize = 16.000
		Icon.TextTransparency = 0.350
		Icon.TextWrapped = true

		UICorner_3.CornerRadius = UDim.new(0, 4)
		UICorner_3.Parent = LoadConfig

		UICorner_4.CornerRadius = UDim.new(0, 10)
		UICorner_4.Parent = InputFrame

		local OpenButton = UIInstance.new("TextButton")
		local nestedCorner2 = UIInstance.new("UICorner")

		OpenButton.Name = NeverLose.RandomString();
		OpenButton.Parent = ConfigFrame
		OpenButton.AnchorPoint = Vector2.new(0, 0.5)
		OpenButton.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
		OpenButton.BackgroundTransparency = 1.000
		OpenButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
		OpenButton.BorderSizePixel = 0
		OpenButton.Position = UDim2.new(0, 31, 0.5, 0)
		OpenButton.Size = UDim2.new(1, -31, 1, 0)
		OpenButton.ZIndex = 10
		OpenButton.Font = Enum.Font.SourceSans
		OpenButton.Text = ""
		OpenButton.TextColor3 = Color3.fromRGB(0, 0, 0)
		OpenButton.TextSize = 14.000

		nestedCorner2.CornerRadius = UDim.new(0, 4)
		nestedCorner2.Parent = OpenButton

		ConfigLib.SetRender(false);
		ConfigSignal:Connect(ConfigLib.SetRender);
		ConfigLib.UnsafeThread = nil;
		ConfigLib.SelectedConfig = "Default";

		local UpdateSize = LPH_NO_VIRTUALIZE(function()
			local size = TextService:GetTextSize(ConfigName.Text , ConfigName.TextSize,ConfigName.Font,Vector2.new(math.huge,math.huge));

			NeverLose.PlayAnimate(ConfigFrame,SlowyTween , {
				Size = UDim2.fromOffset(size.X + 75, 30)
			});
		end);

		UpdateSize();

		function ConfigLib:GetData(performance)
			local ikc = {};
			
			local cd = 0;
			for Flag,v in next , NeverLose.Flags do
				if v and v.GetValue then
					local data = v:GetValue();

					if typeof(data) == 'Color3' then
						table.insert(ikc,{
							Idx = Flag,
							Value = data:ToHex(),
						});
					else
						table.insert(ikc,{
							Idx = Flag,
							Value = data
						});
					end;
				end;
				
				if performance then
					if cd % 35 == 1 then
						UITask.wait()
					end
				end;
				
				cd += 1;
			end;

			return NeverLose.Base64Encode(Encryption.new(HttpService:JSONEncode(ikc)));
		end;

		function ConfigLib:LoadData(data)
			local coded = HttpService:JSONDecode(Encryption.reverse(NeverLose.Base64Decode(data)));

			for i,v in next , coded do
				if v.Idx then
					if NeverLose.Flags[v.Idx] then
						UITask.spawn(function()
							NeverLose.Flags[v.Idx]:SetValue(v.Value)
						end)
					end;
				end;
			end;
		end;

		function ConfigLib:RefreshConfig()
			if not innerIsfolder(Window.ConfigFolder) then
				innerMakefolder(Window.ConfigFolder);
			end;
			
			if not innerIsfile(Window.ConfigFolder..'/Default') then
				innerWritefile(Window.ConfigFolder..'/Default',ConfigLib:GetData());
			end;
			
			for i,v in next,ConfigMenu:GetChildren() do
				if v:GetAttribute('ConfigItem') then
					v:Destroy();
				end;
			end;

			for i,v in next , ConfigLib.Signals do
				v:Disconnect();
			end

			table.clear(ConfigLib.Signals);

			local ConfigList = {};
			for i,v in next , innerListfiles(Window.ConfigFolder) do

				local name = string.sub(v , #Window.ConfigFolder + 2);

				table.insert(ConfigList , name)
			end;

			for i,ConfigNameStr in next , ConfigList do
				local ConfigItemFrame = UIInstance.new("Frame")
				local BasedHandler = UIInstance.new("Frame")
				local UIListLayout = UIInstance.new("UIListLayout")
				local DeleteConfig = UIInstance.new("Frame")
				local Icon = UIInstance.new("TextLabel")
				local UICorner = UIInstance.new("UICorner")
				local LoadConfig = UIInstance.new("Frame")
				local Icon_2 = UIInstance.new("TextLabel")
				local UICorner_2 = UIInstance.new("UICorner")
				local UICorner_3 = UIInstance.new("UICorner")
				local BasedLabel = UIInstance.new("TextLabel")
				local UIStroke = UIInstance.new("UIStroke")

				ConfigItemFrame.Name = NeverLose.RandomString();
				ConfigItemFrame.Parent = ConfigMenu
				ConfigItemFrame.BackgroundColor3 = Color3.fromRGB(21, 20, 27)
				ConfigItemFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
				ConfigItemFrame.BorderSizePixel = 0
				ConfigItemFrame.Size = UDim2.new(1, -10, 0, 30)
				ConfigItemFrame.ZIndex = 153
				ConfigItemFrame:SetAttribute('ConfigItem',true);

				BasedHandler.Name = NeverLose.RandomString();
				BasedHandler.Parent = ConfigItemFrame
				BasedHandler.AnchorPoint = Vector2.new(1, 0)
				BasedHandler.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				BasedHandler.BackgroundTransparency = 1.000
				BasedHandler.BorderColor3 = Color3.fromRGB(0, 0, 0)
				BasedHandler.BorderSizePixel = 0
				BasedHandler.Position = UDim2.new(1, -11, 0, 2)
				BasedHandler.Size = UDim2.new(1, -20, 0, 25)
				BasedHandler.ZIndex = 153

				UIListLayout.Parent = BasedHandler
				UIListLayout.FillDirection = Enum.FillDirection.Horizontal
				UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
				UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
				UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
				UIListLayout.Padding = UDim.new(0, 5)

				DeleteConfig.Name = NeverLose.RandomString();
				DeleteConfig.Parent = BasedHandler
				DeleteConfig.BackgroundColor3 = Color3.fromRGB(39, 40, 49)
				DeleteConfig.BackgroundTransparency = 1.000
				DeleteConfig.BorderColor3 = Color3.fromRGB(0, 0, 0)
				DeleteConfig.BorderSizePixel = 0
				DeleteConfig.ClipsDescendants = true
				DeleteConfig.Size = UDim2.new(0, 20, 0, 18)
				DeleteConfig.ZIndex = 153

				Icon.Name = NeverLose.RandomString();
				Icon.Parent = DeleteConfig
				Icon.AnchorPoint = Vector2.new(0.5, 0.5)
				Icon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Icon.BackgroundTransparency = 1.000
				Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
				Icon.BorderSizePixel = 0
				Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
				Icon.Size = UDim2.new(1, 0, 1, 0)
				Icon.ZIndex = 153
				Icon.FontFace = NeverLose.BuiltInBold
				Icon.Text = "trash-can"
				Icon.TextColor3 = Color3.fromRGB(223, 223, 223)
				Icon.TextSize = 16.000
				Icon.TextTransparency = 0.400
				Icon.TextWrapped = true

				UICorner.CornerRadius = UDim.new(0, 4)
				UICorner.Parent = DeleteConfig

				LoadConfig.Name = NeverLose.RandomString();
				LoadConfig.Parent = BasedHandler
				LoadConfig.BackgroundColor3 = Color3.fromRGB(39, 40, 49)
				LoadConfig.BackgroundTransparency = 1.000
				LoadConfig.BorderColor3 = Color3.fromRGB(0, 0, 0)
				LoadConfig.BorderSizePixel = 0
				LoadConfig.ClipsDescendants = true
				LoadConfig.Size = UDim2.new(0, 20, 0, 18)
				LoadConfig.ZIndex = 153

				Icon_2.Name = NeverLose.RandomString();
				Icon_2.Parent = LoadConfig
				Icon_2.AnchorPoint = Vector2.new(0.5, 0.5)
				Icon_2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Icon_2.BackgroundTransparency = 1.000
				Icon_2.BorderColor3 = Color3.fromRGB(0, 0, 0)
				Icon_2.BorderSizePixel = 0
				Icon_2.Position = UDim2.new(0.5, 0, 0.5, 0)
				Icon_2.Size = UDim2.new(1, 0, 1, 0)
				Icon_2.ZIndex = 153
				Icon_2.FontFace = NeverLose.BuiltInBold
				Icon_2.Text = "arrow-right-from-portrait-rectangle"
				Icon_2.TextColor3 = Color3.fromRGB(223, 223, 223)
				Icon_2.TextSize = 16.000
				Icon_2.TextTransparency = 0.400
				Icon_2.TextWrapped = true

				UICorner_2.CornerRadius = UDim.new(0, 4)
				UICorner_2.Parent = LoadConfig

				UICorner_3.CornerRadius = UDim.new(0, 5)
				UICorner_3.Parent = ConfigItemFrame

				BasedLabel.Name = NeverLose.RandomString();
				BasedLabel.Parent = ConfigItemFrame
				BasedLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				BasedLabel.BackgroundTransparency = 1.000
				BasedLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
				BasedLabel.BorderSizePixel = 0
				BasedLabel.Position = UDim2.new(0, 11, 0, 7)
				BasedLabel.Size = UDim2.new(0, 1, 0, 15)
				BasedLabel.ZIndex = 153
				BasedLabel.Font = Enum.Font.GothamMedium
				BasedLabel.Text = ConfigNameStr
				BasedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
				BasedLabel.TextSize = 13.000
				BasedLabel.TextTransparency = 0.200
				BasedLabel.TextXAlignment = Enum.TextXAlignment.Left

				UIStroke.Transparency = 0.500
				UIStroke.Color = Color3.fromRGB(45, 48, 58)
				UIStroke.Parent = ConfigItemFrame

				local Render = LPH_NO_VIRTUALIZE(function(rst)
					if rst then
						NeverLose.PlayAnimate(ConfigItemFrame,SlowyTween,{
							BackgroundTransparency = 0
						})

						NeverLose.PlayAnimate(Icon,SlowyTween,{
							TextTransparency = 0.400
						})

						NeverLose.PlayAnimate(Icon_2,SlowyTween,{
							TextTransparency = 0.400
						})

						NeverLose.PlayAnimate(BasedLabel,SlowyTween,{
							TextTransparency = 0.200
						})

						NeverLose.PlayAnimate(UIStroke,SlowyTween,{
							Transparency = 0.500
						})
					else
						NeverLose.PlayAnimate(ConfigItemFrame,SlowyTween,{
							BackgroundTransparency = 1
						})

						NeverLose.PlayAnimate(Icon,SlowyTween,{
							TextTransparency = 1
						})

						NeverLose.PlayAnimate(Icon_2,SlowyTween,{
							TextTransparency = 1
						})

						NeverLose.PlayAnimate(BasedLabel,SlowyTween,{
							TextTransparency = 1
						})

						NeverLose.PlayAnimate(UIStroke,SlowyTween,{
							Transparency = 1
						})
					end;
				end)

				Render(ConfigSignal:GetValue());
				table.insert(ConfigLib.Signals , ConfigSignal:Connect(Render));

				table.insert(ConfigLib.Signals , ConfigItemFrame.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
					NeverLose.PlayAnimate(UIStroke,SlowyTween,{
						Transparency = 0.25
					})
				end)));

				table.insert(ConfigLib.Signals , ConfigItemFrame.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
					NeverLose.PlayAnimate(UIStroke,SlowyTween,{
						Transparency = 0.500
					})
				end)));

				local deleter,signal = NeverLose:CreateInput(DeleteConfig,function()
					if ConfigNameStr == "Default" then
						Logging.new("trash-can","You can't delete default config!",3.5)
						return;
					end;
					
					innerDelfile(Window.ConfigFolder..'/'..ConfigNameStr);

					UpdateSize();

					ConfigLib:RefreshConfig();

					Logging.new("trash-can",'Deleted '..tostring(ConfigNameStr),3.5)
				end);


				local _,load_signal = NeverLose:CreateInput(LoadConfig,function()
					local path = Window.ConfigFolder..'/'..ConfigNameStr;

					if innerIsfile(path) then
						local data = innerReadfile(path);

						ConfigLib:LoadData(data);

						ConfigLib.SelectedConfig = ConfigNameStr;
						ConfigName.Text = ConfigNameStr;

						UpdateSize();

						ConfigLib:RefreshConfig();

						Logging.new("folder",'Loaded '..tostring(ConfigNameStr),3.5)
					end
				end);

				table.insert(ConfigLib.Signals , signal);
				table.insert(ConfigLib.Signals , load_signal);

				table.insert(ConfigLib.Signals , deleter.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
					NeverLose.PlayAnimate(Icon,SlowyTween,{
						TextTransparency = 0.2,
						TextColor3 = Color3.fromRGB(223, 125, 125)
					})
				end)))

				table.insert(ConfigLib.Signals , deleter.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
					NeverLose.PlayAnimate(Icon,SlowyTween,{
						TextTransparency = 0.400,
						TextColor3 = Color3.fromRGB(223, 223, 223)
					})
				end)))

				table.insert(ConfigLib.Signals , LoadConfig.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
					NeverLose.PlayAnimate(Icon_2,SlowyTween,{
						TextTransparency = 0.2,
						TextColor3 = NeverLose.AccentColor
					})
				end)))

				table.insert(ConfigLib.Signals , LoadConfig.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
					NeverLose.PlayAnimate(Icon_2,SlowyTween,{
						TextTransparency = 0.400,
						TextColor3 = Color3.fromRGB(223, 223, 223)
					})
				end)))
			end;

			table.clear(ConfigList);
		end;
		
		UITask.delay(1,function()
			if ConfigLib.SelectedConfig == "Default" then
				local path = Window.ConfigFolder..'/Default';
				local ConfigNameStr = "Default";
				
				if innerIsfile(path) then
					local data = innerReadfile(path);

					ConfigLib:LoadData(data);

					ConfigLib.SelectedConfig = ConfigNameStr;
					ConfigName.Text = ConfigNameStr;

					UpdateSize();

					ConfigLib:RefreshConfig();

					Logging.new("folder","Loaded Default Config",3.5);
					
					UITask.spawn(function()
						while true do UITask.wait(5.75);
							if innerIsfile(path) and ConfigLib.SelectedConfig == "Default" then
								innerWritefile(Window.ConfigFolder..'/Default',ConfigLib:GetData(true));
							end;
						end;
					end);
				end;
			end;
		end);

		local hover_write = NeverLose:CreateInput(ConfigIcon,function()
			local path = Window.ConfigFolder..'/'..(ConfigLib.SelectedConfig or "Default");

			if innerIsfile(path) then
				innerWritefile(Window.ConfigFolder..'/'..(ConfigLib.SelectedConfig or "Default"),ConfigLib:GetData());

				Logging.new("folder",'Saved '..tostring(ConfigLib.SelectedConfig),3.5)
			end;
		end);

		NeverLose:AddSignal(hover_write.MouseEnter:Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(ConfigIcon,SlowyTween,{
				TextTransparency = 0.1
			})
		end)));

		NeverLose:AddSignal(hover_write.MouseLeave:Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(ConfigIcon,SlowyTween,{
				TextTransparency = 0.25
			})
		end)));


		local mv = NeverLose:CreateInput(LoadConfig , function()
			local cfg_name = TextBox.Text;

			if cfg_name and cfg_name:byte() and not cfg_name:find('/',1,true) and not cfg_name:find('\\',1,true) then
				cfg_name = string.sub(cfg_name , 1 , 24);

				innerWritefile(Window.ConfigFolder..'/'..cfg_name,ConfigLib:GetData());
				ConfigLib.SelectedConfig = cfg_name;
				ConfigName.Text = cfg_name;

				Logging.new("folder",'Created '..tostring(cfg_name),3.5)

				TextBox.Text = "";

				UpdateSize();

				ConfigLib:RefreshConfig();
			end;
		end);

		NeverLose:AddSignal(mv.MouseEnter:Connect(function()
			NeverLose.PlayAnimate(Icon , SlowyTween , {
				TextTransparency = 0.1
			})
		end))

		NeverLose:AddSignal(mv.MouseLeave:Connect(function()
			NeverLose.PlayAnimate(Icon , SlowyTween , {
				TextTransparency = 0.35
			})
		end))

		ConfigLib:RefreshConfig();

		OpenButton.MouseButton1Click:Connect(LPH_NO_VIRTUALIZE(function()
			if ConfigLib.UnsafeThread then
				ConfigLib.UnsafeThread:Disconnect();
				ConfigLib.UnsafeThread = nil;
			end;

			ConfigSignal:SetValue(true);

			ConfigLib.UnsafeThread = UserInputService.InputBegan:Connect(function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
					if not NeverLose:IsMouseOverFrame(ConfigMenu) then
						if ConfigLib.UnsafeThread then
							ConfigLib.UnsafeThread:Disconnect();
							ConfigLib.UnsafeThread = nil;
						end;

						ConfigSignal:SetValue(false);
					end;
				end;
			end)
		end));

		return ConfigLib;
	end;

	-- The adapter connects the config header to its storage section.

	local UserSettings = NeverLose:CreateOptionWindow(BottomFrame , BottomFrame.ZIndex + 13);
	local reciveSignal;
	NeverLose:CreateInput(BottomFrame , LPH_NO_VIRTUALIZE(function()
		if reciveSignal then
			reciveSignal:Disconnect();
			reciveSignal = nil;	
		end;

		UserSettings.Signal:SetValue(true);

		reciveSignal = UserInputService.InputBegan:Connect(function(Input)
			if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
				if not NeverLose:IsMouseOverFrame(UserSettings.Root) and not NeverLose:IsMouseOverFrame(BottomFrame) and not NeverLose.IsMosueOverOtherFrame then
					if reciveSignal then
						reciveSignal:Disconnect();
						reciveSignal = nil;	
					end;

					UserSettings.Signal:SetValue(false);
				end
			end
		end);
	end))

	Window.UserSettings = UserSettings;

	function Window:SetAccount(Config)
		Config = NeverLose:ProcessParams(Config , {
			Profile = NeverLose.UserProfile,
			Username = LocalPlayer.DisplayName,
			Expires = "Never",
		});

		AccountName.Text = Config.Username;
		AccountProfile.Image = Config.Profile;
		ExpireLabel.Text = Config.Expires;

		Window.Username = Config.Username or Window.Username;
		Window.Profile = Config.Profile or Window.Profile;
		Window.Expires = Config.Expires or Window.Expires;

		if Window.UserSettings.UserFrame then
			Window.UserSettings.UserFrame:SetUsername(Window.Username);
			Window.UserSettings.UserFrame:SetProfile(Window.Profile);
			Window.UserSettings.UserFrame:SetExpires(Window.Expires);
		else
			Window.UserSettings.UserFrame = UserSettings:AddUserFrame(Window.Username , Window.Profile , Window.Expires);
		end;
	end;

	function Window:SetSize(newsize)
		Window.Size = newsize;

		if Window.Signal:GetValue() then
			NeverLose.PlayAnimate(WindowFrame , VSlowTween , {
				Size = Window.Size
			})
		end
	end;

	Window:SetAccount();
	Window.Root = WindowFrame;
	Window.ConfigButton = ConfigFrame;
	Window.ConfigNameLabel = ConfigName;

	NeverLose:AddSignal(UserInputService.InputBegan:Connect(LPH_NO_VIRTUALIZE(function(value,ISTYPING)
		if value.KeyCode == Window.Keybind or value.KeyCode.Name == Window.Keybind then
			if not ISTYPING then
				Window:ToggleInterface()
			end
		end;
	end)));

	function Window:ToggleInterface()
		Window.Signal:SetValue(not Window.Signal:GetValue());

		if Window.__3DRender then
			Window.Load3DBlock();
		end;
	end;

	function Window:Watermark()
		if NeverLose.__WatermarkCache then
			return NeverLose.__WatermarkCache;
		end;

		local Watermark_lb = {};
		local Watermark = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local UIListLayout = UIInstance.new("UIListLayout")
		local Shadow = NeverLose:CreateShadow(Watermark);

		Watermark.Name = NeverLose.RandomString();
		Watermark.Parent = NeverLose.ScreenGui
		Watermark.AnchorPoint = Vector2.new(1, 0)
		Watermark.BackgroundColor3 = Color3.fromRGB(8, 8, 13)
		Watermark.BackgroundTransparency = 0.200
		Watermark.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Watermark.BorderSizePixel = 0
		Watermark.ClipsDescendants = true
		Watermark.Position = UDim2.new(1, -10, 0, 10)
		Watermark.Size = UDim2.new(0, 120, 0, 30)
		Watermark.ZIndex = 16

		UICorner.CornerRadius = UDim.new(0, 25)
		UICorner.Parent = Watermark

		UIListLayout.Parent = Watermark
		UIListLayout.FillDirection = Enum.FillDirection.Horizontal
		UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right

		local empty_space = UIInstance.new('Frame');

		empty_space.Size = UDim2.fromOffset(15,0);
		empty_space.BackgroundTransparency = 1;
		empty_space.Parent = Watermark;
		empty_space.LayoutOrder = 5;

		Watermark:GetPropertyChangedSignal('BackgroundTransparency'):Connect(LPH_NO_VIRTUALIZE(function()
			if Watermark.BackgroundTransparency > 0.9 then
				Watermark.Visible = false;
				Watermark.Parent = nil;
			else
				Watermark.Parent = NeverLose.ScreenGui
				Watermark.Visible = true;
			end;
		end));

		UIListLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(LPH_NO_VIRTUALIZE(function()
			NeverLose.PlayAnimate(Watermark , SlowyTween , {
				Size = UDim2.new(0, UIListLayout.AbsoluteContentSize.X + 5, 0, 30)
			})
		end));

		NeverLose.__WatermarkCache = Watermark_lb;

		Shadow:Render(true);

		Watermark_lb.Renders = {};
		Watermark_lb.Status = true;

		function Watermark_lb:SetRender(value)
			Watermark_lb.Status = value;

			if value then
				NeverLose.PlayAnimate(Watermark,SlowyTween , {
					BackgroundTransparency = 0.200
				})

				Shadow:Render(true);

				for i,v in next , Watermark_lb.Renders do
					pcall(v,true);
				end;
			else
				NeverLose.PlayAnimate(Watermark,SlowyTween , {
					BackgroundTransparency = 1
				})

				Shadow:Render(false);

				for i,v in next , Watermark_lb.Renders do
					pcall(v,false);
				end;
			end
		end;

		function Watermark_lb:AddBlock(IconStr , Name)
			local InnerBlock: {[string]: any} = {};

			local Frame = UIInstance.new("Frame")
			local Content = UIInstance.new("TextLabel")
			local Icon = UIInstance.new("TextLabel")

			Frame.Parent = Watermark
			Frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			Frame.BackgroundTransparency = 1.000
			Frame.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Frame.BorderSizePixel = 0
			Frame.Size = UDim2.new(0, 50, 0, 30)

			Content.Name = NeverLose.RandomString();
			Content.Parent = Frame
			Content.AnchorPoint = Vector2.new(0, 0.5)
			Content.BackgroundColor3 = Color3.fromRGB(186, 186, 186)
			Content.BackgroundTransparency = 1.000
			Content.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Content.BorderSizePixel = 0
			Content.Position = UDim2.new(0, 35, 0.5, 0)
			Content.Size = UDim2.new(0, 1, 0, 25)
			Content.ZIndex = 17
			Content.Font = Enum.Font.GothamBold
			Content.Text = Name
			Content.TextColor3 = Color3.fromRGB(186, 186, 186)
			Content.TextSize = 15.000
			Content.TextTransparency = 0.200
			Content.TextXAlignment = Enum.TextXAlignment.Left

			Icon.Name = NeverLose.RandomString();
			Icon.Parent = Frame
			Icon.AnchorPoint = Vector2.new(0, 0.5)
			Icon.BackgroundColor3 = Color3.fromRGB(186, 186, 186)
			Icon.BackgroundTransparency = 1.000
			Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
			Icon.BorderSizePixel = 0
			Icon.Position = UDim2.new(0, 10, 0.5, 0)
			Icon.Size = UDim2.new(0, 20, 0, 20)
			Icon.ZIndex = 17
			Icon.FontFace = NeverLose.BuiltInBold;
			Icon.Text = IconStr
			Icon.TextColor3 = NeverLose.AccentColor
			Icon.TextSize = 18.000
			Icon.TextTransparency = 0.250
			Icon.TextWrapped = true

			InnerBlock.Update = LPH_NO_VIRTUALIZE(function(value)
				local size = TextService:GetTextSize(Content.Text , Content.TextSize,Content.Font,Vector2.new(math.huge,math.huge))

				if InnerBlock.Visible then
					NeverLose.PlayAnimate(Frame,VSlowTween,{
						Size = UDim2.new(0, size.X + 35, 0, 30)
					})
				else
					NeverLose.PlayAnimate(Frame,VSlowTween,{
						Size = UDim2.new(0, 0, 0, 30)
					})
				end;
			end);

			InnerBlock.Visible = true;

			InnerBlock.Update();

			function InnerBlock:SetVisible(v)
				InnerBlock.Visible = v;

				if Watermark_lb.Status then
					InnerBlock.SetRender(v);
				end;

				InnerBlock.Update();
			end;

			InnerBlock.SetRender = LPH_NO_VIRTUALIZE(function(value)
				if value and InnerBlock.Visible then
					NeverLose.PlayAnimate(Content,SlowyTween , {
						TextTransparency = 0.200
					})

					NeverLose.PlayAnimate(Icon,SlowyTween , {
						TextTransparency = 0.250
					})
				else

					NeverLose.PlayAnimate(Content,SlowyTween , {
						TextTransparency = 1
					})

					NeverLose.PlayAnimate(Icon,SlowyTween , {
						TextTransparency = 1
					})
				end;
			end);

			table.insert(Watermark_lb.Renders,InnerBlock.SetRender);

			function InnerBlock:SetText(t)
				Content.Text = t;

				InnerBlock.Update();
			end;

			function InnerBlock:Input(func)
				local _c,s = NeverLose:CreateInput(Frame,func);

				return s;
			end;

			return InnerBlock;
		end;

		return Watermark_lb;
	end;

	Window:SetRender(false);

	return Window;
end;

function NeverLose:CreateNotification()
	if NeverLose.__Notification_Cache then
		return NeverLose.__Notification_Cache;
	end;

	local Notifier = {};
	local Notification = UIInstance.new("Frame")
	local UIListLayout = UIInstance.new("UIListLayout")

	Notification.Name = NeverLose.RandomString();
	Notification.Parent = NeverLose.ScreenGui;
	Notification.AnchorPoint = Vector2.new(1, 0)
	Notification.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Notification.BackgroundTransparency = 1.000
	Notification.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Notification.BorderSizePixel = 0
	Notification.Position = UDim2.new(1, -25, 0, 25)
	Notification.Size = UDim2.new(0, 25, 0, 25)

	UIListLayout.Parent = Notification
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, 0)

	NeverLose.__Notification_Cache = Notifier;

	function Notifier.new(Config)
		Config = NeverLose:ProcessParams(Config , {
			Title = "Notification",
			Content = "Hello World!",
			Logo = NeverLose.GlobalLogo or "rbxasset://textures/ui/VerifiedBadgeNameIcon.png",
			Duration = 5,
		});

		if NeverLose.__WatermarkCache then
			NeverLose.PlayAnimate(Notification,SlowyTween , {
				Position = UDim2.new(1, -25, 0, 55)
			});
		end;

		local ContainerFrame = UIInstance.new("Frame")
		local NotifyFrame = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local UIStroke = UIInstance.new("UIStroke")
		local LogoImage = UIInstance.new("ImageLabel")
		local UICorner_2 = UIInstance.new("UICorner")
		local NotifyName = UIInstance.new("TextLabel")
		local NotifyContent = UIInstance.new("TextLabel");
		local shadow = NeverLose:CreateShadow(NotifyFrame , true);

		ContainerFrame.Name = NeverLose.RandomString();
		ContainerFrame.Parent = Notification
		ContainerFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		ContainerFrame.BackgroundTransparency = 1.000
		ContainerFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		ContainerFrame.BorderSizePixel = 0
		ContainerFrame.Size = UDim2.new(0, 0, 0, 100)

		NotifyFrame.Name = NeverLose.RandomString();
		NotifyFrame.Parent = ContainerFrame
		NotifyFrame.AnchorPoint = Vector2.new(1, 0)
		NotifyFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
		NotifyFrame.BackgroundTransparency = 0.075
		NotifyFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		NotifyFrame.BorderSizePixel = 0
		NotifyFrame.ClipsDescendants = true
		NotifyFrame.Position = UDim2.new(0, 750, 0, 0)
		NotifyFrame.Size = UDim2.new(0, 220, 0, 55)
		NotifyFrame.ZIndex = 130

		UICorner.CornerRadius = UDim.new(0, 10)
		UICorner.Parent = NotifyFrame

		UIStroke.Transparency = 0.650
		UIStroke.Color = Color3.fromRGB(45, 48, 58)
		UIStroke.Parent = NotifyFrame

		LogoImage.Name = NeverLose.RandomString();
		LogoImage.Parent = NotifyFrame
		LogoImage.AnchorPoint = Vector2.new(0, 0.5)
		LogoImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		LogoImage.BackgroundTransparency = 1.000
		LogoImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LogoImage.BorderSizePixel = 0
		LogoImage.Position = UDim2.new(0, 10, 0.5, 0)
		LogoImage.Size = UDim2.new(0, 35, 0, 35)
		LogoImage.ZIndex = 131
		LogoImage.Image = Config.Logo
		LogoImage.ImageColor3 = NeverLose.IconColor;

		UICorner_2.CornerRadius = UDim.new(0, 7)
		UICorner_2.Parent = LogoImage

		NotifyName.Name = NeverLose.RandomString();
		NotifyName.Parent = NotifyFrame
		NotifyName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		NotifyName.BackgroundTransparency = 1.000
		NotifyName.BorderColor3 = Color3.fromRGB(0, 0, 0)
		NotifyName.BorderSizePixel = 0
		NotifyName.Position = UDim2.new(0, 50, 0, 7)
		NotifyName.Size = UDim2.new(0, 200, 0, 20)
		NotifyName.ZIndex = 132
		NotifyName.Font = Enum.Font.GothamBold
		NotifyName.Text = Config.Title
		NotifyName.TextColor3 = Color3.fromRGB(255, 255, 255)
		NotifyName.TextSize = 17.000
		NotifyName.TextXAlignment = Enum.TextXAlignment.Left

		NotifyContent.Name = NeverLose.RandomString();
		NotifyContent.Parent = NotifyFrame
		NotifyContent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		NotifyContent.BackgroundTransparency = 1.000
		NotifyContent.BorderColor3 = Color3.fromRGB(0, 0, 0)
		NotifyContent.BorderSizePixel = 0
		NotifyContent.Position = UDim2.new(0, 50, 0, 28)
		NotifyContent.Size = UDim2.new(0, 200, 0, 15)
		NotifyContent.ZIndex = 132
		NotifyContent.Font = Enum.Font.GothamBold
		NotifyContent.Text = Config.Content
		NotifyContent.TextColor3 = Color3.fromRGB(255, 255, 255)
		NotifyContent.TextSize = 12.000
		NotifyContent.TextTransparency = 0.650
		NotifyContent.TextXAlignment = Enum.TextXAlignment.Left

		local Size1 = TextService:GetTextSize(NotifyName.Text,NotifyName.TextSize,NotifyName.Font,Vector2.new(math.huge,math.huge));
		local Size2 = TextService:GetTextSize(NotifyContent.Text,NotifyContent.TextSize,NotifyContent.Font,Vector2.new(math.huge,math.huge));

		local MainSize = math.max(Size1.X , Size2.X);

		NotifyFrame.Size = UDim2.new(0, MainSize + 65, 0, 55);

		shadow:Render(true)
		NeverLose.PlayAnimate(NotifyFrame , VSlowTween , {
			Position = UDim2.new(1, 0, 0, 0)
		})

		ContainerFrame.Size = UDim2.new(0, 0, 0, 65)

		UITask.delay(Config.Duration or 5 , LPH_NO_VIRTUALIZE(function()

			if NeverLose.__WatermarkCache then
				NeverLose.PlayAnimate(Notification,SlowyTween , {
					Position = UDim2.new(1, -25, 0, 55)
				});
			end;

			shadow:Render(false)

			NeverLose.PlayAnimate(NotifyFrame , SlowyTween , {
				BackgroundTransparency = 1
			})

			NeverLose.PlayAnimate(UIStroke , SlowyTween , {
				Transparency = 1
			})

			NeverLose.PlayAnimate(LogoImage , SlowyTween , {
				ImageTransparency = 1
			})

			NeverLose.PlayAnimate(NotifyName , SlowyTween , {
				TextTransparency = 1
			})

			NeverLose.PlayAnimate(NotifyContent , SlowyTween , {
				TextTransparency = 1
			})

			UITask.wait(0.125);

			NeverLose.PlayAnimate(ContainerFrame , SlowyTween , {
				Size = UDim2.new(0, 0, 0, 0)
			})

			UITask.wait(0.125);

			ContainerFrame:Destroy();
		end))
	end;

	return Notifier;
end;

function NeverLose:CreateLogger()
	if NeverLose.__LogSystem then
		return 	NeverLose.__LogSystem;
	end;

	local Logging = {};
	local Log = UIInstance.new("Frame")
	local UIListLayout = UIInstance.new("UIListLayout")

	Log.Name = NeverLose.RandomString();
	Log.Parent = NeverLose.ScreenGui
	Log.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Log.BackgroundTransparency = 1.000
	Log.BorderColor3 = Color3.fromRGB(0, 0, 0)
	Log.BorderSizePixel = 0
	Log.Position = UDim2.new(0, 25, 0, 5 + math.abs(NeverLose.ScreenGui.AbsolutePosition.Y))
	Log.Size = UDim2.new(0, 25, 0, 25)

	UIListLayout.Parent = Log
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, 12)

	NeverLose.__LogSystem = Logging;

	function Logging.new(IconStr: string , Message: string , Duration: number)
		Duration = Duration or 3;
		Message = Message or "Log";
		IconStr = IconStr or "crosshairs";

		local LogFrame = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local UIStroke = UIInstance.new("UIStroke")
		local LogContent = UIInstance.new("TextLabel")
		local Line = UIInstance.new("Frame")
		local UICorner_2 = UIInstance.new("UICorner")
		local Icon = UIInstance.new("TextLabel")
		local Shadow = NeverLose:CreateShadow(LogFrame , true);

		LogFrame.Name = NeverLose.RandomString();
		LogFrame.Parent = Log
		LogFrame.AnchorPoint = Vector2.new(0.5, 0)
		LogFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 27)
		LogFrame.BackgroundTransparency =  1--0.075
		LogFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LogFrame.BorderSizePixel = 0
		LogFrame.ClipsDescendants = true
		LogFrame.Position = UDim2.new(0,0,0,0)
		LogFrame.Size = UDim2.new(0, 0, 0, 20)
		LogFrame.ZIndex = 130

		UICorner.CornerRadius = UDim.new(0, 4)
		UICorner.Parent = LogFrame

		UIStroke.Transparency = 1--0.650
		UIStroke.Color = Color3.fromRGB(45, 48, 58)
		UIStroke.Parent = LogFrame

		LogContent.Name = NeverLose.RandomString();
		LogContent.Parent = LogFrame
		LogContent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		LogContent.BackgroundTransparency = 1.000
		LogContent.BorderColor3 = Color3.fromRGB(0, 0, 0)
		LogContent.BorderSizePixel = 0
		LogContent.Position = UDim2.new(0, 25, 0, 2)
		LogContent.Size = UDim2.new(0, 200, 0, 15)
		LogContent.ZIndex = 132
		LogContent.Font = Enum.Font.GothamBold
		LogContent.Text = Message
		LogContent.TextColor3 = Color3.fromRGB(255, 255, 255)
		LogContent.TextSize = 12.000
		LogContent.TextTransparency = 1--0.250
		LogContent.TextXAlignment = Enum.TextXAlignment.Left

		Line.Name = NeverLose.RandomString();
		Line.Parent = LogFrame
		Line.AnchorPoint = Vector2.new(0, 0.5)
		Line.BackgroundColor3 = NeverLose.AccentColor
		Line.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Line.BackgroundTransparency = 1 --0
		Line.BorderSizePixel = 0
		Line.Position = UDim2.new(0, -2, 0.5, 0)
		Line.Size = UDim2.new(0, 5, 1, 0)
		Line.ZIndex = 131

		UICorner_2.CornerRadius = UDim.new(0, 4)
		UICorner_2.Parent = Line

		Icon.Name = NeverLose.RandomString();
		Icon.Parent = LogFrame
		Icon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Icon.BackgroundTransparency = 1.000
		Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Icon.BorderSizePixel = 0
		Icon.Position = UDim2.new(0, 7, 0, 3)
		Icon.Size = UDim2.new(0, 15, 0, 15)
		Icon.ZIndex = 133
		Icon.FontFace = NeverLose.BuiltInBold
		Icon.Text = IconStr
		Icon.TextColor3 = Color3.fromRGB(223, 223, 223)
		Icon.TextSize = 13.000
		Icon.TextTransparency = 1--0.250
		Icon.TextWrapped = true

		local size = TextService:GetTextSize(LogContent.Text,LogContent.TextSize,LogContent.Font,Vector2.new(math.huge,math.huge));

		NeverLose.PlayAnimate(LogFrame , SlowyTween , {
			Size = UDim2.new(0, size.X + 35, 0, 20),
			BackgroundTransparency =  0.075
		});

		UITask.delay(0.15,LPH_NO_VIRTUALIZE(function()
			Shadow:Render(true);

			NeverLose.PlayAnimate(UIStroke , SlowyTween , {
				Transparency = 0.650
			});

			NeverLose.PlayAnimate(LogContent , SlowyTween , {
				TextTransparency = 0.25
			});

			NeverLose.PlayAnimate(Line , SlowyTween , {
				BackgroundTransparency = 0
			});

			NeverLose.PlayAnimate(Icon , SlowyTween , {
				TextTransparency = 0.25
			});

			UITask.wait(Duration + 0.1);

			Shadow:Render(false);

			NeverLose.PlayAnimate(LogFrame , SlowyTween , {
				BackgroundTransparency =  1
			});

			NeverLose.PlayAnimate(UIStroke , SlowyTween , {
				Transparency = 1
			});

			NeverLose.PlayAnimate(LogContent , SlowyTween , {
				TextTransparency = 1
			});

			NeverLose.PlayAnimate(Line , SlowyTween , {
				BackgroundTransparency = 1
			});

			NeverLose.PlayAnimate(Icon , SlowyTween , {
				TextTransparency = 1
			});

			UITask.wait(0.25);

			LogFrame:Destroy();
		end))
	end;

	return Logging
end;

function NeverLose:CreateIndicator()
	local IndicatorFrame = UIInstance.new("Frame")
	local UIListLayout = UIInstance.new("UIListLayout")

	IndicatorFrame.Name = NeverLose.RandomString();
	IndicatorFrame.Parent = NeverLose.ScreenGui;
	IndicatorFrame.AnchorPoint = Vector2.new(0, 0.5)
	IndicatorFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	IndicatorFrame.BackgroundTransparency = 1.000
	IndicatorFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	IndicatorFrame.BorderSizePixel = 0
	IndicatorFrame.Position = UDim2.new(0, 15, 0.5, 0)
	IndicatorFrame.Size = UDim2.new(0, 100, 0, 100)
	IndicatorFrame.ZIndex = 15

	UIListLayout.Parent = IndicatorFrame
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, 10)

	local Indicators = {};

	Indicators.Color = {
		Red = Color3.fromRGB(255, 102, 105),
		Green = Color3.fromRGB(135, 255, 143),
		White = Color3.fromRGB(186, 186, 186),
	};

	Indicators.Root = IndicatorFrame;

	function Indicators.new(Config)
		Config = NeverLose:ProcessParams(Config , {
			Name = "Indicator",
			Icon = 'crosshairs',
			Color = 'Red',
		});

		local Indicator = {
			CurrentColor = Config.Color,	
			Visible = false,
		};

		local IndicatorItem = UIInstance.new("Frame")
		local UICorner = UIInstance.new("UICorner")
		local Line = UIInstance.new("Frame")
		local UICorner_2 = UIInstance.new("UICorner")
		local UIGradient = UIInstance.new("UIGradient")
		local Icon = UIInstance.new("TextLabel")
		local Content = UIInstance.new("TextLabel")
		local Shadow = NeverLose:CreateShadow(IndicatorItem);

		IndicatorItem.Name = NeverLose.RandomString();
		IndicatorItem.BackgroundColor3 = Color3.fromRGB(8, 8, 13)
		IndicatorItem.BackgroundTransparency = 1
		IndicatorItem.BorderColor3 = Color3.fromRGB(0, 0, 0)
		IndicatorItem.BorderSizePixel = 0
		IndicatorItem.ClipsDescendants = true
		IndicatorItem.Size = UDim2.new(0, 85, 0, 40)
		IndicatorItem.ZIndex = 16
		IndicatorItem.Visible = false;

		IndicatorItem:GetPropertyChangedSignal('BackgroundTransparency'):Connect(LPH_NO_VIRTUALIZE(function()
			if IndicatorItem.BackgroundTransparency > 0.9 then
				IndicatorItem.Parent = nil;
				IndicatorItem.Visible = false;
			else
				IndicatorItem.Parent = IndicatorFrame;
				IndicatorItem.Visible = true;
			end;
		end))

		UICorner.CornerRadius = UDim.new(0, 25)
		UICorner.Parent = IndicatorItem

		Line.Name = NeverLose.RandomString();
		Line.Parent = IndicatorItem
		Line.AnchorPoint = Vector2.new(0, 0.5)
		Line.BackgroundColor3 = Color3.fromRGB(186, 186, 186)
		Line.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Line.BorderSizePixel = 0
		Line.Position = UDim2.new(0, 2, 0.5, 0)
		Line.BackgroundTransparency = 1;
		Line.Size = UDim2.new(0, 3, 0.649999976, 0)
		Line.ZIndex = 17

		UICorner_2.CornerRadius = UDim.new(0, 25)
		UICorner_2.Parent = Line

		UIGradient.Rotation = 90
		UIGradient.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0.00, 1.00), NumberSequenceKeypoint.new(0.50, 0.00), NumberSequenceKeypoint.new(1.00, 1.00)}
		UIGradient.Parent = Line

		Icon.Name = NeverLose.RandomString();
		Icon.Parent = IndicatorItem
		Icon.AnchorPoint = Vector2.new(0, 0.5)
		Icon.BackgroundColor3 = Color3.fromRGB(186, 186, 186)
		Icon.BackgroundTransparency = 1.000
		Icon.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Icon.BorderSizePixel = 0
		Icon.Position = UDim2.new(0, 10, 0.5, 0)
		Icon.Size = UDim2.new(0, 25, 0, 25)
		Icon.ZIndex = 17
		Icon.FontFace = NeverLose.BuiltInBold;
		Icon.Text = Config.Icon
		Icon.TextColor3 = Color3.fromRGB(186, 186, 186)
		Icon.TextSize = 21.000
		Icon.TextTransparency = 1
		Icon.TextWrapped = true

		Content.Name = NeverLose.RandomString();
		Content.Parent = IndicatorItem
		Content.AnchorPoint = Vector2.new(0, 0.5)
		Content.BackgroundColor3 = Color3.fromRGB(186, 186, 186)
		Content.BackgroundTransparency = 1.000
		Content.BorderColor3 = Color3.fromRGB(0, 0, 0)
		Content.BorderSizePixel = 0
		Content.Position = UDim2.new(0, 40, 0.5, 0)
		Content.Size = UDim2.new(1, -40, 0, 25)
		Content.ZIndex = 17
		Content.Font = Enum.Font.GothamBold
		Content.Text = Config.Name
		Content.TextColor3 = Color3.fromRGB(186, 186, 186)
		Content.TextSize = 20.000
		Content.TextTransparency = 1
		Content.TextXAlignment = Enum.TextXAlignment.Left

		Indicator.Update = LPH_NO_VIRTUALIZE(function()
			local text = TextService:GetTextSize(Content.Text,Content.TextSize , Content.Font , Vector2.new(math.huge,math.huge));

			NeverLose.PlayAnimate(IndicatorItem , SlowyTween , {
				Size = UDim2.new(0, text.X + 60, 0, 40);
			})
		end);

		Indicator.SetRender = LPH_NO_VIRTUALIZE(function(self , value)
			Indicator.Visible = value;

			if value then
				NeverLose.PlayAnimate(IndicatorItem , SlowyTween , {
					BackgroundTransparency = 0.200
				});

				NeverLose.PlayAnimate(Line , SlowyTween , {
					BackgroundTransparency = 0,
					BackgroundColor3 = Indicators.Color[Indicator.CurrentColor]
				});

				NeverLose.PlayAnimate(Icon , VSlowTween , {
					TextTransparency = 0.250,
					TextColor3 = Indicators.Color[Indicator.CurrentColor]
				});

				NeverLose.PlayAnimate(Content , VSlowTween , {
					TextTransparency = 0.2,
					TextColor3 = Indicators.Color[Indicator.CurrentColor]
				});

				Shadow:Render(true);
			else
				NeverLose.PlayAnimate(IndicatorItem , SlowyTween , {
					BackgroundTransparency = 1
				});

				NeverLose.PlayAnimate(Line , SlowyTween , {
					BackgroundTransparency = 1,
					BackgroundColor3 = Indicators.Color[Indicator.CurrentColor]
				});

				NeverLose.PlayAnimate(Icon , VSlowTween , {
					TextTransparency = 1,
					TextColor3 = Indicators.Color[Indicator.CurrentColor]
				});

				NeverLose.PlayAnimate(Content , VSlowTween , {
					TextTransparency = 1,
					TextColor3 = Indicators.Color[Indicator.CurrentColor]
				});

				Shadow:Render(false);
			end;

			Indicator.Update();
		end);

		Indicator.Update();
		Indicator:SetRender(false);

		function Indicator:SetColor(new_color)
			Indicator.CurrentColor = new_color;

			if Indicator.Visible then
				Indicator:SetRender(true);
			end;
		end;

		function Indicator:SetText(name)
			Config.Name = name;

			Content.Text = Config.Name;

			Indicator.Update();
		end;

		return Indicator;
	end;

	return Indicators;
end;

function NeverLose:Unload()
    if self._unloaded then return end
    self._unloaded = true
    if self.CapturingKey then self.CapturingKey:CancelCapture() end
    for _, connection in ipairs(self.GlobalSignals) do pcall(function() connection:Disconnect() end) end
    table.clear(self.GlobalSignals)
    local current = coroutine.running()
    for thread in pairs(OwnedThreads) do
        if thread ~= current then pcall(RobloxTask.cancel, thread) end
    end
    table.clear(OwnedThreads)
    for index = #OwnedInstances, 1, -1 do pcall(function() OwnedInstances[index]:Destroy() end) end
    table.clear(OwnedInstances)
end

return NeverLose;

end)()
local Library = (function()
-- Legacy controls rendered by sadia4ek/Neverlose-REUPLOAD-4lpaca.
return function(Neverlose, Runtime, disconnectAll)
    local Input = game:GetService("UserInputService")
    local Http = game:GetService("HttpService")
    local Lib: {[string]: any} = { Options = {}, Toggles = {}, _hooks = {}, _tabs = {}, _unloaded = false }
    local Tab, Group = {}, {}
    Tab.__index, Group.__index = Tab, Group

    local function invoke(flag, callback, ...)
        if Lib._unloaded or type(callback) ~= "function" then return end
        local allowed, reason = Runtime.Game:allowed(flag, select(1, ...))
        local control = Lib.Options[flag]
        if not allowed then
            if control and control.Kind == "toggle" then control:SetValue(false, true) end
            Lib:Notify({Title = "新版适配", Description = reason, Time = 5})
            return
        end
        local ok, message = pcall(callback, ...)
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

    local function keyName(value)
        if typeof(value) == "EnumItem" then value = value.Name end
        if value == "MB1" or value == "MouseButton1" then return "M1B" end
        if value == "MB2" or value == "MouseButton2" then return "M2B" end
        return value or "None"
    end

    local function inputKey(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then return "M1B" end
        if input.UserInputType == Enum.UserInputType.MouseButton2 then return "M2B" end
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
        if object._setting or Lib._building then return end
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
            -- 原生 ToggleLib:SetValue 只在当前页签可见时刷新开关；热键/配置从
            -- 其他页签或关菜单时改值也要立刻同步视觉，回到页签时不能是旧状态。
            if self.Kind == "toggle" and self.Control and type(self.Control.SetUI) == "function" then
                pcall(self.Control.SetUI, self.Value)
            end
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
    function Group:AddDivider() end
    function Group:AddLabel(title)
        local item = { Kind = "label", Title = title }
        self.items[#self.items + 1] = item
        return { AddKeyPicker = function(_, flag, options)
            item.Skip = true
            options.Text = options.Text or title
            local binding = register(self, flag, "key", options, options.Default or "None")
            -- 显式热键（菜单键、第三人称等）也加入构建队列，生成可见的按键框；
            -- 自动生成的开关热键由 toggle 的 attachKey 负责，不会走到这里。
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
        Neverlose:Unload()
        disconnectAll()
        if getgenv().__XGSNeverloseUI == self.Window then getgenv().__XGSNeverloseUI = nil end
        if getgenv().__XGSLibrary == self then getgenv().__XGSLibrary = nil end
    end
    function Lib:Notify(options)
        if self._unloaded then return end
        options = options or {}
        self.Notification = self.Notification or Neverlose:CreateNotification()
        self.Notification.new({ Title = options.Title or "XGS", Content = options.Description or options.Content or "", Duration = options.Time or options.Duration or 4 })
    end
    function Lib:RestoreWindows() if self.Window then self.Window:SetVisible(true) end end

    local function sectionFor(native)
        local section = { Native = native, Frame = native.Root }
        function section:AddLabel(value)
            local label = native:AddLabel(type(value) == "table" and (value.Text or value.Title) or value, true)
            self._lastRow = label.Root
            return label
        end
        function section:_row(options, height)
            local label = native:AddLabel(options.Title or "")
            label.Root.Size = UDim2.new(1, 0, 0, height)
            self._lastRow = label.Root
            return label.Root
        end
        function section:AddButton(options)
            local title = options.Title and (options.Title .. " · " .. (options.Text or "执行")) or options.Text
            local button = native:AddButton({ Name = title, ToolTip = options.Description,
                Callback = function() invoke(title, options.Callback) end })
            self._lastRow = button.Root
            return button.Object
        end
        return section
    end

    local function attachKey(label, object)
        object.Control = label:AddKeybind({ Default = object.Value, Flag = object.Flag,
            Callback = function(value) changed(object, keyName(value)) end })
        if object.Flag ~= "MenuKey" then
            local options = label:AddOption()
            object.ModeControl = options:AddLabel("快捷键模式"):AddDropdown({ Values = { "Toggle", "Hold", "Always" }, Default = object.Mode,
                Callback = function(mode) if not Lib._building then object:SetMode(mode) end end })
        end
    end

    function Lib:Flush()
        if self._flushed or self._unloaded then return end
        self._building = true
        local ui = Neverlose:CreateWindow({ Name = self.Config.Title or "拆除部门", Content = "XGS · Neverlose",
            Size = UDim2.fromOffset(900, 650), Enable3DRenderer = false, Keybind = "__XGS_MANAGED__" })
        self.Window = ui
        ui.ScreenGui, ui.Visible, ui.UnlockMouse = Neverlose.ScreenGui, true, true
        ui._connections, ui._destroyed = {}, false
        getgenv().__XGSNeverloseUI = ui
        function ui:_listen(event, callback)
            local connection = event:Connect(callback)
            self._connections[connection] = true
            return connection
        end
        function ui:_viewport() return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720) end
        function ui:Dispatch(callback, ...) if not Lib._unloaded then return callback(...) end ; return end
        function ui:SetVisible(value) if not self._destroyed and self.Visible ~= value then self.Signal:SetValue(value) end end
        function ui:Toggle() self:SetVisible(not self.Visible) end
        ui.Signal:Connect(function(value) ui.Visible = value end)
        local savedMouse
        local mouseBinding = "XGS_NeverloseMouse_" .. Neverlose.RandomString()
        local Run = game:GetService("RunService")
        local function updateMouse()
            if ui.Visible and ui.UnlockMouse then
                if not savedMouse then savedMouse = { Input.MouseBehavior, Input.MouseIconEnabled } end
                Input.MouseBehavior, Input.MouseIconEnabled = Enum.MouseBehavior.Default, true
            elseif savedMouse then
                Input.MouseBehavior, Input.MouseIconEnabled = savedMouse[1], savedMouse[2]
                savedMouse = nil
            end
        end
        Run:BindToRenderStep(mouseBinding, Enum.RenderPriority.Last.Value + 50, updateMouse)
        self:OnUnload(function()
            Run:UnbindFromRenderStep(mouseBinding)
            ui.Visible = false
            updateMouse()
        end)
        function ui:IsInputReserved(input)
            if Neverlose.CapturingKey or Neverlose.CapturedInput == input then return true end
            if Input:GetFocusedTextBox() then return false end
            local name = inputKey(input)
            for _, object in pairs(Lib.Options) do
                if object.Kind == "key" and object.Value ~= "None" and object.Value == name then return true end
            end
            return false
        end
        function ui:SetAccent(color)
            local previous = Neverlose.AccentColor
            Neverlose.AccentColor = color
            for _, instance in ipairs(Neverlose.OwnedInstances) do
                if instance:IsA("GuiObject") then
                    if instance.BackgroundColor3 == previous then instance.BackgroundColor3 = color end
                    if instance:IsA("TextLabel") and instance.TextColor3 == previous then instance.TextColor3 = color end
                    if instance:IsA("ImageLabel") and instance.ImageColor3 == previous then instance.ImageColor3 = color end
                end
            end
            self:RefreshFeatureList()
        end
        function ui:SetTransparency(value) self.Root.BackgroundTransparency = value end
        function ui:SetWindowSize(name)
            local sizes = { ["紧凑"] = Vector2.new(760, 540), ["标准"] = Vector2.new(900, 650), ["宽屏"] = Vector2.new(1100, 720) }
            local size = sizes[name] or sizes["标准"]
            local viewport = self:_viewport()
            self:SetSize(UDim2.fromOffset(math.min(size.X, viewport.X - 24), math.min(size.Y, viewport.Y - 24)))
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
            self.FeatureLabel.Text = table.concat(lines, "\n")
            self.FeatureLabel.TextColor3 = Neverlose.AccentColor
        end
        function ui:SetFeatureList(config)
            if config.Enabled ~= nil then self.FeatureListEnabled = config.Enabled end
            self.FeatureListPosition = config.Position or self.FeatureListPosition or "TopRight"
            if not self.FeatureLabel then
                local label = Instance.new("TextLabel")
                label.Name, label.BackgroundTransparency, label.BorderSizePixel = "XGS_Enabled", 1, 0
                label.Font, label.TextSize = Enum.Font.SourceSans, 14
                label.TextYAlignment, label.Size = Enum.TextYAlignment.Top, UDim2.fromOffset(350, 500)
                label.ZIndex, label.Parent = 20000, self.ScreenGui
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
            self:RefreshFeatureList()
        end

        local icons = { crosshair = "crosshairs", skull = "skull", gun = "crosshairs", eye = "eye", user = "person", move = "arrows-move", globe = "globe", brush = "paintbrush", box = "cube", settings = "gear", antiaim = "crosshairs" }
        for _, tab in ipairs(self._tabs) do
            tab.Control = ui:AddTab({ Name = tab.title, Icon = icons[tab.icon] or "gear" })
            for _, group in ipairs(tab.groups) do
                local native = tab.Control:AddSection({ Name = group.title, Position = group.Position })
                group.Section = sectionFor(native)
                for _, object in ipairs(group.items) do
                    if object.Skip then continue end
                    if object.Kind == "label" then
                        native:AddLabel(object.Title, true)
                    elseif object.Kind == "button" then
                        native:AddButton({ Name = object.Title, Callback = function() invoke(object.Title, object.Callback) end })
                    else
                        local options = object.Settings
                        local label = native:AddLabel(options.Text or object.Flag)
                        if options.Tooltip then label:ToolTip(options.Tooltip) end
                        local config = { Default = object.Value, Flag = object.Flag,
                            Callback = function(value) changed(object, value) end }
                        if object.Kind == "key" then
                            attachKey(label, object)
                        elseif object.Kind == "toggle" then
                            object.Control = label:AddToggle(config)
                        elseif object.Kind == "slider" then
                            config.Min, config.Max, config.Rounding, config.Type, config.Size = options.Min, options.Max, options.Rounding or 0, options.Suffix or "", 110
                            object.Control = label:AddSlider(config)
                        elseif object.Kind == "dropdown" then
                            config.Values, config.Size = options.Values, 125
                            object.Control = label:AddDropdown(config)
                        elseif object.Kind == "input" then
                            config.Placeholder, config.Numeric, config.Size = options.Placeholder or "", options.Numeric == true, 125
                            object.Control = label:AddTextInput(config)
                        elseif object.Kind == "color" then
                            object.Control = label:AddColorPicker(config)
                        end
                        if object.Kind == "toggle" then
                            local keyFlag = object.Flag == "ThirdPerson" and "TpHotkey" or object.Flag .. "Key"
                            if keyFlag == "AStopKey" then keyFlag = "AStopToggleKey" end
                            local binding = self.Options[keyFlag]
                            if not binding then
                                binding = register({ items = {} }, keyFlag, "key", {}, "None")
                            end
                            binding.Target = object
                            -- Explicit key rows are rendered in their own groups.
                            if not binding.Settings.Text then attachKey(label, binding) end
                        end
                        local textWidth = object.Kind == "toggle" and 110 or 160
                        label.TextLabel.Size = UDim2.new(1, -textWidth, 0, 16)
                        label.TextLabel.TextTruncate = Enum.TextTruncate.AtEnd
                        if not options.Tooltip then label:ToolTip(options.Text or object.Flag) end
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

        local storage = self._tabs[#self._tabs].Control:AddSection({ Name = "配置存档", Position = "left" })
        local name = storage:AddLabel("存档名称"):AddTextInput({ Default = "default", Placeholder = "英文或数字" })
        local function configName()
            return (tostring(name:GetValue()):gsub("[^%w_%-]", "")):sub(1, 48)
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
                    savedDropdown:SetValue(selectedSaved)
                end)
            end
        end
        local okDropdown, errDropdown = pcall(function()
            savedDropdown = storage:AddLabel("已保存配置"):AddDropdown({
                Values = savedNames,
                Default = selectedSaved,
                Callback = function(value)
                    if value and value ~= "（无配置）" then
                        selectedSaved = value
                        pcall(function() name:SetValue(value) end)
                    end
                end,
            })
        end)
        if not okDropdown then Runtime.Game:issue("ConfigDropdown", errDropdown) end
        storage:AddButton({ Name = "保存配置", Callback = function()
            invoke("保存配置", function()
                assert(type(writefile) == "function", "执行器未提供 writefile")
                local savedName = configName()
                writefile(configPath(), Http:JSONEncode(ui:ExportConfig()))
                refreshSaved(savedName)
                self:Notify({ Title = "配置", Description = "已保存" })
            end)
        end })
        storage:AddButton({ Name = "加载配置", Callback = function()
            invoke("加载配置", function()
                assert(type(readfile) == "function", "执行器未提供 readfile")
                ui:ImportConfig(Http:JSONDecode(readfile(configPath())))
                self:Notify({ Title = "配置", Description = "已加载" })
            end)
        end })
        Neverlose:CreateInput(ui.ConfigButton, function()
            for index, tab in ipairs(ui.Tabs) do tab.SetValue(index == #ui.Tabs) end
            ui.CurrentTab = #ui.Tabs
        end)
        ui.ConfigNameLabel.Text = "配置"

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
            if self._unloaded or Neverlose.CapturingKey or Input:GetFocusedTextBox() then return end
            local key = inputKey(input)
            if down[key] then return end
            down[key] = true
            for _, object in pairs(self.Options) do
                if object.Kind == "key" then
                    -- 绑定框在原生控件里已经更新了值时，再同步一次 object.Value；
                    -- 这样即使某次 Callback 丢失，按下的键仍能命中。
                    if object.Control and type(object.Control.GetValue) == "function" then
                        local ok, value = pcall(object.Control.GetValue, object.Control)
                        if ok and value ~= nil then object.Value = normalize(object, value) end
                    end
                    if object.Value ~= "None" and object.Value == key then
                        object.Held = true
                        local target = keyTarget(object)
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
            if Neverlose.CapturedInput == input then Neverlose.CapturedInput = nil end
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
end

end)()(NeverloseUI, Runtime, disconnectAll)
Library:OnUnload(function() Runtime.Game:destroy() end)
Runtime.UILibrary = Library
local Options = Library.Options
-- XGS_NEVERLOSE_UI_END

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
    local ui = getgenv().__XGSNeverloseUI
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
        elseif C.environment().__XGSNeverloseUI and C.environment().__XGSNeverloseUI.Visible then reason="菜单打开"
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
    local ui = getgenv().__XGSNeverloseUI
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
            local ui = getgenv().__XGSNeverloseUI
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
sL2:AddLabel("Neverlose UI · 4lpaca")
sL2:AddLabel("点击按键框绑定；Esc 取消，Backspace 清除；齿轮设置按键模式")

do
    local appearance = T.Settings:AddLeftGroupbox("Neverlose 界面")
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