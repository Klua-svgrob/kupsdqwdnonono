--[[
    Roblox Game MCP Bridge Loader
    从本机已启动的 RobloxGameMCP.exe 获取内嵌的最新版 game_bridge.luau 并执行。
    默认端口 8765；如果 exe 用了自定义端口，请修改下面的 BRIDGE_URL，或使用 exe 的「保存桥接脚本」。
]]
local BRIDGE_URL = "http://127.0.0.1:8765/bridge.luau"

local body = nil
local lastErr = nil

local function tryRequest(fn)
    local ok, res = pcall(fn, {
        Url = BRIDGE_URL,
        Method = "GET",
        Headers = { ["Cache-Control"] = "no-store" },
    })
    if ok and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
        local sc = tonumber(res.StatusCode) or 200
        if sc >= 200 and sc < 300 then
            return res.Body
        end
        lastErr = "HTTP " .. tostring(sc)
    elseif not ok then
        lastErr = tostring(res)
    end
    return nil
end

local req = rawget(_G, "request")
if type(req) == "function" then body = tryRequest(req) end
if not body then
    local httpReq = rawget(_G, "http_request")
    if type(httpReq) == "function" then body = tryRequest(httpReq) end
end
if not body then
    local httpTbl = rawget(_G, "http")
    if type(httpTbl) == "table" and type(httpTbl.request) == "function" then body = tryRequest(httpTbl.request) end
end
if not body then
    local synTbl = rawget(_G, "syn")
    if type(synTbl) == "table" and type(synTbl.request) == "function" then body = tryRequest(synTbl.request) end
end
if not body then
    local ok, res = pcall(function() return game:HttpGet(BRIDGE_URL) end)
    if ok and type(res) == "string" and res ~= "" then body = res else lastErr = lastErr or tostring(res) end
end
if not body or #body < 200 or string.find(body, "<html", 1, true) then
    error("[Roblox Game MCP] 无法从本地 exe 获取桥接脚本，请先打开 RobloxGameMCP.exe（默认 127.0.0.1:8765）。" .. (lastErr and (" 详情: " .. tostring(lastErr)) or ""))
end
local fn, compileErr = loadstring(body)
if not fn then
    error("[Roblox Game MCP] 桥接脚本编译失败: " .. tostring(compileErr))
end
return fn()
