local AsterUI = {
Version = "4.1.1",
Windows = {},
ContainerKind = "unknown",
Theme = {
Bg = Color3.fromRGB(11, 13, 20),
VoidBg = Color3.fromRGB(11, 13, 20),
Obsidian = Color3.fromRGB(18, 22, 32),
Panel = Color3.fromRGB(18, 22, 32),
PanelAlt = Color3.fromRGB(26, 31, 45),
Slate = Color3.fromRGB(26, 31, 45),
ActiveTabBg = Color3.fromRGB(52, 41, 22),
BadgeBg = Color3.fromRGB(43, 35, 21),
TrackOn = Color3.fromRGB(255, 193, 69),
TrackOff = Color3.fromRGB(34, 40, 56),
Stroke = Color3.fromRGB(72, 60, 38),
RingLine = Color3.fromRGB(40, 47, 66),
Divider = Color3.fromRGB(40, 47, 66),
Accent = Color3.fromRGB(255, 193, 69),
AccentSoft = Color3.fromRGB(255, 158, 58),
Solar = Color3.fromRGB(255, 122, 47),
Corona = Color3.fromRGB(255, 193, 69),
Ion = Color3.fromRGB(89, 242, 232),
Cyan = Color3.fromRGB(89, 242, 232),
Text = Color3.fromRGB(243, 240, 232),
Muted = Color3.fromRGB(126, 136, 158),
Dust = Color3.fromRGB(126, 136, 158),
TextDark = Color3.fromRGB(22, 18, 10),
KnobOff = Color3.fromRGB(138, 148, 170),
Danger = Color3.fromRGB(255, 93, 115),
Scroll = Color3.fromRGB(255, 166, 64),
},
}
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = nil
local RunService = nil
pcall(function() TweenService = game:GetService("TweenService") end)
pcall(function() RunService = game:GetService("RunService") end)
local function safeCall(fn, ...)
if type(fn) ~= "function" then
return true, nil
end
local ok, result = pcall(fn, ...)
if not ok then return false, result end
return true, result
end
local function clamp(value, minimum, maximum)
if value < minimum then return minimum end
if value > maximum then return maximum end
return value
end
local function trim(text)
return (tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end
local function keyName(keyCode)
if not keyCode then return "None" end
local name = string.match(tostring(keyCode), "%.([%w_]+)$")
return name or tostring(keyCode)
end
local function make(className, properties, parent)
local object = Instance.new(className)
for key, value in pairs(properties or {}) do
pcall(function()
object[key] = value
end)
end
if parent then
object.Parent = parent
end
return object
end
local function getSignal(object, name)
if object == nil then return nil end
local ok, sig = pcall(function() return object[name] end)
if ok and sig ~= nil then return sig end
return nil
end
local function getChangedSignal(object, propertyName)
if object == nil then return nil end
local ok, sig = pcall(function() return object:GetPropertyChangedSignal(propertyName) end)
if ok and sig ~= nil then return sig end
return nil
end
local function corner(parent, radius)
local r = type(radius) == "number" and radius or 10
local udim = r >= 1 and r < 10 and UDim.new(r, 0) or UDim.new(0, r)
if r == 999 or r == 1 then udim = UDim.new(1, 0) end
return make("UICorner", { CornerRadius = udim }, parent)
end
local function stroke(parent, color, thickness, transparency)
return make("UIStroke", {
Color = color or Color3.fromRGB(72, 60, 38),
Thickness = thickness or 1,
Transparency = transparency == nil and 0 or transparency,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, parent)
end
local function gradient(parent, colorA, colorB, rotation)
local g = make("UIGradient", {
Rotation = rotation or 0,
}, parent)
pcall(function()
if type(ColorSequence) ~= "nil" and type(ColorSequenceKeypoint) ~= "nil" then
g.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0, colorA),
ColorSequenceKeypoint.new(1, colorB or colorA),
})
end
end)
return g
end
local function fadeGradient(parent, color, rotation, fromAlpha, toAlpha)
local g = gradient(parent, color, color, rotation)
pcall(function()
if type(NumberSequence) ~= "nil" and type(NumberSequenceKeypoint) ~= "nil" then
g.Transparency = NumberSequence.new({
NumberSequenceKeypoint.new(0, fromAlpha or 0),
NumberSequenceKeypoint.new(1, toAlpha or 1),
})
end
end)
return g
end
local function listLayout(parent, paddingValue, horizontalAlignment)
return make("UIListLayout", {
Padding = UDim.new(0, paddingValue or 0),
FillDirection = Enum.FillDirection.Vertical,
SortOrder = Enum.SortOrder.LayoutOrder,
HorizontalAlignment = horizontalAlignment or Enum.HorizontalAlignment.Left,
VerticalAlignment = Enum.VerticalAlignment.Top,
}, parent)
end
local function padding(parent, left, right, top, bottom)
return make("UIPadding", {
PaddingLeft = UDim.new(0, left or 0),
PaddingRight = UDim.new(0, right or 0),
PaddingTop = UDim.new(0, top or 0),
PaddingBottom = UDim.new(0, bottom or 0),
}, parent)
end
local function bar(parent, w, h, x, y, color, rotation)
local f = make("Frame", {
Size = UDim2.fromOffset(w, h),
Position = UDim2.fromOffset(x, y),
BackgroundColor3 = color,
BorderSizePixel = 0,
Rotation = rotation or 0,
AnchorPoint = Vector2.new(0.5, 0.5),
}, parent)
corner(f, 2)
return f
end
local function drawIcon(parent, kind, color)
local holder = make("Frame", {
Name = "Icon",
Size = UDim2.fromOffset(24, 24),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, parent)
local recolors = {}
local function coloredFrame(size, pos, bg, radius, rot, strokeWidth)
local f = make("Frame", {
Size = size,
Position = pos,
BackgroundColor3 = bg or color,
BackgroundTransparency = bg == false and 1 or 0,
BorderSizePixel = 0,
Rotation = rot or 0,
AnchorPoint = Vector2.new(0.5, 0.5),
}, holder)
if radius then corner(f, radius) end
if strokeWidth then
local s = stroke(f, color, strokeWidth, 0)
table.insert(recolors, function(c) s.Color = c end)
end
if bg ~= false then
table.insert(recolors, function(c) f.BackgroundColor3 = c end)
end
return f
end
kind = kind or "gem"
if kind == "eye" then
coloredFrame(UDim2.fromOffset(20, 13), UDim2.fromOffset(12, 12), false, 999, 0, 1.8)
coloredFrame(UDim2.fromOffset(7, 7), UDim2.fromOffset(12, 12), color, 999)
elseif kind == "crosshair" then
coloredFrame(UDim2.fromOffset(15, 15), UDim2.fromOffset(12, 12), false, 999, 0, 1.8)
coloredFrame(UDim2.fromOffset(2, 5), UDim2.fromOffset(12, 3), color, 1)
coloredFrame(UDim2.fromOffset(2, 5), UDim2.fromOffset(12, 21), color, 1)
coloredFrame(UDim2.fromOffset(5, 2), UDim2.fromOffset(3, 12), color, 1)
coloredFrame(UDim2.fromOffset(5, 2), UDim2.fromOffset(21, 12), color, 1)
elseif kind == "sliders" then
coloredFrame(UDim2.fromOffset(18, 2), UDim2.fromOffset(12, 6), color, 1)
coloredFrame(UDim2.fromOffset(18, 2), UDim2.fromOffset(12, 12), color, 1)
coloredFrame(UDim2.fromOffset(18, 2), UDim2.fromOffset(12, 18), color, 1)
coloredFrame(UDim2.fromOffset(5, 5), UDim2.fromOffset(8, 6), color, 1)
coloredFrame(UDim2.fromOffset(5, 5), UDim2.fromOffset(16, 12), color, 1)
coloredFrame(UDim2.fromOffset(5, 5), UDim2.fromOffset(10, 18), color, 1)
elseif kind == "compass" then
coloredFrame(UDim2.fromOffset(19, 19), UDim2.fromOffset(12, 12), false, 999, 0, 1.8)
coloredFrame(UDim2.fromOffset(3, 12), UDim2.fromOffset(12, 12), color, 2, 38)
elseif kind == "user" then
coloredFrame(UDim2.fromOffset(9, 9), UDim2.fromOffset(12, 7), color, 999)
coloredFrame(UDim2.fromOffset(16, 9), UDim2.fromOffset(12, 17), color, 5)
elseif kind == "shield" then
coloredFrame(UDim2.fromOffset(16, 18), UDim2.fromOffset(12, 12), false, 5, 0, 1.8)
coloredFrame(UDim2.fromOffset(3, 7), UDim2.fromOffset(10, 13), color, 1, -35)
else
coloredFrame(UDim2.fromOffset(12, 12), UDim2.fromOffset(12, 12), color, 3, 45)
coloredFrame(UDim2.fromOffset(5, 5), UDim2.fromOffset(12, 12), false, 2, 45, 1.4)
end
return holder, function(c)
for _, fn in ipairs(recolors) do fn(c) end
end
end
local function drawEclipseMark(parent, theme, size)
local s = size or 34
local holder = make("Frame", {
Name = "EclipseMark",
Size = UDim2.fromOffset(s, s),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, parent)
local halo = make("Frame", {
Name = "CoronaRing",
Size = UDim2.fromScale(0.86, 0.86),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundColor3 = theme.Corona,
BorderSizePixel = 0,
}, holder)
corner(halo, 999)
local hg = gradient(halo, theme.Corona, theme.Solar, 35)
local haloCore = make("Frame", {
Size = UDim2.fromScale(0.86, 0.86),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
}, halo)
corner(haloCore, 999)
local disc = make("Frame", {
Name = "EclipseCore",
Size = UDim2.fromScale(0.74, 0.74),
Position = UDim2.fromOffset(s * 0.44, s * 0.44),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
}, holder)
corner(disc, 999)
stroke(disc, theme.Corona, 1.2, 0.35)
local sat = make("Frame", {
Name = "OrbitSat",
Size = UDim2.fromOffset(5, 5),
Position = UDim2.fromScale(0.92, 0.18),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundColor3 = theme.Ion,
BorderSizePixel = 0,
}, holder)
corner(sat, 999)
return holder, hg
end
local function chooseContainer()
local candidates = {}
if type(gethui) == "function" then
local ok, container = pcall(gethui)
if ok and container then
table.insert(candidates, { Instance = container, Kind = "gethui" })
end
end
local okCore, coreGui = pcall(function()
return game:GetService("CoreGui")
end)
if okCore and coreGui then
table.insert(candidates, { Instance = coreGui, Kind = "CoreGui" })
end
local player = Players.LocalPlayer
local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
if playerGui then
table.insert(candidates, { Instance = playerGui, Kind = "PlayerGui" })
end
for _, candidate in ipairs(candidates) do
local probe = Instance.new("Folder")
probe.Name = "AsterContainerProbe"
local writable = pcall(function()
probe.Parent = candidate.Instance
end)
pcall(function() probe:Destroy() end)
if writable then
AsterUI.ContainerKind = candidate.Kind
return candidate.Instance, candidate.Kind
end
end
AsterUI.ContainerKind = "PlayerGui"
return playerGui, "PlayerGui"
end
local function normalizeSide(value, fallback)
local side = type(value) == "string" and string.lower(value) or ""
if side == "left" or side == "l" or value == "左" or value == "左列" then
return "Left"
elseif side == "right" or side == "r" or value == "右" or value == "右列" then
return "Right"
end
return fallback or "Left"
end
local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local KIND_LABELS = {
Toggle = "开关", Slider = "滑块", Button = "按钮", Dropdown = "下拉",
Keybind = "按键", TextBox = "输入", Label = "文本",
}
local function sectionHost(window, tab, category)
local host = { _Category = category, _Tab = tab, _Window = window }
function host:Button(text, callback, options)
return window:_BuildButton(category, text, callback, options)
end
function host:Toggle(text, defaultValue, callback, options)
return window:_BuildToggle(category, text, defaultValue, callback, options)
end
function host:Slider(text, minimum, maximum, defaultValue, callback, options)
return window:_BuildSlider(category, text, minimum, maximum, defaultValue, callback, options)
end
function host:Dropdown(text, items, defaultValue, callback, options)
return window:_BuildDropdown(category, text, items, defaultValue, callback, options)
end
function host:Keybind(text, defaultKeyCode, callback, options)
return window:_BuildKeybind(category, text, defaultKeyCode, callback, options)
end
function host:TextBox(text, defaultText, callback, options)
return window:_BuildTextBox(category, text, defaultText, callback, options)
end
host.Input = host.TextBox
function host:Label(text, options)
return window:_BuildLabel(category, text, options)
end
function host:Divider()
local d = make("Frame", {
Size = UDim2.new(1, -20, 0, 1),
BackgroundColor3 = window.Theme.Accent,
BackgroundTransparency = 0.5,
BorderSizePixel = 0,
}, category.Content)
fadeGradient(d, window.Theme.Accent, 0, 0.3, 1)
return d
end
function host:Category(title, sideOrOptions)
return tab:Category(title, sideOrOptions)
end
host.Section = host.Category
return host
end
function Window:Connect(signal, callback)
if signal == nil or type(signal.Connect) ~= "function" then
return nil
end
local ok, connection = pcall(function()
return signal:Connect(callback)
end)
if not ok or not connection then return nil end
table.insert(self.Connections, connection)
return connection
end
function Window:OnCleanup(fn)
if type(fn) == "function" then
table.insert(self.Cleanups, fn)
end
return self
end
function Window:_Tween(object, duration, properties, style, direction)
if not object or self.Destroyed then return nil end
if TweenService and type(TweenService.Create) == "function" and type(TweenInfo) ~= "nil" then
local ok, tw = pcall(function()
local info = TweenInfo.new(duration or 0.18, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out)
return TweenService:Create(object, info, properties)
end)
if ok and tw then
table.insert(self.Tweens, tw)
if #self.Tweens > 80 then
local old = table.remove(self.Tweens, 1)
pcall(function() old:Cancel() end)
end
pcall(function() tw:Play() end)
return tw
end
end
for k, v in pairs(properties or {}) do
pcall(function() object[k] = v end)
end
return nil
end
function Window:_NotifyState(key, value, silent)
self.State[key] = value
for _, update in ipairs(self.Bindings[key] or {}) do
safeCall(update, value)
end
if not silent then
for _, callback in ipairs(self.Listeners[key] or {}) do
safeCall(callback, value)
end
end
end
function Window:Set(key, value, options)
options = options or {}
local transformer = self.Transformers[key]
if transformer then
value = transformer(value)
end
self:_NotifyState(key, value, options.Silent == true or options.silent == true)
return self
end
function Window:Get(key, defaultValue)
local value = self.State[key]
if value ~= nil then return value end
return defaultValue
end
function Window:Bind(key, update)
self.Bindings[key] = self.Bindings[key] or {}
table.insert(self.Bindings[key], update)
return self
end
function Window:On(key, callback)
if type(callback) == "function" then
self.Listeners[key] = self.Listeners[key] or {}
table.insert(self.Listeners[key], callback)
end
return self
end
function Window:Export()
return table.clone(self.State)
end
function Window:Import(data, silent)
for key, value in pairs(data or {}) do
self:Set(key, value, { Silent = silent == true })
end
return self
end
function Window:_RegisterControl(category, label, kind, row)
local entry = {
Label = tostring(label or ""),
Tab = category.TabName,
Category = category.Title,
Side = category.Side,
Kind = kind,
Row = row,
Column = category.Column,
}
table.insert(self.SearchIndex, entry)
return entry
end
function Window:_NewControlKey(options, prefix)
self.ControlSerial = self.ControlSerial + 1
local key = options and options.Key
if key == nil then
key = (prefix or "Control") .. "_" .. tostring(self.ControlSerial)
end
return key
end
function Window:_Row(category, height, labelText, reserveRight)
local theme = self.Theme
local row = make("Frame", {
Name = "Row_" .. tostring(labelText),
Size = UDim2.new(1, 0, 0, height or 52),
BackgroundColor3 = theme.PanelAlt,
BackgroundTransparency = 0.62,
BorderSizePixel = 0,
}, category.Content)
corner(row, 10)
local accentBar = make("Frame", {
Name = "AccentBar",
Size = UDim2.fromOffset(3, 22),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = theme.Accent,
BorderSizePixel = 0,
Visible = false,
}, row)
corner(accentBar, 2)
local label = make("TextLabel", {
Name = "Label",
Size = UDim2.new(1, -(reserveRight or 110), 0, 26),
Position = UDim2.new(0, 13, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 1,
Text = labelText or "",
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
Font = Enum.Font.GothamBold,
TextSize = 13,
TextColor3 = theme.Text,
}, row)
make("Frame", {
Name = "Hairline",
Size = UDim2.new(1, -20, 0, 1),
Position = UDim2.new(0, 10, 1, -1),
AnchorPoint = Vector2.new(0, 1),
BackgroundColor3 = theme.Divider,
BackgroundTransparency = 0.4,
BorderSizePixel = 0,
}, row)
local rowState = { Pinned = false }
self._RowStates[row] = rowState
self:Connect(getSignal(row, "MouseEnter"), function()
self:_Tween(row, 0.12, { BackgroundTransparency = 0.15 })
accentBar.Visible = true
end)
self:Connect(getSignal(row, "MouseLeave"), function()
self:_Tween(row, 0.15, { BackgroundTransparency = rowState.Pinned and 0.42 or 0.62 })
accentBar.Visible = rowState.Pinned
end)
return row, label, accentBar
end
function Window:_BuildButton(category, text, callback, options)
options = options or {}
local theme = self.Theme
local key = self:_NewControlKey(options, "Button")
local row = make("Frame", {
Name = "Row_" .. tostring(text),
Size = UDim2.new(1, 0, 0, 44),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, category.Content)
local button = make("TextButton", {
Name = "Button",
Size = UDim2.new(1, 0, 0, 36),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = theme.PanelAlt,
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = tostring(text or "Button"),
Font = Enum.Font.GothamBold,
TextSize = 13,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = theme.Text,
ZIndex = 2,
}, row)
corner(button, 10)
local bStroke = stroke(button, theme.RingLine, 1, 0.2)
padding(button, 14, 30, 0, 0)
local arrow = make("Frame", {
Name = "Arrow",
Size = UDim2.fromOffset(16, 16),
Position = UDim2.new(1, -16, 0.5, 0),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
ZIndex = 3,
}, button)
local bar1 = bar(arrow, 7, 2, 6, 8, theme.Accent, 45)
local bar2 = bar(arrow, 7, 2, 10.5, 12.5, theme.Accent, -45)
bar1.ZIndex = 3
bar2.ZIndex = 3
self:Connect(getSignal(button, "MouseEnter"), function()
self:_Tween(button, 0.12, { BackgroundTransparency = 0 })
bStroke.Color = theme.AccentSoft
bStroke.Transparency = 0.2
end)
self:Connect(getSignal(button, "MouseLeave"), function()
self:_Tween(button, 0.15, { BackgroundTransparency = 0.25 })
bStroke.Color = theme.RingLine
bStroke.Transparency = 0.2
end)
self:Connect(getSignal(button, "MouseButton1Click"), function()
bStroke.Color = theme.Accent
task.delay(0.2, function()
if not self.Destroyed and button.Parent then
bStroke.Color = theme.RingLine
end
end)
safeCall(callback)
end)
local control = {
Key = key,
Kind = "Button",
Frame = row,
Button = button,
SetText = function(_, value) button.Text = tostring(value) end,
Set = function(_, value) button.Text = tostring(value) end,
Get = function() return button.Text end,
}
self.Controls[key] = control
self:_RegisterControl(category, text, "Button", row)
return control
end
function Window:_BuildToggle(category, text, defaultValue, callback, options)
options = options or {}
local theme = self.Theme
local key = self:_NewControlKey(options, "Toggle")
local value = defaultValue == true
local row, _, accentBar = self:_Row(category, options.Height or 52, text, 86)
local rowState = self._RowStates[row]
local track = make("TextButton", {
Name = "ToggleTrack",
Size = UDim2.fromOffset(52, 26),
Position = UDim2.new(1, -10, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundColor3 = theme.TrackOff,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "",
}, row)
corner(track, 999)
local trackStroke = stroke(track, theme.RingLine, 1.2, 0)
local glowFill = make("Frame", {
Name = "CoronaFill",
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = theme.Corona,
BackgroundTransparency = value and 0 or 1,
BorderSizePixel = 0,
}, track)
corner(glowFill, 999)
gradient(glowFill, theme.Corona, theme.Solar, 25)
local knob = make("Frame", {
Name = "Knob",
Size = UDim2.fromOffset(20, 20),
Position = value and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 13, 0.5, 0),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundColor3 = value and theme.Text or theme.KnobOff,
BorderSizePixel = 0,
}, track)
corner(knob, 999)
local checkGroup = make("Frame", {
Name = "CheckMark",
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
Visible = value,
}, knob)
bar(checkGroup, 5.5, 2, 7.6, 10.8, theme.TextDark, 45)
bar(checkGroup, 9, 2, 11.4, 9.2, theme.TextDark, -48)
local function update(nextValue)
value = nextValue == true
local knobTarget = value and UDim2.new(1, -13, 0.5, 0) or UDim2.new(0, 13, 0.5, 0)
self:_Tween(knob, 0.16, { Position = knobTarget })
self:_Tween(glowFill, 0.16, { BackgroundTransparency = value and 0 or 1 })
trackStroke.Color = value and theme.Corona or theme.RingLine
knob.BackgroundColor3 = value and Color3.fromRGB(255, 252, 244) or theme.KnobOff
checkGroup.Visible = value
accentBar.Visible = value
if rowState then
rowState.Pinned = value
row.BackgroundTransparency = value and 0.42 or 0.62
end
end
self:Bind(key, update)
if type(callback) == "function" then
self:On(key, callback)
end
local initial = self.State[key]
if initial == nil then initial = value end
self.Configs.Default[key] = value
self:Set(key, initial, { Silent = true })
self:Connect(getSignal(track, "MouseButton1Click"), function()
self:Set(key, not value)
end)
local control = {
Key = key,
Kind = "Toggle",
Frame = row,
Track = track,
Knob = knob,
CheckMark = checkGroup,
Get = function() return value end,
Set = function(_, newValue) self:Set(key, newValue) end,
}
self.Controls[key] = control
self:_RegisterControl(category, text, "Toggle", row)
return control
end
function Window:_BuildSlider(category, text, minimum, maximum, defaultValue, callback, options)
options = options or {}
local theme = self.Theme
local key = self:_NewControlKey(options, "Slider")
minimum = tonumber(minimum) or 0
maximum = tonumber(maximum) or 100
local step = tonumber(options.Step)
local value = clamp(tonumber(defaultValue) or minimum, minimum, maximum)
local row, label = self:_Row(category, 64, text, 88)
label.Size = UDim2.new(1, -96, 0, 24)
label.Position = UDim2.new(0, 13, 0, 7)
label.AnchorPoint = Vector2.new(0, 0)
local valuePill = make("Frame", {
Name = "ValuePill",
Size = UDim2.fromOffset(56, 23),
Position = UDim2.new(1, -10, 0, 8),
AnchorPoint = Vector2.new(1, 0),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
}, row)
corner(valuePill, 7)
stroke(valuePill, theme.RingLine, 1, 0.3)
local valueLabel = make("TextLabel", {
Name = "ValueLabel",
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = theme.Ion,
Text = tostring(value),
}, valuePill)
local track = make("Frame", {
Name = "Track",
Size = UDim2.new(1, -26, 0, 4),
Position = UDim2.new(0, 13, 0, 45),
BackgroundColor3 = theme.TrackOff,
BorderSizePixel = 0,
}, row)
corner(track, 999)
local fill = make("Frame", {
Name = "Fill",
Size = UDim2.fromScale(0, 1),
BackgroundColor3 = theme.Corona,
BorderSizePixel = 0,
}, track)
corner(fill, 999)
gradient(fill, theme.Corona, theme.Solar, 0)
local knob = make("Frame", {
Name = "DiamondThumb",
Size = UDim2.fromOffset(13, 13),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0.5, 0.5),
Rotation = 45,
BackgroundColor3 = Color3.fromRGB(255, 252, 244),
BorderSizePixel = 0,
}, track)
corner(knob, 3)
stroke(knob, theme.Corona, 1.5, 0)
local hit = make("TextButton", {
Name = "SliderHit",
Size = UDim2.new(1, 0, 0, 26),
Position = UDim2.new(0, 0, 0, 32),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "",
}, row)
local decimals = tonumber(options.Decimals)
if decimals ~= nil then
decimals = clamp(math.floor(decimals), 0, 4)
end
local function formatValue(number)
local places = decimals
if places == nil then
places = (step and step >= 1) and 0 or 1
end
if places <= 0 then
return tostring(math.floor(number + 0.5))
end
return string.format("%." .. tostring(places) .. "f", number)
end
local function update(newValue)
value = newValue
local ratio = maximum == minimum and 0 or (value - minimum) / (maximum - minimum)
fill.Size = UDim2.fromScale(ratio, 1)
knob.Position = UDim2.new(ratio, 0, 0.5, 0)
valueLabel.Text = formatValue(value)
end
self.Transformers[key] = function(newValue)
local normalized = clamp(tonumber(newValue) or minimum, minimum, maximum)
if step and step > 0 then
normalized = math.floor(normalized / step + 0.5) * step
end
if decimals ~= nil then
normalized = tonumber(string.format("%." .. tostring(decimals) .. "f", normalized)) or normalized
end
return normalized
end
self:Bind(key, update)
if type(callback) == "function" then
self:On(key, callback)
end
local initial = self.State[key]
if initial == nil then initial = value end
self.Configs.Default[key] = value
self:Set(key, initial, { Silent = true })
local dragging = false
local function dragTo(x)
local width = math.max(1, track.AbsoluteSize.X)
local ratio = clamp((x - track.AbsolutePosition.X) / width, 0, 1)
self:Set(key, minimum + (maximum - minimum) * ratio)
end
self:Connect(getSignal(hit, "InputBegan"), function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 then
dragging = true
dragTo(input.Position.X)
end
end)
self:Connect(getSignal(UserInputService, "InputChanged"), function(input)
if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
dragTo(input.Position.X)
end
end)
self:Connect(getSignal(UserInputService, "InputEnded"), function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 then
dragging = false
end
end)
local control = {
Key = key,
Kind = "Slider",
Frame = row,
Track = track,
Fill = fill,
Knob = knob,
Hit = hit,
Get = function() return value end,
Set = function(_, newValue) self:Set(key, newValue) end,
}
self.Controls[key] = control
self:_RegisterControl(category, text, "Slider", row)
return control
end
function Window:_CloseDropdownPopup()
if self.DropdownPopup then
self.DropdownPopup.Visible = false
self.DropdownOwner = nil
end
end
function Window:_OpenDropdownPopup(owner, button, items, onPick)
local popup = self.DropdownPopup
for _, child in ipairs(popup:GetChildren()) do
if child:IsA("GuiObject") then
child:Destroy()
end
end
local origin = self.Main.AbsolutePosition
local positionX = button.AbsolutePosition.X - origin.X
local positionY = button.AbsolutePosition.Y - origin.Y + button.AbsoluteSize.Y + 6
local width = math.max(156, button.AbsoluteSize.X)
positionX = math.min(positionX, math.max(0, self.FullSize.X.Offset - width - 14))
popup.Position = UDim2.fromOffset(math.max(10, positionX), positionY)
local height = math.min(236, #items * 34 + 12)
popup.Size = UDim2.fromOffset(width, height)
popup.Visible = true
self.DropdownOwner = owner
local list = make("ScrollingFrame", {
Name = "DropdownOptions",
Size = UDim2.new(1, -12, 1, -12),
Position = UDim2.fromOffset(6, 6),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ScrollBarThickness = 2,
ScrollBarImageColor3 = self.Theme.Corona,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ZIndex = 31,
}, popup)
listLayout(list, 4)
for _, item in ipairs(items) do
local option = make("TextButton", {
Size = UDim2.new(1, -4, 0, 30),
BackgroundColor3 = self.Theme.PanelAlt,
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = item.Text,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = self.Theme.Text,
TextXAlignment = Enum.TextXAlignment.Left,
ZIndex = 32,
}, list)
corner(option, 7)
padding(option, 10, 8, 0, 0)
self:Connect(getSignal(option, "MouseButton1Click"), function()
self:_CloseDropdownPopup()
onPick(item)
end)
end
end
function Window:_BuildDropdown(category, text, items, defaultValue, callback, options)
options = options or {}
local theme = self.Theme
local key = self:_NewControlKey(options, "Dropdown")
local normalized = {}
for index, item in ipairs(items or {}) do
if type(item) == "table" then
normalized[index] = {
Text = tostring(item.Text or item.Name or item.Value),
Value = item.Value ~= nil and item.Value or item.Text,
}
else
normalized[index] = { Text = tostring(item), Value = item }
end
end
local selected = defaultValue
local selectedText = normalized[1] and normalized[1].Text or "未选择"
for _, item in ipairs(normalized) do
if item.Value == defaultValue or item.Text == defaultValue then
selected = item.Value
selectedText = item.Text
break
end
end
local row = self:_Row(category, 54, text, 168)
local button = make("TextButton", {
Name = "DropdownButton",
Size = UDim2.fromOffset(146, 32),
Position = UDim2.new(1, -10, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = selectedText,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
TextColor3 = theme.Text,
}, row)
corner(button, 9)
stroke(button, theme.RingLine, 1, 0.2)
padding(button, 11, 24, 0, 0)
local chev = make("Frame", { Size = UDim2.fromOffset(12, 12), Position = UDim2.new(1, -15, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1 }, button)
bar(chev, 6, 2, 4.5, 5.5, theme.Corona, 42)
bar(chev, 6, 2, 9.5, 5.5, theme.Corona, -42)
local placeholder = tostring(options.Placeholder or "未选择")
local function update(value)
local matched = false
for _, item in ipairs(normalized) do
if item.Value == value or item.Text == value then
selected = item.Value
selectedText = item.Text
matched = true
break
end
end
if not matched then
if value == nil or value == "" then
selected = nil
selectedText = placeholder
else
selected = value
selectedText = tostring(value)
end
end
button.Text = selectedText
end
self:Bind(key, update)
if type(callback) == "function" then
self:On(key, callback)
end
local initial = self.State[key]
if initial == nil then initial = selected end
self.Configs.Default[key] = selected
self:Set(key, initial, { Silent = true })
self:Connect(getSignal(button, "MouseButton1Click"), function()
if self.DropdownOwner == button and self.DropdownPopup.Visible then
self:_CloseDropdownPopup()
return
end
self:_OpenDropdownPopup(button, button, normalized, function(item)
self:Set(key, item.Value)
end)
end)
local control = {
Key = key,
Kind = "Dropdown",
Frame = row,
Button = button,
Get = function() return selected end,
Set = function(_, value) self:Set(key, value) end,
SetItems = function(_, newItems)
normalized = {}
for i, item in ipairs(newItems or {}) do
if type(item) == "table" then
normalized[i] = { Text = tostring(item.Text or item.Name or item.Value), Value = item.Value ~= nil and item.Value or item.Text }
else
normalized[i] = { Text = tostring(item), Value = item }
end
end
update(selected)
end,
}
self.Controls[key] = control
self:_RegisterControl(category, text, "Dropdown", row)
return control
end
function Window:_BuildKeybind(category, text, defaultKeyCode, callback, options)
options = options or {}
local theme = self.Theme
local key = self:_NewControlKey(options, "Keybind")
local current = defaultKeyCode
local listening = false
local listenConnection = nil
local row = self:_Row(category, 54, text, 134)
local button = make("TextButton", {
Name = "KeybindButton",
Size = UDim2.fromOffset(110, 32),
Position = UDim2.new(1, -10, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = keyName(current),
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = theme.Corona,
}, row)
corner(button, 8)
local kbStroke = stroke(button, theme.Stroke, 1, 0)
make("Frame", {
Name = "KeycapLip",
Size = UDim2.new(1, -12, 0, 2),
Position = UDim2.new(0.5, 0, 1, -4),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundColor3 = theme.RingLine,
BorderSizePixel = 0,
}, button)
local function update(value)
current = value
button.Text = keyName(value)
end
local function stopListen()
listening = false
if listenConnection then
listenConnection:Disconnect()
listenConnection = nil
end
if self.ActiveKeybindCapture == key then
self.ActiveKeybindCapture = nil
end
if self.ActiveKeybindStop == stopListen then
self.ActiveKeybindStop = nil
end
button.Text = keyName(current)
kbStroke.Color = theme.Stroke
kbStroke.Thickness = 1
end
self:Bind(key, update)
if type(callback) == "function" then
self:On(key, callback)
end
local initial = self.State[key]
if initial == nil then initial = current end
self.Configs.Default[key] = current
self:Set(key, initial, { Silent = true })
self:Connect(getSignal(button, "MouseButton1Click"), function()
if listening then
stopListen()
return
end
if self.ActiveKeybindStop and self.ActiveKeybindStop ~= stopListen then
pcall(self.ActiveKeybindStop)
end
listening = true
self.ActiveKeybindCapture = key
self.ActiveKeybindStop = stopListen
button.Text = "按任意键..."
kbStroke.Color = theme.Corona
kbStroke.Thickness = 1.5
listenConnection = self:Connect(getSignal(UserInputService, "InputBegan"), function(input)
if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
local focused = nil
pcall(function() focused = UserInputService:GetFocusedTextBox() end)
if focused then return end
if input.KeyCode == Enum.KeyCode.Escape then
stopListen()
return
end
self:Set(key, input.KeyCode)
stopListen()
end)
end)
local control = {
Key = key,
Kind = "Keybind",
Frame = row,
Button = button,
Get = function() return current end,
Set = function(_, value) self:Set(key, value) end,
StopListening = stopListen,
}
self.Controls[key] = control
self:_RegisterControl(category, text, "Keybind", row)
return control
end
function Window:_BuildTextBox(category, text, defaultText, callback, options)
options = options or {}
local theme = self.Theme
local key = self:_NewControlKey(options, "TextBox")
local row = self:_Row(category, 56, text, 200)
local box = make("TextBox", {
Name = "TextBox",
Size = UDim2.fromOffset(178, 33),
Position = UDim2.new(1, -10, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
ClearTextOnFocus = false,
Text = tostring(defaultText or ""),
PlaceholderText = options.Placeholder or "输入...",
Font = Enum.Font.Gotham,
TextSize = 12,
TextColor3 = theme.Text,
PlaceholderColor3 = theme.Muted,
}, row)
corner(box, 8)
local boxStroke = stroke(box, theme.RingLine, 1, 0.2)
padding(box, 10, 10, 0, 0)
local finished = options.Finished == true
local commitOnBlur = options.CommitOnBlur == true
local function update(value)
local textValue = tostring(value or "")
if box.Text ~= textValue then box.Text = textValue end
end
self:Bind(key, update)
if type(callback) == "function" then
self:On(key, callback)
end
local initial = self.State[key]
if initial == nil then initial = (defaultText or "") end
self.Configs.Default[key] = (defaultText or "")
self:Set(key, initial, { Silent = true })
self:Connect(getChangedSignal(box, "Text"), function()
if finished then return end
if box.Text ~= tostring(self.State[key] or "") then
self:Set(key, box.Text)
end
end)
self:Connect(getSignal(box, "FocusGained"), function()
boxStroke.Color = theme.Corona
boxStroke.Transparency = 0
end)
self:Connect(getSignal(box, "FocusLost"), function(enterPressed)
boxStroke.Color = theme.RingLine
boxStroke.Transparency = 0.2
if finished and (enterPressed == true or commitOnBlur) then
local typed = box.Text
if typed ~= tostring(self.State[key] or "") then
self:Set(key, typed)
end
end
end)
local control = {
Key = key,
Kind = "TextBox",
Frame = row,
Box = box,
TextBox = box,
Input = box,
Get = function() return box.Text end,
Set = function(_, value) self:Set(key, value) end,
}
self.Controls[key] = control
self:_RegisterControl(category, text, "TextBox", row)
return control
end
function Window:_BuildLabel(category, text, options)
options = options or {}
local baseHeight = options.Height or 32
local fontSize = options.TextSize or 12
local row = make("Frame", {
Name = "Row_Label",
Size = UDim2.new(1, 0, 0, baseHeight),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, category.Content)
local label = make("TextLabel", {
Name = "Label",
Size = UDim2.fromScale(1, 1),
Position = UDim2.fromOffset(10, 0),
BackgroundTransparency = 1,
Text = tostring(text or ""),
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextWrapped = true,
Font = options.Font or Enum.Font.Gotham,
TextSize = fontSize,
TextColor3 = options.Color or self.Theme.Muted,
}, row)
label.Size = UDim2.new(1, -10, 1, 0)
local function estimateHeight(textValue)
if not options.AutoHeight then
return baseHeight
end
local width = 360
local okContent, contentWidth = pcall(function() return category.Content.AbsoluteSize.X end)
if okContent and type(contentWidth) == "number" and contentWidth > 60 then
width = contentWidth
else
local okWindow, fullWidth = pcall(function() return self.FullSize.X.Offset end)
if okWindow and type(fullWidth) == "number" and fullWidth > 200 then
width = math.max(120, math.floor(fullWidth / 2) - 70)
end
end
width = math.max(80, width - 34)
local lines = 0
for line in (tostring(textValue or "") .. "\n"):gmatch("(.-)\n") do
local used = 0
local lineCount = 1
local okCodes = pcall(function()
for _, code in utf8.codes(line) do
local charWidth = code > 127 and (fontSize * 1.02) or (fontSize * 0.6)
if used + charWidth > width then
lineCount += 1
used = charWidth
else
used += charWidth
end
end
end)
if not okCodes then
used = #line * fontSize * 0.6
lineCount = math.max(1, math.ceil(used / width))
end
lines += lineCount
end
lines = math.max(1, lines)
return math.max(baseHeight, math.ceil(lines * (fontSize + 6) + 14))
end
local state = { Text = tostring(text or "") }
local function applyText(value)
local textValue = tostring(value or "")
state.Text = textValue
label.Text = textValue
if options.AutoHeight then
row.Size = UDim2.new(1, 0, 0, estimateHeight(textValue))
end
end
applyText(text)
local object = {
Frame = row,
Label = label,
Text = state.Text,
}
function object:SetText(value)
applyText(value)
self.Text = state.Text
end
function object:GetText()
return state.Text
end
return object
end
function Tab:_EnsureDirectCategory(options)
options = options or {}
if options.Category then
return self:Category(options.Category, { Side = options.Side })
end
local side = options.Side
if not side then
self.DirectCounter = self.DirectCounter + 1
side = self.DirectCounter % 2 == 1 and "Left" or "Right"
end
return self:Category("常规", side)
end
function Tab:Category(name, sideOrOptions)
local options = type(sideOrOptions) == "table" and sideOrOptions or {}
local requestedSide = type(sideOrOptions) == "string" and sideOrOptions or options.Side
local fallbackSide = self.ColumnCounts.Left <= self.ColumnCounts.Right and "Left" or "Right"
local side = normalizeSide(requestedSide, fallbackSide)
local title = tostring(name or "分类")
local mapKey = side .. ":" .. title
local existing = self.CategoryMap[mapKey]
if existing and options.Reuse ~= false then
return sectionHost(self.Window, self, existing)
end
local theme = self.Window.Theme
local column = side == "Left" and self.LeftColumn or self.RightColumn
local orderInColumn = self.ColumnCounts[side] + 1
local card = make("Frame", {
Name = "Category_" .. title,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
BorderSizePixel = 0,
LayoutOrder = #self.Categories + 1,
}, column)
listLayout(card, 2)
local header = make("TextButton", {
Name = "CategoryHeader",
Size = UDim2.new(1, 0, 0, 42),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "",
LayoutOrder = 0,
}, card)
make("TextLabel", {
Name = "CategoryIndex",
Size = UDim2.fromOffset(24, 22),
Position = UDim2.new(0, 8, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 1,
Text = string.format("%02d", orderInColumn),
Font = Enum.Font.Code,
TextSize = 12,
TextColor3 = theme.Muted,
}, header)
local diamond = make("Frame", {
Name = "NodeDiamond",
Size = UDim2.fromOffset(9, 9),
Position = UDim2.fromOffset(39, 21),
AnchorPoint = Vector2.new(0.5, 0.5),
Rotation = 45,
BackgroundColor3 = theme.Corona,
BorderSizePixel = 0,
}, header)
corner(diamond, 2)
local headerLabel = make("TextLabel", {
Name = "CategoryTitle",
Size = UDim2.new(1, -92, 1, 0),
Position = UDim2.fromOffset(54, 0),
BackgroundTransparency = 1,
Text = title,
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.GothamBold,
TextSize = 15,
TextColor3 = theme.Text,
}, header)
local collapseArrow = make("Frame", {
Name = "CollapseArrow",
Size = UDim2.fromOffset(20, 20),
Position = UDim2.new(1, -20, 0.5, 0),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, header)
bar(collapseArrow, 6, 1.8, 7, 10, theme.Muted, 42)
bar(collapseArrow, 6, 1.8, 12.5, 10, theme.Muted, -42)
local rule = make("Frame", {
Name = "GradientRule",
Size = UDim2.new(1, -10, 0, 1),
Position = UDim2.new(0, 8, 1, -2),
BackgroundColor3 = theme.Corona,
BorderSizePixel = 0,
}, header)
fadeGradient(rule, theme.Corona, 0, 0.35, 1)
local content = make("Frame", {
Name = "CategoryContent",
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
BorderSizePixel = 0,
LayoutOrder = 1,
}, card)
padding(content, 2, 2, 4, 10)
listLayout(content, 4)
local category = {
Title = title,
Side = side,
TabName = self.Name,
Column = column,
Card = card,
Header = header,
NodeDiamond = diamond,
Content = content,
HeaderLabel = headerLabel,
}
self.Window:Connect(getSignal(header, "MouseButton1Click"), function()
content.Visible = not content.Visible
collapseArrow.Rotation = content.Visible and 0 or -90
end)
self.CategoryMap[mapKey] = category
table.insert(self.Categories, category)
self.ColumnCounts[side] = self.ColumnCounts[side] + 1
return sectionHost(self.Window, self, category)
end
Tab.Section = Tab.Category
Tab.Group = Tab.Category
function Tab:Button(text, callback, options)
return self:_EnsureDirectCategory(options):Button(text, callback, options)
end
function Tab:Toggle(text, defaultValue, callback, options)
return self:_EnsureDirectCategory(options):Toggle(text, defaultValue, callback, options)
end
function Tab:Slider(text, minimum, maximum, defaultValue, callback, options)
return self:_EnsureDirectCategory(options):Slider(text, minimum, maximum, defaultValue, callback, options)
end
function Tab:Dropdown(text, items, defaultValue, callback, options)
return self:_EnsureDirectCategory(options):Dropdown(text, items, defaultValue, callback, options)
end
function Tab:Keybind(text, defaultKeyCode, callback, options)
return self:_EnsureDirectCategory(options):Keybind(text, defaultKeyCode, callback, options)
end
function Tab:TextBox(text, defaultText, callback, options)
return self:_EnsureDirectCategory(options):TextBox(text, defaultText, callback, options)
end
Tab.Input = Tab.TextBox
function Tab:Label(text, options)
return self:_EnsureDirectCategory(options):Label(text, options)
end
function Tab:SetPreview(title, builder, options)
options = options or {}
local window = self.Window
local theme = window.Theme
local side = normalizeSide(options.Side, "Right")
local column = side == "Left" and self.LeftColumn or self.RightColumn
if self._PreviewHost and self._PreviewHost.Parent then
self._PreviewHost:Destroy()
end
local previewHost = make("Frame", {
Name = "PreviewSection",
Size = UDim2.new(1, 0, 0, options.Height or math.max(420, math.floor(window.FullSize.Y.Offset - 156))),
BackgroundTransparency = 1,
BorderSizePixel = 0,
LayoutOrder = options.LayoutOrder or -100,
}, column)
local canvas = make("Frame", {
Name = "PreviewCanvas",
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.fromRGB(10, 13, 20),
BorderSizePixel = 0,
ClipsDescendants = true,
}, previewHost)
corner(canvas, 14)
local canvasStroke = stroke(canvas, theme.Corona, 1, 0.5)
gradient(canvasStroke, theme.Corona, theme.Ion, 40)
local function bracket(xAnchor, yAnchor)
local px = xAnchor == 1 and -6 or 6
local py = yAnchor == 1 and -6 or 6
local anchor = Vector2.new(xAnchor, yAnchor)
make("Frame", { Size = UDim2.fromOffset(16, 2), Position = UDim2.new(xAnchor, px, yAnchor, py), AnchorPoint = anchor, BackgroundColor3 = theme.Corona, BorderSizePixel = 0, ZIndex = 8 }, canvas)
make("Frame", { Size = UDim2.fromOffset(2, 16), Position = UDim2.new(xAnchor, px, yAnchor, py), AnchorPoint = anchor, BackgroundColor3 = theme.Corona, BorderSizePixel = 0, ZIndex = 8 }, canvas)
end
bracket(0, 0)
bracket(1, 0)
bracket(0, 1)
bracket(1, 1)
local topShade = make("Frame", {
Name = "PreviewTopBar",
Size = UDim2.new(1, 0, 0, 44),
BackgroundColor3 = theme.Bg,
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
ZIndex = 6,
}, canvas)
local statusDot = make("Frame", {
Size = UDim2.fromOffset(6, 6),
Position = UDim2.fromOffset(20, 19),
BackgroundColor3 = theme.Ion,
BorderSizePixel = 0,
ZIndex = 7,
}, topShade)
corner(statusDot, 999)
local titleLabel = make("TextLabel", {
Name = "Title",
Size = UDim2.new(1, -170, 0, 24),
Position = UDim2.fromOffset(32, 10),
BackgroundTransparency = 1,
Text = tostring(title or "轨道预览"),
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.GothamBold,
TextSize = 13,
TextColor3 = theme.Text,
ZIndex = 7,
}, topShade)
local orbitButton = make("TextButton", {
Name = "OrbitButton",
Size = UDim2.fromOffset(74, 26),
Position = UDim2.new(1, -140, 0, 9),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "自转: 开",
Font = Enum.Font.GothamBold,
TextSize = 11,
TextColor3 = theme.Ion,
ZIndex = 7,
}, topShade)
corner(orbitButton, 7)
stroke(orbitButton, theme.Ion, 1, 0.55)
local refreshButton = make("TextButton", {
Name = "RefreshPreviewButton",
Size = UDim2.fromOffset(58, 26),
Position = UDim2.new(1, -60, 0, 9),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "刷新",
Font = Enum.Font.GothamBold,
TextSize = 11,
TextColor3 = theme.Corona,
ZIndex = 7,
}, topShade)
corner(refreshButton, 7)
stroke(refreshButton, theme.Corona, 1, 0.45)
self._PreviewHost = previewHost
self._PreviewSide = side
local builderResult = nil
if type(builder) == "function" then
local _, result = safeCall(builder, canvas, self)
builderResult = result
end
local function runRefresh()
if type(builderResult) == "table" and type(builderResult.RefreshModel) == "function" then
safeCall(builderResult.RefreshModel)
elseif type(builderResult) == "function" then
safeCall(builderResult)
end
end
window:Connect(getSignal(refreshButton, "MouseButton1Click"), runRefresh)
window:Connect(getSignal(orbitButton, "MouseButton1Click"), function()
if type(builderResult) == "table" and type(builderResult.ToggleAutoOrbit) == "function" then
local enabled = builderResult.ToggleAutoOrbit()
orbitButton.Text = enabled and "自转: 开" or "自转: 关"
orbitButton.TextColor3 = enabled and theme.Ion or theme.Muted
end
end)
return {
Panel = column,
Host = previewHost,
Canvas = canvas,
TitleLabel = titleLabel,
Stroke = canvasStroke,
RefreshButton = refreshButton,
OrbitButton = orbitButton,
PreviewData = builderResult,
Refresh = runRefresh,
SetTitle = function(_, value) titleLabel.Text = tostring(value) end,
}
end
function Tab:Remove()
local window = self.Window
for index, item in ipairs(window.Tabs) do
if item == self then
table.remove(window.Tabs, index)
break
end
end
if self.Page then self.Page:Destroy() end
if window.ActiveTab == self then
window.ActiveTab = window.Tabs[math.min(window.ActiveTabIndex or 1, #window.Tabs)] or window.Tabs[1]
window.ActiveTabIndex = window.ActiveTab and table.find(window.Tabs, window.ActiveTab) or 0
end
window:_RefreshTabBar()
if window.ActiveTab then
window:SelectTab(window.ActiveTab)
end
end
function Window:Tab(name, options)
options = type(options) == "table" and options or { Icon = type(options) == "string" and options or nil }
local theme = self.Theme
local page = make("Frame", {
Name = "TabPage_" .. tostring(name),
Size = UDim2.fromScale(1, 1),
Position = UDim2.fromScale(0, 0),
BackgroundTransparency = 1,
BorderSizePixel = 0,
Visible = false,
}, self.ContentHost)
local function column(nameAttr, pos)
local sc = make("ScrollingFrame", {
Name = nameAttr,
Size = UDim2.new(0.5, -22, 1, -16),
Position = pos,
BackgroundColor3 = theme.Obsidian,
BackgroundTransparency = 0.28,
BorderSizePixel = 0,
ScrollBarThickness = 2,
ScrollBarImageColor3 = theme.Scroll,
ScrollBarImageTransparency = 0.4,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, page)
corner(sc, 14)
stroke(sc, theme.RingLine, 1, 0.25)
padding(sc, 10, 10, 10, 14)
listLayout(sc, 10)
return sc
end
local left = column("LeftColumn", UDim2.fromOffset(14, 8))
local right = column("RightColumn", UDim2.new(0.5, 8, 0, 8))
local tab = setmetatable({
Name = tostring(name or "Tab"),
Icon = options.Icon or "gem",
DefaultCategoryIcon = options.Icon or "gem",
Window = self,
Page = page,
LeftColumn = left,
RightColumn = right,
Categories = {},
CategoryMap = {},
ColumnCounts = { Left = 0, Right = 0 },
DirectCounter = 0,
}, Tab)
table.insert(self.Tabs, tab)
self:_RefreshTabBar()
if not self.ActiveTab then
self:SelectTab(tab)
end
return tab
end
function Window:_RefreshTabBar()
local count = #self.Tabs
local maxStart = math.max(1, count - 2)
self.TabStart = clamp(self.TabStart or 1, 1, maxStart)
if self.ActiveTab then
local activeIndex = table.find(self.Tabs, self.ActiveTab) or 1
if activeIndex < self.TabStart then
self.TabStart = activeIndex
elseif activeIndex >= self.TabStart + 3 then
self.TabStart = activeIndex - 2
end
self.TabStart = clamp(self.TabStart, 1, maxStart)
end
local slotW = self.TabSlotWidth or 180
local gap = self.TabSlotGap or 10
local startX = self.TabSlotStartX or 58
local visibleCount = 0
for slot = 1, 3 do
local button = self.TabButtons[slot]
local index = self.TabStart + slot - 1
local tab = self.Tabs[index]
button.Size = UDim2.fromOffset(slotW, 38)
button.Position = UDim2.fromOffset(startX + (slot - 1) * (slotW + gap), 0)
button.Visible = tab ~= nil
local widget = self.TabSlotWidgets and self.TabSlotWidgets[slot]
if widget and widget.Tab ~= tab then
if widget.Holder then widget.Holder:Destroy() end
if tab then
local holder, recolor = drawIcon(button, tab.Icon or "gem", self.Theme.Muted)
holder.Position = UDim2.fromOffset(8, 7)
holder.ZIndex = 3
widget.Holder = holder
widget.Recolor = recolor
else
widget.Holder = nil
widget.Recolor = nil
end
widget.Tab = tab
end
if tab then
visibleCount = visibleCount + 1
local active = tab == self.ActiveTab
button.Text = tab.Name
button.BackgroundTransparency = active and 0 or 1
button.TextColor3 = active and self.Theme.TextDark or self.Theme.Muted
local slotStroke = self.TabSlotStrokes and self.TabSlotStrokes[slot]
if slotStroke then
slotStroke.Transparency = active and 0.05 or 1
end
if widget and widget.Recolor then
widget.Recolor(active and self.Theme.TextDark or self.Theme.Muted)
end
end
end
local nextX = startX + math.max(1, visibleCount) * (slotW + gap) - gap + 8
self.NextButton.Position = UDim2.fromOffset(nextX, 0)
self.PrevButton.Visible = count > 0
self.NextButton.Visible = count > 0
if self.HotkeyHintLabel then
local hx = nextX + 44
self.HotkeyHintLabel.Position = UDim2.fromOffset(hx, 9)
self.HotkeyHintLabel.Size = UDim2.fromOffset(math.max(70, self.FullSize.X.Offset - hx - 18), 20)
end
if self.TabBeam then
local activeSlot = self.ActiveTab and (table.find(self.Tabs, self.ActiveTab) or 0) - self.TabStart + 1 or 1
if activeSlot < 1 or activeSlot > 3 or not self.Tabs[self.TabStart + activeSlot - 1] then
activeSlot = 1
end
self:_Tween(self.TabBeam, 0.22, {
Position = UDim2.fromOffset(startX + (activeSlot - 1) * (slotW + gap) + slotW * 0.25, 46),
Size = UDim2.fromOffset(slotW * 0.5, 2),
})
end
end
function Window:SelectTab(target)
local selected = nil
local index = nil
if type(target) == "number" then
index = target
selected = self.Tabs[index]
elseif type(target) == "string" then
for i, tab in ipairs(self.Tabs) do
if tab.Name == target then
selected = tab
index = i
break
end
end
else
selected = target
index = selected and table.find(self.Tabs, selected) or nil
end
if not selected then return self end
for i, tab in ipairs(self.Tabs) do
tab.Page.Visible = tab == selected
if tab == selected then index = i end
end
self.ActiveTab = selected
self.ActiveTabIndex = index or 1
self:_RefreshTabBar()
if selected.Page then
selected.Page.Position = UDim2.new(0, 0, 0, 10)
self:_Tween(selected.Page, 0.2, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Cubic)
end
return self
end
function Window:NextTab()
if #self.Tabs == 0 then return self end
local index = self.ActiveTab and (table.find(self.Tabs, self.ActiveTab) or 0) or 0
local nextIndex = index >= #self.Tabs and 1 or index + 1
self:SelectTab(self.Tabs[nextIndex])
return self
end
function Window:PrevTab()
if #self.Tabs == 0 then return self end
local index = self.ActiveTab and (table.find(self.Tabs, self.ActiveTab) or 0) or 1
local prevIndex = index <= 1 and #self.Tabs or index - 1
self:SelectTab(self.Tabs[prevIndex])
return self
end
function Window:VisibleTabNames()
local names = {}
local count = #self.Tabs
local maxStart = math.max(1, count - 2)
local startIndex = clamp(self.TabStart or 1, 1, maxStart)
for i = startIndex, math.min(count, startIndex + 2) do
table.insert(names, self.Tabs[i].Name)
end
return names
end
function Window:SetName(name)
self.Name = tostring(name or "Aster")
self.TitleLabel.Text = self.Name
return self
end
function Window:Search(query)
local needle = string.lower(trim(query))
local matches = {}
for _, entry in ipairs(self.SearchIndex) do
local haystack = string.lower(entry.Label .. " " .. entry.Category .. " " .. entry.Tab .. " " .. entry.Kind)
if needle == "" or string.find(haystack, needle, 1, true) then
table.insert(matches, entry)
end
end
return matches
end
function Window:_RefreshSearchResults()
for _, child in ipairs(self.SearchResultsFrame:GetChildren()) do
if child:IsA("GuiObject") then
child:Destroy()
end
end
local theme = self.Theme
local matches = self:Search(self.SearchBox.Text)
self._SearchMatches = matches
local limit = math.min(#matches, 8)
if self._SearchCursor == nil or self._SearchCursor < 1 or self._SearchCursor > math.max(1, limit) then
self._SearchCursor = 1
end
if limit == 0 then
make("TextLabel", {
Size = UDim2.new(1, 0, 0, 44),
BackgroundTransparency = 1,
Text = "没有匹配的功能 · 换个关键词试试",
Font = Enum.Font.Gotham,
TextSize = 13,
TextColor3 = theme.Muted,
ZIndex = 43,
}, self.SearchResultsFrame)
return
end
for index = 1, limit do
local entry = matches[index]
local selectedRow = index == self._SearchCursor
local button = make("TextButton", {
Size = UDim2.new(1, -4, 0, 46),
LayoutOrder = index,
BackgroundColor3 = selectedRow and theme.PanelAlt or theme.Bg,
BackgroundTransparency = selectedRow and 0 or 0.45,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "",
ZIndex = 43,
}, self.SearchResultsFrame)
corner(button, 9)
local rowStroke = stroke(button, selectedRow and theme.Corona or theme.RingLine, 1, selectedRow and 0.2 or 0.75)
rowStroke.ZIndex = 44
if selectedRow then
make("Frame", {
Size = UDim2.fromOffset(3, 24),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = theme.Corona,
BorderSizePixel = 0,
ZIndex = 44,
}, button)
end
make("TextLabel", {
Size = UDim2.new(1, -96, 1, 0),
Position = UDim2.fromOffset(14, 0),
BackgroundTransparency = 1,
Text = string.format("%s  ›  %s  ›  %s", entry.Tab, entry.Category, entry.Label),
Font = Enum.Font.GothamBold,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextTruncate = Enum.TextTruncate.AtEnd,
TextColor3 = selectedRow and theme.Text or theme.Muted,
ZIndex = 44,
}, button)
make("TextLabel", {
Size = UDim2.fromOffset(64, 22),
Position = UDim2.new(1, -72, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = theme.Obsidian,
BackgroundTransparency = 0,
BorderSizePixel = 0,
Text = KIND_LABELS[entry.Kind] or tostring(entry.Kind),
Font = Enum.Font.GothamBold,
TextSize = 11,
TextColor3 = selectedRow and theme.Corona or theme.Muted,
ZIndex = 44,
}, button)
self:Connect(getSignal(button, "MouseButton1Click"), function()
self:JumpToSearchResult(entry)
end)
end
end
function Window:_MoveSearchCursor(delta)
local limit = math.min(#(self._SearchMatches or {}), 8)
if limit == 0 then return self end
self._SearchCursor = (self._SearchCursor or 1) + delta
if self._SearchCursor < 1 then self._SearchCursor = limit end
if self._SearchCursor > limit then self._SearchCursor = 1 end
self:_RefreshSearchResults()
return self
end
function Window:OpenSearch()
for _, other in ipairs(AsterUI.Windows) do
if other ~= self and other.SearchPopup and other.SearchPopup.Visible then
other:CloseSearch()
end
end
self.Visible = true
self.Main.Visible = true
self.ConfigMenu.Visible = false
self.ConfigModal.Visible = false
self:_CloseDropdownPopup()
self._SearchCursor = 1
self.SearchPopup.Visible = true
self:_RefreshSearchResults()
pcall(function() self.SearchBox:CaptureFocus() end)
return self
end
function Window:CloseSearch()
self.SearchPopup.Visible = false
pcall(function() self.SearchBox:ReleaseFocus() end)
return self
end
function Window:ToggleSearch()
if self.SearchPopup.Visible then
self:CloseSearch()
else
self:OpenSearch()
end
return self
end
function Window:_JumpActiveSearchResult()
local now = os.clock()
if self._LastSearchJump and now - self._LastSearchJump < 0.15 then
return false
end
self._LastSearchJump = now
local matches = self._SearchMatches or {}
local entry = matches[self._SearchCursor or 1] or matches[1]
if entry then
self:JumpToSearchResult(entry)
return true
end
return false
end
function Window:JumpToSearchResult(entry)
local targetTab = nil
for _, tab in ipairs(self.Tabs) do
if tab.Name == entry.Tab then
targetTab = tab
break
end
end
if not targetTab then return false end
self:SelectTab(targetTab)
self:CloseSearch()
local column = entry.Column or (entry.Side == "Left" and targetTab.LeftColumn or targetTab.RightColumn)
local function reveal()
return pcall(function()
local offsetY = entry.Row.AbsolutePosition.Y - column.AbsolutePosition.Y + column.CanvasPosition.Y
column.CanvasPosition = Vector2.new(0, math.max(0, offsetY - 12))
end)
end
reveal()
task.defer(function()
if not self.Destroyed then reveal() end
end)
local flash = stroke(entry.Row, self.Theme.Corona, 2, 0)
task.delay(1.3, function()
pcall(function() flash:Destroy() end)
end)
return true
end
function Window:_ConfigItems()
local items = { { Name = "Default", IsDefault = true } }
for _, name in ipairs(self.ConfigOrder) do
if name ~= "Default" and self.Configs[name] ~= nil then
table.insert(items, { Name = name })
end
end
table.insert(items, { Name = "+ Config", IsCreate = true })
return items
end
function Window:RefreshConfigMenu()
for _, child in ipairs(self.ConfigMenuList:GetChildren()) do
if child:IsA("GuiObject") then
child:Destroy()
end
end
local items = self:_ConfigItems()
for index, item in ipairs(items) do
local isCurrent = (item.IsDefault and self.CurrentConfig == "Default") or (not item.IsDefault and not item.IsCreate and self.CurrentConfig == item.Name)
local deletable = (not item.IsDefault) and (not item.IsCreate)
local button = make("TextButton", {
Size = UDim2.new(1, 0, 0, 34),
LayoutOrder = index,
BackgroundColor3 = item.IsCreate and self.Theme.BadgeBg or self.Theme.PanelAlt,
BackgroundTransparency = (isCurrent or item.IsCreate) and 0 or 0.5,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = item.Name,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextXAlignment = Enum.TextXAlignment.Left,
TextColor3 = (isCurrent or item.IsCreate) and self.Theme.Corona or self.Theme.Text,
ZIndex = 22,
}, self.ConfigMenuList)
corner(button, 8)
padding(button, 12, deletable and 36 or 8, 0, 0)
self:Connect(getSignal(button, "MouseButton1Click"), function()
self.ConfigMenu.Visible = false
if item.IsDefault then
self:SelectConfig("Default")
elseif item.IsCreate then
self:OpenConfigModal()
else
self:SelectConfig(item.Name)
end
end)
if deletable then
local deleteButton = make("TextButton", {
Name = "DeleteConfigButton",
Size = UDim2.fromOffset(24, 24),
Position = UDim2.new(1, -4, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundColor3 = self.Theme.BadgeBg,
BackgroundTransparency = 0.15,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = "X",
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = self.Theme.Danger,
ZIndex = 23,
}, button)
corner(deleteButton, 6)
self:Connect(getSignal(deleteButton, "MouseButton1Click"), function()
if self:DeleteConfig(item.Name) then
self:Notify("已删除配置：" .. tostring(item.Name), 2.4)
end
end)
end
end
self.ConfigMenuList.Size = UDim2.new(1, -16, 0, #items * 38 + 2)
self.ConfigMenu.Size = UDim2.fromOffset(196, #items * 38 + 18)
end
function Window:OpenConfigMenu()
self:CloseSearch()
self:_CloseDropdownPopup()
self:RefreshConfigMenu()
local buttonPos = self.ConfigButton.AbsolutePosition
local buttonSize = self.ConfigButton.AbsoluteSize
local x = buttonPos.X - self.Main.AbsolutePosition.X + buttonSize.X - 196
local y = buttonPos.Y - self.Main.AbsolutePosition.Y + buttonSize.Y + 8
if x + 196 > self.FullSize.X.Offset - 8 then
x = self.FullSize.X.Offset - 204
end
self.ConfigMenu.Position = UDim2.fromOffset(math.max(8, x), math.max(8, y))
self.ConfigMenu.Visible = true
return self
end
function Window:CloseConfigMenu()
self.ConfigMenu.Visible = false
return self
end
function Window:ToggleConfigMenu()
if self.ConfigMenu.Visible then
self:CloseConfigMenu()
else
self:OpenConfigMenu()
end
return self
end
function Window:OpenConfigModal()
self:CloseConfigMenu()
self:CloseSearch()
self:_CloseDropdownPopup()
self.ConfigInput.Text = ""
self.ConfigModal.Visible = true
pcall(function() self.ConfigInput:CaptureFocus() end)
return self
end
function Window:CloseConfigModal()
self.ConfigModal.Visible = false
pcall(function() self.ConfigInput:ReleaseFocus() end)
return self
end
function Window:SaveConfig(name)
local cleanName = trim(name)
if cleanName ~= "" then
self.Configs[cleanName] = self:Export()
if cleanName ~= "Default" and not table.find(self.ConfigOrder, cleanName) then
table.insert(self.ConfigOrder, cleanName)
end
end
return self
end
function Window:DeleteConfig(name)
local cleanName = trim(name)
if cleanName == "" or cleanName == "Default" or self.Configs[cleanName] == nil then
return false
end
self.Configs[cleanName] = nil
local orderIndex = table.find(self.ConfigOrder, cleanName)
if orderIndex then
table.remove(self.ConfigOrder, orderIndex)
end
if self.CurrentConfig == cleanName then
self.CurrentConfig = "Default"
if self.Configs.Default then
self:Import(self.Configs.Default, true)
end
self.ConfigButton.Text = "Default  V"
safeCall(self.OnConfigChange, "Default", self.Configs.Default)
end
if self.ConfigMenu and self.ConfigMenu.Visible then
self:RefreshConfigMenu()
end
return true
end
function Window:SelectConfig(name)
local cleanName = trim(name)
if cleanName == "" then return self end
if self.CurrentConfig and self.CurrentConfig ~= "Default" and self.Configs[self.CurrentConfig] then
self:SaveConfig(self.CurrentConfig)
end
if self.Configs[cleanName] then
self:Import(self.Configs[cleanName], true)
end
self.CurrentConfig = cleanName
self.ConfigButton.Text = cleanName .. "  V"
safeCall(self.OnConfigChange, cleanName, self.Configs[cleanName])
return self
end
function Window:ConfirmNewConfig()
local name = trim(self.ConfigInput.Text)
if name == "" then return false end
self:SaveConfig(name)
self:SelectConfig(name)
self:CloseConfigModal()
return true
end
function Window:SetToggleKey(keyCode)
if keyCode ~= nil then
self:Set("menuToggleKey", keyCode)
end
return self
end
function Window:IsVisible()
return not self.Destroyed and self.Visible ~= false
end
function Window:SetVisible(visible)
self.Visible = visible ~= false
self.Main.Visible = self.Visible
if not self.Visible then
self:CloseSearch()
self:CloseConfigMenu()
self:_CloseDropdownPopup()
if self.ActiveKeybindStop then
pcall(self.ActiveKeybindStop)
end
end
return self
end
function Window:SetCollapsed(collapsed)
self.Collapsed = collapsed == true
self.Body.Visible = not self.Collapsed
self.TabDeck.Visible = not self.Collapsed
self.ConfigMenu.Visible = false
self.SearchPopup.Visible = false
self:_CloseDropdownPopup()
if self.Collapsed then
self.Main.Size = UDim2.fromOffset(self.FullSize.X.Offset, 64)
else
self.Main.Size = self.FullSize
end
return self
end
function Window:Notify(text, duration)
local stackIndex = #self.Notifications
local item = make("Frame", {
Name = "Toast",
Size = UDim2.fromOffset(292, 48),
Position = UDim2.new(1, -316, 1, -(74 + stackIndex * 58)),
BackgroundColor3 = self.Theme.Obsidian,
BorderSizePixel = 0,
ZIndex = 80,
}, self.Screen)
corner(item, 11)
stroke(item, self.Theme.Corona, 1, 0.35)
make("Frame", {
Size = UDim2.fromOffset(3, 28),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = self.Theme.Corona,
BorderSizePixel = 0,
ZIndex = 81,
}, item)
make("TextLabel", {
Size = UDim2.new(1, -24, 1, 0),
Position = UDim2.fromOffset(14, 0),
BackgroundTransparency = 1,
Text = tostring(text or ""),
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = self.Theme.Text,
TextXAlignment = Enum.TextXAlignment.Left,
TextWrapped = true,
ZIndex = 81,
}, item)
item.Position = UDim2.new(1, -284, 1, -(74 + stackIndex * 58))
self:_Tween(item, 0.2, { Position = UDim2.new(1, -316, 1, -(74 + stackIndex * 58)) }, Enum.EasingStyle.Cubic)
table.insert(self.Notifications, item)
task.delay(duration or 2.8, function()
pcall(function() item:Destroy() end)
for index, existing in ipairs(self.Notifications) do
if existing == item then
table.remove(self.Notifications, index)
break
end
end
for index, existing in ipairs(self.Notifications) do
pcall(function()
existing.Position = UDim2.new(1, -316, 1, -(74 + (index - 1) * 58))
end)
end
end)
return item
end
function Window:Destroy()
if self.Destroyed then return end
self.Destroyed = true
self.Visible = false
for _, connection in ipairs(self.Connections) do
pcall(function() connection:Disconnect() end)
end
self.Connections = {}
for _, tw in ipairs(self.Tweens) do
pcall(function() tw:Cancel() end)
end
self.Tweens = {}
for _, fn in ipairs(self.Cleanups or {}) do
safeCall(fn)
end
self.Cleanups = {}
if self.Screen then
pcall(function() self.Screen:Destroy() end)
end
for index, item in ipairs(AsterUI.Windows) do
if item == self then
table.remove(AsterUI.Windows, index)
break
end
end
end
function AsterUI.Create(options)
options = options or {}
local theme = table.clone(AsterUI.Theme)
for k, v in pairs(options.Theme or {}) do
theme[k] = v
end
local container = chooseContainer()
if not container then
error("AsterUI: no writable GUI container")
end
local width = options.Width or 940
local height = options.Height or 660
local window = setmetatable({
Theme = theme,
Name = options.Name or options.Title or "Aster",
State = options.State or {},
InitialState = table.clone(options.State or {}),
Bindings = {},
Transformers = {},
Listeners = {},
Connections = {},
Cleanups = {},
Tweens = {},
Tabs = {},
TabStart = 1,
ActiveTab = nil,
ActiveTabIndex = 0,
Controls = {},
ControlSerial = 0,
Collapsed = false,
SearchIndex = {},
Notifications = {},
Configs = { Default = table.clone(options.State or {}) },
ConfigOrder = {},
CurrentConfig = "Default",
OnConfigChange = options.OnConfigChange,
Destroyed = false,
Visible = true,
FullSize = UDim2.fromOffset(width, height),
TabSlotWidgets = {},
TabSlotStrokes = {},
_RowStates = setmetatable({}, { __mode = "k" }),
_SearchCursor = 1,
_SearchMatches = {},
}, Window)
if window.State.menuToggleKey == nil then
window.State.menuToggleKey = options.ToggleKey or Enum.KeyCode.RightShift
end
window.Configs.Default.menuToggleKey = window.State.menuToggleKey
window.Screen = make("ScreenGui", {
Name = "AsterEclipseUI",
ResetOnSpawn = false,
IgnoreGuiInset = true,
DisplayOrder = options.DisplayOrder or 999999,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, container)
window.Main = make("Frame", {
Name = "Main",
Size = window.FullSize,
Position = UDim2.new(0.5, -width / 2, 0.5, -height / 2),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
ClipsDescendants = true,
}, window.Screen)
corner(window.Main, 18)
local mainStroke = stroke(window.Main, theme.Corona, 1.2, 0.35)
gradient(mainStroke, theme.Corona, theme.Ion, 25)
local topBeam = make("Frame", {
Name = "CoronaTopBeam",
Size = UDim2.new(1, -36, 0, 2),
Position = UDim2.new(0, 18, 0, 0),
BackgroundColor3 = theme.Corona,
BorderSizePixel = 0,
}, window.Main)
gradient(topBeam, theme.Corona, theme.Solar, 0)
window.Header = make("Frame", {
Name = "Header",
Size = UDim2.new(1, 0, 0, 64),
Position = UDim2.fromOffset(0, 0),
BackgroundTransparency = 1,
ClipsDescendants = false,
}, window.Main)
local markHolder = drawEclipseMark(window.Header, theme, 36)
markHolder.Position = UDim2.fromOffset(22, 14)
window.TitleLabel = make("TextLabel", {
Name = "Title",
Size = UDim2.fromOffset(130, 28),
Position = UDim2.fromOffset(68, 11),
BackgroundTransparency = 1,
Text = window.Name,
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.GothamBlack,
TextSize = 24,
TextColor3 = theme.Text,
}, window.Header)
make("TextLabel", {
Name = "BrandSub",
Size = UDim2.fromOffset(160, 16),
Position = UDim2.fromOffset(70, 39),
BackgroundTransparency = 1,
Text = "ECLIPSE // NATIVE CORE",
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.Code,
TextSize = 10,
TextColor3 = theme.Muted,
}, window.Header)
local brandChip = make("Frame", {
Name = "BrandChip",
Size = UDim2.fromOffset(52, 19),
Position = UDim2.new(0, 166, 0, 16),
BackgroundColor3 = theme.BadgeBg,
BorderSizePixel = 0,
}, window.Header)
corner(brandChip, 999)
stroke(brandChip, theme.Corona, 1, 0.5)
make("TextLabel", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Text = "v4",
Font = Enum.Font.GothamBold,
TextSize = 11,
TextColor3 = theme.Corona,
}, brandChip)
window.CloseButton = make("TextButton", {
Name = "CloseButton",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(26, 32),
Position = UDim2.new(1, -22, 0.5, 0),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "X",
Font = Enum.Font.GothamBold,
TextSize = 20,
TextColor3 = theme.Text,
}, window.Header)
window:Connect(getSignal(window.CloseButton, "MouseEnter"), function() window.CloseButton.TextColor3 = theme.Danger end)
window:Connect(getSignal(window.CloseButton, "MouseLeave"), function() window.CloseButton.TextColor3 = theme.Text end)
window.MinimizeButton = make("TextButton", {
Name = "MinimizeButton",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(26, 32),
Position = UDim2.new(1, -54, 0.5, 0),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "—",
Font = Enum.Font.GothamBold,
TextSize = 20,
TextColor3 = theme.Text,
}, window.Header)
window:Connect(getSignal(window.MinimizeButton, "MouseEnter"), function() window.MinimizeButton.TextColor3 = theme.Corona end)
window:Connect(getSignal(window.MinimizeButton, "MouseLeave"), function() window.MinimizeButton.TextColor3 = theme.Text end)
window.SearchButton = make("TextButton", {
Name = "SearchButton",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(84, 32),
Position = UDim2.new(1, -119, 0.5, 0),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "",
}, window.Header)
corner(window.SearchButton, 10)
local searchStroke = stroke(window.SearchButton, theme.RingLine, 1, 0)
local magRing = make("Frame", {
Size = UDim2.fromOffset(12, 12),
Position = UDim2.fromOffset(11, 10),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, window.SearchButton)
corner(magRing, 999)
stroke(magRing, theme.Corona, 1.8, 0)
bar(window.SearchButton, 7, 1.8, 24, 23, theme.Corona, 45)
make("TextLabel", {
Size = UDim2.fromOffset(30, 32),
Position = UDim2.fromOffset(30, 0),
BackgroundTransparency = 1,
Text = "搜索",
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = theme.Text,
TextXAlignment = Enum.TextXAlignment.Left,
}, window.SearchButton)
make("TextLabel", {
Size = UDim2.fromOffset(16, 20),
Position = UDim2.new(1, -21, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = theme.PanelAlt,
BackgroundTransparency = 0,
BorderSizePixel = 0,
Text = "/",
Font = Enum.Font.Code,
TextSize = 11,
TextColor3 = theme.Muted,
}, window.SearchButton)
window:Connect(getSignal(window.SearchButton, "MouseEnter"), function() searchStroke.Color = theme.Corona end)
window:Connect(getSignal(window.SearchButton, "MouseLeave"), function() searchStroke.Color = theme.RingLine end)
window.ConfigButton = make("TextButton", {
Name = "ConfigDropdownButton",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(142, 34),
Position = UDim2.new(1, -246, 0.5, 0),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "Default  V",
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = theme.Corona,
}, window.Header)
corner(window.ConfigButton, 10)
stroke(window.ConfigButton, theme.Stroke, 1, 0)
padding(window.ConfigButton, 30, 8, 0, 0)
local cfgDot = make("Frame", {
Name = "ConfigStatusDot",
Size = UDim2.fromOffset(7, 7),
Position = UDim2.fromOffset(13, 13.5),
BackgroundColor3 = theme.Ion,
BorderSizePixel = 0,
}, window.ConfigButton)
corner(cfgDot, 999)
window.TabDeck = make("Frame", {
Name = "TabDeck",
Size = UDim2.new(1, 0, 0, 56),
Position = UDim2.new(0, 0, 0, 64),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, window.Main)
make("Frame", {
Name = "DeckBottomLine",
Size = UDim2.new(1, -36, 0, 1),
Position = UDim2.new(0, 18, 1, -1),
BackgroundColor3 = theme.RingLine,
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
}, window.TabDeck)
window.TabBar = make("Frame", {
Name = "TabBar",
Size = UDim2.new(1, 0, 0, 48),
Position = UDim2.fromOffset(0, 6),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, window.TabDeck)
window.TabSlotStartX = 58
window.TabSlotGap = 10
window.TabSlotWidth = clamp(math.floor((width - 290) / 3), 108, 210)
local slotW = window.TabSlotWidth
window.PrevButton = make("TextButton", {
Name = "PrevTabButton",
Size = UDim2.fromOffset(32, 38),
Position = UDim2.fromOffset(14, 0),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "<",
Font = Enum.Font.GothamBold,
TextSize = 20,
TextColor3 = theme.Corona,
}, window.TabBar)
corner(window.PrevButton, 10)
stroke(window.PrevButton, theme.RingLine, 1, 0.2)
window.TabButtons = {}
window.TabSlotWidgets = {}
for slot = 1, 3 do
local tabButton = make("TextButton", {
Name = "TabSlot" .. tostring(slot),
Size = UDim2.fromOffset(slotW, 38),
Position = UDim2.fromOffset(window.TabSlotStartX + (slot - 1) * (slotW + 10), 0),
BackgroundColor3 = theme.Corona,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "Tab" .. tostring(slot),
Font = Enum.Font.GothamBold,
TextSize = 13,
TextTruncate = Enum.TextTruncate.AtEnd,
TextColor3 = theme.TextDark,
}, window.TabBar)
corner(tabButton, 10)
local sg = gradient(tabButton, theme.Corona, theme.Solar, 20)
local slotStroke = stroke(tabButton, theme.Corona, 1.2, 1)
window.TabSlotStrokes[slot] = slotStroke
window.TabSlotWidgets[slot] = { Holder = nil, Recolor = nil, Tab = nil }
table.insert(window.TabButtons, tabButton)
local capturedSlot = slot
window:Connect(getSignal(tabButton, "MouseButton1Click"), function()
local tab = window.Tabs[window.TabStart + capturedSlot - 1]
if tab then window:SelectTab(tab) end
end)
end
window.NextButton = make("TextButton", {
Name = "NextTabButton",
Size = UDim2.fromOffset(32, 38),
Position = UDim2.fromOffset(window.TabSlotStartX + 3 * (slotW + 10), 0),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = ">",
Font = Enum.Font.GothamBold,
TextSize = 20,
TextColor3 = theme.Corona,
}, window.TabBar)
corner(window.NextButton, 10)
stroke(window.NextButton, theme.RingLine, 1, 0.2)
window.TabBeam = make("Frame", {
Name = "TabBeam",
Size = UDim2.fromOffset(math.floor(slotW * 0.5), 2),
Position = UDim2.fromOffset(window.TabSlotStartX + math.floor(slotW * 0.25), 46),
BackgroundColor3 = theme.Corona,
BorderSizePixel = 0,
}, window.TabBar)
gradient(window.TabBeam, theme.Corona, theme.Ion, 0)
window.HotkeyHintLabel = make("TextLabel", {
Name = "HotkeyHint",
Size = UDim2.fromOffset(180, 20),
Position = UDim2.new(1, -196, 0, 9),
BackgroundTransparency = 1,
Text = "KEY // " .. string.upper(keyName(window.State.menuToggleKey)),
TextXAlignment = Enum.TextXAlignment.Right,
Font = Enum.Font.Code,
TextSize = 11,
TextColor3 = theme.Muted,
}, window.TabBar)
window:Bind("menuToggleKey", function(value)
if window.HotkeyHintLabel and window.HotkeyHintLabel.Parent then
window.HotkeyHintLabel.Text = "KEY // " .. string.upper(keyName(value))
end
end)
window.Body = make("Frame", {
Name = "Body",
Size = UDim2.new(1, 0, 1, -120),
Position = UDim2.new(0, 0, 0, 120),
BackgroundTransparency = 1,
ClipsDescendants = true,
}, window.Main)
make("TextLabel", {
Name = "Watermark",
Size = UDim2.fromOffset(420, 110),
Position = UDim2.new(1, -440, 1, -126),
BackgroundTransparency = 1,
Text = "ECLIPSE",
Font = Enum.Font.GothamBlack,
TextSize = 78,
TextColor3 = theme.PanelAlt,
TextTransparency = 0.72,
TextXAlignment = Enum.TextXAlignment.Right,
ZIndex = 0,
}, window.Body)
window.ContentHost = make("Frame", {
Name = "ContentHost",
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ClipsDescendants = true,
}, window.Body)
window.DropdownPopup = make("Frame", {
Name = "DropdownPopup",
Size = UDim2.fromOffset(156, 120),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
Visible = false,
ZIndex = 30,
}, window.Main)
corner(window.DropdownPopup, 11)
stroke(window.DropdownPopup, theme.Corona, 1, 0.35)
window.ConfigMenu = make("Frame", {
Name = "ConfigMenu",
Size = UDim2.fromOffset(196, 90),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
Visible = false,
ZIndex = 30,
}, window.Main)
corner(window.ConfigMenu, 12)
stroke(window.ConfigMenu, theme.Corona, 1, 0.3)
window.ConfigMenuList = make("Frame", {
Name = "ConfigMenuList",
Size = UDim2.new(1, -16, 1, -16),
Position = UDim2.fromOffset(8, 8),
BackgroundTransparency = 1,
ZIndex = 21,
}, window.ConfigMenu)
listLayout(window.ConfigMenuList, 4)
window.SearchPopup = make("Frame", {
Name = "SearchPopup",
Size = UDim2.fromScale(1, 1),
Position = UDim2.fromOffset(0, 0),
BackgroundColor3 = Color3.fromRGB(4, 6, 10),
BackgroundTransparency = 0.3,
BorderSizePixel = 0,
Visible = false,
ZIndex = 40,
}, window.Main)
corner(window.SearchPopup, 18)
local searchCard = make("Frame", {
Name = "CommandPaletteCard",
Size = UDim2.fromOffset(576, 436),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
ZIndex = 41,
}, window.SearchPopup)
corner(searchCard, 16)
local scStroke = stroke(searchCard, theme.Corona, 1.2, 0.25)
gradient(scStroke, theme.Corona, theme.Ion, 25)
make("TextLabel", {
Size = UDim2.fromOffset(280, 22),
Position = UDim2.fromOffset(26, 14),
BackgroundTransparency = 1,
Text = "COMMAND // 指令面板",
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.Code,
TextSize = 11,
TextColor3 = theme.Corona,
ZIndex = 42,
}, searchCard)
make("TextLabel", {
Size = UDim2.fromOffset(280, 22),
Position = UDim2.new(1, -306, 0, 14),
BackgroundTransparency = 1,
Text = "↑↓ 选择 · Enter 直达 · Esc 关闭",
TextXAlignment = Enum.TextXAlignment.Right,
Font = Enum.Font.Gotham,
TextSize = 11,
TextColor3 = theme.Muted,
ZIndex = 42,
}, searchCard)
window.SearchBox = make("TextBox", {
Name = "SearchTextBox",
Size = UDim2.new(1, -52, 0, 46),
Position = UDim2.fromOffset(26, 42),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
ClearTextOnFocus = false,
Text = "",
PlaceholderText = "输入功能、分类或 Tab 名称...",
Font = Enum.Font.GothamBold,
TextSize = 15,
TextColor3 = theme.Text,
PlaceholderColor3 = theme.Muted,
ZIndex = 42,
}, searchCard)
corner(window.SearchBox, 10)
stroke(window.SearchBox, theme.Corona, 1, 0.35)
padding(window.SearchBox, 14, 14, 0, 0)
window.SearchResultsFrame = make("ScrollingFrame", {
Name = "SearchResults",
Size = UDim2.new(1, -52, 1, -108),
Position = UDim2.fromOffset(26, 100),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ScrollBarThickness = 3,
ScrollBarImageColor3 = theme.Corona,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ZIndex = 42,
}, searchCard)
listLayout(window.SearchResultsFrame, 6)
window.ConfigModal = make("Frame", {
Name = "ConfigModalOverlay",
Size = UDim2.fromScale(1, 1),
Position = UDim2.fromOffset(0, 0),
BackgroundColor3 = Color3.fromRGB(4, 6, 10),
BackgroundTransparency = 0.28,
BorderSizePixel = 0,
Visible = false,
ZIndex = 50,
}, window.Main)
corner(window.ConfigModal, 18)
local modalCard = make("Frame", {
Name = "ConfigModalCard",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(432, 248),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundColor3 = theme.Obsidian,
BorderSizePixel = 0,
ZIndex = 51,
}, window.ConfigModal)
corner(modalCard, 16)
local mcStroke = stroke(modalCard, theme.Corona, 1.4, 0.2)
gradient(mcStroke, theme.Corona, theme.Solar, 0)
make("TextLabel", {
Size = UDim2.new(1, -80, 0, 34),
Position = UDim2.fromOffset(26, 20),
BackgroundTransparency = 1,
Text = "+ Config",
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.GothamBlack,
TextSize = 22,
TextColor3 = theme.Corona,
ZIndex = 52,
}, modalCard)
make("TextLabel", {
Size = UDim2.new(1, -52, 0, 22),
Position = UDim2.fromOffset(26, 56),
BackgroundTransparency = 1,
Text = "为当前参数创建一个新的配置快照",
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.Gotham,
TextSize = 13,
TextColor3 = theme.Muted,
ZIndex = 52,
}, modalCard)
local miniMark = drawEclipseMark(modalCard, theme, 28)
miniMark.Position = UDim2.new(1, -48, 0, 20)
window.ConfigInput = make("TextBox", {
Name = "ConfigNameInput",
Size = UDim2.new(1, -52, 0, 44),
Position = UDim2.fromOffset(26, 92),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
ClearTextOnFocus = false,
Text = "",
PlaceholderText = "输入配置名称...",
Font = Enum.Font.Gotham,
TextSize = 15,
TextColor3 = theme.Text,
PlaceholderColor3 = theme.Muted,
ZIndex = 52,
}, modalCard)
corner(window.ConfigInput, 10)
stroke(window.ConfigInput, theme.Stroke, 1.2, 0)
padding(window.ConfigInput, 12, 12, 0, 0)
local cancelButton = make("TextButton", {
Name = "CancelButton",
Size = UDim2.fromOffset(184, 40),
Position = UDim2.fromOffset(26, 174),
BackgroundColor3 = theme.PanelAlt,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = "取消",
Font = Enum.Font.GothamBold,
TextSize = 14,
TextColor3 = theme.Text,
ZIndex = 52,
}, modalCard)
corner(cancelButton, 10)
stroke(cancelButton, theme.RingLine, 1, 0)
local confirmButton = make("TextButton", {
Name = "ConfirmButton",
Size = UDim2.fromOffset(184, 40),
Position = UDim2.new(1, -210, 0, 174),
BackgroundColor3 = theme.Corona,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = "确定",
Font = Enum.Font.GothamBold,
TextSize = 14,
TextColor3 = theme.TextDark,
ZIndex = 52,
}, modalCard)
corner(confirmButton, 10)
gradient(confirmButton, theme.Corona, theme.Solar, 15)
window.ConfigModalCard = modalCard
window.CancelConfigButton = cancelButton
window.ConfirmConfigButton = confirmButton
window:Connect(getSignal(window.ConfigButton, "MouseButton1Click"), function()
window:ToggleConfigMenu()
end)
window:Connect(getSignal(window.SearchButton, "MouseButton1Click"), function()
window:ToggleSearch()
end)
window:Connect(getChangedSignal(window.SearchBox, "Text"), function()
if window.SearchPopup.Visible then
window._SearchCursor = 1
window:_RefreshSearchResults()
end
end)
window:Connect(getSignal(window.SearchBox, "FocusLost"), function(enterPressed)
if enterPressed and window.SearchPopup.Visible then
window:_JumpActiveSearchResult()
end
end)
window:Connect(getSignal(window.CancelConfigButton, "MouseButton1Click"), function()
window:CloseConfigModal()
end)
window:Connect(getSignal(window.ConfirmConfigButton, "MouseButton1Click"), function()
window:ConfirmNewConfig()
end)
window:Connect(getSignal(window.ConfigInput, "FocusLost"), function(enterPressed)
if enterPressed and window.ConfigModal.Visible then
window:ConfirmNewConfig()
end
end)
window:Connect(getSignal(window.PrevButton, "MouseButton1Click"), function()
window:PrevTab()
end)
window:Connect(getSignal(window.NextButton, "MouseButton1Click"), function()
window:NextTab()
end)
window:Connect(getSignal(window.CloseButton, "MouseButton1Click"), function()
window:Destroy()
end)
window:Connect(getSignal(window.MinimizeButton, "MouseButton1Click"), function()
window:SetCollapsed(not window.Collapsed)
end)
window:Connect(getSignal(UserInputService, "InputBegan"), function(input, gameProcessedEvent)
if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
if input.KeyCode == Enum.KeyCode.Escape then
window:CloseSearch()
window:CloseConfigMenu()
window:_CloseDropdownPopup()
window:CloseConfigModal()
return
end
if window.SearchPopup.Visible then
if input.KeyCode == Enum.KeyCode.Up then
window:_MoveSearchCursor(-1)
elseif input.KeyCode == Enum.KeyCode.Down then
window:_MoveSearchCursor(1)
elseif input.KeyCode == Enum.KeyCode.Return or input.KeyCode == Enum.KeyCode.KP_Enter then
window:_JumpActiveSearchResult()
end
return
end
if gameProcessedEvent or window.ActiveKeybindCapture then return end
local focused = nil
pcall(function() focused = UserInputService:GetFocusedTextBox() end)
if focused then return end
local toggleKey = window:Get("menuToggleKey")
if toggleKey and input.KeyCode == toggleKey then
window:SetVisible(not window:IsVisible())
elseif input.KeyCode == Enum.KeyCode.Slash and window:IsVisible() then
local isTopVisible = false
for i = #AsterUI.Windows, 1, -1 do
local w = AsterUI.Windows[i]
if not w.Destroyed and w.Main and w.Visible ~= false then
isTopVisible = (w == window)
break
end
end
if isTopVisible then
window:OpenSearch()
end
end
end)
local dragButtons = { window.ConfigButton, window.SearchButton, window.MinimizeButton, window.CloseButton }
local dragging = false
local dragStart = nil
local startPosition = nil
window:Connect(getSignal(window.Header, "InputBegan"), function(input)
if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
local x = input.Position.X
for _, btn in ipairs(dragButtons) do
if x >= btn.AbsolutePosition.X - 4 and x <= btn.AbsolutePosition.X + btn.AbsoluteSize.X + 4 then
return
end
end
dragging = true
dragStart = input.Position
startPosition = window.Main.Position
end)
window:Connect(getSignal(UserInputService, "InputChanged"), function(input)
if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
local delta = input.Position - dragStart
window.Main.Position = UDim2.new(
startPosition.X.Scale, startPosition.X.Offset + delta.X,
startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
)
end
end)
window:Connect(getSignal(UserInputService, "InputEnded"), function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 then
dragging = false
end
end)
table.insert(AsterUI.Windows, window)
return window
end
function AsterUI.DestroyAll()
for _, window in ipairs(table.clone(AsterUI.Windows)) do
window:Destroy()
end
end
function AsterUI.WriteReport(lines)
if type(writefile) ~= "function" then return nil end
local path = "AsterUI_SelfTest_" .. tostring(math.floor(os.clock() * 1000)) .. ".txt"
local ok = pcall(function()
writefile(path, table.concat(lines or {}, "\n"))
end)
return ok and path or nil
end
local function buildAvatarPreview(window, canvas, flags, options)
options = options or {}
local theme = window.Theme
local stage = make("Frame", {
Name = "OrbitStage",
Size = UDim2.new(1, 0, 1, -44),
Position = UDim2.fromOffset(0, 44),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ClipsDescendants = true,
ZIndex = 1,
}, canvas)
for i = 1, 8 do
make("Frame", {
Size = UDim2.new(0, 1, 1, 0),
Position = UDim2.fromScale(i / 9, 0),
BackgroundColor3 = theme.RingLine,
BackgroundTransparency = 0.55,
BorderSizePixel = 0,
ZIndex = 1,
}, stage)
end
for i = 1, 10 do
make("Frame", {
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.fromScale(0, i / 11),
BackgroundColor3 = theme.RingLine,
BackgroundTransparency = 0.55,
BorderSizePixel = 0,
ZIndex = 1,
}, stage)
end
local ringCenterX = 0.5
local ringCenterY = 0.54
local function ringOutline(sizePx, color, trans)
local ring = make("Frame", {
Size = UDim2.fromOffset(sizePx, sizePx),
Position = UDim2.new(ringCenterX, 0, ringCenterY, 0),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = 1,
}, stage)
corner(ring, 999)
stroke(ring, color, 1, trans)
return ring
end
ringOutline(356, theme.Corona, 0.78)
ringOutline(244, theme.Ion, 0.8)
local function makeTickRing(diameter, tickCount, colorA, colorB, nameAttr)
local holder = make("Frame", {
Name = nameAttr,
Size = UDim2.fromOffset(diameter, diameter),
Position = UDim2.new(ringCenterX, 0, ringCenterY, 0),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = 1,
}, stage)
local radius = diameter * 0.5 - 4
for i = 0, tickCount - 1 do
local angle = i * (360 / tickCount)
local rad = math.rad(angle)
local tick = make("Frame", {
Size = UDim2.fromOffset(i % 3 == 0 and 12 or 6, 2),
Position = UDim2.new(0.5, math.cos(rad) * radius, 0.5, math.sin(rad) * radius),
AnchorPoint = Vector2.new(0.5, 0.5),
Rotation = angle,
BackgroundColor3 = (i % 3 == 0 and colorB or colorA),
BackgroundTransparency = i % 3 == 0 and 0.15 or 0.5,
BorderSizePixel = 0,
ZIndex = 1,
}, holder)
corner(tick, 1)
end
return holder
end
local ringSpinner = makeTickRing(340, 36, theme.Corona, theme.Corona, "OuterTickRing")
local ringSpinner2 = makeTickRing(232, 24, theme.Ion, theme.Ion, "InnerTickRing")
local viewport = make("ViewportFrame", {
Name = "AvatarViewport",
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
Ambient = Color3.fromRGB(220, 218, 214),
LightColor = Color3.fromRGB(255, 244, 226),
ImageTransparency = 0,
ZIndex = 2,
}, stage)
local worldModel = nil
pcall(function() worldModel = Instance.new("WorldModel") end)
if not worldModel then worldModel = Instance.new("Model") end
worldModel.Name = "AvatarWorld"
worldModel.Parent = viewport
local camera = make("Camera", {
Name = "OrbitCamera",
FieldOfView = 48,
}, viewport)
viewport.CurrentCamera = camera
local statusLabel = make("TextLabel", {
Name = "StatusLabel",
Size = UDim2.new(1, -40, 0, 30),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Text = "等待角色数据...",
Font = Enum.Font.GothamBold,
TextSize = 14,
TextColor3 = theme.Muted,
Visible = false,
ZIndex = 5,
}, stage)
local dragLayer = make("TextButton", {
Name = "OrbitDragLayer",
Size = UDim2.new(1, -32, 1, -64),
Position = UDim2.new(0.5, 0, 1, -12),
AnchorPoint = Vector2.new(0.5, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "",
ZIndex = 3,
}, stage)
local bottomBar = make("Frame", {
Name = "TelemetryBar",
Size = UDim2.new(1, -32, 0, 24),
Position = UDim2.new(0.5, 0, 1, -10),
AnchorPoint = Vector2.new(0.5, 1),
BackgroundTransparency = 1,
ZIndex = 6,
}, stage)
make("TextLabel", {
Size = UDim2.fromScale(0.6, 1),
BackgroundTransparency = 1,
Text = "DRAG TO ORBIT // 拖拽旋转视角",
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.Code,
TextSize = 10,
TextColor3 = theme.Muted,
ZIndex = 6,
}, bottomBar)
local coordsLabel = make("TextLabel", {
Size = UDim2.fromScale(0.4, 1),
Position = UDim2.fromScale(0.6, 0),
BackgroundTransparency = 1,
Text = "RIG // READY",
TextXAlignment = Enum.TextXAlignment.Right,
Font = Enum.Font.Code,
TextSize = 10,
TextColor3 = theme.Ion,
ZIndex = 6,
}, bottomBar)
local boxGroup, cornersGroup, skeletonGroup, healthGroup, nameLabel, distLabel, tagLabel
if flags ~= nil then
boxGroup = make("Frame", {
Name = "EspBoxGroup",
Size = UDim2.fromScale(0.42, 0.7),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = 4,
}, stage)
cornersGroup = make("Frame", {
Name = "CornerBox",
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = 4,
}, boxGroup)
local function seg(size, pos, anchor)
return make("Frame", {
Size = size,
Position = pos,
AnchorPoint = anchor or Vector2.new(0, 0),
BackgroundColor3 = theme.Ion,
BorderSizePixel = 0,
ZIndex = 4,
}, cornersGroup)
end
local L, T = UDim.new(0, 22), UDim.new(0, 2.4)
seg(UDim2.new(L.Scale, L.Offset, T.Scale, T.Offset), UDim2.new(0, 0, 0, 0))
seg(UDim2.new(T.Scale, T.Offset, L.Scale, L.Offset), UDim2.new(0, 0, 0, 0))
seg(UDim2.new(L.Scale, L.Offset, T.Scale, T.Offset), UDim2.new(1, 0, 0, 0), Vector2.new(1, 0))
seg(UDim2.new(T.Scale, T.Offset, L.Scale, L.Offset), UDim2.new(1, 0, 0, 0), Vector2.new(1, 0))
seg(UDim2.new(L.Scale, L.Offset, T.Scale, T.Offset), UDim2.new(0, 0, 1, 0), Vector2.new(0, 1))
seg(UDim2.new(T.Scale, T.Offset, L.Scale, L.Offset), UDim2.new(0, 0, 1, 0), Vector2.new(0, 1))
seg(UDim2.new(L.Scale, L.Offset, T.Scale, T.Offset), UDim2.new(1, 0, 1, 0), Vector2.new(1, 1))
seg(UDim2.new(T.Scale, T.Offset, L.Scale, L.Offset), UDim2.new(1, 0, 1, 0), Vector2.new(1, 1))
skeletonGroup = make("Frame", {
Name = "SkeletonOverlay",
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = 4,
}, boxGroup)
make("Frame", { Size = UDim2.new(0, 2, 0.62, 0), Position = UDim2.fromScale(0.5, 0.48), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = theme.Ion, BorderSizePixel = 0, ZIndex = 4 }, skeletonGroup)
make("Frame", { Size = UDim2.new(0.56, 0, 0, 2), Position = UDim2.fromScale(0.5, 0.2), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = theme.Ion, BorderSizePixel = 0, ZIndex = 4 }, skeletonGroup)
make("Frame", { Size = UDim2.new(0, 2, 0.3, 0), Position = UDim2.fromScale(0.4, 0.82), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 12, BackgroundColor3 = theme.Ion, BorderSizePixel = 0, ZIndex = 4 }, skeletonGroup)
make("Frame", { Size = UDim2.new(0, 2, 0.3, 0), Position = UDim2.fromScale(0.6, 0.82), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = -12, BackgroundColor3 = theme.Ion, BorderSizePixel = 0, ZIndex = 4 }, skeletonGroup)
healthGroup = make("Frame", {
Name = "HealthOverlay",
Size = UDim2.new(0, 14, 1, 0),
Position = UDim2.new(0, -8, 0, 0),
AnchorPoint = Vector2.new(1, 0),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ZIndex = 4,
}, boxGroup)
make("Frame", { Size = UDim2.new(0, 4, 1, 0), Position = UDim2.new(1, 0, 0, 0), AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = Color3.fromRGB(14, 20, 24), BorderSizePixel = 0, ZIndex = 4 }, healthGroup)
make("Frame", { Size = UDim2.new(0, 4, 0.92, 0), Position = UDim2.new(1, 0, 1, 0), AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = theme.Ion, BorderSizePixel = 0, ZIndex = 4 }, healthGroup)
nameLabel = make("TextLabel", {
Name = "NameLabel",
Size = UDim2.fromOffset(200, 22),
Position = UDim2.new(0.5, 0, 0, -8),
AnchorPoint = Vector2.new(0.5, 1),
BackgroundTransparency = 1,
Text = "本地角色",
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = theme.Corona,
ZIndex = 4,
}, boxGroup)
distLabel = make("TextLabel", {
Name = "DistanceLabel",
Size = UDim2.fromOffset(200, 22),
Position = UDim2.new(0.5, 0, 1, 8),
AnchorPoint = Vector2.new(0.5, 0),
BackgroundTransparency = 1,
Text = "[ 克隆本体 ]",
Font = Enum.Font.Code,
TextSize = 11,
TextColor3 = theme.Ion,
ZIndex = 4,
}, boxGroup)
tagLabel = make("TextLabel", {
Name = "TagLabel",
Size = UDim2.fromOffset(200, 18),
Position = UDim2.new(0.5, 0, 1, -18),
AnchorPoint = Vector2.new(0.5, 1),
BackgroundTransparency = 1,
Text = options.TagText or "LOCAL",
Font = Enum.Font.Code,
TextSize = 10,
TextColor3 = theme.Muted,
ZIndex = 4,
}, boxGroup)
end
local currentClone = nil
local modelCenter = Vector3.new(0, 0, 0)
local modelHeight = 5.4
local modelWidth = 4
local cameraDistance = 10
local orbitAngle = 0.3
local autoOrbit = options.AutoOrbit ~= false
local orbitDragging = false
local lastDragX = 0
local ringAngle = 0
local function updateCamera()
local fov = camera.FieldOfView or 48
local radTan = math.tan(math.rad(fov * 0.5))
if radTan <= 0.01 then radTan = 0.4 end
cameraDistance = clamp((modelHeight / 0.72) / (2 * radTan), 4.5, 22)
local offset = Vector3.new(math.sin(orbitAngle) * cameraDistance, modelHeight * 0.03, -math.cos(orbitAngle) * cameraDistance)
pcall(function()
camera.CFrame = CFrame.lookAt(modelCenter + offset, modelCenter)
end)
end
local function stripUnsafe(root)
for _, child in ipairs(root:GetChildren()) do
if child:IsA("Script") or child:IsA("LocalScript") or child:IsA("ModuleScript") then
pcall(function() child:Destroy() end)
elseif child:IsA("Tool") then
pcall(function() child:Destroy() end)
else
if child:IsA("BasePart") then
pcall(function()
child.Anchored = true
child.CanCollide = false
child.CanTouch = false
child.LocalTransparencyModifier = 0
end)
end
stripUnsafe(child)
end
end
end
local function refreshModel()
if window.Destroyed or not canvas.Parent then return false end
local player = Players.LocalPlayer
local character = player and player.Character
if currentClone then
pcall(function() currentClone:Destroy() end)
currentClone = nil
end
if not character then
statusLabel.Text = "等待角色加载..."
statusLabel.Visible = true
viewport.Visible = false
coordsLabel.Text = "RIG // STANDBY"
return false
end
local ok, clone = pcall(function() return character:Clone() end)
if not ok or not clone then
statusLabel.Text = "角色尚未就绪，稍后自动重试"
statusLabel.Visible = true
viewport.Visible = false
return false
end
stripUnsafe(clone)
pcall(function() clone:PivotTo(CFrame.new(0, 0, 0)) end)
clone.Parent = worldModel
currentClone = clone
local okBox, boxCf, boxSize = pcall(function()
return clone:GetBoundingBox()
end)
if okBox and boxCf and boxSize then
modelCenter = boxCf.Position
modelHeight = math.max(1, boxSize.Y)
modelWidth = math.max(1, boxSize.X)
else
modelCenter = Vector3.new(0, 0, 0)
modelHeight = 5.4
end
updateCamera()
coordsLabel.Text = string.format("H // %.1f", modelHeight)
viewport.Visible = true
statusLabel.Visible = false
return true
end
local refreshFlags = nil
if flags ~= nil then
refreshFlags = function()
local master = flags.Master ~= false
if cornersGroup then cornersGroup.Visible = master and flags.Corners ~= false end
if nameLabel then nameLabel.Visible = master and flags.Name ~= false end
if healthGroup then healthGroup.Visible = master and flags.Health ~= false end
if distLabel then distLabel.Visible = master and flags.Distance ~= false end
if skeletonGroup then skeletonGroup.Visible = master and flags.Skeleton ~= false end
if tagLabel then tagLabel.Visible = master and flags.Players ~= false end
end
refreshFlags()
end
refreshModel()
updateCamera()
task.delay(0.8, function()
if not currentClone and not window.Destroyed then
refreshModel()
end
end)
local player = Players.LocalPlayer
if player and getSignal(player, "CharacterAdded") then
window:Connect(getSignal(player, "CharacterAdded"), function()
task.defer(function()
if not window.Destroyed then
task.delay(0.3, function()
if not window.Destroyed then refreshModel() end
end)
end
end)
end)
end
window:Connect(getSignal(dragLayer, "InputBegan"), function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 then
orbitDragging = true
lastDragX = input.Position.X
end
end)
window:Connect(getSignal(UserInputService, "InputChanged"), function(input)
if orbitDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
local dx = input.Position.X - lastDragX
lastDragX = input.Position.X
orbitAngle = orbitAngle + dx * 0.012
updateCamera()
end
end)
window:Connect(getSignal(UserInputService, "InputEnded"), function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 then
orbitDragging = false
end
end)
if RunService and getSignal(RunService, "RenderStepped") then
window:Connect(getSignal(RunService, "RenderStepped"), function(dt)
if window.Destroyed or not canvas.Parent or window.Visible == false then return end
dt = tonumber(dt) or 0.016
if autoOrbit and not orbitDragging then
orbitAngle = (orbitAngle + dt * 0.42) % (math.pi * 2)
updateCamera()
end
ringAngle = (ringAngle + dt * 12) % 360
ringSpinner.Rotation = ringAngle
ringSpinner2.Rotation = (-ringAngle * 1.4) % 360
end)
end
return {
Viewport = viewport,
WorldModel = worldModel,
Camera = camera,
Stage = stage,
RingSpinner = ringSpinner,
RingSpinner2 = ringSpinner2,
BoxGroup = boxGroup,
DragLayer = dragLayer,
RefreshModel = refreshModel,
RefreshFlags = refreshFlags,
ToggleAutoOrbit = function()
autoOrbit = not autoOrbit
return autoOrbit
end,
IsAutoOrbit = function() return autoOrbit end,
SetOrbitAngle = function(angle)
orbitAngle = tonumber(angle) or 0
updateCamera()
end,
GetOrbitAngle = function() return orbitAngle end,
GetClone = function() return currentClone end,
}
end
function AsterUI.Demo(options)
options = options or {}
local window = AsterUI.Create({
Name = options.Name or "Aster",
Width = options.Width or 940,
Height = options.Height or 660,
Theme = options.Theme,
ToggleKey = options.ToggleKey,
OnConfigChange = options.OnConfigChange,
})
local tab1 = window:Tab("视觉", { Icon = "eye" })
local espSection = tab1:Section("角色透视", { Side = "Left" })
local flags = {
Master = true, Players = true, NPC = true, Corners = true, Name = true,
Health = true, Distance = true, Occlusion = true, Outline = true, Skeleton = true,
}
local refreshFlags
espSection:Toggle("ESP", true, function(v) flags.Master = v; if refreshFlags then refreshFlags() end end, { Key = "espMaster" })
espSection:Toggle("玩家", true, function(v) flags.Players = v; if refreshFlags then refreshFlags() end end, { Key = "espPlayers" })
espSection:Toggle("NPC / 僵尸", true, function(v) flags.NPC = v end, { Key = "espNpc" })
espSection:Toggle("四角方框", true, function(v) flags.Corners = v; if refreshFlags then refreshFlags() end end, { Key = "espCorners" })
espSection:Toggle("名称", true, function(v) flags.Name = v; if refreshFlags then refreshFlags() end end, { Key = "espName" })
espSection:Toggle("血条", true, function(v) flags.Health = v; if refreshFlags then refreshFlags() end end, { Key = "espHealth" })
espSection:Toggle("距离", true, function(v) flags.Distance = v; if refreshFlags then refreshFlags() end end, { Key = "espDistance" })
espSection:Toggle("掩体判断", false, function(v) flags.Occlusion = v end, { Key = "espOcclusion" })
espSection:Toggle("角色描边", true, function(v) flags.Outline = v end, { Key = "espOutline" })
espSection:Toggle("骨骼", true, function(v) flags.Skeleton = v; if refreshFlags then refreshFlags() end end, { Key = "espSkeleton" })
local menuSection = tab1:Section("菜单设置", { Side = "Left" })
menuSection:Keybind("菜单显隐快捷键", options.ToggleKey or Enum.KeyCode.RightShift, nil, { Key = "menuToggleKey" })
menuSection:Label("默认 RightShift 显隐，/ 打开指令面板；文本框输入时不误触。")
local previewObj = tab1:SetPreview("本体轨道观测舱", function(canvas)
local data = buildAvatarPreview(window, canvas, flags, { TagText = "LOCAL CORE" })
refreshFlags = data.RefreshFlags
return data
end)
window.PreviewRef = {
Panel = previewObj.Panel,
Canvas = previewObj.Canvas,
Viewport = previewObj.PreviewData and previewObj.PreviewData.Viewport or nil,
RefreshModel = previewObj.Refresh,
OrbitButton = previewObj.OrbitButton,
RefreshButton = previewObj.RefreshButton,
Flags = flags,
PreviewData = previewObj.PreviewData,
}
local tab2 = window:Tab("示例页2", { Icon = "sliders" })
local ex1 = tab2:Section("示例分类一", { Side = "Left" })
ex1:Toggle("示例开关A", true, nil, { Key = "exToggleA" })
ex1:Toggle("示例开关B", false, nil, { Key = "exToggleB" })
ex1:Slider("示例滑块", 0, 100, 40, nil, { Step = 1, Key = "exSlider" })
ex1:Button("示例按钮", function() window:Notify("示例按钮已触发") end)
local ex2 = tab2:Section("示例分类二", { Side = "Right" })
ex2:Dropdown("示例下拉", { "选项A", "选项B", "选项C" }, "选项A", nil, { Key = "exDropdown" })
ex2:Keybind("示例按键", Enum.KeyCode.Q, nil, { Key = "exKeybind" })
ex2:TextBox("示例输入", "", nil, { Key = "exText", Placeholder = "输入示例文本" })
ex2:Slider("示例数值", 0, 10, 5, nil, { Step = 1, Key = "exNumber" })
local tab3 = window:Tab("示例页3", { Icon = "compass" })
local ex3 = tab3:Section("示例分类三", { Side = "Left" })
ex3:Toggle("示例开关D", true, nil, { Key = "exToggleD" })
ex3:Slider("示例比例", 0, 50, 15, nil, { Step = 1, Key = "exRatio" })
tab3:SetPreview("示例轨道预览", function(canvas)
return buildAvatarPreview(window, canvas, nil, { AutoOrbit = true })
end)
local tab4 = window:Tab("示例页4", { Icon = "shield" })
tab4:Section("示例分类四", { Side = "Left" }):Button("示例按钮A", function() window:Notify("示例页4") end)
tab4:Section("示例分类五", { Side = "Right" }):Dropdown("示例模式", { "模式一", "模式二" }, "模式一")
local tab5 = window:Tab("示例页5", { Icon = "gem" })
tab5:Section("示例分类六", { Side = "Left" }):Toggle("示例开关E", false, nil, { Key = "exToggleE" })
return window
end
AsterUI.Window = nil
local noAutoRun = false
if type(getgenv) == "function" then
pcall(function()
noAutoRun = getgenv().ASTER_NO_AUTORUN == true
end)
end
if type(_G) == "table" and rawget(_G, "ASTER_NO_AUTORUN") == true then
noAutoRun = true
end
if not noAutoRun then
local oldInstances = {}
if type(getgenv) == "function" then
pcall(function()
local old = getgenv().AsterUI
if type(old) == "table" then table.insert(oldInstances, old) end
end)
end
if type(_G) == "table" then
pcall(function()
local old = rawget(_G, "AsterUI")
if type(old) == "table" then table.insert(oldInstances, old) end
end)
end
for _, old in ipairs(oldInstances) do
if old ~= AsterUI and type(old.DestroyAll) == "function" then
pcall(function() old.DestroyAll() end)
end
end
local containersToClean = {}
local mainContainer = chooseContainer()
if mainContainer then table.insert(containersToClean, mainContainer) end
local pg = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
if pg and pg ~= mainContainer then table.insert(containersToClean, pg) end
for _, c in ipairs(containersToClean) do
for _, child in ipairs(c:GetChildren()) do
if child:IsA("ScreenGui") and (child.Name == "AsterEclipseUI" or child.Name == "AsterNativeUI") then
pcall(function() child:Destroy() end)
end
end
end
end
if type(getgenv) == "function" then
pcall(function()
getgenv().AsterUI = AsterUI
getgenv().NativeUI = AsterUI
end)
end
if type(_G) == "table" then
pcall(function()
_G.AsterUI = AsterUI
_G.NativeUI = AsterUI
end)
end
if not noAutoRun then
AsterUI.DestroyAll()
AsterUI.Window = AsterUI.Demo({ Name = "Aster", Width = 940, Height = 660 })
AsterUI.Window:Notify("Aster ECLIPSE 已加载 · " .. keyName(AsterUI.Window:Get("menuToggleKey")) .. " 显隐 · / 指令")
end
return AsterUI
