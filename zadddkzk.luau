local AsterUI = {
Version = "3.1.0",
Windows = {},
ContainerKind = "unknown",
Theme = {
Bg = Color3.fromRGB(28, 29, 33),
Panel = Color3.fromRGB(36, 38, 44),
PanelAlt = Color3.fromRGB(46, 48, 56),
ActiveTabBg = Color3.fromRGB(45, 39, 27),
BadgeBg = Color3.fromRGB(62, 55, 37),
TrackOn = Color3.fromRGB(50, 43, 27),
Stroke = Color3.fromRGB(104, 90, 52),
Divider = Color3.fromRGB(58, 60, 68),
Accent = Color3.fromRGB(242, 205, 110),
AccentSoft = Color3.fromRGB(206, 174, 96),
Text = Color3.fromRGB(240, 230, 204),
Muted = Color3.fromRGB(174, 164, 140),
TextDark = Color3.fromRGB(36, 31, 20),
KnobOff = Color3.fromRGB(112, 104, 84),
Cyan = Color3.fromRGB(134, 227, 245),
Scroll = Color3.fromRGB(122, 106, 64),
},
}
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local function safeCall(fn, ...)
if type(fn) ~= "function" then
return true
end
local ok, result = pcall(fn, ...)
if not ok then
return false, result
end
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
local function corner(parent, radius)
local r = type(radius) == "number" and radius or 10
local udim = r >= 1 and r < 10 and UDim.new(r, 0) or UDim.new(0, r)
if r == 999 or r == 1 then udim = UDim.new(1, 0) end
return make("UICorner", { CornerRadius = udim }, parent)
end
local function stroke(parent, color, thickness, transparency)
return make("UIStroke", {
Color = color or Color3.fromRGB(104, 90, 52),
Thickness = thickness or 1,
Transparency = transparency == nil and 0 or transparency,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
}, parent)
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
local function rect(parent, size, position, color, radius, anchor)
return make("Frame", {
Size = size,
Position = position,
AnchorPoint = anchor or Vector2.new(0, 0),
BackgroundColor3 = color,
BorderSizePixel = 0,
}, radius and parent or parent)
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
corner(f, 1)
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
coloredFrame(UDim2.fromOffset(22, 14), UDim2.fromOffset(12, 12), false, 999, 0, 1.7)
coloredFrame(UDim2.fromOffset(8, 8), UDim2.fromOffset(12, 12), color, 999)
elseif kind == "crosshair" then
coloredFrame(UDim2.fromOffset(15, 15), UDim2.fromOffset(12, 12), false, 999, 0, 1.7)
coloredFrame(UDim2.fromOffset(2, 6), UDim2.fromOffset(12, 2), color, 1)
coloredFrame(UDim2.fromOffset(2, 6), UDim2.fromOffset(12, 22), color, 1)
coloredFrame(UDim2.fromOffset(6, 2), UDim2.fromOffset(2, 12), color, 1)
coloredFrame(UDim2.fromOffset(6, 2), UDim2.fromOffset(22, 12), color, 1)
coloredFrame(UDim2.fromOffset(3, 3), UDim2.fromOffset(12, 12), color, 999)
elseif kind == "compass" then
coloredFrame(UDim2.fromOffset(20, 20), UDim2.fromOffset(12, 12), false, 999, 0, 1.7)
coloredFrame(UDim2.fromOffset(3.5, 13), UDim2.fromOffset(12, 12), color, 1, 32)
elseif kind == "sliders" then
coloredFrame(UDim2.fromOffset(19, 2), UDim2.fromOffset(12, 6), color, 1)
coloredFrame(UDim2.fromOffset(19, 2), UDim2.fromOffset(12, 12), color, 1)
coloredFrame(UDim2.fromOffset(19, 2), UDim2.fromOffset(12, 18), color, 1)
coloredFrame(UDim2.fromOffset(5, 5), UDim2.fromOffset(8, 6), color, 1)
coloredFrame(UDim2.fromOffset(5, 5), UDim2.fromOffset(16, 12), color, 1)
coloredFrame(UDim2.fromOffset(5, 5), UDim2.fromOffset(10, 18), color, 1)
elseif kind == "user" then
coloredFrame(UDim2.fromOffset(9, 9), UDim2.fromOffset(12, 7), color, 999)
coloredFrame(UDim2.fromOffset(17, 9), UDim2.fromOffset(12, 17), color, 4)
elseif kind == "shield" then
coloredFrame(UDim2.fromOffset(17, 19), UDim2.fromOffset(12, 12), false, 5, 0, 1.7)
coloredFrame(UDim2.fromOffset(3, 7), UDim2.fromOffset(10, 13), color, 1, -35)
coloredFrame(UDim2.fromOffset(3, 9), UDim2.fromOffset(14, 11), color, 1, 40)
else
coloredFrame(UDim2.fromOffset(13, 13), UDim2.fromOffset(12, 12), color, 3, 45)
end
return holder, function(c)
for _, fn in ipairs(recolors) do fn(c) end
end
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
pcall(function()
probe:Destroy()
end)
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
return make("Frame", {
Size = UDim2.new(1, 0, 0, 1),
BackgroundColor3 = window.Theme.Divider,
BorderSizePixel = 0,
}, category.Content)
end
function host:Category(title, sideOrOptions)
return tab:Category(title, sideOrOptions)
end
host.Section = host.Category
return host
end
function Window:Connect(signal, callback)
local connection = signal:Connect(callback)
table.insert(self.Connections, connection)
return connection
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
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, category.Content)
local label = make("TextLabel", {
Name = "Label",
Size = UDim2.new(1, -(reserveRight or 124), 0, 28),
Position = UDim2.new(0, 4, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 1,
Text = labelText or "",
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
Font = Enum.Font.GothamBold,
TextSize = 14,
TextColor3 = theme.Text,
}, row)
local divider = make("Frame", {
Name = "Hairline",
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, -1),
BackgroundColor3 = theme.Divider,
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
}, row)
self:Connect(row.MouseEnter, function()
row.BackgroundTransparency = 0.92
end)
self:Connect(row.MouseLeave, function()
row.BackgroundTransparency = 1
end)
return row, label, divider
end
function Window:_BuildButton(category, text, callback, options)
options = options or {}
local theme = self.Theme
local key = self:_NewControlKey(options, "Button")
local row = make("Frame", {
Name = "Row_" .. tostring(text),
Size = UDim2.new(1, 0, 0, 50),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, category.Content)
local button = make("TextButton", {
Name = "Button",
Size = UDim2.new(1, 0, 0, 36),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = theme.ActiveTabBg,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = tostring(text or "Button"),
Font = Enum.Font.GothamBold,
TextSize = 14,
TextColor3 = theme.Accent,
}, row)
corner(button, 10)
stroke(button, theme.Stroke, 1, 0.2)
make("Frame", {
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.new(0, 0, 1, 0),
BackgroundColor3 = theme.Divider,
BackgroundTransparency = 0.25,
BorderSizePixel = 0,
}, row)
self:Connect(button.MouseButton1Click, function()
safeCall(callback)
end)
local control = {
Key = key,
Kind = "Button",
Frame = row,
Button = button,
SetText = function(_, value)
button.Text = tostring(value)
end,
Set = function(_, value)
button.Text = tostring(value)
end,
Get = function()
return button.Text
end,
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
local row = self:_Row(category, options.Height or 52, text, 84)
local track = make("TextButton", {
Name = "ToggleTrack",
Size = UDim2.fromOffset(56, 30),
Position = UDim2.new(1, -4, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "",
}, row)
corner(track, 999)
local trackStroke = stroke(track, theme.Stroke, 1.6, 0)
local knob = make("Frame", {
Name = "Knob",
Size = UDim2.fromOffset(24, 24),
Position = UDim2.new(0, 4, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = theme.KnobOff,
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
bar(checkGroup, 6, 2, 9.4, 12.8, theme.TextDark, 45)
bar(checkGroup, 10, 2, 14.2, 10.5, theme.TextDark, -48)
local function update(nextValue)
value = nextValue == true
track.BackgroundColor3 = value and theme.TrackOn or theme.Bg
trackStroke.Color = value and theme.Accent or theme.Stroke
knob.BackgroundColor3 = value and theme.Accent or theme.KnobOff
knob.Position = value and UDim2.new(1, -3, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
knob.AnchorPoint = value and Vector2.new(1, 0.5) or Vector2.new(0, 0.5)
checkGroup.Visible = value
end
self:Bind(key, update)
if type(callback) == "function" then
self:On(key, callback)
end
local initial = self.State[key]
if initial == nil then initial = value end
self.Configs.Default[key] = value
self:Set(key, initial, { Silent = true })
self:Connect(track.MouseButton1Click, function()
self:Set(key, not value)
end)
local control = {
Key = key,
Kind = "Toggle",
Frame = row,
Track = track,
Knob = knob,
CheckMark = checkGroup,
Get = function()
return value
end,
Set = function(_, newValue)
self:Set(key, newValue)
end,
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
local row = self:_Row(category, 68, text, 60)
row:FindFirstChild("Label").Size = UDim2.new(1, -70, 0, 24)
row:FindFirstChild("Label").Position = UDim2.new(0, 4, 0, 8)
row:FindFirstChild("Label").AnchorPoint = Vector2.new(0, 0)
local valueLabel = make("TextLabel", {
Size = UDim2.fromOffset(64, 24),
Position = UDim2.new(1, -2, 0, 8),
AnchorPoint = Vector2.new(1, 0),
BackgroundTransparency = 1,
TextXAlignment = Enum.TextXAlignment.Right,
Font = Enum.Font.GothamBold,
TextSize = 14,
TextColor3 = theme.Accent,
Text = tostring(value),
}, row)
local track = make("Frame", {
Name = "Track",
Size = UDim2.new(1, -8, 0, 5),
Position = UDim2.new(0, 4, 0, 47),
BackgroundColor3 = theme.PanelAlt,
BorderSizePixel = 0,
}, row)
corner(track, 999)
local fill = make("Frame", {
Size = UDim2.fromScale(0, 1),
BackgroundColor3 = theme.Accent,
BorderSizePixel = 0,
}, track)
corner(fill, 999)
local knob = make("Frame", {
Size = UDim2.fromOffset(15, 15),
Position = UDim2.new(0, 0, 0.5, 0),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundColor3 = theme.Accent,
BorderSizePixel = 0,
}, track)
corner(knob, 999)
local hit = make("TextButton", {
Size = UDim2.new(1, 0, 0, 32),
Position = UDim2.fromOffset(0, -14),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "",
}, track)
local function update(newValue)
value = newValue
local ratio = maximum == minimum and 0 or (value - minimum) / (maximum - minimum)
fill.Size = UDim2.fromScale(ratio, 1)
knob.Position = UDim2.new(ratio, 0, 0.5, 0)
valueLabel.Text = (step and step >= 1) and tostring(math.floor(value + 0.5)) or string.format("%.1f", value)
end
self.Transformers[key] = function(newValue)
local normalized = clamp(tonumber(newValue) or minimum, minimum, maximum)
if step and step > 0 then
normalized = math.floor(normalized / step + 0.5) * step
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
self:Connect(hit.InputBegan, function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 then
dragging = true
dragTo(input.Position.X)
end
end)
self:Connect(UserInputService.InputChanged, function(input)
if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
dragTo(input.Position.X)
end
end)
self:Connect(UserInputService.InputEnded, function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 then
dragging = false
end
end)
local control = {
Key = key,
Kind = "Slider",
Frame = row,
Track = track,
Get = function()
return value
end,
Set = function(_, newValue)
self:Set(key, newValue)
end,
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
local positionX = button.AbsolutePosition.X - self.Main.AbsolutePosition.X
local positionY = button.AbsolutePosition.Y - self.Main.AbsolutePosition.Y + button.AbsoluteSize.Y + 6
local width = math.max(136, button.AbsoluteSize.X)
positionX = math.min(positionX, math.max(0, self.FullSize.X.Offset - width - 12))
popup.Position = UDim2.fromOffset(math.max(8, positionX), positionY)
popup.Size = UDim2.fromOffset(width, math.min(236, #items * 34 + 12))
popup.Visible = true
self.DropdownOwner = owner
local list = make("Frame", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, popup)
padding(list, 6, 6, 6, 6)
listLayout(list, 4)
for _, item in ipairs(items) do
local option = make("TextButton", {
Size = UDim2.new(1, 0, 0, 30),
BackgroundColor3 = self.Theme.PanelAlt,
BackgroundTransparency = 0.4,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = item.Text,
Font = Enum.Font.GothamBold,
TextSize = 13,
TextColor3 = self.Theme.Text,
}, list)
corner(option, 7)
self:Connect(option.MouseButton1Click, function()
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
local row = self:_Row(category, 58, text, 168)
local button = make("TextButton", {
Name = "DropdownButton",
Size = UDim2.fromOffset(144, 34),
Position = UDim2.new(1, -4, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = selectedText .. "  V",
Font = Enum.Font.GothamBold,
TextSize = 13,
TextColor3 = theme.Accent,
}, row)
corner(button, 9)
stroke(button, theme.Stroke, 1, 0.2)
padding(button, 10, 10, 0, 0)
local function update(value)
selected = value
for _, item in ipairs(normalized) do
if item.Value == value or item.Text == value then
selectedText = item.Text
break
end
end
button.Text = selectedText .. "  V"
end
self:Bind(key, update)
if type(callback) == "function" then
self:On(key, callback)
end
local initial = self.State[key]
if initial == nil then initial = selected end
self.Configs.Default[key] = selected
self:Set(key, initial, { Silent = true })
self:Connect(button.MouseButton1Click, function()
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
Get = function()
return selected
end,
Set = function(_, value)
self:Set(key, value)
end,
SetItems = function(_, newItems)
normalized = newItems or {}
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
local row = self:_Row(category, 58, text, 136)
local button = make("TextButton", {
Name = "KeybindButton",
Size = UDim2.fromOffset(112, 34),
Position = UDim2.new(1, -4, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = keyName(current),
Font = Enum.Font.GothamBold,
TextSize = 13,
TextColor3 = theme.Accent,
}, row)
corner(button, 9)
stroke(button, theme.Stroke, 1, 0.2)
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
end
self:Bind(key, update)
if type(callback) == "function" then
self:On(key, callback)
end
local initial = self.State[key]
if initial == nil then initial = current end
self.Configs.Default[key] = current
self:Set(key, initial, { Silent = true })
self:Connect(button.MouseButton1Click, function()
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
button.Text = "按下按键..."
listenConnection = self:Connect(UserInputService.InputBegan, function(input)
if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
local focused = nil
pcall(function()
focused = UserInputService:GetFocusedTextBox()
end)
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
Get = function()
return current
end,
Set = function(_, value)
self:Set(key, value)
end,
}
self.Controls[key] = control
self:_RegisterControl(category, text, "Keybind", row)
return control
end
function Window:_BuildTextBox(category, text, defaultText, callback, options)
options = options or {}
local theme = self.Theme
local key = self:_NewControlKey(options, "TextBox")
local row = self:_Row(category, 58, text, 204)
local box = make("TextBox", {
Name = "TextBox",
Size = UDim2.fromOffset(178, 34),
Position = UDim2.new(1, -4, 0.5, 0),
AnchorPoint = Vector2.new(1, 0.5),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
ClearTextOnFocus = false,
Text = tostring(defaultText or ""),
PlaceholderText = options.Placeholder or "输入...",
Font = Enum.Font.SourceSans,
TextSize = 13,
TextColor3 = theme.Text,
PlaceholderColor3 = theme.Muted,
}, row)
corner(box, 9)
stroke(box, theme.Stroke, 1, 0.25)
padding(box, 10, 10, 0, 0)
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
self:Connect(box:GetPropertyChangedSignal("Text"), function()
if box.Text ~= tostring(self.State[key] or "") then
self:Set(key, box.Text)
end
end)
local control = {
Key = key,
Kind = "TextBox",
Frame = row,
Box = box,
Get = function()
return box.Text
end,
Set = function(_, value)
self:Set(key, value)
end,
}
self.Controls[key] = control
self:_RegisterControl(category, text, "TextBox", row)
return control
end
function Window:_BuildLabel(category, text, options)
options = options or {}
local row = make("Frame", {
Size = UDim2.new(1, 0, 0, 30),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, category.Content)
local label = make("TextLabel", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Text = tostring(text or ""),
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextWrapped = true,
Font = options.Font or Enum.Font.SourceSans,
TextSize = options.TextSize or 13,
TextColor3 = options.Color or self.Theme.Muted,
}, row)
return {
Frame = row,
Label = label,
SetText = function(_, value)
label.Text = tostring(value)
end,
GetText = function()
return label.Text
end,
}
end
function Tab:_EnsureDirectCategory(options)
options = options or {}
if options.Category then
return self:Category(options.Category, { Side = options.Side, Icon = options.Icon })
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
local card = make("Frame", {
Name = "Category_" .. title,
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, column)
listLayout(card, 2)
local header = make("TextButton", {
Name = "CategoryHeader",
Size = UDim2.new(1, 0, 0, 50),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "",
LayoutOrder = 0,
}, card)
local badge = make("Frame", {
Name = "IconBadge",
Size = UDim2.fromOffset(38, 38),
Position = UDim2.new(0, 4, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundColor3 = theme.BadgeBg,
BorderSizePixel = 0,
}, header)
corner(badge, 12)
local iconHolder = drawIcon(badge, options.Icon or self.DefaultCategoryIcon or "gem", theme.Accent)
iconHolder.Position = UDim2.new(0.5, -12, 0.5, -12)
local headerLabel = make("TextLabel", {
Name = "CategoryTitle",
Size = UDim2.new(1, -98, 1, 0),
Position = UDim2.fromOffset(50, 0),
BackgroundTransparency = 1,
Text = title,
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.GothamBold,
TextSize = 17,
TextColor3 = theme.Text,
}, header)
local collapseArrow = make("Frame", {
Name = "CollapseArrow",
Size = UDim2.fromOffset(26, 26),
Position = UDim2.new(1, -22, 0.5, 0),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, header)
bar(collapseArrow, 8, 2, 9.5, 12, theme.Muted, 42)
bar(collapseArrow, 8, 2, 16.5, 12, theme.Muted, -42)
local content = make("Frame", {
Name = "CategoryContent",
Size = UDim2.new(1, 0, 0, 0),
AutomaticSize = Enum.AutomaticSize.Y,
BackgroundTransparency = 1,
BorderSizePixel = 0,
LayoutOrder = 1,
}, card)
padding(content, 4, 4, 0, 8)
listLayout(content, 0)
local category = {
Title = title,
Side = side,
TabName = self.Name,
Column = column,
Card = card,
Header = header,
Badge = badge,
Content = content,
HeaderLabel = headerLabel,
}
self.Window:Connect(header.MouseButton1Click, function()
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
if self._PreviewStroke and self._PreviewSide == side then
self._PreviewStroke:Destroy()
end
local borderStroke = stroke(column, options.BorderColor or theme.AccentSoft, 1.5, 0.1)
column.ScrollBarThickness = 0
local previewHost = make("Frame", {
Name = "PreviewSection",
Size = UDim2.new(1, 0, 0, math.max(340, math.floor(window.FullSize.Y.Offset * 6 / 7) - 40)),
BackgroundTransparency = 1,
BorderSizePixel = 0,
LayoutOrder = -100,
}, column)
local iconHolder = drawIcon(previewHost, options.Icon or self.DefaultCategoryIcon or "eye", theme.Accent)
iconHolder.Position = UDim2.fromOffset(4, 13)
local titleLabel = make("TextLabel", {
Size = UDim2.new(1, -44, 0, 24),
Position = UDim2.fromOffset(32, 13),
BackgroundTransparency = 1,
Text = tostring(title or "视觉预览"),
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.GothamBold,
TextSize = 13,
TextColor3 = theme.Accent,
}, previewHost)
local canvas = make("Frame", {
Name = "PreviewCanvas",
Size = UDim2.new(1, 0, 1, -56),
Position = UDim2.fromOffset(0, 44),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
ClipsDescendants = true,
}, previewHost)
corner(canvas, 12)
local refreshButton = make("TextButton", {
Name = "RefreshPreviewButton",
Size = UDim2.fromOffset(56, 26),
Position = UDim2.new(1, 0, 0, 11),
AnchorPoint = Vector2.new(1, 0),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = "刷新",
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = theme.Accent,
}, previewHost)
corner(refreshButton, 8)
stroke(refreshButton, theme.Stroke, 1, 0.25)
self._PreviewStroke = borderStroke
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
self.Window:Connect(refreshButton.MouseButton1Click, runRefresh)
return {
Panel = column,
Host = previewHost,
Canvas = canvas,
TitleLabel = titleLabel,
Stroke = borderStroke,
RefreshButton = refreshButton,
PreviewData = builderResult,
Refresh = runRefresh,
SetTitle = function(_, value)
titleLabel.Text = tostring(value)
end,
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
if self.Page then
self.Page:Destroy()
end
if window.ActiveTab == self then
window.ActiveTab = window.Tabs[math.min(window.ActiveTabIndex, #window.Tabs)] or window.Tabs[1]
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
BackgroundTransparency = 1,
BorderSizePixel = 0,
Visible = false,
}, self.ContentHost)
local left = make("ScrollingFrame", {
Name = "LeftColumn",
Size = UDim2.new(0.5, -20, 1, -16),
Position = UDim2.fromOffset(12, 8),
BackgroundColor3 = theme.Panel,
BackgroundTransparency = 0,
BorderSizePixel = 0,
ScrollBarThickness = 3,
ScrollBarImageColor3 = theme.Scroll,
ScrollBarImageTransparency = 0.2,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, page)
corner(left, 16)
stroke(left, theme.Divider, 1, 0.35)
padding(left, 12, 12, 12, 14)
listLayout(left, 8)
local right = make("ScrollingFrame", {
Name = "RightColumn",
Size = UDim2.new(0.5, -20, 1, -16),
Position = UDim2.new(0.5, 8, 0, 8),
BackgroundColor3 = theme.Panel,
BackgroundTransparency = 0,
BorderSizePixel = 0,
ScrollBarThickness = 3,
ScrollBarImageColor3 = theme.Scroll,
ScrollBarImageTransparency = 0.2,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
}, page)
corner(right, 16)
stroke(right, theme.Divider, 1, 0.35)
padding(right, 12, 12, 12, 14)
listLayout(right, 8)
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
local slotW = self.TabSlotWidth or 136
local visibleCount = 0
for slot = 1, 3 do
local button = self.TabButtons[slot]
local index = self.TabStart + slot - 1
local tab = self.Tabs[index]
local x = 32 + (slot - 1) * (slotW + 6)
button.Size = UDim2.fromOffset(slotW, 40)
button.Position = UDim2.fromOffset(x, 3)
button.Visible = tab ~= nil
local widget = self.TabSlotWidgets and self.TabSlotWidgets[slot]
if widget and widget.Tab ~= tab then
if widget.Holder then widget.Holder:Destroy() end
if tab then
local holder, recolor = drawIcon(button, tab.Icon or "gem", self.Theme.Muted)
holder.Position = UDim2.fromOffset(9, 8)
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
button.BackgroundColor3 = active and self.Theme.ActiveTabBg or self.Theme.Panel
button.BackgroundTransparency = active and 0 or 1
button.TextColor3 = active and self.Theme.Accent or self.Theme.Muted
if widget and widget.Recolor then
widget.Recolor(active and self.Theme.Accent or self.Theme.Muted)
end
end
end
local nextX = 32 + math.max(1, visibleCount) * (slotW + 6) - 2
self.NextButton.Position = UDim2.fromOffset(nextX, 3)
self.PrevButton.Visible = count > 0
self.NextButton.Visible = count > 0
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
local query = self.SearchBox.Text
local matches = self:Search(query)
local limit = math.min(#matches, 8)
if limit == 0 then
make("TextLabel", {
Size = UDim2.new(1, 0, 0, 30),
BackgroundTransparency = 1,
Text = "没有匹配的功能",
Font = Enum.Font.SourceSans,
TextSize = 13,
TextColor3 = self.Theme.Muted,
}, self.SearchResultsFrame)
return
end
for index = 1, limit do
local entry = matches[index]
local button = make("TextButton", {
Size = UDim2.new(1, 0, 0, 34),
BackgroundColor3 = self.Theme.Bg,
BackgroundTransparency = 0.2,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = string.format("  %s  /  %s", entry.Tab, entry.Label),
Font = Enum.Font.GothamBold,
TextSize = 13,
TextColor3 = self.Theme.Text,
TextXAlignment = Enum.TextXAlignment.Left,
}, self.SearchResultsFrame)
corner(button, 7)
self:Connect(button.MouseButton1Click, function()
self:JumpToSearchResult(entry)
end)
end
end
function Window:OpenSearch()
self.ConfigMenu.Visible = false
self:_CloseDropdownPopup()
self.SearchPopup.Visible = true
self:_RefreshSearchResults()
pcall(function()
self.SearchBox:CaptureFocus()
end)
return self
end
function Window:CloseSearch()
self.SearchPopup.Visible = false
pcall(function()
self.SearchBox:ReleaseFocus()
end)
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
local flash = stroke(entry.Row, self.Theme.Accent, 2, 0)
task.delay(1.2, function()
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
local button = make("TextButton", {
Size = UDim2.new(1, 0, 0, 34),
LayoutOrder = index,
BackgroundColor3 = item.IsCreate and self.Theme.ActiveTabBg or self.Theme.Bg,
BackgroundTransparency = item.IsCreate and 0 or 0.25,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = item.IsDefault and "Default" or item.Name,
Font = Enum.Font.GothamBold,
TextSize = 13,
TextColor3 = item.IsCreate and self.Theme.Accent or self.Theme.Text,
}, self.ConfigMenuList)
corner(button, 7)
self:Connect(button.MouseButton1Click, function()
self.ConfigMenu.Visible = false
if item.IsDefault then
self:SelectConfig("Default")
elseif item.IsCreate then
self:OpenConfigModal()
else
self:SelectConfig(item.Name)
end
end)
end
self.ConfigMenuList.Size = UDim2.new(1, 0, 0, #items * 38 + 12)
self.ConfigMenu.Size = UDim2.fromOffset(176, #items * 38 + 14)
end
function Window:OpenConfigMenu()
self:CloseSearch()
self:_CloseDropdownPopup()
self:RefreshConfigMenu()
local buttonPos = self.ConfigButton.AbsolutePosition
local buttonSize = self.ConfigButton.AbsoluteSize
local x = buttonPos.X - self.Main.AbsolutePosition.X + buttonSize.X - 176
self.ConfigMenu.Position = UDim2.fromOffset(math.max(8, x), buttonPos.Y - self.Main.AbsolutePosition.Y + buttonSize.Y + 6)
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
pcall(function()
self.ConfigInput:CaptureFocus()
end)
return self
end
function Window:CloseConfigModal()
self.ConfigModal.Visible = false
pcall(function()
self.ConfigInput:ReleaseFocus()
end)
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
function Window:SetVisible(visible)
self.Main.Visible = visible ~= false
return self
end
function Window:SetCollapsed(collapsed)
self.Collapsed = collapsed == true
self.Body.Visible = not self.Collapsed
self.ConfigMenu.Visible = false
self.SearchPopup.Visible = false
self:_CloseDropdownPopup()
if self.Collapsed then
self.Main.Size = UDim2.fromOffset(self.FullSize.X.Offset, math.floor(self.FullSize.Y.Offset / 7))
self.Header.Size = UDim2.fromScale(1, 1)
else
self.Main.Size = self.FullSize
self.Header.Size = UDim2.new(1, 0, 1 / 7, 0)
end
return self
end
function Window:Notify(text, duration)
local item = make("Frame", {
Size = UDim2.fromOffset(260, 42),
Position = UDim2.new(1, -276, 0, 16 + (#self.Notifications * 50)),
BackgroundColor3 = self.Theme.Panel,
BorderSizePixel = 0,
ZIndex = 50,
}, self.Screen)
corner(item, 10)
stroke(item, self.Theme.AccentSoft, 1, 0.15)
make("TextLabel", {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Text = tostring(text or ""),
Font = Enum.Font.GothamBold,
TextSize = 13,
TextColor3 = self.Theme.Accent,
TextWrapped = true,
ZIndex = 51,
}, item)
table.insert(self.Notifications, item)
task.delay(duration or 2.5, function()
pcall(function() item:Destroy() end)
for index, existing in ipairs(self.Notifications) do
if existing == item then
table.remove(self.Notifications, index)
break
end
end
for index, existing in ipairs(self.Notifications) do
existing.Position = UDim2.new(1, -276, 0, 16 + (index - 1) * 50)
end
end)
return item
end
function Window:Destroy()
if self.Destroyed then return end
self.Destroyed = true
for _, connection in ipairs(self.Connections) do
pcall(function() connection:Disconnect() end)
end
self.Connections = {}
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
local theme = options.Theme or AsterUI.Theme
local container = chooseContainer()
if not container then
error("AsterUI: no writable GUI container")
end
local width = options.Width or 820
local height = options.Height or 620
local window = setmetatable({
Theme = theme,
Name = options.Name or options.Title or "Aster",
State = options.State or {},
InitialState = table.clone(options.State or {}),
Bindings = {},
Transformers = {},
Listeners = {},
Connections = {},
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
FullSize = UDim2.fromOffset(width, height),
TabSlotWidgets = {},
}, Window)
if window.State.menuToggleKey == nil then
window.State.menuToggleKey = options.ToggleKey or Enum.KeyCode.RightShift
end
window.Configs.Default.menuToggleKey = window.State.menuToggleKey
window.Screen = make("ScreenGui", {
Name = "AsterNativeUI",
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
corner(window.Main, 20)
stroke(window.Main, Color3.fromRGB(58, 54, 44), 1.2, 0.1)
window.Header = make("Frame", {
Name = "Header",
Size = UDim2.new(1, 0, 1 / 7, 0),
Position = UDim2.fromOffset(0, 0),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
ClipsDescendants = false,
}, window.Main)
local headerBottomLine = make("Frame", {
Name = "HeaderDivider",
Size = UDim2.new(1, -48, 0, 1),
Position = UDim2.new(0, 24, 1, -4),
BackgroundColor3 = theme.Divider,
BackgroundTransparency = 0.45,
BorderSizePixel = 0,
}, window.Header)
local logoGroup = make("Frame", {
Name = "LogoMark",
Size = UDim2.fromOffset(40, 34),
Position = UDim2.new(0, 18, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 1,
}, window.Header)
local logoColors = { Color3.fromRGB(250, 219, 124), Color3.fromRGB(233, 200, 107), Color3.fromRGB(211, 178, 89) }
for i = 1, 3 do
bar(logoGroup, 6, 26, 8 + (i - 1) * 9, 17, logoColors[i], 26)
end
window.TitleLabel = make("TextLabel", {
Name = "Title",
Size = UDim2.fromOffset(102, 36),
Position = UDim2.new(0, 58, 0.5, 0),
AnchorPoint = Vector2.new(0, 0.5),
BackgroundTransparency = 1,
Text = window.Name,
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.GothamBold,
TextSize = 24,
TextColor3 = theme.Text,
}, window.Header)
window.CloseButton = make("TextButton", {
Name = "CloseButton",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(30, 36),
Position = UDim2.new(1, -24, 0.5, 0),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "X",
Font = Enum.Font.GothamBold,
TextSize = 23,
TextColor3 = theme.Accent,
}, window.Header)
window.MinimizeButton = make("TextButton", {
Name = "MinimizeButton",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(30, 36),
Position = UDim2.new(1, -60, 0.5, 0),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "—",
Font = Enum.Font.GothamBold,
TextSize = 20,
TextColor3 = theme.Accent,
}, window.Header)
window.SearchButton = make("TextButton", {
Name = "SearchButton",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(32, 36),
Position = UDim2.new(1, -98, 0.5, 0),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "",
}, window.Header)
local magRing = make("Frame", {
Size = UDim2.fromOffset(15, 15),
Position = UDim2.fromOffset(5, 8),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, window.SearchButton)
corner(magRing, 999)
stroke(magRing, theme.Accent, 2, 0)
bar(window.SearchButton, 8, 2, 21, 22, theme.Accent, 45)
window.ConfigButton = make("TextButton", {
Name = "ConfigDropdownButton",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(110, 38),
Position = UDim2.new(1, -184, 0.5, 0),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "Default  V",
Font = Enum.Font.GothamBold,
TextSize = 13,
TextColor3 = theme.Accent,
}, window.Header)
local tabBarX = 164
local rightReserve = 248
local tabBarW = math.max(240, width - tabBarX - rightReserve)
local slotW = clamp(math.floor((tabBarW - 102) / 3), 72, 124)
window.TabSlotWidth = slotW
window.TabBar = make("Frame", {
Name = "TabBar",
Size = UDim2.fromOffset(tabBarW, 46),
Position = UDim2.new(0, tabBarX, 0.5, -23),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, window.Header)
window.PrevButton = make("TextButton", {
Name = "PrevTabButton",
Size = UDim2.fromOffset(26, 38),
Position = UDim2.fromOffset(0, 4),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "<",
Font = Enum.Font.GothamBold,
TextSize = 22,
TextColor3 = theme.Accent,
}, window.TabBar)
window.TabButtons = {}
window.TabSlotWidgets = {}
for slot = 1, 3 do
local tabButton = make("TextButton", {
Name = "TabSlot" .. tostring(slot),
Size = UDim2.fromOffset(slotW, 46),
Position = UDim2.fromOffset(38 + (slot - 1) * (slotW + 8), 0),
BackgroundColor3 = theme.ActiveTabBg,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = "Tab" .. tostring(slot),
TextXAlignment = Enum.TextXAlignment.Left,
TextYAlignment = Enum.TextYAlignment.Center,
TextTruncate = Enum.TextTruncate.AtEnd,
Font = Enum.Font.GothamBold,
TextSize = 13,
TextColor3 = theme.Text,
}, window.TabBar)
corner(tabButton, 11)
padding(tabButton, 35, 8, 0, 0)
window.TabSlotWidgets[slot] = { Holder = nil, Recolor = nil, Tab = nil }
table.insert(window.TabButtons, tabButton)
local capturedSlot = slot
window:Connect(tabButton.MouseButton1Click, function()
local tab = window.Tabs[window.TabStart + capturedSlot - 1]
if tab then window:SelectTab(tab) end
end)
end
window.NextButton = make("TextButton", {
Name = "NextTabButton",
Size = UDim2.fromOffset(26, 38),
Position = UDim2.fromOffset(32 + 3 * (slotW + 6), 4),
BackgroundTransparency = 1,
BorderSizePixel = 0,
AutoButtonColor = false,
Text = ">",
Font = Enum.Font.GothamBold,
TextSize = 22,
TextColor3 = theme.Accent,
}, window.TabBar)
window.Body = make("Frame", {
Name = "Body",
Size = UDim2.new(1, 0, 6 / 7, 0),
Position = UDim2.new(0, 0, 1 / 7, 0),
BackgroundTransparency = 1,
ClipsDescendants = true,
}, window.Main)
window.ContentHost = make("Frame", {
Name = "ContentHost",
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ClipsDescendants = true,
}, window.Body)
window.DropdownPopup = make("Frame", {
Name = "DropdownPopup",
Size = UDim2.fromOffset(144, 120),
BackgroundColor3 = theme.Panel,
BorderSizePixel = 0,
Visible = false,
}, window.Main)
corner(window.DropdownPopup, 11)
stroke(window.DropdownPopup, theme.AccentSoft, 1.2, 0.2)
window.ConfigMenu = make("Frame", {
Name = "ConfigMenu",
Size = UDim2.fromOffset(176, 90),
BackgroundColor3 = theme.Panel,
BorderSizePixel = 0,
Visible = false,
}, window.Main)
corner(window.ConfigMenu, 12)
stroke(window.ConfigMenu, theme.AccentSoft, 1.2, 0.15)
window.ConfigMenuList = make("Frame", {
Name = "ConfigMenuList",
Size = UDim2.new(1, -14, 1, -14),
Position = UDim2.fromOffset(7, 7),
BackgroundTransparency = 1,
}, window.ConfigMenu)
listLayout(window.ConfigMenuList, 4)
window.SearchPopup = make("Frame", {
Name = "SearchPopup",
Size = UDim2.fromOffset(330, 276),
Position = UDim2.new(1, -346, 1 / 7, -2),
BackgroundColor3 = theme.Panel,
BorderSizePixel = 0,
Visible = false,
}, window.Main)
corner(window.SearchPopup, 14)
stroke(window.SearchPopup, theme.AccentSoft, 1.4, 0.1)
window.SearchBox = make("TextBox", {
Name = "SearchTextBox",
Size = UDim2.new(1, -24, 0, 38),
Position = UDim2.fromOffset(12, 12),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
ClearTextOnFocus = false,
Text = "",
PlaceholderText = "搜索功能、分类或 Tab...",
Font = Enum.Font.SourceSans,
TextSize = 14,
TextColor3 = theme.Text,
PlaceholderColor3 = theme.Muted,
}, window.SearchPopup)
corner(window.SearchBox, 9)
stroke(window.SearchBox, theme.Stroke, 1, 0.2)
padding(window.SearchBox, 12, 12, 0, 0)
window.SearchResultsFrame = make("ScrollingFrame", {
Name = "SearchResults",
Size = UDim2.new(1, -24, 1, -64),
Position = UDim2.fromOffset(12, 58),
BackgroundTransparency = 1,
BorderSizePixel = 0,
ScrollBarThickness = 3,
ScrollBarImageColor3 = theme.Scroll,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, window.SearchPopup)
listLayout(window.SearchResultsFrame, 5)
window.ConfigModal = make("Frame", {
Name = "ConfigModalOverlay",
Size = UDim2.fromScale(1, 1),
Position = UDim2.fromOffset(0, 0),
BackgroundColor3 = theme.Bg,
BackgroundTransparency = 0.14,
BorderSizePixel = 0,
Visible = false,
}, window.Main)
local modalCard = make("Frame", {
Name = "ConfigModalCard",
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(400, 236),
Position = UDim2.fromScale(0.5, 0.5),
BackgroundColor3 = theme.Panel,
BorderSizePixel = 0,
}, window.ConfigModal)
corner(modalCard, 18)
stroke(modalCard, theme.AccentSoft, 1.5, 0.1)
make("TextLabel", {
Size = UDim2.new(1, -40, 0, 34),
Position = UDim2.fromOffset(24, 20),
BackgroundTransparency = 1,
Text = "+ Config",
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.GothamBold,
TextSize = 21,
TextColor3 = theme.Accent,
}, modalCard)
make("TextLabel", {
Size = UDim2.new(1, -40, 0, 22),
Position = UDim2.fromOffset(24, 56),
BackgroundTransparency = 1,
Text = "输入配置名称并保存当前参数",
TextXAlignment = Enum.TextXAlignment.Left,
Font = Enum.Font.SourceSans,
TextSize = 13,
TextColor3 = theme.Muted,
}, modalCard)
window.ConfigInput = make("TextBox", {
Name = "ConfigNameInput",
Size = UDim2.new(1, -48, 0, 42),
Position = UDim2.fromOffset(24, 90),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
ClearTextOnFocus = false,
Text = "",
PlaceholderText = "Default",
Font = Enum.Font.SourceSans,
TextSize = 15,
TextColor3 = theme.Text,
PlaceholderColor3 = theme.Muted,
}, modalCard)
corner(window.ConfigInput, 10)
stroke(window.ConfigInput, theme.Stroke, 1.2, 0)
padding(window.ConfigInput, 12, 12, 0, 0)
local cancelButton = make("TextButton", {
Name = "CancelButton",
Size = UDim2.fromOffset(168, 40),
Position = UDim2.new(0, 24, 0, 176),
BackgroundColor3 = theme.Bg,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = "取消",
Font = Enum.Font.GothamBold,
TextSize = 14,
TextColor3 = theme.Text,
}, modalCard)
corner(cancelButton, 10)
stroke(cancelButton, theme.Stroke, 1, 0.2)
local confirmButton = make("TextButton", {
Name = "ConfirmButton",
Size = UDim2.fromOffset(168, 40),
Position = UDim2.new(1, -192, 0, 176),
BackgroundColor3 = theme.Accent,
BorderSizePixel = 0,
AutoButtonColor = true,
Text = "确定",
Font = Enum.Font.GothamBold,
TextSize = 14,
TextColor3 = theme.TextDark,
}, modalCard)
corner(confirmButton, 10)
window.CancelConfigButton = cancelButton
window.ConfirmConfigButton = confirmButton
window:Connect(window.ConfigButton.MouseButton1Click, function()
window:ToggleConfigMenu()
end)
window:Connect(window.SearchButton.MouseButton1Click, function()
window:ToggleSearch()
end)
window:Connect(window.SearchBox:GetPropertyChangedSignal("Text"), function()
if window.SearchPopup.Visible then
window:_RefreshSearchResults()
end
end)
window:Connect(window.SearchBox.FocusLost, function(enterPressed)
if enterPressed then
local matches = window:Search(window.SearchBox.Text)
if matches[1] then window:JumpToSearchResult(matches[1]) end
end
end)
window:Connect(window.CancelConfigButton.MouseButton1Click, function()
window:CloseConfigModal()
end)
window:Connect(window.ConfirmConfigButton.MouseButton1Click, function()
window:ConfirmNewConfig()
end)
window:Connect(window.ConfigInput.FocusLost, function(enterPressed)
if enterPressed and window.ConfigModal.Visible then
window:ConfirmNewConfig()
end
end)
window:Connect(window.PrevButton.MouseButton1Click, function()
window:PrevTab()
end)
window:Connect(window.NextButton.MouseButton1Click, function()
window:NextTab()
end)
window:Connect(window.CloseButton.MouseButton1Click, function()
window:Destroy()
end)
window:Connect(window.MinimizeButton.MouseButton1Click, function()
window:SetCollapsed(not window.Collapsed)
end)
window:Connect(UserInputService.InputBegan, function(input, gameProcessedEvent)
if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
if input.KeyCode == Enum.KeyCode.Escape then
window:CloseSearch()
window:CloseConfigMenu()
window:_CloseDropdownPopup()
window:CloseConfigModal()
return
end
if gameProcessedEvent or window.ActiveKeybindCapture then return end
local focused = nil
pcall(function()
focused = UserInputService:GetFocusedTextBox()
end)
if focused then return end
local toggleKey = window:Get("menuToggleKey")
if toggleKey and input.KeyCode == toggleKey then
window:SetVisible(not window.Main.Visible)
end
end)
local dragButtons = { window.ConfigButton, window.SearchButton, window.MinimizeButton, window.CloseButton, window.PrevButton, window.NextButton }
local dragging = false
local dragStart = nil
local startPosition = nil
window:Connect(window.Header.InputBegan, function(input)
if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
local x = input.Position.X
for _, btn in ipairs(dragButtons) do
if x >= btn.AbsolutePosition.X - 4 and x <= btn.AbsolutePosition.X + btn.AbsoluteSize.X + 4 then
return
end
end
for _, tabButton in ipairs(window.TabButtons) do
if tabButton.Visible and x >= tabButton.AbsolutePosition.X - 4 and x <= tabButton.AbsolutePosition.X + tabButton.AbsoluteSize.X + 4 then
return
end
end
dragging = true
dragStart = input.Position
startPosition = window.Main.Position
end)
window:Connect(UserInputService.InputChanged, function(input)
if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
local delta = input.Position - dragStart
window.Main.Position = UDim2.new(
startPosition.X.Scale, startPosition.X.Offset + delta.X,
startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
)
end
end)
window:Connect(UserInputService.InputEnded, function(input)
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
local cyan = theme.Cyan
for i = 1, 10 do
make("Frame", {
Size = UDim2.new(0, 1, 1, 0),
Position = UDim2.fromScale(i / 11, 0),
BackgroundColor3 = Color3.fromRGB(58, 62, 74),
BackgroundTransparency = 0.55,
BorderSizePixel = 0,
}, canvas)
end
for i = 1, 12 do
make("Frame", {
Size = UDim2.new(1, 0, 0, 1),
Position = UDim2.fromScale(0, i / 13),
BackgroundColor3 = Color3.fromRGB(58, 62, 74),
BackgroundTransparency = 0.55,
BorderSizePixel = 0,
}, canvas)
end
local viewport = make("ViewportFrame", {
Name = "AvatarViewport",
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
Ambient = Color3.fromRGB(215, 215, 215),
LightColor = Color3.fromRGB(255, 246, 226),
ImageTransparency = 0,
}, canvas)
local worldModel = nil
pcall(function()
worldModel = Instance.new("WorldModel")
end)
if not worldModel then
worldModel = Instance.new("Model")
end
worldModel.Name = "AvatarWorld"
worldModel.Parent = viewport
local camera = make("Camera", {
Name = "PreviewCamera",
FieldOfView = 50,
}, viewport)
viewport.CurrentCamera = camera
local statusLabel = make("TextLabel", {
Name = "StatusLabel",
Size = UDim2.new(1, -40, 0, 28),
Position = UDim2.fromScale(0.5, 0.5),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Text = "等待角色加载...",
Font = Enum.Font.GothamBold,
TextSize = 14,
TextColor3 = theme.Muted,
Visible = false,
}, canvas)
local boxGroup, cornersGroup, skeletonGroup, healthGroup, nameLabel, distLabel, tagLabel
if flags ~= nil then
boxGroup = make("Frame", {
Name = "EspBoxGroup",
Size = UDim2.fromScale(0.44, 0.72),
Position = UDim2.fromScale(0.5, 0.51),
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, canvas)
cornersGroup = make("Frame", {
Name = "CornerBox",
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, boxGroup)
local function seg(size, pos, anchor)
return make("Frame", {
Size = size,
Position = pos,
AnchorPoint = anchor or Vector2.new(0, 0),
BackgroundColor3 = cyan,
BorderSizePixel = 0,
}, cornersGroup)
end
local L, T = UDim.new(0, 24), UDim.new(0, 2.5)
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
}, boxGroup)
make("Frame", { Size = UDim2.new(0, 2, 0.64, 0), Position = UDim2.fromScale(0.5, 0.48), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = cyan, BorderSizePixel = 0 }, skeletonGroup)
make("Frame", { Size = UDim2.new(0.56, 0, 0, 2), Position = UDim2.fromScale(0.5, 0.2), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = cyan, BorderSizePixel = 0 }, skeletonGroup)
make("Frame", { Size = UDim2.new(0, 2, 0.3, 0), Position = UDim2.fromScale(0.4, 0.82), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = 12, BackgroundColor3 = cyan, BorderSizePixel = 0 }, skeletonGroup)
make("Frame", { Size = UDim2.new(0, 2, 0.3, 0), Position = UDim2.fromScale(0.6, 0.82), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = -12, BackgroundColor3 = cyan, BorderSizePixel = 0 }, skeletonGroup)
healthGroup = make("Frame", {
Name = "HealthOverlay",
Size = UDim2.new(0, 14, 1, 0),
Position = UDim2.new(0, -8, 0, 0),
AnchorPoint = Vector2.new(1, 0),
BackgroundTransparency = 1,
BorderSizePixel = 0,
}, boxGroup)
make("Frame", {
Size = UDim2.new(0, 4, 1, 0),
Position = UDim2.new(1, 0, 0, 0),
AnchorPoint = Vector2.new(1, 0),
BackgroundColor3 = Color3.fromRGB(20, 24, 28),
BorderSizePixel = 0,
}, healthGroup)
make("Frame", {
Size = UDim2.new(0, 4, 0.92, 0),
Position = UDim2.new(1, 0, 1, 0),
AnchorPoint = Vector2.new(1, 1),
BackgroundColor3 = cyan,
BorderSizePixel = 0,
}, healthGroup)
nameLabel = make("TextLabel", {
Name = "NameLabel",
Size = UDim2.fromOffset(200, 22),
Position = UDim2.new(0.5, 0, 0, -10),
AnchorPoint = Vector2.new(0.5, 1),
BackgroundTransparency = 1,
Text = "本地角色",
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = cyan,
}, boxGroup)
distLabel = make("TextLabel", {
Name = "DistanceLabel",
Size = UDim2.fromOffset(200, 22),
Position = UDim2.new(0.5, 0, 1, 10),
AnchorPoint = Vector2.new(0.5, 0),
BackgroundTransparency = 1,
Text = "[ 克隆预览 ]",
Font = Enum.Font.GothamBold,
TextSize = 12,
TextColor3 = cyan,
}, boxGroup)
tagLabel = make("TextLabel", {
Name = "TagLabel",
Size = UDim2.fromOffset(200, 18),
Position = UDim2.new(0.5, 0, 1, -18),
AnchorPoint = Vector2.new(0.5, 1),
BackgroundTransparency = 1,
Text = options.TagText or "PLAYER",
Font = Enum.Font.GothamBold,
TextSize = 10,
TextColor3 = theme.Muted,
}, boxGroup)
end
local currentClone = nil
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
return false
end
local ok, clone = pcall(function()
return character:Clone()
end)
if not ok or not clone then
statusLabel.Text = "角色尚未就绪，稍后自动重试"
statusLabel.Visible = true
viewport.Visible = false
return false
end
stripUnsafe(clone)
pcall(function()
clone:PivotTo(CFrame.new(0, 0, 0))
end)
clone.Parent = worldModel
currentClone = clone
local center = Vector3.new(0, 0, 0)
local size = Vector3.new(4, 5.4, 2)
local okBox, boxCf, boxSize = pcall(function()
return clone:GetBoundingBox()
end)
if okBox and boxCf and boxSize then
center = boxCf.Position
size = boxSize
end
local fov = 50
camera.FieldOfView = fov
local distance = (size.Y / 0.74) / (2 * math.tan(math.rad(fov / 2)))
distance = clamp(distance, 4, 20)
local camPos = center + Vector3.new(0, 0, -distance)
pcall(function()
camera.CFrame = CFrame.lookAt(camPos, center)
end)
if nameLabel then
nameLabel.Text = tostring(player.Name or "本地角色")
end
viewport.Visible = true
statusLabel.Visible = false
return true
end
local refreshFlags = nil
if flags ~= nil then
refreshFlags = function()
local master = flags.Master ~= false
if boxGroup then boxGroup.Visible = true end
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
task.delay(0.8, function()
if not currentClone and not window.Destroyed then
refreshModel()
end
end)
local player = Players.LocalPlayer
if player and player.CharacterAdded then
window:Connect(player.CharacterAdded, function()
task.defer(function()
if not window.Destroyed then
task.delay(0.3, function()
if not window.Destroyed then refreshModel() end
end)
end
end)
end)
end
return {
Viewport = viewport,
WorldModel = worldModel,
Camera = camera,
BoxGroup = boxGroup,
RefreshModel = refreshModel,
RefreshFlags = refreshFlags,
GetClone = function()
return currentClone
end,
}
end
function AsterUI.Demo(options)
options = options or {}
local window = AsterUI.Create({
Name = options.Name or "Aster",
Width = options.Width or 820,
Height = options.Height or 620,
Theme = options.Theme,
ToggleKey = options.ToggleKey,
OnConfigChange = options.OnConfigChange,
})
local tab1 = window:Tab("视觉", { Icon = "eye" })
local espSection = tab1:Section("角色透视", { Side = "Left", Icon = "eye" })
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
local menuSection = tab1:Section("菜单设置", { Side = "Left", Icon = "sliders" })
menuSection:Keybind("菜单显隐快捷键", options.ToggleKey or Enum.KeyCode.RightShift, nil, { Key = "menuToggleKey" })
menuSection:Label("默认 RightShift 开关菜单；在文本框输入时不会误触。")
local previewObj = tab1:SetPreview("透视预览", function(canvas)
local data = buildAvatarPreview(window, canvas, flags, { TagText = "LOCAL PLAYER" })
refreshFlags = data.RefreshFlags
return data
end, { Icon = "eye" })
window.PreviewRef = {
Panel = previewObj.Panel,
Canvas = previewObj.Canvas,
Viewport = previewObj.PreviewData and previewObj.PreviewData.Viewport or nil,
RefreshModel = previewObj.Refresh,
Flags = flags,
PreviewData = previewObj.PreviewData,
}
local tab2 = window:Tab("示例页2", { Icon = "sliders" })
local ex1 = tab2:Section("示例分类一", { Side = "Left", Icon = "sliders" })
ex1:Toggle("示例开关A", true, nil, { Key = "exToggleA" })
ex1:Toggle("示例开关B", false, nil, { Key = "exToggleB" })
ex1:Slider("示例滑块", 0, 100, 40, nil, { Step = 1, Key = "exSlider" })
ex1:Button("示例按钮", function()
window:Notify("示例按钮回调")
end)
tab2:SetPreview("示例预览", function(canvas)
return buildAvatarPreview(window, canvas, nil)
end, { Icon = "eye" })
local tab3 = window:Tab("示例页3", { Icon = "gem" })
local ex2 = tab3:Section("示例分类二", { Side = "Left", Icon = "gem" })
ex2:Dropdown("示例下拉", { "选项A", "选项B", "选项C" }, "选项A", nil, { Key = "exDropdown" })
ex2:Keybind("示例按键", Enum.KeyCode.Q, nil, { Key = "exKeybind" })
ex2:TextBox("示例输入", "", nil, { Key = "exText", Placeholder = "输入示例文本" })
ex2:Slider("示例数值", 0, 10, 5, nil, { Step = 1, Key = "exNumber" })
tab3:SetPreview("示例预览", function(canvas)
return buildAvatarPreview(window, canvas, nil)
end, { Icon = "eye" })
local tab4 = window:Tab("示例页4", { Icon = "gem" })
tab4:Section("示例分类三", { Side = "Left", Icon = "gem" }):Button("示例按钮A", function()
window:Notify("示例页4")
end)
local tab5 = window:Tab("示例页5", { Icon = "gem" })
tab5:Section("示例分类四", { Side = "Left", Icon = "gem" }):Toggle("示例开关C", false, nil, { Key = "exToggleC" })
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
local cleanContainer = chooseContainer()
if cleanContainer then
for _, child in ipairs(cleanContainer:GetChildren()) do
if child:IsA("ScreenGui") and child.Name == "AsterNativeUI" then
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
AsterUI.Window = AsterUI.Demo({ Name = "Aster", Width = 820, Height = 620 })
AsterUI.Window:Notify("Aster 已加载 · " .. keyName(AsterUI.Window:Get("menuToggleKey")) .. " 显隐菜单")
end
return AsterUI
