-- Place 83200528182906 · Aster NativeUI ECLIPSE · RightShift / F8 stop / End unload
-- Maintained sources: Place_83200528182906-analysis/practical/README.md (Aster edition)
local AsterUI = (function()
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
local noAutoRun = true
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
if not noAutoRun then
AsterUI.DestroyAll()
AsterUI.Window = AsterUI.Demo({ Name = "Aster", Width = 940, Height = 660 })
AsterUI.Window:Notify("Aster ECLIPSE 已加载 · " .. keyName(AsterUI.Window:Get("menuToggleKey")) .. " 显隐 · / 指令")
end
return AsterUI

end)()
local MakeAsterLibrary = (function()
-- Aster NativeUI ⇄ Obsidian 风格 Library API 适配层。
-- 把 ui.luau 里已有的 AddTab / AddLeftGroupbox / AddToggle / AddSlider / AddDropdown /
-- AddInput / AddLabel / AddButton / AddKeyPicker / Notify / KeybindFrame / OnUnload
-- 完整映射到 Aster 原生控件，游戏功能逻辑保持不变。
return function(AsterUI)
    local UserInputService = game:GetService("UserInputService")

    local function getSignal(object, name)
        if object == nil then return nil end
        local ok, signal = pcall(function() return object[name] end)
        if ok and signal ~= nil then return signal end
        return nil
    end

    local function keyName(value)
        if value == nil then return "None" end
        local ok, name = pcall(function() return value.Name end)
        if ok and type(name) == "string" then return name end
        local text = tostring(value)
        return string.match(text, "%.([%w_]+)$") or text
    end

    local function keyCodeFromName(value)
        if type(value) ~= "string" then return value end
        if value == "" or value == "None" then return nil end
        local ok, code = pcall(function() return Enum.KeyCode[value] end)
        if ok and code ~= nil then return code end
        return nil
    end

    local TAB_ICONS = {
        ["视觉"] = "eye",
        ["瞄准"] = "crosshair",
        ["枪械"] = "sliders",
        ["移动与能力"] = "compass",
        ["载具"] = "user",
        ["攻击"] = "shield",
        ["自动化"] = "sliders",
        ["设置"] = "gem",
    }

    return function(mount, queue, canToggle, capture)
        local library = { Unloaded = false }
        local window = nil
        local windowObject = nil
        local unloadCallbacks = {}
        local entries = {}
        local pickers = {}
        local panel = nil
        local visibleCache = true

        setmetatable(library, {
            __index = function(_, key)
                if key == "Toggled" then
                    if window == nil then return false end
                    local ok, value = pcall(function() return window:IsVisible() end)
                    if ok then return value == true end
                    return visibleCache == true
                end
                return nil
            end,
        })

        local function notifyError(message)
            if window == nil then return end
            pcall(function() window:Notify(tostring(message or "界面回调错误"), 4) end)
        end

        local function invokeChanged(entry, value)
            if entry == nil or type(entry.changed) ~= "function" then return end
            local ok, message = pcall(entry.changed, value)
            if not ok then notifyError(message) end
        end

        function library:Notify(text, duration)
            if window == nil then return end
            pcall(function() window:Notify(tostring(text or ""), tonumber(duration) or 3) end)
        end

        function library:OnUnload(callback)
            if type(callback) == "function" then
                table.insert(unloadCallbacks, callback)
            end
            return self
        end

        function library:Unload()
            if self.Unloaded then return end
            self.Unloaded = true
            local pending = unloadCallbacks
            unloadCallbacks = {}
            for _, callback in ipairs(pending) do
                pcall(callback)
            end
            if window ~= nil and not window.Destroyed then
                pcall(window.Destroy, window)
            end
        end

        function library:_BuildKeybindPanel()
            local theme = window.Theme
            local frame = Instance.new("Frame")
            frame.Name = "AsterKeybindPanel"
            frame.Size = UDim2.fromOffset(232, 66)
            frame.Position = UDim2.fromOffset(14, 14)
            frame.BackgroundColor3 = theme.Obsidian
            frame.BackgroundTransparency = 0.06
            frame.BorderSizePixel = 0
            frame.Visible = false
            frame.ZIndex = 500
            pcall(function()
                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 10)
                corner.Parent = frame
                local outline = Instance.new("UIStroke")
                outline.Color = theme.Corona
                outline.Thickness = 1
                outline.Transparency = 0.4
                outline.Parent = frame
            end)
            local title = Instance.new("TextLabel")
            title.Name = "PanelTitle"
            title.Size = UDim2.new(1, -20, 0, 24)
            title.Position = UDim2.fromOffset(12, 6)
            title.BackgroundTransparency = 1
            title.Font = Enum.Font.GothamBold
            title.TextSize = 12
            title.TextColor3 = theme.Corona
            title.TextXAlignment = Enum.TextXAlignment.Left
            title.Text = "KEYBINDS // 快捷键"
            title.ZIndex = 501
            title.Parent = frame

            local list = Instance.new("Frame")
            list.Name = "PanelList"
            list.Size = UDim2.new(1, -16, 0, 30)
            list.Position = UDim2.fromOffset(8, 32)
            list.BackgroundTransparency = 1
            list.BorderSizePixel = 0
            list.ZIndex = 501
            list.Parent = frame
            pcall(function()
                local layout = Instance.new("UIListLayout")
                layout.Padding = UDim.new(0, 4)
                layout.SortOrder = Enum.SortOrder.LayoutOrder
                layout.Parent = list
            end)
            frame.Parent = window.Screen

            local dragging = false
            local startMouse = { X = 0, Y = 0 }
            local startOffset = { X = 0, Y = 0 }
            window:Connect(getSignal(frame, "InputBegan"), function(input)
                if input ~= nil and input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = true
                    startMouse.X = input.Position.X
                    startMouse.Y = input.Position.Y
                    startOffset.X = frame.Position.X.Offset
                    startOffset.Y = frame.Position.Y.Offset
                end
            end)
            window:Connect(getSignal(UserInputService, "InputChanged"), function(input)
                if dragging and input ~= nil and input.UserInputType == Enum.UserInputType.MouseMovement then
                    local dx = input.Position.X - startMouse.X
                    local dy = input.Position.Y - startMouse.Y
                    frame.Position = UDim2.fromOffset(math.max(0, startOffset.X + dx), math.max(0, startOffset.Y + dy))
                end
            end)
            window:Connect(getSignal(UserInputService, "InputEnded"), function(input)
                if input ~= nil and input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging = false
                end
            end)
            return frame
        end

        function library:UpdateKeybindFrame()
            if panel == nil or window == nil then return end
            local list = panel:FindFirstChild("PanelList")
            if list == nil then return end
            for _, child in ipairs(list:GetChildren()) do
                if child:IsA("TextLabel") then
                    child:Destroy()
                end
            end
            local count = 0
            for _, picker in ipairs(pickers) do
                count += 1
                local row = Instance.new("TextLabel")
                row.Name = "KeybindRow"
                row.Size = UDim2.new(1, 0, 0, 24)
                row.BackgroundTransparency = 1
                row.Font = Enum.Font.Gotham
                row.TextSize = 12
                row.TextColor3 = picker.Toggled and window.Theme.Corona or window.Theme.Text
                row.TextXAlignment = Enum.TextXAlignment.Left
                row.Text = string.format("[%s] %s · %s", keyName(window:Get(picker.StorageKey)), picker.Text, picker.Toggled and "开" or "关")
                row.LayoutOrder = count
                row.ZIndex = 502
                row.Parent = list
            end
            local rows = math.max(1, count)
            list.Size = UDim2.new(1, -16, 0, rows * 28)
            panel.Size = UDim2.fromOffset(232, 32 + rows * 28 + 10)
        end

        local function onHotkey(input, gameProcessed)
            if gameProcessed or input == nil or window == nil or window.Destroyed then return end
            if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
            if window.ActiveKeybindCapture ~= nil then return end
            local focused = nil
            pcall(function() focused = UserInputService:GetFocusedTextBox() end)
            if focused ~= nil then return end
            local code = input.KeyCode
            if code == nil or code == window:Get("menuToggleKey") then return end
            for _, picker in ipairs(pickers) do
                if picker.SyncToggleState and window:Get(picker.StorageKey) == code then
                    picker.Toggled = not picker.Toggled
                    pcall(function() picker.Parent:SetValue(picker.Toggled) end)
                    pcall(function() picker:Update() end)
                end
            end
        end

        local function registerControl(key, object)
            local entry = { object = object, kind = object.Kind, changed = nil }
            entries[key] = entry
            function object:OnChanged(callback)
                entry.changed = callback
            end
            window:Bind(key, function(value)
                object.Value = value
            end)
            window:On(key, function(value)
                object.Value = value
                invokeChanged(entry, value)
            end)
            return entry
        end

        local function buildToggle(category, id, info)
            info = info or {}
            local text = tostring(info.Text or id)
            local key = "A832_" .. tostring(id)
            local defaultValue = info.Default == true
            category:Toggle(text, defaultValue, nil, { Key = key })
            local addons = {}
            local object = {
                Kind = "Toggle",
                Type = "Toggle",
                Text = text,
                Value = defaultValue,
                Key = key,
                Disabled = false,
                Visible = true,
                Addons = addons,
            }
            function object:SetValue(value)
                window:Set(key, value == true)
            end
            function object:AddKeyPicker(pickerId, pickerInfo)
                pickerInfo = pickerInfo or {}
                local storageKey = "A832_" .. tostring(pickerId)
                local defaultKey = keyCodeFromName(pickerInfo.Default)
                category:Keybind("快捷键 · " .. tostring(pickerInfo.Text or text), defaultKey, nil, { Key = storageKey })
                local picker = {
                    Type = "KeyPicker",
                    Text = tostring(pickerInfo.Text or text),
                    Value = defaultKey,
                    StorageKey = storageKey,
                    Parent = object,
                    SyncToggleState = pickerInfo.SyncToggleState == true,
                    Mode = pickerInfo.Mode or "Toggle",
                    Toggled = defaultValue == true,
                }
                function picker:Update()
                    pcall(function() library:UpdateKeybindFrame() end)
                end
                table.insert(pickers, picker)
                table.insert(addons, picker)
                window:On(storageKey, function(value)
                    picker.Value = value
                    pcall(function() picker:Update() end)
                end)
                return self
            end
            registerControl(key, object)
            window:On(key, function(value)
                for _, addon in ipairs(addons) do
                    if addon.SyncToggleState then
                        addon.Toggled = value == true
                        pcall(function() addon:Update() end)
                    end
                end
            end)
            return object
        end

        local function buildSlider(category, id, info)
            info = info or {}
            local text = tostring(info.Text or id)
            local key = "A832_" .. tostring(id)
            local low = tonumber(info.Min) or 0
            local high = tonumber(info.Max) or 100
            local rounding = math.clamp(math.floor(tonumber(info.Rounding) or 0), 0, 4)
            local step = rounding <= 0 and 1 or (10 ^ -rounding)
            local defaultValue = tonumber(info.Default) or low
            category:Slider(text, low, high, defaultValue, nil, { Key = key, Step = step, Decimals = rounding })
            local object = {
                Kind = "Slider",
                Type = "Slider",
                Text = text,
                Value = defaultValue,
                Key = key,
                Disabled = false,
                Visible = true,
            }
            function object:SetValue(value)
                local num = tonumber(value)
                if num == nil then return end
                window:Set(key, math.clamp(num, low, high))
            end
            registerControl(key, object)
            return object
        end

        local function buildDropdown(category, id, info)
            info = info or {}
            local text = tostring(info.Text or id)
            local key = "A832_" .. tostring(id)
            local values = {}
            for index, value in ipairs(info.Values or {}) do values[index] = value end
            local default = info.Default
            if type(default) == "number" then default = values[default] end
            local ctl = category:Dropdown(text, values, default, nil, { Key = key, Placeholder = "未选择" })
            local object = {
                Kind = "Dropdown",
                Type = "Dropdown",
                Text = text,
                Value = default,
                Key = key,
                Values = values,
                Disabled = false,
                Visible = true,
            }
            function object:SetValue(value)
                if value == nil then
                    window:Set(key, nil)
                elseif table.find(values, value) then
                    window:Set(key, value)
                else
                    -- 与 Obsidian 一致：无效值不改写，仍触发一次回调让调用方回读
                    local entry = entries[key]
                    invokeChanged(entry, object.Value)
                end
            end
            function object:SetValues(newValues)
                values = {}
                for index, value in ipairs(newValues or {}) do values[index] = value end
                object.Values = values
                if type(ctl.SetItems) == "function" then
                    pcall(ctl.SetItems, ctl, values)
                end
            end
            registerControl(key, object)
            return object
        end

        local function buildInput(category, id, info)
            info = info or {}
            local text = tostring(info.Text or id)
            local key = "A832_" .. tostring(id)
            local defaultValue = tostring(info.Default or "")
            category:TextBox(text, defaultValue, nil, {
                Key = key,
                Placeholder = info.Placeholder or "输入后回车确认",
                Finished = info.Finished == true,
                CommitOnBlur = info.CommitOnBlur == true,
            })
            local object = {
                Kind = "Input",
                Type = "Input",
                Text = text,
                Value = defaultValue,
                Key = key,
                Disabled = false,
                Visible = true,
            }
            function object:SetValue(value)
                window:Set(key, tostring(value or ""))
            end
            registerControl(key, object)
            return object
        end

        local function buildLabel(category, text)
            local label = category:Label(tostring(text or ""), { AutoHeight = true })
            local object = { Kind = "Label", Text = tostring(text or ""), Label = label }
            function object:SetText(value)
                local textValue = tostring(value or "")
                self.Text = textValue
                if type(label.SetText) == "function" then
                    label:SetText(textValue)
                end
            end
            return object
        end

        local function makeGroupbox(asterTab, name, side)
            local category = asterTab:Category(tostring(name or "分类"), { Side = side })
            local box = {}
            function box:AddToggle(id, info) return buildToggle(category, id, info) end
            function box:AddSlider(id, info) return buildSlider(category, id, info) end
            function box:AddDropdown(id, info) return buildDropdown(category, id, info) end
            function box:AddInput(id, info) return buildInput(category, id, info) end
            function box:AddLabel(text) return buildLabel(category, text) end
            function box:AddButton(info)
                info = info or {}
                local label = tostring(info.Text or "按钮")
                local callback = info.Func
                category:Button(label, function()
                    if type(callback) ~= "function" then return end
                    local ok, message = pcall(callback)
                    if not ok then notifyError(message) end
                end)
            end
            return box
        end

        function library:CreateWindow(options)
            options = options or {}
            local toggleKey = self.ToggleKeybind or Enum.KeyCode.RightShift
            window = AsterUI.Create({
                Name = options.Title or "Aster",
                ToggleKey = toggleKey,
                Width = 940,
                Height = 660,
            })
            visibleCache = true
            local rawSetVisible = window.SetVisible
            if type(rawSetVisible) == "function" then
                window.SetVisible = function(self, value, ...)
                    visibleCache = value ~= false
                    return rawSetVisible(self, value, ...)
                end
            end
            window:OnCleanup(function()
                visibleCache = false
                if not library.Unloaded then
                    library.Unloaded = true
                    local pending = unloadCallbacks
                    unloadCallbacks = {}
                    for _, callback in ipairs(pending) do
                        pcall(callback)
                    end
                end
            end)
            window.OnConfigChange = function(_, configName)
                for key, entry in pairs(entries) do
                    if entry.kind ~= "Keybind" and type(entry.changed) == "function" then
                        local current = window:Get(key)
                        if current ~= nil then
                            entry.object.Value = current
                            invokeChanged(entry, current)
                        end
                    end
                end
                pcall(function() library:UpdateKeybindFrame() end)
            end
            if type(mount) == "function" then
                pcall(mount, window.Screen)
            end
            window:Connect(getSignal(UserInputService, "InputBegan"), onHotkey)
            panel = self:_BuildKeybindPanel()
            self.KeybindFrame = panel
            windowObject = {}
            function windowObject:AddTab(name)
                local tabName = tostring(name or "Tab")
                local asterTab = window:Tab(tabName, {
                    Icon = TAB_ICONS[tabName] or "gem",
                })
                local tab = {}
                function tab:AddLeftGroupbox(title) return makeGroupbox(asterTab, title, "Left") end
                function tab:AddRightGroupbox(title) return makeGroupbox(asterTab, title, "Right") end
                return tab
            end
            return windowObject
        end

        if type(capture) == "function" then
            pcall(capture, library)
        end
        return library
    end
end

end)()(AsterUI)

local Core = (function()
local Core = {}
function Core.finite(v) return type(v) == "number" and v == v and math.abs(v) < math.huge end
function Core.vector(v) return typeof(v) == "Vector3" and Core.finite(v.X) and Core.finite(v.Y) and Core.finite(v.Z) end
function Core.makeLedger()
    local ledger = {Groups = {}}
    function ledger:restore(group)
        local failed = {}
        for i = #(self.Groups[group] or {}), 1, -1 do
            local entry = self.Groups[group][i]
            local ok = pcall(function()
                if entry.Object[entry.Key] == entry.Value then entry.Object[entry.Key] = entry.Original end
            end)
            if not ok then failed[#failed + 1] = entry end
        end
        self.Groups[group] = #failed > 0 and failed or nil
        return #failed == 0
    end
    function ledger:set(group, object: any, key, value)
        assert(object ~= nil, "无效修改对象")
        local entry = {Object=object,Key=key,Original=object[key],Value=value}
        self.Groups[group] = self.Groups[group] or {}
        self.Groups[group][#self.Groups[group]+1] = entry
        object[key] = value
        assert(object[key] == value, "属性写入回读失败：" .. tostring(key))
        return entry
    end
    function ledger:owned(group)
        for _, entry in ipairs(self.Groups[group] or {}) do
            if entry.Object[entry.Key] ~= entry.Value then return false end
        end
        return true
    end
    return ledger
end
function Core.weapon(base, settings)
    assert(type(base) == "table", "枪械定义不可用")
    local result = table.clone(base)
    if settings.fullAuto then result.Mode = "Auto" end
    if Core.finite(base.FireRate) then result.FireRate = math.clamp(base.FireRate * settings.rateScale, 0.25, 40) end
    if Core.finite(base.ReloadTime) then
        local reload = math.max(0.15, base.ReloadTime / settings.reloadScale)
        if settings.infiniteAmmo then reload = math.min(reload, 0.2) end
        result.ReloadTime = reload
    end
    local spreadScale, recoilScale = settings.spreadScale, settings.recoilScale
    if settings.zeroGunSway then spreadScale, recoilScale = 0, 0 end
    for field, names in pairs({Spread={"Min","Max","PerShot"},Recoil={"Pitch","Yaw","Max","Shake"}}) do
        if type(base[field]) == "table" then
            local data = table.clone(base[field])
            local scale = field == "Spread" and spreadScale or recoilScale
            for _, name in ipairs(names) do if Core.finite(data[name]) then data[name] *= scale end end
            result[field] = data
        end
    end
    -- Extended private modifiers (#32/#33). Only scale fields that exist.
    local damageScale = tonumber(settings.weaponDamageScale) or 1
    local headScale = tonumber(settings.weaponHeadScale) or 1
    local pierce = tonumber(settings.weaponPierce) or 0
    local projectileScale = tonumber(settings.weaponProjectileScale) or 1
    local pelletScale = tonumber(settings.weaponPelletScale) or 1
    local rangeScale = tonumber(settings.weaponRangeScale) or 1
    if Core.finite(base.Damage) and damageScale ~= 1 then result.Damage = base.Damage * damageScale end
    if Core.finite(base.Head) and headScale ~= 1 then result.Head = base.Head * headScale end
    if Core.finite(base.Range) and rangeScale ~= 1 then result.Range = base.Range * rangeScale end
    if type(base.Projectile) == "table" and (projectileScale ~= 1 or pierce > 0 or rangeScale ~= 1) then
        local projectile = table.clone(base.Projectile)
        if Core.finite(projectile.Speed) and projectileScale ~= 1 then
            projectile.Speed = math.clamp(projectile.Speed * projectileScale, 1, 20000)
        end
        if Core.finite(projectile.Range) and rangeScale ~= 1 then
            projectile.Range = math.max(1, projectile.Range * rangeScale)
        end
        if type(projectile.Penetration) == "table" and pierce > 0 then
            local penetration = table.clone(projectile.Penetration)
            if Core.finite(penetration.Walls) then penetration.Walls = math.max(0, penetration.Walls + pierce) end
            if Core.finite(penetration.Depth) then penetration.Depth = math.max(0, penetration.Depth + pierce) end
            projectile.Penetration = penetration
        end
        result.Projectile = projectile
    end
    if type(base.Pellets) == "table" and pelletScale ~= 1 then
        local pellets = table.clone(base.Pellets)
        if Core.finite(pellets.Count) then
            pellets.Count = math.clamp(math.floor(pellets.Count * pelletScale + 0.5), 1, 100)
        end
        result.Pellets = pellets
    end
    if settings.zeroGunSway then
        for _, field in ipairs({"Kick","Shake","Sway"}) do
            if type(base[field]) == "table" then
                local data = table.clone(base[field])
                for key, value in pairs(data) do if Core.finite(value) then data[key] = 0 end end
                result[field] = data
            elseif Core.finite(base[field]) then
                result[field] = 0
            end
        end
    end
    return result
end
function Core.fists(base, scale)
    assert(type(base)=="table" and base.Item=="Fists","拳头定义布局不匹配")
    assert(Core.finite(scale) and scale>=1 and scale<=4,"拳头范围倍率必须为 1–4")
    if scale==1 then return base end
    local function spec(source)
        assert(type(source)=="table" and not source.Circle and not source.Slash,"拳头动作布局不匹配")
        local box=source.Hitbox
        assert(type(box)=="table" and Core.vector(box.Size) and typeof(box.Offset)=="CFrame","拳头命中框布局不匹配")
        assert(box.Size.X>0 and box.Size.Y>0 and box.Size.Z>0 and Core.vector(box.Offset.Position),"拳头命中框参数无效")
        local copy,hitbox=table.clone(source),table.clone(box)
        hitbox.Size=Vector3.new(box.Size.X*scale,box.Size.Y,box.Size.Z*scale)
        hitbox.Offset=box.Offset+Vector3.new(0,0,box.Offset.Position.Z*(scale-1))
        copy.Hitbox=table.freeze(hitbox)
        return table.freeze(copy)
    end
    assert(type(base.Swings)=="table" and #base.Swings>0,"拳头连击布局不匹配")
    local result,swings=table.clone(base),{}
    for i,move in ipairs(base.Swings) do swings[i]=spec(move) end
    result.Swings=table.freeze(swings)
    result.Light=spec(base.Light)
    result.Heavy=spec(base.Heavy)
    result.Stomp=spec(base.Stomp)
    return table.freeze(result)
end
function Core.fistTiming(base,options)
    assert(type(base)=="table" and base.Item=="Fists" and type(base.Light)=="table" and type(base.Swings)=="table" and type(base.Heavy)=="table","拳速定义布局不匹配")
    local interval,action,recovery=options.Interval,options.Action,options.Recovery
    assert(Core.finite(interval) and interval>=1 and interval<=3,"连击间隔倍率必须为 1–3")
    assert(Core.finite(action) and action>=1 and action<=3,"拳头动作倍率必须为 1–3")
    assert(Core.finite(recovery) and recovery>=0.25 and recovery<=1,"收招保留比例必须为 0.25–1")
    if interval==1 and action==1 and recovery==1 then return base end
    local function timing(source,field,scale)
        local value=source[field]
        assert(Core.finite(value) and value>=0,"拳速时间字段无效："..field)
        return value*scale
    end
    local result,light,swings=table.clone(base),table.clone(base.Light),{}
    local lastEnd=0
    for i,source in ipairs(base.Swings) do
        local copy=table.clone(source)
        copy.HitTime=timing(source,"HitTime",1/action)
        local window=timing(source,"HitWindow",1)
        copy.Busy=action==1 and recovery==1 and timing(source,"Busy",1) or math.max(timing(source,"Busy",recovery/action),copy.HitTime+window)
        copy.ClipSpeed=timing(source,"ClipSpeed",action)
        for _,field in ipairs({"TrailFrom","TrailTo","WhooshAt"}) do if source[field]~=nil then copy[field]=timing(source,field,1/action) end end
        if source.Last or i==#base.Swings then lastEnd=math.max(lastEnd,copy.HitTime+window) end
        swings[i]=table.freeze(copy)
    end
    assert(#swings>0,"拳速连击为空")
    light.Interval=timing(base.Light,"Interval",1/interval)
    light.Active=timing(base.Light,"Active",recovery/action)
    light.Rest=math.max(timing(base.Light,"Rest",recovery),lastEnd)
    if base.Light.Whiff~=nil then light.Whiff=timing(base.Light,"Whiff",recovery) end
    result.Light=table.freeze(light);result.Swings=table.freeze(swings)
    if base.Whiff~=nil then result.Whiff=timing(base,"Whiff",recovery) end
    if action~=1 or recovery~=1 then
        local heavy=table.clone(base.Heavy)
        heavy.HitTime=timing(base.Heavy,"HitTime",1/action)
        heavy.Duration=math.max(timing(base.Heavy,"Duration",recovery/action),heavy.HitTime+timing(base.Heavy,"HitWindow",1))
        heavy.ClipSpeed=(base.Heavy.ClipSpeed or 1)*action
        for _,field in ipairs({"TrailFrom","TrailTo","WhooshAt"}) do if base.Heavy[field]~=nil then heavy[field]=timing(base.Heavy,field,1/action) end end
        result.Heavy=table.freeze(heavy)
    end
    -- Keep native hit windows, cooldowns, damage, stamina, stun and stomp.
    return table.freeze(result)
end
function Core.fistSettings(settings)
    assert(Core.finite(settings.fistInterval) and settings.fistInterval>=1 and settings.fistInterval<=3,"连击间隔倍率必须为 1–3")
    assert(Core.finite(settings.fistAction) and settings.fistAction>=1 and settings.fistAction<=3,"拳头动作倍率必须为 1–3")
    assert(Core.finite(settings.fistRecovery) and settings.fistRecovery>=0.25 and settings.fistRecovery<=1,"收招保留比例必须为 0.25–1")
end
Core.meleeItems=table.freeze({BaseballBat=true,CandyCane=true,Baton=true,IceBrassKnuckles=true,SupeSlayer=true,Shield=true,Crowbar=true,Knife=true})
function Core.melee(base,scale)
    assert(type(base)=="table" and Core.meleeItems[base.Item] and base.Effects=="Melee","近战武器定义布局不匹配")
    assert(Core.finite(scale) and scale>=1 and scale<=4,"近战武器范围倍率必须为 1–4")
    local cuts={}
    if scale==1 then return base,cuts end
    local function box(source)
        assert(type(source)=="table" and Core.vector(source.Size) and typeof(source.Offset)=="CFrame","近战命中框布局不匹配")
        assert(source.Size.X>0 and source.Size.Y>0 and source.Size.Z>0 and Core.vector(source.Offset.Position),"近战命中框参数无效")
        local copy=table.clone(source)
        copy.Size=Vector3.new(source.Size.X*scale,source.Size.Y,source.Size.Z*scale)
        local at=source.Offset.Position
        copy.Offset=source.Offset+Vector3.new(at.X*(scale-1),0,at.Z*(scale-1))
        if source.Radius~=nil then
            assert(Core.finite(source.Radius) and source.Radius>0,"近战圆形范围参数无效")
            copy.Radius=source.Radius*scale
        end
        table.freeze(copy)
        if source.Cut then
            assert(type(source.Cut)=="table" and source.Cut.Item==base.Item and Core.finite(source.Cut.Order),"刀刃轨迹索引布局不匹配")
            local uncut=table.clone(copy);uncut.Cut=nil
            cuts[copy]={Native=source,Uncut=table.freeze(uncut)}
        end
        return copy
    end
    local function spec(source)
        assert(type(source)=="table","近战动作布局不匹配")
        if not source.Hitbox and not source.Circle then
            assert(source.Frost or source.Throw,"近战动作缺少已确认的命中布局")
            return source
        end
        local copy=table.clone(source)
        if source.Hitbox then copy.Hitbox=box(source.Hitbox) end
        if source.Circle then copy.Circle=box(source.Circle) end
        -- Slash/Frost/Wave/Throw and movement effects keep native parameters.
        return table.freeze(copy)
    end
    local function definition(source,depth)
        assert(depth<3 and type(source.Swings)=="table" and #source.Swings>0,"近战连击 / 技能布局不匹配")
        local copy,swings=table.clone(source),{}
        for i,move in ipairs(source.Swings) do swings[i]=spec(move) end
        copy.Swings=table.freeze(swings);copy.Light=spec(source.Light);copy.Heavy=spec(source.Heavy)
        if source.Skill then copy.Skill=definition(source.Skill,depth+1) end
        if source.TapHeavy then copy.TapHeavy=definition(source.TapHeavy,depth+1) end
        return table.freeze(copy)
    end
    return definition(base,0),cuts
end
function Core.profileKey(value)
    assert(type(value)=="string","配置名称必须为文本")
    local name=value:match("^%s*(.-)%s*$")
    assert(#name>0 and #name<=64 and name~="." and name~=".." and not name:find("%c") and not name:find("/",1,true) and not name:find("\\",1,true),"配置名称无效：最多 64 字节，不含路径或控制字符")
    assert(utf8.len(name),"配置名称不是有效 UTF-8")
    local key=name:gsub(".",function(byte)return string.format("%02x",string.byte(byte))end)
    return name,"profile-"..key..".json"
end
function Core.profileFromFile(path)
    if type(path)~="string" then return nil end
    local basename=path:match("([^/\\]+)$") or path
    local hex=basename:match("^profile%-(%x+)%.json$")
    if not hex or #hex%2~=0 or #hex>128 then return nil end
    local name=hex:gsub("%x%x",function(pair)return string.char(assert(tonumber(pair,16)))end)
    local ok,canonical,file=pcall(Core.profileKey,name)
    if not ok or file~=basename then return nil end
    return canonical
end
function Core.taskPoint(target)
    if type(target) == "table" and Core.finite(target.X) and Core.finite(target.Y) and Core.finite(target.Z) then
        return Vector3.new(target.X,target.Y,target.Z)
    end
    return nil
end
function Core.promptKind(name)
    if name == "Pickpocket" then return "pocket" end
    if name == "LootBag" or name == "LootSearch" then return "loot" end
    if name == "Rob" or name:sub(1,5) == "Heist" then return "heist" end
    if name == "RigWork" then return "task" end
    return nil
end
function Core.nextRoute(index, count)
    return count > 0 and (index % count) + 1 or 0
end
function Core.healthBar(health, maximum)
    if not Core.finite(health) or not Core.finite(maximum) or maximum <= 0 then return 0, "red" end
    local ratio = math.clamp(health / maximum, 0, 1)
    return ratio, ratio >= 1 and "green" or ratio >= 0.5 and "yellow" or "red"
end
function Core.projectBox(camera, frame, size)
    if not camera or not Core.vector(size) then return nil end
    local viewport = camera.ViewportSize
    if viewport.X <= 0 or viewport.Y <= 0 then return nil end
    local left, top, right, bottom = math.huge, math.huge, -math.huge, -math.huge
    for x = -1, 1, 2 do
        for y = -1, 1, 2 do
            for z = -1, 1, 2 do
                local point = camera:WorldToViewportPoint(frame * Vector3.new(size.X*x/2, size.Y*y/2, size.Z*z/2))
                if not Core.vector(point) or point.Z <= 0.05 then return nil end
                left, top = math.min(left, point.X), math.min(top, point.Y)
                right, bottom = math.max(right, point.X), math.max(bottom, point.Y)
            end
        end
    end
    local width, height = right-left, bottom-top
    if width < 2 or height < 3 or width > viewport.X*3 or height > viewport.Y*3 then return nil end
    if right < 0 or bottom < 0 or left > viewport.X or top > viewport.Y then return nil end
    return {X=math.floor(left), Y=math.floor(top), Width=math.ceil(width), Height=math.ceil(height)}
end
return Core

end)()

local NewUIContext = (function()
-- Restore only the identity captured at this script's own entry point.
-- A matching coroutine or identity number alone does not prove GUI access.
return function(api)
    local read,write
    if api~=nil then read,write=api.get,api.set
    else
        read=type(getthreadidentity)=="function" and getthreadidentity or nil
        write=type(setthreadidentity)=="function" and setthreadidentity or nil
    end
    local stats={enters=0,restores=0,enterFailures=0,restoreFailures=0,direct=0,accessChecks=0,accessFailures=0,accessRecoveries=0}
    local function identity(): (number?,string?)
        if type(read)~="function" then return nil,"缺少 getthreadidentity" end
        local ok,value=pcall(read)
        if not ok then return nil,tostring(value) end
        if type(value)~="number" then return nil,"线程身份返回值无效" end
        local numeric=value :: number
        if numeric~=numeric or math.abs(numeric)==math.huge then return nil,"线程身份返回值无效" end
        return numeric,nil
    end
    local entry,captureError=identity()
    local context={entry=entry,hasGetter=type(read)=="function",hasSetter=type(write)=="function"}
    local anchor
    context.mode=entry~=nil and (context.hasSetter and "captured" or "direct/no-setter") or "direct/no-entry"
    function context.bind(gui) anchor=gui end
    function context.inspect()
        local value,problem=identity()
        local result={identity=value,identityError=problem,guiBound=anchor~=nil}
        if anchor then
            local ok,message=pcall(function() return anchor.Name end)
            result.guiAccessible=ok
            if not ok then result.guiError=tostring(message) end
        end
        return result
    end
    local function validate(token)
        if not anchor then return token end
        stats.accessChecks+=1
        local accessible,problem=pcall(function() return anchor.Name end)
        if not accessible then
            stats.accessFailures+=1
            -- A matching identity readback alone is not evidence that this
            -- thread can access the GUI. Retry only context acquisition,
            -- before any application callback or its side effects start.
            if context.hasSetter and entry~=nil then
                local applied=pcall(write,entry)
                if applied and identity()==entry then accessible,problem=pcall(function() return anchor.Name end) end
            end
            if accessible then stats.accessRecoveries+=1
            else
                stats.enterFailures+=1
                local restored,restoreProblem=context.leave(token)
                stats.lastError="UI 入口身份已回读，但自有界面访问失败："..tostring(problem)
                if not restored then stats.lastError..="；"..tostring(restoreProblem) end
                return nil,stats.lastError
            end
        end
        return token
    end
    function context.enter()
        local previous,problem=identity()
        if entry==nil then
            if context.hasGetter then
                stats.enterFailures+=1;stats.lastError="无法捕获 UI 入口身份："..tostring(captureError)
                return nil,stats.lastError
            end
            stats.direct+=1
            return validate({Direct=true,Active=true})
        end
        if previous==nil then
            stats.enterFailures+=1;stats.lastError="无法读取 UI 当前身份："..tostring(problem)
            return nil,stats.lastError
        end
        if not context.hasSetter then
            if previous~=entry then
                stats.enterFailures+=1;stats.lastError="缺少 setthreadidentity，无法恢复 UI 入口身份"
                return nil,stats.lastError
            end
            stats.direct+=1
            return validate({Direct=true,Active=true})
        end
        local ok,message=pcall(write,entry)
        local current=identity()
        if not ok or current~=entry then
            local restored=pcall(write,previous)
            restored=restored and identity()==previous
            if not restored then stats.restoreFailures+=1 end
            stats.enterFailures+=1
            stats.lastError="无法恢复 UI 入口身份："..tostring(ok and "身份回读不匹配" or message)
            return nil,stats.lastError
        end
        stats.enters+=1
        return validate({Previous=previous,Active=true})
    end
    function context.leave(token)
        if not token or not token.Active then return true end
        if token.Direct then token.Active=false;return true end
        local ok,message=pcall(write,token.Previous)
        local current=identity()
        if not ok or current~=token.Previous then
            stats.restoreFailures+=1
            stats.lastError="无法还原 UI 原线程身份："..tostring(ok and "身份回读不匹配" or message)
            return false,stats.lastError
        end
        token.Active=false;stats.restores+=1
        return true
    end
    function context.snapshot()
        local result=table.clone(stats)
        result.entry=entry;result.mode=context.mode
        result.hasGetter=context.hasGetter;result.hasSetter=context.hasSetter
        result.captureError=captureError
        result.guiBound=anchor~=nil
        return result
    end
    return context
end

end)()

local NewScheduler = (function()
-- Engine callbacks enqueue data; only the script's UI loop creates/resumes jobs.
return function(now, onError, engineTask, context)
	local driver = engineTask or task
	local owner = coroutine.running()
	local foreignReported = false
	local queue = {closed = false, limit = 256, budget = 0.004, maxPerPump = 64}
	local ready, head, tail = {}, 1, 0
	local jobs, threads, sleeping, waits, external = {}, {}, {}, {}, {}
	local active, pumping, saturationReported = 0, false, false
	local stats = {enqueued = 0, completed = 0, coalesced = 0, dropped = 0,
		highWater = 0, errors = 0, overflowReports = 0, pumps = 0}

	local function report(message, label)
		if queue.closed then return end
		stats.errors += 1
		stats.lastErrorSource = label
		stats.lastError = tostring(message)
		pcall(onError, message, label)
	end
	local function enqueue(job, arguments)
		if queue.closed or not jobs[job] or job.queued then return end
		job.args, job.queued = arguments, true
		tail += 1
		ready[tail] = job
	end
	local function enterContext(job)
		if not context then return end
		local token,message=context.enter()
		assert(token,message)
		job.Context=token
	end
	local function leaveContext(job)
		if not context or not job.Context then return end
		local ok,message=context.leave(job.Context)
		assert(ok,message)
		job.Context=nil
	end
	local function suspend(wait)
		local job=threads[coroutine.running()]
		if job then leaveContext(job) end
		local arguments=table.pack(coroutine.yield(wait))
		if job then enterContext(job) end
		return table.unpack(arguments,1,arguments.n)
	end
	local function scopedCall(holder,callback,arguments)
		local result=table.pack(xpcall(function()
			enterContext(holder)
			return callback(table.unpack(arguments,1,arguments.n))
		end,function(message)
			if context and type(context.inspect)=="function" then
				local ok,state=pcall(context.inspect)
				if ok then stats.lastErrorContext=state end
			end
			if type(debug.traceback)=="function" then return debug.traceback(tostring(message),2) end
			return tostring(message)
		end))
		local restored,message=pcall(leaveContext,holder)
		if not restored then return table.pack(false,tostring(message)) end
		return result
	end
	local function create(callback, arguments, slot, label)
		if queue.closed then return nil end
		if active >= queue.limit then
			stats.dropped += 1
			stats.overflowSource = label
			queue.overflow = true
			return nil
		end
		local job = {callback = callback, args = arguments, slot = slot, label = label}
		jobs[job] = true
		active += 1
		stats.enqueued += 1
		stats.highWater = math.max(stats.highWater, active)
		if slot then slot.job = job end
		enqueue(job, arguments)
		return job
	end
	local function finish(job, replay)
		if not jobs[job] then return end
		jobs[job] = nil
		active -= 1
		stats.completed += 1
		if job.thread then
			threads[job.thread], sleeping[job], external[job] = nil, nil, nil
			local connection = waits[job]
			if connection then pcall(function() connection:Disconnect() end); waits[job] = nil end
		end
		local slot = job.slot
		if slot then
			slot.job = nil
			local arguments = slot.latest
			slot.latest = nil
			if replay and arguments and not queue.closed then create(job.callback, arguments, slot, job.label) end
		end
	end
	function queue.spawn(callback, ...)
		return create(callback, table.pack(...), nil, "task")
	end
	function queue.owned(callback, policy, label)
		local slot = policy == "latest" and {} or nil
		return function(...)
			if queue.closed then return end
			local arguments = table.pack(...)
			local job = slot and slot.job
			if job then
				stats.coalesced += 1
				if job.started then slot.latest = arguments else job.args = arguments end
				return
			end
			create(callback, arguments, slot, label or "signal")
		end
	end
	function queue.wait(seconds)
		local started = now()
		return suspend({wake = started + (seconds or 0), started = started})
	end
	function queue.delay(seconds, callback, ...)
		local arguments = table.pack(...)
		return queue.spawn(function()
			queue.wait(seconds)
			if not queue.closed then callback(table.unpack(arguments, 1, arguments.n)) end
		end)
	end
	function queue.await(signal)
		local job = threads[coroutine.running()]
		assert(job, "信号等待必须由 UI 队列调用")
		local fired, connection = false, nil
		connection = signal:Connect(function(...)
			if fired then return end
			fired = true
			if connection then connection:Disconnect() end
			waits[job] = nil
			enqueue(job, table.pack(...))
		end)
		if fired then connection:Disconnect() else waits[job] = connection end
		return suspend({signal = true})
	end
	-- Engine yielding calls run in a helper, then resume through our queue.
	function queue.call(callback, ...)
		if not threads[coroutine.running()] then return callback(...) end
		local result = table.pack(suspend({external = true, callback = callback, args = table.pack(...)}))
		if not result[1] then error(result[2], 0) end
		return table.unpack(result, 2, result.n)
	end
	local function drain()
		stats.pumps += 1
		if queue.overflow then
			queue.overflow = false
			if not saturationReported then
				saturationReported = true
				stats.overflowReports += 1
				report("Obsidian 任务数量超过上限，功能已暂停", stats.overflowSource)
			end
		end
		local clock = now()
		for job, wait in pairs(sleeping) do
			if clock >= wait.wake then
				sleeping[job] = nil
				enqueue(job, table.pack(clock - wait.started))
			end
		end
		for job, call in pairs(external) do
			if clock >= call.deadline then
				external[job] = nil
				if call.worker and driver and driver.cancel then pcall(driver.cancel, call.worker) end
				enqueue(job, table.pack(false, "界面文本计算等待超时"))
			end
		end
		local last, processed = tail, 0
		while not queue.closed and head <= last and processed < queue.maxPerPump do
			if processed > 0 and now() - clock >= queue.budget then break end
			local job = ready[head]
			ready[head] = nil
			head += 1
			processed += 1
			job.queued, job.started = false, true
			if not job.thread then
				job.thread = coroutine.create(function(...)
					local outcome=scopedCall(job,job.callback,table.pack(...))
					if not outcome[1] then error(outcome[2],0) end
					return table.unpack(outcome,2,outcome.n)
				end)
				threads[job.thread] = job
			end
			local result = table.pack(coroutine.resume(job.thread, table.unpack(job.args, 1, job.args.n)))
			if queue.closed then break end
			if not result[1] then
				finish(job, false)
				report(tostring(result[2]), job.label)
			elseif coroutine.status(job.thread) == "dead" then
				finish(job, true)
			else
				local yielded = result[2]
				if type(yielded) == "table" and yielded.wake then
					sleeping[job] = yielded
				elseif type(yielded) == "table" and yielded.external then
					local call = {deadline = now() + 10}
					external[job] = call
					local launched, worker = pcall(function()
						assert(driver and driver.spawn, "缺少原生任务调度")
						return driver.spawn(function()
							local response = scopedCall({},yielded.callback,yielded.args)
							if external[job] ~= call or queue.closed then return end
							external[job] = nil
							enqueue(job, response)
						end)
					end)
					if launched then call.worker = worker else
						external[job] = nil
						enqueue(job, table.pack(false, worker))
					end
				elseif type(yielded) ~= "table" or not yielded.signal then
					if coroutine.status(job.thread)=="suspended" then pcall(coroutine.close,job.thread) end
					finish(job, false)
					report("Obsidian 回调使用了不支持的等待", job.label)
				end
			end
		end
		if head > tail then ready, head, tail = {}, 1, 0 end
	end
	function queue.isOwner() return coroutine.running()==owner end
	function queue.pump()
		if queue.closed or pumping then return end
		if not queue.isOwner() then
			if not foreignReported then foreignReported=true;report("界面队列必须由创建它的入口线程处理", "owner") end
			return
		end
		pumping = true
		-- Acquire the entry context on the owner before creating or resuming
		-- children. Restoring only inside a child leaves its creation/resume
		-- boundary dependent on the engine's current owner-thread context.
		local result = scopedCall({},drain,table.pack())
		pumping = false
		if not result[1] then report("界面调度失败：" .. tostring(result[2]), "pump") end
	end
	function queue.snapshot()
		local result = table.clone(stats)
		result.pending, result.active, result.closed = tail - head + 1, active, queue.closed
		local waiting, native = 0, 0
		for _ in pairs(waits) do waiting += 1 end
		for _ in pairs(external) do native += 1 end
		result.waiting, result.native = waiting, native
		return result
	end
	function queue.close()
		if queue.closed then return end
		queue.closed = true
		for _, connection in pairs(waits) do pcall(function() connection:Disconnect() end) end
		for _, call in pairs(external) do
			if call.worker and driver and driver.cancel then pcall(driver.cancel, call.worker) end
		end
		for job in pairs(jobs) do
			if job.slot then job.slot.job, job.slot.latest = nil, nil end
			if job.thread and job.thread ~= coroutine.running() and coroutine.status(job.thread) == "suspended" then
				pcall(coroutine.close, job.thread)
			end
		end
		table.clear(jobs); table.clear(threads); table.clear(sleeping); table.clear(waits); table.clear(external)
		ready, head, tail, active = {}, 1, 0, 0
	end
	queue.defer = queue.spawn
	return queue
end

end)()

local MakeMeleeSweep = (function()
-- Adapted from the uploaded snapshot's Gameplay/Combat/BladeSweep.
-- Preserve its target proxy boxes and intersection/contact calculation.
-- Only this private instance scales native blade span points horizontally.
return function(deps,scale)
    assert(type(scale)=="number" and scale>=1 and scale<=4,"近战刀轨倍率无效")
    local Body,HitBody,CustomAnimation,Constants,Native=deps.Body,deps.HitBody,deps.CustomAnimation,deps.Constants,deps.BladeSweep
    assert(type(Native.Path)=="function" and type(Native.Span)=="function" and type(Native.Planted)=="function","刀轨接口布局不匹配")
    local function scaledSpan(sample,frame,planted)
        local heel,tip,palm=Native.Span(sample,frame,planted)
        local function expand(point)
            local at=frame:PointToObjectSpace(point)
            return frame:PointToWorldSpace(Vector3.new(at.X*scale,at.Y,at.Z*scale))
        end
        return expand(heel),expand(tip),expand(palm)
    end
    local function Intersect(p34: table, p35, p36: table, p37: vector, p38: number, _isBody: boolean, p40: number, p41) -- Line: 100
        -- Snapshot intersection logic using this adapter's private spans.
        local _, v43, v42 = scaledSpan(p34.Samples[1], p35, p40);

        for i = 2, #p34.Samples do
            local _, v45, v44 = scaledSpan(p34.Samples[i], p35, p40);
            local math_max_ret = math.max((v44 - v42).Magnitude, (v45 - v43).Magnitude);
            local v46 = v43 - v42;
            local v47 = (p37 - v42):Dot(v46) / v46:Dot(v46);
            local v48;

            if (v42 + v46 * math.clamp(v47, 0, 1) - p37).Magnitude <= p38 + math_max_ret + p34.Radius then
                local math_ceil_ret = math.ceil(math_max_ret / (p34.Radius * 1.5));
                local math_clamp_ret = math.clamp(math_ceil_ret, 1, 12);
                v48 = i;

                for i2 = i == 2 and 0 or 1, math_clamp_ret do
                    local v49 = i2 / math_clamp_ret;
                    local v50 = v42:Lerp(v44, v49);
                    local v51 = v43:Lerp(v45, v49) - v50;
                    local v52, v53, v54 = HitBody.Ray(p36, v50, v51, p34.Radius);


                    if v52 then
                        local v56, v57;

                        if p41 then

                            local v58 = false;

                            for i3 = 1, 4 do
                                local v59 = p41(v54);

                                if not v59 then
                                    break;
                                end;

                                local v60 = (v59 - v50):Dot(v51) / v51:Dot(v51);
                                v53 = math.clamp(v60, 0, 1);
                                local v61 = v50 + v51 * v53;

                                if (v59 - v61).Magnitude <= p34.Radius then
                                    v54 = v59;
                                    v58 = true;
                                    break;
                                end;

                                if (v54 - v61).Magnitude < 0.01 then
                                    break;
                                end;

                                v54 = v61;
                                local _ = i3;
                            end;

                            if v58 then
                                v56 = v42:Lerp(v43, v53);
                                v57 = v44:Lerp(v45, v53) - v56;

                                if v57.Magnitude > 0.00001 then
                                    return {
                                        Part = v52.Name,
                                        Point = v54,
                                        Way = v57.Unit
                                    }, v48 - 2 + v49;
                                end;
                            end;
                        else

                            v56 = v42:Lerp(v43, v53);
                            v57 = v44:Lerp(v45, v53) - v56;

                            if v57.Magnitude > 0.00001 then
                                return {
                                    Part = v52.Name,
                                    Point = v54,
                                    Way = v57.Unit
                                }, v48 - 2 + v49;
                            end;
                        end;
                    else

                    end;
                end;
            else
                v48 = i;
            end;

            v43 = v45;
            v42 = v44;
        end;

        return nil, nil;
    end;

    local function BoxesOf(p62: userdata?, p63) -- Line: 150
        -- upvalues: Body (copy), HitBody (copy), CustomAnimation (copy), Constants (copy)
        local v64;

        if p62 then
            v64 = Body.Part(p62, Body.Root);
        else
            v64 = p62;
        end;

        if p62 and v64 then
            local v65 = p63 * v64.CFrame:Inverse();

            if HitBody.Standard(p62) then
                local v66 = HitBody.Boxes(p62, v65, CustomAnimation.PosedCFrame);

                for i = #v66, 1, -1 do


                    if v66[i].Part:GetAttribute(Constants.REMOVED_ATTRIBUTE) then
                        table.remove(v66, i);
                    end;
                end;

                return v66;
            end;

            local v68 = {};

            for _, v in Body.Parts do
                local v69 = Body.Part(p62, v);

                if v69 and not v69:GetAttribute(Constants.REMOVED_ATTRIBUTE) then
                    local v70 = {
                        Name = v,
                        Part = v69,
                        Frame = v65 * CustomAnimation.PosedCFrame(p62, v69),
                        Size = v69.Size
                    };
                    table.insert(v68, v70);
                end;
            end;

            if #v68 > 0 then
                return v68;
            end;
        end;

        local v71 = {};
        local Root = Body.Root;

        if not p62 then
            p63 = CFrame.new(p63.Position);
        end;

        v71[Root] = p63;
        local v72 = {};

        for _, v in Body.Parts do
            local v73 = HitBody.Classic[v];
            local v74 = v71[Body.Joints[Body.JointOfPart[v]].Parent] * v73.FromFrame * v73.NegOnFrame;
            v71[v] = v74;
            table.insert(v72, {
                Part = nil,
                Name = v,
                Frame = v74,
                Size = v73.Size
            });
        end;

        return v72;
    end;

    return function(cut,origin,target,model,velocity)
        return Intersect(Native.Path(cut),origin,BoxesOf(model,target),target.Position,Body.Height,true,Native.Planted(velocity))
    end
end

end)()

local InstallWorld = (function()
return function(R)
    local C,S=R.Core,R.Services
    R.actors,R.prompts,R.objects,R.overlays,R.espSites={},{},{},{},{}
    R.actorBounds=setmetatable({},{__mode="k"})
    R.route={}
    local pending,head={},1
    local function queue(instance)
        if not (instance:IsA("ProximityPrompt") or instance:IsA("Model") or instance:IsA("Folder")) then return end
        if R.running and #pending-head<12000 then pending[#pending+1]=instance end
    end
    local added=S.Workspace.DescendantAdded:Connect(queue)
    R.connections[#R.connections+1]=added
    local tagged=S.Collection:GetInstanceAddedSignal("PowerBox"):Connect(queue)
    local untagged=S.Collection:GetInstanceRemovedSignal("PowerBox"):Connect(function(instance)
        -- Table-only event handling; all GUI/Highlight work remains in
        -- the normal ESP loop and its owned execution context.
        if R.espSites[instance] and R.espSites[instance].Kind=="powerbox" then R.espSites[instance]=nil end
    end)
    R.connections[#R.connections+1]=tagged;R.connections[#R.connections+1]=untagged
    task.spawn(function()
        for _,instance in ipairs(S.Collection:GetTagged("PowerBox")) do queue(instance) end
        for i,instance in ipairs(S.Workspace:GetDescendants()) do
            if not R.running then return end
            while R.running and #pending-head>10000 do task.wait(0.05) end
            queue(instance)
            if i%250==0 then task.wait() end
        end
    end)
    local function siteKind(instance)
        local parent=instance.Parent
        if not parent then return nil end
        if instance:IsA("Model") and instance:IsDescendantOf(S.Workspace) and S.Collection:HasTag(instance,"PowerBox") then
            local kind=instance:GetAttribute("Kind")
            if kind=="Street" or kind=="Substation" then return "powerbox" end
        elseif instance:IsA("Folder") then
            if instance.Name:match("^Drop%d+$") and parent.Name=="Airdrops" and parent.Parent==S.Workspace then return "airdrop" end
            if instance.Name:match("^Case%d+$") and parent.Name=="SerumCases" then
                local above=parent.Parent
                if above==S.Workspace or above and above.Name=="Airdrops" and above.Parent==S.Workspace then return "serum" end
            end
        end
        return nil
    end
    function R:position(instance)
        if not instance or not instance.Parent then return nil end
        local pose=instance:GetAttribute("Pose")
        if typeof(pose)=="CFrame" then return pose.Position end
        if instance:IsA("Attachment") then return instance.WorldPosition end
        if instance:IsA("BasePart") then return instance.Position end
        if instance:IsA("ProximityPrompt") then return self:position(instance.Parent) end
        if instance:IsA("Model") then
            local part=instance.PrimaryPart or instance:FindFirstChild("HumanoidRootPart") or instance:FindFirstChild("Chassis") or instance:FindFirstChild("Root")
            return part and part.Position or instance:GetPivot().Position
        end
        return nil
    end
    function R:friendly(model,player)
        if model==self.Player.Character or player==self.Player then return true end
        if not self.settings.teamCheck then return false end
        if player and self.Player.Team~=nil and player.Team==self.Player.Team and not self.Player.Neutral then return true end
        for _,key in ipairs({"Crew","Heist"}) do
            local own=self.Player:GetAttribute(key)
            local other=(player or model):GetAttribute(key)
            if type(own)=="string" and own~="" and own==other then return true end
        end
        return false
    end
    function R:refreshActors()
        local entities=S.Workspace:FindFirstChild("Entities")
        local list,seen={},{}
        local function add(model,player)
            if not model or seen[model] or model==self.Player.Character then return end
            seen[model]=true
            local root=model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
            local humanoid=model:FindFirstChildOfClass("Humanoid")
            if not root or not humanoid or humanoid.Health<=0 or model:GetAttribute("Dead")==true then return end
            list[#list+1]={Model=model,Player=player,Root=root,Humanoid=humanoid,NPC=player==nil,Friendly=self:friendly(model,player)}
        end
        for _,player in ipairs(S.Players:GetPlayers()) do add(player.Character,player) end
        if entities then for _,model in ipairs(entities:GetChildren()) do if model:IsA("Model") then add(model,S.Players:GetPlayerFromCharacter(model)) end end end
        self.actors=list
    end
    local function classify(instance)
        if not instance.Parent then return end
        local special=siteKind(instance)
        if special then
            local prior=R.espSites[instance]
            if not prior or prior.Kind~=special then R.espSites[instance]={Kind=special} end
        end
        if instance.Parent.Name=="Vehicles" and (instance:IsA("Folder") or instance:IsA("Model")) then
            R.objects[instance]={Kind="vehicle",Name=instance.Name}
        end
        if instance:IsA("ProximityPrompt") then
            local kind=C.promptKind(instance.Name)
            if kind then R.prompts[instance]={Kind=kind} end
        elseif instance:IsA("Model") then
            if instance:GetAttribute("BagId")~=nil then R.objects[instance]={Kind="loot",Name="战利品"}
            elseif (instance.Parent.Name=="Vehicles" or instance:GetAttribute("Id")~=nil) and (instance:GetAttribute("Kind")~=nil or instance:FindFirstChild("Chassis") or instance:GetAttribute("Pose")~=nil) then
                R.objects[instance]={Kind="vehicle",Name=instance.Name}
            end
        end
    end
    R:every("world/index",0.03,function()
        for _=1,180 do
            local instance=pending[head]
            if not instance then break end
            pending[head]=false;head+=1
            classify(instance)
        end
        if head>#pending then pending,head={},1 end
    end)
    R:every("world/actors",0.15,function() R:refreshActors() end)
    function R:siteMarker(instance,data)
        if siteKind(instance)~=data.Kind then self.espSites[instance]=nil;return nil end
        if data.Kind=="powerbox" then
            local label=instance:GetAttribute("Kind")=="Substation" and "变电站配电箱" or "配电箱"
            return instance,self:position(instance),label
        end
        local model
        if data.Kind=="airdrop" then model=instance:FindFirstChild("Crate")
        else model=instance:FindFirstChildWhichIsA("Model") end
        if not model or not model:IsA("Model") then data.Model=nil;data.Part=nil;return nil end
        local part=data.Part
        if data.Model~=model or not part or not part:IsDescendantOf(model) then
            part=model.PrimaryPart
            if not part or not part:IsA("BasePart") or not part:IsDescendantOf(model) then part=model:FindFirstChild("Shell",true) end
            if not part or not part:IsA("BasePart") then part=model:FindFirstChildWhichIsA("BasePart",true) end
            if not part or not part:IsA("BasePart") then data.Model=model;data.Part=nil;return nil end
            data.Model=model;data.Part=part
        end
        -- Airdrops move their parts with BulkMoveTo; an unowned Model pivot
        -- can stay behind. Follow an actual payload part while it descends.
        return model,part.Position,data.Kind=="serum" and "血清空投" or "空投"
    end
    local colors={black=Color3.fromRGB(0,0,0),rail=Color3.fromRGB(35,35,40),white=Color3.fromRGB(245,245,245),
        green=Color3.fromRGB(65,225,95),yellow=Color3.fromRGB(255,210,55),red=Color3.fromRGB(245,65,65),
        player=Color3.fromRGB(125,205,255),npc=Color3.fromRGB(255,195,85),supe=Color3.fromRGB(65,225,95),loot=Color3.fromRGB(120,230,140),vehicle=Color3.fromRGB(95,210,240),task=Color3.fromRGB(200,160,255),
        airdrop=Color3.fromRGB(255,155,75),powerbox=Color3.fromRGB(255,225,90)}
    R.actorSlots,R.markerSlots,R.actorVisuals,R.markerVisuals={},{},{},{}
    local function ensureWorldGui()
        if R.worldGui and R.worldGui.Parent then return R.worldGui end
        local hidden=R.hiddenContainer and R.hiddenContainer(R)
        if not hidden then return nil end
        local ok,gui=pcall(function()
            local screen=Instance.new("ScreenGui")
            screen.Name="Obs832Esp"
            screen.ResetOnSpawn=false
            screen.IgnoreGuiInset=true
            screen.DisplayOrder=950
            screen.Archivable=false
            screen.Parent=hidden
            return screen
        end)
        if not ok or not gui then
            if ok and gui then pcall(function() gui:Destroy() end) end
            return nil
        end
        R.worldGui=gui
        return gui
    end
    local function newStroke(parent,color,thickness)
        local stroke=Instance.new("UIStroke")
        stroke.Color=color;stroke.Thickness=thickness;stroke.Transparency=0
        stroke.Parent=parent
        return stroke
    end
    local function newText(parent,textSize)
        local label=Instance.new("TextLabel")
        label.BackgroundTransparency=1;label.BorderSizePixel=0;label.Text=""
        label.TextSize=textSize;label.TextColor3=colors.white;label.TextStrokeTransparency=0;label.TextStrokeColor3=colors.black
        label.Font=Enum.Font.GothamBold;label.Visible=false;label.Parent=parent
        return label
    end
    local function hide(item)
        if not item then return end
        if item.Highlight then item.Highlight.Enabled=false end
    end
    local function overlay(key,kind)
        local item=R.overlays[key]
        if item and item.Kind~=kind then R:removeOverlay(key);item=nil end
        if not item then item={Kind=kind};R.overlays[key]=item end
        return item
    end
    function R:removeOverlay(key)
        local item=self.overlays[key]
        if not item then return end
        if item.Highlight then pcall(function() item.Highlight:Destroy() end) end
        self.overlays[key]=nil
    end
    function R:clearESP()
        if not self.espDrawn and next(self.overlays)==nil and not self.highlightFolder then return end
        for key in pairs(self.overlays) do self:removeOverlay(key) end
        for _,slot in ipairs(self.actorSlots) do
            if slot.Root.Visible then slot.Root.Visible=false end
        end
        for _,slot in ipairs(self.markerSlots) do
            if slot.Visible then slot.Visible=false;slot.Label.Visible=false end
        end
        if self.highlightFolder then pcall(function() self.highlightFolder:Destroy() end);self.highlightFolder=nil end
        for model in pairs(self.actorVisuals) do self.actorVisuals[model]=nil end
        for key in pairs(self.markerVisuals) do self.markerVisuals[key]=nil end
        self.espDrawn=false
    end
    function R:clearDrawings()
        self:clearESP()
        if self.worldGui then pcall(function() self.worldGui:Destroy() end);self.worldGui=nil end
        self.actorSlots,self.markerSlots={}, {}
        if self.fovGui then pcall(function() self.fovGui:Destroy() end);self.fovGui=nil;self.fovRing=nil end
        if self.wallGui then pcall(function() self.wallGui:Destroy() end);self.wallGui=nil;self.wallLine=nil;self.wallText=nil end
    end
    local function ensureActorSlot(index)
        local slot=R.actorSlots[index]
        if slot then return slot end
        local gui=ensureWorldGui()
        if not gui then return nil end
        slot={}
        -- One moving Root Frame per actor; children use relative UDim2 so only
        -- Root.Position/Root.Size change per tick (no per-child absolute writes).
        slot.Root=Instance.new("Frame")
        slot.Root.Name="Actor";slot.Root.BackgroundTransparency=1;slot.Root.BorderSizePixel=0;slot.Root.ClipsDescendants=false
        slot.Root.Visible=false;slot.Root.Parent=gui
        slot.Border=Instance.new("Frame")
        slot.Border.Name="Border";slot.Border.BackgroundTransparency=1;slot.Border.BorderSizePixel=0;slot.Border.Visible=true
        slot.Border.Position=UDim2.fromScale(0,0);slot.Border.Size=UDim2.fromScale(1,1);slot.Border.Parent=slot.Root
        slot.BorderStroke=newStroke(slot.Border,colors.black,3)
        slot.Box=Instance.new("Frame")
        slot.Box.Name="Box";slot.Box.BackgroundTransparency=1;slot.Box.BorderSizePixel=0;slot.Box.Visible=true
        slot.Box.Position=UDim2.fromScale(0,0);slot.Box.Size=UDim2.fromScale(1,1);slot.Box.Parent=slot.Root
        slot.BoxStroke=newStroke(slot.Box,colors.npc,1)
        slot.Name=newText(slot.Root,13)
        slot.Name.AnchorPoint=Vector2.new(0.5,1);slot.Name.Position=UDim2.new(0.5,0,0,-2);slot.Name.Size=UDim2.fromOffset(220,18);slot.Name.Visible=true
        slot.Distance=newText(slot.Root,12)
        slot.Distance.AnchorPoint=Vector2.new(0.5,0);slot.Distance.Position=UDim2.new(0.5,0,1,4);slot.Distance.Size=UDim2.fromOffset(120,16);slot.Distance.Visible=true
        slot.HealthBorder=Instance.new("Frame")
        slot.HealthBorder.Name="HealthBorder";slot.HealthBorder.BackgroundColor3=colors.black;slot.HealthBorder.BorderSizePixel=0;slot.HealthBorder.Visible=true
        slot.HealthBorder.Position=UDim2.new(0,-8,0,-1);slot.HealthBorder.Size=UDim2.new(0,6,1,2);slot.HealthBorder.Parent=slot.Root
        slot.HealthBackground=Instance.new("Frame")
        slot.HealthBackground.Name="HealthBackground";slot.HealthBackground.BackgroundColor3=colors.rail;slot.HealthBackground.BorderSizePixel=0;slot.HealthBackground.Visible=true
        slot.HealthBackground.Position=UDim2.new(0,-7,0,0);slot.HealthBackground.Size=UDim2.new(0,4,1,0);slot.HealthBackground.Parent=slot.Root
        slot.Health=Instance.new("Frame")
        slot.Health.Name="Health";slot.Health.BorderSizePixel=0;slot.Health.Visible=true;slot.Health.AnchorPoint=Vector2.new(0,1)
        slot.Health.Position=UDim2.new(0,-7,1,0);slot.Health.Size=UDim2.new(0,4,1,0);slot.Health.Parent=slot.Root
        slot.BoxColor=colors.npc
        R.actorSlots[index]=slot
        return slot
    end
    local function ensureMarkerSlot(index)
        local slot=R.markerSlots[index]
        if slot then return slot end
        local gui=ensureWorldGui()
        if not gui then return nil end
        local label=newText(gui,13)
        label.AnchorPoint=Vector2.new(0.5,0.5)
        label.Size=UDim2.fromOffset(260,18)
        slot={Label=label,Visible=false}
        R.markerSlots[index]=slot
        return slot
    end
    function R:actorFrame(entry)
        local root=entry.Root
        local cached=self.actorBounds[entry.Model]
        if not cached or cached.Root~=root or os.clock()-cached.At>0.25 then
            local ok,frame,size=pcall(entry.Model.GetBoundingBox,entry.Model)
            if not ok or not C.vector(size) or size.X<=0 or size.Y<=0 or size.Z<=0 or size.X>24 or size.Y>32 or size.Z>24 then
                frame=root.CFrame
                size=Vector3.new(math.max(root.Size.X,2.5),math.max(5,entry.Humanoid.HipHeight*2+root.Size.Y+1),math.max(root.Size.Z,2))
            end
            cached={Root=root,Offset=root.CFrame:ToObjectSpace(frame),Size=size,At=os.clock()}
            self.actorBounds[entry.Model]=cached
        end
        return root.CFrame*cached.Offset,cached.Size
    end
    function R:actorMarker(entry,distance,slotIndex)
        local camera=S.Workspace.CurrentCamera
        if not camera then return false end
        local frame,size=self:actorFrame(entry)
        local bounds=C.projectBox(camera,frame,size)
        if not bounds then return false end
        local slot=ensureActorSlot(slotIndex)
        if not slot then return false end
        local x,y,w,h=bounds.X,bounds.Y,bounds.Width,bounds.Height
        if slot.LastX~=x or slot.LastY~=y then
            slot.LastX,slot.LastY=x,y
            slot.Root.Position=UDim2.fromOffset(x,y)
        end
        if slot.LastW~=w or slot.LastH~=h then
            slot.LastW,slot.LastH=w,h
            slot.Root.Size=UDim2.fromOffset(w,h)
        end
        if not slot.Root.Visible then slot.Root.Visible=true end
        local boxColor=colors.player
        if entry.NPC then
            -- Native superpowered markers: Power (ability id set by Supe kits /
            -- FlyingHomelander) or Supe (generic supe flag read by combat code).
            local superNPC=entry.Model:GetAttribute("Power")~=nil or entry.Model:GetAttribute("Supe")~=nil
            boxColor=superNPC and colors.supe or colors.npc
        end
        if slot.BoxColor~=boxColor then slot.BoxColor=boxColor;slot.BoxStroke.Color=boxColor end
        local nameText=entry.Player and entry.Player.DisplayName or entry.Model.Name
        if slot.NameText~=nameText then slot.NameText=nameText;slot.Name.Text=nameText end
        local distanceText=string.format("%d 格",math.floor(distance+0.5))
        if slot.DistanceText~=distanceText then slot.DistanceText=distanceText;slot.Distance.Text=distanceText end
        local ratio,shade=C.healthBar(entry.Humanoid.Health,entry.Humanoid.MaxHealth)
        if slot.Ratio~=ratio or slot.Shade~=shade then
            slot.Ratio,slot.Shade=ratio,shade
            slot.Health.Size=UDim2.new(0,4,ratio,0)
            slot.Health.BackgroundColor3=colors[shade]
            slot.Health.Visible=ratio>0
        end
        self.espDrawn=true
        return true
    end
    function R:adorn(instance)
        local at,part=instance,nil
        for _=1,8 do
            if not at or at==S.Workspace then break end
            if at:IsA("Model") then return at end
            if at:IsA("BasePart") then part=part or at end
            if at==instance and at:IsA("Folder") then
                local model=at:FindFirstChildWhichIsA("Model")
                local chassis=at:FindFirstChild("Chassis")
                if model then return model end
                if chassis and chassis:IsA("BasePart") then return chassis end
            end
            at=at.Parent
        end
        return part
    end
    function R:marker(key,point,label,color,adornee,slotIndex)
        local camera=S.Workspace.CurrentCamera
        if not camera then hide(self.overlays[key]);return false end
        local pixel,visible=camera:WorldToViewportPoint(point)
        if not visible or pixel.Z<=0 then hide(self.overlays[key]);return false end
        local item=overlay(key,"object")
        local markerSlot=ensureMarkerSlot(slotIndex or 1)
        if not markerSlot then return false end
        local text=markerSlot.Label
        if markerSlot.Text~=label then markerSlot.Text=label;text.Text=label end
        if markerSlot.Color~=color then markerSlot.Color=color;text.TextColor3=color end
        local px,py=pixel.X,pixel.Y-16
        if markerSlot.X~=px or markerSlot.Y~=py then markerSlot.X,markerSlot.Y=px,py;text.Position=UDim2.fromOffset(px,py) end
        if not markerSlot.Visible then markerSlot.Visible=true;text.Visible=true end
        item.Label=text
        self.espDrawn=true
        if adornee and adornee.Parent then
            -- Outline objects live in the hidden GUI container (gethui()/CoreGui)
            -- instead of CurrentCamera so game scripts enumerating Workspace
            -- cannot find our folder or Highlights.
            local hidden=self.hiddenContainer and self.hiddenContainer(self) or camera
            if not self.highlightFolder or not self.highlightFolder.Parent then
                self.highlightFolder=Instance.new("Folder");self.highlightFolder.Name="Obs832Outlines"
                local ok=pcall(function() self.highlightFolder.Parent=hidden end)
                if not ok then self.highlightFolder.Parent=camera end
            elseif self.highlightFolder.Parent~=hidden then
                if not pcall(function() self.highlightFolder.Parent=hidden end) then self.highlightFolder.Parent=camera end
            end
            if not item.Highlight or not item.Highlight.Parent then
                item.Highlight=Instance.new("Highlight");item.Highlight.Name="Obs832Outline"
                item.Highlight.FillTransparency=1;item.Highlight.OutlineTransparency=0
                item.Highlight.DepthMode=Enum.HighlightDepthMode.AlwaysOnTop
                item.Highlight.Parent=self.highlightFolder
            end
            item.Highlight.Adornee=adornee;item.Highlight.OutlineColor=color;item.Highlight.Enabled=true
        elseif item.Highlight then item.Highlight.Enabled=false end
        return true
    end
    R:every("world/esp",0.04,function()
        local seen={}
        local _,_,root=R:body()
        if not root or not R.settings.esp or not S.Workspace.CurrentCamera then R:clearESP();return end
        local settings=R.settings
        local actors,actorModels={},{}
        for _,entry in ipairs(R.actors) do
            actorModels[entry.Model]=true
            if entry.Model.Parent and entry.Humanoid.Health>0 and (entry.NPC and settings.espNPCs or not entry.NPC and settings.espPlayers) and not entry.Friendly then
                local distance=(entry.Root.Position-root.Position).Magnitude
                if distance<=settings.espRange then actors[#actors+1]={Entry=entry,Distance=distance} end
            end
        end
        table.sort(actors,function(a,b) return a.Distance<b.Distance end)
        local count,slotIndex=0,0
        for model in pairs(R.actorVisuals) do R.actorVisuals[model]=nil end
        for _,candidate in ipairs(actors) do
            if slotIndex>=80 then break end
            if R:actorMarker(candidate.Entry,candidate.Distance,slotIndex+1) then
                slotIndex+=1;count+=1
                R.actorVisuals[candidate.Entry.Model]=R.actorSlots[slotIndex]
            end
        end
        for i=slotIndex+1,#R.actorSlots do
            local slot=R.actorSlots[i]
            if slot.Root.Visible then slot.Root.Visible=false end
        end
        local markers,byTarget={},{}
        local function collect(key,instance,point,label,color,priority)
            if not point then return end
            local distance=(point-root.Position).Magnitude
            if distance>settings.espRange then return end
            local adornee=instance and R:adorn(instance) or nil
            if adornee and actorModels[adornee] then return end
            local target=adornee or key
            local old=byTarget[target]
            if old then
                if priority>old.Priority then old.Point=point;old.Label=label;old.Color=color;old.Priority=priority;old.Distance=distance end
                return
            end
            local marker={Key=target,Point=point,Label=label,Color=color,Adornee=adornee,Distance=distance,Priority=priority}
            byTarget[target]=marker;markers[#markers+1]=marker
        end
        for instance,data in pairs(R.objects) do
            if not instance.Parent then R.objects[instance]=nil
            elseif data.Kind=="vehicle" and settings.espVehicles or data.Kind=="loot" and settings.espLoot then
                collect(instance,instance,R:position(instance),data.Name,data.Kind=="vehicle" and colors.vehicle or colors.loot,1)
            end
        end
        for prompt,data in pairs(R.prompts) do
            if not prompt.Parent then R.prompts[prompt]=nil
            elseif prompt.Enabled and ((data.Kind=="loot" and settings.espLoot) or (data.Kind=="heist" and settings.espTasks)) then
                collect(prompt,prompt,R:position(prompt),prompt.ActionText~="" and prompt.ActionText or prompt.Name,data.Kind=="heist" and colors.task or colors.loot,2)
            end
        end
        for instance,data in pairs(R.espSites) do
            if not instance:IsDescendantOf(S.Workspace) then R.espSites[instance]=nil
            elseif (data.Kind=="powerbox" and settings.espPowerBoxes) or (data.Kind~="powerbox" and settings.espAirdrops) then
                local model,point,label=R:siteMarker(instance,data)
                if model then collect(model,model,point,label,data.Kind=="powerbox" and colors.powerbox or colors.airdrop,3) end
            end
        end
        if settings.espTasks and R.taskTargets then
            for i,point in ipairs(R:taskTargets()) do
                collect("Task"..i,nil,point,"任务目标 "..i,colors.task,0)
            end
        end
        table.sort(markers,function(a,b) return a.Distance<b.Distance end)
        count=0;local markerIndex=0
        for key in pairs(R.markerVisuals) do R.markerVisuals[key]=nil end
        for _,candidate in ipairs(markers) do
            if count>=24 then break end
            if R:marker(candidate.Key,candidate.Point,candidate.Label,candidate.Color,candidate.Adornee,markerIndex+1) then
                seen[candidate.Key]=true;count+=1;markerIndex+=1
                R.markerVisuals[candidate.Key]=R.markerSlots[markerIndex].Label
            end
        end
        for i=markerIndex+1,#R.markerSlots do
            local slot=R.markerSlots[i]
            if slot.Visible then slot.Visible=false;slot.Label.Visible=false end
        end
        for key in pairs(R.overlays) do if not seen[key] then R:removeOverlay(key) end end
    end,{"esp"})
    local prior=R.onSetting
    R.onSetting=function(self,name,value)
        if prior then prior(self,name,value) end
        if name=="esp" and not value then self:clearESP() end
    end
end

end)()

local InstallCombat = (function()
return function(R)
    local C,S=R.Core,R.Services
    -- Frame budget between the aim tick, the native fire frame and the instant
    -- claim when bullet teleport is active (the claim uses the rendered pose).
    local TELEPORT_LEAD=0.03
    local function bulletTeleportable(gun)
        return type(gun)=="table" and type(gun.Projectile)=="table" and not gun.Round and not gun.Stream
            and gun.Item~="PresentLauncher" and C.finite(gun.Projectile.Speed) and gun.Projectile.Speed>1
    end
    -- Ballistics.Path projectile: PositionAt(t) = Origin + Velocity*t - (0, Gravity*t^2/2, 0),
    -- |Velocity| = Speed. Returns the low-arc flight time to `target` or nil when unreachable.
    local function bulletFlight(origin,target,speed,gravity)
        local dx,dy,dz=target.X-origin.X,target.Y-origin.Y,target.Z-origin.Z
        local d2=dx*dx+dy*dy+dz*dz
        if d2<1e-6 then return 0 end
        if not (C.finite(gravity) and gravity>1e-4) then return math.sqrt(d2)/speed end
        -- (g^2/4)T^4 + (g*dy - s^2)T^2 + d^2 = 0
        local b=speed*speed-gravity*dy
        local disc=b*b-gravity*gravity*d2
        if disc<0 then return nil end
        local x=(b-math.sqrt(disc))/(gravity*gravity*0.5)
        if x<=0 then return nil end
        return math.sqrt(x)
    end
    -- Throwables flight sampled in its vertical launch plane with the same fixed
    -- 60 Hz model as ThrowFlight.Advance: motor acceleration along the heading
    -- until burnout (no gravity or drag while burning), then drag and gravity.
    local function roundCross(flight,speed,pitch,distance,maxTime)
        local motor,gravity,drag=flight.Motor,flight.Gravity or 0,flight.Drag or 0
        local DT=1/60
        local damp=math.exp(-drag*DT)
        local fall=gravity*DT
        local burnout=motor and (motor.Start+motor.Burn) or math.huge
        local cos,sin=math.cos(pitch),math.sin(pitch)
        local hx,vy=cos*speed,sin*speed
        local x,y,t=0,0,0
        while t<maxTime-1e-9 do
            local dt=DT
            local burning=motor~=nil and t<burnout
            if burning then dt=math.min(DT,burnout-t) end
            if t+dt>maxTime then dt=maxTime-t end
            local nx,ny
            if burning then
                -- The native stepper ends the burn exactly at Burnout, then starts
                -- the post-burn grid from there.
                local mdt=math.max(t+dt-math.max(t,motor.Start),0)
                nx=x+hx*dt+cos*(motor.Accel*mdt*mdt*0.5)
                ny=y+vy*dt+sin*(motor.Accel*mdt*mdt*0.5)
                hx=hx+cos*(motor.Accel*mdt)
                vy=vy+sin*(motor.Accel*mdt)
            else
                local nhx,nvy=hx*damp,vy*damp-fall
                nx=x+(hx+nhx)*0.5*dt
                ny=y+(vy+nvy)*0.5*dt
                hx,vy=nhx,nvy
            end
            if nx>=distance and nx>x+1e-9 then
                local f=math.clamp((distance-x)/(nx-x),0,1)
                return y+(ny-y)*f,t+dt*f
            end
            x,y,t=nx,ny,t+dt
            if distance>0.05 and hx<=0.001 then break end
        end
        return nil,nil
    end
    -- Lowest launch pitch whose round reaches the target's horizontal distance at
    -- the requested height rise. Returns pitch (radians) and the arrival time.
    local function roundPitch(flight,speed,distance,rise,maxTime)
        local previous=nil
        local function evaluate(pitch)
            local y,time=roundCross(flight,speed,pitch,distance,maxTime)
            if not y then return nil,nil end
            return y-rise,time
        end
        for step=0,11 do
            local pitch=math.rad(-50+step*10)
            local err,time=evaluate(pitch)
            if err and err>=0 then
                if not previous then return pitch,time end
                local low,high=previous,pitch
                local highTime=time
                for _=1,10 do
                    local mid=(low+high)*0.5
                    local midError,midTime=evaluate(mid)
                    if midError and midError>=0 then
                        high,highTime=mid,midTime
                    else
                        low=mid
                    end
                end
                return high,highTime
            end
            previous=pitch
        end
        return nil,nil
    end
    function R:aimPart(entry)
        return entry.Model:FindFirstChild(self.settings.aimPart=="头部" and "Head" or "UpperTorso") or entry.Root
    end
    function R:aimOrigin(gun)
        local character,_,root=self:body()
        if not character or not root then return nil end
        local now=os.clock()
        local round=gun and gun.Round or nil
        local cache=self.aimOriginCache
        if cache and cache.Character==character and cache.Round==round and cache.At and now-cache.At<0.05 and C.vector(cache.Origin) then
            return cache.Origin
        end
        local origin
        local presentation=self:module("GunPresentation")
        if type(presentation)=="table" then
            if round and type(presentation.GetLaunch)=="function" then
                local ok,value=pcall(presentation.GetLaunch,character,1)
                if ok and C.vector(value) then origin=value end
            end
            if not origin and type(presentation.GetMuzzle)=="function" then
                local ok,value=pcall(presentation.GetMuzzle,character)
                if ok and C.vector(value) then origin=value end
            end
        end
        if not origin then
            local head=character:FindFirstChild("Head")
            if head and C.vector(head.Position) then origin=head.Position
            else origin=root.Position+Vector3.new(0,1.5,0) end
        end
        self.aimOriginCache={Character=character,Round=round,At=now,Origin=origin}
        return origin
    end
    function R:targetMotion(entry,part)
        local velocity=entry.Root and entry.Root.AssemblyLinearVelocity
        local replication=self:module("Replication")
        if replication and type(replication.GetVelocity)=="function" then
            local ok,value=pcall(replication.GetVelocity,entry.Model)
            if ok and C.vector(value) then velocity=value end
        end
        if not C.vector(velocity) then velocity=Vector3.new(0,0,0) end
        local acceleration=Vector3.new(0,0,0)
        local humanoid=entry.Humanoid
        if humanoid and humanoid.Sit~=true and humanoid.FloorMaterial==Enum.Material.Air then
            local gravity=self.Services.Workspace.Gravity
            if C.finite(gravity) and gravity>0 then acceleration=Vector3.new(0,-gravity,0) end
        end
        return velocity,acceleration
    end
    function R:predictRound(entry,part,gun,origin,velocity,acceleration)
        local raw=part.Position
        local rules=self:module("ThrowRules")
        local item=rules and type(rules.Get)=="function" and rules.Get(gun.Round)
        local flight=type(item)=="table" and item.Flight or nil
        if type(flight)~="table" or flight.Bounce or flight.Seek then return raw end
        local speed=gun.Projectile and gun.Projectile.Speed
        if not C.finite(speed) or speed<=1 then return raw end
        local maxTime=C.finite(flight.MaxFlight) and math.clamp(flight.MaxFlight,0.2,6) or 4
        local now=os.clock()
        local cache=self.roundCache
        if cache and cache.Model==entry.Model and cache.Gun==gun and cache.At and now-cache.At<0.08
            and C.vector(cache.Origin) and (cache.Origin-origin).Magnitude<1.5 and C.vector(cache.Offset) then
            return raw+cache.Offset
        end
        local solved,solvedPitch=nil,nil
        local candidate=raw
        for _=1,3 do
            local dx,dz=candidate.X-origin.X,candidate.Z-origin.Z
            local distance=math.sqrt(dx*dx+dz*dz)
            if distance<0.5 then break end
            local pitch,time=roundPitch(flight,speed,distance,candidate.Y-origin.Y,maxTime)
            if not pitch or not time then break end
            solved,solvedPitch=candidate,pitch
            local moved=raw+velocity*time+acceleration*(time*time*0.5)
            if (moved-candidate).Magnitude<0.25 then break end
            candidate=moved
        end
        if not solved then return raw end
        local dx,dz=solved.X-origin.X,solved.Z-origin.Z
        local distance=math.sqrt(dx*dx+dz*dz)
        if distance<0.5 then return raw end
        local azimuth=Vector3.new(dx/distance,0,dz/distance)
        local aim=origin+(azimuth*math.cos(solvedPitch)+Vector3.new(0,1,0)*math.sin(solvedPitch))*distance
        self.roundCache={Model=entry.Model,Gun=gun,Origin=origin,At=now,Offset=aim-raw}
        return aim
    end
    function R:predictPoint(entry,part,gun)
        local raw=part.Position
        local origin=self:aimOrigin(gun)
        if not origin then return raw end
        local velocity,acceleration=self:targetMotion(entry,part)
        if gun.Round then
            if gun.Stream then return raw end
            return self:predictRound(entry,part,gun,origin,velocity,acceleration)
        end
        if gun.Stream then return raw end
        local projectile=gun.Projectile
        if type(projectile)~="table" or not C.finite(projectile.Speed) or projectile.Speed<=1 then return raw end
        local gravity=C.finite(projectile.Gravity) and math.max(0,projectile.Gravity) or 0
        local speed=projectile.Speed
        local maxRange=C.finite(projectile.Range) and projectile.Range>0 and projectile.Range or nil
        local maxFlight=maxRange and maxRange/speed or nil
        local point=raw
        local flight
        if self.settings.bulletTeleport and bulletTeleportable(gun) then
            -- The claim resolves on the next heartbeat against the pose rendered now;
            -- only the aim-tick / claim-frame delay needs a lead, not the bullet flight.
            point=raw+velocity*TELEPORT_LEAD+acceleration*(TELEPORT_LEAD*TELEPORT_LEAD*0.5)
            flight=bulletFlight(origin,point,speed,gravity)
        else
            local t=bulletFlight(origin,raw,speed,gravity)
            if t then
                for _=1,4 do
                    local nextPoint=raw+velocity*t+acceleration*(t*t*0.5)
                    local nextTime=bulletFlight(origin,nextPoint,speed,gravity)
                    if not nextTime then break end
                    point,flight=nextPoint,nextTime
                    t=nextTime
                end
            end
        end
        if not flight or flight<=0 then return raw end
        if maxFlight and flight>maxFlight+1e-3 then return raw end
        local drop=gravity>0 and gravity*flight*flight*0.5 or 0
        return point+Vector3.new(0,drop,0)
    end
    function R:restoreMelee()
        local hook=self.meleeHook
        if not hook then return true end
        hook.Enabled=false
        local failed={}
        for i=#hook.References,1,-1 do
            local reference=hook.References[i]
            local ok=pcall(function()
                if debug.getupvalues(reference.Function)[reference.Index]==reference.Value then
                    debug.setupvalue(reference.Function,reference.Index,reference.Native)
                    assert(debug.getupvalues(reference.Function)[reference.Index]==reference.Native,"近战引用恢复失败")
                end
            end)
            if not ok then failed[#failed+1]=reference end
        end
        hook.References=failed
        if #failed==0 then self.meleeHook=nil;return true end
        self:issue("meleeRange","部分近战引用尚未恢复")
        return false
    end
    function R:updateMelee()
        local st=self.settings
        C.fistSettings(st)
        local fistEnabled=st.fistRange or st.fistSpeed
        self.status.FistRange=fistEnabled and "等待装备拳头" or "已关闭"
        self.status.MeleeRange=st.meleeRange and "等待装备近战武器" or "已关闭"
        if not fistEnabled and not st.meleeRange then assert(self:restoreMelee(),"近战引用恢复失败");return end
        assert(type(debug.getupvalues)=="function" and type(debug.setupvalue)=="function","近战适配需要 debug.getupvalues / debug.setupvalue")
        local inventory=self:need("Inventory",{"GetEquippedItem"})
        local character=self:body()
        local item=inventory.GetEquippedItem()
        if not character or item=="Fists" and not fistEnabled or item~="Fists" and not st.meleeRange then
            assert(self:restoreMelee(),"近战引用恢复失败");return
        end
        local client=self:need("MeleeClient",{"Init"})
        local native=self:need("MeleeRules",{"Get","For","Swing","Reaches","Clear"})
        local normal=native.Get(item)
        if not normal then assert(self:restoreMelee(),"近战引用恢复失败");return end
        local flag=item=="Fists" and "fistRange" or "meleeRange"
        local scale=item=="Fists" and (st.fistRange and st.fistScale or 1) or st.meleeScale
        local timing=item=="Fists" and st.fistSpeed and {Interval=st.fistInterval,Action=st.fistAction,Recovery=st.fistRecovery} or nil
        local status=item=="Fists" and "FistRange" or "MeleeRange"
        local brawl=item=="Fists" and native.Brawl or nil
        local npc=item=="SupeSlayer" and self:need("NPCCombat",{"OnSwing"}) or nil
        local punch=timing and self:need("SuperPunchRules",{"Heavy"}) or nil
        assert(type(normal)=="table" and (item~="Fists" or type(brawl)=="table"),"普通 / Brawl 近战定义不可用")
        local function copies()
            if item=="Fists" then
                local transformed,heavyBases={},{}
                for _,source in ipairs({normal,brawl}) do
                    local ranged=C.fists(source,scale)
                    local copy=timing and C.fistTiming(ranged,timing) or ranged
                    transformed[source]=copy
                    if timing then heavyBases[copy.Heavy]={Native=ranged.Heavy,Action=timing.Action} end
                end
                return transformed,{},nil,heavyBases
            end
            local copy,cuts=C.melee(normal,scale)
            local sweep
            if next(cuts) then
                local deps={BladeSweep=self:need("BladeSweep",{"Path","Span","Planted"}),Body=self:need("Body",{"Part"}),
                    HitBody=self:need("HitBody",{"Standard","Boxes","Ray"}),CustomAnimation=self:need("CustomAnimation",{"PosedCFrame"}),Constants=self:need("LimbConstants")}
                sweep=self.MakeMeleeSweep(deps,scale)
            end
            return {[normal]=copy},cuts,sweep
        end
        local hook=self.meleeHook
        if hook and (hook.Item~=item or hook.Punch~=punch) then assert(self:restoreMelee(),"切换拳速 / 武器时近战引用恢复失败");hook=nil end
        local function describe()
            local text=string.format("%s · 水平范围 %.1f 倍",item,scale)
            if timing then text..=string.format("\n间隔加速 %.1f · 动作 %.1f · 收招保留 %.2f",timing.Interval,timing.Action,timing.Recovery) end
            self.status[status]=text
        end
        if hook then
            assert(hook.Enabled,"旧近战引用未恢复，不能重新接入")
            assert(hook.Native==native and hook.Client==client and hook.NPC==npc and hook.Normal==normal and hook.Brawl==brawl,"近战模块或定义已改变，已暂停范围修改")
            for _,reference in ipairs(hook.References) do
                assert(debug.getupvalues(reference.Function)[reference.Index]==reference.Value,"近战接口已被其他代码接管")
            end
            local prior=hook.Timing
            local timingChanged=(prior==nil)~=(timing==nil) or timing and (not prior or prior.Interval~=timing.Interval or prior.Action~=timing.Action or prior.Recovery~=timing.Recovery)
            if hook.Scale~=scale or timingChanged then
                hook.Copies,hook.Cuts,hook.Sweep,hook.HeavyBases=copies();hook.Scale=scale;hook.Timing=timing
            end
            describe()
            return
        end
        local transformed,cuts,sweep,heavyBases=copies()
        hook={Native=native,Client=client,NPC=npc,Normal=normal,Brawl=brawl,Proxy=table.clone(native),References={},Enabled=true,Scale=scale,Item=item,Flag=flag,
            Copies=transformed,Cuts=cuts,Sweep=sweep,Timing=timing,Punch=punch,HeavyBases=heavyBases}
        local function active()
            local selected=item=="Fists" and (self.settings.fistRange or self.settings.fistSpeed) or item~="Fists" and self.settings.meleeRange
            return hook.Enabled and self.running and selected and not self:blocked() and self:body()~=nil and inventory.GetEquippedItem()==item
        end
        local function fail(message)
            hook.Enabled=false
            if item=="Fists" then self:off("fistRange",message);self:off("fistSpeed",message,true)
            else self:off(flag,message) end
        end
        hook.Proxy.For=function(actor,definition)
            local effective=native.For(actor,definition)
            if not active() or actor~=self.Player.Character then return effective end
            if definition~=native.Get(item) or not effective or effective.Item~=item then return effective end
            local copy=hook.Copies[effective]
            if not copy then
                fail("近战定义在运行期间改变，已暂停适配")
                return effective
            end
            return copy
        end
        hook.Proxy.Reaches=function(origin,target,box,model,velocity)
            local record=hook.Cuts[box]
            if not record then return native.Reaches(origin,target,box,model,velocity) end
            if not active() then return native.Reaches(origin,target,record.Native,model,velocity) end
            local result=table.pack(pcall(function()
                if not native.Reaches(origin,target,record.Uncut,model,velocity) then return false,nil end
                local hit=hook.Sweep(box.Cut,origin,target,model,velocity)
                if not hit or not native.Clear(origin,hit.Point) then return false,nil end
                local contact=table.clone(hit)
                contact.Point=target:PointToObjectSpace(hit.Point)
                contact.Way=target:VectorToObjectSpace(hit.Way)
                return true,contact
            end))
            if not result[1] then
                fail("近战刀轨计算失败，已回落原生："..tostring(result[2]))
                return native.Reaches(origin,target,record.Native,model,velocity)
            end
            return table.unpack(result,2,result.n)
        end
        if punch then
            hook.PunchProxy=table.clone(punch)
            hook.PunchProxy.Heavy=function(source,style)
                local record=hook.HeavyBases[source]
                if not record then return punch.Heavy(source,style) end
                if not active() or not self.settings.fistSpeed then return punch.Heavy(record.Native,style) end
                local result=punch.Heavy(source,style)
                -- Native SuperPunch.Heavy replaces ClipSpeed with HeavyPace.
                -- Keep its style damage/cooldown behavior, then synchronize
                -- animation pace with the already adjusted contact timings.
                local copy=table.clone(result)
                copy.ClipSpeed=(result.ClipSpeed or 1)*record.Action
                return table.freeze(copy)
            end
        end
        local replacements={[native]=hook.Proxy}
        if punch then replacements[punch]=hook.PunchProxy end
        local punchReferences,nativeReferences=0,0
        -- Follow only this client module's function upvalues. Do not rewrite
        -- the frozen shared module or references in unrelated consumers.
        local functions,seen={},{}
        for _,value in pairs(client) do if type(value)=="function" then functions[#functions+1]=value end end
        if npc then for _,value in pairs(npc) do if type(value)=="function" then functions[#functions+1]=value end end end
        local head,visited=1,0
        while head<=#functions do
            local fn=functions[head];head+=1
            if not seen[fn] then
                visited+=1;assert(visited<=360,"近战函数布局超出已支持的扫描范围")
                seen[fn]=true
                local ok,values=pcall(debug.getupvalues,fn)
                if ok and type(values)=="table" then
                    for index,value in pairs(values) do
                        if replacements[value] then
                            assert(type(index)=="number","执行器上值索引格式不匹配")
                            hook.References[#hook.References+1]={Function=fn,Index=index,Native=value,Value=replacements[value]}
                            if value==punch then punchReferences+=1 end
                            if value==native then nativeReferences+=1 end
                        elseif type(value)=="function" and not seen[value] then functions[#functions+1]=value end
                    end
                end
            end
        end
        assert(nativeReferences>0,"Client/Melee 的近战选择引用布局不匹配")
        if punch then assert(punchReferences>0,"Client/Melee 缺少已确认的 SuperPunch 引用，无法同步重拳动作") end
        self.meleeHook=hook
        local ok,message=pcall(function()
            for _,reference in ipairs(hook.References) do
                local value=debug.getupvalues(reference.Function)[reference.Index]
                assert(value==reference.Native or value==reference.Value,"近战引用在接入期间改变")
                debug.setupvalue(reference.Function,reference.Index,reference.Value)
                assert(debug.getupvalues(reference.Function)[reference.Index]==reference.Value,"近战引用写入失败")
            end
        end)
        if not ok then self:restoreMelee();error(message,0) end
        describe()
    end
    local priorSetting=R.onSetting
    R.onSetting=function(self,name,value)
        if priorSetting then priorSetting(self,name,value) end
        if name=="fistRange" or name=="fistScale" or name=="fistSpeed" or name=="fistInterval" or name=="fistAction" or name=="fistRecovery" or name=="meleeRange" or name=="meleeScale" then self:updateMelee() end
    end
    R:every("combat/melee",0.2,function() R:updateMelee() end,{"fistRange","fistSpeed","meleeRange"})
    local inputState={}
    function R:input(name,down)
        if inputState[name]==down or not down and not inputState[name] then return end
        local action=self:need("Action",{name=="primary" and "FireInputAction" or "FireInputAction"})
        local signal=action[name=="primary" and "PrimaryInput" or "SecondaryInput"]
        assert(signal and type(signal.Fire)=="function","缺少原生输入信号")
        signal:Fire(down,{Source="Synthetic",SourceId="Place832Obs:"..name})
        inputState[name]=down
    end
    function R:releaseInputs()
        for name,down in pairs(inputState) do if down then pcall(self.input,self,name,false) end end
    end
    function R:gunState()
        if type(debug.getupvalues)~="function" then return nil end
        local character=self.Player.Character
        local inventory=self:module("Inventory")
        local equipped=inventory and inventory.GetEquippedItem()
        local state=self.gunCache
        if state and state.Rig==character and type(state.Gun)=="table" and state.ItemId==equipped and os.clock()<(self.nextGunScan or 0) then return state end
        if os.clock()<(self.nextGunScan or 0) then return nil end
        self.nextGunScan=os.clock()+0.2
        local module=self:module("Guns")
        if not module then return nil end
        self.gunCache=self:walk(module,function(value)
            return type(value)=="table" and rawget(value,"Rig")==character and type(rawget(value,"Gun"))=="table" and rawget(value,"ItemId")==equipped and equipped~=nil
        end)
        return self.gunCache
    end
    function R:gunDefinition()
        local state=self:gunState()
        if state then return state.Gun end
        local inventory,gunsmith=self:module("Inventory"),self:module("Gunsmith")
        if inventory and gunsmith then return gunsmith.For(self.Player,inventory.GetEquippedItem()) end
        return nil
    end
    function R:predicted(entry,part)
        part=part or self:aimPart(entry)
        local point=part.Position
        local gun=self:gunDefinition()
        if self.settings.prediction and gun then
            local ok,value=pcall(self.predictPoint,self,entry,part,gun)
            if ok and C.vector(value) then point=value end
        end
        return point,part
    end
    function R:visible(entry,point)
        local camera=S.Workspace.CurrentCamera
        if not camera then return false end
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        local excluded={camera};if self.Player.Character then excluded[#excluded+1]=self.Player.Character end
        params.FilterDescendantsInstances=excluded
        local result=S.Workspace:Raycast(camera.CFrame.Position,point-camera.CFrame.Position,params)
        return not result or result.Instance:IsDescendantOf(entry.Model)
    end
    function R:wallEstimate(entry,point)
        local gun=self:gunDefinition()
        if not gun or type(gun.Projectile)~="table" then return nil,"未持枪" end
        local ballistics=self:need("Ballistics",{"Path","Walk"})
        local camera=S.Workspace.CurrentCamera
        if not camera then return nil,"等待镜头" end
        local origin=camera.CFrame.Position
        local delta=point-origin
        if delta.Magnitude<0.1 then return nil,"目标过近" end
        local projectile=gun.Projectile
        if not C.finite(projectile.Speed) or projectile.Speed<=0 or not C.finite(projectile.Gravity) then return nil,"弹道字段不匹配" end
        local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
        local excluded={camera};if self.Player.Character then excluded[#excluded+1]=self.Player.Character end
        params.FilterDescendantsInstances=excluded
        local path=ballistics.Path(origin,delta.Unit,projectile)
        local penetration=projectile.Penetration or {}
        local hit,_,walls=ballistics.Walk(path,0,math.min(delta.Magnitude+4,projectile.Range or 1000)/projectile.Speed,params,penetration.Walls or 0,penetration.Depth or 0)
        local reached=hit and hit.Instance:IsDescendantOf(entry.Model)
        local damage=reached and (gun.Damage or 0)*(penetration.Keep or 1)^#walls or 0
        return {Reached=reached==true,Damage=damage,Walls=#walls,Point=point,Origin=origin,At=os.clock()}
    end
    local autoWallCache=setmetatable({},{__mode="k"})
    function R:autoWallCheck(entry,point)
        local gun=self:gunDefinition()
        local camera=S.Workspace.CurrentCamera
        if not gun or not camera or type(entry)~="table" or not entry.Model or not C.vector(point) then return nil end
        local now=os.clock()
        local record=autoWallCache[entry.Model]
        if record and now-record.At<0.12 and record.Gun==gun and C.vector(record.Point) and (record.Point-point).Magnitude<1.5 then
            return record.Result
        end
        local ok,result=pcall(self.wallEstimate,self,entry,point)
        if not ok then result=nil end
        autoWallCache[entry.Model]={At=now,Gun=gun,Point=point,Result=result}
        return result
    end
    function R:updateAutoWallTarget(target)
        self.autoWallTarget=nil
        if not self.settings.autoWall or not target or not target.Model or not target.Part then return nil end
        if self:visible(target,target.Part.Position) then return nil end
        local info=self:autoWallCheck(target,target.Part.Position)
        if info and info.Reached and (info.Walls or 0)>0 and (info.Damage or 0)>0 then
            self.autoWallTarget={Model=target.Model,At=os.clock(),Damage=info.Damage,Walls=info.Walls}
            return self.autoWallTarget
        end
        return nil
    end
    -- Ragebot ("ragebot"): 360-degree silent-lock target selection. Unlike
    -- screen-space aimbot scoring, it ranks every non-friendly live target in
    -- range by distance (optionally preferring visible targets first) and
    -- returns a compensated lock point without needing the target on screen or
    -- in front of the camera. Firing still goes through the native pipeline.
    function R:selectRageTarget()
        local _,_,root=self:body()
        if not root then return nil end
        local settings=self.settings
        local maxRange=tonumber(settings.ragebotRange) or settings.range or 700
        local best=nil
        for _,entry in ipairs(self.actors or {}) do
            local model=entry.Model
            if model and entry.Root and entry.Humanoid and entry.Humanoid.Health>0 and not entry.Friendly
                and model:GetAttribute("Dead")~=true and model.Parent
                and (entry.NPC and settings.ragebotNPCs or not entry.NPC and settings.ragebotPlayers) then
                local rawPart=entry.Root
                if rawPart.Position then
                    local distance=(rawPart.Position-root.Position).Magnitude
                    if distance<=maxRange then
                        local part=self:aimPart(entry)
                        local partPos=part.Position or rawPart.Position
                        local los=not settings.wallCheck or self:visible(entry,partPos)
                        local wallInfo=nil
                        if not los and settings.ragebotWall then
                            wallInfo=self:autoWallCheck(entry,partPos)
                            if not (wallInfo and wallInfo.Reached and (wallInfo.Damage or 0)>0) then wallInfo=false end
                        end
                        if los or wallInfo then
                            local score=distance
                            if settings.ragebotVisibleFirst and not los then score=score+maxRange end
                            if not best or score<best.Score then
                                best={Entry=entry,Part=part,Raw=partPos,Distance=distance,LOS=los,WallInfo=wallInfo,Score=score}
                            end
                        end
                    end
                end
            end
        end
        if not best then return nil end
        local entry=best.Entry
        local point,part=self:predicted(entry,best.Part)
        entry.Point,entry.Part,entry.Distance,entry.WallInfo=point,part,best.Distance,best.WallInfo
        best.LockEntry=entry
        self.ragebotTarget={Model=entry.Model,Root=entry.Root,Part=part,Point=point,Distance=best.Distance,NPC=entry.NPC,Humanoid=entry.Humanoid,Player=entry.Player,Friendly=false}
        return self.ragebotTarget
    end
    function R:selectTarget(npcOnly)
        local camera=S.Workspace.CurrentCamera
        local _,_,root=self:body()
        if not camera or not root then return nil end
        local mouse=S.Input:GetMouseLocation()-(S.Gui:GetGuiInset())
        local best,score=nil,math.huge
        for _,entry in ipairs(self.actors) do
            local allowed=npcOnly and entry.NPC or not npcOnly and ((entry.NPC and self.settings.espNPCs) or (not entry.NPC and self.settings.espPlayers))
            if allowed and not entry.Friendly and entry.Model.Parent and entry.Humanoid.Health>0 then
                local distance=(entry.Root.Position-root.Position).Magnitude
                if distance<= (npcOnly and self.settings.farmRange or self.settings.range) then
                    -- Score and visibility use the rendered pose; the compensated
                    -- aim point is solved once for the chosen target below.
                    local part=self:aimPart(entry)
                    local current=part.Position
                    local pixel,onScreen=camera:WorldToViewportPoint(current)
                    local pixels=(Vector2.new(pixel.X,pixel.Y)-mouse).Magnitude
                    local visible=not self.settings.wallCheck or self:visible(entry,current)
                    local wallAllowed=false
                    if not visible and self.settings.autoWall then
                        local info=self:autoWallCheck(entry,current)
                        if info and info.Reached and (info.Walls or 0)>0 and (info.Damage or 0)>0 then
                            wallAllowed=true
                        end
                    end
                    if (npcOnly or onScreen and pixels<=self.settings.fov) and (visible or wallAllowed or self.settings.wallPreview and self.wall and self.wall.Model==entry.Model and self.wall.Reached and self.wall.Damage>=self.settings.minDamage) then
                        local value=npcOnly and distance or pixels
                        if self.settings.smartTarget then
                            local priority=1
                            local maxHealth=entry.Humanoid.MaxHealth
                            local ratio=maxHealth>0 and entry.Humanoid.Health/maxHealth or 1
                            if ratio<=0.35 then priority*=0.65 elseif ratio<=0.7 then priority*=0.85 end
                            local model=entry.Model
                            if model:GetAttribute("Downed")==true or model:GetAttribute("Stunned")==true or model:GetAttribute("Ragdolled")==true
                                or model:GetAttribute("Cuffed")~=nil or model:GetAttribute("Grabbed")~=nil then priority*=0.7 end
                            if model:GetAttribute("Cloak")~=nil then priority*=0.75 end
                            if model:GetAttribute("Power")~=nil then priority*=0.85 end
                            local suspect=entry.Player or S.Players:GetPlayerFromCharacter(model)
                            if suspect and suspect:GetAttribute("PoliceWanted")==true then priority*=0.85 end
                            value*=priority
                        end
                        if value<score then
                            score=value
                            best={Model=entry.Model,Root=entry.Root,Part=part,Point=current,NPC=entry.NPC,Distance=distance,Humanoid=entry.Humanoid,Player=entry.Player,Friendly=entry.Friendly}
                        end
                    end
                end
            end
        end
        if best then
            local point,part=self:predicted(best,best.Part)
            best.Point,best.Part=point,part
        end
        return best
    end
    -- Mirror the current snapshot's AimProvider table API; preserve native
    -- origin, input metadata and the complete native firing/network pipeline.
    function R:installAim()
        if self.ledger.Groups.aim then assert(self.ledger:owned("aim"),"瞄准接口所有权改变");return end
        local provider=self:need("AimProvider",{"GetAimRay","GetAimPoint","GetAimCFrame"})
        local nativeRay,nativePoint,nativeFrame=provider.GetAimRay,provider.GetAimPoint,provider.GetAimCFrame
        local function selected()
            if R:blocked() or not R:body() then return nil end
            local inventory=R:module("Inventory")
            local equipped=inventory and inventory.GetEquippedItem()
            local laser,tk=R:module("LaserRules"),R:module("TKRules")
            if R.advAimEnabled and R.advAimTarget then return R.advAimTarget end
            if R.settings.laser and laser and equipped==laser.ITEM then return R.target end
            if R.settings.tk and tk and equipped==tk.ITEM then return R.tkTarget or R.target end
            return R:silentLockTarget()
        end
        local ok,message=pcall(function()
            R:patch("aim",provider,"GetAimRay",function(...)
                local native=nativeRay(...)
                local target=selected()
                if target and type(native)=="table" and C.vector(native.Origin) then
                    local delta=target.Point-native.Origin
                    if delta.Magnitude>0.01 then
                        local copy=table.clone(native);copy.Direction=delta.Unit;copy.LockPoint=target.Point;return copy
                    end
                end
                return native
            end)
            R:patch("aim",provider,"GetAimPoint",function(...)
                local target=selected()
                if target then return target.Point,nil end
                return nativePoint(...)
            end)
            R:patch("aim",provider,"GetAimCFrame",function(...)
                local target=selected()
                if target then local ray=nativeRay(...);return CFrame.lookAt(target.Point,target.Point+ray.Direction) end
                return nativeFrame(...)
            end)
        end)
        if not ok then self.ledger:restore("aim");error(message,0) end
    end
    R:every("combat/targets",0.04,function()
        if R:blocked() then R:restoreSilentBulletHooks();R.target=nil;R.autoWallTarget=nil;R:releaseInputs();return end
        local st=R.settings
        local taskFight=R.taskNeedsKill and R:taskNeedsKill()
        if not (st.aim or st.silent or st.ragebot or st.autoCombat or st.trigger or st.autoWall or st.farm or st.manager or st.tk or st.laser or st.wallPreview or R.advAimEnabled or st.smartTarget or st.autoThrow or st.autoCombo or st.autoPowers or st.autoCloak or st.autoTrain or st.autoSilk or st.teleportAim or st.skillSilentAim or st.bulletTeleport or st.muzzlePeek or st.muzzleExtend or taskFight) then R:restoreSilentBulletHooks();R.target=nil;R.ragebotTarget=nil;R.autoWallTarget=nil;return end
        R.target=R:selectTarget(st.farm or R.activeJob=="farm" or taskFight)
        if st.ragebot then
            R.ragebotTarget=R:selectRageTarget()
            if not R.target and R.ragebotTarget then R.target=R.ragebotTarget end
        else R.ragebotTarget=nil end
        if st.autoWall then R:updateAutoWallTarget(R.target) else R.autoWallTarget=nil end
        local closeMuzzleMode=st.bulletTeleport and st.bulletTeleportMode=="枪口贴近"
        local silentWantsBullet=(st.silent or st.ragebot) and st.silentMode=="改子弹" and not closeMuzzleMode
        if st.tk or st.laser or R.advAimEnabled or ((st.silent or st.ragebot) and not silentWantsBullet) then R:installAim() else R.ledger:restore("aim") end
        if silentWantsBullet then R:installSilentBulletHooks() else R:restoreSilentBulletHooks() end
    end,{"aim","silent","ragebot","autoCombat","trigger","autoWall","tk","laser","farm","manager","wallPreview","autoThrow","autoCombo","autoPowers","autoCloak","autoTrain","autoSilk","teleportAim","skillSilentAim","smartTarget","bulletTeleport","muzzleExtend","muzzlePeek","tasks"})
    R:every("combat/gun",0.2,function()
        local st=R.settings
        if not st.weaponMods and not st.fullAuto and not st.infiniteAmmo then R.ledger:restore("gun");R.gunPatchState=nil;return end
        assert(type(debug.getupvalues)=="function","缺少 debug.getupvalues，无法核对当前持枪状态")
        local state=R:gunState()
        if not state then return end
        if R.gunPatchState==state and R.gunPatchRevision==R.revision then
            assert(R.ledger:owned("gun"),"枪械定义已被其他代码修改");return
        end
        R.ledger:restore("gun")
        local options=table.clone(st)
        if not st.weaponMods then
            options.rateScale=1;options.reloadScale=1;options.recoilScale=1;options.spreadScale=1
            options.zeroGunSway=false;options.weaponDamageScale=1;options.weaponHeadScale=1;options.weaponPierce=0
            options.weaponProjectileScale=1;options.weaponPelletScale=1;options.weaponRangeScale=1
        end
        local definitions=R:need("GunDefs",{"Get","Retune"})
        local gunsmith=R:need("Gunsmith",{"For"})
        local native=definitions.Get(state.ItemId)
        assert(type(native)=="table" and type(definitions.All)=="table","原生武器定义目录不匹配")
        local definition=C.weapon(native,options)
        local ok,message=pcall(function()
            -- Refresh() compares its live Gun with Gunsmith.For by identity.
            -- Change the native base entry first, then ask Gunsmith to rebuild
            -- the effective attachment definition and use that same identity.
            R:patch("gun",definitions.All,state.ItemId,definition)
            local effective=gunsmith.For(R.Player,state.ItemId)
            assert(type(effective)=="table","有效枪械定义构建失败")
            R:patch("gun",state,"Gun",effective)
        end)
        if not ok then R.ledger:restore("gun");error(message,0) end
        R.gunPatchState,R.gunPatchRevision=state,R.revision
    end,{"weaponMods","fullAuto","infiniteAmmo"})
    R:every("combat/act",0.03,function(dt)
        local st=R.settings
        local target=(st.ragebot and R.ragebotTarget) or R.target or R.tkTarget
        local _,humanoid=R:body()
        if R:blocked() or not humanoid or not target or not target.Model.Parent or target.Humanoid and target.Humanoid.Health<=0 then R:releaseInputs();return end
        local farm=st.farm or R.activeJob=="farm"
        local taskFight=R.taskNeedsKill and R:taskNeedsKill()
        local autoWallHit=st.autoWall and R.autoWallTarget and target and R.autoWallTarget.Model==target.Model and os.clock()-R.autoWallTarget.At<0.35
        local rageFire=st.ragebot and R.ragebotTarget~=nil and R:ragebotShouldFire(R.ragebotTarget)
        local fire=st.autoCombat or st.trigger or farm or taskFight or autoWallHit or rageFire
        local laser,tk=R:module("LaserRules"),R:module("TKRules")
        local inventory=R:module("Inventory")
        local equipped=inventory and inventory.GetEquippedItem()
        local laserActive=st.laser and laser and equipped==laser.ITEM
        local tkActive=st.tk and tk and equipped==tk.ITEM
        fire=fire or laserActive and st.laserFire or tkActive and st.tkAutoGrab
        if farm and (not target.NPC or target.Distance>math.max(60,st.farmDistance*2)) then fire=false end
        if st.trigger and not st.autoCombat and not farm and not st.silent and not taskFight and not autoWallHit and not rageFire then
            local cam=S.Workspace.CurrentCamera
            local raw=target.Part and target.Part.Position or target.Point
            local aim=raw-cam.CFrame.Position
            if aim.Magnitude>0.1 and math.deg(math.acos(math.clamp(cam.CFrame.LookVector:Dot(aim.Unit),-1,1)))>1.5 then fire=false end
        end
        local gun=R:gunDefinition()
        if not gun and not laserActive and not tkActive then fire=false end
        local aimModule=R:module("Aim")
        if fire and st.autoScope and gun and gun.Scope and aimModule and not aimModule.IsIn() then
            if not R.scopeUntil or os.clock()>R.scopeUntil+0.4 then
                R:input("secondary",false);R:input("secondary",true);R.scopeUntil=os.clock()+0.12
            end
            fire=os.clock()>(R.scopeUntil or 0)
        else R:input("secondary",false) end
        if tkActive and st.tkThrow then
            local tkClient=R:module("TK")
            if tkClient and tkClient.Mode and tkClient.Mode()=="Holding" then R:input("primary",false);fire=false end
        end
        if fire and gun and gun.Mode=="Semi" then
            local interval=math.max(1/(gun.FireRate or 4),0.05)
            local phase=os.clock()%(interval+dt)
            R:input("primary",phase<interval)
        else R:input("primary",fire==true) end
    end,{"autoCombat","trigger","farm","tk","laser","tasks","autoWall"})
    R:every("powers/telekinesis",0.15,function()
        if not R.settings.tk or R:blocked() then R.tkTarget=nil;return end
        local character,_,root=R:body()
        if not character then R.tkTarget=nil;return end
        local client=R:need("TK",{"Mode","Init"})
        local rules=R:need("TKRules",{"Head","Reach"})
        local inventory=R:need("Inventory",{"GetEquippedItem"})
        if inventory.GetEquippedItem()~=rules.ITEM then R.tkTarget=nil;return end
        if client.Mode()=="Holding" then
            if R.target then R.tkTarget=R.target end
            return
        end
        if R.settings.tkMode=="敌人优先" and R.target then R.tkTarget=R.target;return end
        if not R.tkHelper then
            R.tkHelper=R:walk(client,function(value)
                return type(value)=="table" and type(rawget(value,"Gather"))=="function" and type(rawget(value,"OnPrimaryInput"))=="function" and type(rawget(value,"Choose"))=="function"
            end)
        end
        assert(R.tkHelper,"念力候选接口布局不匹配")
        local camera=S.Workspace.CurrentCamera
        if not camera then return end
        local candidates=R.tkHelper.Gather(character,camera.CFrame.Position,camera.CFrame.LookVector,rules.Head(root.CFrame),rules.Reach(character),math.rad(30))
        local best,score=nil,math.huge
        for _,candidate in ipairs(candidates or {}) do
            if C.vector(candidate.At) and candidate.K~=rules.KINDS.Body and candidate.K~=rules.KINDS.Pedestrian then
                local gap=candidate.Gap or math.huge
                if gap<score then score=gap;best=candidate.At end
            end
        end
        R.tkTarget=best and {Model=character,Root=root,Point=best,Distance=(best-root.Position).Magnitude} or R.target
    end,{"tk"})
    local function fovRing()
        if R.fovRing and R.fovGui and R.fovGui.Parent then return R.fovRing end
        local hidden=R.hiddenContainer and R.hiddenContainer(R)
        if not hidden then return nil end
        local ok,gui,ring=pcall(function()
            local screen=Instance.new("ScreenGui")
            screen.Name="Obs832Fov"
            screen.ResetOnSpawn=false
            screen.IgnoreGuiInset=true
            screen.DisplayOrder=952
            screen.Archivable=false
            local circle=Instance.new("Frame")
            circle.Name="Ring"
            circle.AnchorPoint=Vector2.new(0.5,0.5)
            circle.BackgroundTransparency=1
            circle.BorderSizePixel=0
            circle.Visible=false
            circle.Parent=screen
            local corner=Instance.new("UICorner")
            corner.CornerRadius=UDim.new(1,0)
            corner.Parent=circle
            local stroke=Instance.new("UIStroke")
            stroke.Color=Color3.fromRGB(160,135,255)
            stroke.Thickness=1
            stroke.Transparency=0
            stroke.Parent=circle
            screen.Parent=hidden
            return screen,circle
        end)
        if not ok or not gui or not ring then
            if ok and gui then pcall(function() gui:Destroy() end) end
            return nil
        end
        R.fovGui,R.fovRing=gui,ring
        R.fovLastX,R.fovLastY,R.fovLastD=nil,nil,nil
        return ring
    end
    R:every("combat/view",0.016,function(dt)
        local camera=S.Workspace.CurrentCamera
        local target=R.target
        if not camera then return end
        local st=R.settings
        if st.showFov and (st.aim or st.silent or st.autoCombat) then
            local ring=fovRing()
            if ring then
                local mouse=S.Input:GetMouseLocation()
                local diameter=math.max(2,st.fov*2)
                if R.fovLastX~=mouse.X or R.fovLastY~=mouse.Y then
                    R.fovLastX,R.fovLastY=mouse.X,mouse.Y
                    ring.Position=UDim2.fromOffset(mouse.X,mouse.Y)
                end
                if R.fovLastD~=diameter then
                    R.fovLastD=diameter
                    ring.Size=UDim2.fromOffset(diameter,diameter)
                end
                if not ring.Visible then ring.Visible=true end
            end
        elseif R.fovRing and R.fovRing.Visible then R.fovRing.Visible=false end
        local taskFight=R.taskNeedsKill and R:taskNeedsKill()
        local autoWallAim=st.autoWall and R.autoWallTarget and target and R.autoWallTarget.Model==target.Model
        local drivingAim=st.aim or st.autoCombat or st.laser or st.farm or R.activeJob=="farm" or taskFight or autoWallAim
        if target and drivingAim and not R:blocked() and (not st.aimHeld or st.autoCombat or st.farm or R.activeJob=="farm" or st.laser or taskFight or autoWallAim or S.Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)) then
            camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position,target.Point),1-math.exp(-st.smooth*dt))
        end
    end,{"aim","autoCombat","tasks","autoWall"})
    local function wallDraw()
        if R.wallGui and R.wallGui.Parent then return R.wallLine,R.wallText end
        local hidden=R.hiddenContainer and R.hiddenContainer(R)
        if not hidden then return nil end
        local ok,gui,line,text=pcall(function()
            local screen=Instance.new("ScreenGui")
            screen.Name="Obs832Wall"
            screen.ResetOnSpawn=false
            screen.IgnoreGuiInset=true
            screen.DisplayOrder=951
            screen.Archivable=false
            local line=Instance.new("Frame")
            line.Name="Line";line.AnchorPoint=Vector2.new(0.5,0.5)
            line.BackgroundColor3=Color3.fromRGB(255,255,255);line.BorderSizePixel=0;line.Visible=false;line.Parent=screen
            local label=Instance.new("TextLabel")
            label.Name="Damage";label.BackgroundTransparency=1;label.BorderSizePixel=0;label.TextSize=14
            label.Font=Enum.Font.GothamBold;label.TextStrokeTransparency=0;label.TextStrokeColor3=Color3.fromRGB(0,0,0)
            label.TextColor3=Color3.fromRGB(255,255,255);label.AnchorPoint=Vector2.new(0.5,0.5)
            label.Size=UDim2.fromOffset(260,18);label.Visible=false;label.Parent=screen
            screen.Parent=hidden
            return screen,line,label
        end)
        if not ok or not gui or not line or not text then
            if ok and gui then pcall(function() gui:Destroy() end) end
            return nil
        end
        R.wallGui,R.wallLine,R.wallText=gui,line,text
        return line,text
    end
    R:every("combat/wall",0.2,function()
        if not R.settings.wallPreview or R:blocked() then
            R.wall=nil
            if R.wallLine then R.wallLine.Visible=false end
            if R.wallText then R.wallText.Visible=false end
            return
        end
        local entry=R.target
        if not entry then
            -- Look at candidates independently of wall rejection to break the
            -- dependency between initial acquisition and penetration preview.
            local old=R.settings.wallCheck;R.settings.wallCheck=false
            local ok,value=pcall(R.selectTarget,R,false);R.settings.wallCheck=old
            if not ok then error(value,0) end
            entry=value
        end
        if not entry then return end
        local result=R:wallEstimate(entry,entry.Part.Position)
        R.wall=result
        if not result then return end
        result.Model=entry.Model
        local camera=S.Workspace.CurrentCamera
        local a,va=camera:WorldToViewportPoint(result.Origin+camera.CFrame.LookVector)
        local b,vb=camera:WorldToViewportPoint(result.Point)
        local line,text=wallDraw()
        if not line then return end
        local color=result.Reached and Color3.fromRGB(100,240,130) or Color3.fromRGB(255,110,110)
        line.BackgroundColor3=color
        line.Visible=va and vb
        if va and vb then
            local ax,ay,bx,by=a.X,a.Y,b.X,b.Y
            local dx,dy=bx-ax,by-ay
            line.Position=UDim2.fromOffset((ax+bx)/2,(ay+by)/2)
            line.Size=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy),2)
            line.Rotation=math.deg(math.atan2(dy,dx))
        end
        text.Visible=vb==true
        text.Position=UDim2.fromOffset(b.X,b.Y+20)
        text.TextColor3=color
        text.Text=string.format("穿透 %d 层 · 基础估伤 %.1f%s",result.Walls,result.Damage,result.Reached and "" or " · 遮挡")
    end,{"wallPreview"})
    -- Bullet teleport ("子弹传送"): move the outgoing bullet's origin next to the
    -- aimed target so neither the server's shot simulation nor the local Bullets
    -- walk has a flight phase to cover. Both the Fire packet (Network.Send) and
    -- the local visual/hit simulation (GunPresentation.Shot) receive the same
    -- shifted origin and direction; the server still validates line of sight, so
    -- shots through cover keep being rejected like native wall hits.
    function R:teleportSight(entry,origin,point)
        local delta=point-origin
        if delta.Magnitude<0.1 then return false end
        local params=RaycastParams.new()
        local list={}
        local workspaceRoot=S.Workspace
        local map=workspaceRoot:FindFirstChild("Map")
        map=map and map:FindFirstChild("Tangible")
        if map then list[#list+1]=map end
        for _,name in ipairs({"Entities","ClientRagdolls","Airdrops","Vehicles","Tram","Pedestrians","Motorists"}) do
            local folder=workspaceRoot:FindFirstChild(name)
            if folder then list[#list+1]=folder end
        end
        local misc=workspaceRoot:FindFirstChild("Misc")
        if misc and misc:FindFirstChild("Weapons") then list[#list+1]=misc.Weapons end
        if #list>0 then
            params.FilterType=Enum.RaycastFilterType.Include
            params.FilterDescendantsInstances=list
        else
            params.FilterType=Enum.RaycastFilterType.Exclude
            local character=self.Player.Character
            params.FilterDescendantsInstances=character and {character} or {}
        end
        local result=workspaceRoot:Raycast(origin,delta,params)
        return not result or result.Instance:IsDescendantOf(entry.Model)
    end
    function R:teleportShotTarget(origin,direction)
        local function resolve(entry)
            if not (entry and entry.Model and entry.Model.Parent and entry.Humanoid and entry.Humanoid.Health>0) then return nil end
            local part=entry.Part
            if not part or not C.vector(part.Position) then
                local ok,value=pcall(self.aimPart,self,entry)
                if not ok or not value or not C.vector(value.Position) then return nil end
                part=value
            end
            local aim=C.vector(entry.Point) and entry.Point or part.Position
            local delta=aim-origin
            local along=delta:Dot(direction)
            if along<=3 then return nil end
            local offset=(delta-direction*along).Magnitude
            if offset>2.5+along*0.06 then return nil end
            local ok,velocity,acceleration=pcall(self.targetMotion,self,entry,part)
            if not ok or not C.vector(velocity) then velocity=Vector3.new(0,0,0) end
            if not C.vector(acceleration) then acceleration=Vector3.new(0,0,0) end
            return part.Position+velocity*TELEPORT_LEAD+acceleration*(TELEPORT_LEAD*TELEPORT_LEAD*0.5)
        end
        local point=resolve(self.target)
        if point then return self.target,point end
        for _,entry in ipairs(self.actors or {}) do
            if not entry.Friendly and entry~=self.target then
                point=resolve(entry)
                if point then return entry,point end
            end
        end
        return nil
    end
    function R:teleportPacket(channel,payload)
        if not self.settings.bulletTeleport or self:blocked() then return nil end
        if channel~="Weapons" and channel~="WeaponsUnreliable" then return nil end
        if type(payload)~="table" or payload.A~="Fire" or not C.vector(payload.O) or not C.vector(payload.D) then return nil end
        local character=self.Player.Character
        if not character then return nil end
        local gun=self:gunDefinition()
        if not bulletTeleportable(gun) then return nil end
        local inventory=self:module("Inventory")
        local equipped=inventory and type(inventory.GetEquippedItem)=="function" and inventory.GetEquippedItem()
        if payload.G~=nil and equipped~=nil and payload.G~=equipped then return nil end
        local entry,point=self:teleportShotTarget(payload.O,payload.D)
        if not entry then return nil end
        local delta=point-payload.O
        local distance=delta.Magnitude
        if distance<3 then return nil end
        if not self:teleportSight(entry,payload.O,point) then return nil end
        local direction=delta.Unit
        local backoff=math.min(1.5,distance*0.2)
        local shifted=point-direction*backoff
        self.teleportShot={At=os.clock(),Rig=character,From=payload.O,Origin=shifted,Direction=direction,Model=entry.Model}
        local copy=table.clone(payload)
        copy.O=shifted
        copy.D=direction
        return copy
    end
    -- GunPresentation.Shot in this game is called dot-style:
    --   GunPresentation.Shot(Rig, O, D, onHit, seed, streamCb, hitOrigin, hitTime)
    -- Dot-style passes Rig first (8 arguments max); colon-style passes the table first (9).
    -- Handle both by inspecting argument 1 and forwarding all remaining arguments verbatim.
    local function wrapShotArgs(moduleTable,a1,a2,a3,a4,a5,a6,a7,a8,a9)
        if a1==moduleTable then
            -- Colon-style: Shot(self, rig, origin, direction, ...)
            return true,a2,a3,a4,a5,a6,a7,a8,a9
        end
        -- Dot-style: Shot(rig, origin, direction, ...)
        return false,a1,a2,a3,a4,a5,a6,a7,a8
    end
    -- Claim's Hit packet uses the captured scatter direction (upvalue Way/u391 in
    -- FireOne's closure) rather than Shot's direction argument. Swap matching
    -- Vector3 upvalues to the new direction while nativeOnHit runs, then restore.
    local function callWithHitDirection(onHit,newDir,oldDir,...)
        if type(onHit)~="function" or type(debug.getupvalues)~="function" or type(debug.setupvalue)~="function" then
            return onHit(...)
        end
        local ok,values=pcall(debug.getupvalues,onHit)
        if not ok or type(values)~="table" then return onHit(...) end
        local patched={}
        for index,value in pairs(values) do
            if C.vector(value) and value.Magnitude>0.5 and value.Magnitude<1.5 then
                if (oldDir==nil or (value-oldDir).Magnitude<0.05) then
                    local setOk=pcall(debug.setupvalue,onHit,index,newDir)
                    if setOk then patched[#patched+1]={Index=index,Old=value} end
                end
            end
        end
        local results=table.pack(pcall(onHit,...))
        for _,entry in ipairs(patched) do pcall(debug.setupvalue,onHit,entry.Index,entry.Old) end
        if not results[1] then error(results[2],0) end
        return table.unpack(results,2,results.n)
    end
    function R:installTeleportHooks()
        if self.ledger.Groups.teleport then
            assert(self.ledger:owned("teleport"),"子弹传送接口所有权改变")
            return true
        end
        local network=self:module("Network")
        local presentation=self:module("GunPresentation")
        if not (type(network)=="table" and type(network.Send)=="function"
            and type(presentation)=="table" and type(presentation.Shot)=="function") then
            return false
        end
        local nativeSend=network.Send
        local nativeShot=presentation.Shot
        local ok,message=pcall(function()
            R:patch("teleport",network,"Send",function(a1,a2,a3,a4,a5)
                local networkSelf,channel,payload,extra1,extra2
                if a1==network then
                    networkSelf,channel,payload,extra1,extra2=a1,a2,a3,a4,a5
                else
                    networkSelf,channel,payload,extra1,extra2=nil,a1,a2,a3,a4
                end
                local called,shifted=pcall(R.teleportPacket,R,channel,payload)
                local targetPayload=(called and shifted) and shifted or payload
                if networkSelf then return nativeSend(networkSelf,channel,targetPayload,extra1,extra2) end
                return nativeSend(channel,targetPayload,extra1,extra2)
            end)
            R:patch("teleport",presentation,"Shot",function(a1,a2,a3,a4,a5,a6,a7,a8,a9)
                local isColon,rig,origin,direction,onHit,seed,e1,e2,e3=wrapShotArgs(presentation,a1,a2,a3,a4,a5,a6,a7,a8,a9)
                local selfArg=isColon and a1 or nil
                local record=R.teleportShot
                if record and C.vector(origin) and (origin-record.From).Magnitude<3
                    and os.clock()-record.At<0.15 then
                    R.teleportShot=nil
                    local wrappedHit=function(...) return callWithHitDirection(onHit,record.Direction,direction,...) end
                    if isColon then
                        return nativeShot(selfArg,rig,record.Origin,record.Direction,wrappedHit,seed,e1,e2,e3)
                    end
                    return nativeShot(rig,record.Origin,record.Direction,wrappedHit,seed,e1,e2)
                end
                if isColon then
                    return nativeShot(selfArg,rig,origin,direction,onHit,seed,e1,e2,e3)
                end
                return nativeShot(rig,origin,direction,onHit,seed,e1,e2)
            end)
        end)
        if not ok then
            self.ledger:restore("teleport")
            self:issue("teleport",message)
            return false
        end
        return true
    end
    function R:restoreTeleportHooks()
        self.teleportShot=nil
        if not self.ledger.Groups.teleport then return true end
        return self.ledger:restore("teleport")
    end
    -- Fallback fast-forward: the native Bullets module stores local bullets in a
    -- list captured as an upvalue of Bullets.Fire/Step and walks each bullet along
    -- its Ballistics path on Heartbeat. Setting the built-in `Carry` fast-forward
    -- resolves the remaining path in the next step (used when no teleport origin
    -- was written for a shot, e.g. the origin hook was unavailable).
    local function bulletScan(fn)
        if type(debug.getupvalues)~="function" or type(fn)~="function" then return nil end
        local ok,values=pcall(debug.getupvalues,fn)
        if not ok or type(values)~="table" then return nil end
        local cached=R.teleportList
        if cached and cached.Function==fn then
            for _,value in pairs(values) do
                if value==cached.List then return cached.List end
            end
        end
        for _,value in pairs(values) do
            if type(value)=="table" and #value>0 then
                local record=value[1]
                if type(record)=="table" and type(record.Path)=="table" and C.vector(record.Path.Origin)
                    and C.finite(record.Duration) and C.finite(record.Time) then
                    R.teleportList={Function=fn,List=value}
                    return value
                end
            end
        end
        return nil
    end
    local function bulletList(bullets)
        if type(bullets)~="table" or type(bullets.Fire)~="function" then return nil end
        local list=bulletScan(bullets.Fire)
        if list then return list end
        -- The bullet ray hook wraps Bullets.Fire; scan the native closure again.
        if type(R.rayNativeFire)=="function" and R.rayNativeFire~=bullets.Fire then
            list=bulletScan(R.rayNativeFire)
            if list then return list end
        end
        return nil
    end
    R:every("combat/teleport",0.016,function()
        if R.settings.bulletTeleport and R.settings.bulletTeleportMode~="改包传送" then
            R:restoreTeleportHooks();R.teleportList=nil
            return
        end
        -- Never wrap legacy teleport hooks around still-installed closeDir hooks.
        if R.restoreCloseDirHooks then R:restoreCloseDirHooks() end
        if not R.settings.bulletTeleport or R:blocked() then
            R:restoreTeleportHooks()
            R.teleportList=nil
            R.status.BulletTeleport=nil
            return
        end
        local installed=R:installTeleportHooks()
        local character=R.Player.Character
        if not character then return end
        local list=bulletList(R:module("Bullets"))
        local advanced=0
        if list then
            for i=#list,1,-1 do
                local bullet=list[i]
                if type(bullet)=="table" and bullet.Shooter==character and not bullet.Expired
                    and C.finite(bullet.Duration) and C.finite(bullet.Time) and bullet.Time<bullet.Duration then
                    bullet.Carry=bullet.Duration
                    advanced+=1
                end
            end
        end
        if not installed then
            R.status.BulletTeleport="等待网络 / 表现模块"
        elseif list then
            R.status.BulletTeleport=string.format("弹道改写就绪 · 本帧快进 %d 发",advanced)
        else
            R.status.BulletTeleport="弹道改写就绪 · 等待本地子弹"
        end
    end,{"bulletTeleport"})

    -- Bullet ray ("子弹射线"): hook Bullets.Fire to capture each bullet's start
    -- (origin) and wrap its OnHit callback to capture the end (hit time on the
    -- same Ballistics path, or the Result.Position hit point); bullets that fly
    -- their full range end at the path position of Duration. A collision-free 3D
    -- beam with a flowing rainbow gradient is drawn from start to end. The hook
    -- lives in the ledger "ray" group; every rig part has CanCollide, CanQuery
    -- and CanTouch disabled.
    local RAY_LIFE=0.28
    local RAY_MAX=24
    local RAY_WIDTH=0.12
    local RAY_STOPS=7
    local function rayColor(h)
        local x=(h%1)*6
        local i=math.floor(x)%6
        local f=x-math.floor(x)
        local up,down=255*f,255*(1-f)
        if i==0 then return Color3.fromRGB(255,up,0)
        elseif i==1 then return Color3.fromRGB(down,255,0)
        elseif i==2 then return Color3.fromRGB(0,255,up)
        elseif i==3 then return Color3.fromRGB(0,down,255)
        elseif i==4 then return Color3.fromRGB(up,0,255)
        else return Color3.fromRGB(255,0,down) end
    end
    local function raySequence(phase)
        local keys={}
        for i=0,RAY_STOPS do
            keys[#keys+1]=ColorSequenceKeypoint.new(i/RAY_STOPS,rayColor(phase+i/RAY_STOPS))
        end
        return ColorSequence.new(keys)
    end
    function R:rayPoint(record,t)
        if type(record)~="table" or not C.finite(t) or t<0 then return nil end
        if not C.vector(record.Origin) or not C.vector(record.Velocity) then return nil end
        local gravity=C.finite(record.Gravity) and record.Gravity or 0
        return record.Origin+record.Velocity*t-Vector3.new(0,gravity*t*t*0.5,0)
    end
    function R:rayBegin(projectile,origin,direction)
        if type(projectile)~="table" then return nil end
        if not (C.finite(projectile.Speed) and projectile.Speed>0) then return nil end
        if not (C.vector(origin) and C.vector(direction)) then return nil end
        local magnitude=direction.Magnitude
        if not C.finite(magnitude) or magnitude<0.001 then return nil end
        local now=os.clock()
        local speed=projectile.Speed
        local duration=nil
        if C.finite(projectile.Range) and projectile.Range>0 then duration=projectile.Range/speed end
        local record={Origin=origin,Velocity=direction*speed,Gravity=projectile.Gravity,Speed=speed,Duration=duration,At=now,Done=false,
            ExpireAt=duration and (now+duration+0.05) or (now+3)}
        local list=self.rayPending
        if not list then list={};self.rayPending=list end
        list[#list+1]=record
        return record
    end
    function R:rayEnd(record,t,result)
        if type(record)~="table" or record.Done then return end
        record.Done=true
        local finish=self:rayPoint(record,t)
        if not finish and type(result)=="table" and C.vector(result.Position) then finish=result.Position end
        if finish then self:rayDraw(record.Origin,finish) end
    end
    function R:rayFolder()
        local camera=S.Workspace.CurrentCamera
        if not camera then return nil end
        local folder=self.rayFolderRef
        if folder and folder.Parent==camera then return folder end
        if folder then pcall(function() folder:Destroy() end) end
        self.rayFolderRef=nil
        self.rayRigs=nil
        local ok,created=pcall(function()
            local object=Instance.new("Folder")
            object.Name="Tracers"
            object.Archivable=false
            object.Parent=camera
            return object
        end)
        if not ok or not created then return nil end
        self.rayFolderRef=created
        return created
    end
    function R:rayMake(folder)
        local ok,rig=pcall(function()
            local part=Instance.new("Part")
            part.Name="Ray"
            part.Anchored=true
            part.CanCollide=false
            part.CanQuery=false
            part.CanTouch=false
            part.CastShadow=false
            part.Massless=true
            part.Transparency=1
            part.Size=Vector3.new(0.05,0.05,0.05)
            part.CFrame=CFrame.new(0,0,0)
            part.Archivable=false
            part.Parent=folder
            local from=Instance.new("Attachment")
            from.Name="From"
            from.Parent=part
            local to=Instance.new("Attachment")
            to.Name="To"
            to.Position=Vector3.new(0,0,1)
            to.Parent=part
            local beam=Instance.new("Beam")
            beam.Name="Ray"
            beam.Attachment0=from
            beam.Attachment1=to
            beam.FaceCamera=true
            beam.Segments=1
            beam.Width0=RAY_WIDTH
            beam.Width1=RAY_WIDTH
            beam.LightEmission=1
            beam.LightInfluence=0
            beam.TextureSpeed=0
            beam.TextureLength=1
            beam.Enabled=false
            beam.Parent=part
            return {Part=part,From=from,To=to,Beam=beam,Folder=folder,Busy=false,Born=0,Until=0,Phase=0,Seed=0}
        end)
        if ok and rig then return rig end
        self:issue("bulletRay","创建射线实例失败："..tostring(rig))
        return nil
    end
    function R:rayAcquire()
        local folder=self:rayFolder()
        if not folder then return nil end
        local pool=self.rayRigs
        if not pool then pool={};self.rayRigs=pool end
        local now=os.clock()
        local oldest,oldestUntil=nil,math.huge
        for _,rig in ipairs(pool) do
            if rig.Folder==folder then
                if not rig.Busy or now>=rig.Until then rig.Busy=false;return rig end
                if rig.Until<oldestUntil then oldest,oldestUntil=rig,rig.Until end
            end
        end
        if #pool<RAY_MAX then
            local rig=self:rayMake(folder)
            if rig then rig.Seed=#pool;pool[#pool+1]=rig;return rig end
            return nil
        end
        return oldest
    end
    function R:rayDraw(origin,finish)
        if not (C.vector(origin) and C.vector(finish)) then return false end
        local delta=finish-origin
        local length=delta.Magnitude
        if not C.finite(length) or length<0.5 then return false end
        local rig=self:rayAcquire()
        if not rig then return false end
        local now=os.clock()
        rig.From.Position=origin
        rig.To.Position=finish
        rig.Busy=true
        rig.Born=now
        rig.Until=now+RAY_LIFE
        rig.Phase=(now*0.6+rig.Seed*0.17)%1
        if rig.Beam then
            rig.Beam.Enabled=true
            local ok,message=pcall(function()
                rig.Beam.Color=raySequence(rig.Phase)
                rig.Beam.Transparency=NumberSequence.new(0.05)
            end)
            if not ok then self:issue("bulletRay",message) end
        end
        self.rayDrawn=(self.rayDrawn or 0)+1
        return true
    end
    function R:installRayHooks()
        if self.ledger.Groups.ray then
            assert(self.ledger:owned("ray"),"子弹射线接口所有权改变")
            return true
        end
        local bullets=self:module("Bullets")
        if not (type(bullets)=="table" and type(bullets.Fire)=="function") then return false end
        local nativeFire=bullets.Fire
        self.rayNativeFire=nativeFire
        local ok,message=pcall(function()
            R:patch("ray",bullets,"Fire",function(projectile,origin,direction,options,...)
                local called,record=pcall(R.rayBegin,R,projectile,origin,direction)
                if called and record then
                    local nativeOnHit=type(options)=="table" and options.OnHit or nil
                    local wrapped=type(options)=="table" and table.clone(options) or {}
                    wrapped.OnHit=function(result,rig,t,...)
                        local finished,problem=pcall(R.rayEnd,R,record,t,result)
                        if not finished then R:issue("bulletRay",problem) end
                        if type(nativeOnHit)=="function" then return nativeOnHit(result,rig,t,...) end
                        return nil
                    end
                    return nativeFire(projectile,origin,direction,wrapped,...)
                end
                if not called then R:issue("bulletRay",record) end
                return nativeFire(projectile,origin,direction,options,...)
            end)
        end)
        if not ok then
            self.rayNativeFire=nil
            self.ledger:restore("ray")
            self:issue("bulletRay",message)
            return false
        end
        return true
    end
    function R:restoreRayHooks()
        if not self.ledger.Groups.ray then return true end
        return self.ledger:restore("ray")
    end
    function R:stopBulletRay()
        self:restoreRayHooks()
        self.rayNativeFire=nil
        self.rayPending=nil
        local pool=self.rayRigs
        self.rayRigs=nil
        if pool then
            for _,rig in ipairs(pool) do
                if rig.Beam then pcall(function() rig.Beam.Enabled=false end) end
            end
        end
        local folder=self.rayFolderRef
        self.rayFolderRef=nil
        if folder then pcall(function() folder:Destroy() end) end
        self.rayDrawn=nil
    end
    R:every("combat/bulletRay",0.03,function()
        if not R.settings.bulletRay or R:blocked() then
            R:stopBulletRay()
            R.status.BulletRay=nil
            return
        end
        local installed=R:installRayHooks()
        local now=os.clock()
        local pending=R.rayPending
        if pending then
            for i=#pending,1,-1 do
                local record=pending[i]
                if record.Done then
                    table.remove(pending,i)
                elseif now>=record.ExpireAt then
                    record.Done=true
                    local finish=record.Duration and R:rayPoint(record,record.Duration) or nil
                    if finish then
                        local ok,problem=pcall(R.rayDraw,R,record.Origin,finish)
                        if not ok then R:issue("bulletRay",problem) end
                    end
                    table.remove(pending,i)
                end
            end
        end
        local active=0
        local pool=R.rayRigs
        if pool then
            local phase=(now*0.7)%1
            for _,rig in ipairs(pool) do
                if rig.Busy then
                    if now>=rig.Until then
                        rig.Busy=false
                        if rig.Beam then pcall(function() rig.Beam.Enabled=false end) end
                    else
                        active+=1
                        local age=math.clamp((now-rig.Born)/(rig.Until-rig.Born),0,1)
                        local ok,message=pcall(function()
                            rig.Beam.Color=raySequence(phase+rig.Phase)
                            rig.Beam.Transparency=NumberSequence.new(0.05+age*0.85)
                        end)
                        if not ok then R:issue("bulletRay",message) end
                    end
                end
            end
        end
        if not installed then
            R.status.BulletRay="等待子弹模块"
        elseif R.rayDrawn then
            R.status.BulletRay=string.format("已画 %d 条 · 活跃 %d",R.rayDrawn,active)
        else
            R.status.BulletRay="射线就绪"
        end
    end,{"bulletRay"})

    -- Silent aim modes ("静默原理"):
    --   "改准星" (default): hooks AimProvider (installAim above) so native
    --       ShotAim aims the shot at the target point without turning the camera.
    --   "改子弹": leaves AimProvider, crosshair and camera untouched; intercepts
    --       the outgoing Fire packet (Network.Send) and local simulation
    --       (GunPresentation.Shot) so the bullet's direction D is pointed from
    --       its real muzzle origin O to the locked target point. The muzzle origin
    --       O in the Fire packet is not moved, so ballistic flight carries the
    --       bullet to the target endpoint and native Hit claims follow the flight.
    function R:silentLockTarget()
        if self:blocked() or not self:body() then return nil end
        if not self:gunDefinition() then return nil end
        if self.settings.ragebot then
            local rt=self.ragebotTarget
            if rt and rt.Model and rt.Model.Parent and rt.Humanoid and rt.Humanoid.Health>0 then return rt end
            if not self.settings.silent then return nil end
        end
        if self.settings.silent or self.settings.ragebot then return self.target end
        return nil
    end
    function R:silentBulletDirection(origin)
        if not self.settings or (not self.settings.silent and not self.settings.ragebot) then return nil end
        if self.settings.silentMode~="改子弹" or self:blocked() then return nil end
        if not C.vector(origin) then return nil end
        local target=self:silentLockTarget()
        local point=target and C.vector(target.Point) and target.Point
        if not point then return nil end
        local delta=point-origin
        if delta.Magnitude<0.5 then return nil end
        return delta.Unit,point
    end
    function R:installSilentBulletHooks()
        if self.ledger.Groups.silentBullet then
            assert(self.ledger:owned("silentBullet"),"改子弹模式接口所有权改变")
            return true
        end
        local network=self:module("Network")
        local presentation=self:module("GunPresentation")
        if not (type(network)=="table" and type(network.Send)=="function"
            and type(presentation)=="table" and type(presentation.Shot)=="function") then
            return false
        end
        local nativeSend=network.Send
        local nativeShot=presentation.Shot
        local ok,message=pcall(function()
            R:patch("silentBullet",network,"Send",function(a1,a2,a3,a4,a5)
                local networkSelf,channel,payload,extra1,extra2
                if a1==network then
                    networkSelf,channel,payload,extra1,extra2=a1,a2,a3,a4,a5
                else
                    networkSelf,channel,payload,extra1,extra2=nil,a1,a2,a3,a4
                end
                if channel=="Weapons" or channel=="WeaponsUnreliable" then
                    if type(payload)=="table" and payload.A=="Fire" and C.vector(payload.O) then
                        local okDir,dir,point=pcall(R.silentBulletDirection,R,payload.O)
                        if okDir and dir then
                            local copy=table.clone(payload)
                            copy.D=dir
                            R.silentBulletShot={At=os.clock(),Origin=payload.O,Direction=dir,Point=point}
                            if networkSelf then return nativeSend(networkSelf,channel,copy,extra1,extra2) end
                            return nativeSend(channel,copy,extra1,extra2)
                        end
                    end
                end
                if networkSelf then return nativeSend(networkSelf,channel,payload,extra1,extra2) end
                return nativeSend(channel,payload,extra1,extra2)
            end)
            R:patch("silentBullet",presentation,"Shot",function(a1,a2,a3,a4,a5,a6,a7,a8,a9)
                local isColon,rig,origin,direction,onHit,seed,e1,e2,e3=wrapShotArgs(presentation,a1,a2,a3,a4,a5,a6,a7,a8,a9)
                local selfArg=isColon and a1 or nil
                local record=R.silentBulletShot
                if record and C.vector(origin) and (origin-record.Origin).Magnitude<3 and os.clock()-record.At<0.15 then
                    R.silentBulletShot=nil
                    local wrappedHit=function(...) return callWithHitDirection(onHit,record.Direction,direction,...) end
                    if isColon then
                        return nativeShot(selfArg,rig,record.Origin,record.Direction,wrappedHit,seed,e1,e2,e3)
                    end
                    return nativeShot(rig,record.Origin,record.Direction,wrappedHit,seed,e1,e2)
                end
                if isColon then
                    return nativeShot(selfArg,rig,origin,direction,onHit,seed,e1,e2,e3)
                end
                return nativeShot(rig,origin,direction,onHit,seed,e1,e2)
            end)
        end)
        if not ok then
            self.ledger:restore("silentBullet")
            self.silentBulletShot=nil
            self:issue("silentMode",message)
            return false
        end
        return true
    end
    function R:restoreSilentBulletHooks()
        self.silentBulletShot=nil
        if not self.ledger.Groups.silentBullet then return true end
        return self.ledger:restore("silentBullet")
    end

    -- Ragebot firing policy: drive the native primary-input trigger on the
    -- FireRate cadence for Semi guns (same as auto-combat).
    function R:ragebotShouldFire(target)
        if not self.settings.ragebot or not target or self:blocked() then return false end
        if not target.Model or not target.Model.Parent or not target.Humanoid or target.Humanoid.Health<=0 then return false end
        local gun=self:gunDefinition()
        if not gun or gun.Stream then return self.settings.ragebotStream==true end
        if gun.Round and not self.settings.ragebotLaunchers then return false end
        return true
    end
    R:every("combat/ragebotStatus",0.2,function()
        if not R.settings.ragebot then
            R.ragebotTarget=nil
            R.status.Ragebot=nil
            return
        end
        local target=R.ragebotTarget
        if target and target.Model then
            local name=target.Model.Name
            R.status.Ragebot=string.format("%s · %.0f 格（%s）",tostring(name),tonumber(target.Distance) or 0,tostring(R.settings.silentMode or "改准星"))
        elseif not R:gunDefinition() then
            R.status.Ragebot="未持枪 · 锁点待命中目标"
        else
            R.status.Ragebot="范围内无可锁目标"
        end
    end,{"ragebot"})

    -- Physical muzzle controller: offset the local GunPresentation.GetMuzzle
    -- result so native FireOne computes O, D, Shot and Hit claims from that muzzle.
    -- Native guards still apply (Walled pulls back if body->muzzle is blocked;
    -- ShotOrigin.Pick only uses muzzle when muzzle->aim is clear).
    local function muzzleLength(v) return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end
    local function muzzleUnit(v,fallback)
        local m=v and muzzleLength(v) or 0
        if m<1e-5 then return fallback end
        return v*(1/m)
    end
    local function muzzleHorizontalAxes(look)
        local fwd=muzzleUnit(Vector3.new(look.X,0,look.Z),Vector3.new(0,0,-1))
        local right=Vector3.new(-fwd.Z,0,fwd.X)
        return fwd,right,Vector3.new(0,1,0)
    end
    local function muzzleClampExtension(M,bodyPos,dir,wantDist,clearFn)
        if not (C.vector(M) and C.vector(bodyPos) and C.vector(dir)) or not C.finite(wantDist) or wantDist<=0 then return 0,false end
        local u=muzzleUnit(dir,nil);if not u then return 0,false end
        local steps=24
        for i=steps,1,-1 do
            local t=wantDist*(i/steps)
            if clearFn(bodyPos,M+u*t,nil) then return t,i<steps end
        end
        return 0,true
    end
    local PEEK_SHAPES={
        {0,1,0},{0,-1,0},{0.5,1,0},{0.5,-1,0},{0,0,1},
        {0.5,0,0.8},{0.5,0,-0.8},{0.6,1,0.4},{0.6,-1,0.4},
        {0.6,1,-0.4},{0.6,-1,-0.4},{1,0.8,0},{1,-0.8,0},
    }
    local function muzzlePickPeek(M,bodyPos,headPos,aimPoint,maxDist,look,clearFn,allowModel)
        if not (C.vector(M) and C.vector(bodyPos) and C.vector(aimPoint)) or not C.finite(maxDist) or maxDist<=0 then return nil end
        local fwd,right,up=muzzleHorizontalAxes(C.vector(look) and look or Vector3.new(0,0,-1))
        local best,bestScore=nil,nil
        for _,scale in ipairs({0.55,0.8,1}) do
            local radius=maxDist*scale
            for _,shape in ipairs(PEEK_SHAPES) do
                local offset=muzzleUnit(fwd*shape[1]+right*shape[2]+up*shape[3],nil)
                if offset then
                    local vecOff=offset*radius
                    local pos=M+vecOff
                    if clearFn(bodyPos,pos,nil) and clearFn(pos,aimPoint,allowModel) then
                        local headHidden=headPos~=nil and not clearFn(aimPoint,headPos,nil)
                        local score=radius+(headHidden and 0 or 4)
                        if not bestScore or score<bestScore-1e-4 then
                            best={Position=pos,Offset=vecOff,Distance=radius,HeadHidden=headHidden==true}
                            bestScore=score
                        end
                    end
                end
            end
        end
        return best
    end
    local function muzzlePickClose(M,bodyPos,targetPoint,closeDist,maxReach,clearFn,allowModel)
        if not (C.vector(M) and C.vector(bodyPos) and C.vector(targetPoint)) then return nil end
        if not (C.finite(closeDist) and C.finite(maxReach)) or closeDist<=0 or maxReach<=0 then return nil end
        local awayX,awayZ=M.X-targetPoint.X,M.Z-targetPoint.Z
        local baseAngle=(awayX*awayX+awayZ*awayZ)>1e-4 and math.atan2(awayZ,awayX) or 0
        local best,bestScore=nil,nil
        for _,rScale in ipairs({1,0.7}) do
            local r=closeDist*rScale
            for k=0,15 do
                local angle=baseAngle+k*math.pi/8
                local lift=(k%2==0) and 0.35 or -0.2
                local pos=targetPoint+Vector3.new(math.cos(angle)*r,lift,math.sin(angle)*r)
                local fromBody=muzzleLength(pos-bodyPos)
                if fromBody<=maxReach then
                    local distT=muzzleLength(pos-targetPoint)
                    if distT>=0.6 and clearFn(bodyPos,pos,nil) and clearFn(pos,targetPoint,allowModel) then
                        local score=muzzleLength(pos-M)+math.abs(distT-closeDist)*1.5
                        if not bestScore or score<bestScore-1e-4 then
                            best={Position=pos,Offset=pos-M,DistanceToTarget=distT,DistanceFromRoot=fromBody}
                            bestScore=score
                        end
                    end
                end
            end
        end
        return best
    end
    R.muzzlePure={clampExtension=muzzleClampExtension,pickPeekSpot=muzzlePickPeek,pickCloseSpot=muzzlePickClose}
    local function muzzleSourceActive(st,source)
        if source=="peek" then return st.muzzlePeek==true end
        if source=="extend" then return st.muzzleExtend==true end
        if source=="teleport" then return st.bulletTeleport==true and st.bulletTeleportMode=="枪口贴近" end
        return false
    end
    function R:installMuzzleHooks()
        local presentation=self:module("GunPresentation")
        if type(presentation)~="table" or type(presentation.GetMuzzle)~="function" then return false end
        if self.ledger.Groups.muzzle then
            if self.muzzlePatchedModule==presentation then
                assert(self.ledger:owned("muzzle"),"枪口挂钩所有权改变")
                return true
            end
            self.ledger:restore("muzzle")
        end
        local nativeGet=presentation.GetMuzzle
        local ok,message=pcall(function()
            R:patch("muzzle",presentation,"GetMuzzle",function(a1,a2)
                local rig=(a1==presentation) and a2 or a1
                local got,base=pcall(nativeGet,rig)
                if not got then return nativeGet(rig) end
                local shift=R.muzzleShift
                if shift and C.vector(shift.Offset) and C.vector(shift.BasePos) and shift.Character==R.Player.Character and rig==shift.Character
                    and os.clock()-shift.At<0.35 and not R:blocked() and muzzleSourceActive(R.settings,shift.Source) then
                    R.muzzleApplyCount=(R.muzzleApplyCount or 0)+1
                    return (base or shift.BasePos)+shift.Offset
                end
                return base
            end)
        end)
        if not ok then
            self.ledger:restore("muzzle")
            self:issue("muzzle",message)
            return false
        end
        self.muzzleNativeGet=nativeGet
        self.muzzlePatchedModule=presentation
        return true
    end
    function R:restoreMuzzleHooks()
        self.muzzleShift=nil
        if not self.ledger.Groups.muzzle then return true end
        local ok=self.ledger:restore("muzzle")
        if ok then self.muzzleNativeGet=nil end
        return ok
    end
    local function getMuzzleMapParams(character)
        local cached=R.muzzleMapParams
        if cached~=nil then
            -- Keep per-character fallback refreshed; native Map params need no character.
            if cached.Native then return cached.Params end
        end
        local ok,aux=pcall(function()
            local rs=S.RS
            if not rs and type(game)=="table" then local okG,g=pcall(function()return game:GetService("ReplicatedStorage")end);if okG then rs=g end end
            local sh=rs and rs:FindFirstChild("Shared")
            local comps=sh and sh:FindFirstChild("Components")
            local util=comps and comps:FindFirstChild("Utility")
            local mod=util and util:FindFirstChild("Auxiliary")
            if not mod then return nil end
            local m=require(mod)
            return m and m.Shared and m.Shared.RayParams and m.Shared.RayParams.Map
        end)
        if ok and aux then
            R.muzzleMapParams={Native=true,Params=aux}
            return aux
        end
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        local list={}
        if character then list[#list+1]=character end
        if S.Workspace.CurrentCamera then list[#list+1]=S.Workspace.CurrentCamera end
        params.FilterDescendantsInstances=list
        return params
    end
    local function makeMuzzleClearer(character)
        local params=getMuzzleMapParams(character)
        return function(from,to,allowModel)
            if not (C.vector(from) and C.vector(to)) then return false end
            local delta=to-from
            if muzzleLength(delta)<0.02 then return true end
            local ok,hit=pcall(function()return S.Workspace:Raycast(from,delta,params)end)
            if not ok then return false end
            if not hit then return true end
            if allowModel and hit.Instance then
                local cOk,isDesc=pcall(function()return hit.Instance:IsDescendantOf(allowModel)end)
                if cOk and isDesc then return true end
            end
            return false
        end
    end
    -- Close-muzzle direction alignment: GetMuzzle supplies close physical O, while
    -- native Leave/ShotAim otherwise compute D toward the crosshair. Redirect Fire.D
    -- and local Shot direction (plus Claim's captured scatter upvalue) to the
    -- close-muzzle target point, using the proven silentBullet pattern.
    function R:installCloseDirHooks()
        if self.ledger.Groups.closeDir then
            if self.closeDirNetwork==self:module("Network") then
                assert(self.ledger:owned("closeDir"),"贴近方向接口所有权改变")
                return true
            end
            self.ledger:restore("closeDir")
        end
        local network=self:module("Network")
        local presentation=self:module("GunPresentation")
        if not (type(network)=="table" and type(network.Send)=="function"
            and type(presentation)=="table" and type(presentation.Shot)=="function") then
            return false
        end
        local nativeSend=network.Send
        local nativeShot=presentation.Shot
        local closeDir={}
        local ok,message=pcall(function()
            R:patch("closeDir",network,"Send",function(a1,a2,a3,a4,a5)
                local networkSelf,channel,payload,extra1,extra2
                if a1==network then
                    networkSelf,channel,payload,extra1,extra2=a1,a2,a3,a4,a5
                else
                    networkSelf,channel,payload,extra1,extra2=nil,a1,a2,a3,a4
                end
                local shift=R.muzzleShift
                if (channel=="Weapons" or channel=="WeaponsUnreliable") and type(payload)=="table"
                    and payload.A=="Fire" and C.vector(payload.O) and not R:blocked()
                    and shift and shift.Source=="teleport" and C.vector(shift.AimPoint)
                    and muzzleSourceActive(R.settings,"teleport") then
                    local delta=shift.AimPoint-payload.O
                    if muzzleLength(delta)>=0.5 then
                        local dir=delta.Unit
                        local copy=table.clone(payload)
                        copy.D=dir
                        closeDir.At=os.clock();closeDir.Origin=payload.O;closeDir.Direction=dir
                        R.closeDirShot=closeDir
                        R.closeDirCount=(R.closeDirCount or 0)+1
                        if networkSelf then return nativeSend(networkSelf,channel,copy,extra1,extra2) end
                        return nativeSend(channel,copy,extra1,extra2)
                    end
                end
                if networkSelf then return nativeSend(networkSelf,channel,payload,extra1,extra2) end
                return nativeSend(channel,payload,extra1,extra2)
            end)
            R:patch("closeDir",presentation,"Shot",function(a1,a2,a3,a4,a5,a6,a7,a8,a9)
                local isColon,rig,origin,direction,onHit,seed,e1,e2,e3=wrapShotArgs(presentation,a1,a2,a3,a4,a5,a6,a7,a8,a9)
                local selfArg=isColon and a1 or nil
                local record=R.closeDirShot
                if record and record.At and C.vector(origin) and (origin-record.Origin).Magnitude<3 and os.clock()-record.At<0.15 then
                    R.closeDirShot=nil
                    local wrappedHit=function(...) return callWithHitDirection(onHit,record.Direction,direction,...) end
                    if isColon then
                        return nativeShot(selfArg,rig,record.Origin,record.Direction,wrappedHit,seed,e1,e2,e3)
                    end
                    return nativeShot(rig,record.Origin,record.Direction,wrappedHit,seed,e1,e2)
                end
                if isColon then
                    return nativeShot(selfArg,rig,origin,direction,onHit,seed,e1,e2,e3)
                end
                return nativeShot(rig,origin,direction,onHit,seed,e1,e2)
            end)
        end)
        if not ok then
            self.ledger:restore("closeDir");self.closeDirShot=nil
            self:issue("muzzle/closeDir",message)
            return false
        end
        self.closeDirNetwork=network
        return true
    end
    function R:restoreCloseDirHooks()
        self.closeDirShot=nil
        if not self.ledger.Groups.closeDir then return true end
        local ok=self.ledger:restore("closeDir")
        if ok then self.closeDirNetwork=nil end
        return ok
    end
    local function findCloseFallbackTarget(bodyPos,maxReach)
        local best,bestD=nil,maxReach
        for _,cand in ipairs(R.actors or {}) do
            if cand and cand.Model and cand.Model.Parent and cand.Root and not cand.Friendly
                and (not cand.Humanoid or (cand.Humanoid.Health or 1)>0) then
                local pos=C.vector(cand.Point) and cand.Point or (cand.Part and C.vector(cand.Part.Position) and cand.Part.Position or (C.vector(cand.Root.Position) and cand.Root.Position))
                if pos then
                    local d=muzzleLength(pos-bodyPos)
                    if d<bestD then best,bestD=cand,d end
                end
            end
        end
        if not best then return nil end
        local ok,part=pcall(R.aimPart,R,best)
        local point=(ok and part and C.vector(part.Position) and part.Position) or (C.vector(best.Point) and best.Point) or best.Root.Position
        return point,best.Model
    end

    R:every("combat/muzzle",0.08,function()
        local st=R.settings
        local wantPeek=st.muzzlePeek==true
        local wantExtend=st.muzzleExtend==true
        local wantClose=st.bulletTeleport==true and st.bulletTeleportMode=="枪口贴近"
        if not (wantPeek or wantExtend or wantClose) or R:blocked() then
            R.muzzleShift=nil
            R:restoreMuzzleHooks()
            R:restoreCloseDirHooks()
            R.closeDirCount=0
            R.status.Muzzle=nil
            if not st.bulletTeleport then R.status.BulletTeleport=nil end
            return
        end
        local character,_,root=R:body()
        if not character or not root then
            R.muzzleShift=nil;R:restoreMuzzleHooks();R:restoreCloseDirHooks();R.status.Muzzle="角色未就绪";return
        end
        local presentation=R:module("GunPresentation")
        if type(presentation)~="table" or type(presentation.GetMuzzle)~="function" then
            R.muzzleShift=nil;R:restoreMuzzleHooks();R:restoreCloseDirHooks();R.status.Muzzle="等待枪口模块";return
        end
        if wantClose then R.closeDirCount=R.closeDirCount or 0 else R:restoreCloseDirHooks();R.closeDirCount=0 end
        local nativeGet=(R.muzzlePatchedModule==presentation and R.muzzleNativeGet) or presentation.GetMuzzle
        local okBase,baseMuzzle=pcall(nativeGet,character)
        if not okBase or not C.vector(baseMuzzle) then
            baseMuzzle=root.Position+Vector3.new(0,1.5,0)
        end
        local bodyPart=character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or root
        local bodyPos=(bodyPart and C.vector(bodyPart.Position)) and bodyPart.Position or root.Position
        local headPart=character:FindFirstChild("Head")
        local headPos=(headPart and C.vector(headPart.Position)) and headPart.Position or (root.Position+Vector3.new(0,1.6,0))
        local cam=S.Workspace.CurrentCamera
        local camCF=cam and cam.CFrame
        local lookUnit=muzzleUnit((camCF and C.vector(camCF.LookVector)) and camCF.LookVector or Vector3.new(0,0,-1),Vector3.new(0,0,-1))
        local clear=makeMuzzleClearer(character)
        local entry=(st.ragebot and R.ragebotTarget) or R.target
        if entry and entry.Humanoid and (entry.Humanoid.Health or 1)<=0 then entry=nil end
        local aimTarget=entry and (C.vector(entry.Point) and entry.Point or (entry.Part and C.vector(entry.Part.Position) and entry.Part.Position)) or nil
        local allowModel=entry and entry.Model or nil
        if not aimTarget and wantClose then
            local fbPoint,fbModel=findCloseFallbackTarget(bodyPos,st.bulletTeleportReach)
            if fbPoint then aimTarget,allowModel=fbPoint,fbModel end
        end
        if not aimTarget and (wantPeek or wantClose) then
            local provider=R:module("AimProvider")
            if type(provider)=="table" and type(provider.GetAimPoint)=="function" then
                local ok,p1=pcall(provider.GetAimPoint)
                if ok and C.vector(p1) then aimTarget=p1 end
            end
        end
        local applied=nil
        if wantPeek then
            local spot=aimTarget and muzzlePickPeek(baseMuzzle,bodyPos,headPos,aimTarget,st.muzzlePeekDist,lookUnit,clear,allowModel) or nil
            if spot then
                applied={Offset=spot.Offset,Source="peek"}
                R.status.Muzzle=string.format("已探枪伸出 %.1f 格（%s）",spot.Distance,spot.HeadHidden and "头胸未暴露" or "注意头胸暴露")
            elseif not (wantExtend or wantClose) then
                R.status.Muzzle="未找到安全探枪点 · 保持原位"
            end
        end
        if not applied and wantClose then
            local gun=R:gunDefinition()
            if not bulletTeleportable(gun) then
                R.status.BulletTeleport="枪口贴近：当前武器类型不支持（仅非爆炸实弹）"
            else
                local closeAim=aimTarget
                if not closeAim then
                    local camPos=(camCF and C.vector(camCF.Position)) and camCF.Position or bodyPos
                    local delta=lookUnit*120
                    local p=RaycastParams.new()
                    local hitOk,hit=pcall(function()return S.Workspace:Raycast(camPos,delta,p)end)
                    if hitOk and hit and C.vector(hit.Position) then closeAim=hit.Position else closeAim=camPos+delta end
                end
                local spot=closeAim and muzzlePickClose(baseMuzzle,bodyPos,closeAim,st.bulletTeleportCloseDist,st.bulletTeleportReach,clear,allowModel) or nil
                if spot then
                    applied={Offset=spot.Offset,Source="teleport",AimPoint=closeAim}
                    local dirOk=R:installCloseDirHooks()
                    R.status.BulletTeleport=string.format("枪口贴近：距目标 %.1f 格 · 离身 %.1f 格 · 修正出弹方向 %d 次%s",
                        spot.DistanceToTarget,spot.DistanceFromRoot,R.closeDirCount or 0,dirOk and "" or "（方向挂钩未就绪）")
                else
                    R.status.BulletTeleport=string.format("枪口贴近：%.0f 格内无可用安全枪口位（可调大离身上限）",st.bulletTeleportReach)
                end
            end
        end
        if not applied and wantExtend then
            local t,clamped=muzzleClampExtension(baseMuzzle,bodyPos,lookUnit,st.muzzleExtendDist,clear)
            if t>0.01 then
                applied={Offset=lookUnit*t,Source="extend"}
                if clamped then
                    R.status.Muzzle=string.format("枪管前伸 %.1f / %.1f 格（原生卡墙截断）",t,st.muzzleExtendDist)
                else
                    R.status.Muzzle=string.format("枪管前伸 %.1f 格",t)
                end
            else
                R.status.Muzzle="枪管前伸被原生卡墙截断 · 保持原位"
            end
        end
        if applied then
            R.muzzleShift={Offset=applied.Offset,BasePos=baseMuzzle,AimPoint=applied.AimPoint,Source=applied.Source,Character=character,At=os.clock()}
            local hookOk,hookErr=R:installMuzzleHooks()
            if not hookOk then
                R.muzzleShift=nil
                local msg="枪口挂钩安装失败："..tostring(R.issues and R.issues.muzzle or hookErr or "未知错误")
                if wantClose and applied.Source=="teleport" then R.status.BulletTeleport=msg else R.status.Muzzle=msg end
            elseif R.muzzleShift and R.muzzleShift.Source=="teleport" then
                R.status.BulletTeleport=(R.status.BulletTeleport or "")..string.format(" · 枪口已调用 %d 次",R.muzzleApplyCount or 0)
            end
        else
            R.muzzleShift=nil
            R:restoreMuzzleHooks()
            if not wantClose then R:restoreCloseDirHooks() end
        end
    end,{"muzzleExtend","muzzlePeek","bulletTeleport"})
end

end)()

local InstallMotion = (function()
return function(R)
    local C,S=R.Core,R.Services
    local vim=nil
    pcall(function() vim=game:GetService("VirtualInputManager") end)
    local navKeys={}
    local function sendNavKey(key,down)
        if key==nil then return false end
        if vim then
            local ok=pcall(function() vim:SendKeyEvent(down,key,false,game) end)
            if ok then return true end
        end
        local fn=down and keypress or keyrelease
        if type(fn)=="function" then return (pcall(fn,key)) end
        return false
    end
    local function releaseNavKeys()
        for key in pairs(navKeys) do sendNavKey(key,false);navKeys[key]=nil end
    end
    local function releaseNativeMove()
        local native=R.navNativeMove;R.navNativeMove=nil
        if native and native.Humanoid then
            pcall(function() native.Humanoid:Move(Vector3.zero,false) end)
        end
    end
    local function setNavKeys(wanted)
        for key in pairs(navKeys) do
            if not wanted[key] then sendNavKey(key,false);navKeys[key]=nil end
        end
        local count=0
        for key in pairs(wanted) do
            if not navKeys[key] and sendNavKey(key,true) then navKeys[key]=true end
            if navKeys[key] then count+=1 end
        end
        return count
    end
    local function rawHeld(key)
        return not navKeys[key] and S.Input:IsKeyDown(key)
    end
    local function navKeysFor(direction)
        local camera=S.Workspace.CurrentCamera
        local wanted={}
        if not camera then wanted[Enum.KeyCode.W]=true;return wanted end
        local look=camera.CFrame.LookVector
        local flat=Vector3.new(look.X,0,look.Z)
        if flat.Magnitude<0.01 then flat=Vector3.new(0,0,-1) else flat=flat.Unit end
        local right=Vector3.new(-flat.Z,0,flat.X)
        local forward=direction:Dot(flat)
        local side=direction:Dot(right)
        if forward>0.38 then wanted[Enum.KeyCode.W]=true elseif forward<-0.38 then wanted[Enum.KeyCode.S]=true end
        if side>0.38 then wanted[Enum.KeyCode.D]=true elseif side<-0.38 then wanted[Enum.KeyCode.A]=true end
        if not next(wanted) then
            wanted[forward>=0 and Enum.KeyCode.W or Enum.KeyCode.S]=true
        end
        return wanted
    end
    function R:releaseGroundDrive()
        releaseNavKeys();releaseNativeMove()
        local drive=self.groundDrive;self.groundDrive=nil
        if not drive then return true end
        local ok,message=pcall(function()
            local velocity=drive.Root.AssemblyLinearVelocity
            -- Cancel only horizontal motion that still matches our output.
            if math.abs(velocity.X-drive.Value.X)<0.1 and math.abs(velocity.Z-drive.Value.Z)<0.1 then
                drive.Root.AssemblyLinearVelocity=Vector3.new(0,velocity.Y,0)
            end
        end)
        if not ok then self.groundDrive=drive;self:issue("motion/cleanup",message) end
        return ok
    end
    function R:stopMotion()
        self:stopNavigation();self:releaseGroundDrive()
        self.jumpHeld=false;self.jumpAt=nil
    end
    local function manualDirection(camera)
        local forward=(rawHeld(Enum.KeyCode.W) and 1 or 0)-(rawHeld(Enum.KeyCode.S) and 1 or 0)
        local right=(rawHeld(Enum.KeyCode.D) and 1 or 0)-(rawHeld(Enum.KeyCode.A) and 1 or 0)
        local manual=rawHeld(Enum.KeyCode.W) or rawHeld(Enum.KeyCode.S) or rawHeld(Enum.KeyCode.D) or rawHeld(Enum.KeyCode.A)
        if not camera then return Vector3.zero,manual end
        local look=camera.CFrame.LookVector
        local flat=Vector3.new(look.X,0,look.Z)
        if flat.Magnitude<0.001 then
            local side=camera.CFrame.RightVector;flat=Vector3.new(side.Z,0,-side.X)
        end
        if flat.Magnitude<0.001 then return Vector3.zero,manual end
        flat=flat.Unit
        local direction=flat*forward+Vector3.new(-flat.Z,0,flat.X)*right
        if direction.Magnitude>0.001 then direction=direction.Unit end
        return direction,manual
    end
    local function grounded(character,humanoid,root)
        if root.AssemblyLinearVelocity.Y>4 then return false end
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={character};params.RespectCanCollide=true
        local distance=math.max(humanoid.HipHeight+root.Size.Y*0.5,1)+0.4
        local hit=S.Workspace:Raycast(root.Position,Vector3.new(0,-distance,0),params)
        return hit~=nil and hit.Normal.Y>=0.35
    end
    local function jump(character,humanoid,root)
        if os.clock()<(R.jumpAt or 0) or not grounded(character,humanoid,root) then return false end
        R.jumpAt=os.clock()+0.2
        local velocity=root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity=Vector3.new(velocity.X,R.settings.jump and R.settings.jumpPower or 50,velocity.Z)
        return true
    end
    local function drive(root,direction,speed)
        if R.groundDrive and R.groundDrive.Root~=root then assert(R:releaseGroundDrive(),"旧角色移动尚未释放") end
        local velocity=root.AssemblyLinearVelocity
        local output=Vector3.new(direction.X*speed,velocity.Y,direction.Z*speed)
        root.AssemblyLinearVelocity=output
        R.groundDrive={Root=root,Value=output}
    end
    R:every("motion/ground",0.03,function()
        if not R.settings.speed and not R.settings.jump and not R.settings.bhop and not R.navDestination then R:releaseGroundDrive();R.jumpHeld=false;return end
        if R:blocked() then R:releaseGroundDrive();R.jumpHeld=false;R:stopNavigation();return end
        local character,humanoid,root=R:body()
        if not character or root.Anchored or character:GetAttribute("Vehicle")~=nil or humanoid.SeatPart or humanoid.PlatformStand then
            R:releaseGroundDrive();R:stopNavigation();R.jumpHeld=false;return
        end
        local direction,manual=manualDirection(S.Workspace.CurrentCamera)
        if manual then R:stopNavigation();R.manualUntil=os.clock()+1.5 end
        local navigation=false
        if R.navDestination then
            if not (R.settings.autoNavigate or R.navForced) or R.navCharacter~=character or os.clock()>(R.navUntil or 0) then R:stopNavigation()
            elseif (root.Position-R.navDestination).Magnitude<=R.navStopDistance then R:stopNavigation()
            elseif R.navPath then
                local waypoint=R.navPath[R.navIndex or 2]
                while waypoint and (waypoint.Position-root.Position).Magnitude<3 do
                    R.navIndex=(R.navIndex or 2)+1;waypoint=R.navPath[R.navIndex]
                end
                if waypoint then
                    local delta=waypoint.Position-root.Position
                    local horizontal=Vector3.new(delta.X,0,delta.Z)
                    if horizontal.Magnitude>0.1 then direction=horizontal.Unit;navigation=true end
                    if waypoint.Action==Enum.PathWaypointAction.Jump and R.navJumpIndex~=R.navIndex and jump(character,humanoid,root) then
                        R.navJumpIndex=R.navIndex
                    end
                end
            end
        end
        if navigation then
            R:releaseGroundDrive()
            local navMode=R.settings.navMoveMode or "原生 Humanoid:Move"
            if navMode=="模拟按键 WASD" then
                releaseNativeMove()
                local pressed=setNavKeys(navKeysFor(direction))
                if pressed==0 and type(humanoid.Move)=="function" then
                    humanoid:Move(direction,false);R.navNativeMove={Humanoid=humanoid,Character=character}
                end
            elseif navMode=="原生 Humanoid:Move" and type(humanoid.Move)=="function" then
                releaseNavKeys()
                humanoid:Move(direction,false);R.navNativeMove={Humanoid=humanoid,Character=character}
            else
                releaseNavKeys();releaseNativeMove()
                drive(root,direction,R.settings.speed and R.settings.walkSpeed or 16)
            end
        elseif R.settings.speed and manual then
            releaseNavKeys();releaseNativeMove()
            drive(root,direction,R.settings.speed and R.settings.walkSpeed or 16)
        else
            releaseNavKeys();releaseNativeMove();R:releaseGroundDrive()
        end
        R.navMoving=navigation
        local held=S.Input:IsKeyDown(Enum.KeyCode.Space)
        if R.settings.bhop and held or R.settings.jump and held and not R.jumpHeld then jump(character,humanoid,root) end
        R.jumpHeld=held
    end,{"speed","jump","bhop","autoNavigate","tasks","manager"})
    R:every("motion/vehicle",0.2,function()
        if not R.settings.vehicle then R.ledger:restore("vehicle");R.carPatch=nil;return end
        local drive=R:need("Drive",{"GetCar","IsDriving"})
        local car=drive.GetCar()
        if not car or not drive.IsDriving() then R.ledger:restore("vehicle");R.carPatch=nil;return end
        if car==R.carPatch and R.carRevision==R.revision then assert(R.ledger:owned("vehicle"),"载具参数被其他代码更新");return end
        R.ledger:restore("vehicle")
        assert(type(car.Kind)=="table" and type(car.Sim)=="table" and type(car.Sim.Tune)=="table","载具模拟接口不匹配")
        local kind=table.clone(car.Kind)
        if C.finite(kind.TopSpeed) then kind.TopSpeed*=R.settings.vehicleScale end
        if C.finite(kind.Brake) then kind.Brake*=R.settings.vehicleBrake end
        if type(kind.Engine)=="table" then
            kind.Engine=table.clone(kind.Engine)
            if C.finite(kind.Engine.Torque) then kind.Engine.Torque*=R.settings.vehicleScale end
        end
        local physics=R:need("VehiclePhysics",{"Tune"})
        local tune=physics.Tune(kind)
        local ok,message=pcall(function()
            R:patch("vehicle",car,"Kind",kind)
            if car.Sim.Kind~=nil then R:patch("vehicle",car.Sim,"Kind",kind) end
            R:patch("vehicle",car.Sim,"Tune",tune)
        end)
        if not ok then R.ledger:restore("vehicle");error(message,0) end
        R.carPatch,R.carRevision=car,R.revision
    end,{"vehicle"})
    function R:stopNavigation()
        self.navigationToken=(self.navigationToken or 0)+1
        releaseNavKeys();releaseNativeMove()
        if self.navMoving then self:releaseGroundDrive() end
        self.navMoving=false;self.navPath=nil;self.navDestination=nil;self.navUntil=nil;self.navJumpIndex=nil;self.navForced=nil
    end
    function R:navigate(point,stopDistance,forced)
        local character,humanoid,root=self:body()
        if not root or self:blocked() or not (self.settings.autoNavigate or forced)  or not C.vector(point) then self:stopNavigation();return false end
        if (root.Position-point).Magnitude<=(stopDistance or 5) then self:stopNavigation();return true end
        for _,key in ipairs({Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D}) do
            if rawHeld(key) then self:stopNavigation();self.manualUntil=os.clock()+1.5;return false end
        end
        if os.clock()<(self.manualUntil or 0) then return false end
        if humanoid.SeatPart or character:GetAttribute("Vehicle")~=nil or humanoid.PlatformStand or root.Anchored then self:stopNavigation();self.automationStatus="导航等待角色可移动";return false end
        self.navForced=forced==true
        self.navUntil=os.clock()+0.8;self.navStopDistance=math.max(stopDistance or 5,1);self.navCharacter=character
        local changed=not self.navDestination or (self.navDestination-point).Magnitude>12
        if changed then self.navPath=nil;self.navDestination=point;self.navigationToken=(self.navigationToken or 0)+1 end
        if self.pathBusy and os.clock()-self.pathBusy.At>8 then self.automationStatus="寻路计算未返回，暂停追加计算" end
        if not self.pathBusy and (changed or os.clock()>(self.pathAt or 0)) then
            self.pathAt=os.clock()+2
            local request={At=os.clock()};self.pathBusy=request
            local token=self.navigationToken
            local origin=root.Position
            local thread=task.spawn(function()
                local ok,path=pcall(function()
                    local result=S.Pathfinding:CreatePath({AgentRadius=2,AgentHeight=5,AgentCanJump=true})
                    result:ComputeAsync(origin,point)
                    return result
                end)
                if self.pathBusy==request then self.pathBusy=nil end
                if not self.running or token~=self.navigationToken then return end
                if ok and path.Status==Enum.PathStatus.Success then self.navPath=path:GetWaypoints();self.navIndex=2;self.navJumpIndex=nil
                else self.navPath=nil;self.automationStatus="路径不可达，等待重算" end
            end)
            request.Thread=thread
            self.nativeTasks[thread]=true
        end
        return false
    end
end

end)()

local InstallAutomation = (function()
return function(R)
    local C,S=R.Core,R.Services
    local vim=nil
    pcall(function() vim=game:GetService("VirtualInputManager") end)
    local function sendKey(key,down)
        if key==nil then return false end
        if vim then
            return (pcall(function() vim:SendKeyEvent(down,key,false,game) end))
        end
        local fn=down and keypress or keyrelease
        if type(fn)=="function" then return (pcall(fn,key)) end
        return false
    end
    local function localConnections(signal)
        if type(getconnections)~="function" then return false end
        local ok,list=pcall(getconnections,signal)
        return ok and type(list)=="table" and #list>0
    end
    local taskPresets={["薪水（Offshore）"]="Offshore",["大亨（RigBoss）"]="RigBoss"}
    local function preferredTaskId()
        local id=R.settings.taskId
        if type(id)=="string" and id~="" then return id end
        return taskPresets[R.settings.taskPreset]
    end
    function R:taskNeedsKill()
        if not (self.settings.tasks or self.settings.manager) then return false end
        if self.activeJob~="tasks" then return false end
        local tasks=self:module("Tasks")
        local active=tasks and tasks.Active
        if not active or (active.Id~="RigBoss" and active.Id~="Offshore") then return false end
        local defs=self:module("TaskDefs")
        if not defs or type(defs.Get)~="function" or type(defs.Steps)~="function" then return false end
        local okDef,def=pcall(defs.Get,active.Id)
        if not okDef or type(def)~="table" then return false end
        local okSteps,steps=pcall(defs.Steps,def,active.Path)
        if not okSteps or type(steps)~="table" then return false end
        local step=steps[math.floor(tonumber(active.Step) or 1)]
        if type(step)~="table" then return false end
        if step.Role=="Fight" or step.Role=="Bridge" then return true end
        local text=type(step.Text)=="string" and step.Text or ""
        return text:find("Kill",1,true)~=nil
    end
    R.promptCooldown=setmetatable({},{__mode="k"})
    R.promptAttempts=setmetatable({},{__mode="k"})
    function R:request(name,callback)
        if self.actionPending then return false end
        local job={Name=name,At=os.clock()};self.actionPending=job
        local thread=task.spawn(function()
            local response=table.pack(pcall(callback))
            if not self.running or self.actionPending~=job then return end
            self.actionPending=nil
            if not response[1] then self:issue(name,response[2]);self.actionWait=os.clock()+6
            elseif response[2]==false then self:issue(name,response[3] or "原生接口拒绝该操作");self.actionWait=os.clock()+6 end
            self.lastAction={Name=name,Success=response[1] and response[2]~=false,At=os.clock()}
        end)
        job.Thread=thread;self.nativeTasks[thread]=true
        return true
    end
    function R:taskTargets()
        local results={}
        local tasks=self:module("Tasks")
        local active=tasks and tasks.Active
        if active and type(active.Targets)=="table" then
            for _,target in ipairs(active.Targets) do
                if #results>=8 then break end
                local point=C.taskPoint(target)
                if point then results[#results+1]=point
                elseif type(target)=="table" and C.finite(target.V or target.C) then
                    local drive=self:module("Drive")
                    local body=drive and drive.BodyOf(target.V or target.C)
                    if body and body.Chassis and body.Chassis.Parent then results[#results+1]=body.Chassis.Position
                    else
                        local vehicles=S.Workspace:FindFirstChild("Vehicles")
                        local vehicle=vehicles and vehicles:FindFirstChild(tostring(target.V or target.C))
                        local pose=vehicle and vehicle:GetAttribute("Pose")
                        if typeof(pose)=="CFrame" then results[#results+1]=pose.Position end
                    end
                end
            end
        end
        local markers=self:module("Markers")
        if markers and type(markers.List)=="function" and type(markers.Resolve)=="function" then
            local okList,list=pcall(markers.List)
            if okList and type(list)=="table" then
                for name,marker in pairs(list) do
                    if #results>=8 then break end
                    if type(name)=="string" and name:sub(1,4)=="Task" and type(marker)=="table" and marker.Target~=nil then
                        local okResolve,point=pcall(markers.Resolve,marker.Target)
                        if okResolve and C.vector(point) then results[#results+1]=point end
                    end
                end
            end
        end
        return results
    end
    function R:nearestPrompt(kind,range,from)
        local _,_,root=self:body()
        if not root then return nil end
        local best,distance=nil,range or self.settings.interactRange
        for prompt,data in pairs(self.prompts) do
            if prompt.Parent and prompt.Enabled and (not kind or data.Kind==kind) and os.clock()>(self.promptCooldown[prompt] or 0) then
                local point=self:position(prompt)
                if point then
                    local d=(point-(from or root.Position)).Magnitude
                    if d<distance then best,distance={Prompt=prompt,Kind=data.Kind,Point=point,Distance=(point-root.Position).Magnitude},d end
                end
            end
        end
        return best
    end
    function R:endPrompt()
        local held=self.promptHolding
        if held then
            self.promptHolding=nil
            if held.Key then sendKey(held.Key,false) end
            if type(held.Prompt.InputHoldEnd)=="function" then pcall(held.Prompt.InputHoldEnd,held.Prompt) end
        end
    end
    function R:interact(record)
        if self.promptHolding then return end
        local prompt=record.Prompt
        if not prompt.Parent or not prompt.Enabled then return end
        local _,_,root=self:body()
        if not root then return end
        local point=self:position(prompt)
        if not point then return end
        local reach=math.clamp(tonumber(prompt.MaxActivationDistance) or 10,1,20)
        if (point-root.Position).Magnitude>reach-0.5 then
            if self.settings.autoNavigate or self.activeJob=="tasks" then
                self:navigate(point,math.max(reach-2,2),true)
            end
            self.automationStatus="靠近："..tostring(prompt.ActionText or prompt.Name or "交互点")
            return
        end
        self:stopNavigation()
        local native=type(prompt.InputHoldBegin)~="function" or type(prompt.InputHoldEnd)~="function"
        if self.settings.quickInteract then pcall(self.applyQuickPrompt,self,prompt) end
        local attempts=(self.promptAttempts[prompt] or 0)+1
        self.promptAttempts[prompt]=attempts
        local duration=math.max(tonumber(prompt.HoldDuration) or 0,0)
        local heldKey=nil
        if native and record.Kind=="task" then
            local key=prompt.KeyboardKeyCode
            if type(key)=="EnumItem" and sendKey(key,true) then heldKey=key end
        end
        local waitExtra=record.Kind=="task" and 0.35 or 0.15
        self.promptHolding={Prompt=prompt,Until=os.clock()+duration+waitExtra,Kind=record.Kind,Native=native,Key=heldKey}
        self.promptCooldown[prompt]=os.clock()+duration+(attempts>=3 and 20 or 2)
        self.autoMiniAt=os.clock()+duration+8
        if not native then
            prompt:InputHoldBegin()
        else
            local hasLocal=(localConnections(prompt.Triggered) or localConnections(prompt.PromptButtonHoldBegan)) and type(firesignal)=="function"
            local function fireNative()
                if not self.running or not prompt.Parent then return end
                pcall(firesignal,prompt.PromptButtonHoldBegan)
                if duration>0 then task.wait(duration+0.06) else task.wait(0.03) end
                if self.running and prompt.Parent and prompt.Enabled~=false then pcall(firesignal,prompt.Triggered) end
            end
            if hasLocal then
                task.spawn(fireNative)
            elseif type(fireproximityprompt)=="function" then
                task.spawn(function() pcall(fireproximityprompt,prompt) end)
            elseif type(firesignal)=="function" then
                task.spawn(fireNative)
            else
                if heldKey then sendKey(heldKey,false) end
                self.promptHolding=nil
                self:issue("interact","当前环境不支持原生 Prompt 触发")
                return
            end
        end
        self.automationStatus="交互中："..tostring(prompt.ActionText or prompt.Name or "交互点")
    end
    local function wrap(group,object,name,callback,after)
        local original=object[name]
        assert(type(original)=="function","小游戏接口缺失："..name)
        R:patch(group,object,name,function(...)
            if after then
                local results=table.pack(original(...))
                callback(...)
                return table.unpack(results,1,results.n)
            end
            callback(...)
            return original(...)
        end)
    end
    function R:installMinigames()
        if self.miniInstalled and self.ledger.Groups.mini then assert(self.ledger:owned("mini"),"小游戏接口所有权改变");return end
        local ring=self:need("LockRing",{"Open","Pin","Needle","Urge","Close"})
        local lockRules=self:need("LockRules",{"Hit"})
        local bar=self:need("PocketBar",{"Open","Needle","Take","Untake","Close","Now"})
        local function lockEnabled()
            return self.running and (self.settings.lockpick or self.settings.manager or self.settings.lockpickPerfect
                or self.settings.autoRaid or self.settings.autoSafes or self.settings.lootPriority)
        end
        local function onNeedle(value)
            local session=self.lockSession
            if not session then return end
            session.Value=value
            -- Native Press redraws the needle before committing its input.
            -- Observe that redraw without recursively calling Press again.
            if session.Pressing then session.Pressed=true;return end
            if not lockEnabled() or self:blocked() or session.Pressed then return end
            local inWindow=C.finite(value) and C.finite(session.From) and C.finite(session.Zone) and session.Zone>0
                and (self.settings.lockpickPerfect and lockRules.Perfect(value,session.From,session.Zone) or not self.settings.lockpickPerfect and lockRules.Hit(value,session.From,session.Zone))
            if inWindow and type(session.Press)=="function" then
                session.Pressed=true
                session.Press()
            end
        end
        local ok,message=pcall(function()
            local originalOpen=ring.Open
            self:patch("mini",ring,"Open",function(info,...)
                if ring.IsOpen or not self.running then return originalOpen(info,...) end
                if type(info)~="table" or type(info.Press)~="function" then
                    self:off("lockpick","开锁会话回调布局不匹配")
                    if self.settings.manager then self:off("manager","开锁会话回调布局不匹配") end
                    return originalOpen(info,...)
                end
                local nativePress=info.Press
                local session={Cancel=info.Cancel,Pressed=false}
                local forwarded=table.clone(info)
                forwarded.Press=function(...)
                    if self.lockSession~=session then return nativePress(...) end
                    session.Pressing=true
                    local results=table.pack(pcall(nativePress,...))
                    session.Pressing=false
                    if not results[1] then error(results[2],0) end
                    return table.unpack(results,2,results.n)
                end
                session.Press=forwarded.Press;self.lockSession=session
                local results=table.pack(pcall(originalOpen,forwarded,...))
                if not results[1] then
                    if self.lockSession==session then self.lockSession=nil end
                    error(results[2],0)
                end
                return table.unpack(results,2,results.n)
            end)
            wrap("mini",ring,"Pin",function(from,zone)
                if self.lockSession then
                    self.lockSession.From=from;self.lockSession.Zone=zone
                    self.lockSession.Value=nil;self.lockSession.Pressed=false
                end
            end)
            wrap("mini",ring,"Needle",function(value)
                local handled,problem=pcall(onNeedle,value)
                if not handled then
                    self.lockSession=nil;self:off("lockpick",problem)
                    if self.settings.manager then self:off("manager",problem) end
                    self:issue("automation/lockpick",problem)
                end
            end,true)
            local originalUrge=ring.Urge
            self:patch("mini",ring,"Urge",function(value,...)
                -- Step continues after Needle returns; keep its slow-motion
                -- hint off when a same-frame press has already set the pin.
                if lockEnabled() and self.lockSession and self.lockSession.Pressed then value=false end
                return originalUrge(value,...)
            end)
            wrap("mini",ring,"Close",function() self.lockSession=nil end)
            wrap("mini",bar,"Open",function(info)
                local slots={};for i,slot in ipairs(info.Slots) do slots[i]=table.clone(slot) end
                self.pocketSession={Press=info.Press,Leave=info.Leave,Slots=slots,Needle=info.Needle,At=0}
            end)
            wrap("mini",bar,"Needle",function(value) if self.pocketSession then self.pocketSession.Needle=value end end)
            wrap("mini",bar,"Take",function(index) if self.pocketSession and self.pocketSession.Slots[index] then self.pocketSession.Slots[index].Taken=true end end)
            wrap("mini",bar,"Untake",function(index) if self.pocketSession and self.pocketSession.Slots[index] then self.pocketSession.Slots[index].Taken=false end end)
            wrap("mini",bar,"Close",function() self.pocketSession=nil end)
        end)
        if not ok then self.ledger:restore("mini");error(message,0) end
        self.miniInstalled=true
    end
    function R:clearMinigames()
        self:endPrompt()
        if os.clock()<(self.autoMiniAt or 0) then
            if self.lockSession and type(self.lockSession.Cancel)=="function" then pcall(self.lockSession.Cancel) end
            if self.pocketSession and type(self.pocketSession.Leave)=="function" then pcall(self.pocketSession.Leave) end
        end
        self.lockSession,self.pocketSession,self.miniInstalled=nil,nil,false
        self.ledger:restore("mini")
    end
    R:every("automation/minigames",0.016,function()
        local enabled=R.settings.lockpick or R.settings.pocket or R.settings.manager or R.settings.lockpickPerfect
            or R.settings.pocketPerfect or R.settings.autoRaid or R.settings.autoSafes or R.settings.lootPriority
        if not enabled then
            if R.miniInstalled then R:clearMinigames() end
            return
        end
        R:installMinigames()
        if R:blocked() then return end
        local session=R.pocketSession
        if (R.settings.pocket or R.settings.manager or R.settings.pocketPerfect) and session and os.clock()>session.At and type(session.Needle)=="table" then
            local rules=R:need("PocketRules",{"NeedleAt","SlotAt"})
            local bar=R:need("PocketBar",{"Now"})
            local now=bar.Now()
            local value=rules.NeedleAt(session.Needle,now)
            local slot=nil
            if R.settings.pocketPerfect then
                local nextValue=rules.NeedleAt(session.Needle,now+0.02)
                local bestGap=nil
                for index,candidate in pairs(session.Slots or {}) do
                    if not candidate.Taken and candidate.Locked==nil and C.finite(candidate.Center) and C.finite(candidate.Window) and candidate.Window>0 then
                        local gap=math.abs(value-candidate.Center)
                        if gap<=candidate.Window*0.5 and (gap<=math.min(candidate.Window*0.2,0.02) or math.abs(nextValue-candidate.Center)>=gap) then
                            if not bestGap or gap<bestGap then bestGap=gap;slot=index end
                        end
                    end
                end
                if not slot then slot=rules.SlotAt(value,session.Slots,0) end
            else
                slot=rules.SlotAt(value,session.Slots,0)
            end
            if slot and type(session.Press)=="function" then session.At=os.clock()+0.15;session.Press() end
        end
    end,{"lockpick","pocket","manager","lockpickPerfect","pocketPerfect","autoRaid","autoSafes","lootPriority"})
    function R:recordPoint()
        local _,_,root=self:body();assert(root,"等待角色")
        assert(#self.route<120,"路线最多 120 个点")
        self.route[#self.route+1]=root.Position
        self.automationStatus="已记录路线点 "..#self.route
    end
    function R:clearRoute()
        self:stopNavigation();self.route={};self.routeIndex=1
    end
    local function chooseJob()
        if R.settings.manager then
            local tasks=R:module("Tasks")
            local priorities=R.settings.routeMode=="NPC → 搜刮 → 任务" and {"farm","loot","tasks","heist"}
                or R.settings.routeMode=="扒窃 → 搜刮" and {"pocket","loot"} or {"tasks","heist","loot","farm"}
            for _,name in ipairs(priorities) do
                if name=="tasks" and tasks and tasks.Active then return name end
                if name=="heist" and R:nearestPrompt("heist") then return name end
                if name=="loot" and R:nearestPrompt("loot") then return name end
                if name=="pocket" and R:nearestPrompt("pocket") then return name end
                if name=="farm" then for _,entry in ipairs(R.actors) do if entry.NPC and not entry.Friendly then return name end end end
            end
            return "tasks"
        end
        if R.settings.tasks then return "tasks" end
        if R.settings.robbery then return "heist" end
        if R.settings.pocket then return "pocket" end
        if R.settings.loot then return "loot" end
        if R.settings.farm then return "farm" end
        return nil
    end
    R:every("automation/flow",0.2,function()
        local _,humanoid,root=R:body()
        if not root or R:blocked() or humanoid.Health<=R.settings.lowHealth then
            R.activeJob=nil;R:releaseInputs();R:stopNavigation();R:endPrompt()
            R.automationStatus=not root and "等待重生" or R:blocked() and "菜单 / 输入 / 失焦，已暂停" or "低血量暂停"
            return
        end
        if R.promptHolding then
            local hold=R.promptHolding
            if not hold.Prompt.Parent or not hold.Prompt.Enabled or os.clock()>=hold.Until then R:endPrompt() end
            return
        end
        if R.actionPending then
            R.automationStatus="等待："..R.actionPending.Name
            if os.clock()-R.actionPending.At>10 then R:issue("ActionTimeout","原生请求尚未返回，暂停追加操作") end
            return
        end
        if os.clock()<(R.actionWait or 0) then return end
        local job=chooseJob();R.activeJob=job
        if not job then R:stopNavigation();return end
        if R.settings.autoEquip and R.settings.farmWeapon~="" and job=="farm" then
            local inventory=R:need("Inventory",{"GetEquippedItem","ToggleEquip"})
            if inventory.GetEquippedItem()~=R.settings.farmWeapon and os.clock()>(R.equipAt or 0) then
                local slot=table.find(inventory.Slots,R.settings.farmWeapon)
                if slot then R.equipAt=os.clock()+3;R:request("自动装备",function() return inventory.ToggleEquip(slot) end);return end
            end
        end
        if job=="tasks" then
            local tasks=R:need("Tasks",{"Offer","Start","Drop"})
            local preferred=preferredTaskId()
            local active=tasks.Active
            if active and preferred and active.Id~=preferred and os.clock()>(R.taskSwitchAt or 0) then
                R.taskSwitchAt=os.clock()+15
                R:request("切换任务",function() return tasks.Drop() end)
                return
            end
            if not active and os.clock()>(R.taskAskAt or 0) then
                local offer,state=tasks.Offer()
                local id=preferred
                if not id and state=="Ready" and type(offer)=="table" then id=offer.Id end
                if id then
                    R.taskAskAt=os.clock()+10
                    R:request("接取任务",function() return tasks.Start(id,false) end)
                else
                    R.automationStatus="等待可接任务"
                end
                return
            end
            local targets=R:taskTargets()
            local point,best=nil,math.huge
            for _,value in ipairs(targets) do local d=(value-root.Position).Magnitude;if d<best then best=d;point=value end end
            local rigTask=active and (active.Id=="Offshore" or active.Id=="RigBoss")
            local record=nil
            if rigTask then
                record=R:nearestPrompt("task",80,point or root.Position)
                if not record then record=R:nearestPrompt("task",math.max(R.settings.interactRange or 35,40)) end
                if record then point=record.Point end
            else
                record=R:nearestPrompt(nil,35,point)
            end
            if record and (not point or rigTask or (record.Point-point).Magnitude<35) then
                R:interact(record)
            elseif point then
                if R.settings.autoNavigate or rigTask then
                    R:navigate(point,5,true);R.automationStatus="前往任务目标"
                else
                    R.automationStatus=tasks.Active and "任务进行中，等待目标更新" or "等待任务"
                end
            elseif rigTask then
                R.automationStatus="Rig 任务："..tostring(active.Step or 1).." 阶段等待交互点"
            else
                R.automationStatus=tasks.Active and "任务进行中，等待目标更新" or "等待任务"
            end
        elseif job=="farm" then
            local target=R.target
            if target and target.NPC then
                if R.settings.autoNavigate and target.Distance>R.settings.farmDistance then R:navigate(target.Root.Position,R.settings.farmDistance)
                else R:stopNavigation() end
                R.automationStatus="NPC："..target.Model.Name
            else R.automationStatus="搜索 NPC" end
            if R.settings.loot or R.settings.manager then
                local record=R:nearestPrompt("loot",12)
                if record then R:interact(record) end
            end
        else
            local record=R:nearestPrompt(job)
            if record then R:interact(record)
            else
                R.automationStatus="搜索："..job
                if R.settings.autoNavigate and #R.route>0 then
                    local index=R.routeIndex or 1
                    if R:navigate(R.route[index],5) then
                        if index==#R.route and not R.settings.routeLoop then R:Stop()
                        else R.routeIndex=C.nextRoute(index,#R.route) end
                    end
                else R:stopNavigation() end
            end
        end
    end,{"farm","robbery","tasks","loot","pocket","manager"})
end

end)()

local InstallSupport = (function()
return function(R)
    local C,S=R.Core,R.Services
    R.quickRecords=setmetatable({},{__mode="k"})
    R.shownPrompts=setmetatable({},{__mode="k"})
    R.promptCycles=setmetatable({},{__mode="k"})
    local function writeHold(prompt,record,desired)
        local ok,message=pcall(function() prompt.HoldDuration=desired end)
        local readable,current=pcall(function() return prompt.HoldDuration end)
        if readable then record.Value=current end
        assert(ok,message)
        assert(readable and C.finite(current) and math.abs(current-desired)<0.0001,"交互时长写入失败")
    end
    function R:restoreStamina()
        local hook=self.staminaHook
        if not hook then return true end
        hook.Enabled=false
        local failed={}
        for i=#hook.References,1,-1 do
            local reference=hook.References[i]
            local ok=pcall(function()
                local values=debug.getupvalues(reference.Function)
                if values[reference.Index]==hook.Proxy then
                    debug.setupvalue(reference.Function,reference.Index,hook.Native)
                    assert(debug.getupvalues(reference.Function)[reference.Index]==hook.Native,"体力引用恢复失败")
                end
            end)
            if not ok then failed[#failed+1]=reference end
        end
        hook.References=failed
        if #failed==0 then self.staminaHook=nil;return true end
        self:issue("infiniteStamina","部分体力引用尚未恢复")
        return false
    end
    function R:installStamina()
        if self.staminaHook then
            assert(self.staminaHook.Enabled,"旧体力引用未恢复，不能重新接入")
            for _,reference in ipairs(self.staminaHook.References) do
                assert(debug.getupvalues(reference.Function)[reference.Index]==self.staminaHook.Proxy,"体力接口已被其他代码接管")
            end
            return
        end
        assert(type(debug.getupvalues)=="function" and type(debug.setupvalue)=="function","无限体力需要 debug.getupvalues / debug.setupvalue")
        local client=self:need("Stamina",{"Get","Spend","Restore","Init"})
        local native=self:need("StaminaRules",{"Step","New","CanJump"})
        assert(type(native.Tuning)=="table" and C.finite(native.Tuning.Max) and native.Tuning.Max>0,"体力参数布局不匹配")
        local hook={Native=native,Proxy=table.clone(native),References={},Enabled=true}
        local function active() return hook.Enabled and self.running and self.settings.infiniteStamina end
        hook.Proxy.Step=function(state,parameters,dt)
            if not active() then return native.Step(state,parameters,dt) end
            local maximum=parameters.Max or native.Tuning.Max
            if not C.finite(maximum) or maximum<=0 then
                hook.Enabled=false;self:off("infiniteStamina","体力上限无效，已暂停本地锁定")
                return native.Step(state,parameters,dt)
            end
            -- Only this client's lexical references receive the proxy. The
            -- frozen shared module, flags, server state and other consumers
            -- retain the original Step implementation.
            return {Value=maximum,Winded=false,Idle=math.max(state.Idle or 0,(native.Tuning.Delay or 0)+1)}
        end
        hook.Proxy.CanJump=function(state)
            if active() then return true end
            return native.CanJump(state)
        end
        local functions,seen={},{}
        for _,value in pairs(client) do if type(value)=="function" then functions[#functions+1]=value end end
        local head=1
        while head<=#functions and head<=180 do
            local fn=functions[head];head+=1
            if not seen[fn] then
                seen[fn]=true
                local ok,values=pcall(debug.getupvalues,fn)
                if ok and type(values)=="table" then
                    for index,value in pairs(values) do
                        if value==native then
                            assert(type(index)=="number","执行器上值索引格式不匹配")
                            hook.References[#hook.References+1]={Function=fn,Index=index}
                        elseif type(value)=="function" and not seen[value] then functions[#functions+1]=value end
                    end
                end
            end
        end
        assert(#hook.References>=3,"Client/Stamina 的扣除 / 恢复 / 更新引用布局不匹配")
        self.staminaHook=hook
        local ok,message=pcall(function()
            for _,reference in ipairs(hook.References) do
                local value=debug.getupvalues(reference.Function)[reference.Index]
                assert(value==native or value==hook.Proxy,"体力引用在接入期间改变")
                debug.setupvalue(reference.Function,reference.Index,hook.Proxy)
                assert(debug.getupvalues(reference.Function)[reference.Index]==hook.Proxy,"体力引用写入失败")
            end
            local character=self:body()
            if character then client.Restore(1,character) end
        end)
        if not ok then self:restoreStamina();error(message,0) end
    end
    function R:applyQuickPrompt(prompt)
        if not self.settings.quickInteract or not prompt.Parent or not prompt.Enabled then return false end
        local value: number=prompt.HoldDuration
        if not C.finite(value) or value<0 then return false end
        local record: {Original: number,Value: number,Conflict: boolean?,Cycle: number}?=self.quickRecords[prompt]
        if record then
            if record.Conflict then
                if (self.promptCycles[prompt] or 0)==record.Cycle then return false end
                -- A newly shown interaction is a fresh session. Its current
                -- native duration becomes the restoration baseline.
                record.Original=value;record.Value=value;record.Conflict=false
                record.Cycle=self.promptCycles[prompt] or 0
                self.status.QuickInteract="新交互会话，已重新适配时长"
            end
            if value~=record.Value then
                record.Conflict=true
                self.status.QuickInteract="游戏更新了交互时长，当前会话保留新值"
                return false
            end
            local desired=math.min(record.Original,self.settings.quickHold)
            if math.abs(desired-record.Value)>=0.0001 then writeHold(prompt,record,desired) end
            return true
        end
        local desired=math.min(value,self.settings.quickHold)
        if desired==value then return true end
        local entry={Object=prompt,Key="HoldDuration",Original=value,Value=value,Cycle=self.promptCycles[prompt] or 0}
        self.ledger.Groups.quick=self.ledger.Groups.quick or {}
        table.insert(self.ledger.Groups.quick,entry)
        self.quickRecords[prompt]=entry
        writeHold(prompt,entry,desired)
        return true
    end
    function R:restoreQuick()
        local ok=self.ledger:restore("quick")
        if ok then self.quickRecords=setmetatable({},{__mode="k"}) end
        return ok
    end
    function R:stopSupport()
        local stamina=self:restoreStamina()
        local quick=self:restoreQuick()
        return stamina and quick
    end
    if S.Prompts.PromptShown and S.Prompts.PromptHidden then
        R:connect(S.Prompts.PromptShown,function(prompt)
            if not R.shownPrompts[prompt] then R.promptCycles[prompt]=(R.promptCycles[prompt] or 0)+1 end
            R.shownPrompts[prompt]=true
        end)
        R:connect(S.Prompts.PromptHidden,function(prompt) R.shownPrompts[prompt]=nil end)
    end
    local prior=R.onSetting
    R.onSetting=function(self,name,value)
        if prior then prior(self,name,value) end
        if name=="infiniteStamina" then
            if value then self:installStamina() else assert(self:restoreStamina(),"体力引用恢复失败") end
        elseif name=="quickInteract" and not value then
            self:endPrompt()
            assert(self:restoreQuick(),"交互时长恢复失败")
        elseif (name=="speed" or name=="bhop" or name=="jump") and not value then self:releaseGroundDrive() end
        if name=="autoNavigate" and not value then self:stopNavigation() end
    end
    R:every("support/stamina",0.2,function()
        if R.settings.infiniteStamina then R:installStamina()
        elseif R.staminaHook then R:restoreStamina() end
    end,{"infiniteStamina"})
    R:every("support/interact",0.1,function()
        if not R.settings.quickInteract then if R.ledger.Groups.quick then R:restoreQuick() end;return end
        local _,_,root=R:body()
        if not root then return end
        local candidates={}
        for prompt in pairs(R.shownPrompts) do candidates[prompt]=true end
        local scanned=0
        for prompt in pairs(R.prompts) do
            if scanned>=120 then break end
            scanned+=1
            local point=R:position(prompt)
            if point and (point-root.Position).Magnitude<=math.min(prompt.MaxActivationDistance,20) then candidates[prompt]=true end
        end
        for prompt in pairs(candidates) do
            if prompt.Parent then R:applyQuickPrompt(prompt) else R.shownPrompts[prompt]=nil end
        end
    end,{"quickInteract"})
end

end)()

local InstallConfiguration = (function()
return function(R,api)
    local C=R.Core
    local DIRECTORY="place83200528182906-obs-configs"
    local LEGACY="place83200528182906-obs.json"
    local SCOPE="83200528182906/obs"
    R.configFS=api or {read=readfile,write=writefile,list=listfiles,exists=isfile,folder=isfolder,mkdir=makefolder,delete=delfile}
    local function path(name)
        local canonical,file=C.profileKey(name)
        return DIRECTORY.."/"..file,canonical
    end
    local function ensureFolder(fs)
        if type(fs.folder)=="function" and fs.folder(DIRECTORY) then return end
        assert(type(fs.mkdir)=="function","执行器未提供 makefolder，无法创建配置目录")
        local ok,message=pcall(fs.mkdir,DIRECTORY)
        assert(ok or type(fs.folder)=="function" and fs.folder(DIRECTORY),"创建配置目录失败："..tostring(message))
    end
    local function decode(text)
        assert(type(text)=="string" and #text<=2097152,"配置文件内容无效或超过 2 MB")
        local value=R.Services.Http:JSONDecode(text)
        assert(type(value)=="table" and type(value.settings)=="table","配置格式不匹配")
        return value
    end
    function R:profileList()
        local fs=self.configFS
        local names,seen={"默认"},{["默认"]=true}
        if type(fs.list)~="function" then self.status.Profiles="未提供 listfiles，可手动输入配置名";return names end
        if type(fs.folder)=="function" and not fs.folder(DIRECTORY) then return names end
        local ok,entries=pcall(fs.list,DIRECTORY)
        assert(ok and type(entries)=="table","读取配置目录失败："..tostring(entries))
        local count=0
        for _,entry in pairs(entries) do
            count+=1;if count>256 then break end
            local name=C.profileFromFile(entry)
            if name and not seen[name] then names[#names+1]=name;seen[name]=true end
        end
        table.sort(names,function(a,b)if a==b then return false elseif a=="默认" then return true elseif b=="默认" then return false end;return a<b end)
        self.status.Profiles=string.format("可选配置 %d 个",#names)
        return names
    end
    function R:saveProfile(name)
        local fs=self.configFS
        assert(type(fs.write)=="function","执行器未提供 writefile")
        local file,canonical=path(name)
        local settings={}
        for key,value in pairs(self.settings) do
            if key~="profileName" and key~="profileChoice" then
                assert(type(value)=="boolean" or type(value)=="string" or C.finite(value),"配置包含无效值："..key)
                settings[key]=value
            end
        end
        C.fistSettings(settings)
        local route={}
        for i,point in ipairs(self.route or {}) do
            assert(i<=120 and C.vector(point),"巡逻路线格式无效")
            route[i]={point.X,point.Y,point.Z}
        end
        local encoded=self.Services.Http:JSONEncode({version=2,scope=SCOPE,name=canonical,settings=settings,route=route})
        ensureFolder(fs);fs.write(file,encoded)
        if type(fs.read)=="function" then assert(fs.read(file)==encoded,"配置写入回读不一致") end
        self.settings.profileName=canonical
        self.pendingControls=self.pendingControls or {};self.pendingControls.profileName=canonical
        self.activeProfile=canonical;self.status.Profiles="已保存："..canonical
        return canonical
    end
    function R:loadProfile(name)
        local fs=self.configFS
        assert(type(fs.read)=="function","执行器未提供 readfile")
        local file,canonical=path(name)
        local readOk,text=pcall(fs.read,file)
        local legacy=false
        if not readOk and canonical=="默认" then readOk,text=pcall(fs.read,LEGACY);legacy=readOk end
        assert(readOk,"读取配置失败："..tostring(text))
        local value=decode(text)
        if legacy then assert(value.version==1 and value.scope==nil,"旧版配置格式不匹配")
        else assert(value.version==2 and value.scope==SCOPE and value.name==canonical,"配置所属项目或名称不匹配") end
        local nextSettings=table.clone(self.settings)
        local updates={}
        for key,current in pairs(self.settings) do
            local candidate=value.settings[key]
            if key~="profileName" and key~="profileChoice" and candidate~=nil then
                assert(type(candidate)==type(current),"配置字段类型不匹配："..key)
                if type(candidate)=="number" then
                    assert(C.finite(candidate),"配置数值无效："..key)
                    local limits=self.limits and self.limits[key]
                    if limits then candidate=math.clamp(candidate,limits[1],limits[2]) end
                elseif type(candidate)=="string" then
                    assert(#candidate<=160,"配置文本过长："..key)
                    local values=self.values and self.values[key]
                    if values then assert(table.find(values,candidate),"配置选项无效："..key) end
                end
                nextSettings[key]=candidate;updates[key]=candidate
            end
        end
        C.fistSettings(nextSettings)
        local route={}
        assert(value.route==nil or type(value.route)=="table","巡逻路线格式无效")
        for i,point in ipairs(value.route or {}) do
            assert(i<=120 and type(point)=="table" and C.finite(point[1]) and C.finite(point[2]) and C.finite(point[3]),"巡逻路线坐标无效")
            route[i]=Vector3.new(point[1],point[2],point[3])
        end
        -- Validate the entire file before stopping or changing live settings.
        -- Stop() cleans up active hooks/inputs and resets every stopKey.
        self:Stop()
        -- Restore saved switches and parameters. Assign directly after Stop so a
        -- load running in a native filesystem helper cannot trigger protected UI
        -- or module installers synchronously; the periodic feature loops apply
        -- the restored switches once their modules are ready.
        local changed=false
        for key,candidate in pairs(updates) do
            if self.settings[key]~=candidate then
                self.settings[key]=candidate
                changed=true
            end
        end
        if changed then self.revision=(self.revision or 0)+1 end
        self.route=route;self.settings.profileName=canonical;self.activeProfile=canonical
        -- Native cleanup and filesystem/JSON operations must finish before UI
        -- painting. The runtime applies this data from a fresh owned UI job.
        self.pendingControls=self.pendingControls or {}
        for key,setting in pairs(self.settings) do if key~="profileChoice" then self.pendingControls[key]=setting end end
        self.status.Profiles=(legacy and "已读取旧版默认配置" or "已读取："..canonical).."；开关与参数同步恢复"
        return canonical
    end
    function R:deleteProfile(name)
        local fs=self.configFS
        assert(type(fs.delete)=="function" and type(fs.read)=="function","删除配置需要 delfile / readfile")
        local file,canonical=path(name)
        local value=decode(fs.read(file))
        assert(value.version==2 and value.scope==SCOPE and value.name==canonical,"拒绝删除不属于本项目的配置")
        fs.delete(file)
        if type(fs.exists)=="function" then assert(not fs.exists(file),"配置删除回读失败") end
        if self.activeProfile==canonical then self.activeProfile=nil end
        self.status.Profiles="已删除："..canonical
    end
    function R:save()return self:saveProfile(self.settings.profileName)end
    function R:load()return self:loadProfile(self.settings.profileName)end
    function R:selectProfile(name)
        local canonical=C.profileKey(name)
        self:Set("profileChoice",canonical)
        -- Re-selecting the same dropdown entry must replace a separately
        -- edited name too; Set itself skips callbacks for identical values.
        self:Set("profileName",canonical)
        self.pendingControls=self.pendingControls or {};self.pendingControls.profileName=canonical
    end
    local prior=R.onSetting
    R.onSetting=function(self,name,value)
        if prior then prior(self,name,value) end
        if name=="profileName" then
            local canonical=C.profileKey(value)
            self.settings.profileName=canonical
            self.pendingControls=self.pendingControls or {};self.pendingControls.profileName=canonical
        end
        if name=="profileChoice" then
            self:Set("profileName",value)
            self.pendingControls=self.pendingControls or {};self.pendingControls.profileName=value
        end
    end
end

end)()

local InstallStatus = (function()
-- Collect game data on the runtime owner. GUI jobs receive immutable strings
-- and never call game modules between protected Instance operations.
return function(R,labels)
    local keys={"status","job","gun","fist","melee","profile","car"}
    local applied={}
    local stats={collected=0,painted=0,writes=0,skipped=0,readFailures=0,writeFailures=0}
    local readErrors={}
    for _,key in ipairs(keys) do assert(labels[key] and type(labels[key].SetText)=="function","缺少状态标签："..key) end
    local function read(key,callback,fallback)
        local ok,value=pcall(callback)
        if ok and type(value)=="string" then readErrors[key]=nil;return value end
        local message=tostring(ok and "状态读取返回值不是文本" or value)
        stats.readFailures+=1;readErrors[key]=message
        R:issue("status/data/"..key,message)
        return fallback.."（读取失败）"
    end
    local renderer={}
    function renderer.collect()
        assert(R.queue.isOwner(),"状态数据必须在入口线程读取，不能在界面绘制协程中调用游戏模块")
        stats.collected+=1
        local status=R.status or {}
        local frame={
            fist=tostring(status.FistRange or "已关闭"),melee=tostring(status.MeleeRange or "已关闭"),
            profile=tostring(status.Profiles or "配置尚未保存"),
        }
        frame.status=read("status",function()
            local ready,total=0,0
            for key in pairs(R.paths or {}) do total+=1;if R.modules and R.modules[key] then ready+=1 end end
            local actors=type(R.actors)=="table" and #R.actors or 0
            local text=string.format("模块 %d/%d · 角色 %d\n界面待处理 %d",ready,total,actors,R.queue.snapshot().active)
            if status.Reset then text..="\n重置："..tostring(status.Reset) end
            return text
        end,"状态不可用")
        frame.job=tostring(R.automationStatus or "尚未启动").."\n路线点："..#(R.route or {})
        frame.gun=read("gun",function()
            local gun=R:gunDefinition()
            if not gun then return "等待持枪" end
            local rate=R.Core.finite(gun.FireRate) and gun.FireRate or 0
            local text=string.format("%s · %s\n射速 %.2f 发/秒",tostring(gun.Item or "枪械"),tostring(gun.Mode or "未知模式"),rate)
            if status.BulletTeleport then text..="\n子弹传送："..tostring(status.BulletTeleport) end
            if status.Muzzle then text..="\n伸枪："..tostring(status.Muzzle) end
            if status.BulletRay then text..="\n子弹射线："..tostring(status.BulletRay) end
            if status.Ragebot then text..="\nRagebot："..tostring(status.Ragebot) end
            return text
        end,"枪械状态不可用")
        frame.car=read("car",function()
            local drive=R:module("Drive")
            local car=drive and drive.GetCar()
            return car and ("驾驶载具 "..tostring(car.Id)) or "等待驾驶"
        end,"载具状态不可用")
        return table.freeze(frame)
    end
    local paint=R.queue.owned(function(frame)
        stats.painted+=1
        for _,key in ipairs(keys) do
            local text=frame[key]
            assert(type(text)=="string","界面状态快照包含非文字字段："..key)
            if applied[key]==text then stats.skipped+=1
            else
                -- Cache only after SetText and its layout work both succeed.
                -- Obsidian changes Label.Text before touching TextLabel.Text.
                stats.lastField=key
                local ok,message=xpcall(function()labels[key]:SetText(text)end,function(problem)
                    if type(debug.traceback)=="function" then return debug.traceback(tostring(problem),2) end
                    return tostring(problem)
                end)
                if not ok then stats.writeFailures+=1;stats.lastFailedField=key;error(message,0) end
                applied[key]=text;stats.writes+=1;stats.lastField=nil
            end
        end
    end,"latest","832 status")
    function renderer.update()paint(renderer.collect())end
    function renderer.snapshot()
        local result=table.clone(stats)
        result.readErrors=table.clone(readErrors)
        return result
    end
    renderer.enqueue=paint
    R:every("UI/status",0.5,renderer.update)
    return renderer
end

end)()

local InstallCharacterControl = (function()
return function(R,api)
    local C=R.Core
    local now=api and api.now or os.clock
    local driver=api and api.task or task
    local function finishReset(request,message)
        if R.resetRequest~=request then return end
        request.Cancelled=true
        if request.Worker and coroutine.status(request.Worker)~="dead" and request.Worker~=coroutine.running() then pcall(driver.cancel,request.Worker) end
        R.resetRequest=nil;R.status.Reset=message
    end
    function R:cancelReset(message)
        local request=self.resetRequest
        if request then finishReset(request,message or "已取消本地等待；已发送的请求可能仍由游戏处理") end
    end
    function R:requestReset()
        assert(self.running and not self.unloading,"脚本正在卸载，无法重置")
        assert(not self.resetRequest,"重置操作正在处理，请等待游戏结果")
        local at=now()
        assert(at>=(self.nextResetAt or 0),"重置按钮冷却中，请稍后再试")
        self.nextResetAt=at+3
        self.resetRequest={At=at,Deadline=at+10,Stage="queued"}
        self.status.Reset="已排队，等待清理并请求游戏重置"
    end
    function R:updateReset()
        local request=self.resetRequest
        if not request then return end
        if not self.running then finishReset(request,"脚本已停止，本地重置等待已取消");return end
        local at=now()
        if at>=request.Deadline then finishReset(request,"等待超时，未确认重置完成；请检查游戏状态");return end
        if request.Stage=="queued" then
            local character=self:body()
            if not character then finishReset(request,"当前角色未就绪或已死亡，请等待游戏复活");return end
            local network=self:module("Network")
            if not network then self.status.Reset="等待游戏 Network 模块";return end
            assert(type(network.Send)=="function","Network.Send 接口不匹配")
            self:Stop(true)
            assert(not self.staminaHook and not self.meleeHook and not self.groundDrive and next(self.ledger.Groups)==nil,"部分脚本状态未恢复，已取消重置请求")
            request.Character=character;request.Generation=character:GetAttribute("_RespawnGeneration");request.Stage="sending";request.Deadline=at+30
            self.status.Reset="正在请求游戏重置"
            local worker=driver.spawn(function()
                if request.Cancelled or self.resetRequest~=request or not self.running or self.Player.Character~=character then return end
                local generation=character:GetAttribute("_RespawnGeneration")
                if C.finite(request.Generation) and C.finite(generation) and generation~=request.Generation then return end
                request.Sent=true
                -- Matches StarterPlayerScripts/Client/Main's reset callback.
                local ok,response=pcall(network.Send,network,"ResetCharacter",{},true)
                if request.Cancelled or self.resetRequest~=request or not self.running then return end
                request.ResponseDone=true;request.ResponseOk=ok;request.Response=response
            end)
            request.Worker=worker;self.nativeTasks[worker]=true
            return
        end
        if self.Player.Character and self.Player.Character~=request.Character then finishReset(request,"人物已更换，重置等待结束");return end
        local generation=request.Character:GetAttribute("_RespawnGeneration")
        if C.finite(request.Generation) and C.finite(generation) and generation~=request.Generation then finishReset(request,"检测到新出生代次，重置等待结束");return end
        if request.ResponseDone then
            if not request.ResponseOk then finishReset(request,"重置请求失败："..tostring(request.Response));return end
            local code=type(request.Response)=="table" and request.Response[1] or nil
            if code=="Combat" then finishReset(request,"游戏拒绝重置：当前处于战斗中");return end
            if code=="Dead" then finishReset(request,"游戏拒绝重置：角色已经死亡");return end
            if code~=nil then finishReset(request,"游戏返回重置状态："..tostring(code).."；未确认重置完成");return end
        end
        local character=request.Character
        local began,ends=character:GetAttribute("ResetBegan"),character:GetAttribute("ResetEnds")
        if C.finite(began) and C.finite(ends) and ends>began then
            local serverNow=self.Services.Workspace:GetServerTimeNow()
            assert(C.finite(serverNow),"服务器时间无效")
            self.status.Reset=string.format("游戏重置倒计时 %.1f 秒，等待新角色",math.max(ends-serverNow,0))
            request.Deadline=math.max(request.Deadline,math.min(at+math.max(ends-serverNow,0)+20,request.At+120))
        else self.status.Reset=request.Sent and "请求已发送，等待游戏重置状态" or "等待重置请求执行" end
    end
    local prior=R.onSetting
    R.onSetting=function(self,name,value)
        if prior then prior(self,name,value) end
    end
    R:every("character/reset",0.1,function()
        local ok,message=pcall(R.updateReset,R)
        if not ok then R:cancelReset("重置操作停止："..tostring(message));R:issue("reset",message) end
    end)
end

end)()

local InstallAdvanced = (function()
return function(R)
    local C,S=R.Core,R.Services
    local Workspace,Players,Collection=S.Workspace,S.Players,S.Collection
    local state={inputs={},pulses={},ownedKeys={},virtualCount={},ownedOwners={},serum={},powerBox={},raid={},escape={},hud=nil,claimed=nil}
    R.adv=state

    local function mod(key,methods)
        local value=R:module(key)
        if type(value)~="table" then return nil end
        if methods then
            for _,name in ipairs(methods) do
                if type(value[name])~="function" then return nil end
            end
        end
        return value
    end
    local function setStatus(text) R.status.Advanced=text end
    local function netSend(channel,payload,blocking)
        local network=mod("Network",{"Send"})
        if not network then return nil end
        local ok,result
        if blocking then ok,result=pcall(network.Send,network,channel,payload,true)
        else ok,result=pcall(network.Send,network,channel,payload) end
        if not ok then setStatus("网络错误："..tostring(result));return nil end
        return result
    end
    local function describe(value)
        if type(value)=="table" then
            local reason=value.Reason or value.Why
            if value.Ok==false then return "被拒绝"..(reason and ("："..tostring(reason)) or "") end
            return "Ok="..tostring(value.Ok)..(reason and (" "..tostring(reason)) or "")
        end
        return value==nil and "无答复" or tostring(value)
    end
    local function now() return os.clock() end
    local function rootBody()
        local character,humanoid,root=R:body()
        return character,humanoid,root
    end

    -- Action input helpers: release belongs only to this module.
    local function actionHandler() return mod("Action",{"FireInputAction"}) end
    local function rawFire(name,down,id)
        local handler=actionHandler()
        if not handler then return false end
        return (pcall(handler.FireInputAction,name,down,{Source="Synthetic",SourceId="Place832Obs:"..(id or "adv")..":"..name}))
    end
    local function setInput(name,down)
        if state.inputs[name]==down then return true end
        if rawFire(name,down,"adv") then state.inputs[name]=down;return true end
        return false
    end
    function R:advReleaseInputs()
        local names={}
        for name,down in pairs(state.inputs) do if down then names[#names+1]=name end end
        for _,name in ipairs(names) do rawFire(name,false,"adv");state.inputs[name]=nil end
        table.clear(state.pulses)
        if state.comboHeld then
            rawFire(state.comboHeld.Action,false,"combo");state.comboHeld=nil
        end
        if state.reloadHeld then
            rawFire("HeavyAttack",false,"reload");state.reloadHeld=nil
        end
    end
    function R:advPulse(name,active,hold,cooldown)
        local clock=now();local entry=state.pulses[name]
        if not active or R:blocked() then
            if entry and entry.Held then setInput(name,false);entry.Held=false;entry.NextAt=clock+cooldown end
            return false
        end
        if not entry then
            entry={Held=false,ReleaseAt=0,NextAt=0};state.pulses[name]=entry
        end
        if entry.Held then
            if clock>=entry.ReleaseAt then
                setInput(name,false);entry.Held=false;entry.NextAt=clock+cooldown
            end
        elseif clock>=entry.NextAt then
            if setInput(name,true) then entry.Held=true;entry.ReleaseAt=clock+hold end
        end
        return true
    end

    -- Virtual keyboard input for vehicle driving / ATrain. Ref-counted per owner.
    local vim=nil
    pcall(function() vim=game:GetService("VirtualInputManager") end)
    local function sendVirtual(key,down)
        if not vim then return false end
        return (pcall(function() vim:SendKeyEvent(down,key,false,game) end))
    end
    local function holdKey(owner,key,down)
        state.ownedKeys[owner]=state.ownedKeys[owner] or {}
        local owned=state.ownedKeys[owner]
        if down then
            if owned[key] then return true end
            local count=state.virtualCount[key] or 0
            if count==0 and not sendVirtual(key,true) then return false end
            state.virtualCount[key]=count+1;owned[key]=true;return true
        elseif owned[key] then
            owned[key]=nil
            local count=math.max((state.virtualCount[key] or 1)-1,0)
            if count<=0 then state.virtualCount[key]=nil;sendVirtual(key,false) else state.virtualCount[key]=count end
            return true
        end
        return true
    end
    local function releaseOwned(owner)
        for name,owned in pairs(state.ownedKeys) do
            if owner==nil or name==owner then
                local keys={};for key in pairs(owned) do keys[#keys+1]=key end
                for _,key in ipairs(keys) do holdKey(name,key,false) end
            end
        end
    end
    function R:advReleaseKeys() releaseOwned(nil) end

    -- Generic proximity prompt trigger. Native ExpressivePrompts wrappers use
    -- InputHoldBegin/End; raw client ProximityPrompts use local signal handlers
    -- when available, otherwise the executor's fireproximityprompt.
    local function signalHasConnections(signal)
        if type(getconnections)~="function" then return false end
        local ok,list=pcall(getconnections,signal)
        return ok and type(list)=="table" and #list>0
    end
    function R:advTrigger(prompt,label)
        if not prompt or not prompt.Parent then return false end
        if prompt.Enabled==false then return false end
        R.promptCooldown=R.promptCooldown or setmetatable({},{__mode="k"})
        local clock=now()
        if clock<(R.promptCooldown[prompt] or 0) then return false end
        local hold=tonumber(prompt.HoldDuration) or 0
        if hold<0 or hold>30 then return false end
        R.promptCooldown[prompt]=clock+math.max(hold,0.05)+2.5
        if type(prompt.InputHoldBegin)=="function" and type(prompt.InputHoldEnd)=="function" then
            local ok=pcall(prompt.InputHoldBegin,prompt)
            if not ok then return false end
            task.delay(math.max(hold,0)+0.15,function()
                pcall(prompt.InputHoldEnd,prompt)
            end)
            return true
        end
        local hasLocal=(signalHasConnections(prompt.Triggered) or signalHasConnections(prompt.PromptButtonHoldBegan)) and type(firesignal)=="function"
        if hasLocal then
            task.spawn(function()
                if not R.running or not prompt.Parent then return end
                pcall(firesignal,prompt.PromptButtonHoldBegan)
                if hold>0 then task.wait(hold+0.06) else task.wait(0.03) end
                if R.running and prompt.Parent and prompt.Enabled~=false then pcall(firesignal,prompt.Triggered) end
            end)
            return true
        end
        if type(fireproximityprompt)=="function" then
            if pcall(fireproximityprompt,prompt) then return true end
        end
        if type(firesignal)=="function" then
            task.spawn(function()
                if not R.running or not prompt.Parent then return end
                pcall(firesignal,prompt.PromptButtonHoldBegan)
                if hold>0 then task.wait(hold+0.06) else task.wait(0.03) end
                if R.running and prompt.Parent and prompt.Enabled~=false then pcall(firesignal,prompt.Triggered) end
            end)
            return true
        end
        return false
    end

    -- Common helpers.
    local function nativeFlowActive()
        local st=R.settings
        return (st.manager or st.farm or st.tasks or st.robbery or st.loot or st.pocket) and true or R.promptHolding~=nil or R.actionPending~=nil
    end
    local function powerOf(character)
        if not character then return nil end
        local powers=mod("Powers")
        if powers and type(powers.Of)=="function" then
            local ok,value=pcall(powers.Of,character)
            if ok and type(value)=="string" then return value end
        end
        for _,attribute in ipairs({"Power","Supe"}) do
            local value=character:GetAttribute(attribute)
            if type(value)=="string" then return value end
        end
        local value=Players.LocalPlayer:GetAttribute("Power")
        if type(value)=="string" then return value end
        return nil
    end
    local function nearestHostile(maxDistance)
        local _,_,root=rootBody();if not root then return nil,math.huge end
        local best,score=nil,maxDistance or math.huge
        for _,entry in ipairs(R.actors or {}) do
            if not entry.Friendly and entry.Model.Parent and entry.Humanoid.Health>0 then
                local distance=(entry.Root.Position-root.Position).Magnitude
                if distance<score then best={Point=entry.Root.Position,Model=entry.Model,Distance=distance,Entry=entry};score=distance end
            end
        end
        return best,score
    end
    local function containsAny(text,list)
        if type(text)~="string" then return false end
        for _,needle in ipairs(list) do
            if string.find(text,needle,1,true) then return true end
        end
        return false
    end
    local function containerRank(prompt)
        local text=""
        pcall(function() text=tostring(prompt.ObjectText or "") end)
        if containsAny(text,{"证物柜","Evidence"}) then return 1 end
        if containsAny(text,{"地板保险箱","保险箱","Floor safe","FloorSafe"}) then return 2 end
        if containsAny(text,{"帮派补给箱","Stash crate","StashCrate"}) then return 3 end
        if containsAny(text,{"带锁箱","Lockbox"}) then return 4 end
        return 9
    end
    local function isExitPrompt(prompt)
        local act=prompt:GetAttribute("Act")
        local actText=type(act)=="string" and act:lower() or ""
        local name=string.lower(tostring(prompt.Name or ""))
        local action=""
        pcall(function() action=string.lower(tostring(prompt.ActionText or "")) end)
        if containsAny(name,{"escape","exit","extract","cashout","leave","flee"}) then return true end
        if containsAny(actText,{"escape","exit","extract","cashout","sell","leave","flee"}) then return true end
        if containsAny(action,{"escape","exit","extract","cashout","leave","flee","sell","fence"}) then return true end
        if string.find(name,"heist",1,true) and containsAny(name,{"cash","sell","fence","exit","escape","extract"}) then return true end
        return false
    end
    local function promptCandidates()
        local st=R.settings
        local _,_,root=rootBody();if not root then return nil end
        local best=nil
        local scan=math.max((st.advRange or 12)*4,50)
        local clock=now()
        local seen={}
        local function consider(prompt,base,sub,label)
            if not prompt or not prompt.Parent then return end
            local point=R:position(prompt);if not point then return end
            local distance=(point-root.Position).Magnitude
            if distance>scan then return end
            local score=base*10000+(sub or 0)*100+distance
            if not best or score<best.Score then
                best={Prompt=prompt,Point=point,Distance=distance,Score=score,Label=label,Base=base}
            end
        end
        local function inspect(prompt)
            if seen[prompt] then return end
            seen[prompt]=true
            if not prompt.Parent then
                if R.prompts then R.prompts[prompt]=nil end
                return
            end
            if clock<(R.promptCooldown and R.promptCooldown[prompt] or 0) then return end
            local name=prompt.Name or ""
            if name=="Drive" then return end
            if st.autoExit and isExitPrompt(prompt) then consider(prompt,0,0,"撤离") end
            if st.autoBank and (name=="CashPickup" or name=="Rob") then consider(prompt,1,0,"银行 / ATM") end
            if st.autoMugging and name=="Mugging" then consider(prompt,1,1,"抢劫玩家") end
            if st.autoAirdrop and name=="AirdropOpen" then consider(prompt,1,2,"打开空投") end
            if st.autoRaid and name=="PickLock" then consider(prompt,2,0,"Raid 撬锁") end
            if st.autoDoor and (name=="Door" or name=="Hatch") then consider(prompt,3,0,"自动开门") end
            if name=="LootSearch" and (st.lootPriority or st.autoSafes) then
                local rank=containerRank(prompt)
                if st.lootPriority or (st.autoSafes and rank<9) then
                    local objectText="容器"
                    pcall(function() objectText=tostring(prompt.ObjectText or "容器") end)
                    consider(prompt,4,rank,"搜刮 "..objectText)
                end
            end
        end
        for prompt in pairs(R.prompts or {}) do inspect(prompt) end
        for prompt in pairs(R.shownPrompts or {}) do inspect(prompt) end
        return best
    end

    -- Local TestFlags / skill cooldown bypass. The game's skill gate uses
    -- CharacterHandler.Cooldowns (CooldownManager) and ignores TestFlags, so
    -- also neutralize its client-side GetRemaining while enabled. Saved
    -- attribute values are restored when both switches are off / Stop runs.
    local function restoreTestFlags()
        local saved=state.flagSaved
        if not saved then return end
        for _,name in ipairs({"NoCooldowns","InfiniteStamina","Godmode"}) do
            local entry=saved[name]
            if entry and Players.LocalPlayer:GetAttribute(name)==true then
                pcall(function() Players.LocalPlayer:SetAttribute(name,entry.had and entry.value or nil) end)
            end
        end
        state.flagSaved=nil
    end
    local function restoreCooldownHook()
        local hook=state.cooldownHook
        if not hook then return end
        state.cooldownHook=nil
        if rawget(hook.Class,"GetRemaining")==hook.Wrapper then
            pcall(function() hook.Class.GetRemaining=hook.Original end)
        end
    end
    local function restoreCooldownState()
        restoreTestFlags()
        local saved=state.wsSaved
        if saved then
            if Workspace:GetAttribute("PSNoCooldowns")==true then
                pcall(function() Workspace:SetAttribute("PSNoCooldowns",saved.had and saved.value or nil) end)
            end
            state.wsSaved=nil
        end
        restoreCooldownHook()
    end
    local function installCooldownHook()
        local current=state.cooldownHook
        if current then
            if rawget(current.Class,"GetRemaining")==current.Wrapper then return true end
            state.cooldownHook=nil
        end
        local client=mod("Character")
        local cooldowns=client and client.Cooldowns
        if not cooldowns then return false end
        local okMeta,metatable=pcall(getmetatable,cooldowns)
        if not okMeta or type(metatable)~="table" then return false end
        local class=rawget(metatable,"__index")
        if type(class)~="table" then class=metatable end
        local original=rawget(class,"GetRemaining")
        if type(original)~="function" then return false end
        local wrapper=function(self, skill)
            if R.running and (R.settings.skillNoCooldown or R.settings.testFlags) then return 0 end
            return original(self,skill)
        end
        local ok=pcall(function() rawset(class,"GetRemaining",wrapper) end)
        if ok and rawget(class,"GetRemaining")==wrapper then
            state.cooldownHook={Class=class,Original=original,Wrapper=wrapper}
            return true
        end
        setStatus("技能无冷却：CooldownManager.GetRemaining 不可写")
        return false
    end
    local function applyCooldownState()
        local st=R.settings
        local any=st.testFlags or st.skillNoCooldown
        if not any then restoreCooldownState();return end
        if not state.flagSaved then
            state.flagSaved={}
            for _,name in ipairs({"NoCooldowns","InfiniteStamina","Godmode"}) do
                local ok,value=pcall(function() return Players.LocalPlayer:GetAttribute(name) end)
                state.flagSaved[name]={had=ok and value~=nil,value=value}
            end
        end
        local desired={NoCooldowns=true,InfiniteStamina=st.testFlags==true,Godmode=st.testFlags==true}
        for _,name in ipairs({"NoCooldowns","InfiniteStamina","Godmode"}) do
            local entry=state.flagSaved[name]
            if desired[name] then
                if Players.LocalPlayer:GetAttribute(name)~=true then
                    pcall(function() Players.LocalPlayer:SetAttribute(name,true) end)
                end
            elseif Players.LocalPlayer:GetAttribute(name)==true then
                pcall(function() Players.LocalPlayer:SetAttribute(name,entry.had and entry.value or nil) end)
            end
        end
        if not state.wsSaved then
            local ok,value=pcall(function() return Workspace:GetAttribute("PSNoCooldowns") end)
            state.wsSaved={had=ok and value~=nil,value=value}
        end
        if Workspace:GetAttribute("PSNoCooldowns")~=true then
            pcall(function() Workspace:SetAttribute("PSNoCooldowns",true) end)
        end
        installCooldownHook()
        setStatus(st.skillNoCooldown and "技能无冷却：本地 CooldownManager 已清零 / NoCooldowns"
            or "TestFlags：NoCooldowns / InfiniteStamina / Godmode")
    end

    -- SerumBox raw protocol: List -> Begin -> MinSolve -> Solve -> Unlock -> Take.
    local function runSerumBox()
        local st=R.settings
        if not st.autoSerumBox or state.serum.busy then return end
        local clock=now()
        if clock<(state.serum.nextAt or 0) then return end
        state.serum.nextAt=clock+2.5
        local _,_,root=rootBody();if not root then return end
        state.serum.busy=true
        task.spawn(function()
            local function active() return R.running and R.settings.autoSerumBox and not R:blocked() end
            local function abort(id,message)
                if message then setStatus("血清箱："..message) end
                if id and R.settings.autoSerumBox then pcall(netSend,"SerumBox",{Action="Cancel",Id=id},false) end
                state.serum.busy=false;state.serum.id=nil;state.serum.nextAt=os.clock()+2
            end
            local function fail(message)
                state.serum.busy=false;state.serum.id=nil;state.serum.nextAt=os.clock()+2
                setStatus("血清箱："..message)
            end
            if not active() then fail("已停止");return end
            local result=netSend("SerumBox",{Action="List"},true)
            if not active() then fail("已停止");return end
            if type(result)~="table" then fail("List "..describe(result));return end
            local rules=mod("SerumBoxRules")
            local serverNow=Workspace:GetServerTimeNow()
            local best,bestDistance=nil,math.huge
            for _,case in pairs(result) do
                if type(case)=="table" and type(case.Id)=="number" and case.State=="Locked" and typeof(case.Landing)=="Vector3" then
                    local claimed=false
                    if rules and type(rules.Claimed)=="function" then
                        local ok,value=pcall(rules.Claimed,case,serverNow);claimed=ok and value==true
                    end
                    if not claimed then
                        local distance=(case.Landing-root.Position).Magnitude
                        if distance<bestDistance then best,bestDistance=case,distance end
                    end
                end
            end
            if not best then fail("无可用的 Locked 箱子");return end
            local range=math.max(st.advRange or 12,6)+3
            if bestDistance>range then
                state.serum.busy=false;state.serum.nextAt=os.clock()+0.5
                if not nativeFlowActive() and not state.driving and not R.actionPending then
                    R:navigate(best.Landing,math.max(st.advRange or 12,4),true);setStatus("接近血清箱")
                end
                return
            end
            local id=best.Id;local landing=best.Landing
            state.serum.id=id
            local beginResult=netSend("SerumBox",{Action="Begin",Id=id},true)
            if not (type(beginResult)=="table" and beginResult.Ok==true) then
                abort(id,"Begin "..describe(beginResult));return
            end
            local minSolve=3.5
            if rules and type(rules.TUNING)=="table" and type(rules.TUNING.MinSolve)=="number" then minSolve=rules.TUNING.MinSolve end
            local started=os.clock()
            while os.clock()-started<minSolve+0.45 do
                if not active() then abort(id,"已停止");return end
                task.wait(0.08)
            end
            local _,_,root2=rootBody()
            if not root2 or (root2.Position-landing).Magnitude>range+3 then abort(id,"已离开范围");return end
            local solve=netSend("SerumBox",{Action="Solve",Id=id},true)
            if not (type(solve)=="table" and solve.Ok==true) then abort(id,"Solve "..describe(solve));return end
            task.wait(0.28)
            if not active() then abort(id,"已停止");return end
            local unlock=netSend("SerumBox",{Action="Unlock",Id=id},true)
            if not (type(unlock)=="table" and unlock.Ok==true) then abort(id,"Unlock "..describe(unlock));return end
            task.wait(0.28)
            if not active() then abort(id,"已停止");return end
            local take=netSend("SerumBox",{Action="Take",Id=id},true)
            state.serum.busy=false;state.serum.id=nil;state.serum.nextAt=os.clock()+2
            if type(take)=="table" and take.Ok==true then setStatus("血清箱完成 #"..tostring(id))
            else setStatus("血清箱：Take "..describe(take)) end
        end)
    end

    -- PowerBox raw Plug + local deterministic Step simulation.
    local function runPowerBox()
        local st=R.settings
        if not st.autoPowerBox or state.powerBox.busy then return end
        local clock=now()
        if clock<(state.powerBox.nextAt or 0) then return end
        state.powerBox.nextAt=clock+1.0
        local rules=mod("PowerBoxRules",{"Start","Step","Pace"})
        if not rules then setStatus("配电箱：等待共享模块");return end
        local _,_,root=rootBody();if not root then return end
        local best,bestDistance=nil,math.huge
        for _,model in ipairs(Collection:GetTagged("PowerBox")) do
            if typeof(model)=="Instance" and model.Parent and (model:IsA("Model") or model:IsA("BasePart"))
                and model:GetAttribute("User")==nil and model:GetAttribute("Dead")==nil then
                local point=R:position(model)
                if point then
                    local distance=(point-root.Position).Magnitude
                    if distance<bestDistance then best,bestDistance=model,distance end
                end
            end
        end
        if not best then setStatus("配电箱：附近未找到");return end
        local range=math.max(st.advRange or 12,6)+2
        if bestDistance>range then
            if not nativeFlowActive() and not state.driving and not R.actionPending then
                R:navigate(R:position(best),range-2,true);setStatus("接近配电箱")
            end
            return
        end
        local boxName=best.Name
        state.powerBox.busy=true
        task.spawn(function()
            local function active() return R.running and R.settings.autoPowerBox and not R:blocked() end
            local function done(message,unplug)
                if unplug and R.running then pcall(netSend,"PowerBox",{A="Unplug"},false) end
                state.powerBox.busy=false;state.powerBox.nextAt=os.clock()+1.5
                if message then setStatus("配电箱："..message) end
            end
            if not active() then done(nil,false);return end
            local plugged=netSend("PowerBox",{A="Plug",Box=boxName},true)
            if type(plugged)~="table" or plugged.Ok~=true then
                done("Plug "..describe(plugged),false);return
            end
            local sim=rules.Start(plugged.Kind,plugged.Seed,plugged.Charge)
            if type(sim)~="table" then done("模拟器启动失败",true);return end
            local stepTime=C.finite(rules.STEP) and rules.STEP or (1/60)
            local core=C.finite(rules.Core) and rules.Core or 0.24
            local endsAt=os.clock()+32;local nextTick=os.clock();local said=0;local finished=false
            while active() and not sim.Over and os.clock()<endsAt do
                local current=os.clock()
                if current<nextTick then task.wait(math.min(nextTick-current,0.016)) end
                local steps=0
                while os.clock()>=nextTick and steps<4 and not sim.Over and active() do
                    nextTick=nextTick+stepTime;steps=steps+1
                    local pace=rules.Pace(sim)
                    local predicted=sim.At+sim.Way*pace
                    if predicted>=1 then predicted=2-predicted elseif predicted<=0 then predicted=-predicted end
                    local press=false
                    if type(sim.Rest)=="number" and sim.Rest<=0 and C.finite(sim.Zone) and C.finite(sim.Wide) then
                        local half=(sim.Wide*core)*0.5*0.75
                        if math.abs(predicted-sim.Zone)<=half then press=true end
                    end
                    local result=rules.Step(sim,press)
                    if result then
                        local payload={A="Step",Press=press==true,N=sim.N}
                        if result=="Full" or result=="Trip" then
                            netSend("PowerBox",payload,true)
                            setStatus("配电箱完成："..tostring(result));finished=true;break
                        else
                            netSend("PowerBox",payload,false);said=os.clock()
                        end
                    elseif os.clock()-said>=0.4 then
                        netSend("PowerBox",{A="Step",Press=false,N=sim.N},false);said=os.clock()
                    end
                end
                if finished then break end
            end
            local message=nil
            if not finished and active() then message="超时" end
            done(message,not finished)
        end)
    end

    -- Raid vault: Vault -> All -> Lift each slot -> Finish. Ring/cut phases are
    -- triggered separately by PickLock prompts and leave server rejections visible.
    local function runCuffs()
        local st=R.settings
        if not st.autoCuff then return end
        local clock=now()
        if clock<(state.cuffAt or 0) then return end
        local cuffs=mod("CuffsRules",{"IsCuffable"})
        local inventory=mod("Inventory",{"GetEquippedItem"})
        if not cuffs or not inventory then return end
        local character,_,root=rootBody();if not character or not root then return end
        local okItem,equipped=pcall(inventory.GetEquippedItem)
        if not okItem or equipped~=cuffs.Item then
            if equipped~=cuffs.Item then setStatus("上铐：需要装备 Cuffs");return end
        end
        local tuning=cuffs.Tuning or {}
        local reach=(tonumber(tuning.Reach) or 6)+(tonumber(tuning.Slack) or 1.5)
        local best,bestDistance=nil,math.huge
        for _,entry in ipairs(R.actors or {}) do
            if not entry.Friendly and entry.Model.Parent and entry.Humanoid.Health>0 then
                local distance=(entry.Root.Position-root.Position).Magnitude
                if distance<=reach and distance<bestDistance then
                    local ok,cuffable=pcall(cuffs.IsCuffable,entry.Model,character)
                    if ok and cuffable then best,bestDistance=entry.Model,distance end
                end
            end
        end
        if not best then setStatus("上铐：范围内无可上铐目标");return end
        state.cuffAt=clock+0.7
        netSend("Police",{A="Cuff",R=best,T=Workspace:GetServerTimeNow()},false)
        setStatus("上铐："..best.Name)
    end

    local function runEscape()
        if not R.settings.autoEscape then
            state.escape={}
            return
        end
        local character=R:body();if not character then return end
        local clock=now();local esc=state.escape
        local sent=nil

        -- Cloak 锁喉：原生 TryChokeStruggle 限速 1/(CHOKE.StruggleRate*1.15)=0.14493s，发 Cloak {Choke="Struggle"}。
        if (character:GetAttribute("Choking")~=nil or typeof(character:GetAttribute("ChokeEscape"))=="number")
            and clock>=(esc.nextChokeAt or 0) then
            esc.nextChokeAt=clock+0.145
            netSend("Cloak",{Choke="Struggle"},false)
            sent="锁喉"
        end

        -- 祖国人 NeckGrab 颈抓：原生要求受害者带 Grabbed 属性且 GrabEscape 为 number，限速 1/(Rate*1.15)=0.14493s。
        local grabbed=character:GetAttribute("Grabbed")~=nil
        local grabEscape=character:GetAttribute("GrabEscape")
        if grabbed and typeof(grabEscape)=="number" and clock>=(esc.nextGrabAt or 0) then
            esc.nextGrabAt=clock+0.145
            netSend("NeckGrab",{Action="Struggle"},false)
            sent="颈抓"
        end

        -- 蛛网炸弹（SilkBomb）：原生被糊住（SilkCaught==true）时发 SilkBomb {S="Struggle"}，最短间隔 TapInterval*0.75=0.07875s。
        local caught=character:GetAttribute("SilkCaught")==true
        if caught then
            if clock>=(esc.nextWebAt or 0) then
                esc.nextWebAt=clock+0.08
                netSend("SilkBomb",{S="Struggle"},false)
                sent="蛛网炸弹"
            end
        else
            esc.nextWebAt=0
        end

        -- 绳索 / 电击：原生按 0.1s 发送累计连按次数（STRUGGLE.Burst=4），被蛛网糊住时不发 RopeFast。
        local roped=character:GetAttribute("RopedBy")~=nil
        local tased=character:GetAttribute("TasedBy")~=nil
        local ropeStruggle=character:GetAttribute("RopeStruggle")
        if (roped or tased) and not caught and typeof(ropeStruggle)=="number"
            and clock>=(esc.nextRopeAt or 0) then
            esc.nextRopeAt=clock+0.1
            netSend("RopeFast",{N=4},false)
            sent="绳索/电击"
        end

        -- 蛛丝拖拽：SilkTug {Round,Tap} 连按间隔不低于 0.065s；被糊/绳/电击时暂停。
        local round=character:GetAttribute("SilkTowRound")
        if typeof(round)=="number" and round~=0 and not caught and not roped and not tased then
            if esc.silkRound~=round then esc.silkRound=round;esc.silkTaps=0 end
            if clock>=(esc.nextSilkAt or 0) then
                esc.nextSilkAt=clock+0.065
                esc.silkTaps=(esc.silkTaps or 0)+1
                netSend("SilkTug",{Round=math.abs(round),Tap=esc.silkTaps},false)
                sent="蛛丝拖拽"
            end
        else
            esc.silkRound=nil;esc.silkTaps=0
        end

        if sent then setStatus("自动挣脱："..sent) end
    end

    -- Advanced aim target used by combat's AimProvider wrapper.
    local function throwAimPoint(target,root)
        local rules=mod("ThrowRules")
        local inventory=mod("Inventory",{"GetEquippedItem"})
        if not rules or not inventory or type(rules.Get)~="function" then return nil end
        local ok,item=pcall(inventory.GetEquippedItem)
        if not ok or type(item)~="string" then return nil end
        local okDef,definition=pcall(rules.Get,item)
        if not okDef or type(definition)~="table" then return nil end
        local launch=type(definition.Launch)=="table" and definition.Launch or {}
        local speed=tonumber(launch.TossSpeed) or tonumber(launch.MaxSpeed) or 40
        local origin=root.Position+Vector3.new(0,2,0)
        local flat=Vector3.new(target.Point.X-origin.X,0,target.Point.Z-origin.Z)
        local flight=math.clamp(flat.Magnitude/math.max(speed,1),0,3)
        local velocity=target.Root and target.Root.AssemblyLinearVelocity or Vector3.zero
        local point=target.Point+Vector3.new(velocity.X,0,velocity.Z)*flight+Vector3.new(0,0.5*Workspace.Gravity*flight*flight,0)
        return point
    end

    -- Rig Dial screen auto-entry for Salary / Tycoon tasks. The server's
    -- RigWork.Dial.Valid accepts the next matching number, so send code
    -- values in order and then Pull; the native screen may still animate.
    local function restoreRigDialHook()
        local hook=state.rigDialHook
        if not hook then return end
        state.rigDialHook=nil
        if rawget(hook.Class,"Open")==hook.Wrapper then
            pcall(function() rawset(hook.Class,"Open",hook.Original) end)
        end
    end
    local function solveRigDial(options)
        if type(options)~="table" or type(options.Send)~="function" then return end
        local tasks=mod("Tasks")
        local active=tasks and tasks.Active
        if not active or (active.Id~="Offshore" and active.Id~="RigBoss") then return end
        if not (R.settings.tasks or R.settings.manager) then return end
        local deal=type(options.Deal)=="table" and options.Deal or nil
        local code=deal and deal.Code
        if type(code)~="table" or #code==0 then return end
        task.spawn(function()
            local function live()
                return R.running and (R.settings.tasks or R.settings.manager) and not R:blocked()
            end
            task.wait(0.32)
            local start=math.floor(tonumber(deal.Set) or 0)
            for index=start+1,#code do
                if not live() then return end
                local value=math.floor(tonumber(code[index]) or 0)%100
                pcall(options.Send,{A="Set",N=value,T=Workspace:GetServerTimeNow()})
                task.wait(0.36)
            end
            if live() then
                task.wait(0.25)
                pcall(options.Send,{A="Pull",T=Workspace:GetServerTimeNow()})
            end
        end)
    end
    local function installRigDialHook()
        local current=state.rigDialHook
        if current then
            if rawget(current.Class,"Open")==current.Wrapper then return true end
            state.rigDialHook=nil
        end
        local rules=mod("RigDial")
        local original=rules and rawget(rules,"Open")
        if type(original)~="function" then return false end
        local wrapper=function(options)
            local result=original(options)
            pcall(solveRigDial,options)
            return result
        end
        local ok=pcall(function() rawset(rules,"Open",wrapper) end)
        if ok and rawget(rules,"Open")==wrapper then
            state.rigDialHook={Class=rules,Original=original,Wrapper=wrapper}
            return true
        end
        return false
    end
    local restoreFlightGearHook
    R:every("advanced/rig",0.2,function()
        local st=R.settings
        if not (st.tasks or st.manager) then
            restoreRigDialHook()
            restoreFlightGearHook()
            return
        end
        installRigDialHook()
    end,{"tasks","manager"})

    -- 解除飞行禁止：本地角色在 Flying 状态时让 Inventory.Aloft 返回 false，
    -- 开放飞行期间的枪械 / 投掷物（炸弹）/ 近战装备限制；其他情况维持原函数。
    function restoreFlightGearHook()
        local hook=state.flightGearHook
        if not hook then return end
        state.flightGearHook=nil
        if rawget(hook.Class,"Aloft")==hook.Wrapper then
            pcall(function() rawset(hook.Class,"Aloft",hook.Original) end)
        end
    end
    local function installFlightGearHook()
        local current=state.flightGearHook
        if current then
            if rawget(current.Class,"Aloft")==current.Wrapper then return true end
            state.flightGearHook=nil
        end
        local rules=mod("InventoryRules")
        local original=rules and rawget(rules,"Aloft")
        if type(original)~="function" then return false end
        local wrapper=function(character,item)
            if R.settings.flightUseGear and R.running then
                local localCharacter=R.Player.Character
                if localCharacter and (character==localCharacter or character==R.Player)
                    and localCharacter:GetAttribute("Flying")==true then
                    return false
                end
            end
            return original(character,item)
        end
        local ok=pcall(function() rawset(rules,"Aloft",wrapper) end)
        if ok and rawget(rules,"Aloft")==wrapper then
            state.flightGearHook={Class=rules,Original=original,Wrapper=wrapper}
            return true
        end
        return false
    end
    R:every("advanced/flightgear",0.2,function()
        local st=R.settings
        if not st.flightUseGear then
            restoreFlightGearHook()
            return
        end
        if not installFlightGearHook() then
            setStatus("解除飞行禁止：等待 Inventory 模块")
        end
    end,{"flightUseGear"})

    R:every("advanced/interact",0.08,function()
        local st=R.settings
        if not (st.autoAirdrop or st.autoBank or st.autoDoor or st.autoMugging or st.autoExit or st.lootPriority or st.autoSafes or st.autoRaid) then return end
        if R:blocked() or state.driving or R.promptHolding or R.actionPending then return end
        local best=promptCandidates()
        if not best then return end
        local reach=math.clamp(tonumber(best.Prompt.MaxActivationDistance) or st.advRange or 12,3,20)
        if best.Distance<=reach+0.4 then
            if R:advTrigger(best.Prompt,best.Label) then setStatus("交互："..best.Label) end
        elseif not nativeFlowActive() and not state.driving then
            R:navigate(best.Point,math.max(reach-0.8,2),true)
            setStatus("接近："..best.Label)
        end
    end,{"autoAirdrop","autoBank","autoDoor","autoMugging","autoExit","lootPriority","autoSafes","autoRaid"})

    R:every("advanced/minigame",0.05,function()
        local st=R.settings
        applyCooldownState()
        if R:blocked() then return end
        runCuffs()
        runEscape()
        if st.autoSerumBox then runSerumBox() end
        if st.autoPowerBox then runPowerBox() end
    end,{"autoSerumBox","autoPowerBox","autoCuff","autoEscape","testFlags","skillNoCooldown","autoRaid"})

    R:every("advanced/powers",0.06,function()
        local st=R.settings
        local character,humanoid,root=rootBody()
        local power=nil
        if character then power=powerOf(character) end
        state.power=power
        local target=R.target
        local throwable=false
        local aim=nil
        if st.autoThrow and target and root then
            local point=throwAimPoint(target,root)
            if point then
                throwable=true
                aim={Point=point,Model=target.Model,Root=target.Root,Humanoid=target.Humanoid,NPC=target.NPC}
            end
        end
        if not aim and st.teleportAim and power=="Teleport" and target then aim=target end
        if not aim and st.skillSilentAim and target and (power=="GoldenBoy" or power=="SoldierBoy" or power=="Homelander") then aim=target end
        if not aim and st.autoSilk and power=="Silk" and root then
            if target then aim=target
            else
                local camera=Workspace.CurrentCamera
                if camera then
                    local look=camera.CFrame.LookVector
                    local flat=Vector3.new(look.X,0,look.Z)
                    if flat.Magnitude<0.01 then flat=Vector3.new(0,0,-1) end
                    flat=flat.Unit
                    aim={Point=root.Position+flat*30+Vector3.new(0,16,0)}
                end
            end
        end
        state.advAim=aim
        R.advAimTarget=aim
        R.advAimEnabled=aim~=nil
        if not character or R:blocked() then
            R:advPulse("PrimaryAttack",false,0.1,0.3)
            holdKey("train",Enum.KeyCode.W,false);holdKey("train",Enum.KeyCode.LeftShift,false)
            return
        end
        local primaryActive=false
        local primaryHold=0.1
        local primaryCooldown=0.3
        if st.autoThrow and throwable and target then
            primaryActive=true;primaryHold=0.22;primaryCooldown=0.45
            setStatus("投掷物自动瞄准/投掷")
        elseif st.autoSilk and power=="Silk" and aim then
            primaryActive=true;primaryHold=0.35;primaryCooldown=0.38
            setStatus("Silk 自动蛛丝摆动")
        elseif (st.autoPowers or st.teleportAim) and target and root and (power=="GoldenBoy" or power=="SoldierBoy" or power=="Homelander" or power=="Teleport") then
            local distance=(target.Point-root.Position).Magnitude
            if distance<=(st.powerRange or 80) then
                primaryActive=true
                if power=="Teleport" then primaryHold=0.08;primaryCooldown=0.7 else primaryHold=0.25;primaryCooldown=0.35 end
                setStatus("能力自动释放："..tostring(power))
            end
        end
        R:advPulse("PrimaryAttack",primaryActive,primaryHold,primaryCooldown)
        -- Cloak/Translucent automatic invisibility and choke.
        if st.autoCloak and character and now()>=(state.cloakAt or 0) then
            local cloak=mod("CloakRules",{"Has","On"})
            if cloak then
                local okHas,has=pcall(cloak.Has,character)
                if okHas and has then
                    local enemy,enemyDistance=nearestHostile(st.powerRange or 80)
                    local okOn,onValue=pcall(cloak.On,character)
                    local on=okOn and onValue~=nil
                    if enemy and not on then
                        state.cloakAt=now()+1.3;state.cloakOn=true;netSend("Cloak",{On=true},false);setStatus("隐身：开启")
                    elseif not enemy and on then
                        state.cloakAt=now()+1.3;state.cloakOn=false;netSend("Cloak",{On=false},false);setStatus("隐身：关闭")
                    elseif enemy and enemyDistance<5.5 and on and character:GetAttribute("Choking")==nil then
                        state.cloakAt=now()+1.5;netSend("Cloak",{Choke="Grab"},false);setStatus("隐身：锁喉")
                    end
                end
            end
        end
        -- ATrain automatic sprint toward the nearest hostile.
        local trainActive=false
        if st.autoTrain and power=="ATrain" and character and humanoid and not state.driving
            and character:GetAttribute("Vehicle")==nil and humanoid.SeatPart==nil then
            local enemy=nearestHostile(st.powerRange or 80)
            if enemy then
                local camera=Workspace.CurrentCamera
                if camera then pcall(function() camera.CFrame=CFrame.lookAt(camera.CFrame.Position,enemy.Point) end) end
                trainActive=true
                setStatus("The Train 自动冲刺")
            end
        end
        holdKey("train",Enum.KeyCode.W,trainActive)
        holdKey("train",Enum.KeyCode.LeftShift,trainActive)
    end,{"autoThrow","autoSilk","autoPowers","teleportAim","skillSilentAim","autoCloak","autoTrain"})

    R:every("advanced/combat",0.06,function()
        local st=R.settings
        local character,_,root=rootBody()
        local clock=now()
        local handler=actionHandler()
        local comboActive=false
        if st.autoCombo and character and not R:blocked() and R.target and root then
            local inventory=mod("Inventory",{"GetEquippedItem"})
            local ok,item=pcall(function() return inventory and inventory.GetEquippedItem() end)
            local melee=ok and (item=="Fists" or item=="Knife" or item=="BaseballBat" or item=="Baton" or item=="Crowbar"
                or item=="IceBrassKnuckles" or item=="CandyCane" or item=="Shield" or item=="SupeSlayer")
            if melee then
                local distance=(R.target.Point-root.Position).Magnitude
                if distance<=10.5 then
                    comboActive=true
                    if clock>=(state.comboNext or 0) and not state.comboHeld and handler then
                        local index=(state.comboIndex or 0)%4;state.comboIndex=index+1
                        local action="PrimaryAttack";local hold=0.08;local gap=0.22
                        if index==2 then action="HeavyAttack";hold=0.2;gap=0.34
                        elseif index==3 and distance<=7.5 then action="Stomp";hold=0.12;gap=0.3 end
                        if pcall(handler.FireInputAction,action,true,{Source="Synthetic",SourceId="Place832Obs:combo"}) then
                            state.comboHeld={Action=action,ReleaseAt=clock+hold}
                            state.comboNext=clock+hold+gap+math.random()*0.03
                        end
                    end
                    setStatus("自动连招："..tostring(item))
                end
            end
        end
        if state.comboHeld and (clock>=state.comboHeld.ReleaseAt or not comboActive) then
            if handler then pcall(handler.FireInputAction,state.comboHeld.Action,false,{Source="Synthetic",SourceId="Place832Obs:combo"}) end
            state.comboHeld=nil
        end
        local reloadActive=false
        if st.infiniteAmmo and character and not R:blocked() and handler then
            local gun=type(R.gunDefinition)=="function" and R:gunDefinition() or nil
            if type(gun)=="table" and not st.laser and not st.tk then
                reloadActive=true
                if clock>=(state.reloadNext or 0) and not state.reloadHeld then
                    if pcall(handler.FireInputAction,"HeavyAttack",true,{Source="Synthetic",SourceId="Place832Obs:reload"}) then
                        state.reloadHeld={ReleaseAt=clock+0.09};state.reloadNext=clock+0.5
                    end
                end
                setStatus("自动换弹 / 弹药加速")
            end
        end
        if state.reloadHeld and (clock>=state.reloadHeld.ReleaseAt or not reloadActive) then
            if handler then pcall(handler.FireInputAction,"HeavyAttack",false,{Source="Synthetic",SourceId="Place832Obs:reload"}) end
            state.reloadHeld=nil
        end
    end,{"autoCombo","infiniteAmmo"})

    local function driveModule()
        local drive=mod("Drive",{"GetCar","IsDriving","GetChassis"})
        if not drive then return nil end
        local okDriving,driving=pcall(drive.IsDriving)
        if not okDriving or not driving then return nil end
        local okCar,car=pcall(drive.GetCar)
        local okChassis,chassis=pcall(drive.GetChassis)
        if not okCar or not okChassis or type(car)~="table" or not chassis or not chassis.Position then return nil end
        return drive,car,chassis
    end
    local function nearestDrivePrompt(root)
        local best,point,bestDistance=nil,nil,math.huge
        for prompt in pairs(R.prompts or {}) do
            if prompt.Parent and prompt.Name=="Drive" then
                local pos=R:position(prompt)
                if pos then
                    local distance=(pos-root.Position).Magnitude
                    if distance<bestDistance and distance<=100 then best,point,bestDistance=prompt,pos,distance end
                end
            end
        end
        return best,point,bestDistance
    end
    local function nearestVehicle(root)
        local best,point,bestDistance=nil,nil,math.huge
        for instance,data in pairs(R.objects or {}) do
            if data.Kind=="vehicle" and instance.Parent then
                local pos=R:position(instance)
                if pos then
                    local distance=(pos-root.Position).Magnitude
                    if distance<bestDistance and distance<=120 then best,point,bestDistance=instance,pos,distance end
                end
            end
        end
        if not best then
            local vehicles=Workspace:FindFirstChild("Vehicles")
            if vehicles then
                for _,instance in ipairs(vehicles:GetChildren()) do
                    local pos=R:position(instance)
                    if pos then
                        local distance=(pos-root.Position).Magnitude
                        if distance<bestDistance and distance<=120 then best,point,bestDistance=instance,pos,distance end
                    end
                end
            end
        end
        return best,point,bestDistance
    end
    local function driveDestination(root)
        local st=R.settings
        local threat=nearestHostile(90)
        if threat then
            local away=Vector3.new(root.Position.X-threat.Point.X,0,root.Position.Z-threat.Point.Z)
            if away.Magnitude<1 then
                local camera=Workspace.CurrentCamera
                local look=camera and camera.CFrame.LookVector or Vector3.new(0,0,-1)
                away=Vector3.new(-look.X,0,-look.Z)
            end
            if away.Magnitude<0.1 then away=Vector3.new(1,0,0) end
            return root.Position+away.Unit*140,"撤离"
        end
        if (st.tasks or st.manager) and type(R.taskTargets)=="function" then
            local ok,points=pcall(R.taskTargets,R)
            if ok and type(points)=="table" then
                local best,distance=nil,math.huge
                for _,point in ipairs(points) do
                    local d=(point-root.Position).Magnitude
                    if d<distance then best,distance=point,d end
                end
                if best then return best,"任务目标" end
            end
        end
        if type(R.route)=="table" and #R.route>0 then
            local index=R.routeIndex or 1
            local point=R.route[index]
            if point then return point,"巡逻点 #"..tostring(index) end
        end
        return nil
    end
    R:every("advanced/vehicle",0.1,function()
        local st=R.settings
        local character,_,root=rootBody()
        local drive,_,chassis=driveModule()
        state.driving=drive~=nil
        if not st.autoVehicle and not st.autoDrive then
            R:advPulse("VehicleExit",false,0.08,0.9)
            releaseOwned("drive")
            return
        end
        if not character or not root or R:blocked() then releaseOwned("drive");return end
        if drive then
            if not st.autoDrive then R:advPulse("VehicleExit",false,0.08,0.9);releaseOwned("drive");return end
            local destination,label=driveDestination(root)
            if not destination then releaseOwned("drive");setStatus("自动驾驶：无目标");return end
            local position=chassis.Position
            local flat=Vector3.new(destination.X-position.X,0,destination.Z-position.Z)
            local distance=flat.Magnitude
            if distance<=12 then
                releaseOwned("drive")
                R:advPulse("VehicleExit",true,0.08,0.9)
                setStatus("自动驾驶：到达并下车")
                return
            else
                R:advPulse("VehicleExit",false,0.08,0.9)
            end
            local look=chassis.CFrame.LookVector;look=Vector3.new(look.X,0,look.Z)
            if look.Magnitude<0.01 then look=Vector3.new(0,0,-1) else look=look.Unit end
            local direction=flat.Unit
            local cross=look:Cross(direction).Y
            local dot=look:Dot(direction)
            local camera=Workspace.CurrentCamera
            if camera then pcall(function() camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position,Vector3.new(destination.X,position.Y+2,destination.Z)),0.1) end) end
            holdKey("drive",Enum.KeyCode.W,dot>-0.35)
            holdKey("drive",Enum.KeyCode.S,dot<=-0.35)
            holdKey("drive",Enum.KeyCode.A,cross>0.15)
            holdKey("drive",Enum.KeyCode.D,cross<-0.15)
            setStatus("自动驾驶："..label..string.format(" %.0f格",distance))
            return
        end
        releaseOwned("drive")
        R:advPulse("VehicleExit",false,0.08,0.9)
        if now()<(state.enterAt or 0) then return end
        local prompt,promptPoint,promptDistance=nearestDrivePrompt(root)
        local _,vehiclePoint=nearestVehicle(root)
        local targetPoint=promptPoint or vehiclePoint
        if not targetPoint then setStatus("上车：附近无载具");return end
        local reach=math.clamp(tonumber(prompt and prompt.MaxActivationDistance) or 8,3,20)
        if prompt and prompt.Enabled~=false and promptDistance<=reach+0.3 then
            if R:advTrigger(prompt,"上车") then state.enterAt=now()+1.8;setStatus("自动上车") end
        elseif not nativeFlowActive() then
            R:navigate(targetPoint,4,true);setStatus("接近载具")
        end
    end,{"autoVehicle","autoDrive"})

    local function hideHud(remove)
        local hud=state.hud
        if not hud then return end
        pcall(function() hud.Bg.Visible=false end)
        for _,line in ipairs(hud.Lines) do pcall(function() line.Visible=false end) end
        if remove then
            pcall(function() hud.Gui:Destroy() end)
            state.hud=nil
        end
    end
    local function ensureHud()
        if state.hud then return state.hud end
        local hidden=R.hiddenContainer and R.hiddenContainer(R)
        if not hidden then return nil end
        local ok,gui,bg,lines=pcall(function()
            local screen=Instance.new("ScreenGui")
            screen.Name="Obs832Threat"
            screen.ResetOnSpawn=false
            screen.IgnoreGuiInset=true
            screen.DisplayOrder=952
            screen.Archivable=false
            local bg=Instance.new("Frame")
            bg.Name="Bg";bg.BackgroundColor3=Color3.fromRGB(10,12,18);bg.BackgroundTransparency=0.28
            bg.BorderSizePixel=0;bg.Visible=false;bg.Parent=screen
            local lines={}
            for i=1,6 do
                local line=Instance.new("TextLabel")
                line.Name="Line"..i;line.BackgroundTransparency=1;line.BorderSizePixel=0
                line.TextSize=14;line.Font=Enum.Font.GothamBold;line.TextColor3=Color3.fromRGB(235,238,245)
                line.TextStrokeTransparency=0;line.TextStrokeColor3=Color3.fromRGB(0,0,0)
                line.TextXAlignment=Enum.TextXAlignment.Left;line.AnchorPoint=Vector2.new(0,0)
                line.Size=UDim2.fromOffset(360,18);line.Visible=false;line.Parent=screen
                lines[i]=line
            end
            screen.Parent=hidden
            return screen,bg,lines
        end)
        if not ok or not gui or not bg or not lines then
            if ok and gui then pcall(function() gui:Destroy() end) end
            return nil
        end
        local hud={Gui=gui,Bg=bg,Lines=lines}
        state.hud=hud
        return hud
    end
    R:every("advanced/hud",0.15,function()
        local st=R.settings
        if not st.threatPanel then hideHud(false);return end
        local camera=Workspace.CurrentCamera
        local _,_,root=rootBody()
        if not camera or not root or R:blocked() then hideHud(false);return end
        local range=st.threatRange or 120
        local entries={}
        for _,entry in ipairs(R.actors or {}) do
            if not entry.Friendly and entry.Model.Parent and entry.Humanoid.Health>0 then
                local distance=(entry.Root.Position-root.Position).Magnitude
                if distance<=range then entries[#entries+1]={Entry=entry,Distance=distance} end
            end
        end
        table.sort(entries,function(a,b) return a.Distance<b.Distance end)
        local count=math.min(#entries,6)
        if count==0 then hideHud(false);return end
        local viewport=camera.ViewportSize
        if viewport.X<=0 then hideHud(false);return end
        local hud=ensureHud()
        if not hud then return end
        local x=math.max(8,viewport.X-372);local y=86
        hud.Bg.Position=UDim2.fromOffset(x-6,y-4);hud.Bg.Size=UDim2.fromOffset(366,count*20+10);hud.Bg.Visible=true
        for index,line in ipairs(hud.Lines) do
            if index<=count then
                local entry=entries[index].Entry
                local model=entry.Model
                local player=entry.Player or Players:GetPlayerFromCharacter(model)
                local name=player and (player.DisplayName or player.Name) or model.Name
                local humanoid=entry.Humanoid
                local ratio=humanoid.MaxHealth>0 and math.floor(humanoid.Health/humanoid.MaxHealth*100+0.5) or 0
                local parts={tostring(name),string.format("%dm",math.floor(entries[index].Distance+0.5)),"HP "..ratio.."%"}
                local level=player and player:GetAttribute("Level") or model:GetAttribute("Level")
                if level~=nil then parts[#parts+1]="Lv"..tostring(level) end
                if player and player:GetAttribute("PoliceWanted")==true then parts[#parts+1]="通缉" end
                local power=model:GetAttribute("Power") or model:GetAttribute("Supe")
                if type(power)=="string" then parts[#parts+1]=power end
                local crew=player and player:GetAttribute("Crew") or model:GetAttribute("Crew")
                if type(crew)=="string" and crew~="" then parts[#parts+1]="队:"..crew end
                if model:GetAttribute("Cloak")~=nil then parts[#parts+1]="隐身" end
                if model:GetAttribute("Downed")==true then parts[#parts+1]="倒地" end
                if model:GetAttribute("Stunned")==true then parts[#parts+1]="眩晕" end
                if model:GetAttribute("Cuffed")~=nil then parts[#parts+1]="被铐" end
                line.Text=table.concat(parts," | ")
                line.Position=UDim2.fromOffset(x,y+(index-1)*20)
                line.TextColor3=entries[index].Distance<=25 and Color3.fromRGB(255,120,110) or Color3.fromRGB(232,236,244)
                line.Visible=true
            else line.Visible=false end
        end
        setStatus("威胁面板："..count.." 个目标")
    end,{"threatPanel"})

    function R:advReset()
        R:advReleaseInputs()
        releaseOwned(nil)
        state.comboHeld=nil;state.reloadHeld=nil;state.driving=false;state.enterAt=0
        state.escape={}
        if state.hud then hideHud(false) end
    end
    function R:stopAdvanced()
        R:advReleaseInputs()
        releaseOwned(nil)
        state.comboHeld=nil;state.reloadHeld=nil;state.driving=false;state.enterAt=0
        state.escape={}
        state.advAim=nil;R.advAimTarget=nil;R.advAimEnabled=false
        state.serum.busy=false;state.serum.id=nil;state.powerBox.busy=false;state.raid.busy=false
        restoreRigDialHook()
        restoreCooldownState()
        if state.cloakOn then
            R.advReleaseInputs()
            local character=R:body()
            if character then netSend("Cloak",{On=false},false) end
            state.cloakOn=false
        end
        hideHud(true)
    end
    local priorSetting=R.onSetting
    R.onSetting=function(self,name,value)
        if priorSetting then priorSetting(self,name,value) end
        if name=="testFlags" or name=="skillNoCooldown" then pcall(applyCooldownState) end
        if (name=="tasks" or name=="manager") and not (self.settings.tasks or self.settings.manager) then
            restoreRigDialHook()
        end
        if name=="flightUseGear" and not value then restoreFlightGearHook() end
        if name=="autoCloak" and not value and state.cloakOn then
            local character=R:body()
            if character then netSend("Cloak",{On=false},false) end
            state.cloakOn=false
        end
        if name=="autoTrain" and not value then
            holdKey("train",Enum.KeyCode.W,false);holdKey("train",Enum.KeyCode.LeftShift,false)
        end
        if name=="autoVehicle" or name=="autoDrive" then
            if not value and not self.settings.autoVehicle and not self.settings.autoDrive then
                releaseOwned("drive")
                local drive=driveModule()
                if drive and rawFire("VehicleExit",true,"vehicle") then
                    task.delay(0.09,function() rawFire("VehicleExit",false,"vehicle") end)
                end
            end
        end
        if name=="threatPanel" and not value then hideHud(false) end
    end
    local priorRelease=R.releaseInputs
    function R:releaseInputs()
        if priorRelease then priorRelease(self) end
        if self.advReleaseInputs then self:advReleaseInputs() end
        if self.advReleaseKeys then self:advReleaseKeys() end
    end
end

end)()

local InstallMinigames = (function()
return function(R, api)
    api = api or {}
    local driver = api.task or task
    local clock = api.clock or os.clock
    local getUpvalues = api.getUpvalues or (type(debug) == "table" and debug.getupvalues)
    local C, S = R.Core, R.Services
    local Workspace = S.Workspace

    local PROMPT_KINDS = {
        PickLock = 4,
        RaidCut = 1,
        RaidLock = 2,
        RaidVault = 3,
        RaidCash = 5,
    }
    local BURN_KEY = "Obs832"

    local state = {
        cut = {session = nil, points = nil, index = 1, indexAt = 0, passes = 0},
        lootToken = 0,
        raidBusy = false,
        cooldowns = {},
        siteCooldowns = {},
        promptCache = {},
        promptCacheAt = 0,
        lastCutText = "",
    }
    R.minigamesPlus = state

    local Pure = {}
    function Pure.cutWaypoints(Cut, field, pass)
        local T = (type(Cut) == "table" and type(Cut.TUNING) == "table") and Cut.TUNING or {}
        local cell = tonumber(T.Cell) or 0.025
        local kerf = tonumber(T.Kerf) or 0.032
        local step = tonumber(T.Step) or 0.04
        local x1, y1, x2, y2 = Cut.Core(field)
        local bx1, by1, bx2, by2 = Cut.Bounds(field)
        local inset = math.max(0, tonumber(pass) or 0)
        local pad = kerf * 1.5 + cell * (1.5 + math.min(inset, 6) * 0.35)
        local rimMargin = cell * 0.5
        local left = math.max(x1 - pad, bx1 + rimMargin)
        local bottom = math.max(y1 - pad, by1 + rimMargin)
        local right = math.min(x2 + pad, bx2 - rimMargin)
        local top = math.min(y2 + pad, by2 - rimMargin)
        local corners = {
            {x = left, y = bottom},
            {x = right, y = bottom},
            {x = right, y = top},
            {x = left, y = top},
        }
        local points = {}
        for edge = 1, 4 do
            local a = corners[edge]
            local b = corners[edge % 4 + 1]
            local dx, dy = b.x - a.x, b.y - a.y
            local length = math.sqrt(dx * dx + dy * dy)
            local steps = math.max(1, math.ceil(length / step))
            for i = 0, steps - 1 do
                local t = i / steps
                points[#points + 1] = {x = a.x + dx * t, y = a.y + dy * t}
            end
        end
        return points
    end

    function Pure.findCutSession(fn, getUpvalues)
        if type(fn) ~= "function" or type(getUpvalues) ~= "function" then return nil end
        local ok, values = pcall(getUpvalues, fn)
        if not ok or type(values) ~= "table" then return nil end
        for _, value in pairs(values) do
            if type(value) == "table" and type(value.Field) == "table" and type(value.Spec) == "table"
                and type(value.Held) == "table" and type(value.Row) == "table" then
                return value
            end
        end
        return nil
    end

    local function releaseBurn(cutClient, cutState)
        cutState.burning = false
        if type(cutClient) == "table" and type(cutClient.Burn) == "function" then
            pcall(cutClient.Burn, BURN_KEY, false)
        end
    end

    function Pure.stepCutSession(session, Cut, cutClient, cutState, now)
        if type(session) ~= "table" or type(session.Field) ~= "table" or type(session.Row) ~= "table" then
            releaseBurn(cutClient, cutState)
            return false, "未找到烧焊会话"
        end
        if session.Closing or session.Done then
            releaseBurn(cutClient, cutState)
            return false, "烧焊会话收尾中"
        end
        local field = session.Field
        if field.Loosed or (type(Cut.Through) == "function" and Cut.Through(field)) then
            releaseBurn(cutClient, cutState)
            return false, "闭合切口完成，等待面板脱落"
        end
        local T = type(Cut.TUNING) == "table" and Cut.TUNING or {}
        local most = (tonumber(T.Most) or 30) - (tonumber(T.MaxStep) or 0.3)
        if (tonumber(field.Length) or 0) >= most then
            releaseBurn(cutClient, cutState)
            return false, "切割长度已达上限，等待服务器确认"
        end
        if cutState.session ~= session or not cutState.points or #cutState.points == 0 then
            cutState.session = session
            cutState.points = Pure.cutWaypoints(Cut, field, 0)
            local fx, fy = tonumber(session.FX) or tonumber(session.X) or 0, tonumber(session.FY) or tonumber(session.Y) or 0
            local best, bestD = 1, math.huge
            for i, point in ipairs(cutState.points) do
                local dx, dy = point.x - fx, point.y - fy
                local d = dx * dx + dy * dy
                if d < bestD then bestD, best = d, i end
            end
            cutState.index = best % #cutState.points + 1
            cutState.indexAt = now
            cutState.passes = 0
        end
        local target = cutState.points[cutState.index]
        local fx, fy = tonumber(session.FX) or tonumber(session.X) or 0, tonumber(session.FY) or tonumber(session.Y) or 0
        local dx, dy = target.x - fx, target.y - fy
        local dist = math.sqrt(dx * dx + dy * dy)
        if dist <= 0.08 or now - cutState.indexAt >= 1.2 then
            cutState.index = cutState.index + 1
            if cutState.index > #cutState.points then
                cutState.index = 1
                cutState.passes = (cutState.passes or 0) + 1
                if cutState.passes > 12 then
                    releaseBurn(cutClient, cutState)
                    return false, "多圈切割后仍未闭合，等待手动检查"
                end
                cutState.points = Pure.cutWaypoints(Cut, field, cutState.passes)
            end
            cutState.indexAt = now
            target = cutState.points[cutState.index]
        end
        local x, y = Cut.Clamp(field, target.x, target.y)
        session.Screen = nil
        session.X = x
        session.Y = y
        local ok = pcall(cutClient.Burn, BURN_KEY, true)
        cutState.burning = ok
        return ok, string.format("自动烧焊中 · 第%d圈 · 已切%.1f", (cutState.passes or 0) + 1, tonumber(field.Length) or 0)
    end
    R.cutAutomationPure = Pure

    local function mod(key, methods)
        local ok, value = pcall(R.module, R, key)
        if not ok or type(value) ~= "table" then return nil end
        if methods then
            for _, name in ipairs(methods) do
                if type(value[name]) ~= "function" then return nil end
            end
        end
        return value
    end

    local function netSend(channel, payload, blocking)
        local network = mod("Network", {"Send"})
        if not network then return nil end
        local ok, result
        if blocking then ok, result = pcall(network.Send, network, channel, payload, true)
        else ok, result = pcall(network.Send, network, channel, payload) end
        if not ok then return nil end
        return result
    end

    local function isMineOrFree(value)
        return value == nil or value == 0 or value == R.Player.UserId
    end

    function R:stopMinigames()
        state.lootToken = (state.lootToken or 0) + 1
        state.raidBusy = false
        local cutClient = mod("RaidCut")
        releaseBurn(cutClient, state.cut)
        state.cut.session = nil
        state.cut.points = nil
        state.cut.index = 1
        state.cut.passes = 0
        if R.promptHolding and R.promptHolding.Kind == "raid" and type(R.endPrompt) == "function" then
            pcall(R.endPrompt, R)
        end
    end

    function R:updateCutAutomation()
        local enabled = R.running and (R.settings.autoCut or R.settings.autoRaid)
        local cutClient = mod("RaidCut")
        if not enabled or (type(R.blocked) == "function" and R:blocked()) then
            if state.cut.burning then releaseBurn(cutClient, state.cut) end
            state.cut.session = nil
            state.cut.points = nil
            return
        end
        if type(cutClient) ~= "table" or cutClient.IsOpen ~= true then
            if state.cut.burning then releaseBurn(cutClient, state.cut) end
            state.cut.session = nil
            state.cut.points = nil
            return
        end
        local Cut = mod("CutRules", {"Core", "Bounds", "Clamp", "Through"})
        if not Cut or type(cutClient.Burn) ~= "function" then return end
        local session = Pure.findCutSession(cutClient.Nudge or cutClient.Burn, getUpvalues)
        if not session then
            if state.cut.burning then releaseBurn(cutClient, state.cut) end
            state.cut.session = nil
            state.cut.points = nil
            return
        end
        -- Native Step watchdog closes Cut when Blowtorch is no longer equipped.
        local inventory = mod("Inventory")
        local tools = mod("RaidTools")
        if inventory and type(inventory.GetEquippedItem) == "function" then
            local torchName = (tools and type(tools.BLOWTORCH) == "string" and tools.BLOWTORCH) or "Blowtorch"
            local ok, equipped = pcall(inventory.GetEquippedItem)
            if ok and equipped ~= torchName and tools and type(tools.Take) == "function" then
                pcall(tools.Take, torchName)
            end
        end
        local _, text = Pure.stepCutSession(session, Cut, cutClient, state.cut, clock())
        if text ~= state.lastCutText then
            state.lastCutText = text
            R.status.Cut = text
            R.automationStatus = text
        end
    end

    local function promptSiteId(prompt)
        local current = prompt and prompt.Parent
        for _ = 1, 5 do
            if not current then break end
            local parent = current.Parent
            if parent and parent.Name == "RaidPrompts" then return current.Name, current end
            current = parent
        end
        if type(prompt) == "userdata" and type(prompt.GetAttribute) == "function" then
            local ok, value = pcall(prompt.GetAttribute, prompt, "Site")
            if ok and type(value) == "string" and value ~= "" then return value, nil end
        end
        return nil, nil
    end

    local function pointOfPrompt(prompt)
        if type(R.position) == "function" then
            local ok, point = pcall(R.position, R, prompt)
            if ok and point then return point end
        end
        local parent = prompt.Parent
        if parent and parent.Position then return parent.Position end
        return nil
    end

    local function refreshPrompts()
        local out, seen = {}, {}
        local function add(prompt)
            if type(prompt) ~= "table" and typeof(prompt) ~= "Instance" and typeof(prompt) ~= "userdata" then return end
            if seen[prompt] or prompt.Parent == nil or prompt.Enabled ~= true then return end
            local kind = prompt.Name
            if not PROMPT_KINDS[kind] then return end
            seen[prompt] = true
            out[#out + 1] = prompt
        end
        for prompt in pairs(R.prompts or {}) do add(prompt) end
        local now = clock()
        if now - state.promptCacheAt >= 1.5 then
            state.promptCacheAt = now
            local ok, list = pcall(function() return Workspace:GetDescendants() end)
            if ok and type(list) == "table" then
                for _, item in ipairs(list) do
                    local isPrompt = false
                    if type(item.IsA) == "function" then
                        local okIsA, result = pcall(item.IsA, item, "ProximityPrompt")
                        isPrompt = okIsA and result == true
                    else
                        isPrompt = item.Name ~= nil and PROMPT_KINDS[item.Name] ~= nil
                    end
                    if isPrompt and item.Enabled == true and item.Parent ~= nil and PROMPT_KINDS[item.Name] then
                        state.promptCache[item] = true
                    else
                        state.promptCache[item] = nil
                    end
                end
            end
        end
        for prompt in pairs(state.promptCache) do
            local ok, valid = pcall(function()
                return prompt.Parent ~= nil and prompt.Enabled == true and PROMPT_KINDS[prompt.Name] ~= nil
            end)
            if ok and valid then add(prompt) else state.promptCache[prompt] = nil end
        end
        return out
    end

    function R:runRaidLoot(siteId, boxes)
        local lootToken = state.lootToken
        state.raidBusy = true
        local ok, err = pcall(function()
            local all = boxes
            if not all then all = netSend("Raids", {A = "All", Site = siteId}, true) end
            if type(all) ~= "table" or all.Ok ~= true or type(all.Boxes) ~= "table" then
                state.siteCooldowns[siteId] = clock() + 5
                R.automationStatus = "Raid 取物被拒：" .. tostring(type(all) == "table" and all.Reason or "无答复")
                return
            end
            local moved = 0
            for _, box in ipairs(all.Boxes) do
                local slots = type(box) == "table" and box.Slots or nil
                local boxId = type(box) == "table" and box.Box or nil
                if boxId == nil then boxId = 1 end
                if type(slots) == "table" then
                    for slotIndex, item in ipairs(slots) do
                        if type(item) ~= "string" or item == "" then continue end
                        local active = R.running and R.settings.autoRaid and not R:blocked()
                            and state.lootToken == lootToken
                        if not active or moved >= 12 then return end
                        local lifted = netSend("Raids", {A = "Lift", Site = siteId, Box = boxId, Slot = slotIndex}, true)
                        if type(lifted) == "table" and lifted.Ok == true then
                            local length = tonumber(lifted.Length) or 0
                            local since = tonumber(lifted.Since)
                            local waitFor = length
                            if since and type(Workspace.GetServerTimeNow) == "function" then
                                local okNow, serverNow = pcall(Workspace.GetServerTimeNow, Workspace)
                                if okNow and type(serverNow) == "number" then waitFor = since + length - serverNow end
                            end
                            waitFor = math.clamp(waitFor, 0, 10)
                            driver.wait(waitFor + 0.05)
                            local finished = netSend("Raids", {A = "Finish"}, true)
                            if type(finished) == "table" and finished.Ok == true then
                                moved = moved + 1
                                driver.wait(0.25)
                            else
                                state.siteCooldowns[siteId] = clock() + 4
                                R.automationStatus = "Raid Finish 被拒，稍后重试"
                                return
                            end
                        else
                            local reason = type(lifted) == "table" and tostring(lifted.Reason or "") or ""
                            if reason:find("Bag") or reason:find("full") or reason:find("背包") then
                                state.siteCooldowns[siteId] = clock() + 8
                                R.automationStatus = "Raid 背包已满，停止本轮取物"
                                return
                            end
                            state.siteCooldowns[siteId] = clock() + 3
                            break
                        end
                    end
                end
            end
            if moved > 0 then R.automationStatus = string.format("Raid 本轮完成搬运 %d 件", moved) end
        end)
        state.raidBusy = false
        if not ok then R:issue("minigames/raidLoot", err) end
    end

    function R:updateRaidAutomation()
        if not (R.running and R.settings.autoRaid) or (type(R.blocked) == "function" and R:blocked()) then return end
        local cutClient = mod("RaidCut")
        if type(cutClient) == "table" and cutClient.IsOpen == true then return end
        local ring = mod("LockRing")
        if (type(ring) == "table" and ring.IsOpen == true) or self.lockSession ~= nil then
            self.automationStatus = "Raid 撬环进行中（由自动开锁按压处理）"
            return
        end
        if state.raidBusy or R.promptHolding then return end
        local character, _, root = R:body()
        if not character or not root then return end

        local now = clock()
        local properties = mod("Properties")
        local bestPrompt, bestPoint, bestSite, bestScore = nil, nil, nil, math.huge
        for _, prompt in ipairs(refreshPrompts()) do
            local point = pointOfPrompt(prompt)
            if point then
                local distance = (point - root.Position).Magnitude
                local promptCooldown = (self.promptCooldown and self.promptCooldown[prompt]) or 0
                local cooldown = math.max(promptCooldown, state.cooldowns[prompt] or 0)
                if now >= cooldown then
                    local siteId = promptSiteId(prompt)
                    local rec = nil
                    if siteId and properties and type(properties.Record) == "function" then
                        local ok, result = pcall(properties.Record, properties, siteId)
                        if ok then rec = result end
                    end
                    local skip = false
                    if rec and type(rec.GetAttribute) == "function" then
                        local ok, vaultOpen = pcall(rec.GetAttribute, rec, "VaultOpen")
                        local okF, forfeit = pcall(rec.GetAttribute, rec, "Forfeit")
                        local okP, panel = pcall(rec.GetAttribute, rec, "Panel")
                        vaultOpen = ok and vaultOpen == true or okF and forfeit == true
                        if prompt.Name == "RaidCut" and (vaultOpen or okP and panel == "Off") then skip = true end
                        if prompt.Name == "RaidLock" and (vaultOpen or okP and panel ~= "Off") then skip = true end
                        if prompt.Name == "RaidVault" and not vaultOpen then skip = true end
                        if prompt.Name == "RaidCut" then local _, cv = pcall(rec.GetAttribute, rec, "Cutter"); if not isMineOrFree(cv) then skip = true end end
                        if prompt.Name == "RaidLock" then local _, pv = pcall(rec.GetAttribute, rec, "Picker"); if not isMineOrFree(pv) then skip = true end end
                        if siteId and (state.siteCooldowns[siteId] or 0) > now and (prompt.Name == "RaidVault" or prompt.Name == "RaidCash") then skip = true end
                    end
                    if not skip then
                        local priority = PROMPT_KINDS[prompt.Name] or 6
                        if prompt.Name == "RaidVault" and rec then
                            local okCash, cash = pcall(rec.GetAttribute, rec, "RaidCash")
                            if okCash and type(cash) == "number" and cash > 0 then priority = 6 end
                        end
                        local score = priority * 100 + math.min(distance, 80)
                        if score < bestScore then
                            bestPrompt, bestPoint, bestSite, bestScore = prompt, point, siteId, score
                        end
                    end
                end
            end
        end

        if not bestPrompt then
            -- Vault open but its prompt disabled/unregistered: try direct loot for nearby active Raid records.
            if properties and type(properties.Records) == "function" and (state.siteCooldowns.__all or 0) <= now then
                local ok, records = pcall(properties.Records, properties)
                if ok and type(records) == "table" then
                    for siteId, rec in pairs(records) do
                        if type(siteId) == "string" and type(rec) == "table" and type(rec.GetAttribute) == "function"
                            and rec:GetAttribute("VaultOpen") == true and (state.siteCooldowns[siteId] or 0) <= now then
                            local marker = properties.Marker and properties.Marker(siteId, "Vault")
                            if marker and root.Position then
                                local pos = type(marker) == "userdata" and marker.Position or marker
                                if type(pos) == "table" or typeof(pos) == "Vector3" or typeof(pos) == "userdata" then
                                    local okD, dist = pcall(function() return (pos - root.Position).Magnitude end)
                                    if okD and dist <= 22 then
                                        state.siteCooldowns[siteId] = now + 6
                                        local thread = driver.spawn(function() R:runRaidLoot(siteId) end)
                                        if type(thread) == "thread" and R.nativeTasks then R.nativeTasks[thread] = true end
                                        return
                                    end
                                end
                            end
                        end
                    end
                end
            end
            return
        end

        local reach = tonumber(bestPrompt.MaxActivationDistance) or 10
        reach = math.clamp(reach - 1.5, 3, 14)
        local distance = (bestPoint - root.Position).Magnitude
        if distance > reach then
            self.automationStatus = "Raid 接近目标：" .. tostring(bestPrompt.Name)
            if type(R.navigate) == "function" then R:navigate(bestPoint, math.max(reach - 2, 2), true) end
            return
        end
        if type(R.stopNavigation) == "function" then R:stopNavigation() end

        if bestPrompt.Name == "RaidVault" and bestSite then
            state.siteCooldowns[bestSite] = now + 6
            local thread = driver.spawn(function() R:runRaidLoot(bestSite) end)
            if type(thread) == "thread" and R.nativeTasks then R.nativeTasks[thread] = true end
            return
        end

        if type(R.interact) == "function" then
            R:interact({Prompt = bestPrompt, Kind = "raid"})
            state.cooldowns[bestPrompt] = now + (bestPrompt.Name == "RaidCut" and 4 or 3)
        end
    end

    local priorOnSetting = R.onSetting
    R.onSetting = function(self, name, value)
        if priorOnSetting then priorOnSetting(self, name, value) end
        if (name == "autoCut" or name == "autoRaid") and not self.settings.autoCut and not self.settings.autoRaid then
            self:stopMinigames()
        end
    end
    R:every("minigames/cut", 0.1, function() R:updateCutAutomation() end, {"autoCut", "autoRaid"})
    R:every("minigames/raid", 0.4, function() R:updateRaidAutomation() end, {"autoRaid"})
end

end)()

local BuildUI = (function()
return function(R, MakeLibrary, InstallStatus)
    local library=MakeLibrary(function(gui) R:mount(gui) end,R.queue,function() return R.focused and R.running end,function(value) R.library=value end)
    R.library=library
    library.ToggleKeybind=Enum.KeyCode.RightShift
    local window=library:CreateWindow({Title="83200528182906 · Aster",Footer="v"..R.version.." · RightShift 菜单 / F8 停止 / End 卸载",Center=true,AutoShow=true,Resizable=true})
    local tabs={}
    for _,name in ipairs({"视觉","瞄准","枪械","移动与能力","载具","攻击","自动化","设置"}) do tabs[name]=window:AddTab(name) end
    local syncing=false
    local profileInputError
    local function applyKeybindPanel()
        local frame=library.KeybindFrame
        if not frame then return end
        local visible=R.settings.showKeybinds==true
        frame.Visible=visible
        if visible and type(library.UpdateKeybindFrame)=="function" then
            pcall(library.UpdateKeybindFrame,library)
        end
    end
    local function bind(object,key)
        R.controls[key]=object
        object:OnChanged(function(value)
            if syncing then return end
            if key=="profileChoice" and value==nil then return end
            local ok,message=pcall(function()
                if key=="profileChoice" then R:selectProfile(value) else R:Set(key,value) end
            end)
            if not ok then
                if key=="profileName" then profileInputError=tostring(message) end
                syncing=true;pcall(object.SetValue,object,R.settings[key]);syncing=false
                library:Notify(tostring(message),5)
            elseif key=="profileName" or key=="profileChoice" then
                profileInputError=nil
            end
            if key=="showKeybinds" then applyKeybindPanel() end
        end)
        return object
    end
    local function toggle(box,key,label)
        local object=bind(box:AddToggle("P832_"..key,{Text=label,Default=R.settings[key]}),key)
        if (key=="silent" or key=="aim" or key=="trigger" or key=="ragebot") and type(object.AddKeyPicker)=="function" then
            object:AddKeyPicker("P832_"..key.."Key",{
                Default=(key=="trigger") and "Q" or "None",
                Mode="Toggle",
                Modes={"Toggle"},
                SyncToggleState=true,
                Text=label,
                NoUI=false,
            })
        end
        return object
    end
    local function slider(box,key,label,low,high,rounding)
        R.limits=R.limits or {};R.limits[key]={low,high}
        return bind(box:AddSlider("P832_"..key,{Text=label,Default=R.settings[key],Min=low,Max=high,Rounding=rounding or 0,Compact=false}),key)
    end
    local function dropdown(box,key,label,values)
        R.values=R.values or {};R.values[key]=values
        return bind(box:AddDropdown("P832_"..key,{Text=label,Values=values,Default=table.find(values,R.settings[key]) or 1}),key)
    end
    local function text(box,key,label)
        return bind(box:AddInput("P832_"..key,{Text=label,Default=R.settings[key],Finished=true,CommitOnBlur=key=="profileName"}),key)
    end
    local function button(box,label,callback)
        box:AddButton({Text=label,Func=function()
            local ok,message=pcall(callback)
            if not ok then R:issue(label,message);library:Notify(tostring(message),5) end
        end})
    end
    local left=tabs["视觉"]:AddLeftGroupbox("1 · 全目标透视")
    toggle(left,"esp","启用透视")
    toggle(left,"espPlayers","玩家：方框 / 名字 / 距离 / 左侧血条")
    toggle(left,"espNPCs","NPC：同样的方框布局")
    toggle(left,"espLoot","物资：名称与描边")
    toggle(left,"espVehicles","载具：名称与描边")
    toggle(left,"espTasks","任务 / 抢劫：名称与描边")
    toggle(left,"espAirdrops","空投 / 血清空投：名称与描边")
    toggle(left,"espPowerBoxes","配电箱 / 变电站：名称与描边")
    slider(left,"espRange","透视距离",100,3000)
    left:AddLabel("名字在框上方，距离在下方。满血绿，50% 至未满血黄，低于 50% 红。",true)
    left:AddLabel("其他目标仅显示名称，描边内部透明；纯坐标任务目标仅显示名称。",true)
    local right=tabs["视觉"]:AddRightGroupbox("6 · 穿墙与弹道")
    toggle(right,"wallPreview","原生穿透预测与弹道线")
    slider(right,"minDamage","穿透最低基础估伤",0,150)
    right:AddLabel("估伤按武器基础伤害与穿透保留系数计算，未计护甲 / 部位。",true)
    right=tabs["视觉"]:AddRightGroupbox("威胁面板")
    toggle(right,"threatPanel","显示附近敌人威胁列表")
    slider(right,"threatRange","威胁列表距离",20,300,0)
    right:AddLabel("显示名字 / 距离 / HP / 等级 / 通缉 / 能力 / 队伍 / 状态，最多 6 人。",true)
    left=tabs["瞄准"]:AddLeftGroupbox("2 · 静默 / 自瞄")
    toggle(left,"aim","自瞄")
    toggle(left,"silent","静默瞄准")
    dropdown(left,"silentMode","静默原理",{"改准星","改子弹"})
    toggle(left,"aimHeld","自瞄按住右键生效")
    dropdown(left,"aimPart","目标部位",{"头部","躯干"})
    slider(left,"fov","FOV 像素半径",30,600)
    slider(left,"range","目标距离",50,1500)
    slider(left,"smooth","自瞄跟随速度",1,35)
    toggle(left,"prediction","移动与弹道下坠预判")
    toggle(left,"bulletTeleport","子弹传送（近点伸枪 / 改包）")
    dropdown(left,"bulletTeleportMode","子弹传送方式",{"枪口贴近","改包传送"})
    slider(left,"bulletTeleportCloseDist","枪口贴近目标距离",1,5,1)
    slider(left,"bulletTeleportReach","枪口贴近离身最大距离",5,200,0)
    toggle(left,"bulletRay","子弹射线（3D 炫彩渐变）")
    toggle(left,"autoWall","Auto-Wall（自动穿墙锁定 / 开火）")
    right=tabs["瞄准"]:AddRightGroupbox("3 · 自动战斗")
    toggle(right,"autoCombat","自动索敌 / 跟随 / 开火")
    toggle(right,"trigger","准星触发扳机")
    toggle(right,"autoScope","开火前自动开镜")
    toggle(right,"teamCheck","阵营 / 队伍 / Crew 过滤")
    toggle(right,"wallCheck","遮挡检查")
    toggle(right,"showFov","显示 FOV")
    toggle(right,"smartTarget","智能目标优先级（残血 / 倒地 / 被铐 / 通缉 / 能力者）")
    toggle(right,"autoThrow","投掷物自动瞄准与投掷")
    toggle(right,"autoCombo","自动近战连招 / 重击 / 踩踏")
    toggle(right,"infiniteAmmo","自动换弹 / 弹药加速（本地尝试）")
    right:AddLabel("显示对象范围由视觉页的玩家 / NPC 选项控制；自动刷 NPC 只选择 NPC。",true)
    right:AddLabel("投掷按前进速度与重力估算落点；无限弹药为服务端判定留余地。",true)
    left=tabs["瞄准"]:AddLeftGroupbox("7 · Ragebot（静默锁点）")
    toggle(left,"ragebot","启用 Ragebot")
    toggle(left,"ragebotPlayers","锁定玩家")
    toggle(left,"ragebotNPCs","锁定 NPC")
    slider(left,"ragebotRange","Ragebot 锁定距离",50,2000)
    toggle(left,"ragebotWall","允许对墙后可见弹道目标开火（有遮挡检查）")
    toggle(left,"ragebotVisibleFirst","优先攻击无遮挡目标")
    toggle(left,"ragebotLaunchers","允许发射器自动开火")
    toggle(left,"ragebotStream","允许喷火器持续开火")
    right=tabs["瞄准"]:AddRightGroupbox("8 · 伸枪 / 只露枪")
    toggle(right,"muzzleExtend","枪管延伸（沿准星前推枪口）")
    slider(right,"muzzleExtendDist","枪管前伸距离",0,8,1)
    toggle(right,"muzzlePeek","自动探枪（只露枪不露头）")
    slider(right,"muzzlePeekDist","探枪最大伸出距离",0.5,6,1)
    left=tabs["枪械"]:AddLeftGroupbox("4 · 枪械强化")
    toggle(left,"weaponMods","启用枪械参数")
    toggle(left,"fullAuto","全枪自动")
    slider(left,"rateScale","射速倍率",1,3,2)
    slider(left,"reloadScale","换弹加速倍率",1,5,2)
    slider(left,"recoilScale","后坐保留比例",0,1,2)
    slider(left,"spreadScale","散布保留比例",0,1,2)
    toggle(left,"zeroGunSway","零后坐 / 零散布 / 零镜头抖动")
    slider(left,"weaponDamageScale","伤害倍率",1,5,2)
    slider(left,"weaponHeadScale","爆头倍率",1,3,2)
    slider(left,"weaponPierce","穿透墙层加成",0,4,0)
    slider(left,"weaponProjectileScale","弹速倍率",1,3,2)
    slider(left,"weaponPelletScale","弹丸数量倍率",1,4,2)
    slider(left,"weaponRangeScale","射程倍率",1,3,2)
    left:AddLabel("只替换当前客户端持枪定义副本；关闭、换枪和卸载还原。",true)
    left:AddLabel("伤害 / 爆头 / 穿透 / 弹速 / 弹丸 / 射程均由服务端复核，极高风险。",true)
    right=tabs["枪械"]:AddRightGroupbox("当前枪械")
    local gunLabel=right:AddLabel("等待持枪",true)
    right=tabs["枪械"]:AddRightGroupbox("拳头范围 / 拳速")
    toggle(right,"fistRange","启用拳头范围")
    slider(right,"fistScale","水平范围倍率",1,4,1)
    right:AddLabel("普通 / Brawl 拳法的轻击、重击与踩踏；仅装备拳头时生效。",true)
    toggle(right,"fistSpeed","启用拳速调节")
    slider(right,"fistInterval","连击间隔加速倍率",1,3,2)
    slider(right,"fistAction","拳头动作速度倍率",1,3,2)
    slider(right,"fistRecovery","收招保留比例",0.25,1,2)
    right:AddLabel("拳速适配轻拳与重拳；收招越低越短。范围开关可独立使用。",true)
    right:AddLabel("保留伤害、体力、踩踏和重拳冷却；实际攻速受原生动作锁与服务器判定影响。",true)
    local fistLabel=right:AddLabel("已关闭",true)
    right=tabs["枪械"]:AddRightGroupbox("近战武器范围")
    toggle(right,"meleeRange","启用近战武器范围")
    slider(right,"meleeScale","近战水平范围倍率",1,4,1)
    right:AddLabel("刀、棍棒、冰拳套、糖果杖、盾牌与 SupeSlayer；切换武器自动适配。",true)
    right:AddLabel("只调整近战接触范围与刀轨；远程波、冰冻范围和移动距离沿用原值。",true)
    local meleeLabel=right:AddLabel("已关闭",true)
    left=tabs["移动与能力"]:AddLeftGroupbox("7 · 人物移动")
    toggle(left,"speed","独立 WASD 高速移动")
    slider(left,"walkSpeed","地面速度",16,100)
    toggle(left,"jump","独立增强跳跃")
    slider(left,"jumpPower","起跳垂直速度",30,120)
    toggle(left,"bhop","按住空格连续跳跃")
    toggle(left,"infiniteStamina","无限体力（客户端锁满）")
    left:AddLabel("人物移动不调用游戏加速技能；导航独立跟随路径点。",true)
    right=tabs["移动与能力"]:AddRightGroupbox("10 / 11 · 念力与激光眼")
    toggle(right,"tk","念力选物 / 锁定辅助")
    dropdown(right,"tkMode","念力选择模式",{"物体优先","敌人优先"})
    toggle(right,"tkAutoGrab","自动抓取选中物体")
    toggle(right,"tkThrow","抓取后自动释放投掷")
    toggle(right,"laser","激光眼跟随锁定")
    toggle(right,"laserFire","锁定后自动使用激光眼")
    right:AddLabel("能力按当前已装备物品识别；念力投掷优先跟随敌人锁定点。",true)
    right=tabs["移动与能力"]:AddRightGroupbox("12 · 能力自动释放")
    toggle(right,"autoPowers","自动蓄力 / 释放攻击能力")
    toggle(right,"autoCloak","隐身自动开关 / 锁喉")
    toggle(right,"autoTrain","The Train 自动冲刺追敌")
    toggle(right,"autoSilk","Spider 自动蛛丝摆动")
    toggle(right,"teleportAim","Teleport 落点重定向并自动使用")
    toggle(right,"skillSilentAim","GoldenBoy / SoldierBoy / Homelander 技能静默瞄准")
    slider(right,"powerRange","能力作用距离",20,300,0)
    right:AddLabel("能力识别来自 Powers.Of(Character)；The Train 使用 VirtualInputManager 模拟 W + 左 Shift。",true)
    right:AddLabel("Cooldown 由本地或服务端判定；配合 TestFlags 才有机会跳过本地冷却。",true)
    right=tabs["移动与能力"]:AddRightGroupbox("飞行限制解除")
    toggle(right,"flightUseGear","解除飞行禁止（飞行时可拿枪 / 炸弹 / 近战）")
    right:AddLabel("仅本地角色在 Flying 状态下让 Inventory.Aloft 返回 false，服务端仍可能拒绝装备或开火；关闭 / 卸载 / 重生恢复原函数。",true)
    left=tabs["载具"]:AddLeftGroupbox("13 · 驾驶强化")
    toggle(left,"vehicle","启用当前驾驶载具强化")
    slider(left,"vehicleScale","动力 / 最高速度倍率",1,3,2)
    slider(left,"vehicleBrake","制动倍率",1,3,2)
    local carLabel=left:AddLabel("等待驾驶",true)
    left:AddLabel("只修改自己正在驾驶的模拟实例；退出驾驶后还原。",true)
    right=tabs["载具"]:AddRightGroupbox("定位")
    button(right,"最近载具位置",function()
        local _,_,root=R:body();assert(root,"等待角色")
        local best,distance=nil,math.huge
        for instance,data in pairs(R.objects) do
            if data.Kind=="vehicle" then local point=R:position(instance);if point then local d=(point-root.Position).Magnitude;if d<distance then best,distance=point,d end end end
        end
        assert(best,"当前已加载范围未找到载具")
        library:Notify(string.format("最近载具 %.0f 格：%.0f, %.0f, %.0f",distance,best.X,best.Y,best.Z),5)
    end)
    right=tabs["载具"]:AddRightGroupbox("自动上车 / 驾驶")
    toggle(right,"autoVehicle","自动靠近并上车 / 劫车")
    toggle(right,"autoDrive","自动驶向任务 / 撤离并下车")
    right:AddLabel("通过原生 Drive 提示上车；Threat 距离内自动反向撤离。自动驾驶依赖 VirtualInputManager。",true)
    left=tabs["攻击"]:AddLeftGroupbox("小游戏 / 交互协议")
    toggle(left,"autoRaid","自动 Raid 全流程（烧焊→撬环→取物）")
    toggle(left,"autoSerumBox","自动血清箱（Begin → Solve → Unlock → Take）")
    toggle(left,"autoPowerBox","自动配电箱 Plug / Step 充电")
    toggle(left,"autoAirdrop","自动打开空投")
    toggle(left,"autoBank","自动银行 / ATM（CashPickup / Rob）")
    toggle(left,"autoDoor","自动门 / 井盖提示")
    toggle(left,"autoCuff","自动上铐（需装备 Cuffs）")
    toggle(left,"autoEscape","自动挣脱（抓取 / 绳索 / 蛛丝 / 锁喉）")
    toggle(left,"autoMugging","自动 Mugging 提示")
    toggle(left,"autoExit","自动撤离 / 提取提示")
    slider(left,"advRange","自动交互距离",5,40,0)
    left:AddLabel("协议自动化直接发送本地原生动作或 Network；服务器可能校验时间、距离、工具、冷却。",true)
    left:AddLabel("自动 Raid 按顺序切板、撬环并搬运，仍需自带喷灯和撬锁工具；仍受距离与服务器校验限制。",true)
    left=tabs["攻击"]:AddLeftGroupbox("高价值容器")
    toggle(left,"lootPriority","优先搜刮容器（证物柜 > 保险箱 > 帮派补给箱 > 带锁箱）")
    toggle(left,"autoSafes","仅自动搜刮证物柜 / 保险箱 / 锁箱 / 补给箱")
    left:AddLabel("按 LootSearch 提示的 ObjectText 排序并自动接近、长按；证物柜的 V-1 催化剂权重最高。",true)
    left:AddLabel("已有自动搜刮 / 组合挂机启用时不会抢占导航。",true)
    right=tabs["攻击"]:AddRightGroupbox("本地 TestFlags")
    toggle(right,"skillNoCooldown","技能无冷却（本地 CooldownManager 清零 + NoCooldowns）")
    toggle(right,"testFlags","写入本地 NoCooldowns / InfiniteStamina / Godmode")
    right:AddLabel("技能无冷却清空 CharacterHandler.Cooldowns 的本地剩余并写 NoCooldowns / PSNoCooldowns。",true)
    right:AddLabel("直接写 LocalPlayer 属性以通过客户端 TestFlags 检查；服务器可能覆盖或不认，关闭 / 卸载恢复原值。",true)
    right=tabs["攻击"]:AddRightGroupbox("风险说明")
    right:AddLabel("以上功能默认关闭；协议 / 属性 / 输入自动化未实机验证，优先使用测试号。",true)
    left=tabs["自动化"]:AddLeftGroupbox("14–18 · 单项流程")
    toggle(left,"farm","自动刷 NPC")
    slider(left,"farmRange","NPC 搜索距离",50,1200)
    slider(left,"farmDistance","接敌停止距离",8,100)
    toggle(left,"autoEquip","刷 NPC 自动装备")
    text(left,"farmWeapon","装备物品内部名称")
    toggle(left,"robbery","自动抢劫 / 银行阶段交互")
    toggle(left,"tasks","自动任务：接取 / 目标导航 / 交互")
    text(left,"taskId","指定任务 Id（留空自动选择）")
    dropdown(left,"taskPreset","任务预设",{"不指定","薪水（Offshore）","大亨（RigBoss）"})
    left:AddLabel("任务 Id 优先于预设。Rig 任务自动触发 RigWork 提示并读取 Markers 目标；Salary 安全箱 Dial 屏自动输入。",true)
    left:AddLabel("大亨击杀阶段已自动索敌并瞄准开火，兼容静默瞄准+自动扳机；游艇阶段建议开启载具自动驾驶；工具需自行携带。",true)
    toggle(left,"loot","自动搜刮 / 拾取")
    toggle(left,"pocket","自动扒窃与小游戏按压")
    toggle(left,"autoCut","自动烧焊切板（喷灯沿核心外框闭合切割）")
    toggle(left,"lockpick","自动开锁按压")
    toggle(left,"quickInteract","快速交互（缩短本地长按）")
    slider(left,"quickHold","交互长按秒数",0,1,2)
    toggle(left,"lockpickPerfect","开锁仅在 Perfect 区按压")
    toggle(left,"pocketPerfect","扒窃贴近槽位中心按压")
    left:AddLabel("保留可用状态和距离检查；服务器独立计时的交互仍以返回结果为准。",true)
    left:AddLabel("Perfect 模式优先命中完美窗口；失败会回落到普通窗口。",true)
    right=tabs["自动化"]:AddRightGroupbox("20 · 组合挂机")
    toggle(right,"manager","启用组合流程")
    dropdown(right,"routeMode","流程优先级",{"任务 → 抢劫 → 搜刮 → NPC","NPC → 搜刮 → 任务","扒窃 → 搜刮"})
    toggle(right,"autoNavigate","独立寻路与接近目标")
    dropdown(right,"navMoveMode","自动导航移动方式",{"原生 Humanoid:Move","模拟按键 WASD","原速度写入"})
    right:AddLabel("自动任务优先用原生 Humanoid:Move 或模拟 WASD。",true)
    slider(right,"interactRange","交互点搜索范围",15,500)
    slider(right,"lowHealth","低血量暂停阈值",1,90)
    toggle(right,"routeLoop","巡逻路线循环")
    button(right,"记录当前位置为路线点",function()R:recordPoint()end)
    button(right,"清空巡逻路线",function()R:clearRoute()end)
    local jobLabel=right:AddLabel("尚未启动",true)
    right:AddLabel("手动按 WASD 暂停导航；菜单、输入、失焦和死亡时暂停操作。",true)
    left=tabs["设置"]:AddLeftGroupbox("状态与配置")
    local statusLabel=left:AddLabel("正在读取游戏模块",true)
    text(left,"profileName","配置名称")
    local listOk,initialNames=pcall(R.queue.call,R.profileList,R)
    if not listOk then R:issue("config/list",initialNames);initialNames={"默认"} end
    local profileChoice=dropdown(left,"profileChoice","已保存配置",initialNames)
    local function refreshProfiles(names)
        names=names or R.queue.call(R.profileList,R)
        local selected=table.find(names,R.settings.profileName) and R.settings.profileName or nil
        -- A list refresh paints selection only; it is not a user choice and
        -- must never replace the editable name with the default profile.
        local previous=syncing;syncing=true
        local ok,message=pcall(function()
            R.values.profileChoice=names;profileChoice:SetValues(names)
            R.settings.profileChoice=selected or "";profileChoice:SetValue(selected)
        end)
        syncing=previous;if not ok then error(message,0) end
    end
    local profileBusy=false
    local function profileAction(action,message)
        assert(not profileBusy,"配置操作正在处理，请稍后重试")
        if profileInputError then
            -- Invalid profile names are already reported by R:Set; the
            -- following Save/Load/Delete click only needs a visible notice.
            library:Notify("请先输入有效配置名，再操作配置",4)
            return
        end
        profileBusy=true
        local name=R.settings.profileName
        local ok,result=pcall(function()
            local names=R.queue.call(function()
                if action=="save" then R:saveProfile(name)
                elseif action=="load" then R:loadProfile(name)
                elseif action=="delete" then R:deleteProfile(name) end
                local status=R.status.Profiles
                local listed=R:profileList()
                if action~="list" then R.status.Profiles=status end
                return listed
            end)
            refreshProfiles(names)
            if message then library:Notify(message,4) end
        end)
        profileBusy=false;if not ok then error(result,0) end
    end
    button(left,"保存当前配置",function()profileAction("save","已保存参数、筛选选项与路线")end)
    button(left,"读取当前配置",function()profileAction("load","已读取；开关与参数已恢复")end)
    button(left,"刷新配置列表",function()profileAction("list")end)
    button(left,"删除当前命名配置",function()profileAction("delete","已删除")end)
    local profileLabel=left:AddLabel("配置尚未保存",true)
    left:AddLabel("支持中文名称；读取后恢复所有开关、参数与路线。默认配置可读取旧版文件。",true)
    button(left,"重新读取失败模块",function()
        for key,request in pairs(R.requests) do if request.Done and not R.modules[key] then R.requests[key]=nil;R:module(key) end end
    end)
    button(left,"复制诊断",function()
        local encoded=R.Services.Http:JSONEncode(R:Diagnostics())
        if type(setclipboard)=="function" then setclipboard(encoded) else print("[832 Aster] "..encoded) end
    end)
    right=tabs["设置"]:AddRightGroupbox("控制")
    toggle(right,"showKeybinds","显示 Keybinds 悬浮面板")
    right:AddLabel("Aster Keybinds 悬浮列表（可拖动）；关闭后隐藏，快捷键默认全部为 None。",true)
    right:AddLabel("RightShift 菜单 · F8 停止自动操作 · End 卸载。",true)
    button(right,"停止全部自动操作",function()R:Stop()end)
    button(right,"重置人物（游戏原生）",function()
        R:requestReset();library:Notify("重置已排队；处理结果见设置状态",4)
    end)
    button(right,"自杀",function()
        R:requestReset();library:Notify("自杀请求已排队（游戏原生 ResetCharacter）；处理结果见设置状态",4)
    end)
    right:AddLabel("重置前会停用脚本功能；战斗中或死亡时可能被游戏拒绝。",true)
    button(right,"恢复界面异常导致的暂停",function()
        assert(R.queue.snapshot().active<128,"界面仍在处理任务，请稍后重试")
        R.pause=false;library:Notify("已恢复",3)
    end)
    button(right,"卸载",function()R:Unload()end)
    right:AddLabel("本地构建已核对所给快照；线上协议、权限及服务器效果仍需实测。",true)
    library:OnUnload(function() R.inLibraryUnload=true;R:Unload();R.inLibraryUnload=false end)
    R.statusRenderer=InstallStatus(R,{status=statusLabel,job=jobLabel,gun=gunLabel,fist=fistLabel,melee=meleeLabel,profile=profileLabel,car=carLabel})
    applyKeybindPanel()
    library:Notify("已加载 · 8 个选项卡 · RightShift 菜单",5)
end

end)()

local Start = (function()
return function(Core, NewScheduler, MakeLibrary, InstallCombat, InstallWorld, InstallMotion, InstallAutomation, InstallSupport, BuildUI, NewUIContext, MakeMeleeSweep, InstallConfiguration, InstallStatus, InstallCharacterControl, InstallAdvanced, environment, InstallMinigames)
    local KEY = "__Place83200528182906Obs"
    if game.PlaceId ~= 83200528182906 then warn("[832 Aster] PlaceId 不匹配，已停止初始化"); return end
    local uiContext=NewUIContext()
    local previous = environment[KEY]
    if type(previous) == "table" and type(previous.Unload) == "function" then
        local ok, message = pcall(previous.Unload, previous)
        if not ok or previous.running or previous.cleanupIncomplete then warn("[832 Aster] 旧实例未完成卸载：" .. tostring(message)); return end
    end
    local deadline = os.clock()+15
    local Players = game:GetService("Players")
    while (not game:IsLoaded() or not Players.LocalPlayer) and os.clock()<deadline do task.wait(0.1) end
    if not game:IsLoaded() or not Players.LocalPlayer then warn("[832 Aster] 等待加载超时"); return end
    local R: {[string]: any} = {running=true,version="1.16.2",focused=true,connections={},nativeTasks={},modules={},requests={},issues={},status={},uiContext=uiContext,MakeMeleeSweep=MakeMeleeSweep,
        controls={},loops={},lastWarning={},ledger=Core.makeLedger(),Core=Core,settings={
            esp=false,espPlayers=true,espNPCs=true,espLoot=true,espVehicles=true,espTasks=true,espAirdrops=true,espPowerBoxes=true,espRange=1400,
            aim=false,silent=false,silentMode="改准星",autoCombat=false,trigger=false,autoScope=false,aimHeld=true,aimPart="头部",fov=160,range=700,smooth=12,
            teamCheck=true,wallCheck=true,autoWall=false,prediction=true,bulletTeleport=false,bulletTeleportMode="枪口贴近",bulletTeleportCloseDist=2,bulletTeleportReach=80,muzzleExtend=false,muzzleExtendDist=2,muzzlePeek=false,muzzlePeekDist=2.5,bulletRay=false,showFov=true,ragebot=false,ragebotPlayers=true,ragebotNPCs=false,ragebotWall=true,ragebotVisibleFirst=true,ragebotLaunchers=false,ragebotStream=false,ragebotRange=700,weaponMods=false,fullAuto=false,rateScale=1,reloadScale=1,recoilScale=1,spreadScale=1,
            wallPreview=false,minDamage=1,speed=false,walkSpeed=32,jump=false,jumpPower=65,bhop=false,
            tk=false,tkAutoGrab=false,tkThrow=false,tkMode="物体优先",laser=false,laserFire=false,vehicle=false,vehicleScale=1.5,vehicleBrake=1.3,
            farm=false,farmDistance=35,robbery=false,tasks=false,loot=false,pocket=false,lockpick=false,autoNavigate=false,navMoveMode="原生 Humanoid:Move",
            farmRange=400,interactRange=180,lowHealth=20,autoEquip=false,farmWeapon="",taskId="",taskPreset="不指定",manager=false,routeMode="任务 → 抢劫 → 搜刮 → NPC",routeLoop=true,
            infiniteStamina=false,quickInteract=false,quickHold=0.05,fistRange=false,fistScale=2,meleeRange=false,meleeScale=2,
            fistSpeed=false,fistInterval=2,fistAction=2,fistRecovery=0.5,
            profileName="默认",profileChoice="默认",showKeybinds=false,
            -- v1.4 advanced / aggressive additions (default OFF)
            autoRaid=false,autoSerumBox=false,autoPowerBox=false,autoAirdrop=false,autoBank=false,autoDoor=false,autoCuff=false,
            autoEscape=false,autoMugging=false,autoExit=false,advRange=12,lootPriority=false,autoSafes=false,
            lockpickPerfect=false,pocketPerfect=false,testFlags=false,skillNoCooldown=false,
            autoPowers=false,autoCloak=false,autoTrain=false,autoSilk=false,teleportAim=false,skillSilentAim=false,flightUseGear=false,powerRange=80,
            autoThrow=false,autoCombo=false,infiniteAmmo=false,smartTarget=false,
            zeroGunSway=false,weaponDamageScale=1,weaponHeadScale=1,weaponPierce=0,weaponProjectileScale=1,weaponPelletScale=1,weaponRangeScale=1,
            autoVehicle=false,autoDrive=false,threatPanel=false,threatRange=120,
            autoCut=false,
        }}
    R.Services = {Players=Players,RunService=game:GetService("RunService"),Input=game:GetService("UserInputService"),Workspace=game:GetService("Workspace"),
        RS=game:GetService("ReplicatedStorage"),Http=game:GetService("HttpService"),Gui=game:GetService("GuiService"),Prompts=game:GetService("ProximityPromptService"),Pathfinding=game:GetService("PathfindingService"),Collection=game:GetService("CollectionService")}
    R.Player=Players.LocalPlayer
    R.queue=NewScheduler(os.clock,function(message,source)
        R:issue("UI",(source and "["..source.."] " or "")..tostring(message))
        if R.running then R.pause=true;if R.releaseInputs then pcall(R.releaseInputs,R) end end
    end,task,uiContext)
    R.status.UIContext=uiContext.mode
    local paths={Action="Client/ActionHandler",Aim="Client/Aim",AimProvider="Gameplay/Aim/AimProvider",Guns="Client/Guns",GunDefs="Gameplay/Weapons/Guns",GunPresentation="Gameplay/Weapons/GunPresentation",
        Gunsmith="Gameplay/Weapons/Gunsmith",Ballistics="Gameplay/Weapons/Ballistics",Bullets="Gameplay/Weapons/Bullets",Inventory="Client/Inventory",
        MeleeClient="Client/Melee",MeleeRules="Gameplay/Combat/Melee",
        SuperPunchRules="Gameplay/Combat/SuperPunch",
        BladeSweep="Gameplay/Combat/BladeSweep",Body="Gameplay/Character/Body",HitBody="Gameplay/Character/HitBody",LimbConstants="Gameplay/Character/LimbSystem/Constants",CustomAnimation="Gameplay/CustomAnimation",
        NPCCombat="Client/Pedestrians/Combat",
        Network="Networking/Network",
        State="Data/PlayerState",Character="Client/CharacterHandler",Replication="Gameplay/Replication/FullCustomReplication",Stamina="Client/Stamina",StaminaRules="Gameplay/Character/Stamina",TK="Client/Telekinesis",TKRules="Gameplay/Combat/Telekinesis",
        Laser="Client/LaserEyes",LaserRules="Gameplay/Combat/LaserEyes",Drive="Client/Vehicles/Drive",Vehicles="Gameplay/World/Vehicles",VehiclePhysics="Gameplay/World/Vehicles/Physics",
        Tasks="Client/Tasks",TaskDefs="Gameplay/Progression/Tasks",Heist="Client/Heist",HeistRules="Gameplay/World/Heist",
        Loot="Client/Loot",Lock="Client/Lockpick",LockRing="Client/Lockpick/Ring",LockRules="Gameplay/World/Lockpick",
        Pocket="Client/Pickpocket",PocketBar="Client/Pickpocket/Bar",PocketRules="Gameplay/World/Pickpocket",
        PowerBoxRules="Gameplay/World/PowerBox",PowerBoxClient="Client/PowerBox",
        SerumBoxRules="Gameplay/World/SerumBox",SerumBoxClient="Client/SerumBox",
        CuffsRules="Gameplay/Weapons/Cuffs",CuffsClient="Client/Cuffs",
        CloakRules="Gameplay/Combat/Cloak",Powers="Gameplay/Character/Powers",TestFlags="Gameplay/Character/TestFlags",
        ThrowRules="Gameplay/Weapons/Throwables",Properties="Gameplay/World/Properties",
        InventoryRules="Gameplay/Inventory",
        Markers="Client/Markers",RigDial="Client/Rig/Dial",
        RaidCut="Client/Raids/Cut",RaidTools="Client/Raids/Tools",CutRules="Gameplay/World/Properties/Cut",Localization="Utility/Localization"}
    R.paths=paths
    function R:issue(key,message)
        message=tostring(message)
        self.issues[key]=message
        if self.lastWarning[key]~=message then self.lastWarning[key]=message; warn("[832 Aster/"..key.."] "..message) end
    end
    function R:module(key)
        if not self.running then return nil end
        local at=self.Services.RS:FindFirstChild("Shared")
        at=at and at:FindFirstChild("Components")
        for name in (paths[key] or key):gmatch("[^/]+") do at=at and at:FindFirstChild(name) end
        if not at or not at:IsA("ModuleScript") then self.status[key]="等待模块"; return nil end
        local entry=self.modules[key]
        if entry and entry.Instance==at then return entry.Value end
        local request=self.requests[key]
        if request and request.Instance==at then
            if not request.Done and os.clock()-request.At>10 then self.status[key]="读取超时，可在设置重试" end
            return nil
        end
        request={Instance=at,At=os.clock()};self.requests[key]=request
        local thread=task.spawn(function()
            local ok,value=pcall(require,at)
            request.Done=true
            if not self.running or self.requests[key]~=request then return end
            if ok and type(value)=="table" then self.modules[key]={Instance=at,Value=value};self.status[key]="就绪"
            else self.status[key]="读取失败";self:issue(key,value) end
        end)
        request.Thread=thread;self.nativeTasks[thread]=true
        entry=self.modules[key]
        return entry and entry.Instance==at and entry.Value or nil
    end
    function R:need(key,methods)
        local value=self:module(key)
        assert(value,"等待 "..key.." 模块就绪；稍后重开该开关")
        for _,method in ipairs(methods or {}) do assert(type(value[method])=="function",key.."."..method.." 接口不匹配") end
        return value
    end
    function R:connect(signal,callback,latest)
        local connection=signal:Connect(self.queue.owned(callback,latest and "latest" or "fifo","832 native"))
        self.connections[#self.connections+1]=connection
        return connection
    end
    function R:blocked()
        if not self.running or not self.focused or self.pause then return true end
        if self.Services.Input:GetFocusedTextBox() then return true end
        return self.library and self.library.Toggled==true
    end
    function R:body()
        local character=self.Player.Character
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or not root or humanoid.Health<=0 or character:GetAttribute("Dead")==true then return nil end
        return character,humanoid,root
    end
    function R:walk(root,predicate)
        assert(type(debug.getupvalues)=="function","缺少 debug.getupvalues")
        local queue,head,seen={root},1,{}
        local visited=0
        while head<=#queue and visited<650 do
            local value=queue[head];head+=1
            if not seen[value] then
                seen[value]=true;visited+=1
                if predicate(value) then return value end
                local children
                if type(value)=="function" then local ok,result=pcall(debug.getupvalues,value);if ok then children=result end
                elseif type(value)=="table" then children=value end
                if children then
                    local n=0
                    for _,child in pairs(children) do
                        if type(child)=="function" or type(child)=="table" then queue[#queue+1]=child;n+=1 end
                        if n>=100 or #queue>=2500 then break end
                    end
                end
            end
        end
        return nil
    end
    function R:patch(group,object,key,value)
        assert(not table.isfrozen(object),"接口为冻结表："..key)
        return self.ledger:set(group,object,key,value)
    end
    function R:every(name,interval,callback,flags)
        self.loops[name]={Interval=interval,Callback=callback,Flags=flags or {},At=0}
    end
    -- Potassium: a thread resumed by the engine can come back without the entry
    -- thread's Plugin capability even when getthreadidentity() still reads the
    -- entry value; protected instances under the hidden GUI container then reject
    -- it with "lacking capability Plugin". Writing the entry identity again
    -- (same as ui-context does for UI jobs) re-applies the capability, so the
    -- feature loops do it unconditionally before creating/updating their GUI.
    function R:restoreEntryIdentity()
        local entry=self.uiContext and self.uiContext.entry
        if type(entry)~="number" or type(setthreadidentity)~="function" then return end
        pcall(setthreadidentity,entry)
    end
    function R:Set(name: string,value: boolean | number | string)
        assert(self.settings[name]~=nil,"未知配置："..tostring(name))
        local old=self.settings[name]
        assert(type(value)==type(old),"配置类型不匹配："..name)
        if type(value)=="number" then
            assert(Core.finite(value),"配置数值无效")
            local limits=self.limits and self.limits[name]
            if limits then value=math.clamp(value,limits[1],limits[2]) end
        elseif type(value)=="string" then
            assert(#value<=160,"配置文本过长")
            local values=self.values and self.values[name]
            if values then assert(table.find(values,value),"未知选项："..name) end
        end
        if old==value then return true end
        self.settings[name]=value
        self.revision=(self.revision or 0)+1
        if self.onSetting then
            local ok,message=pcall(self.onSetting,self,name,value)
            if not ok then self.settings[name]=old;self:issue(name,message);error(message,0) end
        end
        return true
    end
    function R:off(name,message,quiet)
        if self.settings[name]~=nil then self.settings[name]=false end
        if not quiet then self:issue(name,message) end
        self.pendingControls=self.pendingControls or {};self.pendingControls[name]=false
    end
    function R:mount(gui)
        local candidates={}
        if type(gethui)=="function" then local ok,parent=pcall(gethui);if ok then candidates[#candidates+1]=parent end end
        candidates[#candidates+1]=game:GetService("CoreGui")
        candidates[#candidates+1]=self.Player:FindFirstChildOfClass("PlayerGui")
        for _,parent in ipairs(candidates) do
            if parent and pcall(function() gui.Parent=parent end) then self.uiContext.bind(gui);return end
        end
        error("无法挂载 Aster 界面")
    end
    -- Hidden GUI container for our own ESP outline/FOV objects. Potassium's
    -- gethui() returns CoreGui.RobloxGui and itself succeeds even when the
    -- thread lacks the Plugin capability needed to write under it; CoreGui has
    -- the same restriction, while PlayerGui stays writable at identity 2.
    -- Probe writability with a tiny throwaway Folder before handing out a
    -- container so overlays/ESP fall back to PlayerGui instead of erroring.
    function R:containerWritable(container)
        if not container then return false end
        local ok=pcall(function()
            local probe=Instance.new("Folder")
            probe.Name="Obs832Probe"
            probe.Archivable=false
            probe.Parent=container
            probe.Parent=nil
            probe:Destroy()
        end)
        return ok==true
    end
    function R:tryContainerIdentity()
        local entry=self.uiContext and self.uiContext.entry
        if type(entry)~="number" or type(setthreadidentity)~="function" then return end
        pcall(setthreadidentity,entry)
    end
    function R:hiddenContainer()
        if self.espForcePlayerGui then
            local pg=self.Player:FindFirstChildOfClass("PlayerGui")
            if pg then self.espContainerKind="PlayerGui";return pg end
            self.espForcePlayerGui=nil
        end
        self:tryContainerIdentity()
        if type(gethui)=="function" then
            local ok,parent=pcall(gethui)
            if ok and parent and self:containerWritable(parent) then self.espContainerKind="gethui";return parent end
        end
        local ok,core=pcall(function() return game:GetService("CoreGui") end)
        if ok and core and self:containerWritable(core) then self.espContainerKind="CoreGui";return core end
        local playerGui=self.Player:FindFirstChildOfClass("PlayerGui")
        self.espContainerKind="PlayerGui"
        return playerGui
    end
    -- Called by feature loops when a GUI/Highlight operation still fails with
    -- a capability error (e.g. the container became read-only after creation).
    -- Rebuilds visual caches against the next writable container instead of
    -- turning the user's feature toggle off.
    R.values=type(R.values)=="table" and R.values or {};R.values.silentMode={"改准星","改子弹"};R.values.bulletTeleportMode={"枪口贴近","改包传送"}
    R.stopKeys={"aim","silent","autoCombat","trigger","autoWall","weaponMods","fullAuto","bulletTeleport","muzzleExtend","muzzlePeek","bulletRay","ragebot","fistRange","fistSpeed","meleeRange","speed","jump","bhop","tk","laser","vehicle","farm","robbery","tasks","loot","pocket","lockpick","manager","infiniteStamina","quickInteract","autoNavigate","autoCut",
        "autoRaid","autoSerumBox","autoPowerBox","autoAirdrop","autoBank","autoDoor","autoCuff","autoEscape","autoMugging","autoExit",
        "lootPriority","autoSafes","lockpickPerfect","pocketPerfect","testFlags","skillNoCooldown","autoPowers","autoCloak","autoTrain","autoSilk","teleportAim","skillSilentAim","flightUseGear",
        "autoThrow","autoCombo","infiniteAmmo","smartTarget","zeroGunSway","autoVehicle","autoDrive","threatPanel"}
    function R:Stop(keepReset)
        local keys=self.stopKeys
        for _,name in ipairs(keys) do self.settings[name]=false end
        if not keepReset and self.cancelReset then self:cancelReset() end
        self.pause=false
        for _,method in ipairs({"releaseInputs","stopBulletRay","restoreMelee","stopNavigation","stopMotion","clearMinigames","endPrompt","stopAdvanced","stopSupport","stopMinigames"}) do
            if self[method] then
                local ok,message=pcall(self[method],self)
                if not ok then self:issue("stop/"..method,message) end
            end
        end
        for _,group in ipairs({"aim","gun","vehicle","motion","mini","adv","teleport","muzzle","closeDir","ray","silentBullet"}) do self.ledger:restore(group) end
        self.muzzleShift=nil;self.closeDirShot=nil;self.closeDirCount=0;self.status.Muzzle=nil;self.status.BulletTeleport=nil
        self.pendingControls={};for _,name in ipairs(keys) do self.pendingControls[name]=false end
        self.revision=(self.revision or 0)+1
        self.automationStatus="已停止"
        self.status.BulletRay=nil;self.ragebotTarget=nil;self.status.Ragebot=nil
    end
    function R:Unload()
        if self.unloading then return end
        self.unloading=true
        self:Stop()
        self.running=false
        for _,connection in ipairs(self.connections) do pcall(function()connection:Disconnect()end) end
        self.cleanupIncomplete=self.staminaHook~=nil or self.ledger.Groups.ray~=nil or self.meleeHook~=nil or self.groundDrive~=nil or self.ledger.Groups.teleport~=nil
        for group in pairs(self.ledger.Groups) do if not self.ledger:restore(group) then self.cleanupIncomplete=true;self:issue(group,"卸载恢复失败") end end
        if self.clearDrawings then self:clearDrawings() end
        for thread in pairs(self.nativeTasks) do
            if thread~=coroutine.running() and coroutine.status(thread)~="dead" then pcall(task.cancel,thread) end
        end
        if self.library and not self.library.Unloaded and not self.inLibraryUnload then pcall(self.library.Unload,self.library) end
        self.queue.close()
        if not self.cleanupIncomplete and environment[KEY]==self then environment[KEY]=nil end
        self.unloading=false
    end
    function R:Diagnostics()
        return {version=self.version,placeId=game.PlaceId,running=self.running,modules=table.clone(self.status),issues=table.clone(self.issues),
            automation=self.automationStatus,target=self.target and self.target.Model.Name or nil,settings=table.clone(self.settings),queue=self.queue.snapshot(),uiContext=self.uiContext.snapshot(),statusUI=self.statusRenderer and self.statusRenderer.snapshot() or nil}
    end
    InstallWorld(R);InstallCombat(R);InstallMotion(R);InstallAutomation(R);InstallSupport(R);InstallConfiguration(R);InstallCharacterControl(R);InstallAdvanced(R)
    if type(InstallMinigames)=="function" then InstallMinigames(R) end
    environment[KEY]=R
    R:connect(R.Services.Input.WindowFocusReleased,function()
        R.focused=false;R:releaseInputs();R:stopNavigation();R:releaseGroundDrive()
    end,true)
    R:connect(R.Services.Input.WindowFocused,function() R.focused=true end,true)
    R:connect(R.Player.CharacterAdded,function() R.target=nil;R:releaseInputs();R:stopNavigation();R:stopMotion();assert(R:restoreMelee(),"重生时拳头引用恢复失败");R.ledger:restore("gun");if R.advReset then R:advReset() end end,true)
    R:connect(R.Services.Input.InputBegan,function(input,processed)
        if processed or R.Services.Input:GetFocusedTextBox() then return end
        if input.KeyCode==Enum.KeyCode.End then R:Unload()
        elseif input.KeyCode==Enum.KeyCode.F8 then R:Stop() end
    end)
    for name in pairs(paths) do R:module(name) end
    R.queue.spawn(function() BuildUI(R,MakeLibrary,InstallStatus) end)
    function R:Run()
        assert(not self.loopRunning,"入口循环已经运行")
        assert(self.queue.isOwner(),"请在创建脚本的入口线程运行界面循环")
        self.loopRunning=true
        while R.running do
            R.queue.pump()
            if not R.running then break end
            local now=os.clock()
            local identityRestored=false
            for name,loop in pairs(R.loops) do
                if now>=loop.At then
                    if not identityRestored then identityRestored=true;R:restoreEntryIdentity() end
                    loop.At=now+loop.Interval
                    local ok,message=pcall(loop.Callback,loop.Interval)
                    if not ok then
                        local text=tostring(message)
                        if text:find("lacking capability",1,true) then
                            local current=nil
                            if type(getthreadidentity)=="function" then local got,value=pcall(getthreadidentity);if got then current=value end end
                            message=text..string.format("（线程身份 %s / 入口 %s）",tostring(current),tostring(R.uiContext and R.uiContext.entry))
                            -- Permission errors on our own visual containers
                            -- degrade to another container (PlayerGui) instead
                            -- of turning the feature off. Other loops still
                            -- record the issue without auto-disabling on it.
                            local visualLoops={
                                ["world/esp"]=true,["combat/view"]=true,["combat/wall"]=true,
                                ["advanced/hud"]=true,
                            }
                            if visualLoops[name] then
                                local okRec=pcall(function()
                                    R:tryContainerIdentity()
                                    R.espForcePlayerGui=true
                                    if name=="world/esp" then
                                        pcall(R.clearDrawings,R)
                                        R.worldGui=nil
                                        R.highlightFolder=nil
                                        R.actorSlots={}
                                        R.markerSlots={}
                                        R.actorVisuals={}
                                        R.markerVisuals={}
                                        R.overlays={}
                                        R.espDrawn=false
                                    elseif name=="combat/view" then
                                        if R.fovGui then pcall(function() R.fovGui:Destroy() end) end
                                        R.fovGui=nil;R.fovRing=nil
                                    elseif name=="combat/wall" then
                                        if R.wallGui then pcall(function() R.wallGui:Destroy() end) end
                                        R.wallGui=nil;R.wallLine=nil;R.wallText=nil
                                    end
                                end)
                                message=message..(okRec and "（已切换到可写容器重试）" or "（切换容器失败）")
                                continue
                            end
                        end
                        for _,flag in ipairs(loop.Flags) do R:off(flag,message,true) end
                        R:issue(name,message)
                        if name:sub(1,7)=="combat/" then pcall(R.releaseInputs,R) end
                        if name=="combat/melee" then pcall(R.restoreMelee,R) end
                        if name:sub(1,11)=="minigames/" then pcall(R.stopMinigames,R) end
                                if name=="motion/ground" then pcall(R.stopNavigation,R);pcall(R.releaseGroundDrive,R) end
                        if name=="automation/minigames" then pcall(R.clearMinigames,R) end
                        if name=="support/stamina" then pcall(R.restoreStamina,R) end
                        if name=="support/interact" then pcall(R.restoreQuick,R) end
                        if name:sub(1,9)=="advanced/" then pcall(R.stopAdvanced,R) end
                    end
                end
            end
            if now>(R.pruneAt or 0) then
                R.pruneAt=now+2
                for thread in pairs(R.nativeTasks) do if coroutine.status(thread)=="dead" then R.nativeTasks[thread]=nil end end
            end
            if R.pendingControls then
                local pending=R.pendingControls;R.pendingControls=nil
                R.queue.spawn(function()
                    for name,value in pairs(pending) do
                        -- A newer user edit wins over an older queued paint.
                        if R.controls[name] and R.settings[name]==value then
                            local ok,message=pcall(R.controls[name].SetValue,R.controls[name],value)
                            if not ok then R:issue("UI/control/"..name,message) end
                        end
                    end
                end)
            end
            task.wait(0.016)
        end
        self.loopRunning=false
    end
    return R
end

end)()
local environment = type(getgenv) == "function" and getgenv() or _G
local runtime = Start(Core, NewScheduler, MakeAsterLibrary, InstallCombat, InstallWorld, InstallMotion, InstallAutomation, InstallSupport, BuildUI, NewUIContext, MakeMeleeSweep, InstallConfiguration, InstallStatus, InstallCharacterControl, InstallAdvanced, environment, InstallMinigames)
if runtime and runtime.running then runtime:Run() end
return runtime
