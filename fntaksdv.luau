-- Potassium 能力 / 线程权限测试脚本
-- 用途：定位 Potassium 下 "The current thread cannot access 'Instance' (lacking capability Plugin)"
-- 以及 getthreadidentity / setthreadidentity / task.spawn / coroutine / 原生信号线程的差异。
-- 安全说明：不挂钩 metatable、不发任何游戏 Remote、不联网；只创建临时 GUI/Folder 并在结束时全部销毁，
-- 每次改线程身份后都恢复原身份。结果输出到控制台，并在有 writefile 时写入 potassium测试-结果.txt。

local REPORT_LINES = {}
local function log(text)
    text = tostring(text)
    REPORT_LINES[#REPORT_LINES + 1] = text
    print(text)
end
local function section(title)
    log("")
    log("========== " .. title .. " ==========")
end
local function safe(fn, ...)
    local args = table.pack(...)
    local results = table.pack(pcall(function() return fn(table.unpack(args, 1, args.n)) end))
    if results[1] then return true, table.unpack(results, 2, results.n) end
    return false, results[2]
end
local function cleanErr(err)
    return (tostring(err):gsub("%s+", " "))
end
local function errShort(err)
    local s = cleanErr(err)
    if #s > 150 then s = s:sub(1, 150) .. "..." end
    return s
end
local function typeName(v)
    local ok, t = pcall(typeof, v)
    return ok and t or type(v)
end

local function envTable(): {[any]: any}
    local env = _ENV :: any
    if type(env) == "table" then return env end
    local ok, fallback = pcall(function() return (getfenv and getfenv(0)) or _G end)
    if ok and type(fallback) == "table" then return fallback end
    return {}
end

-- 1. 执行器与基础信息 -------------------------------------------------------
section("1. 执行器与基础信息")
if type(identifyexecutor) == "function" then
    local ok, name, ver = pcall(identifyexecutor)
    log("identifyexecutor: ok=" .. tostring(ok) .. " name=" .. tostring(name) .. " ver=" .. tostring(ver))
else
    log("identifyexecutor: 不存在")
end
log("PlaceId = " .. tostring(game.PlaceId) .. ", JobId = " .. tostring(game.JobId))
log("script = " .. tostring(script) .. ", getgenv 可用 = " .. tostring(type(getgenv) == "function"))
if type(isourthread) == "function" then
    local ok, val = pcall(isourthread, coroutine.running())
    log("入口线程 isourthread(thread): ok=" .. tostring(ok) .. " val=" .. tostring(val))
end

-- 2. UNC / Potassium 函数能力清单（只检查存在性，不执行危险操作） -----------
section("2. 函数能力清单（仅检查存在，不调用）")
local GROUPS = {
    {"线程 / 身份", {"getthreadidentity","setthreadidentity","getidentity","setidentity","getthreadcontext","setthreadcontext","get_thread_identity","set_thread_identity","getthreadcaps","setthreadcaps","getthreadcapabilities","setthreadcapabilities","isourthread","checkcaller","getcallingscript"}},
    {"GUI / 隐藏容器", {"gethui","get_hidden_gui","protectgui","protect_gui","getcoregui","setclipboard","getclipboard"}},
    {"元表 / 闭包 / Hook", {"getrawmetatable","setrawmetatable","hookmetamethod","hookfunction","replaceclosure","restorefunction","clonefunction","newcclosure","iscclosure","islclosure","debug.getupvalues","debug.setupvalue","debug.getupvalue","getupvalue","setupvalue","getupvalues","getrenv","getinfo","debug.getinfo","getfunctionhash"}},
    {"实例 / 信号 / 模块", {"cloneref","clonereference","compareinstances","getinstances","getnilinstances","getloadedmodules","getscripts","getrunningscripts","getconnections","getsignalarguments","firesignal","firetouchinterest","fireclickdetector","fireproximityprompt","getcallbackvalue","gethiddenproperty","sethiddenproperty","setscriptable","isscriptable","setreadonly","isreadonly","getrawmetatable","decompile"}},
    {"文件 / 网络 / 资产", {"writefile","appendfile","readfile","delfile","makefolder","isfolder","isfile","listfiles","request","http_request","HttpGet","getcustomasset","getsynasset","setfpscap","queue_on_teleport","loadstring"}},
    {"输入模拟 / 绘制", {"mousemoverel","mousetomove","mouse1press","mouse1release","mouse2press","mouse2release","keypress","keyrelease","Drawing.new","cleardrawcache","getrenderproperty","setrenderproperty"}},
    {"加密 / 其他", {"crypt.encrypt","crypt.decrypt","crypt.base64_encode","crypt.base64_decode","crypt.generatekey","syn.crypt.encrypt","syn.request","syn.protect_gui","syn.gethui","buffer.tostring","bit32.bxor"}},
}
local function lookupPath(path)
    local current = envTable()
    for part in path:gmatch("[^%.]+") do
        if current == nil then return nil end
        local ok, v = pcall(function() return current[part] end)
        if not ok then return nil end
        current = v
    end
    return current
end
for _, group in ipairs(GROUPS) do
    local have, missing = {}, {}
    for _, name in ipairs(group[2]) do
        local t = type(lookupPath(name))
        if t == "function" then have[#have + 1] = name else missing[#missing + 1] = name .. "(" .. t .. ")" end
    end
    log("[" .. group[1] .. "] 可用 " .. #have .. "/" .. #group[2])
    if #missing > 0 then log("  缺失: " .. table.concat(missing, ", ")) end
end

-- 3. 容器与身份读取 ---------------------------------------------------------
section("3. gethui 容器与入口身份")
local HUI = nil
if type(gethui) == "function" then
    local ok, hui = safe(gethui)
    if ok and hui then
        local okInfo, name, class, parent = safe(function() return hui.Name, hui.ClassName, hui.Parent end)
        local parentDesc = "读取失败"
        if okInfo and parent then parentDesc = tostring(select(2, safe(function() return parent.Name end))) end
        log(string.format("gethui() 成功: Name=%s, Class=%s, Parent=%s, typeof=%s",
            tostring(name), tostring(class), parentDesc, typeName(hui)))
        HUI = hui
    else
        log("gethui() 调用失败: " .. errShort(hui))
    end
else
    log("gethui: 不存在")
end
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = game:GetService("Players").LocalPlayer
local PlayerGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")

local ID_FUNCS = {"getthreadidentity","getidentity","getthreadcontext","get_thread_identity","getthreadcaps"}
local function readIdentities()
    local parts = {}
    for _, name in ipairs(ID_FUNCS) do
        local fn = envTable()[name]
        if type(fn) == "function" then
            local ok, v = pcall(fn)
            parts[#parts + 1] = name .. "=" .. tostring(ok and v or ("ERR:" .. errShort(v)))
        end
    end
    return table.concat(parts, " ")
end
local function readMainIdentity()
    if type(getthreadidentity) == "function" then
        local ok, v = pcall(getthreadidentity)
        if ok and type(v) == "number" then return v end
    end
    return nil
end
local function writeIdentity(n)
    if type(setthreadidentity) == "function" then
        local ok, err = pcall(setthreadidentity, n)
        if ok then return true, nil end
        return false, err
    end
    return false, "setthreadidentity 不存在"
end

local ENTRY_ID = readMainIdentity()
log("入口身份读取: " .. readIdentities())

-- 4. 单次 GUI 访问探测（不自行切换身份，身份由外层控制） ----------------------
local CREATED = {}
local function track(obj) CREATED[#CREATED + 1] = obj; return obj end

local function testCreateIn(container, label)
    if not container then return label .. ":无容器" end
    local ok, result = pcall(function()
        local sg = Instance.new("ScreenGui")
        track(sg)
        sg.Name = "PotTestSG"
        sg.Parent = container
        local frame = Instance.new("Frame")
        track(frame)
        frame.Parent = sg
        frame.Visible = false
        frame.Position = UDim2.fromOffset(1, 1)
        local parentOk = (frame.Parent == sg) and (sg.Parent == container)
        sg:Destroy()
        return parentOk
    end)
    if ok then
        if result == true then return "通过" end
        return "失败(Parent不一致)"
    end
    return "失败:" .. errShort(result)
end
local function testRead(container, label)
    if not container then return label .. ":无容器" end
    local ok, err = pcall(function()
        local _ = container.Name
        local _ = #container:GetChildren()
    end)
    if ok then return "通过" end
    return "失败:" .. errShort(err)
end
local function testRich(target, label)
    if not target then return label .. "=无容器" end
    local ok, err = pcall(function()
        local folder = track(Instance.new("Folder"))
        folder.Name = "PotTestFolder"
        folder.Parent = target
        local hl = track(Instance.new("Highlight"))
        hl.Name = "PotTestHL"
        hl.Parent = folder
        local part = track(Instance.new("Part"))
        part.Anchored = true
        part.CanCollide = false
        part.Transparency = 1
        part.Parent = workspace.CurrentCamera
        hl.Adornee = part
        local sg = track(Instance.new("ScreenGui"))
        sg.Parent = target
        local f = track(Instance.new("Frame"))
        f.Parent = sg
        local st = track(Instance.new("UIStroke"))
        st.Parent = f
        folder:Destroy()
        part:Destroy()
        sg:Destroy()
    end)
    if ok then return label .. "=通过" end
    return label .. "=失败:" .. errShort(err)
end
local function probeLine(rich)
    local items = {
        "读HUI=" .. testRead(HUI, "HUI"),
        "写HUI=" .. testCreateIn(HUI, "HUI"),
        "写CoreGui=" .. testCreateIn(CoreGui, "CoreGui"),
        "写PlayerGui=" .. testCreateIn(PlayerGui, "PlayerGui"),
    }
    if rich then items[#items + 1] = testRich(HUI, "HL/Folder/Stroke->HUI") end
    return table.concat(items, " | ")
end

-- 在一个上下文里依次测试：原样身份、写入口身份、写 7、写 8，每次都恢复原身份。
local function probeContext(name)
    local threadStr = tostring(coroutine.running())
    local beforeId = readMainIdentity()
    local own = "n/a"
    if type(isourthread) == "function" then local ok, v = pcall(isourthread, coroutine.running()); if ok then own = tostring(v) end end
    log("【" .. name .. "】thread=" .. threadStr .. " isourthread=" .. own .. " 初始身份: " .. readIdentities())
    log("  [原样(不改身份)] " .. probeLine(true))
    local candidates = {}
    local seen = {}
    local function addCand(v, label)
        if type(v) == "number" and not seen[v] then seen[v] = true; candidates[#candidates + 1] = {Value = v, Label = label} end
    end
    addCand(ENTRY_ID, "入口身份")
    addCand(8, "身份8")
    addCand(7, "身份7")
    addCand(beforeId, "原身份")
    for _, cand in ipairs(candidates) do
        local base = readMainIdentity()
        local okWrite, werr = writeIdentity(cand.Value)
        if not okWrite then
            log("  [setthreadidentity(" .. cand.Value .. ")失败] " .. errShort(werr))
        else
            local after = readMainIdentity()
            local line = probeLine()
            log("  [set(" .. cand.Value .. " " .. cand.Label .. ") 回读=" .. tostring(after) .. "] " .. line)
            local restoredOk, rerr = writeIdentity(base)
            if not restoredOk then log("  !! 恢复原身份失败: " .. errShort(rerr)) end
        end
    end
end

section("4. 不同线程上下文的 GUI 权限矩阵")
probeContext("A. 入口线程（尚未主动 yield）")

-- B/C: task.spawn 新线程，分别在 yield 前后测
local doneB = false
local function runAsyncJob(jobName, yieldMode, doneFlagSetter)
    task.spawn(function()
        probeContext(jobName .. "（yield 前）")
        if yieldMode == "wait" then task.wait() end
        if yieldMode == "waitLong" then task.wait(0.05) end
        probeContext(jobName .. "（task.wait 后）")
        doneFlagSetter(true)
    end)
end
local function waitFlag(getFlag, label)
    local deadline = os.clock() + 3
    while not getFlag() and os.clock() < deadline do task.wait(0.01) end
    if not getFlag() then log("!! 超时未收到回调: " .. label) end
end

runAsyncJob("B. task.spawn 线程", nil, function() doneB = true end)
waitFlag(function() return doneB end, "B")
local doneB2 = false
runAsyncJob("C. task.spawn 线程 task.wait()", "wait", function() doneB2 = true end)
waitFlag(function() return doneB2 end, "C")
local doneB3 = false
runAsyncJob("D. task.spawn 线程 task.wait(0.05)", "waitLong", function() doneB3 = true end)
waitFlag(function() return doneB3 end, "D")

-- E: 入口直接 coroutine.resume 创建的协程
do
    local co = coroutine.create(function() probeContext("E. coroutine.create 由入口同步 resume") end)
    local ok, err = pcall(coroutine.resume, co)
    if not ok then log("E 协程失败: " .. errShort(err)) end
end

-- F: 由 task.spawn 子线程 coroutine.resume 创建的协程
do
    local finished = false
    task.spawn(function()
        local co = coroutine.create(function() probeContext("F. coroutine.create 由 task.spawn 线程 resume") end)
        pcall(coroutine.resume, co)
        finished = true
    end)
    waitFlag(function() return finished end, "F")
end

-- G: 原生信号线程（RunService.Heartbeat）-- 直接由引擎原生线程进入回调
do
    local RunService = game:GetService("RunService")
    local finished = false
    local connection
    connection = RunService.Heartbeat:Connect(function()
        connection:Disconnect()
        probeContext("G. RunService.Heartbeat 原生回调线程")
        finished = true
    end)
    waitFlag(function() return finished end, "G(Heartbeat)")
    pcall(function() connection:Disconnect() end)
end

-- H: BindableEvent 信号回调线程
do
    local be = Instance.new("BindableEvent")
    local finished = false
    local connection
    connection = be.Event:Connect(function()
        connection:Disconnect()
        probeContext("H. BindableEvent.Event 回调线程")
        finished = true
    end)
    be:Fire()
    waitFlag(function() return finished end, "H(BindableEvent)")
    be:Destroy()
end

-- I: UserInputService.InputBegan（不模拟按键，只连上后主动断开，另用一次模拟 input? 跳过以免干扰用户） --
-- 改为测试：UnreliableRemoteEvent 本地 .OnClientEvent 会涉及远程；用 BasePart.Touched 也不稳定。
-- 补充测试：RunService.Stepped（引擎步进回调线程）
do
    local RunService = game:GetService("RunService")
    local finished = false
    local connection
    connection = RunService.Stepped:Connect(function()
        connection:Disconnect()
        probeContext("I. RunService.Stepped 原生回调线程")
        finished = true
    end)
    waitFlag(function() return finished end, "I(Stepped)")
    pcall(function() connection:Disconnect() end)
end

-- 5. 协程工厂跨线程 resume 测试（模拟常驻 GUI 工作线程方案） ------------------
-- I2: task.defer / task.delay / RenderStepped / 手动降身份 测试
do
    local finished = false
    task.defer(function()
        probeContext("I2a. task.defer 回调线程")
        finished = true
    end)
    waitFlag(function() return finished end, "task.defer")
end
do
    local finished = false
    task.delay(0.05, function()
        probeContext("I2b. task.delay 回调线程（定时唤醒后）")
        finished = true
    end)
    waitFlag(function() return finished end, "task.delay")
end
do
    local RunService = game:GetService("RunService")
    local finished = false
    local c
    c = RunService.RenderStepped:Connect(function()
        c:Disconnect()
        probeContext("I2c. RunService.RenderStepped 回调线程")
        finished = true
    end)
    waitFlag(function() return finished end, "RenderStepped")
end
do
    local base = readMainIdentity()
    log("【K. 手动 setthreadidentity 模拟身份被外部修改（2 / 0 再改回）】")
    writeIdentity(2)
    log("  [写2后 回读=" .. tostring(readMainIdentity()) .. "] " .. probeLine(true))
    writeIdentity(0)
    log("  [写0后 回读=" .. tostring(readMainIdentity()) .. "] " .. probeLine(false))
    writeIdentity(base)
    log("  [改回(" .. tostring(base) .. ")后 回读=" .. tostring(readMainIdentity()) .. "] " .. probeLine(true))
end

section("5. 常驻协程工厂（创建在入口线程，之后从不同线程 resume）")
local function testFactory(modelName, resumeFrom)
    local worker = coroutine.create(function(firstJob: any)
        local job: any = firstJob
        while job do
            job.Result = table.pack(pcall(function()
                local before = readMainIdentity()
                local raw = testCreateIn(HUI, "HUI")
                local base = readMainIdentity()
                writeIdentity(ENTRY_ID)
                local afterEntry = testCreateIn(HUI, "HUI")
                writeIdentity(base)
                writeIdentity(7)
                local after7 = testCreateIn(HUI, "HUI")
                writeIdentity(base)
                return {Before = before, Raw = raw, Entry = afterEntry, I7 = after7}
            end))
            job.Done = true
            job = coroutine.yield()
        end
    end)
    local job: any = {}
    local finished = false
    local function dispatch()
        local ok, err = coroutine.resume(worker, job)
        if not ok then log("  协程 resume 出错: " .. errShort(err)); job.Done = true end
        finished = true
    end
    resumeFrom(dispatch)
    local deadline = os.clock() + 3
    while not finished and os.clock() < deadline do task.wait(0.01) end
    if finished and job.Result then
        if job.Result[1] then
            local r = job.Result[2]
            log("  [" .. modelName .. "] 初始身份=" .. tostring(r.Before)
                .. " | 原样写HUI=" .. r.Raw
                .. " | 写入口身份(" .. tostring(ENTRY_ID) .. ")后=" .. r.Entry
                .. " | 写7后=" .. r.I7)
        else
            log("  [" .. modelName .. "] 执行报错: " .. errShort(job.Result[2]))
        end
    else
        log("  [" .. modelName .. "] 超时未完成")
    end
end
testFactory("由入口线程 coroutine.resume", function(d) d() end)
testFactory("由 task.spawn 线程 coroutine.resume", function(d) task.spawn(d) end)
do
    local RunService = game:GetService("RunService")
    testFactory("由 Heartbeat 原生回调直接 coroutine.resume（引擎线程 resume）", function(d)
        local c
        c = RunService.Heartbeat:Connect(function()
            c:Disconnect()
            d()
        end)
    end)
    testFactory("由 Heartbeat 回调再 task.spawn 的线程 resume", function(d)
        local c
        c = RunService.Heartbeat:Connect(function()
            c:Disconnect()
            task.spawn(d)
        end)
    end)
end

-- 5b. 入口线程在经历多次 task.wait 后的表现（模拟脚本主循环长跑后的状态）
section("5b. 入口线程经历多次 task.wait 后")
for _ = 1, 5 do task.wait(0.02) end
probeContext("J. 入口线程经过 5 次 task.wait 后")

-- 6b. require 游戏模块前后线程能力 & 读取正在运行的 832 脚本状态 ----------------
section("6b. require 模块与 832 运行时状态")
do
    local rs = game:GetService("ReplicatedStorage")
    local shared = rs:FindFirstChild("Shared")
    local comp = shared and shared:FindFirstChild("Components")
    local target = comp and comp:FindFirstChild("Gameplay")
    target = target and target:FindFirstChild("Weapons")
    target = target and target:FindFirstChild("Ballistics")
    if target and target:IsA("ModuleScript") then
        local info = {}
        local co2 = coroutine.create(function()
            info.idBefore = readMainIdentity()
            info.writeBefore = testCreateIn(HUI, "HUI")
            info.ok = pcall(require, target)
            info.idAfter = readMainIdentity()
            info.writeAfter = testCreateIn(HUI, "HUI")
            writeIdentity(ENTRY_ID)
            info.writeReset = testCreateIn(HUI, "HUI")
        end)
        coroutine.resume(co2)
        info.selfAfter = testCreateIn(HUI, "HUI")
        info.entryIdNow = readMainIdentity()
        log(string.format("require(Ballistics) 实测: 子协程 require前 身份=%s 写HUI=%s | require后(ok=%s) 身份=%s 写HUI=%s 重写入口后写HUI=%s | 外部入口线程 身份=%s 写HUI=%s",
            tostring(info.idBefore), tostring(info.writeBefore), tostring(info.ok), tostring(info.idAfter), tostring(info.writeAfter),
            tostring(info.writeReset), tostring(info.entryIdNow), tostring(info.selfAfter)))
    else
        log("未找到 Gameplay/Weapons/Ballistics 模块，跳过 require 测试")
    end
end
do
    local env = getgenv and getgenv() or _G
    local r832 = type(env) == "table" and env.__Place83200528182906Obs
    if type(r832) == "table" then
        log("检测到已加载的 832 运行时: running=" .. tostring(r832.running) .. " version=" .. tostring(r832.version) .. " esp=" .. tostring(r832.settings and r832.settings.esp) .. " loopRunning=" .. tostring(r832.loopRunning))
        if type(r832.uiContext) == "table" and type(r832.uiContext.snapshot) == "function" then
            local ok, snap = pcall(r832.uiContext.snapshot, r832.uiContext)
            if ok and type(snap) == "table" then
                log("  uiContext: entry=" .. tostring(snap.entry) .. " mode=" .. tostring(snap.mode)
                    .. " enters=" .. tostring(snap.enters) .. " enterFailures=" .. tostring(snap.enterFailures)
                    .. " accessFailures=" .. tostring(snap.accessFailures) .. " lastError=" .. tostring(snap.lastError))
            end
        end
        if type(r832.issues) == "table" then
            for k, v in pairs(r832.issues) do
                log("  issues[" .. tostring(k) .. "] = " .. errShort(v))
            end
        end
        log("  worldGui.Parent=" .. tostring(r832.worldGui and r832.worldGui.Parent) .. " actorSlots=" .. tostring(type(r832.actorSlots) == "table" and #r832.actorSlots or 0) .. " espDrawn=" .. tostring(r832.espDrawn))
    else
        log("未检测到正在运行的 832 脚本。若要诊断 ESP 自动关闭：先运行 832 并开启 ESP 复现关闭，再运行本脚本（第 6b 节会读出脚本内部记录）。")
    end
end

-- 6. 清理与汇总 ------------------------------------------------------------
section("6. 清理与汇总")
if type(setthreadidentity) == "function" and type(ENTRY_ID) == "number" then
    writeIdentity(ENTRY_ID)
end
for i = #CREATED, 1, -1 do
    local obj = CREATED[i]
    if obj and obj.Parent ~= nil then pcall(function() obj:Destroy() end) end
end
local remaining = 0
if HUI then
    local ok, children = pcall(function() return HUI:GetChildren() end)
    if ok then
        for _, child in ipairs(children) do
            if child.Name == "PotTestSG" then remaining += 1; pcall(function() child:Destroy() end) end
        end
    end
end
log("残留测试 ScreenGui 数量: " .. remaining)

local reportText = table.concat(REPORT_LINES, "\n")
if type(writefile) == "function" then
    local ok, err = pcall(writefile, "potassium测试-结果.txt", reportText)
    log("writefile potassium测试-结果.txt: " .. tostring(ok and "成功" or ("失败: " .. errShort(err))))
end
if type(setclipboard) == "function" then
    local ok = pcall(setclipboard, reportText)
    log("setclipboard 复制完整报告: " .. tostring(ok and "成功（可直接粘贴发给我）" or "失败"))
end
log("测试完成。请把上面完整输出发我，或把 potassium测试-结果.txt 内容发来。")
return reportText
