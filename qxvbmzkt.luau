--[[
    Roblox Game MCP Bridge (游戏内 Luau 采集脚本)
    兼容：Potassium / Real（request、getproperties、decompile、getconnections、getloadedmodules 等按能力检测并降级）
    作用：轮询本机 MCP 服务（默认 http://127.0.0.1:8765），执行只读采集命令并回传 JSON。
    配置：修改下方 CONFIG.BaseUrl / CONFIG.Token，使其与 server.py 的 --port / --token 一致。
]]
local CONFIG = {
    BaseUrl = "http://127.0.0.1:8765",
    Token = "local",
    PollInterval = 0.25,
    MaxBackoff = 3.0,
    PropStringMax = 4000,
}

local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")

local function safe(fn, ...)
    local ok, a, b = pcall(fn, ...)
    if ok then return a, b end
    return nil, a
end

local function hasGlobal(name)
    local v = safe(function() return rawget(_G, name) end)
    return v
end

local function pickRequest()
    local candidates = {}
    local direct = safe(function() return request end)
    if type(direct) == "function" then table.insert(candidates, "request") end
    local httpReq = safe(function() return rawget(_G, "http_request") end)
    if type(httpReq) == "function" then table.insert(candidates, "http_request") end
    local httpTbl = safe(function() return rawget(_G, "http") end)
    if type(httpTbl) == "table" and type(httpTbl.request) == "function" then table.insert(candidates, "http.request") end
    local synTbl = safe(function() return rawget(_G, "syn") end)
    if type(synTbl) == "table" and type(synTbl.request) == "function" then table.insert(candidates, "syn.request") end
    table.sort(candidates)
    return candidates
end

local function resolveRequest()
    local direct = safe(function() return request end)
    if type(direct) == "function" then return direct, "request" end
    local httpReq = safe(function() return rawget(_G, "http_request") end)
    if type(httpReq) == "function" then return httpReq, "http_request" end
    local httpTbl = safe(function() return rawget(_G, "http") end)
    if type(httpTbl) == "table" and type(httpTbl.request) == "function" then return httpTbl.request, "http.request" end
    local synTbl = safe(function() return rawget(_G, "syn") end)
    if type(synTbl) == "table" and type(synTbl.request) == "function" then return synTbl.request, "syn.request" end
    return nil, nil
end
local function pathOf(inst)
    if inst == nil then return nil end
    if inst == game then return "game" end
    local ok, full = pcall(function() return inst:GetFullName() end)
    if ok and type(full) == "string" and full ~= "" then
        return "game." .. full
    end
    local ok2, text = pcall(tostring, inst)
    if ok2 and type(text) == "string" then return text end
    return "game.<unknown>"
end

local function classNameOf(inst)
    local ok, cls = pcall(function() return inst.ClassName end)
    if ok and type(cls) == "string" then return cls end
    return "Instance"
end

local function nameOf(inst)
    local ok, n = pcall(function() return inst.Name end)
    if ok and n ~= nil then return tostring(n) end
    return "?"
end

local function childCountOf(inst)
    local ok, n = pcall(function() return #inst:GetChildren() end)
    if ok and type(n) == "number" then return n end
    return 0
end

local function isA(inst, cls)
    local ok, r = pcall(function() return inst:IsA(cls) end)
    return ok and r == true
end

local function isInstance(v)
    local ok, t = pcall(typeof, v)
    return ok and t == "Instance"
end

local function splitPath(path)
    local parts = {}
    for seg in string.gmatch(path, "[^%.]+") do
        parts[#parts + 1] = seg
    end
    return parts
end

local function resolvePath(rawPath)
    if type(rawPath) ~= "string" or rawPath == "" then return nil, "路径为空" end
    local path = rawPath
    if path == "game" then return game end
    if string.sub(path, 1, 5) == "game." then path = string.sub(path, 6) end
    local segs = splitPath(path)
    if #segs == 0 then return game end
    local cur = game
    for i, seg in ipairs(segs) do
        local nxt = nil
        if i == 1 then
            local ok, svc = pcall(function() return game:GetService(seg) end)
            if ok and svc ~= nil then
                local ok2, exists = pcall(function() return game:FindFirstChild(seg) ~= nil end)
                if ok2 and exists then nxt = svc end
            end
        end
        if nxt == nil then
            local ok, ch = pcall(function() return cur:FindFirstChild(seg) end)
            if ok and ch ~= nil then nxt = ch end
        end
        if nxt == nil then
            -- 名称里含点号等情况：用完整名精确兜底
            local target = "game." .. path
            local ok, desc = pcall(function() return game:GetDescendants() end)
            if ok and type(desc) == "table" then
                for _, d in ipairs(desc) do
                    if pathOf(d) == target then return d end
                end
            end
            return nil, "找不到实例：" .. tostring(seg)
        end
        cur = nxt
    end
    return cur
end
local sanitizeTable, makeInstanceRef
local function sanitizeValue(v, depth, seen, maxStr, maxItems)
    local t = type(v)
    if v == nil then return nil end
    if t == "boolean" then return v end
    if t == "number" then
        if v == v and v ~= math.huge and v ~= -math.huge then return v end
        return tostring(v)
    end
    if t == "string" then
        if #v > maxStr then return string.sub(v, 1, maxStr) .. "...[truncated]" end
        return v
    end
    if t == "table" then
        if depth <= 0 then return "[table]" end
        return sanitizeTable(v, depth, seen, maxStr, maxItems)
    end
    if t == "function" then return "[function]" end
    if t == "thread" then return "[thread]" end
    if t == "buffer" then return "[buffer]" end
    local ok, tn = pcall(typeof, v)
    tn = ok and tn or t
    if tn == "Instance" then return makeInstanceRef(v) end
    if tn == "RBXScriptSignal" then return "[RBXScriptSignal]" end
    local ok2, ts = pcall(tostring, v)
    if ok2 and type(ts) == "string" then return ts end
    return "[" .. tostring(tn) .. "]"
end
makeInstanceRef = function(inst)
    return { __type = "Instance", path = pathOf(inst), className = classNameOf(inst), name = nameOf(inst) }
end

sanitizeTable = function(v, depth, seen, maxStr, maxItems)
    if seen[v] then return "<cycle>" end
    seen[v] = true
    local count, maxIndex, isArray = 0, 0, true
    for k in pairs(v) do
        count = count + 1
        if type(k) == "number" and k >= 1 and k == math.floor(k) then
            if k > maxIndex then maxIndex = k end
        else
            isArray = false
        end
    end
    if isArray and maxIndex ~= count then isArray = false end
    local out
    if isArray then
        out = {}
        for i = 1, maxIndex do
            out[i] = sanitizeValue(v[i], depth - 1, seen, maxStr, maxItems)
        end
    else
        out = {}
        local n = 0
        for k, val in pairs(v) do
            n = n + 1
            if n > maxItems then
                out["__truncatedKeys"] = count - n + 1
                break
            end
            out[tostring(k)] = sanitizeValue(val, depth - 1, seen, maxStr, maxItems)
        end
    end
    seen[v] = nil
    return out
end
local UNIVERSAL_PROPS = { "Name", "ClassName", "Parent", "Archivable" }
local CLASS_PROPS = {
    BasePart = { "Position", "CFrame", "Size", "Rotation", "Anchored", "CanCollide", "CanTouch", "CanQuery", "CastShadow", "Transparency", "Reflectance", "Material", "Color", "BrickColor", "Shape", "Massless", "AssemblyLinearVelocity", "AssemblyAngularVelocity", "Velocity", "LookVector" },
    Model = { "PrimaryPart", "WorldPivot", "ModelStreamingMode" },
    Humanoid = { "Health", "MaxHealth", "WalkSpeed", "JumpPower", "JumpHeight", "AutoRotate", "MoveDirection", "PlatformStand", "Sit", "FloorMaterial", "HipHeight", "RigType", "DisplayDistanceType", "HealthDisplayDistance", "NameDisplayDistance" },
    Player = { "DisplayName", "UserId", "Team", "TeamColor", "Character", "AccountAge", "MembershipType", "Neutral", "CameraMode", "CameraMaxZoomDistance", "CameraMinZoomDistance" },
    Camera = { "CFrame", "Focus", "FieldOfView", "CameraType", "CameraSubject", "ViewportSize", "DiagonalFieldOfView" },
    Lighting = { "Ambient", "Brightness", "ClockTime", "TimeOfDay", "ColorShift_Top", "ColorShift_Bottom", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation", "FogColor", "FogEnd", "FogStart", "GeographicLatitude", "GlobalShadows", "OutdoorAmbient", "ShadowSoftness", "Technology", "WaterWaveSize", "WaterWaveSpeed" },
    GuiObject = { "Position", "Size", "AnchorPoint", "Visible", "BackgroundColor3", "BackgroundTransparency", "BorderColor3", "BorderSizePixel", "LayoutOrder", "ZIndex", "Rotation", "AutomaticSize", "Active", "ClipsDescendants" },
    TextLabel = { "Text", "TextColor3", "TextSize", "TextStrokeColor3", "TextStrokeTransparency", "Font", "FontFace", "TextScaled", "TextWrapped", "TextXAlignment", "TextYAlignment", "RichText" },
    TextButton = { "Text", "TextColor3", "TextSize", "AutoButtonColor", "Modal", "Selected" },
    TextBox = { "Text", "PlaceholderText", "ClearTextOnFocus", "TextEditable", "MultiLine", "TextColor3", "TextSize" },
    ImageLabel = { "Image", "ImageColor3", "ImageTransparency", "ScaleType", "ImageRectOffset", "ImageRectSize", "ResampleMode" },
    Sound = { "SoundId", "Playing", "Volume", "Looped", "TimePosition", "PlaybackSpeed", "PlayOnRemove", "SoundGroup" },
    Attachment = { "Position", "CFrame", "Orientation", "WorldPosition", "WorldCFrame" },
    LuaSourceContainer = { "Enabled", "Disabled", "RunContext" },
    ProximityPrompt = { "ActionText", "ObjectText", "HoldDuration", "MaxActivationDistance", "Enabled", "KeyboardKeyCode", "GamepadKeyCode", "RequiresLineOfSight", "ClickablePrompt", "Exclusivity", "UIOffset" },
    ValueBase = { "Value" },
    Team = { "TeamColor", "AutoAssignable" },
    Tool = { "ToolTip", "RequiresHandle", "CanBeDropped", "Enabled", "Grip", "GripPos", "GripForward", "GripRight", "GripUp" },
    ClickDetector = { "MaxActivationDistance", "CursorIcon" },
    Workspace = { "Gravity", "FallenPartsDestroyHeight", "CurrentCamera", "DistributedGameTime", "StreamingEnabled", "Terrain" },
}
local function sanitizePropValue(v, maxStr)
    local ok, res = pcall(sanitizeValue, v, 2, {}, maxStr or 4000, 250)
    if ok then return res end
    return "[unserializable]"
end
local function getPropertiesFor(inst, maxStr)
    local all = nil
    local okGP = pcall(function() all = getproperties(inst) end)
    if okGP and type(all) == "table" then
        local out = {}
        for k, v in pairs(all) do
            if type(k) == "string" then
                out[k] = sanitizePropValue(v, maxStr)
            end
        end
        if next(out) ~= nil then return out, "getproperties" end
    end
    local out = {}
    local tried = {}
    local function tryKey(key)
        if tried[key] then return end
        tried[key] = true
        local ok, val = pcall(function() return inst[key] end)
        if ok then out[key] = sanitizePropValue(val, maxStr) end
    end
    for _, k in ipairs(UNIVERSAL_PROPS) do tryKey(k) end
    for cls, keys in pairs(CLASS_PROPS) do
        if isA(inst, cls) then
            for _, k in ipairs(keys) do tryKey(k) end
        end
    end
    return out, "fallback"
end
local function getAttrs(inst)
    local ok, attrs = pcall(function() return inst:GetAttributes() end)
    if not ok or type(attrs) ~= "table" then return {} end
    local out = {}
    for k, v in pairs(attrs) do out[tostring(k)] = sanitizePropValue(v, 1000) end
    return out
end
local function getTags(inst)
    local ok, tags = pcall(function() return CollectionService:GetTags(inst) end)
    if ok and type(tags) == "table" then return tags end
    return {}
end
local REMOTE_CLASSES = { RemoteEvent = true, UnreliableRemoteEvent = true, RemoteFunction = true, BindableEvent = true, BindableFunction = true }
local REMOTE_SIGNALS = {
    RemoteEvent = { "OnClientEvent", "OnServerEvent" },
    UnreliableRemoteEvent = { "OnClientEvent", "OnServerEvent" },
    RemoteFunction = { "OnClientInvoke", "OnServerInvoke" },
    BindableEvent = { "Event" },
    BindableFunction = { "OnInvoke" },
}
local function getSignalSummary(inst)
    local cls = classNameOf(inst)
    local sigNames = REMOTE_SIGNALS[cls]
    if not sigNames then return nil end
    local hasGC = type(getconnections) == "function"
    local out = {}
    for _, sigName in ipairs(sigNames) do
        local okSig, sig = pcall(function() return inst[sigName] end)
        if okSig and sig ~= nil then
            local entry = { signal = sigName, count = 0, connectionsAvailable = hasGC }
            if hasGC then
                local okC, conns = pcall(getconnections, sig)
                if okC and type(conns) == "table" then
                    entry.count = #conns
                    local details = {}
                    for i, c in ipairs(conns) do
                        if i > 50 then break end
                        local d = {}
                        d.enabled = select(2, pcall(function() return c.Enabled end))
                        d.luaConnection = select(2, pcall(function() return c.LuaConnection end))
                        d.foreignState = select(2, pcall(function() return c.ForeignState end))
                        local okS, scr = pcall(function() return c.Script end)
                        if okS and scr ~= nil and isInstance(scr) then d.script = pathOf(scr) end
                        local okF, fn = pcall(function() return c.Function end)
                        if okF then if type(fn) == "function" then d.hasFunction = true elseif type(fn) == "string" then d.callbackType = fn end end
                        details[i] = d
                    end
                    entry.details = details
                elseif not okC then
                    entry.error = tostring(conns)
                end
            end
            out[#out + 1] = entry
        end
    end
    return out
end
local function collectDescendants(root, maxScan)
    maxScan = maxScan or 50000
    local list = {}
    local ok, desc = pcall(function() return root:GetDescendants() end)
    if ok and type(desc) == "table" then
        for i, inst in ipairs(desc) do
            if i > maxScan then return list, true end
            list[i] = inst
        end
        return list, false
    end
    local queue = { root }
    local head = 1
    while head <= #queue and #list < maxScan do
        local cur = queue[head]
        head = head + 1
        local ok2, kids = pcall(function() return cur:GetChildren() end)
        if ok2 then
            for _, ch in ipairs(kids) do
                list[#list + 1] = ch
                queue[#queue + 1] = ch
            end
        end
    end
    return list, (#queue > head)
end
local function collectScripts(includeLoaded)
    local list, seen = {}, {}
    local function add(inst)
        if inst == nil or seen[inst] then return end
        if not isInstance(inst) then return end
        if not isA(inst, "LuaSourceContainer") then return end
        seen[inst] = true
        local parent = nil
        local okP, par = pcall(function() return inst.Parent end)
        if okP and par ~= nil then parent = pathOf(par) end
        list[#list + 1] = {
            path = pathOf(inst),
            name = nameOf(inst),
            className = classNameOf(inst),
            parentPath = parent,
        }
        return list[#list]
    end
    local desc = collectDescendants(game, 200000)
    for _, inst in ipairs(desc) do add(inst) end
    if includeLoaded and type(getloadedmodules) == "function" then
        pcall(function()
            for _, m in ipairs(getloadedmodules()) do add(m) end
        end)
    end
    table.sort(list, function(a, b) return tostring(a.path) < tostring(b.path) end)
    return list
end
local function readScriptSource(inst, maxChars)
    local src, srcType = nil, nil
    local decompileErr = nil
    if type(decompile) == "function" then
        local ok, res = pcall(decompile, inst)
        if ok and type(res) == "string" and #res > 0 then src = res; srcType = "decompile" else decompileErr = tostring(res) end
    end
    if src == nil then
        local ok, res = pcall(function() return inst.Source end)
        if ok and type(res) == "string" and #res > 0 then src = res; srcType = "source" end
    end
    local bytecodeBytes = nil
    if src == nil and type(getscriptbytecode) == "function" then
        local ok, bc = pcall(getscriptbytecode, inst)
        if ok and type(bc) == "string" then bytecodeBytes = #bc; srcType = "bytecode-only" end
    end
    local truncated = false
    if src ~= nil and maxChars and #src > maxChars then src = string.sub(src, 1, maxChars); truncated = true end
    return {
        path = pathOf(inst),
        name = nameOf(inst),
        className = classNameOf(inst),
        source = src, sourceType = srcType, bytes = src and #src or bytecodeBytes, truncated = truncated,
        available = src ~= nil,
    }
end
local Handlers = {}
function Handlers.ping()
    return { pong = true, time = os.time(), placeId = game.PlaceId, jobId = game.JobId }
end
function Handlers.get_game_info(params)
    local info = {
        placeId = game.PlaceId,
        gameId = game.GameId,
        jobId = game.JobId,
        placeVersion = game.PlaceVersion,
        creatorId = game.CreatorId,
        creatorType = tostring(game.CreatorType),
        workspaceName = game.Workspace.Name,
        loaded = game:IsLoaded(),
        time = os.time(),
    }
    local ok, players = pcall(function() return game:GetService("Players") end)
    if ok and players then
        local lp = players.LocalPlayer
        if lp then info.localPlayer = { name = lp.Name, displayName = lp.DisplayName, userId = lp.UserId, path = pathOf(lp) } end
        local okP, arr = pcall(function() return players:GetPlayers() end)
        if okP and type(arr) == "table" then
            info.playerCount = #arr
            local names = {}
            for _, pl in ipairs(arr) do names[#names + 1] = pl.Name end
            info.playerNames = names
        end
    end
    if params.include_services ~= false then
        local svcs = {}
        local okC, kids = pcall(function() return game:GetChildren() end)
        if okC and type(kids) == "table" then
            for _, ch in ipairs(kids) do
                svcs[#svcs + 1] = { name = ch.Name, className = classNameOf(ch), childCount = childCountOf(ch), path = pathOf(ch) }
            end
        end
        info.services = svcs
    end
    if params.include_class_counts ~= false then
        local counts, total = {}, 0
        local desc = collectDescendants(game, 200000)
        for _, inst in ipairs(desc) do
            local c = classNameOf(inst)
            counts[c] = (counts[c] or 0) + 1
            total = total + 1
        end
        info.instanceCount = total
        info.classCounts = counts
    end
    return info
end
function Handlers.get_tree(params)
    local root, err = resolvePath(params.path or "game")
    if not root then return { error = err } end
    local maxDepth = tonumber(params.depth) or 2
    local maxNodes = math.clamp(tonumber(params.max_nodes) or 800, 1, 50000)
    local offset = math.max(0, tonumber(params.offset) or 0)
    local nodes = {}
    local queue = { { inst = root, depth = 0, path = pathOf(root) } }
    local head, count = 1, 0
    while head <= #queue and #nodes < maxNodes do
        local item = queue[head]
        head = head + 1
        local okK, kids = pcall(function() return item.inst:GetChildren() end)
        if not okK or type(kids) ~= "table" then kids = {} end
        count = count + 1
        if count > offset then
            nodes[#nodes + 1] = { path = item.path, name = nameOf(item.inst), className = classNameOf(item.inst), depth = item.depth, childCount = #kids }
        end
        if item.depth < maxDepth then
            for _, ch in ipairs(kids) do
                local okP, full = pcall(function() return ch:GetFullName() end)
                local cp = (okP and type(full) == "string" and full ~= "") and ("game." .. full) or (item.path .. "." .. nameOf(ch))
                queue[#queue + 1] = { inst = ch, depth = item.depth + 1, path = cp }
            end
        end
    end
    return { root = pathOf(root), nodes = nodes, returned = #nodes, offset = offset, truncated = (head <= #queue) or (#nodes >= maxNodes and #queue >= head), nextOffset = offset + #nodes }
end
function Handlers.get_children(params)
    local inst, err = resolvePath(params.path)
    if not inst then return { error = err } end
    local offset = math.max(0, tonumber(params.offset) or 0)
    local limit = math.clamp(tonumber(params.limit) or 200, 1, 2000)
    local ok, kids = pcall(function() return inst:GetChildren() end)
    if not ok or type(kids) ~= "table" then return { error = "无法获取子对象: " .. tostring(kids) } end
    local out = {}
    for i = offset + 1, math.min(#kids, offset + limit) do
        local ch = kids[i]
        out[#out + 1] = { path = pathOf(ch), name = nameOf(ch), className = classNameOf(ch), childCount = childCountOf(ch) }
    end
    return { path = pathOf(inst), totalChildren = #kids, offset = offset, returned = #out, children = out }
end
function Handlers.get_instance(params)
    local inst, err = resolvePath(params.path)
    if not inst then return { error = err } end
    local out = {
        path = pathOf(inst),
        name = nameOf(inst),
        className = classNameOf(inst),
        childCount = childCountOf(inst),
        attributes = getAttrs(inst),
        tags = getTags(inst),
    }
    local okP, par = pcall(function() return inst.Parent end)
    if okP and par ~= nil then out.parentPath = pathOf(par) end
    if params.include_properties ~= false then
        local props, source = getPropertiesFor(inst, tonumber(params.max_string) or CONFIG.PropStringMax)
        out.properties = props
        out.propertiesSource = source
    end
    if REMOTE_CLASSES[out.className] then
        out.signalConnections = getSignalSummary(inst)
    end
    if params.include_children ~= false then
        local ok, kids = pcall(function() return inst:GetChildren() end)
        if ok and type(kids) == "table" then
            local chOut = {}
            for i, ch in ipairs(kids) do
                if i > 300 then out.childrenTruncated = true break end
                chOut[i] = { path = pathOf(ch), name = nameOf(ch), className = classNameOf(ch), childCount = childCountOf(ch) }
            end
            out.children = chOut
        end
    end
    return out
end
function Handlers.get_attributes(params)
    local inst, err = resolvePath(params.path)
    if not inst then return { error = err } end
    return { path = pathOf(inst), className = classNameOf(inst), attributes = getAttrs(inst), tags = getTags(inst) }
end
function Handlers.find_instances(params)
    local root, err = resolvePath(params.path or "game")
    if not root then return { error = err } end
    local cls = tostring(params.class_name or "")
    local query = string.lower(tostring(params.query or ""))
    local offset = math.max(0, tonumber(params.offset) or 0)
    local limit = math.clamp(tonumber(params.limit) or 100, 1, 1000)
    local maxScan = math.clamp(tonumber(params.max_scan) or 50000, 1, 500000)
    local desc, scanTruncated = collectDescendants(root, maxScan)
    local matched = {}
    local scanned = 0
    for _, inst in ipairs(desc) do
        scanned = scanned + 1
        local ok = true
        if cls ~= "" then
            if isA(inst, cls) then ok = true else ok = (classNameOf(inst) == cls) end
        end
        if ok and query ~= "" then
            local hay = string.lower(nameOf(inst) .. " " .. classNameOf(inst) .. " " .. pathOf(inst))
            if string.find(hay, query, 1, true) == nil then ok = false end
        end
        if ok then matched[#matched + 1] = inst end
    end
    local results = {}
    local includeProps = params.include_properties == true
    for i = offset + 1, math.min(#matched, offset + limit) do
        local inst = matched[i]
        local item = { path = pathOf(inst), name = nameOf(inst), className = classNameOf(inst), childCount = childCountOf(inst) }
        if includeProps then item.properties = getPropertiesFor(inst, 2000) end
        results[#results + 1] = item
    end
    return { root = pathOf(root), scanned = scanned, totalMatched = #matched, offset = offset, returned = #results, truncated = (#matched > offset + limit), scanTruncated = scanTruncated, results = results }
end
function Handlers.get_instances_props(params)
    local paths = params.paths or {}
    local maxStr = tonumber(params.max_string) or 2000
    local items = {}
    for _, p in ipairs(paths) do
        local inst, err = resolvePath(p)
        if inst then
            local props, src = getPropertiesFor(inst, maxStr)
            items[#items + 1] = { path = p, properties = props, propertiesSource = src, attributes = getAttrs(inst), tags = getTags(inst) }
        else
            items[#items + 1] = { path = p, error = err }
        end
    end
    return { items = items }
end
function Handlers.list_scripts(params)
    local keyword = string.lower(tostring(params.keyword or ""))
    local list = collectScripts(params.include_loaded ~= false)
    local filtered = {}
    for _, s in ipairs(list) do
        if keyword == "" or string.find(string.lower(s.path), keyword, 1, true) or string.find(string.lower(s.name), keyword, 1, true) then
            filtered[#filtered + 1] = s
        end
    end
    local offset = math.max(0, tonumber(params.offset) or 0)
    local limit = math.clamp(tonumber(params.limit) or 200, 1, 5000)
    local out = {}
    for i = offset + 1, math.min(#filtered, offset + limit) do out[#out + 1] = filtered[i] end
    return { total = #filtered, offset = offset, returned = #out, truncated = (#filtered > offset + limit), scripts = out }
end
function Handlers.get_script_source(params)
    local inst, err = resolvePath(params.path)
    if not inst then return { error = err } end
    if not isA(inst, "LuaSourceContainer") then
        return { error = "目标不是脚本(LuaSourceContainer): " .. classNameOf(inst), path = pathOf(inst), className = classNameOf(inst) }
    end
    return readScriptSource(inst, tonumber(params.max_chars) or 400000)
end
function Handlers.search_scripts(params)
    local keyword = tostring(params.keyword or "")
    if keyword == "" then return { error = "keyword 不能为空" } end
    local lkey = string.lower(keyword)
    local maxMatches = math.clamp(tonumber(params.max_matches) or 40, 1, 500)
    local maxScripts = math.clamp(tonumber(params.max_scripts) or 300, 1, 5000)
    local context = math.clamp(tonumber(params.context) or 1, 0, 5)
    local list = collectScripts(params.include_loaded ~= false)
    local matches = {}
    local scanned, unavailable = 0, 0
    local truncated = false
    for _, meta in ipairs(list) do
        if scanned >= maxScripts or #matches >= maxMatches then truncated = true break end
        local inst = resolvePath(meta.path)
        if inst then
            scanned = scanned + 1
            local srcInfo = readScriptSource(inst, 400000)
            if srcInfo.source then
                local lines = {}
                for line in string.gmatch(srcInfo.source .. "\n", "(.-)\n") do lines[#lines + 1] = line end
                for idx, line in ipairs(lines) do
                    if string.find(string.lower(line), lkey, 1, true) then
                        local ctx = {}
                        for j = math.max(1, idx - context), math.min(#lines, idx + context) do ctx[#ctx + 1] = lines[j] end
                        matches[#matches + 1] = { path = meta.path, className = meta.className, line = idx, snippet = line, context = ctx, sourceType = srcInfo.sourceType }
                        if #matches >= maxMatches then truncated = true break end
                    end
                end
            else
                unavailable = unavailable + 1
            end
        end
    end
    return { keyword = keyword, scannedScripts = scanned, unavailableScripts = unavailable, totalMatches = #matches, truncated = truncated, matches = matches }
end
function Handlers.get_remotes(params)
    local limit = math.clamp(tonumber(params.limit) or 500, 1, 5000)
    local desc = collectDescendants(game, 200000)
    local remotes = {}
    local total = 0
    for _, inst in ipairs(desc) do
        local cls = classNameOf(inst)
        if REMOTE_CLASSES[cls] then
            total = total + 1
            if #remotes < limit then
                local okP, par = pcall(function() return inst.Parent end)
                remotes[#remotes + 1] = {
                    path = pathOf(inst), name = nameOf(inst), className = cls,
                    parentPath = (okP and par ~= nil) and pathOf(par) or nil,
                    attributes = getAttrs(inst), tags = getTags(inst),
                    signalConnections = getSignalSummary(inst),
                }
            end
        end
    end
    return { total = total, returned = #remotes, truncated = (total > limit), remotes = remotes }
end
function Handlers.get_players(params)
    local Players = game:GetService("Players")
    local lp = Players.LocalPlayer
    local localPos = nil
    local function posOf(pl)
        local okC, ch = pcall(function() return pl.Character end)
        if not (okC and ch) then return nil, nil end
        local okR, root = pcall(function() return ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart end)
        local pos = nil
        if okR and root then
            local okP, p = pcall(function() return root.Position end)
            if okP then pos = p end
        end
        return ch, pos
    end
    local function describe(pl)
        local d = { name = pl.Name, displayName = pl.DisplayName, userId = pl.UserId, path = pathOf(pl), attributes = getAttrs(pl) }
        local okT, team = pcall(function() return pl.Team end)
        if okT and team then d.team = team.Name end
        local ch, pos = posOf(pl)
        if ch then
            d.characterPath = pathOf(ch)
            if pos then d.position = sanitizePropValue(pos, 500) end
            local okH, hum = pcall(function() return ch:FindFirstChildOfClass("Humanoid") end)
            if okH and hum then
                local h = {}
                for _, k in ipairs({ "Health", "MaxHealth", "WalkSpeed", "JumpPower", "JumpHeight", "Sit", "FloorMaterial" }) do
                    local okV, v = pcall(function() return hum[k] end)
                    if okV then h[k] = sanitizePropValue(v, 500) end
                end
                d.humanoid = h
            end
        end
        return d, pos
    end
    local out = { localPlayer = nil, players = {} }
    if lp then
        local d, pos = describe(lp)
        out.localPlayer = d
        localPos = pos
    end
    local okP, arr = pcall(function() return Players:GetPlayers() end)
    if okP and type(arr) == "table" then
        for _, pl in ipairs(arr) do
            local d, pos = describe(pl)
            d.isLocal = (pl == lp)
            if localPos ~= nil and pos ~= nil then
                local okD, dist = pcall(function() return (localPos - pos).Magnitude end)
                if okD then d.distanceToLocal = dist end
            end
            out.players[#out.players + 1] = d
        end
    end
    return out
end
local function httpPost(path, payload)
    local reqFn = resolveRequest()
    if not reqFn then return nil, "未找到可用的 HTTP 请求函数 (request / http_request)" end
    local okEnc, body = pcall(HttpService.JSONEncode, HttpService, payload)
    if not okEnc then return nil, "JSONEncode 失败: " .. tostring(body) end
    local ok, res = pcall(reqFn, {
        Url = CONFIG.BaseUrl .. path,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json", ["X-Bridge-Token"] = CONFIG.Token },
        Body = body,
    })
    if not ok then return nil, tostring(res) end
    if type(res) ~= "table" then return nil, tostring(res) end
    if res.Success == false then return nil, "HTTP " .. tostring(res.StatusCode) .. " " .. tostring(res.StatusMessage or res.Body or "") end
    local okD, data = pcall(HttpService.JSONDecode, HttpService, tostring(res.Body or ""))
    if not okD then return nil, "JSONDecode 失败: " .. tostring(data) end
    return data
end
local function executeCommand(cmd)
    local method = cmd and cmd.method
    local handler = type(method) == "string" and Handlers[method] or nil
    if type(handler) ~= "function" then return false, "未知命令: " .. tostring(method) end
    local ok, res = xpcall(function() return handler(cmd.params or {}) end, function(e) return tostring(e) .. "\n" .. tostring(debug and debug.traceback and debug.traceback() or "") end)
    if not ok then return false, tostring(res) end
    if type(res) == "table" and res.error ~= nil then return false, tostring(res.error) end
    return true, res
end
local env = _G
if type(getgenv) == "function" then local okG, g = pcall(getgenv); if okG and type(g) == "table" then env = g end end
local old = env.RobloxGameMcpBridge
if type(old) == "table" and type(old.stop) == "function" then pcall(old.stop) end
local IDENTITY = nil
if type(getthreadidentity) == "function" then local okI, v = pcall(getthreadidentity); if okI then IDENTITY = v end end
local bridge = { running = true, config = CONFIG, executor = select(2, resolveRequest()) }
function bridge.stop() bridge.running = false end
env.RobloxGameMcpBridge = bridge
local function loop()
    local backoff = 0.5
    while bridge.running do
        local poll, pollErr = httpPost("/poll", {
            token = CONFIG.Token,
            client = "RobloxGameMcpBridge/1.0",
            placeId = game.PlaceId,
            jobId = game.JobId,
            executor = bridge.executor,
        })
        if type(poll) == "table" and poll.ok then
            backoff = 0.5
            local cmd = poll.command
            if type(cmd) == "table" then
                if IDENTITY ~= nil and type(setthreadidentity) == "function" then pcall(setthreadidentity, IDENTITY) end
                local ok, res = executeCommand(cmd)
                if not bridge.running then break end
                local body = { token = CONFIG.Token, id = cmd.id, ok = ok }
                if ok then body.result = res else body.error = (type(res) == "table" and res.error) or tostring(res) end
                local posted, postErr = httpPost("/result", body)
                if not posted and bridge.running then task.wait(0.5) end
            else
                task.wait(CONFIG.PollInterval)
            end
        else
            task.wait(backoff)
            backoff = math.min(CONFIG.MaxBackoff, backoff * 1.6)
        end
    end
    if env.RobloxGameMcpBridge == bridge then env.RobloxGameMcpBridge = nil end
end
local thread = task.spawn(function()
    local ok, err = pcall(loop)
    if not ok and bridge.running then bridge.lastError = tostring(err) end
end)
bridge.thread = thread
return bridge
