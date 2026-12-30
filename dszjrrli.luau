-- Place 83200528182906 · Obs 1.13.2 · RightShift / F8 stop / End unload
-- Maintained sources: Place_83200528182906-analysis/practical/README.md
--[=[
MIT License

Copyright (c) 2025 deividcomsono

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

]=]
local function MakeLibrary(__mount, __scheduler, __canToggle, __capture)
local __private = {}
local function ObsEnvironment() return __private end
local ObsCloneRef = (cloneref or clonereference or function(instance: any)
    return instance
end)
local Players: Players = ObsCloneRef(game:GetService("Players"))
local RunService: RunService = ObsCloneRef(game:GetService("RunService"))
local SoundService: SoundService = ObsCloneRef(game:GetService("SoundService"))
local UserInputService: UserInputService = ObsCloneRef(game:GetService("UserInputService"))
local TextService: TextService = ObsCloneRef(game:GetService("TextService"))
local Teams: Teams = ObsCloneRef(game:GetService("Teams"))
local TweenService: TweenService = ObsCloneRef(game:GetService("TweenService"))

local ObsClipboard = setclipboard or nil
local ObsProtectGui = protectgui or (syn and syn.protect_gui) or function() end

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local Labels = {}
local Buttons = {}
local Toggles = {}
local Options = {}

local Library: {[string]: any} = {
    LocalPlayer = LocalPlayer,
    DevicePlatform = nil,
    IsMobile = false,

    ScreenGui = nil,

    ActiveTab = nil,
    Tabs = {},

    KeybindFrame = nil,
    KeybindContainer = nil,
    KeybindToggles = {},

    Notifications = {},

    ToggleKeybind = Enum.KeyCode.RightControl,
    TweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    NotifyTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    Toggled = false,
    Unloaded = false,

    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,

    NotifySide = "Right",
    ShowCustomCursor = true,
    ForceCheckbox = false,
    ShowToggleFrameInKeybinds = true,
    NotifyOnError = false,

    CantDragForced = false,

    Signals = {},
    UnloadSignals = {},

    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = 4,

    IsLightTheme = false,
    Scheme = {
        BackgroundColor = Color3.fromRGB(15, 15, 15),
        MainColor = Color3.fromRGB(25, 25, 25),
        AccentColor = Color3.fromRGB(125, 85, 255),
        OutlineColor = Color3.fromRGB(40, 40, 40),
        FontColor = Color3.new(1, 1, 1),
        Font = Font.fromEnum(Enum.Font.Code),

        Red = Color3.fromRGB(255, 50, 50),
        Dark = Color3.new(0, 0, 0),
        White = Color3.new(1, 1, 1),
    },

    Registry = {},
    DPIRegistry = {},
}

if __capture then __capture(Library) end

if RunService:IsStudio() then 
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.MinSize = Vector2.new(480, 240)
    else
        Library.IsMobile = false
        Library.MinSize = Vector2.new(480, 360)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)
    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    Library.MinSize = Library.IsMobile and Vector2.new(480, 240) or Vector2.new(480, 360)
end

local Templates = {
    --// UI \\-
    Frame = {
        BorderSizePixel = 0,
    },
    ImageLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    },
    ImageButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
    },
    ScrollingFrame = {
        BorderSizePixel = 0,
    },
    TextLabel = {
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextBox = {
        BorderSizePixel = 0,
        FontFace = "Font",
        PlaceholderColor3 = function()
            local H, S, V = Library.Scheme.FontColor:ToHSV()
            return Color3.fromHSV(H, S, V / 2)
        end,
        Text = "",
        TextColor3 = "FontColor",
    },
    UIListLayout = {
        SortOrder = Enum.SortOrder.LayoutOrder,
    },
    UIStroke = {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    },

    --// Library \\--
    Window = {
        Title = "No Title",
        Footer = "No Footer",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(720, 600),
        IconSize = UDim2.fromOffset(30, 30),
        AutoShow = true,
        Center = true,
        Resizable = true,
        CornerRadius = 4,
        NotifySide = "Right",
        ShowCustomCursor = true,
        Font = Enum.Font.Code,
        ToggleKeybind = Enum.KeyCode.RightControl,
        MobileButtonsSide = "Left",
    },
    Toggle = {
        Text = "Toggle",
        Default = false,

        Callback = function() end,
        Changed = function() end,

        Risky = false,
        Disabled = false,
        Visible = true,
    },
    Input = {
        Text = "Input",
        Default = "",
        Finished = false,
        Numeric = false,
        ClearTextOnFocus = true,
        Placeholder = "",
        AllowEmpty = true,
        EmptyReset = "---",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Slider = {
        Text = "Slider",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,

        Prefix = "",
        Suffix = "",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        Multi = false,
        MaxVisibleDropdownItems = 8,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },

    --// Addons \\-
    KeyPicker = {
        Text = "KeyPicker",
        Default = "None",
        Mode = "Toggle",
        Modes = { "Always", "Toggle", "Hold" },
        SyncToggleState = false,

        Callback = function() end,
        ChangedCallback = function() end,
        Changed = function() end,
        Clicked = function() end,
    },
    ColorPicker = {
        Default = Color3.new(1, 1, 1),

        Callback = function() end,
        Changed = function() end,
    },
}

local Places = {
    Bottom = { 0, 1 },
    Right = { 1, 0 },
}
local Sizes = {
    Left = { 0.5, 1 },
    Right = { 0.5, 1 },
}

--// Basic Functions \\--
local function ApplyDPIScale(Dimension, ExtraOffset)
    if typeof(Dimension) == "UDim" then
        return UDim.new(Dimension.Scale, Dimension.Offset * Library.DPIScale)
    end

    if ExtraOffset then
        return UDim2.new(
            Dimension.X.Scale,
            (Dimension.X.Offset * Library.DPIScale) + (ExtraOffset[1] * Library.DPIScale),
            Dimension.Y.Scale,
            (Dimension.Y.Offset * Library.DPIScale) + (ExtraOffset[2] * Library.DPIScale)
        )
    end

    return UDim2.new(
        Dimension.X.Scale,
        Dimension.X.Offset * Library.DPIScale,
        Dimension.Y.Scale,
        Dimension.Y.Offset * Library.DPIScale
    )
end
local function ApplyTextScale(TextSize)
    return TextSize * Library.DPIScale
end
local function WaitForEvent(Event, Timeout, Condition)
    local Bindable = Instance.new("BindableEvent")
    local Connection = Event:Once(__scheduler.owned(function(...)
        if not Condition or typeof(Condition) == "function" and Condition(...) then
            Bindable:Fire(true)
        else
            Bindable:Fire(false)
        end
    end, "fifo", "Obs:281"))
    __scheduler.delay(Timeout, function()
        Connection:Disconnect()
        Bindable:Fire(false)
    end)
    return __scheduler.await(Bindable.Event)
end
local function IsClickInput(Input: InputObject, IncludeM2: boolean?)
    return (
        Input.UserInputType == Enum.UserInputType.MouseButton1
            or IncludeM2 and Input.UserInputType == Enum.UserInputType.MouseButton2
            or Input.UserInputType == Enum.UserInputType.Touch
    ) and Input.UserInputState == Enum.UserInputState.Begin
end
local function IsHoverInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Input.UserInputState == Enum.UserInputState.Change
end
local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in pairs(Table) do
        Size += 1
    end

    return Size
end
local function StopTween(Tween: TweenBase)
    if not (Tween and Tween.PlaybackState == Enum.PlaybackState.Playing) then
        return
    end

    Tween:Cancel()
end
local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end

local function GetPlayers(ExcludeLocalPlayer: boolean?)
    local PlayerList = Players:GetPlayers()

    if ExcludeLocalPlayer then
        local Idx = table.find(PlayerList, LocalPlayer)
        if Idx then
            table.remove(PlayerList, Idx)
        end
    end

    table.sort(PlayerList, function(Player1, Player2)
        return Player1.Name:lower() < Player2.Name:lower()
    end)

    return PlayerList
end
local function GetTeams()
    local TeamList = Teams:GetTeams()

    table.sort(TeamList, function(Team1, Team2)
        return Team1.Name:lower() < Team2.Name:lower()
    end)

    return TeamList
end

function Library:UpdateKeybindFrame()
    if not Library.KeybindFrame then
        return
    end

    local XSize = 0
    for _, KeybindToggle in pairs(Library.KeybindToggles) do
        if not KeybindToggle.Holder.Visible then
            continue
        end

        local FullSize = KeybindToggle.Label.Size.X.Offset + KeybindToggle.Label.Position.X.Offset
        if FullSize > XSize then
            XSize = FullSize
        end
    end

    Library.KeybindFrame.Size = UDim2.fromOffset(XSize + 18 * Library.DPIScale, 0)
end

function Library:AddToRegistry(Object, Properties)
    Library.Registry[Object] = Properties
end

function Library:RemoveFromRegistry(Object)
    Library.Registry[Object] = nil
end

function Library:UpdateColorsUsingRegistry()
    for Object, Properties in pairs(Library.Registry) do
        for Property, ColorIdx in pairs(Properties) do
            if typeof(ColorIdx) == "string" then
                Object[Property] = Library.Scheme[ColorIdx]
            elseif typeof(ColorIdx) == "function" then
                Object[Property] = ColorIdx()
            end
        end
    end
end

function Library:UpdateDPI(Object, Properties)
    if not Library.DPIRegistry[Object] then
        return
    end

    for Property, Value in pairs(Properties) do
        Library.DPIRegistry[Object][Property] = Value and Value or nil
    end
end

function Library:SetDPIScale(DPIScale: number)
    Library.DPIScale = DPIScale / 100
    Library.MinSize *= Library.DPIScale

    for Object, Properties in pairs(Library.DPIRegistry) do
        for Property, Value in pairs(Properties) do
            if Property == "DPIExclude" or Property == "DPIOffset" then
                continue
            elseif Property == "TextSize" then
                Object[Property] = ApplyTextScale(Value)
            else
                Object[Property] = ApplyDPIScale(Value, Properties["DPIOffset"][Property])
            end
        end
    end

    for _, Tab in pairs(Library.Tabs) do
        if Tab.IsKeyTab then
            continue
        end

        Tab:Resize(true)
        for _, Groupbox in pairs(Tab.Groupboxes) do
            Groupbox:Resize()
        end
        for _, Tabbox in pairs(Tab.Tabboxes) do
            for _, SubTab in pairs(Tabbox.Tabs) do
                SubTab:Resize()
            end
        end
    end

    for _, Option in pairs(Options) do
        if Option.Type == "Dropdown" then
            Option:RecalculateListSize()
        elseif Option.Type == "KeyPicker" then
            Option:Update()
        end
    end

    Library:UpdateKeybindFrame()
    for _, Notification in pairs(Library.Notifications) do
        Notification:Resize()
    end
end

function Library:GiveSignal(Connection: RBXScriptConnection)
    table.insert(Library.Signals, Connection)
    return Connection
end

local __icons = {
    ["check"] = {Url="rbxassetid://136111683851629", ImageRectSize=Vector2.new(24, 24), ImageRectOffset=Vector2.new(175, 450)},
    ["chevron-up"] = {Url="rbxassetid://136111683851629", ImageRectSize=Vector2.new(24, 24), ImageRectOffset=Vector2.new(500, 150)},
    ["move-diagonal-2"] = {Url="rbxassetid://136111683851629", ImageRectSize=Vector2.new(24, 24), ImageRectOffset=Vector2.new(300, 900)},
    ["key"] = {Url="rbxassetid://136111683851629", ImageRectSize=Vector2.new(24, 24), ImageRectOffset=Vector2.new(775, 275)},
    ["search"] = {Url="rbxassetid://136111683851629", ImageRectSize=Vector2.new(24, 24), ImageRectOffset=Vector2.new(650, 825)},
    ["move"] = {Url="rbxassetid://136111683851629", ImageRectSize=Vector2.new(24, 24), ImageRectOffset=Vector2.new(775, 450)},
}
local FetchIcons, Icons = true, {GetAsset=function(name) return __icons[name] end}
function Library:GetIcon(IconName: string)
    if not FetchIcons then
        return
    end
    local Success, Icon = pcall(Icons.GetAsset, IconName)
    if not Success then
        return
    end
    return Icon
end

function Library:Validate(Table: { [string]: any }, Template: { [string]: any }): { [string]: any }
    if typeof(Table) ~= "table" then
        return Template
    end

    for k, v in pairs(Template) do
        if typeof(v) == "table" then
            Table[k] = Library:Validate(Table[k], v)
        elseif Table[k] == nil then
            Table[k] = v
        end
    end

    return Table
end

--// Creator Functions \\--
local function FillInstance(Table: { [string]: any }, Object: GuiObject)
    local ThemeProperties = Library.Registry[Object] or {}
    local DPIProperties = Library.DPIRegistry[Object] or {}

    local DPIExclude = DPIProperties["DPIExclude"] or Table["DPIExclude"] or {}
    local DPIOffset = DPIProperties["DPIOffset"] or Table["DPIOffset"] or {}

    for k, v in pairs(Table) do
        if k == "DPIExclude" or k == "DPIOffset" then
            continue
        elseif ThemeProperties[k] then
            ThemeProperties[k] = nil
        elseif Library.Scheme[v] or typeof(v) == "function" then
            ThemeProperties[k] = v
            Object[k] = Library.Scheme[v] or v()
            continue
        end

        if not DPIExclude[k] then
            if k == "Position" or k == "Size" or k:match("Padding") then
                DPIProperties[k] = v
                v = ApplyDPIScale(v, DPIOffset[k])
            elseif k == "TextSize" then
                DPIProperties[k] = v
                v = ApplyTextScale(v)
            end
        end

        Object[k] = v
    end

    if GetTableSize(ThemeProperties) > 0 then
        Library.Registry[Object] = ThemeProperties
    end
    if GetTableSize(DPIProperties) > 0 then
        DPIProperties["DPIExclude"] = DPIExclude
        DPIProperties["DPIOffset"] = DPIOffset
        Library.DPIRegistry[Object] = DPIProperties
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    local Object = Instance.new(ClassName)

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], Object)
    end
    FillInstance(Properties, Object)

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            Object.ZIndex = Properties.Parent.ZIndex
        end)
    end

    return Object
end

--// Main Instances \\-
local function ParentUI(UI: Instance)
    pcall(ObsProtectGui, UI)
    __mount(UI)
end

local ScreenGui = New("ScreenGui", {
    Name = "Place83200528182906_Obs",
    DisplayOrder = 999,
    ResetOnSpawn = false,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui
ScreenGui.DescendantRemoving:Connect(__scheduler.owned(function(Object)
    Library:RemoveFromRegistry(Object)
    Library.DPIRegistry[Object] = nil
end, "fifo", "Obs:560"))

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})

--// Cursor
local Cursor
do
    Cursor = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "White",
        Size = UDim2.fromOffset(9, 1),
        Visible = false,
        ZIndex = 999,
        Parent = ScreenGui,
    })
    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "Dark",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 2, 1, 2),
        ZIndex = 998,
        Parent = Cursor,
    })

    local CursorV = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "White",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(1, 9),
        Parent = Cursor,
    })
    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "Dark",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 2, 1, 2),
        ZIndex = 998,
        Parent = CursorV,
    })
end

--// Notification
local NotificationArea
local NotificationList
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 0, 6),
        Size = UDim2.new(0, 300, 1, -6),
        Parent = ScreenGui,
    })
    NotificationList = New("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 6),
        Parent = NotificationArea,
    })
end

--// Lib Functions \\--
function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * (Library.IsLightTheme and -4 or 2)
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetDarkerColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 2)
end

function Library:GetKeyString(KeyCode: EnumItem)
    if KeyCode:IsA("KeyCode") and KeyCode.Value > 33 and KeyCode.Value < 127 then
        return string.char(KeyCode.Value)
    end

    return KeyCode.Name
end

function Library:GetTextBounds(Text: string, FontFace: Font, Size: number, Width: number?): (number, number)
    local Params = Instance.new("GetTextBoundsParams")
    Params.Text = Text
    Params.RichText = true
    Params.Font = FontFace
    Params.Size = Size
    Params.Width = Width or workspace.CurrentCamera.ViewportSize.X - 32

    local ok, Bounds = pcall(__scheduler.call, function() return TextService:GetTextBoundsAsync(Params) end)
    Params:Destroy()
    if not ok then error(Bounds, 0) end
    return Bounds.X, Bounds.Y
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    local Success, Response = pcall(Func, ...)
    if Success then
        return Response
    end

    local Traceback = debug.traceback():gsub("\n", " ")
    local _, i = Traceback:find(":%d+ ")
    Traceback = Traceback:sub(i + 1):gsub(" :", ":")

    __scheduler.defer(error, Response .. " - " .. Traceback)
    if Library.NotifyOnError then
        Library:Notify(Response)
    end
    return
end

function Library:MakeDraggable(UI: GuiObject, DragFrame: GuiObject, IgnoreToggled: boolean?, IsMainWindow: boolean?)
    local StartPos
    local FramePos
    local Dragging = false
    local Changed
    DragFrame.InputBegan:Connect(__scheduler.owned(function(Input: InputObject)
        if not IsClickInput(Input) or IsMainWindow and Library.CantDragForced then
            return
        end

        StartPos = Input.Position
        FramePos = UI.Position
        Dragging = true

        Changed = Input.Changed:Connect(__scheduler.owned(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end, "fifo", "Obs:709"))
    end, "fifo", "Obs:700"))
    Library:GiveSignal(UserInputService.InputChanged:Connect(__scheduler.owned(function(Input: InputObject)
        if
            (not IgnoreToggled and not Library.Toggled)
            or (IsMainWindow and Library.CantDragForced)
            or not (ScreenGui and ScreenGui.Parent)
        then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            UI.Position =
                UDim2.new(FramePos.X.Scale, FramePos.X.Offset + Delta.X, FramePos.Y.Scale, FramePos.Y.Offset + Delta.Y)
        end
    end, "latest", "Obs:721")))
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?)
    local StartPos
    local FrameSize
    local Dragging = false
    local Changed
    DragFrame.InputBegan:Connect(__scheduler.owned(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        StartPos = Input.Position
        FrameSize = UI.Size
        Dragging = true

        Changed = Input.Changed:Connect(__scheduler.owned(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end, "fifo", "Obs:758"))
    end, "fifo", "Obs:749"))
    Library:GiveSignal(UserInputService.InputChanged:Connect(__scheduler.owned(function(Input: InputObject)
        if not UI.Visible or not (ScreenGui and ScreenGui.Parent) then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, Library.MinSize.X, math.huge),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, Library.MinSize.Y, math.huge)
            )
            if Callback then
                Library:SafeCallback(Callback)
            end
        end
    end, "latest", "Obs:770")))
end

function Library:MakeCover(Holder: GuiObject, Place: string)
    local Pos = Places[Place] or { 0, 0 }
    local Size = Sizes[Place] or { 1, 0.5 }

    local Cover = New("Frame", {
        AnchorPoint = Vector2.new(Pos[1], Pos[2]),
        BackgroundColor3 = Holder.BackgroundColor3,
        Position = UDim2.fromScale(Pos[1], Pos[2]),
        Size = UDim2.fromScale(Size[1], Size[2]),
        Parent = Holder,
    })

    return Cover
end

function Library:MakeLine(Frame: GuiObject, Info)
    local Line = New("Frame", {
        AnchorPoint = Info.AnchorPoint or Vector2.zero,
        BackgroundColor3 = "OutlineColor",
        Position = Info.Position,
        Size = Info.Size,
        Parent = Frame,
    })

    return Line
end

function Library:MakeOutline(Frame: GuiObject, Corner: number?, ZIndex: number?)
    local Holder = New("Frame", {
        BackgroundColor3 = "Dark",
        Position = UDim2.fromOffset(-2, -2),
        Size = UDim2.new(1, 4, 1, 4),
        ZIndex = ZIndex,
        Parent = Frame,
    })

    local Outline = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = ZIndex,
        Parent = Holder,
    })

    if Corner and Corner > 0 then
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner + 1),
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner),
            Parent = Outline,
        })
    end

    return Holder
end

function Library:AddDraggableButton(Text: string, Func)
    local Table = {}

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = 16,
        ZIndex = 10,
        Parent = ScreenGui,

        DPIExclude = {
            Position = true,
        },
    })
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius - 1),
        Parent = Button,
    })
    Library:MakeOutline(Button, Library.CornerRadius, 9)

    Table.Button = Button
    Button.MouseButton1Click:Connect(__scheduler.owned(function()
        Library:SafeCallback(Func, Table)
    end, "fifo", "Obs:875"))
    Library:MakeDraggable(Button, Button, true)

    function Table:SetText(NewText: string)
        local X, Y = Library:GetTextBounds(NewText, Library.Scheme.Font, 16)

        Button.Text = NewText
        Button.Size = UDim2.fromOffset(X * Library.DPIScale * 2, Y * Library.DPIScale * 2)
        Library:UpdateDPI(Button, {
            Size = UDim2.fromOffset(X * 2, Y * 2),
        })
    end
    Table:SetText(Text)

    return Table
end

function Library:AddDraggableMenu(Name: string)
    local Background = Library:MakeOutline(ScreenGui, Library.CornerRadius, 10)
    Background.AutomaticSize = Enum.AutomaticSize.Y
    Background.Position = UDim2.fromOffset(6, 6)
    Background.Size = UDim2.fromOffset(0, 0)
    Library:UpdateDPI(Background, {
        Position = false,
        Size = false,
    })

    local Holder = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(2, 2),
        Size = UDim2.new(1, -4, 1, -4),
        Parent = Background,
    })
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius - 1),
        Parent = Holder,
    })
    Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = Name,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = Label,
    })

    local Container = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.new(1, 0, 1, -35),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 7),
        Parent = Container,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 7),
        Parent = Container,
    })

    Library:MakeDraggable(Background, Label, true)
    return Background, Container
end

--// Context Menu \\--
local CurrentMenu
function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?
)
    local Menu
    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = List == 2 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "BackgroundColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and Size() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 10,
            Parent = ScreenGui,

            DPIExclude = {
                Position = true,
            },
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Size = typeof(Size) == "function" and Size() or Size,
            Visible = false,
            ZIndex = 10,
            Parent = ScreenGui,

            DPIExclude = {
                Position = true,
            },
        })
    end

    local Table = {
        Active = false,
        Holder = Holder,
        Menu = Menu,
        List = nil,
        Signal = nil,

        Size = Size,
    }

    if List then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    function Table:Open()
        if CurrentMenu == Table then
            return
        elseif CurrentMenu then
            CurrentMenu:Close()
        end

        CurrentMenu = Table
        Table.Active = true

        if typeof(Offset) == "function" then
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset()[2])
            )
        else
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset[2])
            )
        end
        if typeof(Table.Size) == "function" then
            Menu.Size = Table.Size()
        else
            Menu.Size = ApplyDPIScale(Table.Size)
        end
        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        Menu.Visible = true

        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(__scheduler.owned(function()
            if typeof(Offset) == "function" then
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset()[2])
                )
            else
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset[2])
                )
            end
        end, "latest", "Obs:1050"))
    end

    function Table:Close()
        if CurrentMenu ~= Table then
            return
        end
        Menu.Visible = false

        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end
        Table.Active = false
        CurrentMenu = nil
        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end
    end

    function Table:Toggle()
        if Table.Active then
            Table:Close()
        else
            Table:Open()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size
        Menu.Size = typeof(Size) == "function" and Size() or Size
    end

    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(__scheduler.owned(function(Input: InputObject)
    if IsClickInput(Input, true) then
        local Location = Input.Position

        if
            CurrentMenu
            and not (
                Library:MouseIsOverFrame(CurrentMenu.Menu, Location)
                    or Library:MouseIsOverFrame(CurrentMenu.Holder, Location)
            )
        then
            CurrentMenu:Close()
        end
    end
end, "fifo", "Obs:1098")))

--// Tooltip \\--
local TooltipLabel = New("TextLabel", {
    BackgroundColor3 = "BackgroundColor",
    BorderColor3 = "OutlineColor",
    BorderSizePixel = 1,
    TextSize = 14,
    TextWrapped = true,
    Visible = false,
    ZIndex = 20,
    Parent = ScreenGui,
})
TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(__scheduler.owned(function()
    local X, Y = Library:GetTextBounds(
        TooltipLabel.Text,
        TooltipLabel.FontFace,
        TooltipLabel.TextSize,
        workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 4
    )

    TooltipLabel.Size = UDim2.fromOffset(X + 8 * Library.DPIScale, Y + 4 * Library.DPIScale)
    Library:UpdateDPI(TooltipLabel, {
        Size = UDim2.fromOffset(X, Y),
        DPIOffset = {
            Size = { 8, 4 },
        },
    })
end, "latest", "Obs:1125"))

local CurrentHoverInstance
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject)
    local TooltipTable = {
        Disabled = false,
        Hovering = false,
        Signals = {},
    }

    local function DoHover()
        if
            CurrentHoverInstance == HoverInstance
            or (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        TooltipLabel.Visible = true

        while
            Library.Toggled
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            TooltipLabel.Position = UDim2.fromOffset(
                Mouse.X + (Library.ShowCustomCursor and 8 or 14),
                Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
            )

            __scheduler.await(RunService.RenderStepped)
        end

        TooltipLabel.Visible = false
        CurrentHoverInstance = nil
    end

    table.insert(TooltipTable.Signals, HoverInstance.MouseEnter:Connect(__scheduler.owned(DoHover, "fifo", "Obs:1181")))
    table.insert(TooltipTable.Signals, HoverInstance.MouseMoved:Connect(__scheduler.owned(DoHover, "latest", "Obs:1182")))
    table.insert(
        TooltipTable.Signals,
        HoverInstance.MouseLeave:Connect(__scheduler.owned(function()
            if CurrentHoverInstance ~= HoverInstance then
                return
            end

            TooltipLabel.Visible = false
            CurrentHoverInstance = nil
        end, "fifo", "Obs:1185"))
    )

    function TooltipTable:Destroy()
        for Index = #TooltipTable.Signals, 1, -1 do
            local Connection = table.remove(TooltipTable.Signals, Index)
            Connection:Disconnect()
        end

        if CurrentHoverInstance == HoverInstance then
            TooltipLabel.Visible = false
            CurrentHoverInstance = nil
        end
    end

    return TooltipTable
end

function Library:OnUnload(Callback)
    table.insert(Library.UnloadSignals, Callback)
end

function Library:Unload()
    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)
        Connection:Disconnect()
    end

    for _, Callback in pairs(Library.UnloadSignals) do
        Library:SafeCallback(Callback)
    end

    Library.Unloaded = true
    ScreenGui:Destroy()
    ObsEnvironment().Library = nil
end

local CheckIcon = Library:GetIcon("check")
local ArrowIcon = Library:GetIcon("chevron-up")
local ResizeIcon = Library:GetIcon("move-diagonal-2")
local KeyIcon = Library:GetIcon("key")

local BaseAddons = {}
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local KeyPicker: {[string]: any} = {
            Text = Info.Text,
            Value = Info.Default,
            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            Clicked = Info.Clicked,

            Type = "KeyPicker",
        }

        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle" }
            Info.Mode = "Toggle"
        end

        local Picker = New("TextButton", {
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Size = UDim2.fromOffset(18, 18),
            Text = KeyPicker.Value,
            TextSize = 14,
            Parent = ToggleLabel,
        })

        local KeybindsToggle = {
            Normal = KeyPicker.Mode ~= "Toggle",
        }
        do
            local Holder = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = not Info.NoUI,
                Parent = Library.KeybindContainer,
            })

            local Label = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = Holder,

                DPIExclude = {
                    Size = true,
                },
            })

            local Checkbox = New("Frame", {
                BackgroundColor3 = "MainColor",
                Size = UDim2.fromOffset(14, 14),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Holder,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Checkbox,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckImage = New("ImageLabel", {
                Image = CheckIcon and CheckIcon.Url or "",
                ImageColor3 = "FontColor",
                ImageRectOffset = CheckIcon and CheckIcon.ImageRectOffset or Vector2.zero,
                ImageRectSize = CheckIcon and CheckIcon.ImageRectSize or Vector2.zero,
                ImageTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })

            function KeybindsToggle:Display(State)
                Label.TextTransparency = State and 0 or 0.5
                CheckImage.ImageTransparency = State and 0 or 1
            end

            function KeybindsToggle:SetText(Text)
                local X = Library:GetTextBounds(Text, Label.FontFace, Label.TextSize)
                Label.Text = Text
                Label.Size = UDim2.new(0, X, 1, 0)
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                Holder.Active = not Normal
                Label.Position = Normal and UDim2.fromOffset(0, 0) or UDim2.fromOffset(22 * Library.DPIScale, 0)
                Checkbox.Visible = not Normal
            end

            Holder.MouseButton1Click:Connect(__scheduler.owned(function()
                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
            end, "fifo", "Obs:1348"))

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
            KeybindsToggle.Loaded = true
            table.insert(Library.KeybindToggles, KeybindsToggle)
        end

        local MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1)
        KeyPicker.Menu = MenuTable

        local ModeButtons = {}
        for _, Mode in pairs(Info.Modes) do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 21),
                Text = Mode,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            function ModeButton:Select()
                for _, Button in pairs(ModeButtons) do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Button.BackgroundTransparency = 0
                Button.TextTransparency = 0

                MenuTable:Close()
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                Button.BackgroundTransparency = 1
                Button.TextTransparency = 0.5
            end

            Button.MouseButton1Click:Connect(__scheduler.owned(function()
                ModeButton:Select()
            end, "fifo", "Obs:1403"))

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        function KeyPicker:Display()
            if Library.Unloaded then 
                return 
            end

            local X, Y =
                Library:GetTextBounds(KeyPicker.Value, Picker.FontFace, Picker.TextSize, ToggleLabel.AbsoluteSize.X)
            Picker.Text = KeyPicker.Value
            Picker.Size = UDim2.fromOffset(X + 9 * Library.DPIScale, Y + 4 * Library.DPIScale)
        end

        function KeyPicker:Update()
            KeyPicker:Display()

            if Info.NoUI then
                return
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeybindsToggle.Loaded then
                if ShowToggle then
                    KeybindsToggle:SetNormal(false)
                else
                    KeybindsToggle:SetNormal(true)
                end

                KeybindsToggle:SetText(("[%s] %s (%s)"):format(KeyPicker.Value, KeyPicker.Text, KeyPicker.Mode))
                KeybindsToggle:SetVisibility(true)
                KeybindsToggle:Display(State)
            end

            Library:UpdateKeybindFrame()
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                local Key = KeyPicker.Value
                if Key == "None" then
                    return false
                end

                if Key == "MB1" or Key == "MB2" then
                    return Key == "MB1" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                        or Key == "MB2" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
                end

                return UserInputService:IsKeyDown(Enum.KeyCode[KeyPicker.Value])
                    and not UserInputService:GetFocusedTextBox()
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:OnChanged(Func)
            KeyPicker.Changed = Func
        end

        function KeyPicker:OnClick(Func)
            KeyPicker.Clicked = Func
        end

        function KeyPicker:DoClick()
            if ParentObj.Type == "Toggle" and KeyPicker.SyncToggleState then
                ParentObj:SetValue(KeyPicker.Toggled)
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Changed, KeyPicker.Toggled)
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode = Data[1], Data[2]

            KeyPicker.Value = Key
            if ModeButtons[Mode] then
                ModeButtons[Mode]:Select()
            end

            KeyPicker:Update()
        end

        function KeyPicker:SetText(Text)
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()
        end

        local Picking = false
        Picker.MouseButton1Click:Connect(__scheduler.owned(function()
            if Picking then
                return
            end

            Picking = true

            Picker.Text = "..."
            Picker.Size = UDim2.fromOffset(29 * Library.DPIScale, 18 * Library.DPIScale)

            local Input = __scheduler.await(UserInputService.InputBegan)
            local Key = "Unknown"

            if Input.UserInputType == Enum.UserInputType.Keyboard then
                Key = Input.KeyCode == Enum.KeyCode.Escape and "None" or Input.KeyCode.Name
            elseif Input.UserInputType == Enum.UserInputType.MouseButton1 then
                Key = "MB1"
            elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
                Key = "MB2"
            end

            KeyPicker.Value = Key
            KeyPicker:Update()

            Library:SafeCallback(
                KeyPicker.ChangedCallback,
                Input.KeyCode == Enum.KeyCode.Unknown and Input.UserInputType or Input.KeyCode
            )
            Library:SafeCallback(
                KeyPicker.Changed,
                Input.KeyCode == Enum.KeyCode.Unknown and Input.UserInputType or Input.KeyCode
            )

            __scheduler.await(RunService.RenderStepped)
            Picking = false
        end, "fifo", "Obs:1510"))
        Picker.MouseButton2Click:Connect(__scheduler.owned(MenuTable.Toggle, "fifo", "Obs:1546"))

        Library:GiveSignal(UserInputService.InputBegan:Connect(__scheduler.owned(function(Input: InputObject)
            if
                KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or UserInputService:GetFocusedTextBox()
            then
                return
            end

            if KeyPicker.Mode == "Toggle" then
                local Key = KeyPicker.Value

                if Key == "MB1" or Key == "MB2" then
                    if
                        Key == "MB1" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
                        or Key == "MB2" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
                    then
                        KeyPicker.Toggled = not KeyPicker.Toggled
                        KeyPicker:DoClick()
                    end
                elseif Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Key then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                end
            end

            KeyPicker:Update()
        end, "fifo", "Obs:1548")))

        Library:GiveSignal(UserInputService.InputEnded:Connect(__scheduler.owned(function()
            if
                KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or UserInputService:GetFocusedTextBox()
            then
                return
            end

            KeyPicker:Update()
        end, "fifo", "Obs:1579")))

        KeyPicker:Update()

        if ParentObj.Addons then
            table.insert(ParentObj.Addons, KeyPicker)
        end

        Options[Idx] = KeyPicker

        return self
    end

    local HueSequenceTable = {}
    for Hue = 0, 1, 0.1 do
        table.insert(HueSequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
    end
    function Funcs:AddColorPicker(Idx, Info)
        Info = Library:Validate(Info, Templates.ColorPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local ColorPicker: {[string]: any} = {
            Value = Info.Default,
            Transparency = Info.Transparency or 0,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Type = "ColorPicker",
        }
        ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = ColorPicker.Value:ToHSV()

        local Holder = New("TextButton", {
            BackgroundColor3 = ColorPicker.Value,
            BorderColor3 = Library:GetDarkerColor(ColorPicker.Value),
            BorderSizePixel = 1,
            Size = UDim2.fromOffset(18, 18),
            Text = "",
            Parent = ToggleLabel,
        })

        local HolderTransparency = New("ImageLabel", {
            Image = "rbxassetid://139785960036434",
            ImageTransparency = (1 - ColorPicker.Transparency),
            ScaleType = Enum.ScaleType.Tile,
            Size = UDim2.fromScale(1, 1),
            TileSize = UDim2.fromOffset(9, 9),
            Parent = Holder,
        })

        --// Color Menu \\--
        local ColorMenu = Library:AddContextMenu(
            Holder,
            UDim2.fromOffset(Info.Transparency and 256 or 234, 0),
            function()
                return { 0.5, Holder.AbsoluteSize.Y + 1.5 }
            end,
            1
        )
        ColorMenu.List.Padding = UDim.new(0, 8)
        ColorPicker.ColorMenu = ColorMenu

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 6),
            Parent = ColorMenu.Menu,
        })

        if typeof(Info.Title) == "string" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 8),
                Text = Info.Title,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ColorMenu.Menu,
            })
        end

        local ColorHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 200),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            Parent = ColorHolder,
        })

        --// Sat Map
        local SatVipMap = New("ImageButton", {
            BackgroundColor3 = ColorPicker.Value,
            Image = "rbxassetid://4155801252",
            Size = UDim2.fromOffset(200, 200),
            Parent = ColorHolder,
        })

        local SatVibCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "White",
            Size = UDim2.fromOffset(6, 6),
            Parent = SatVipMap,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = SatVibCursor,
        })
        New("UIStroke", {
            Color = "Dark",
            Parent = SatVibCursor,
        })

        --// Hue
        local HueSelector = New("TextButton", {
            Size = UDim2.fromOffset(16, 200),
            Text = "",
            Parent = ColorHolder,
        })
        New("UIGradient", {
            Color = ColorSequence.new(HueSequenceTable),
            Rotation = 90,
            Parent = HueSelector,
        })

        local HueCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "White",
            BorderColor3 = "Dark",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            Size = UDim2.new(1, 2, 0, 1),
            Parent = HueSelector,
        })

        --// Alpha
        local TransparencySelector, TransparencyColor, TransparencyCursor
        if Info.Transparency then
            TransparencySelector = New("ImageButton", {
                Image = "rbxassetid://139785960036434",
                ScaleType = Enum.ScaleType.Tile,
                Size = UDim2.fromOffset(16, 200),
                TileSize = UDim2.fromOffset(8, 8),
                Parent = ColorHolder,
            })

            TransparencyColor = New("Frame", {
                BackgroundColor3 = ColorPicker.Value,
                Size = UDim2.fromScale(1, 1),
                Parent = TransparencySelector,
            })
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = TransparencyColor,
            })

            TransparencyCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "White",
                BorderColor3 = "Dark",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                Size = UDim2.new(1, 2, 0, 1),
                Parent = TransparencySelector,
            })
        end

        local InfoHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = InfoHolder,
        })

        local HueBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "#??????",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local RgbBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "?, ?, ?",
            TextSize = 14,
            Parent = InfoHolder,
        })

        --// Context Menu \\--
        local ContextMenu = Library:AddContextMenu(Holder, UDim2.fromOffset(93, 0), function()
            return { Holder.AbsoluteSize.X + 1.5, 0.5 }
        end, 1)
        ColorPicker.ContextMenu = ContextMenu
        do
            local function CreateButton(Text, Func)
                local Button = New("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = Text,
                    TextSize = 14,
                    Parent = ContextMenu.Menu,
                })

                Button.MouseButton1Click:Connect(__scheduler.owned(function()
                    Library:SafeCallback(Func)
                    ContextMenu:Close()
                end, "fifo", "Obs:1814"))
            end

            CreateButton("Copy color", function()
                Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
            end)

            CreateButton("Paste color", function()
                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
            end)

            if ObsClipboard then
                CreateButton("Copy Hex", function()
                    ObsClipboard(tostring(ColorPicker.Value:ToHex()))
                end)
                CreateButton("Copy RGB", function()
                    ObsClipboard(table.concat({
                        math.floor(ColorPicker.Value.R * 255),
                        math.floor(ColorPicker.Value.G * 255),
                        math.floor(ColorPicker.Value.B * 255),
                    }, ", "))
                end)
            end
        end

        --// End \\--

        function ColorPicker:SetHSVFromRGB(Color)
            ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
        end

        function ColorPicker:Display()
            if Library.Unloaded then 
                return 
            end

            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)

            Holder.BackgroundColor3 = ColorPicker.Value
            Holder.BorderColor3 = Library:GetDarkerColor(ColorPicker.Value)
            HolderTransparency.ImageTransparency = (1 - ColorPicker.Transparency)

            SatVipMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)
            if TransparencyColor then
                TransparencyColor.BackgroundColor3 = ColorPicker.Value
            end

            SatVibCursor.Position = UDim2.fromScale(ColorPicker.Sat, 1 - ColorPicker.Vib)
            HueCursor.Position = UDim2.fromScale(0.5, ColorPicker.Hue)
            if TransparencyCursor then
                TransparencyCursor.Position = UDim2.fromScale(0.5, ColorPicker.Transparency)
            end

            HueBox.Text = "#" .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255),
            }, ", ")
        end

        function ColorPicker:Update()
            ColorPicker:Display()

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value)
        end

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func
        end

        function ColorPicker:SetValue(HSV, Transparency)
            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])

            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Display()
        end

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Display()
        end

        Holder.MouseButton1Click:Connect(__scheduler.owned(ColorMenu.Toggle, "fifo", "Obs:1903"))
        Holder.MouseButton2Click:Connect(__scheduler.owned(ContextMenu.Toggle, "fifo", "Obs:1904"))

        SatVipMap.MouseButton1Down:Connect(__scheduler.owned(function()
            while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1 or Enum.UserInputType.Touch) do
                local MinX = SatVipMap.AbsolutePosition.X
                local MaxX = MinX + SatVipMap.AbsoluteSize.X
                local LocationX = math.clamp(Mouse.X, MinX, MaxX)

                local MinY = SatVipMap.AbsolutePosition.Y
                local MaxY = MinY + SatVipMap.AbsoluteSize.Y
                local LocationY = math.clamp(Mouse.Y, MinY, MaxY)

                local OldSat = ColorPicker.Sat
                local OldVib = ColorPicker.Vib
                ColorPicker.Sat = (LocationX - MinX) / (MaxX - MinX)
                ColorPicker.Vib = 1 - ((LocationY - MinY) / (MaxY - MinY))

                if ColorPicker.Sat ~= OldSat or ColorPicker.Vib ~= OldVib then
                    ColorPicker:Update()
                end

                __scheduler.await(RunService.RenderStepped)
            end
        end, "fifo", "Obs:1906"))
        HueSelector.MouseButton1Down:Connect(__scheduler.owned(function()
            while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1 or Enum.UserInputType.Touch) do
                local Min = HueSelector.AbsolutePosition.Y
                local Max = Min + HueSelector.AbsoluteSize.Y
                local Location = math.clamp(Mouse.Y, Min, Max)

                local OldHue = ColorPicker.Hue
                ColorPicker.Hue = (Location - Min) / (Max - Min)

                if ColorPicker.Hue ~= OldHue then
                    ColorPicker:Update()
                end

                __scheduler.await(RunService.RenderStepped)
            end
        end, "fifo", "Obs:1928"))
        if TransparencySelector then
            TransparencySelector.MouseButton1Down:Connect(__scheduler.owned(function()
                while
                    UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1 or Enum.UserInputType.Touch)
                do
                    local Min = TransparencySelector.AbsolutePosition.Y
                    local Max = TransparencySelector.AbsolutePosition.Y + TransparencySelector.AbsoluteSize.Y
                    local Location = math.clamp(Mouse.Y, Min, Max)

                    local OldTransparency = ColorPicker.Transparency
                    ColorPicker.Transparency = (Location - Min) / (Max - Min)

                    if ColorPicker.Transparency ~= OldTransparency then
                        ColorPicker:Update()
                    end

                    __scheduler.await(RunService.RenderStepped)
                end
            end, "fifo", "Obs:1945"))
        end

        HueBox.FocusLost:Connect(__scheduler.owned(function(Enter)
            if not Enter then
                return
            end

            local Success, Color = pcall(Color3.fromHex, HueBox.Text)
            if Success and typeof(Color) == "Color3" then
                ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
            end

            ColorPicker:Update()
        end, "fifo", "Obs:1965"))
        RgbBox.FocusLost:Connect(__scheduler.owned(function(Enter)
            if not Enter then
                return
            end

            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
            if R and G and B then
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(R, G, B))
            end

            ColorPicker:Update()
        end, "fifo", "Obs:1977"))

        ColorPicker:Display()

        if ParentObj.Addons then
            table.insert(ParentObj.Addons, ColorPicker)
        end

        Options[Idx] = ColorPicker

        return self
    end

    BaseAddons.__index = Funcs
    BaseAddons.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

local BaseGroupbox = {}
do
    local Funcs = {}

    function Funcs:AddDivider()
        local Groupbox = self
        local Container = Groupbox.Container

        local Holder = New("Frame", {
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Size = UDim2.new(1, 0, 0, 2),
            Parent = Container,
        })

        Groupbox:Resize()

        table.insert(Groupbox.Elements, {
            Holder = Holder,
            Type = "Divider",
        })
    end

    function Funcs:AddLabel(...)
        local Data = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            Data.Size = Params.Size or 14
            Data.Visible = Params.Visible or true
            Data.Idx = typeof(Second) == "table" and First or nil
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            Data.Size = 14
            Data.Visible = true
            Data.Idx = select(3, ...) or nil
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Label = {
            Text = Data.Text,
            DoesWrap = Data.DoesWrap,

            Visible = Data.Visible,
            Type = "Label",
        }

        local TextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = Label.Text,
            TextSize = Data.Size,
            TextWrapped = Label.DoesWrap,
            TextXAlignment = Groupbox.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            Parent = Container,
        })

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible

            TextLabel.Visible = Label.Visible
            Groupbox:Resize()
        end

        function Label:SetText(Text: string)
            Label.Text = Text
            TextLabel.Text = Text

            if Label.DoesWrap then
                local _, Y =
                    Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
                TextLabel.Size = UDim2.new(1, 0, 0, Y + 4 * Library.DPIScale)
            end

            Groupbox:Resize()
        end

        if Label.DoesWrap then
            local _, Y =
                Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
            TextLabel.Size = UDim2.new(1, 0, 0, Y + 4 * Library.DPIScale)
        else
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                Padding = UDim.new(0, 6),
                Parent = TextLabel,
            })
        end

        if Data.DoesWrap then
            local Last = TextLabel.AbsoluteSize

            TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(__scheduler.owned(function()
                if TextLabel.AbsoluteSize == Last then
                    return
                end

                local _, Y =
                    Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
                TextLabel.Size = UDim2.new(1, 0, 0, Y + 4 * Library.DPIScale)

                Last = TextLabel.AbsoluteSize
                Groupbox:Resize()
            end, "latest", "Obs:2110"))
        end

        Groupbox:Resize()

        Label.TextLabel = TextLabel
        Label.Container = Container
        if not Data.DoesWrap then
            setmetatable(Label, BaseAddons)
        end

        Label.Holder = TextLabel
        table.insert(Groupbox.Elements, Label)

        if Data.Idx then
            Labels[Data.Idx] = Label
        else
            table.insert(Labels, Label)
        end

        return Label
    end

    function Funcs:AddButton(...)
        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or function() end
                Info.DoubleClick = Params.DoubleClick

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = Params.Visible or true
                Info.Idx = typeof(Second) == "table" and First or nil
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false

                Info.Tooltip = nil
                Info.DisabledTooltip = nil

                Info.Risky = false
                Info.Disabled = false
                Info.Visible = true
                Info.Idx = select(3, ...) or nil
            end

            return Info
        end
        local Info = GetInfo(...)

        local Groupbox = self
        local Container = Groupbox.Container

        local Button = {
            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Tween = nil,
            Type = "Button",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 9),
            Parent = Holder,
        })

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor",
                Size = UDim2.fromScale(1, 1),
                Text = Button.Text,
                TextSize = 14,
                TextTransparency = 0.4,
                Visible = Button.Visible,
                Parent = Holder,
            })

            local Stroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = Button.Disabled and 0.5 or 0,
                Parent = Base,
            })

            return Base, Stroke
        end

        local function InitEvents(Button)
            Button.Base.MouseEnter:Connect(__scheduler.owned(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Base, Library.TweenInfo, {
                    TextTransparency = 0,
                })
                Button.Tween:Play()
            end, "fifo", "Obs:2238"))
            Button.Base.MouseLeave:Connect(__scheduler.owned(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Base, Library.TweenInfo, {
                    TextTransparency = 0.4,
                })
                Button.Tween:Play()
            end, "fifo", "Obs:2248"))

            Button.Base.MouseButton1Click:Connect(__scheduler.owned(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    Button.Base.Text = "Are you sure?"
                    Button.Base.TextColor3 = Library.Scheme.AccentColor
                    Library.Registry[Button.Base].TextColor3 = "AccentColor"

                    local Clicked = WaitForEvent(Button.Base.MouseButton1Click, 0.5)

                    Button.Base.Text = Button.Text
                    Button.Base.TextColor3 = Button.Risky and Library.Scheme.Red or Library.Scheme.FontColor
                    Library.Registry[Button.Base].TextColor3 = Button.Risky and "Red" or "FontColor"

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    __scheduler.await(RunService.RenderStepped) --// Mouse Button fires without waiting (i hate roblox)
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end, "fifo", "Obs:2259"))
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,

                Tween = nil,
                Type = "SubButton",
            }

            Button.SubButton = SubButton
            SubButton.Base, SubButton.Stroke = CreateButton(SubButton)
            InitEvents(SubButton)

            function SubButton:UpdateColors()
                if Library.Unloaded then 
                    return
                end

                StopTween(SubButton.Tween)

                SubButton.Base.BackgroundColor3 = SubButton.Disabled and Library.Scheme.BackgroundColor
                    or Library.Scheme.MainColor
                SubButton.Base.TextTransparency = SubButton.Disabled and 0.8 or 0.4
                SubButton.Stroke.Transparency = SubButton.Disabled and 0.5 or 0

                Library.Registry[SubButton.Base].BackgroundColor3 = SubButton.Disabled and "BackgroundColor"
                    or "MainColor"
            end

            function SubButton:SetDisabled(Disabled: boolean)
                SubButton.Disabled = Disabled

                if SubButton.TooltipTable then
                    SubButton.TooltipTable.Disabled = SubButton.Disabled
                end

                SubButton.Base.Active = not SubButton.Disabled
                SubButton:UpdateColors()
            end

            function SubButton:SetVisible(Visible: boolean)
                SubButton.Visible = Visible

                SubButton.Base.Visible = SubButton.Visible
                Groupbox:Resize()
            end

            function SubButton:SetText(Text: string)
                SubButton.Text = Text
                SubButton.Base.Text = Text
            end

            if typeof(SubButton.Tooltip) == "string" or typeof(SubButton.DisabledTooltip) == "string" then
                SubButton.TooltipTable =
                    Library:AddTooltip(SubButton.Tooltip, SubButton.DisabledTooltip, SubButton.Base)
                SubButton.TooltipTable.Disabled = SubButton.Disabled
            end

            if SubButton.Risky then
                SubButton.Base.TextColor3 = Library.Scheme.Red
                Library.Registry[SubButton.Base].TextColor3 = "Red"
            end

            SubButton:UpdateColors()

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            return SubButton
        end

        function Button:UpdateColors()
            if Library.Unloaded then 
                return
            end

            StopTween(Button.Tween)

            Button.Base.BackgroundColor3 = Button.Disabled and Library.Scheme.BackgroundColor
                or Library.Scheme.MainColor
            Button.Base.TextTransparency = Button.Disabled and 0.8 or 0.4
            Button.Stroke.Transparency = Button.Disabled and 0.5 or 0

            Library.Registry[Button.Base].BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor"
        end

        function Button:SetDisabled(Disabled: boolean)
            Button.Disabled = Disabled

            if Button.TooltipTable then
                Button.TooltipTable.Disabled = Button.Disabled
            end

            Button.Base.Active = not Button.Disabled
            Button:UpdateColors()
        end

        function Button:SetVisible(Visible: boolean)
            Button.Visible = Visible

            Holder.Visible = Button.Visible
            Groupbox:Resize()
        end

        function Button:SetText(Text: string)
            Button.Text = Text
            Button.Base.Text = Text
        end

        if typeof(Button.Tooltip) == "string" or typeof(Button.DisabledTooltip) == "string" then
            Button.TooltipTable = Library:AddTooltip(Button.Tooltip, Button.DisabledTooltip, Button.Base)
            Button.TooltipTable.Disabled = Button.Disabled
        end

        if Button.Risky then
            Button.Base.TextColor3 = Library.Scheme.Red
            Library.Registry[Button.Base].TextColor3 = "Red"
        end

        Button:UpdateColors()
        Groupbox:Resize()

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        return Button
    end

    function Funcs:AddCheckbox(Idx, Info)
        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Addons = {},

            Type = "Toggle",
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(1, -26, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Checkbox = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Checkbox,
        })

        local CheckboxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Checkbox,
        })

        local CheckImage = New("ImageLabel", {
            Image = CheckIcon and CheckIcon.Url or "",
            ImageColor3 = "FontColor",
            ImageRectOffset = CheckIcon and CheckIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = CheckIcon and CheckIcon.ImageRectSize or Vector2.zero,
            ImageTransparency = 1,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = Checkbox,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            CheckboxStroke.Transparency = Toggle.Disabled and 0.5 or 0

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                CheckImage.ImageTransparency = Toggle.Value and 0.8 or 1

                Checkbox.BackgroundColor3 = Library.Scheme.BackgroundColor
                Library.Registry[Checkbox].BackgroundColor3 = "BackgroundColor"

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenService:Create(CheckImage, Library.TweenInfo, {
                ImageTransparency = Toggle.Value and 0 or 1,
            }):Play()

            Checkbox.BackgroundColor3 = Library.Scheme.MainColor
            Library.Registry[Checkbox].BackgroundColor3 = "MainColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:SetValue(Value)
            if Toggle.Disabled then
                return
            end

            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in pairs(Toggle.Addons) do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            for _, Addon in pairs(Toggle.Addons) do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon:Update()
                end
            end

            Button.Active = not Toggle.Disabled
            Toggle:Display()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            Groupbox:Resize()
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        Button.MouseButton1Click:Connect(__scheduler.owned(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end, "fifo", "Obs:2604"))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.Red
            Library.Registry[Label].TextColor3 = "Red"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggles[Idx] = Toggle

        return Toggle
    end

    function Funcs:AddToggle(Idx, Info)
        if Library.ForceCheckbox then
            return Funcs.AddCheckbox(self, Idx, Info)
        end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,
            Addons = {},

            Type = "Toggle",
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -40, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Switch = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(32, 18),
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Switch,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 2),
            PaddingTop = UDim.new(0, 2),
            Parent = Switch,
        })
        local SwitchStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Switch,
        })

        local Ball = New("Frame", {
            BackgroundColor3 = "FontColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Switch,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Ball,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            local Offset = Toggle.Value and 1 or 0

            Switch.BackgroundTransparency = Toggle.Disabled and 0.75 or 0
            SwitchStroke.Transparency = Toggle.Disabled and 0.75 or 0

            Switch.BackgroundColor3 = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.MainColor
            SwitchStroke.Color = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.OutlineColor

            Library.Registry[Switch].BackgroundColor3 = Toggle.Value and "AccentColor" or "MainColor"
            Library.Registry[SwitchStroke].Color = Toggle.Value and "AccentColor" or "OutlineColor"

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                Ball.AnchorPoint = Vector2.new(Offset, 0)
                Ball.Position = UDim2.fromScale(Offset, 0)

                Ball.BackgroundColor3 = Library:GetDarkerColor(Library.Scheme.FontColor)
                Library.Registry[Ball].BackgroundColor3 = function()
                    return Library:GetDarkerColor(Library.Scheme.FontColor)
                end

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenService:Create(Ball, Library.TweenInfo, {
                AnchorPoint = Vector2.new(Offset, 0),
                Position = UDim2.fromScale(Offset, 0),
            }):Play()

            Ball.BackgroundColor3 = Library.Scheme.FontColor
            Library.Registry[Ball].BackgroundColor3 = "FontColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:SetValue(Value)
            if Toggle.Disabled then
                return
            end

            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in pairs(Toggle.Addons) do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            for _, Addon in pairs(Toggle.Addons) do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon:Update()
                end
            end

            Button.Active = not Toggle.Disabled
            Toggle:Display()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            Groupbox:Resize()
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        Button.MouseButton1Click:Connect(__scheduler.owned(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end, "fifo", "Obs:2823"))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.Red
            Library.Registry[Label].TextColor3 = "Red"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggles[Idx] = Toggle

        return Toggle
    end

    function Funcs:AddInput(Idx, Info)
        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Text = Info.Text,
            Value = Info.Default,
            Finished = Info.Finished,
            Numeric = Info.Numeric,
            ClearTextOnFocus = Info.ClearTextOnFocus,
            Placeholder = Info.Placeholder,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Input",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 39),
            Visible = Input.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Input.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            PlaceholderText = Input.Placeholder,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = Input.Value,
            TextEditable = not Input.Disabled,
            TextScaled = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.8 or 0
            Box.TextTransparency = Input.Disabled and 0.8 or 0
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
        end

        function Input:SetValue(Text)
            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #Text > 0 and not tonumber(Text) then
                    Text = Input.Value
                end
            end

            Input.Value = Text
            Box.Text = Text

            if not Input.Disabled then
                Library:SafeCallback(Input.Callback, Input.Value)
                Library:SafeCallback(Input.Changed, Input.Value)
            end
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible

            Holder.Visible = Input.Visible
            Groupbox:Resize()
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Label.Text = Text
        end

        if Input.Finished then
            Box.FocusLost:Connect(__scheduler.owned(function(Enter)
                if not Enter and not Info.CommitOnBlur then
                    return
                end

                Input:SetValue(Box.Text)
            end, "fifo", "Obs:2987"))
        else
            Box:GetPropertyChangedSignal("Text"):Connect(__scheduler.owned(function()
                Input:SetValue(Box.Text)
            end, "fifo", "Obs:2995"))
        end

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        Groupbox:Resize()

        Input.Holder = Holder
        table.insert(Groupbox.Elements, Input)

        Options[Idx] = Input

        return Input
    end

    function Funcs:AddSlider(Idx, Info)
        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Text = Info.Text,
            Value = Info.Default,
            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Slider",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Compact and 13 or 31),
            Visible = Slider.Visible,
            Parent = Container,
        })

        local SliderLabel
        if not Info.Compact then
            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 14),
                Text = Slider.Text,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
        end

        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 13),
            Text = "",
            Parent = Holder,
        })

        local DisplayLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            ZIndex = 2,
            Parent = Bar,
        })
        New("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
            Color = "Dark",
            LineJoinMode = Enum.LineJoinMode.Miter,
            Parent = DisplayLabel,
        })

        local Fill = New("Frame", {
            BackgroundColor3 = "AccentColor",
            Size = UDim2.fromScale(0.5, 1),
            Parent = Bar,

            DPIExclude = {
                Size = true,
            },
        })

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.8 or 0

            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Library.Scheme.AccentColor
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "AccentColor"
        end

        function Slider:Display()
            if Library.Unloaded then
                return
            end

            if Info.Compact then
                DisplayLabel.Text = string.format("%s: %s%s%s", Slider.Text, Slider.Prefix, Slider.Value, Slider.Suffix)
            elseif Info.HideMax then
                DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, Slider.Value, Slider.Suffix)
            else
                DisplayLabel.Text = string.format(
                    "%s%s%s/%s%s%s",
                    Slider.Prefix,
                    Slider.Value,
                    Slider.Suffix,
                    Slider.Prefix,
                    Slider.Max,
                    Slider.Suffix
                )
            end

            local X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
            Fill.Size = UDim2.fromScale(X, 1)
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
        end

        local function Round(Value)
            if Info.Rounding == 0 then
                return math.floor(Value)
            end

            return tonumber(string.format("%." .. Info.Rounding .. "f", Value))
        end

        function Slider:SetMax(Value)
            assert(Value > Slider.Min, "Max value cannot be less than the current min value.")

            Slider.Value = math.clamp(Slider.Value, Slider.Min, Value)
            Slider.Max = Value
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider.Value = math.clamp(Slider.Value, Value, Slider.Max)
            Slider.Min = Value
            Slider:Display()
        end

        function Slider:SetValue(Str)
            if Slider.Disabled then
                return
            end

            local Num = tonumber(Str)
            if not Num then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)

            Slider.Value = Num
            Slider:Display()

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
        end

        function Slider:SetDisabled(Disabled: boolean)
            Slider.Disabled = Disabled

            if Slider.TooltipTable then
                Slider.TooltipTable.Disabled = Slider.Disabled
            end

            Bar.Active = not Slider.Disabled
            Slider:UpdateColors()
        end

        function Slider:SetVisible(Visible: boolean)
            Slider.Visible = Visible

            Holder.Visible = Slider.Visible
            Groupbox:Resize()
        end

        function Slider:SetText(Text: string)
            Slider.Text = Text
            if SliderLabel then
                SliderLabel.Text = Text
                return
            end
            Slider:Display()
        end

        function Slider:SetPrefix(Prefix: string)
            Slider.Prefix = Prefix
            Slider:Display()
        end

        function Slider:SetSuffix(Suffix: string)
            Slider.Suffix = Suffix
            Slider:Display()
        end

        Bar.MouseButton1Down:Connect(__scheduler.owned(function()
            if Slider.Disabled then
                return
            end

            for _, Side in pairs(Library.ActiveTab.Sides) do
                Side.ScrollingEnabled = false
            end

            while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1 or Enum.UserInputType.Touch) do
                local Location = Mouse.X
                local Scale = math.clamp((Location - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)

                local OldValue = Slider.Value
                Slider.Value = Round(Slider.Min + ((Slider.Max - Slider.Min) * Scale))

                Slider:Display()
                if Slider.Value ~= OldValue then
                    Library:SafeCallback(Slider.Callback, Slider.Value)
                    Library:SafeCallback(Slider.Changed, Slider.Value)
                end

                __scheduler.await(RunService.RenderStepped)
            end

            for _, Side in pairs(Library.ActiveTab.Sides) do
                Side.ScrollingEnabled = true
            end
        end, "fifo", "Obs:3222"))

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        Groupbox:Resize()

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)

        Options[Idx] = Slider

        return Slider
    end

    function Funcs:AddDropdown(Idx, Info)
        Info = Library:Validate(Info, Templates.Dropdown)

        local Groupbox = self
        local Container = Groupbox.Container

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end
        local Dropdown = {
            Text = typeof(Info.Text) == "string" and Info.Text or nil,
            Value = Info.Multi and {} or nil,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Dropdown",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Dropdown.Text and 39 or 21),
            Visible = Dropdown.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Dropdown.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            Parent = Holder,
        })

        local Display = New("TextButton", {
            Active = not Dropdown.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = "---",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            Parent = Display,
        })

        local ArrowImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Image = ArrowIcon and ArrowIcon.Url or "",
            ImageColor3 = "FontColor",
            ImageRectOffset = ArrowIcon and ArrowIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = ArrowIcon and ArrowIcon.ImageRectSize or Vector2.zero,
            ImageTransparency = 0.5,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Parent = Display,
        })

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                Position = UDim2.fromOffset(-8, 0),
                Size = UDim2.new(1, -12, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = Display,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                Parent = SearchBox,
            })
        end

        local MenuTable = Library:AddContextMenu(
            Display,
            function()
                return UDim2.fromOffset(Display.AbsoluteSize.X, 0)
            end,
            function()
                return { 0.5, Display.AbsoluteSize.Y + 1.5 }
            end,
            2,
            function(Active: boolean)
                Display.TextTransparency = (Active and SearchBox) and 1 or 0
                ArrowImage.ImageTransparency = Active and 0 or 0.5
                ArrowImage.Rotation = Active and 180 or 0
                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active
                end
            end
        )
        Dropdown.Menu = MenuTable
        Library:UpdateDPI(MenuTable.Menu, {
            Position = false,
            Size = false,
        })

        function Dropdown:RecalculateListSize(Count)
            local Y = math.clamp(
                (Count or GetTableSize(Dropdown.Values)) * (21 * Library.DPIScale),
                0,
                Info.MaxVisibleDropdownItems * (21 * Library.DPIScale)
            )

            MenuTable:SetSize(function()
                return UDim2.fromOffset(Display.AbsoluteSize.X, Y)
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            Display.TextTransparency = Dropdown.Disabled and 0.8 or 0
            ArrowImage.ImageTransparency = Dropdown.Disabled and 0.8 or MenuTable.Active and 0 or 0.5
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""

            if Info.Multi then
                for _, Value in pairs(Dropdown.Values) do
                    if Dropdown.Value[Value] then
                        Str = Str
                            .. (Info.FormatDisplayValue and tostring(Info.FormatDisplayValue(Value)) or tostring(Value))
                            .. ", "
                    end
                end

                Str = Str:sub(1, #Str - 2)
            else
                Str = Dropdown.Value and tostring(Dropdown.Value) or ""
                if Str ~= "" and Info.FormatDisplayValue then
                    Str = tostring(Info.FormatDisplayValue(Str))
                end
            end

            if #Str > 25 then
                Str = Str:sub(1, 22) .. "..."
            end

            Display.Text = (Str == "" and "---" or Str)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
        end

        function Dropdown:GetActiveValues()
            if Info.Multi then
                local Table = {}

                for Value, _ in pairs(Dropdown.Value) do
                    table.insert(Table, Value)
                end

                return Table
            end

            return Dropdown.Value and 1 or 0
        end

        local Buttons = {}
        function Dropdown:BuildDropdownList()
            local Values = Dropdown.Values
            local DisabledValues = Dropdown.DisabledValues

            for Button, _ in pairs(Buttons) do
                Button:Destroy()
            end
            table.clear(Buttons)

            local Count = 0
            for _, Value in pairs(Values) do
                if SearchBox and not tostring(Value):lower():match(SearchBox.Text:lower()) then
                    continue
                end

                Count += 1
                local IsDisabled = table.find(DisabledValues, Value)
                local Table = {}

                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    LayoutOrder = IsDisabled and 1 or 0,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = tostring(Value),
                    TextSize = 14,
                    TextTransparency = 0.5,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = MenuTable.Menu,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    Parent = Button,
                })

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Value]
                else
                    Selected = Dropdown.Value == Value
                end

                function Table:UpdateButton()
                    if Info.Multi then
                        Selected = Dropdown.Value[Value]
                    else
                        Selected = Dropdown.Value == Value
                    end

                    Button.BackgroundTransparency = Selected and 0 or 1
                    Button.TextTransparency = IsDisabled and 0.8 or Selected and 0 or 0.5
                end

                if not IsDisabled then
                    Button.MouseButton1Click:Connect(__scheduler.owned(function()
                        local Try = not Selected

                        if not (Dropdown:GetActiveValues() == 1 and not Try and not Info.AllowNull) then
                            Selected = Try
                            if Info.Multi then
                                Dropdown.Value[Value] = Selected and true or nil
                            else
                                Dropdown.Value = Selected and Value or nil
                            end

                            for _, OtherButton in pairs(Buttons) do
                                OtherButton:UpdateButton()
                            end
                        end

                        Table:UpdateButton()
                        Dropdown:Display()

                        Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
                        Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
                    end, "fifo", "Obs:3523"))
                end

                Table:UpdateButton()
                Dropdown:Display()

                Buttons[Button] = Table
            end

            Dropdown:RecalculateListSize(Count)
        end

        function Dropdown:SetValue(Value)
            if Info.Multi then
                local Table = {}

                for Val, Active in pairs(Value or {}) do
                    if Active and table.find(Dropdown.Values, Val) then
                        Table[Val] = true
                    end
                end

                Dropdown.Value = Table
            else
                if table.find(Dropdown.Values, Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            for _, Button in pairs(Buttons) do
                Button:UpdateButton()
            end

            if not Dropdown.Disabled then
                Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
                Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
            end
        end

        function Dropdown:SetValues(Values)
            Dropdown.Values = Values
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) == "table" then
                for _, val in pairs(Values) do
                    table.insert(Dropdown.Values, val)
                end
            elseif typeof(Values) == "string" then
                table.insert(Dropdown.Values, Values)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in pairs(DisabledValues) do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            MenuTable:Close()
            Display.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible

            Holder.Visible = Dropdown.Visible
            Groupbox:Resize()
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Holder.Size = UDim2.new(1, 0, 0, (Text and 39 or 21) * Library.DPIScale)

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
        end

        Display.MouseButton1Click:Connect(__scheduler.owned(function()
            if Dropdown.Disabled then
                return
            end

            MenuTable:Toggle()
        end, "fifo", "Obs:3651"))

        if SearchBox then
            SearchBox:GetPropertyChangedSignal("Text"):Connect(__scheduler.owned(Dropdown.BuildDropdownList, "fifo", "Obs:3660"))
        end

        local Defaults = {}
        if typeof(Info.Default) == "string" then
            local Index = table.find(Dropdown.Values, Info.Default)
            if Index then
                table.insert(Defaults, Index)
            end
        elseif typeof(Info.Default) == "table" then
            for _, Value in next, Info.Default do
                local Index = table.find(Dropdown.Values, Value)
                if Index then
                    table.insert(Defaults, Index)
                end
            end
        elseif Dropdown.Values[Info.Default] ~= nil then
            table.insert(Defaults, Info.Default)
        end
        if next(Defaults) then
            for i = 1, #Defaults do
                local Index = Defaults[i]
                if Info.Multi then
                    Dropdown.Value[Dropdown.Values[Index]] = true
                else
                    Dropdown.Value = Dropdown.Values[Index]
                end

                if not Info.Multi then
                    break
                end
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, Display)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList()
        Groupbox:Resize()

        Dropdown.Holder = Holder
        table.insert(Groupbox.Elements, Dropdown)

        Options[Idx] = Dropdown

        return Dropdown
    end

    BaseGroupbox.__index = Funcs
    BaseGroupbox.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()
end

function Library:SetNotifySide(Side: string)
    Library.NotifySide = Side

    if Side:lower() == "left" then
        NotificationArea.AnchorPoint = Vector2.new(0, 0)
        NotificationArea.Position = UDim2.fromOffset(6, 6)
        NotificationList.HorizontalAlignment = Enum.HorizontalAlignment.Left
    else
        NotificationArea.AnchorPoint = Vector2.new(1, 0)
        NotificationArea.Position = UDim2.new(1, -6, 0, 6)
        NotificationList.HorizontalAlignment = Enum.HorizontalAlignment.Right
    end
end

function Library:Notify(...)
    local Data = {}
    local Info = select(1, ...)

    if typeof(Info) == "table" then
        Data.Title = tostring(Info.Title)
        Data.Description = tostring(Info.Description)
        Data.Time = Info.Time or 5
        Data.SoundId = Info.SoundId
        Data.Steps = Info.Steps
    else
        Data.Description = tostring(Info)
        Data.Time = select(2, ...) or 5
        Data.SoundId = select(3, ...)
    end

    local FakeBackground = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 0),
        Visible = false,
        Parent = NotificationArea,

        DPIExclude = {
            Size = true,
        },
    })

    local Background = Library:MakeOutline(FakeBackground, Library.CornerRadius, 5)
    Background.AutomaticSize = Enum.AutomaticSize.Y
    Background.Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -6, 0, -2) or UDim2.new(1, 6, 0, -2)
    Background.Size = UDim2.fromScale(1, 0)
    Library:UpdateDPI(Background, {
        Position = false,
        Size = false,
    })

    local Holder = New("Frame", {
        BackgroundColor3 = "MainColor",
        Position = UDim2.fromOffset(2, 2),
        Size = UDim2.new(1, -4, 1, -4),
        Parent = Background,
    })
    New("UICorner", {
        CornerRadius = UDim.new(0, Library.CornerRadius - 1),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = Holder,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 8),
        Parent = Holder,
    })

    local Title
    local Desc
    local TitleX = 0
    local DescX = 0

    local TimerFill

    if Data.Title then
        Title = New("TextLabel", {
            BackgroundTransparency = 1,
            Text = Data.Title,
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = Holder,

            DPIExclude = {
                Size = true,
            },
        })
    end
    if Data.Description then
        Desc = New("TextLabel", {
            BackgroundTransparency = 1,
            Text = Data.Description,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = Holder,

            DPIExclude = {
                Size = true,
            },
        })
    end

    function Data:Resize()
        if Title then
            local X, Y = Library:GetTextBounds(
                Title.Text,
                Title.FontFace,
                Title.TextSize,
                NotificationArea.AbsoluteSize.X - (24 * Library.DPIScale)
            )
            Title.Size = UDim2.fromOffset(math.ceil(X), Y)
            TitleX = X
        end

        if Desc then
            local X, Y = Library:GetTextBounds(
                Desc.Text,
                Desc.FontFace,
                Desc.TextSize,
                NotificationArea.AbsoluteSize.X - (24 * Library.DPIScale)
            )
            Desc.Size = UDim2.fromOffset(math.ceil(X), Y)
            DescX = X
        end

        FakeBackground.Size = UDim2.fromOffset((TitleX > DescX and TitleX or DescX) + (24 * Library.DPIScale), 0)
    end

    function Data:ChangeTitle(NewText)
        if Title then
            Data.Title = tostring(NewText)
            Title.Text = Data.Title
            Data:Resize()
        end
    end

    function Data:ChangeDescription(NewText)
        if Desc then
            Data.Description = tostring(NewText)
            Desc.Text = Data.Description
            Data:Resize()
        end
    end

    function Data:ChangeStep(NewStep)
        if TimerFill and Data.Steps then
            NewStep = math.clamp(NewStep or 0, 0, Data.Steps)
            TimerFill.Size = UDim2.fromScale(NewStep / Data.Steps, 1)
        end
    end

    Data:Resize()

    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 7),
        Visible = typeof(Data.Time) ~= "Instance" or typeof(Data.Steps) == "number",
        Parent = Holder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        BorderColor3 = "OutlineColor",
        BorderSizePixel = 1,
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.new(1, 0, 0, 2),
        Parent = TimerHolder,
    })
    TimerFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        Size = UDim2.fromScale(1, 1),
        Parent = TimerBar,
    })
    
    if typeof(Data.Time) == "Instance" then
        TimerFill.Size = UDim2.fromScale(0, 1)
    end
    if Data.SoundId then
        New("Sound", {
            SoundId = "rbxassetid://" .. tostring(Data.SoundId):gsub("rbxassetid://", ""),
            Volume = 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Library.Notifications[FakeBackground] = Data
    
    FakeBackground.Visible = true
    TweenService:Create(Background, Library.NotifyTweenInfo, {
        Position = UDim2.fromOffset(-2, -2),
    }):Play()

    __scheduler.delay(Library.NotifyTweenInfo.Time, function()
        if typeof(Data.Time) == "Instance" then
            __scheduler.await(Data.Time.Destroying)
        else
            TweenService
                :Create(TimerFill, TweenInfo.new(Data.Time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                    Size = UDim2.fromScale(0, 1),
                })
                :Play()
            __scheduler.wait(Data.Time)
        end

        TweenService:Create(Background, Library.NotifyTweenInfo, {
            Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -6, 0, -2) or UDim2.new(1, 6, 0, -2),
        }):Play()
        __scheduler.delay(Library.NotifyTweenInfo.Time, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end)

    return Data
end

function Library:CreateWindow(WindowInfo)
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)
    local ViewportSize: Vector2 = workspace.CurrentCamera.ViewportSize
    if RunService:IsStudio() and ViewportSize.X <= 5 and ViewportSize.Y <= 5 then
        repeat
            ViewportSize = workspace.CurrentCamera.ViewportSize
            __scheduler.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    local MaxX = ViewportSize.X - 64
    local MaxY = ViewportSize.Y - 64

    Library.MinSize = Vector2.new(math.min(Library.MinSize.X, MaxX), math.min(Library.MinSize.Y, MaxY))
    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font)
    end

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.ShowCustomCursor = WindowInfo.ShowCustomCursor
    Library.Scheme.Font = WindowInfo.Font
    Library.ToggleKeybind = WindowInfo.ToggleKeybind

    local MainFrame
    local SearchBox
    local ResizeButton
    local Tabs
    local Container
    do
        Library.KeybindFrame, Library.KeybindContainer = Library:AddDraggableMenu("Keybinds")
        Library.KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
        Library.KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
        Library.KeybindFrame.Visible = false
        Library:UpdateDPI(Library.KeybindFrame, {
            Position = false,
            Size = false,
        })

        MainFrame = New("Frame", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
            end,
            Name = "Main",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,

            DPIExclude = {
                Position = true,
            },
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius - 1),
            Parent = MainFrame,
        })
        do
            local Lines = {
                {
                    Position = UDim2.fromOffset(0, 48),
                    Size = UDim2.new(1, 0, 0, 1),
                },
                {
                    Position = UDim2.fromScale(0.3, 0),
                    Size = UDim2.new(0, 1, 1, -21),
                },
                {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, -20),
                    Size = UDim2.new(1, 0, 0, 1),
                },
            }
            for _, Info in pairs(Lines) do
                Library:MakeLine(MainFrame, Info)
            end
            Library:MakeOutline(MainFrame, WindowInfo.CornerRadius, 0)
        end

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
        end

        --// Top Bar \\-
        local TopBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 48),
            Parent = MainFrame,
        })
        Library:MakeDraggable(MainFrame, TopBar, false, true)

        --// Title
        local TitleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0.3, 1),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = TitleHolder,
        })

        if WindowInfo.Icon then
            New("ImageLabel", {
                Image = tonumber(WindowInfo.Icon) and "rbxassetid://" .. WindowInfo.Icon or WindowInfo.Icon,
                Size = WindowInfo.IconSize,
                Parent = TitleHolder,
            })
        end

        local X = Library:GetTextBounds(
            WindowInfo.Title,
            Library.Scheme.Font,
            20,
            TitleHolder.AbsoluteSize.X - (WindowInfo.Icon and WindowInfo.IconSize.X.Offset + 6 or 0) - 12
        )
        New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, X, 1, 0),
            Text = WindowInfo.Title,
            TextSize = 20,
            Parent = TitleHolder,
        })

        --// Search Box
        SearchBox = New("TextBox", {
            AnchorPoint = Vector2.new(0, 0.5),
            BackgroundColor3 = "MainColor",
            PlaceholderText = "Search",
            Position = UDim2.new(0.3, 8, 0.5, 0),
            Size = UDim2.new(0.7, -57, 1, -16),
            TextScaled = true,
            Parent = TopBar,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = SearchBox,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = SearchBox,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = SearchBox,
        })

        local SearchIcon = Library:GetIcon("search")
        if SearchIcon then
            New("ImageLabel", {
                Image = SearchIcon.Url,
                ImageColor3 = "FontColor",
                ImageRectOffset = SearchIcon.ImageRectOffset,
                ImageRectSize = SearchIcon.ImageRectSize,
                ImageTransparency = 0.5,
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = SearchBox,
            })
        end

        local MoveIcon = Library:GetIcon("move")
        if MoveIcon then
            New("ImageLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Image = MoveIcon.Url,
                ImageColor3 = "OutlineColor",
                ImageRectOffset = MoveIcon.ImageRectOffset,
                ImageRectSize = MoveIcon.ImageRectSize,
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(28, 28),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = TopBar,
            })
        end

        --// Bottom Bar \\--
        local BottomBar = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            Parent = MainFrame,
        })
        do
            local Cover = Library:MakeCover(BottomBar, "Top")
            Library:AddToRegistry(Cover, {
                BackgroundColor3 = function()
                    return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
                end,
            })
        end
        New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius - 1),
            Parent = BottomBar,
        })

        --// Footer
        New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = WindowInfo.Footer,
            TextSize = 14,
            TextTransparency = 0.5,
            Parent = BottomBar,
        })

        --// Resize Button
        if WindowInfo.Resizable then
            ResizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = BottomBar,
            })

            Library:MakeResizable(MainFrame, ResizeButton, function()
                for _, Tab in pairs(Library.Tabs) do
                    Tab:Resize(true)
                end
            end)
        end

        New("ImageLabel", {
            Image = ResizeIcon and ResizeIcon.Url or "",
            ImageColor3 = "FontColor",
            ImageRectOffset = ResizeIcon and ResizeIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = ResizeIcon and ResizeIcon.ImageRectSize or Vector2.zero,
            ImageTransparency = 0.5,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = ResizeButton,
        })

        --// Tabs \\--
        Tabs = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(0, 49),
            ScrollBarThickness = 0,
            Size = UDim2.new(0.3, 0, 1, -70),
            Parent = MainFrame,
        })

        New("UIListLayout", {
            Parent = Tabs,
        })

        --// Container \\--
        Container = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 1)
            end,
            Name = "Container",
            Position = UDim2.new(1, 0, 0, 49),
            Size = UDim2.new(0.7, -1, 1, -70),
            Parent = MainFrame,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 0),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 0),
            Parent = Container,
        })
    end

    --// Window Table \\--
    local Window = {}

    function Window:AddTab(Name: string, Icon)
        local TabButton: TextButton
        local TabLabel
        local TabIcon

        local TabContainer
        local TabLeft
        local TabRight

        local WarningBox
        local WarningTitle
        local WarningText
        local WarningStroke

        Icon = Library:GetIcon(Icon)
        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                Parent = Tabs,
            })

            New("UIPadding", {
                PaddingBottom = UDim.new(0, 11),
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
                PaddingTop = UDim.new(0, 11),
                Parent = TabButton,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = TabButton,
            })

            if Icon then
                TabIcon = New("ImageLabel", {
                    Image = Icon.Url,
                    ImageColor3 = "AccentColor",
                    ImageRectOffset = Icon.ImageRectOffset,
                    ImageRectSize = Icon.ImageRectSize,
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = Enum.SizeConstraint.RelativeYY,
                    Parent = TabButton,
                })
            end

            --// Tab Container \\--
            TabContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            TabLeft = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = TabLeft,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabLeft,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabLeft,
                })

                TabLeft.Size = UDim2.new(0, math.floor(TabContainer.AbsoluteSize.X / 2) - 3, 1, 0)
                Library:UpdateDPI(TabLeft, { Size = TabLeft.Size })
            end

            TabRight = New("ScrollingFrame", {
                AnchorPoint = Vector2.new(1, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromScale(1, 0),
                ScrollBarThickness = 0,
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = TabRight,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabRight,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabRight,
                })

                TabRight.Size = UDim2.new(0, math.floor(TabContainer.AbsoluteSize.X / 2) - 3, 1, 0)
                Library:UpdateDPI(TabRight, { Size = TabRight.Size })
            end

            WarningBox = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Color3.fromRGB(127, 0, 0),
                BorderColor3 = Color3.fromRGB(255, 50, 50),
                BorderMode = Enum.BorderMode.Inset,
                BorderSizePixel = 1,
                Position = UDim2.fromOffset(0, 6),
                Size = UDim2.fromScale(1, 0),
                Visible = false,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 4),
                Parent = WarningBox,
            })

            WarningTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(255, 50, 50),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBox,
            })
            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Color3.fromRGB(169, 0, 0),
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.fromScale(1, 0),
                Text = "",
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
                Parent = WarningBox,
            })
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = "Dark",
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Groupboxes = {},
            Tabboxes = {},
            Sides = {
                TabLeft,
                TabRight,
            },
        }

        function Tab:UpdateWarningBox(Info)
            if typeof(Info.Visible) == "boolean" then
                WarningBox.Visible = Info.Visible
                Tab:Resize()
            end

            if typeof(Info.Title) == "string" then
                WarningTitle.Text = Info.Title
            end

            if typeof(Info.Text) == "string" then
                local _, Y = Library:GetTextBounds(
                    Info.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X
                )

                WarningText.Size = UDim2.new(1, 0, 0, Y)
                WarningText.Text = Info.Text
                Library:UpdateDPI(WarningText, { Size = WarningText.Size })
                Tab:Resize()
            end

            WarningBox.BackgroundColor3 = Info.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
            WarningBox.BorderColor3 = Info.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
            WarningTitle.TextColor3 = Info.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
            WarningStroke.Color = Info.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)

            if not Library.Registry[WarningBox] then Library:AddToRegistry(WarningBox, {}) end
            if not Library.Registry[WarningTitle] then Library:AddToRegistry(WarningTitle, {}) end
            if not Library.Registry[WarningStroke] then Library:AddToRegistry(WarningStroke, {}) end

            Library.Registry[WarningBox].BackgroundColor3 = function()
                return Info.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
            end

            Library.Registry[WarningBox].BorderColor3 = function()
                return Info.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
            end

            Library.Registry[WarningTitle].TextColor3 = function()
                return Info.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
            end

            Library.Registry[WarningStroke].Color = function()
                return Info.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)
            end
        end

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local _, Y = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X
                )

                WarningText.Size = UDim2.new(1, 0, 0, Y)
                Library:UpdateDPI(WarningText, { Size = WarningText.Size })
            end

            local Offset = WarningBox.Visible and WarningBox.AbsoluteSize.Y + 6 or 0
            for _, Side in pairs(Tab.Sides) do
                Side.Position = UDim2.new(Side.Position.X.Scale, 0, 0, Offset)
                Side.Size = UDim2.new(0, math.floor(TabContainer.AbsoluteSize.X / 2) - 3, 1, -Offset)
                Library:UpdateDPI(Side, {
                    Position = Side.Position,
                    Size = Side.Size,
                })
            end
        end

        function Tab:AddGroupbox(Info)
            local Background = Library:MakeOutline(Info.Side == 1 and TabLeft or TabRight, WindowInfo.CornerRadius)
            Background.Size = UDim2.fromScale(1, 0)
            Library:UpdateDPI(Background, {
                Size = false,
            })

            local GroupboxHolder
            local GroupboxLabel

            local GroupboxContainer
            local GroupboxList

            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Position = UDim2.fromOffset(2, 2),
                    Size = UDim2.new(1, -4, 1, -4),
                    Parent = Background,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius - 1),
                    Parent = GroupboxHolder,
                })
                Library:MakeLine(GroupboxHolder, {
                    Position = UDim2.fromOffset(0, 34),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                GroupboxLabel = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    Text = Info.Name,
                    TextSize = 15,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 12),
                    PaddingRight = UDim.new(0, 12),
                    Parent = GroupboxLabel,
                })

                GroupboxContainer = New("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, 35),
                    Size = UDim2.new(1, 0, 1, -35),
                    Parent = GroupboxHolder,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = GroupboxContainer,
                })
            end

            local Groupbox = {
                Holder = Background,
                Container = GroupboxContainer,
                Elements = {},
            }

            function Groupbox:Resize()
                Background.Size = UDim2.new(1, 0, 0, GroupboxList.AbsoluteContentSize.Y + 53 * Library.DPIScale)
            end

            setmetatable(Groupbox, BaseGroupbox)

            Groupbox:Resize()
            Tab.Groupboxes[Info.Name] = Groupbox

            return Groupbox
        end

        function Tab:AddLeftGroupbox(Name)
            return Tab:AddGroupbox({ Side = 1, Name = Name })
        end

        function Tab:AddRightGroupbox(Name)
            return Tab:AddGroupbox({ Side = 2, Name = Name })
        end

        function Tab:AddTabbox(Info)
            local Background = Library:MakeOutline(Info.Side == 1 and TabLeft or TabRight, WindowInfo.CornerRadius)
            Background.Size = UDim2.fromScale(1, 0)
            Library:UpdateDPI(Background, {
                Size = false,
            })

            local TabboxHolder
            local TabboxButtons

            do
                TabboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Position = UDim2.fromOffset(2, 2),
                    Size = UDim2.new(1, -4, 1, -4),
                    Parent = Background,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius - 1),
                    Parent = TabboxHolder,
                })

                TabboxButtons = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    Parent = TabboxHolder,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Parent = TabboxButtons,
                })
            end

            local Tabbox = {
                ActiveTab = nil,

                Holder = Background,
                Tabs = {},
            }

            function Tabbox:AddTab(Name)
                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0,
                    Size = UDim2.fromOffset(0, 34),
                    Text = Name,
                    TextSize = 15,
                    TextTransparency = 0.5,
                    Parent = TabboxButtons,
                })

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                local Container = New("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, 35),
                    Size = UDim2.new(1, 0, 1, -35),
                    Visible = false,
                    Parent = TabboxHolder,
                })
                local List = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = Container,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = Container,
                })

                local Tab = {
                    ButtonHolder = Button,
                    Container = Container,

                    Elements = {},
                }

                function Tab:Show()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Hide()
                    end

                    Button.BackgroundTransparency = 1
                    Button.TextTransparency = 0
                    Line.Visible = false

                    Container.Visible = true

                    Tabbox.ActiveTab = Tab
                    Tab:Resize()
                end

                function Tab:Hide()
                    Button.BackgroundTransparency = 0
                    Button.TextTransparency = 0.5
                    Line.Visible = true
                    Container.Visible = false

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize()
                    if Tabbox.ActiveTab ~= Tab then
                        return
                    end
                    Background.Size = UDim2.new(1, 0, 0, List.AbsoluteContentSize.Y + 53 * Library.DPIScale)
                end

                --// Execution \\--
                if not Tabbox.ActiveTab then
                    Tab:Show()
                end

                Button.MouseButton1Click:Connect(__scheduler.owned(Tab.Show, "fifo", "Obs:4704"))

                setmetatable(Tab, BaseGroupbox)

                Tabbox.Tabs[Name] = Tab

                return Tab
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end

            return Tabbox
        end

        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Side = 1, Name = Name })
        end

        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Side = 2, Name = Name })
        end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = Hovering and 0.25 or 0.5,
                }):Play()
            end
        end

        function Tab:Show()
            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0,
                }):Play()
            end
            TabContainer.Visible = true

            Library.ActiveTab = Tab
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0.5,
                }):Play()
            end
            TabContainer.Visible = false

            Library.ActiveTab = nil
        end

        --// Execution \\--
        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(__scheduler.owned(function()
            Tab:Hover(true)
        end, "fifo", "Obs:4788"))
        TabButton.MouseLeave:Connect(__scheduler.owned(function()
            Tab:Hover(false)
        end, "fifo", "Obs:4791"))
        TabButton.MouseButton1Click:Connect(__scheduler.owned(Tab.Show, "fifo", "Obs:4794"))

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Window:AddKeyTab(Name)
        local TabButton: TextButton
        local TabLabel
        local TabIcon

        local TabContainer

        do
            TabButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 40),
                Text = "",
                Parent = Tabs,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 11),
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
                PaddingTop = UDim.new(0, 11),
                Parent = TabButton,
            })

            TabLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(30, 0),
                Size = UDim2.new(1, -30, 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = TabButton,
            })

            if KeyIcon then
                TabIcon = New("ImageLabel", {
                    Image = KeyIcon.Url,
                    ImageColor3 = "AccentColor",
                    ImageRectOffset = KeyIcon.ImageRectOffset,
                    ImageRectSize = KeyIcon.ImageRectSize,
                    ImageTransparency = 0.5,
                    Size = UDim2.fromScale(1, 1),
                    SizeConstraint = Enum.SizeConstraint.RelativeYY,
                    Parent = TabButton,
                })
            end

            --// Tab Container \\--
            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
            New("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 8),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                Parent = TabContainer,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Elements = {},
            IsKeyTab = true,
        }

        function Tab:AddKeyBox(...)
            local Data = {}

            local First = select(1, ...)

            if typeof(First) == "function" then
                Data.Callback = First
            else
                Data.ExpectedKey = First
                Data.Callback = select(2, ...)
            end

            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.75, 0, 0, 21),
                Parent = TabContainer,
            })

            local Box = New("TextBox", {
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                PlaceholderText = "Key",
                Size = UDim2.new(1, -71, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Box,
            })

            local Button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, 63, 1, 0),
                Text = "Execute",
                TextSize = 14,
                Parent = Holder,
            })

            Button.MouseButton1Click:Connect(__scheduler.owned(function()
                if Data.ExpectedKey and Box.Text ~= Data.ExpectedKey then
                    Data.Callback(false, Box.Text)
                    return
                end

                Data.Callback(true, Box.Text)
            end, "fifo", "Obs:4923"))
        end

        function Tab:Resize() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = Hovering and 0.25 or 0.5,
                }):Play()
            end
        end

        function Tab:Show()
            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0,
                }):Play()
            end
            TabContainer.Visible = true

            Library.ActiveTab = Tab
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0.5,
                }):Play()
            end
            TabContainer.Visible = false

            Library.ActiveTab = nil
        end

        --// Execution \\--
        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(__scheduler.owned(function()
            Tab:Hover(true)
        end, "fifo", "Obs:4993"))
        TabButton.MouseLeave:Connect(__scheduler.owned(function()
            Tab:Hover(false)
        end, "fifo", "Obs:4996"))
        TabButton.MouseButton1Click:Connect(__scheduler.owned(Tab.Show, "fifo", "Obs:4999"))

        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Library:Toggle(Value: boolean?)
        if typeof(Value) == "boolean" then
            Library.Toggled = Value
        else
            Library.Toggled = not Library.Toggled
        end

        MainFrame.Visible = Library.Toggled
        ModalElement.Modal = Library.Toggled

        if Library.Toggled and not Library.IsMobile then
            local OldMouseIconEnabled = UserInputService.MouseIconEnabled
            pcall(function()
                RunService:UnbindFromRenderStep("Place832Obs_ShowCursor")
            end)
            RunService:BindToRenderStep("Place832Obs_ShowCursor", Enum.RenderPriority.Last.Value, __scheduler.owned(function()
                UserInputService.MouseIconEnabled = not Library.ShowCustomCursor

                Cursor.Position = UDim2.fromOffset(Mouse.X, Mouse.Y)
                Cursor.Visible = Library.ShowCustomCursor

                if not (Library.Toggled and ScreenGui and ScreenGui.Parent) then
                    UserInputService.MouseIconEnabled = OldMouseIconEnabled
                    Cursor.Visible = false
                    RunService:UnbindFromRenderStep("Place832Obs_ShowCursor")
                end
            end, "latest", "Obs cursor"))
        elseif not Library.Toggled then
            TooltipLabel.Visible = false
            for _, Option in pairs(Library.Options) do
                if Option.Type == "ColorPicker" then
                    Option.ColorMenu:Close()
                    Option.ContextMenu:Close()
                elseif Option.Type == "Dropdown" or Option.Type == "KeyPicker" then
                    Option.Menu:Close()
                end
            end
        end
    end

    if WindowInfo.AutoShow then
        __scheduler.spawn(Library.Toggle)
    end

    if Library.IsMobile then
        local ToggleButton = Library:AddDraggableButton("Toggle", function()
            Library:Toggle()
        end)

        local LockButton = Library:AddDraggableButton("Lock", function(self)
            Library.CantDragForced = not Library.CantDragForced
            self:SetText(Library.CantDragForced and "Unlock" or "Lock")
        end)

        if WindowInfo.MobileButtonsSide == "Right" then
            ToggleButton.Button.Position = UDim2.new(1, -6, 0, 6)
            ToggleButton.Button.AnchorPoint = Vector2.new(1, 0)

            LockButton.Button.Position = UDim2.new(1, -6, 0, 46)
            LockButton.Button.AnchorPoint = Vector2.new(1, 0)
        else
            LockButton.Button.Position = UDim2.fromOffset(6, 46)
        end
    end

    --// Execution \\--
    local LastTab
    SearchBox:GetPropertyChangedSignal("Text"):Connect(__scheduler.owned(function()
        --// Reset Elements Visibility in Last Tab Searched
        if LastTab then
            for _, Groupbox in pairs(LastTab.Groupboxes) do
                for _, ElementInfo in pairs(Groupbox.Elements) do
                    ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible
                        or true

                    if ElementInfo.SubButton then
                        ElementInfo.Base.Visible = ElementInfo.Visible
                        ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                    end
                end

                Groupbox:Resize()
                Groupbox.Holder.Visible = true
            end

            for _, Tabbox in pairs(LastTab.Tabboxes) do
                for _, Tab in pairs(Tabbox.Tabs) do
                    for _, ElementInfo in pairs(Tab.Elements) do
                        ElementInfo.Holder.Visible = typeof(ElementInfo.Visible) == "boolean" and ElementInfo.Visible
                            or true

                        if ElementInfo.SubButton then
                            ElementInfo.Base.Visible = ElementInfo.Visible
                            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                        end
                    end

                    Tab.ButtonHolder.Visible = true
                end

                Tabbox.ActiveTab:Resize()
                Tabbox.Holder.Visible = true
            end
        end

        --// Cancel Search if Search Text is empty
        local Search = SearchBox.Text:lower()
        if Trim(Search) == "" or Library.ActiveTab.IsKeyTab then
            LastTab = nil
            return
        end

        --// Loop through Groupboxes to get Elements Info
        for _, Groupbox in pairs(Library.ActiveTab.Groupboxes) do
            local VisibleElements = 0

            for _, ElementInfo in pairs(Groupbox.Elements) do
                if ElementInfo.Type == "Divider" then
                    ElementInfo.Holder.Visible = false
                    continue
                elseif ElementInfo.SubButton then
                    --// Check if any of the Buttons Name matches with Search
                    local Visible = false

                    --// Check if Search matches Element's Name and if Element is Visible
                    if ElementInfo.Text:lower():match(Search) and ElementInfo.Visible then
                        Visible = true
                    else
                        ElementInfo.Base.Visible = false
                    end
                    if ElementInfo.SubButton.Text:lower():match(Search) and ElementInfo.SubButton.Visible then
                        Visible = true
                    else
                        ElementInfo.SubButton.Base.Visible = false
                    end
                    ElementInfo.Holder.Visible = Visible
                    if Visible then
                        VisibleElements += 1
                    end

                    continue
                end

                --// Check if Search matches Element's Name and if Element is Visible
                if ElementInfo.Text and ElementInfo.Text:lower():match(Search) and ElementInfo.Visible then
                    ElementInfo.Holder.Visible = true
                    VisibleElements += 1
                else
                    ElementInfo.Holder.Visible = false
                end
            end

            --// Update Groupbox Size and Visibility if found any element
            if VisibleElements > 0 then
                Groupbox:Resize()
            end
            Groupbox.Holder.Visible = VisibleElements > 0
        end

        for _, Tabbox in pairs(Library.ActiveTab.Tabboxes) do
            local VisibleTabs = 0
            local VisibleElements = {}

            for _, Tab in pairs(Tabbox.Tabs) do
                VisibleElements[Tab] = 0

                for _, ElementInfo in pairs(Tab.Elements) do
                    if ElementInfo.Type == "Divider" then
                        ElementInfo.Holder.Visible = false
                        continue
                    elseif ElementInfo.SubButton then
                        --// Check if any of the Buttons Name matches with Search
                        local Visible = false

                        --// Check if Search matches Element's Name and if Element is Visible
                        if ElementInfo.Text:lower():match(Search) and ElementInfo.Visible then
                            Visible = true
                        else
                            ElementInfo.Base.Visible = false
                        end
                        if ElementInfo.SubButton.Text:lower():match(Search) and ElementInfo.SubButton.Visible then
                            Visible = true
                        else
                            ElementInfo.SubButton.Base.Visible = false
                        end
                        ElementInfo.Holder.Visible = Visible
                        if Visible then
                            VisibleElements[Tab] += 1
                        end

                        continue
                    end

                    --// Check if Search matches Element's Name and if Element is Visible
                    if ElementInfo.Text and ElementInfo.Text:lower():match(Search) and ElementInfo.Visible then
                        ElementInfo.Holder.Visible = true
                        VisibleElements[Tab] += 1
                    else
                        ElementInfo.Holder.Visible = false
                    end
                end
            end

            for Tab, Visible in pairs(VisibleElements) do
                Tab.ButtonHolder.Visible = Visible > 0
                if Visible > 0 then
                    VisibleTabs += 1

                    if Tabbox.ActiveTab == Tab then
                        Tab:Resize()
                    elseif VisibleElements[Tabbox.ActiveTab] == 0 then
                        Tab:Show()
                    end
                end
            end

            --// Update Tabbox Visibility if any visible
            Tabbox.Holder.Visible = VisibleTabs > 0
        end

        --// Set Last Tab to Current One
        LastTab = Library.ActiveTab
    end, "fifo", "Obs:5076"))

    Library:GiveSignal(UserInputService.InputBegan:Connect(__scheduler.owned(function(Input: InputObject, Processed: boolean)
        if Processed or not __canToggle() or UserInputService:GetFocusedTextBox() then
            return
        end

        if
            (
                typeof(Library.ToggleKeybind) == "table"
                    and Library.ToggleKeybind.Type == "KeyPicker"
                    and Input.KeyCode.Name == Library.ToggleKeybind.Value
            ) or Input.KeyCode == Library.ToggleKeybind
        then
            Library.Toggle()
        end
    end, "fifo", "Obs:5233")))

    return Window
end

local function OnPlayerChange()
    local PlayerList, ExcludedPlayerList = GetPlayers(), GetPlayers(true)

    for _, Dropdown in pairs(Options) do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Player" then
            Dropdown:SetValues(Dropdown.ExcludeLocalPlayer and ExcludedPlayerList or PlayerList)
        end
    end
end
local function OnTeamChange()
    local TeamList = GetTeams()

    for _, Dropdown in pairs(Options) do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Team" then
            Dropdown:SetValues(TeamList)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(__scheduler.owned(OnPlayerChange, "fifo", "Obs:5271")))
Library:GiveSignal(Players.PlayerRemoving:Connect(__scheduler.owned(OnPlayerChange, "fifo", "Obs:5272")))

Library:GiveSignal(Teams.ChildAdded:Connect(__scheduler.owned(OnTeamChange, "fifo", "Obs:5274")))
Library:GiveSignal(Teams.ChildRemoved:Connect(__scheduler.owned(OnTeamChange, "fifo", "Obs:5275")))

ObsEnvironment().Library = Library
return Library

end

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
Core.speedModes=table.freeze({"Burst","Stride","Mach","Hyper"})
function Core.speedSettings(st)
    for key,limits in pairs({ssSpeedScale={0.5,3},ssEntry={50,600},ssAccelScale={0.5,5},ssStrideAt={0.1,10},ssMachAt={0.2,20},ssHyperAt={0.3,30},
        ssTurnScale={0.5,4},ssBrakeScale={0.5,4},ssStopTime={0.08,1.5},ssDriftTurn={0.05,1},ssDriftHold={0,10},ssDriftTime={0.25,2}}) do
        local value=st[key]
        assert(Core.finite(value) and value>=limits[1] and value<=limits[2],"超级速度参数无效："..key)
    end
    assert(st.ssStrideAt<st.ssMachAt and st.ssMachAt<st.ssHyperAt,"升档时间需要 Stride < Mach < Hyper")
    assert(table.find(Core.speedModes,st.ssMaxStage),"最高自动档无效")
end
function Core.superSpeed(native,st)
    Core.speedSettings(st)
    assert(type(native.TUNING)=="table" and type(native.TUNING.Stages)=="table" and type(native.POWERSLIDE)=="table","超级速度规则布局不匹配")
    local tuning,stages,drift=table.clone(native.TUNING),table.clone(native.TUNING.Stages),table.clone(native.POWERSLIDE)
    tuning.Stages=stages
    for _,name in ipairs(Core.speedModes) do
        local source=stages[name]
        assert(type(source)=="table" and Core.finite(source.Top) and source.Top>0 and Core.finite(source.Accel),"超级速度档位布局不匹配："..name)
        stages[name]=table.clone(source)
        if st.ssMotion then
            stages[name].Top=source.Top*st.ssSpeedScale
            stages[name].Accel=source.Accel*st.ssAccelScale
        end
    end
    if st.ssMotion then stages.Burst.Entry=st.ssEntry end
    if st.ssShift then tuning.StrideAt=st.ssStrideAt;tuning.MachAt=st.ssMachAt;tuning.HyperAt=st.ssHyperAt end
    if st.ssHandling then
        assert(Core.finite(tuning.BrakeTime) and tuning.BrakeTime>0 and Core.finite(tuning.BrakeLeast) and Core.finite(tuning.BrakeTap),"刹车参数布局不匹配")
        local ratio=st.ssStopTime/tuning.BrakeTime
        tuning.BrakeTime=st.ssStopTime;tuning.BrakeLeast*=ratio;tuning.BrakeTap*=ratio
        tuning.Brake*=st.ssBrakeScale;tuning.Turn*=st.ssTurnScale
        drift.Turn=st.ssDriftTurn;drift.Held=st.ssDriftHold
    end
    return {Tuning=tuning,Stages=stages,Drift=drift,MaxStage=st.ssShift and st.ssMaxStage or "Hyper",DriftTime=st.ssHandling and st.ssDriftTime or 1}
end
function Core.speedStage(held,definition,boosted)
    local tuning=definition.Tuning
    local stage=held>=tuning.HyperAt and boosted and "Hyper" or held>=tuning.MachAt and "Mach" or held>=tuning.StrideAt and "Stride" or "Burst"
    local maximum=table.find(Core.speedModes,definition.MaxStage)
    local rank=table.find(Core.speedModes,stage)
    return rank>maximum and definition.MaxStage or stage
end
function Core.speedSkid(speed,burst,definition)
    local tuning=definition.Tuning
    if burst then return tuning.BrakeTap end
    local pace=math.clamp((speed-tuning.Carry)/math.max(tuning.Stages.Mach.Top-tuning.Carry,0.001),0,1)
    return tuning.BrakeLeast+(tuning.BrakeTime-tuning.BrakeLeast)*pace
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
function Core.heartSettings(settings)
    assert(Core.finite(settings.heartBpm) and settings.heartBpm>=70 and settings.heartBpm<=200,"本地固定心率必须为 70–200 BPM")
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
        if not (st.aim or st.silent or st.ragebot or st.autoCombat or st.trigger or st.autoWall or st.farm or st.manager or st.tk or st.laser or st.wallPreview or R.advAimEnabled or st.smartTarget or st.autoThrow or st.autoCombo or st.autoPowers or st.autoCloak or st.autoTrain or st.autoSilk or st.teleportAim or st.skillSilentAim or st.bulletTeleport or st.remoteFire or taskFight) then R:restoreSilentBulletHooks();R.target=nil;R.ragebotTarget=nil;R.autoWallTarget=nil;return end
        R.target=R:selectTarget(st.farm or R.activeJob=="farm" or taskFight)
        if st.ragebot then
            R.ragebotTarget=R:selectRageTarget()
            if not R.target and R.ragebotTarget then R.target=R.ragebotTarget end
        else R.ragebotTarget=nil end
        if st.autoWall then R:updateAutoWallTarget(R.target) else R.autoWallTarget=nil end
        local silentWantsBullet=(st.silent or st.ragebot) and st.silentMode=="改子弹"
        if st.tk or st.laser or R.advAimEnabled or ((st.silent or st.ragebot) and not silentWantsBullet) then R:installAim() else R.ledger:restore("aim") end
        if silentWantsBullet then R:installSilentBulletHooks() else R:restoreSilentBulletHooks() end
    end,{"aim","silent","ragebot","autoCombat","trigger","autoWall","tk","laser","farm","manager","wallPreview","autoThrow","autoCombo","autoPowers","autoCloak","autoTrain","autoSilk","teleportAim","skillSilentAim","smartTarget","bulletTeleport","remoteFire","tasks"})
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
        local fire=st.autoCombat or st.trigger or farm or taskFight or autoWallHit or st.remoteFire or rageFire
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
        local rageRemote=rageFire and st.ragebotRemote
        if (st.remoteFire or rageRemote) and gun and not laserActive and not tkActive then
            local remote=(fire or rageRemote) and R:remoteFireShot(rageRemote and R.ragebotTarget or target,gun,rageRemote==true) or "idle"
            if remote~="idle" and remote~="ineligible" and remote~="unsupported" and remote~="error" then
                R:input("primary",false)
                return
            end
            if remote=="unsupported" or remote=="error" then
                R.status.RemoteFire="原生开火例程不可用，回退输入开火"
            elseif remote=="ineligible" then
                R.status.RemoteFire="当前枪械走原生输入开火"
            end
        elseif not st.remoteFire and R.status.RemoteFire then
            R.status.RemoteFire=nil
        end
        if fire and gun and gun.Mode=="Semi" then
            local interval=math.max(1/(gun.FireRate or 4),0.05)
            local phase=os.clock()%(interval+dt)
            R:input("primary",phase<interval)
        else R:input("primary",fire==true) end
    end,{"autoCombat","trigger","farm","tk","laser","tasks","autoWall","remoteFire"})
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

    -- Remote fire ("远程开火"): issue shots by calling the native single-shot
    -- routine (FireOne) inside Client/Guns directly instead of letting a synthetic
    -- primary input drive the render-step gun state machine. The routine is found
    -- through Client/Guns.Init's function upvalues and cross-checked against the
    -- exported _test helpers, so every shot still runs the native aim, wall,
    -- packet, local bullet and Hit claim pipeline. Shots keep the gun's own
    -- FireRate cadence and the native act / reload / dry / facing gates; a held
    -- physical trigger leaves firing to the native input path.
    local REMOTE_FACING_REACH=math.rad(20)
    local REMOTE_FACING_WAIT=0.3
    local REMOTE_FACING_HELD={"NoFacing","ClientNoFacing","WallRunning","GojoWallWalking","_ClientGetupTweening"}
    local REMOTE_STATUS={busy="角色当前无法开火",reloading="换弹中",dry="弹匣为空",blocked="当前姿势不能开火",facing="等待角色转向"}
    local function remoteFireable(gun)
        return type(gun)=="table" and (gun.Mode=="Auto" or gun.Mode=="Semi")
            and gun.Rocket==nil and gun.SpinUp==nil and gun.Recharge~=true
            and not (type(gun.Salvo)=="table" and (tonumber(gun.Salvo.Count) or 0)>1)
            and C.finite(gun.FireRate) and gun.FireRate>0
    end
    function R:remoteFireTests()
        local module=self:module("Guns")
        local tests=type(module)=="table" and rawget(module,"_test") or nil
        return type(tests)=="table" and tests or nil
    end
    function R:remoteFireRoutine()
        if type(debug.getupvalues)~="function" then return nil end
        local module=self:module("Guns")
        if type(module)~="table" then return nil end
        local cached=self.remoteFireCache
        if cached and cached.Module==module and cached.Init==rawget(module,"Init") and type(cached.Routine)=="function" then
            return cached.Routine
        end
        local tests=rawget(module,"_test")
        local init=rawget(module,"Init")
        if type(tests)~="table" or type(init)~="function" then return nil end
        local claim,walled,shotAim=tests.Claim,tests.Walled,tests.ShotAim
        if type(claim)~="function" or type(walled)~="function" or type(shotAim)~="function" then return nil end
        local function matches(fn)
            if type(fn)~="function" or fn==init then return false end
            local ok,values=pcall(debug.getupvalues,fn)
            if not ok or type(values)~="table" then return false end
            local hasClaim,hasWalled,hasAim=false,false,false
            for _,value in pairs(values) do
                if value==claim then hasClaim=true
                elseif value==walled then hasWalled=true
                elseif value==shotAim then hasAim=true end
            end
            return hasClaim and hasWalled and hasAim
        end
        local ok,top=pcall(debug.getupvalues,init)
        if not ok or type(top)~="table" then return nil end
        local routine=nil
        for _,value in pairs(top) do
            if matches(value) then routine=value;break end
            if type(value)=="function" then
                local okInner,inner=pcall(debug.getupvalues,value)
                if okInner and type(inner)=="table" then
                    for _,candidate in pairs(inner) do
                        if matches(candidate) then routine=candidate;break end
                    end
                end
            end
            if routine then break end
        end
        if not routine then return nil end
        self.remoteFireCache={Module=module,Init=init,Routine=routine}
        return routine
    end
    -- Same CanAct conditions the native step applies before it fires.
    function R:remoteFireCanAct(character)
        local humanoid=character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or type(humanoid.Health)~="number" or humanoid.Health<=0 then return false end
        for _,name in ipairs({"Downed","Ragdolled","Stunned"}) do
            if character:GetAttribute(name)==true then return false end
        end
        if character:GetAttribute("CyberSighted")~=nil then return false end
        local powers=self:module("Powers")
        if type(powers)=="table" and type(powers.Busy)=="function" then
            local ok,busy=pcall(powers.Busy,character)
            if ok and busy~=nil then return false end
        end
        return true
    end
    function R:remoteFireSight(state)
        local rig=state.Rig
        if not rig then return false,"busy" end
        if not self:remoteFireCanAct(rig) then return false,"busy" end
        if rig:GetAttribute("Reloading")==true then return false,"reloading" end
        local module=self:module("Guns")
        if type(module)~="table" or type(module.Reloading)~="function" or type(module.Dry)~="function" then
            return false,"unsupported"
        end
        local okReload,reloading=pcall(module.Reloading)
        if not okReload then return false,"unsupported" end
        if reloading==true then return false,"reloading" end
        local okDry,dry=pcall(module.Dry)
        if not okDry then return false,"unsupported" end
        if dry~=nil then return false,"dry" end
        local presentation=self:module("GunPresentation")
        if type(presentation)=="table" then
            local direction=nil
            local aim=self:module("AimProvider")
            if type(aim)=="table" and type(aim.GetAimRay)=="function" then
                local okRay,ray=pcall(aim.GetAimRay)
                if okRay and type(ray)=="table" and C.vector(ray.Direction) then direction=ray.Direction end
            end
            if direction then
                if rig:GetAttribute("Vehicle")~=nil and type(presentation.DriveByOpen)=="function" then
                    local okOpen,open=pcall(presentation.DriveByOpen,rig,direction)
                    if okOpen and open==false then return false,"blocked" end
                end
                if rig:GetAttribute("Pinning")~=nil and type(presentation.PinOpen)=="function" then
                    local okOpen,open=pcall(presentation.PinOpen,rig,direction)
                    if okOpen and open==false then return false,"blocked" end
                end
            end
        end
        return true
    end
    -- Mirrors Client/Guns FacingReady: the body reaches the aim point when the
    -- root look is within 20 degrees or the wait has elapsed since the request.
    function R:remoteFireFacing(state,target)
        local rig=state.Rig
        local now=os.clock()
        local mark=self.remoteFacing
        if not mark or mark.Target~=target or mark.Rig~=rig then
            mark={Target=target,Rig=rig,At=now}
            self.remoteFacing=mark
        end
        if rig:GetAttribute("Vehicle")~=nil or rig:GetAttribute("Pinning")~=nil or rig:GetAttribute("SpiderMoving")==true then return true end
        for _,name in ipairs(REMOTE_FACING_HELD) do
            if rig:GetAttribute(name)==true then return true end
        end
        if now-mark.At>=REMOTE_FACING_WAIT then return true end
        local tests=self:remoteFireTests()
        local root=rig:FindFirstChild("HumanoidRootPart")
        if not (tests and type(tests.FacingAim)=="function" and root and C.vector(root.Position) and root.CFrame) then return true end
        local ok,point=pcall(tests.FacingAim,state,true)
        if not ok or not C.vector(point) then return true end
        local delta=point-root.Position
        local flat=Vector3.new(delta.X,0,delta.Z)
        if flat.Magnitude<0.5 then return true end
        local okLook,look=pcall(function() return root.CFrame.LookVector end)
        if not okLook or not C.vector(look) then return true end
        local flatLook=Vector3.new(look.X,0,look.Z)
        if flatLook.Magnitude<1e-3 then return true end
        return flatLook.Unit:Dot(flat.Unit)>=math.cos(REMOTE_FACING_REACH)
    end
    function R:remoteFireShot(target,gun,force)
        if not (force or self.settings.remoteFire) or self:blocked() then return "disabled" end
        local routine=self:remoteFireRoutine()
        if not routine then return "unsupported" end
        local state=self:gunState()
        if not state or state.Rig~=self.Player.Character then return "wait" end
        local active=state.Gun
        if not remoteFireable(active) then return "ineligible" end
        if self.realPrimary then return "input" end
        local ready,why=self:remoteFireSight(state)
        if not ready then
            if why=="unsupported" then return "unsupported" end
            self.status.RemoteFire=REMOTE_STATUS[why] or why
            return why
        end
        if not self:remoteFireFacing(state,target) then
            self.status.RemoteFire=REMOTE_STATUS.facing
            return "facing"
        end
        local module=self:module("Guns")
        local interval=1/active.FireRate
        local now=os.clock()
        local at=self.remoteFireAt
        if self.remoteFireGun~=active or at==nil then
            self.remoteFireGun=active
            at=now
        end
        at=math.max(at,now-interval)
        local shots=0
        local failure=nil
        while at<=now and shots<4 do
            local ok,err=pcall(routine,state)
            if not ok then failure=err;break end
            at=at+interval
            shots+=1
            local okDry,dry=pcall(module.Dry)
            if not okDry or dry~=nil then break end
            local okReload,reloading=pcall(module.Reloading)
            if not okReload or reloading==true then break end
        end
        self.remoteFireAt=at
        if failure then
            self.status.RemoteFire=nil
            self:issue("remoteFire",failure)
            return "error"
        end
        if shots>0 then
            self.remoteShots=(self.remoteShots or 0)+shots
            self.remoteShotAt=now
            self.status.RemoteFire=string.format("远程开火生效 · 已发 %d 发",self.remoteShots)
            return "fired"
        end
        return "cadence"
    end
    -- Observe the native primary input so a physically held trigger keeps the
    -- native step in charge (no double shots above the gun's FireRate).
    function R:watchPrimaryInput()
        if self.primaryWatch then return true end
        local action=self:module("Action")
        local signal=type(action)=="table" and rawget(action,"PrimaryInput") or nil
        if not (type(signal)=="table" and type(signal.Connect)=="function") then return false end
        local ok,connection=pcall(signal.Connect,signal,function(down,meta)
            local synthetic=type(meta)=="table" and meta.Source=="Synthetic"
                and type(meta.SourceId)=="string" and meta.SourceId:sub(1,11)=="Place832Obs"
            if not synthetic then self.realPrimary=down==true end
        end)
        if not ok or not connection then return false end
        self.primaryWatch=connection
        return true
    end
    function R:unwatchPrimaryInput()
        local connection=self.primaryWatch
        self.primaryWatch=nil
        self.realPrimary=nil
        if connection and type(connection.Disconnect)=="function" then pcall(connection.Disconnect,connection) end
    end
    R:every("combat/remoteFire",0.25,function()
        if R.settings.remoteFire and not R:blocked() then
            R:watchPrimaryInput()
            if R.status.RemoteFire==nil then
                R.status.RemoteFire=R:remoteFireRoutine() and "远程开火就绪" or "等待客户端开火模块"
            end
            return
        end
        R:unwatchPrimaryInput()
        R.remoteFacing=nil
        if not R.settings.remoteFire then
            R.status.RemoteFire=nil
            R.remoteFireAt=nil
            R.remoteFireGun=nil
            R.remoteFireCache=nil
            R.remoteShots=nil
        end
    end,{"remoteFire"})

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

    -- Ragebot firing policy. By default it drives the native primary-input
    -- trigger (same as auto-combat) on the FireRate cadence for Semi guns; when
    -- ragebotRemote is enabled it asks remoteFireShot to call FireOne directly.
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
            local mode=R.settings.ragebotRemote and "直调开火" or "原生扳机"
            R.status.Ragebot=string.format("%s · %.0f 格（%s·%s）",tostring(name),tonumber(target.Distance) or 0,mode,tostring(R.settings.silentMode or "改准星"))
        elseif not R:gunDefinition() then
            R.status.Ragebot="未持枪 · 锁点待命中目标"
        else
            R.status.Ragebot="范围内无可锁目标"
        end
    end,{"ragebot"})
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
        if R:blocked() or R.speedAbilityRunning and R:speedAbilityRunning() then R:releaseGroundDrive();R.jumpHeld=false;R:stopNavigation();return end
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
        if not root or self:blocked() or not (self.settings.autoNavigate or forced) or self.speedAbilityRunning and self:speedAbilityRunning() or not C.vector(point) then self:stopNavigation();return false end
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

local InstallSuperSpeed = (function()
return function(R)
    local C=R.Core
    local flags={"ssMotion","ssShift","ssHandling"}
    local numbers={"ssSpeedScale","ssEntry","ssAccelScale","ssStrideAt","ssMachAt","ssHyperAt","ssMaxStage","ssTurnScale","ssBrakeScale","ssStopTime","ssDriftTurn","ssDriftHold","ssDriftTime"}
    local function enabled()
        return R.settings.ssMotion or R.settings.ssShift or R.settings.ssHandling
    end
    local function selection()
        local result={}
        for _,key in ipairs(flags) do result[key]=R.settings[key] end
        for _,key in ipairs(numbers) do result[key]=R.settings[key] end
        return result
    end
    local function owned(hook)
        for _,ref in ipairs(hook.References) do
            assert(debug.getupvalues(ref.Function)[ref.Index]==ref.Value,"超级速度引用已被其他代码接管")
        end
        for _,field in ipairs(hook.Fields) do
            local source=field.Group=="Stage" and hook.Native.TUNING.Stages[field.Stage] or field.Group=="Tuning" and hook.Native.TUNING or hook.Native.POWERSLIDE
            assert(source==field.Source and source[field.Key]==field.Original,"原生超级速度参数已更新，需重新适配："..field.Key)
            assert(field.Object[field.Key]==field.Value,"超级速度私有参数已被其他代码修改："..field.Key)
        end
    end
    local function synchronize(hook,nextDefinition)
        owned(hook)
        for _,field in ipairs(hook.Fields) do
            local object=field.Group=="Stage" and nextDefinition.Stages[field.Stage] or nextDefinition[field.Group]
            local value=object[field.Key]
            if field.Value~=value then
                field.Object[field.Key]=value;field.Value=value
                assert(field.Object[field.Key]==value,"超级速度参数写入回读失败")
            end
        end
        hook.Definition.MaxStage=nextDefinition.MaxStage
        hook.Definition.DriftTime=nextDefinition.DriftTime
    end
    function R:restoreSuperSpeed()
        local hook=self.superSpeedHook
        if not hook then return true end
        hook.Enabled=false
        -- Neutralize owned private numeric fields first. A retained cached
        -- table must not keep accelerating a run if a reference restore fails.
        for _,field in ipairs(hook.Fields) do
            pcall(function()
                local source=field.Group=="Stage" and hook.Native.TUNING.Stages[field.Stage] or field.Group=="Tuning" and hook.Native.TUNING or hook.Native.POWERSLIDE
                local value=type(source)=="table" and source[field.Key] or nil
                if not C.finite(value) then value=field.Original end
                if field.Object[field.Key]==field.Value then field.Object[field.Key]=value;field.Value=value end
            end)
        end
        local failed={}
        for i=#hook.References,1,-1 do
            local ref=hook.References[i]
            local ok=pcall(function()
                if debug.getupvalues(ref.Function)[ref.Index]==ref.Value then
                    debug.setupvalue(ref.Function,ref.Index,ref.Native)
                    assert(debug.getupvalues(ref.Function)[ref.Index]==ref.Native,"超级速度引用恢复失败")
                end
            end)
            if not ok then failed[#failed+1]=ref end
        end
        hook.References=failed
        if #failed==0 then self.superSpeedHook=nil;return true end
        self:issue("superSpeed/cleanup","部分超级速度引用未恢复，已停用私有参数")
        return false
    end
    function R:speedAbilityRunning()
        local character=self.Player.Character
        local rules=self:module("SpeedRules")
        if not character or not rules or type(rules.Get)~="function" then return false end
        local ok,mode=pcall(rules.Get,character)
        return ok and (mode=="Brake" or table.find(C.speedModes,mode)~=nil) or false
    end
    function R:updateSuperSpeed()
        if not enabled() then assert(self:restoreSuperSpeed(),"超级速度引用恢复失败");self.status.SuperSpeed="已关闭";return end
        C.speedSettings(self.settings)
        if self:blocked() then assert(self:restoreSuperSpeed(),"超级速度引用恢复失败");self.status.SuperSpeed="菜单 / 输入 / 失焦时暂停适配";return end
        local character=self:body()
        if not character then assert(self:restoreSuperSpeed(),"超级速度引用恢复失败");self.status.SuperSpeed="等待角色";return end
        local native=self:need("SpeedRules",{"CanRun","Get","StageAt","Skid","PowerslideTime"})
        if not native.CanRun(character) then assert(self:restoreSuperSpeed(),"超级速度引用恢复失败");self.status.SuperSpeed="等待 ATrain 超级速度能力";return end
        assert(type(debug.getupvalues)=="function" and type(debug.setupvalue)=="function","超级速度适配需要 debug.getupvalues / debug.setupvalue")
        local client=self:need("SpeedClient",{"Heart","Speed","Toggle","Init"})
        local options=selection()
        local hook=self.superSpeedHook
        if hook then
            assert(hook.Enabled and hook.Native==native and hook.Client==client and native.TUNING==hook.NativeTuning and native.TUNING.Stages==hook.NativeStages and native.POWERSLIDE==hook.NativeDrift,"超级速度模块布局已改变")
            owned(hook)
            local changed=false
            for key,value in pairs(options) do if hook.Settings[key]~=value then changed=true;break end end
            if changed then
                local ok,message=pcall(synchronize,hook,C.superSpeed(native,options))
                if not ok then self:restoreSuperSpeed();error(message,0) end
                hook.Settings=options
            end
            self.status.SuperSpeed="已接入 ATrain · 保留原生能力与服务器状态检查"
            return
        end
        local definition=C.superSpeed(native,options)
        hook={Native=native,NativeTuning=native.TUNING,NativeStages=native.TUNING.Stages,NativeDrift=native.POWERSLIDE,
            Client=client,Proxy=table.clone(native),Definition=definition,Settings=options,References={},Fields={},Enabled=true}
        hook.Proxy.TUNING=definition.Tuning;hook.Proxy.POWERSLIDE=definition.Drift
        local function active()return hook.Enabled and self.running and enabled()end
        hook.Proxy.StageAt=function(held,actor)
            if not active() or not C.finite(held) then return native.StageAt(held,actor) end
            local boosted=held>=definition.Tuning.HyperAt and native.StageAt(native.TUNING.HyperAt,actor)=="Hyper"
            return C.speedStage(held,definition,boosted)
        end
        hook.Proxy.Skid=function(speed,burst)
            if not active() or not C.finite(speed) then return native.Skid(speed,burst) end
            return C.speedSkid(speed,burst,definition)
        end
        hook.Proxy.PowerslideTime=function(speed)
            local duration=native.PowerslideTime(speed)
            return active() and duration*definition.DriftTime or duration
        end
        local function fields(group,target,source,keys,stage)
            for _,key in ipairs(keys) do
                assert(C.finite(target[key]) and C.finite(source[key]),"超级速度数值布局不匹配："..key)
                hook.Fields[#hook.Fields+1]={Object=target,Source=source,Key=key,Original=source[key],Value=target[key],Group=group,Stage=stage}
            end
        end
        fields("Tuning",definition.Tuning,native.TUNING,{"StrideAt","MachAt","HyperAt","Turn","Brake","BrakeTime","BrakeLeast","BrakeTap"})
        fields("Drift",definition.Drift,native.POWERSLIDE,{"Turn","Held"})
        for _,stage in ipairs(C.speedModes) do fields("Stage",definition.Stages[stage],native.TUNING.Stages[stage],stage=="Burst" and {"Top","Accel","Entry"} or {"Top","Accel"},stage) end
        local replacements={[native]=hook.Proxy,[native.TUNING]=definition.Tuning,[native.TUNING.Stages]=definition.Stages,[native.POWERSLIDE]=definition.Drift}
        local counts={[native]=0,[native.TUNING]=0,[native.TUNING.Stages]=0,[native.POWERSLIDE]=0}
        local functions,seen={},{}
        for _,value in pairs(client) do if type(value)=="function" then functions[#functions+1]=value end end
        local head,visited=1,0
        while head<=#functions do
            local fn=functions[head];head+=1
            if not seen[fn] then
                visited+=1;assert(visited<=400,"超级速度函数布局超出支持范围")
                seen[fn]=true
                local ok,values=pcall(debug.getupvalues,fn)
                if ok and type(values)=="table" then
                    for index,value in pairs(values) do
                        if replacements[value] then
                            assert(type(index)=="number","执行器上值索引格式不匹配")
                            hook.References[#hook.References+1]={Function=fn,Index=index,Native=value,Value=replacements[value]}
                            counts[value]+=1
                        elseif type(value)=="function" and not seen[value] then functions[#functions+1]=value end
                    end
                end
            end
        end
        for source,count in pairs(counts) do assert(count>0,"Client/SuperSpeed 缺少已确认的缓存引用："..tostring(source==native and "规则" or source==native.TUNING and "TUNING" or source==native.TUNING.Stages and "Stages" or "POWERSLIDE")) end
        self.superSpeedHook=hook
        local ok,message=pcall(function()
            for _,ref in ipairs(hook.References) do
                local current=debug.getupvalues(ref.Function)[ref.Index]
                assert(current==ref.Native or current==ref.Value,"超级速度引用在接入期间改变")
                debug.setupvalue(ref.Function,ref.Index,ref.Value)
                assert(debug.getupvalues(ref.Function)[ref.Index]==ref.Value,"超级速度引用写入失败")
            end
        end)
        if not ok then self:restoreSuperSpeed();error(message,0) end
        self.status.SuperSpeed="已接入 ATrain · 保留原生能力与服务器状态检查"
    end
    local prior=R.onSetting
    R.onSetting=function(self,name,value)
        if prior then prior(self,name,value) end
        if name:sub(1,2)=="ss" then C.speedSettings(self.settings);self:updateSuperSpeed() end
    end
    R:every("powers/superSpeed",0.2,function()R:updateSuperSpeed()end,flags)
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
        C.speedSettings(settings)
        C.fistSettings(settings)
        C.heartSettings(settings)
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
        C.speedSettings(nextSettings)
        C.fistSettings(nextSettings)
        C.heartSettings(nextSettings)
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
    local keys={"status","job","gun","fist","melee","profile","speed","car"}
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
            if status.RemoteFire then text..="\n远程开火："..tostring(status.RemoteFire) end
            if status.BulletRay then text..="\n子弹射线："..tostring(status.BulletRay) end
            if status.Ragebot then text..="\nRagebot："..tostring(status.Ragebot) end
            return text
        end,"枪械状态不可用")
        frame.speed=read("speed",function()
            local text=tostring(status.SuperSpeed or "适配已关闭")
            if status.HeartLock then text..="\n"..tostring(status.HeartLock) end
            local client,rules=R:module("SpeedClient"),R:module("SpeedRules")
            if not client or not rules or type(client.Heart)~="function" or type(client.Speed)~="function" or type(rules.Bpm)~="function" or type(rules.Get)~="function" then return text end
            local heart,raw,locked
            if R.heartReading then heart,raw,locked=R:heartReading() else heart=client.Heart();raw=heart end
            local velocity=client.Speed()
            local character=R.Player.Character
            local mode=character and rules.Get(character)
            if not R.Core.finite(heart) or not R.Core.finite(velocity) then error("原生心率或速度无效") end
            local bpm=rules.Bpm(heart)
            assert(R.Core.finite(bpm),"原生 BPM 无效")
            if locked then
                assert(R.Core.finite(raw),"原生心率读数无效")
                local originalBpm=rules.Bpm(raw)
                assert(R.Core.finite(originalBpm),"原生 BPM 无效")
                return text..string.format("\n%s · %.0f studs/s\n本地 %.0f BPM · 原生 %.0f BPM",tostring(mode or "未奔跑"),velocity,bpm,originalBpm)
            end
            return text..string.format("\n%s · %.0f studs/s · %.0f BPM",tostring(mode or "未奔跑"),velocity,bpm)
        end,"超级速度状态不可用")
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
    function R:restoreHeart()
        local hook=self.heartHook
        if not hook then self.status.HeartLock=nil;return true end
        hook.Enabled=false
        local ok=self.ledger:restore("heart")
        if ok then self.heartHook=nil;self.status.HeartLock=nil;return true end
        self:issue("heartLock/cleanup","本地心率读数接口未完全恢复，已停止固定")
        return false
    end
    function R:heartReading()
        local client=self:module("SpeedClient")
        assert(client and type(client.Heart)=="function","等待原生心率接口")
        local displayed=client.Heart()
        local hook=self.heartHook
        local locked=hook and hook.Enabled and self.settings.heartLock and client.Heart==hook.Proxy and self.Player.Character==hook.Character
        return displayed,locked and hook.LastRaw or displayed,locked==true
    end
    function R:updateHeart()
        C.heartSettings(self.settings)
        if not self.settings.heartLock then assert(self:restoreHeart(),"本地心率读数接口恢复失败");self.status.HeartLock=nil;return end
        local character=self:body()
        if not character then assert(self:restoreHeart(),"本地心率读数接口恢复失败");self.status.HeartLock="固定读数：等待角色";return end
        local client=self:need("SpeedClient",{"Heart"})
        local rules=self:need("SpeedRules",{"Bpm"})
        assert(type(rules.HEART)=="table" and C.finite(rules.HEART.Rest) and C.finite(rules.HEART.Max) and rules.HEART.Max>rules.HEART.Rest,"原生心率区间布局不匹配")
        local hook=self.heartHook
        if hook and hook.Character~=character then assert(self:restoreHeart(),"旧角色心率读数接口恢复失败");hook=nil end
        if hook then
            assert(hook.Enabled and hook.Client==client and hook.Rules==rules and hook.Rest==rules.HEART.Rest and hook.Max==rules.HEART.Max,"原生心率接口或区间已改变")
            assert(client.Heart==hook.Proxy and self.ledger:owned("heart"),"心率读取接口已被其他代码接管")
        else
            hook={Client=client,Rules=rules,Character=character,Native=client.Heart,Rest=rules.HEART.Rest,Max=rules.HEART.Max,Enabled=true}
            hook.Proxy=function(...)
                local raw=hook.Native(...)
                hook.LastRaw=raw
                if not hook.Enabled or not self.running or not self.settings.heartLock or self.Player.Character~=hook.Character then return raw end
                -- HeartMonitor calls Client.SuperSpeed.Heart(). Only its local
                -- numeric read is changed. The server's H/R/T cache, Focus
                -- heart costs and independent Attack event remain native.
                return math.clamp((self.settings.heartBpm-hook.Rest)/(hook.Max-hook.Rest),0,1)
            end
            self.heartHook=hook
            local ok,message=pcall(self.patch,self,"heart",client,"Heart",hook.Proxy)
            if not ok then self:restoreHeart();error(message,0) end
        end
        self.status.HeartLock=string.format("本地读数固定 %.0f BPM；原生心率继续变化",self.settings.heartBpm)
    end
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
            assert(not self.staminaHook and not self.meleeHook and not self.superSpeedHook and not self.heartHook and not self.groundDrive and next(self.ledger.Groups)==nil,"部分脚本状态未恢复，已取消重置请求")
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
        if name=="heartLock" or name=="heartBpm" then C.heartSettings(self.settings);self:updateHeart() end
    end
    R:every("character/heart",0.2,function()R:updateHeart()end,{"heartLock"})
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
    local function runRaidVault()
        if not R.settings.autoRaid or state.raid.busy then return end
        local clock=now()
        if clock<(state.raid.nextAt or 0) then return end
        state.raid.nextAt=clock+3
        local properties=mod("Properties",{"Records","Marker"})
        if not properties then return end
        local _,_,root=rootBody();if not root then return end
        local records=properties.Records()
        if not records then return end
        local site,point,best=nil,nil,math.huge
        for _,folder in ipairs(records:GetChildren()) do
            if folder:IsA("Folder") then
                local ok,cframe=pcall(properties.Marker,folder.Name,"Fixtures/VaultDoor")
                if ok and typeof(cframe)=="CFrame" then
                    local distance=(cframe.Position-root.Position).Magnitude
                    if distance<best then site,point,best=folder.Name,cframe.Position,distance end
                end
            end
        end
        if not site then setStatus("Raid：附近没有金库站点");return end
        local range=math.max((R.settings.advRange or 12)+6,18)
        if best>range then
            if best<=120 and not nativeFlowActive() and not state.driving and not R.actionPending then
                R:navigate(point,6,true);setStatus("接近 Raid 金库")
            end
            return
        end
        state.raid.busy=true
        task.spawn(function()
            local function active() return R.running and R.settings.autoRaid and not R:blocked() end
            local lifted=false
            if active() then
                local vault=netSend("Raids",{A="Vault",Site=site},true)
                if type(vault)=="table" and vault.Ok==true then
                    if vault.Ring==true then setStatus("Raid 金库：需要撬环，尝试直接取物") end
                    task.wait(0.2)
                    if active() then
                        local all=netSend("Raids",{A="All",Site=site},true)
                        if type(all)=="table" and all.Ok==true and type(all.Boxes)=="table" then
                            local succeeded,anyLeft=true,false
                            for _,box in ipairs(all.Boxes) do
                                if not active() then break end
                                if type(box)=="table" and type(box.Box)=="string" and type(box.Slots)=="table" then
                                    for slotIndex,item in ipairs(box.Slots) do
                                        if not active() then break end
                                        if type(item)=="string" and item~="" then
                                            anyLeft=true
                                            local lift=netSend("Raids",{A="Lift",Site=site,Box=box.Box,Slot=slotIndex},true)
                                            if type(lift)=="table" and lift.Ok==true then
                                                local length=tonumber(lift.Length) or 0
                                                if length>0 then task.wait(math.min(length,6)+0.08) end
                                                local finish=netSend("Raids",{A="Finish"},true)
                                                if not (type(finish)=="table" and finish.Ok==true) then
                                                    setStatus("Raid 金库：Finish "..describe(finish));succeeded=false;break
                                                end
                                                lifted=true
                                            else
                                                setStatus("Raid 金库：Lift "..describe(lift));succeeded=false;break
                                            end
                                            task.wait(0.32)
                                        end
                                    end
                                end
                                if not succeeded then break end
                            end
                            if succeeded and anyLeft then setStatus("Raid 金库：搬运完成 #"..tostring(site))
                            elseif succeeded then setStatus("Raid 金库：没有可搬物品")
                            elseif not lifted then setStatus("Raid 金库：取物被拒绝（可能尚未撬环/切割）") end
                        else
                            setStatus("Raid 金库：All "..describe(all))
                        end
                    end
                else
                    setStatus("Raid 金库：Vault "..describe(vault))
                end
            end
            state.raid.busy=false;state.raid.nextAt=os.clock()+3
        end)
    end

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
        if character:GetAttribute("Choking")~=nil and clock>=esc.nextChokeAt then
            esc.nextChokeAt=clock+0.15
            netSend("Cloak",{Choke="Struggle"},false)
        end
        if (character:GetAttribute("Grabbed")~=nil or character:GetAttribute("GrabEscape")~=nil) and clock>=esc.nextGrabAt then
            esc.nextGrabAt=clock+0.12
            netSend("NeckGrab",{Action="Struggle"},false)
        end
        if (character:GetAttribute("RopedBy")~=nil or character:GetAttribute("TasedBy")~=nil or character:GetAttribute("RopeStruggle")~=nil or character:GetAttribute("SilkCaught")==true)
            and clock>=esc.nextRopeAt then
            esc.nextRopeAt=clock+0.14
            netSend("RopeFast",{N=2},false)
        end
        local round=character:GetAttribute("SilkTowRound")
        if typeof(round)=="number" and round~=0 and character:GetAttribute("SilkCaught")~=true then
            if esc.silkRound~=round then esc.silkRound=round;esc.silkTaps=0 end
            if clock>=esc.nextSilkAt then
                esc.nextSilkAt=clock+0.09
                esc.silkTaps=(esc.silkTaps or 0)+1
                netSend("SilkTug",{Round=math.abs(tonumber(round) or 0),Tap=esc.silkTaps},false)
            end
        else
            esc.silkRound=nil;esc.silkTaps=0
        end
        setStatus("自动挣脱运行中")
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
        if st.autoRaid then runRaidVault() end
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
        if state.hud then hideHud(false) end
    end
    function R:stopAdvanced()
        R:advReleaseInputs()
        releaseOwned(nil)
        state.comboHeld=nil;state.reloadHeld=nil;state.driving=false;state.enterAt=0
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

local InstallPowerPanel = (function()
-- Read-only power / serum information panel (v1.8.0).
-- Game modules, PlayerState and attributes are read only on the runtime owner
-- thread. GUI jobs receive frozen string snapshots; no network requests, no
-- attribute writes and no hooks on game functions are ever installed here.
return function(R)
    local C=R.Core
    local Workspace=R.Services.Workspace
    local LABEL_KEYS={"PowerCurrent","PowerMastery","PowerPerks","SerumStatus","Teleport","SerumProb"}
    local state={
        subscription=nil,lastSubAttempt=0,offLabelSent=false,perkDetail="",
        stats={collected=0,painted=0,writes=0,skipped=0,readFailures=0,writeFailures=0,subscribes=0,unsubscribes=0,hudPaints=0},
        readErrors={},
    }
    local hud={bg=nil,lines={},count=7}
    local marker=nil
    local powerGui=nil
    local function ensurePowerGui()
        if powerGui and powerGui.Parent then return powerGui end
        local hidden=R.hiddenContainer and R.hiddenContainer(R)
        if not hidden then return nil end
        local ok,screen=pcall(function()
            local s=Instance.new("ScreenGui")
            s.Name="Obs832Power"
            s.ResetOnSpawn=false
            s.IgnoreGuiInset=true
            s.DisplayOrder=953
            s.Archivable=false
            s.Parent=hidden
            return s
        end)
        if not ok or not screen then return nil end
        powerGui=screen
        return powerGui
    end

    local function splitLines(text)
        local result={}
        for line in tostring(text or ""):gmatch("[^\n]+") do result[#result+1]=line end
        return result
    end

    local function shortText(text,limit)
        if #text<=limit then return text end
        local ok,nextIndex=pcall(utf8.offset,text,limit+1)
        local cut=(ok and nextIndex) and (nextIndex-1) or limit
        return text:sub(1,math.max(0,cut)).."…"
    end

    local function tr(text,...)
        text=tostring(text)
        local module=R:module("Localization")
        if module then
            local ok,value=pcall(module,text,...)
            if ok and type(value)=="string" then return value end
        end
        local args={...}
        return (text:gsub("{(%d+)}",function(index)
            local indexNumber=tonumber(index) or 0
            local value=args[indexNumber]
            return value~=nil and tostring(value) or tostring(index)
        end))
    end

    local function moduleOk(key,methods,fields)
        local value=R:module(key)
        if not value then return nil end
        for _,method in ipairs(methods or {}) do
            if type(value[method])~="function" then return nil end
        end
        for _,field in ipairs(fields or {}) do
            if type(value[field])~="table" then return nil end
        end
        return value
    end

    local function serverNow()
        local ok,now=pcall(function() return Workspace:GetServerTimeNow() end)
        if ok and C.finite(now) then return now end
        return os.clock()
    end

    local function formatDuration(seconds)
        seconds=math.max(0,math.floor(seconds+0.5))
        local minutes=math.floor(seconds/60)
        local rest=seconds%60
        return minutes>0 and string.format("%d分%02d秒",minutes,rest) or string.format("%d秒",rest)
    end

    -- Use Powers.Odds so percentages match the game's own Percents.Of rounding.
    -- Passing weights=nil intentionally yields the base power pool (default Weight).
    local function oddsText(weights,Powers)
        if weights~=nil and (type(weights)~="table" or not next(weights)) then return "无正权重结果（权重表为空）" end
        local rows={}
        if type(Powers.Odds)=="function" then
            local ok,result=pcall(Powers.Odds,weights)
            if ok and type(result)=="table" and type(result[1])=="table" and type(result[1].Rows)=="table" then
                for _,row in ipairs(result[1].Rows) do
                    local def=Powers.Get(row.Power)
                    if def then rows[#rows+1]={Name=tr(def.Name),Percent=tonumber(row.Percent) or 0} end
                end
            end
        end
        if #rows==0 and type(Powers.Chance)=="function" then
            for _,id in ipairs(Powers.ORDER or {}) do
                local ok,chance=pcall(Powers.Chance,id,weights)
                if ok and type(chance)=="number" and chance>0 then
                    local def=Powers.Get(id)
                    rows[#rows+1]={Name=tr(def and def.Name or id),Percent=chance*100}
                end
            end
        end
        table.sort(rows,function(a,b)
            if a.Percent==b.Percent then return a.Name<b.Name end
            return a.Percent>b.Percent
        end)
        local parts={}
        for _,row in ipairs(rows) do
            local textPct=(string.format("%.2f",row.Percent):gsub("%.00$",""))
            parts[#parts+1]=string.format("%s %s%%",row.Name,textPct)
        end
        return #parts>0 and table.concat(parts," · ") or "无正权重结果"
    end

    local function powerSummary(Powers,SerumV,character,now)
        local powerId=Powers.Of(character)
        if not powerId then return "当前能力：无（Power 属性未设置或不是已知能力）" end
        local def=Powers.Get(powerId) or {}
        local rank=Powers.Rank(character)
        local rankAttr=character:GetAttribute("PowerRank")
        local boosted=Powers.Boosted(character)==true
        local bars=Powers.BarHits(powerId,rank)
        local wear=Powers.Wear(character)
        local flags={}
        if boosted then flags[#flags+1]="PowerBoost 强化生效" end
        if character:GetAttribute("PowersOff")==true then flags[#flags+1]="能力已关闭（PowersOff）" end
        local ends=type(SerumV)=="table" and type(SerumV.Ends)=="function" and SerumV.Ends(character) or nil
        if C.finite(ends) then
            local left=ends-now
            flags[#flags+1]=left>0 and ("临时能力剩余 "..formatDuration(left)) or "临时能力到期结算中"
        end
        local emp=character:GetAttribute("EmpUntil")
        if C.finite(emp) then
            local left=emp-now
            flags[#flags+1]=left>0 and ("EMP 干扰剩余 "..formatDuration(left)) or "EMP 即将结束"
        end
        if character:GetAttribute("Cloak")~=nil then flags[#flags+1]="隐身中（Cloak）" end
        local crash=character:GetAttribute("PowerCrash")
        if C.finite(crash) and crash>now then flags[#flags+1]="反噬/虚弱剩余 "..formatDuration(crash-now) end
        local obtain=character:GetAttribute("PowerObtain")
        if C.finite(obtain) and now-obtain>=0 and now-obtain<30 then
            flags[#flags+1]=string.format("能力获取觉醒中（开始于 %.1f 秒前）",now-obtain)
        end
        return table.concat({
            string.format("当前能力：%s（%s） · %s",tr(def.Name or powerId),tostring(powerId),tostring(def.Rarity or "未知稀有度")),
            string.format("等级：Rank %s（PowerRank 属性 %s；原生 Full=%s / Boost=%s） · %s",
                tostring(rank),tostring(rankAttr),
                tostring(Powers.RANKS and Powers.RANKS.Full or 4),tostring(Powers.RANKS and Powers.RANKS.Boost or 5),
                boosted and "已强化" or "未强化"),
            string.format("完整度：Wear %d / BarHits %d（当前等级耐受损耗，非生命值）",wear,bars),
            "状态："..(#flags>0 and table.concat(flags," · ") or "正常（无临时 / EMP / 隐身 / 关闭标记）"),
        },"\n")
    end

    local function masteryText(Powers,Mastery,Perks)
        local stateMod=R:module("State")
        local book=nil
        if stateMod and type(stateMod.GetPath)=="function" then
            local ok,value=pcall(stateMod.GetPath,R.Player,"Progression",{"PowerMastery"})
            if ok and type(value)=="table" then book=value end
        end
        local current=R.Player.Character and Powers.Of(R.Player.Character)
        local rows,totalRanks,totalSteps={},0,0
        for _,id in ipairs(Powers.ORDER) do
            local def=Powers.Get(id)
            if def and (def.Weight>0 or id==current) then
                local xp=tonumber(book and book[id]) or 0
                local rank,fraction,remaining=Mastery.Progress(xp)
                rank=tonumber(rank) or 0
                remaining=tonumber(remaining) or 0
                local steps=#Mastery.Steps
                totalRanks+=rank;totalSteps+=steps
                rows[#rows+1]=string.format("%s：熟练 %d/%d 阶 · %d XP（本阶剩余 %d XP）%s",
                    tr(def.Name),rank,steps,xp,remaining,id==current and " [当前]" or "")
                if id==current then
                    local nextNeed=Mastery.Steps[rank+1] or Mastery.Max
                    local perks={}
                    if Perks and type(Perks.Step)=="function" then
                        for tier=1,steps do
                            local okPerk,perkText=pcall(Perks.Step,id,tier,true)
                            perks[#perks+1]=string.format("%d阶%s：%s",tier,tier<=rank and "✓" or "·",okPerk and tostring(perkText) or "读取失败")
                        end
                    end
                    state.perkDetail=string.format("当前能力：%s · 熟练阶数 %d / %d\n本阶经验 %d / %s（距下一阶 %d XP，进度 %d%%）\n%s",
                        tr(def.Name),rank,steps,xp,tostring(nextNeed),remaining,math.floor((tonumber(fraction) or 0)*100+0.5),
                        #perks>0 and table.concat(perks,"\n") or "PowerPerks 模块未就绪")
                end
            end
        end
        if not current then state.perkDetail="当前没有激活能力；各能力历史熟练度在失去能力后仍保留（原生规则）。" end
        local source=book and "PlayerState Progression.PowerMastery" or "未读取到同步表（暂按 0 显示）"
        return string.format("熟练度总阶数：%d / %d（来源：%s）\n%s",totalRanks,totalSteps,source,table.concat(rows,"\n"))
    end

    local selectDose
    local function serumStatusText(SerumV,Powers,character,now)
        local ends=type(SerumV.Ends)=="function" and SerumV.Ends(character) or nil
        local pending=type(SerumV.Pending)=="function" and SerumV.Pending(character) or nil
        local overdosing=type(SerumV.Overdosing)=="function" and SerumV.Overdosing(character) or nil
        local lasting
        local okPower,powerValue=pcall(Powers.Of,character)
        if C.finite(ends) then
            local left=ends-now
            lasting=left>0 and ("临时能力剩余 "..formatDuration(left).."（PowerEnds）") or "临时能力到期结算中"
        elseif okPower and powerValue then
            lasting="永久能力（无 PowerEnds 临时到期时间）"
        else
            lasting="当前无能力（或能力归属状态读取失败）"
        end
        local pendingText="无"
        if C.finite(pending) then
            local left=pending-now
            pendingText=left>0 and string.format("SerumAt 预计 %.1f 秒后生效（觉醒前摇中）",left) or "已到 SerumAt 生效时刻（动画结算中）"
        end
        local overdoseText="无"
        if C.finite(overdosing) then
            local left=overdosing-now
            overdoseText=left>0 and ("SerumOverdose 过量剩余 "..formatDuration(left)) or "SerumOverdose 过量结束结算中"
        end
        local past=type(SerumV.Past)=="function" and SerumV.Past(character) or nil
        local pastDef=past and Powers.Get(past) or nil
        return table.concat({
            "持续时间："..lasting,
            "待生效针剂："..pendingText,
            "过量状态："..overdoseText,
            "可复醒旧能力（PastPower）："..(past and tostring(pastDef and pastDef.Name or past) or "无"),
        },"\n"),selectDose(character,SerumV)
    end

    selectDose=function(character,SerumV)
        local wanted=R.settings.serumDose
        if type(wanted)=="string" and wanted~="自动（手持优先）" and type(SerumV.Dose)=="function" and SerumV.Dose(wanted) then
            return wanted
        end
        local inventory=R:module("Inventory")
        if inventory and type(inventory.GetEquippedItem)=="function" then
            local ok,item=pcall(inventory.GetEquippedItem)
            if ok and type(SerumV.Dose)=="function" and SerumV.Dose(item) then return item end
        end
        for _,item in ipairs(SerumV.ITEMS or {"SerumV","SerumV1","TempV"}) do
            if type(item)=="string" then
                local n=R.Player:GetAttribute("Doses_"..item)
                if type(n)=="number" and n>=1 then return item end
            end
        end
        return nil
    end

    local function doseText(SerumV,character,item)
        local dose=type(SerumV.Dose)=="function" and SerumV.Dose(item) or nil
        if not dose then return "针剂详情：未选中有效血清（手持非血清物品，可指定下方下拉框查看）" end
        local count=R.Player:GetAttribute(SerumV.CountAttribute(item))
        local purity=R.Player:GetAttribute(SerumV.PurityAttribute(item))
        local purities=R.Player:GetAttribute(SerumV.PuritiesAttribute(item))
        local features={}
        if dose.Temp then features[#features+1]=string.format("临时时长 %ss（特殊条件翻倍 %ss）",tostring(dose.Temp),tostring(dose.Double or 0)) end
        if dose.Boost then features[#features+1]=string.format("强化参数 Boost=%s",tostring(dose.Boost)) end
        if dose.First then features[#features+1]=string.format("新能力落点阶数 First=%s",tostring(dose.First)) end
        if dose.Bound then features[#features+1]="绑定" end
        if dose.Reawaken then features[#features+1]="复醒类" end
        if dose.Trial then features[#features+1]="体验装" end
        local lines={
            string.format("当前针剂：%s（%s）",tostring(dose.Name or item),tostring(item)),
            string.format("堆叠属性 Doses_%s=%s（单瓶/无堆叠时常为 nil，不等于背包总瓶数）",item,tostring(count)),
            string.format("纯度属性：Purity=%s · Purities=%s",tostring(purity),tostring(purities)),
            "特性："..(#features>0 and table.concat(features," · ") or "常规"),
        }
        local okRefusal,refusal=pcall(SerumV.Refusal,character,item)
        if not okRefusal then
            lines[#lines+1]="原生拒绝检查（Refusal）执行报错："..tostring(refusal)
        elseif refusal~=nil then
            lines[#lines+1]="原生拒绝原因（Refusal）："..tr(tostring(refusal))
        else
            local chance=type(SerumV.BoostChance)=="function" and SerumV.BoostChance(character,item) or nil
            if type(chance)=="number" and chance>0 then
                lines[#lines+1]=string.format("原生判定：可强化当前能力，成功率 %s%%（其余概率为过量风险）",string.format("%.0f",chance*100))
            elseif type(SerumV.CanRaise)=="function" and SerumV.CanRaise(character,item) then
                lines[#lines+1]="原生判定：可提升当前能力 1 级（CanRaise）"
            else
                lines[#lines+1]="原生判定：Refusal 未拒绝（可注射；特殊条件以服务器结果为准）"
            end
        end
        return table.concat(lines,"\n")
    end

    local function serumProbability(SerumV,Powers,doseItem)
        local pityRaw=tonumber(R.Player:GetAttribute(SerumV.USED))
        local pity=0
        if pityRaw and C.finite(pityRaw) then pity=math.max(0,math.floor(pityRaw)) end
        local pityAt=type(SerumV.PITY)=="table" and tonumber(SerumV.PITY.At) or nil
        local boostAt=type(SerumV.BOOST_PITY)=="table" and tonumber(SerumV.BOOST_PITY.At) or nil
        local lines={
            string.format("保底计数（SerumPity）：%s%s",tostring(pity),pityAt and string.format(" / 阈值 %d（RollsOnly=%s）",pityAt,tostring(SerumV.PITY.RollsOnly)) or ""),
            "保底池概率："..oddsText(type(SerumV.PITY)=="table" and SerumV.PITY.Odds or nil,Powers),
            "强化过载保护（SerumBoostPity 阈值）："..tostring(boostAt),
        }
        local item=doseItem or "SerumV"
        local dose=type(SerumV.Dose)=="function" and SerumV.Dose(item) or nil
        lines[#lines+1]=string.format("── %s（%s）──",tostring(dose and dose.Name or item),item)
        if type(SerumV.RollWeights)=="function" then
            local okBase,weights=pcall(SerumV.RollWeights,item,false,pity+1)
            if okBase then
                local isPityPool=false
                local pityOdds=type(SerumV.PITY)=="table" and SerumV.PITY.Odds or nil
                if type(weights)=="table" then
                    if weights==pityOdds then isPityPool=true
                    elseif type(pityOdds)=="table" then
                        isPityPool=true
                        for k,v in pairs(pityOdds) do if weights[k]~=v then isPityPool=false;break end end
                        for k,v in pairs(weights) do if pityOdds[k]~=v then isPityPool=false;break end end
                    end
                end
                local label=isPityPool and "下一抽触发保底池：" or "下一抽常规池（基础权重）："
                lines[#lines+1]=label..oddsText(weights,Powers)
            else
                lines[#lines+1]="常规池权重计算失败（RollWeights 报错）："..tostring(weights)
            end
            if type(SerumV.RandomV1)=="function" and SerumV.RandomV1(item) and type(SerumV.PoolAttribute)=="function" then
                local attr=SerumV.PoolAttribute(item)
                local poolValue=R.Player:GetAttribute(attr)
                if type(poolValue)=="boolean" then
                    local okPool,wPool=pcall(SerumV.RollWeights,item,poolValue,pity+1)
                    if okPool and type(wPool)=="table" then
                        lines[#lines+1]=string.format("奖池标记 %s=%s：%s",attr,tostring(poolValue),oddsText(wPool,Powers))
                    end
                end
            end
        elseif dose and type(dose.Odds)=="table" then
            lines[#lines+1]="固定权重池："..oddsText(dose.Odds,Powers)
        else
            lines[#lines+1]="SerumV.RollWeights 未就绪，暂无法计算动态池。"
        end
        if dose and type(dose.Odds)=="table" then
            lines[#lines+1]="针剂固有权重池："..oddsText(dose.Odds,Powers)
        end
        lines[#lines+1]="注：以上为客户端配置权重与本地保底计数预测，实际抽取由服务器决定。"
        return table.concat(lines,"\n")
    end

    local function removeMarker()
        if marker then
            pcall(function() marker.Visible=false end)
            pcall(function() marker:Destroy() end)
            marker=nil
        end
    end

    local function paintMarker(point)
        if not point then removeMarker();return end
        local camera=Workspace.CurrentCamera
        if not camera then removeMarker();return end
        local screen=camera:WorldToViewportPoint(point)
        if not C.vector(screen) or screen.Z<=0.05 then removeMarker();return end
        if not marker then
            local gui=ensurePowerGui()
            if not gui then return end
            local ok,frame=pcall(function()
                local f=Instance.new("Frame")
                f.Name="TeleportMarker";f.AnchorPoint=Vector2.new(0,0)
                f.BackgroundTransparency=1;f.BorderSizePixel=0;f.Size=UDim2.fromOffset(18,18)
                local stroke=Instance.new("UIStroke")
                stroke.Color=Color3.fromRGB(120,210,255);stroke.Thickness=2;stroke.Transparency=0.05
                stroke.Parent=f
                f.Visible=false;f.Parent=gui
                return f
            end)
            if not ok or not frame then return end
            marker=frame
        end
        marker.Position=UDim2.fromOffset(math.floor(screen.X-9),math.floor(screen.Y-9))
        marker.Visible=true
    end

    local function teleportText(Rules,Powers,character,now)
        if not Rules then return "瞬移模块读取中（Gameplay/Movement/Teleport）…" end
        if type(Rules.Range)~="function" or type(Rules.Cooldown)~="function" then
            return "瞬移模块接口不匹配（缺少 Range / Cooldown）"
        end
        local okRange,range=pcall(Rules.Range,character)
        local okCd,cooldown=pcall(Rules.Cooldown,character)
        local okWind,windup=pcall(function() return type(Rules.Windup)=="function" and Rules.Windup(character) or 0 end)
        if not okWind then windup=0 end
        if not okRange or not okCd then return "瞬移参数计算失败（角色状态异常）" end
        local readyRaw=character:GetAttribute("TeleportReady")
        local panicRaw=character:GetAttribute("TeleportPanicReady")
        local readyLeft=(C.finite(readyRaw) and math.max(0,readyRaw-now)) or 0
        local panicLeft=(C.finite(panicRaw) and math.max(0,panicRaw-now)) or 0
        local okBlocked,reason=pcall(function() return type(Rules.Blocked)=="function" and Rules.Blocked(character) or nil end)
        local blockedLine
        if not okBlocked then blockedLine="原生阻塞检查（Blocked）执行失败"
        elseif reason~=nil then blockedLine="原生阻塞原因（Blocked）："..tostring(reason)
        else blockedLine="原生阻塞检查未拦截（最终是否允许由服务器判定）" end
        local landingLine="落点预览：未开启（下方开关可开启镜头方向射线落点估算）"
        if R.settings.teleportPreview and character.Parent then
            local camera=Workspace.CurrentCamera
            if camera and C.vector(camera.CFrame.Position) then
                local origin=camera.CFrame.Position
                local direction=camera.CFrame.LookVector
                local params=RaycastParams.new()
                params.FilterType=Enum.RaycastFilterType.Exclude
                params.FilterDescendantsInstances={character}
                local okCast,hit=pcall(function() return Workspace:Raycast(origin,direction*range,params) end)
                local point=(okCast and hit and C.vector(hit.Position)) and hit.Position or (origin+direction*range)
                paintMarker(point)
                local root=character:FindFirstChild("HumanoidRootPart")
                local distance=root and C.vector(root.Position) and (point-root.Position).Magnitude or nil
                local hitName=(okCast and hit and hit.Instance and tostring(hit.Instance.Name)) or (okCast and hit==nil and "未命中，取最大射程点" or "地形")
                landingLine=string.format("镜头方向估算落点：%.0f, %.0f, %.0f（距自身约 %.0f 格；命中：%s；非原生落地修正点）",point.X,point.Y,point.Z,distance or 0,hitName)
            else
                removeMarker()
                landingLine="镜头未就绪，暂不计算落点"
            end
        else
            removeMarker()
        end
        local cooldownLine=readyLeft>0 and string.format("冷却中：TeleportReady 还剩 %.1f 秒",readyLeft) or "普通瞬移冷却已就绪"
        return string.format("射程 %.0f 格 · 冷却 %.2f 秒 · 前摇 %.2f 秒\n%s\n%s\n慌逃瞬移（Panic）剩余冷却：%s\n%s",
            tonumber(range) or 0,tonumber(cooldown) or 0,tonumber(windup) or 0,
            cooldownLine,blockedLine,panicLeft>0 and string.format("%.1f 秒",panicLeft) or "已就绪",landingLine)
    end

    local function readField(key,callback,fallback)
        local ok,value=pcall(callback)
        if ok and type(value)=="string" then state.readErrors[key]=nil;return value end
        local message=tostring(ok and "能力面板读取返回值不是文本" or value)
        state.stats.readFailures+=1;state.readErrors[key]=message
        R:issue("powerPanel/"..key,message)
        return fallback.."（读取失败）"
    end

    local panel={}
    local paint=nil
    local applied={}

    local function offFrame()
        local frame={}
        for _,key in ipairs(LABEL_KEYS) do frame[key]="未开启（开启「启用能力血清面板」后显示）" end
        return frame
    end

    local function syncHudVisibility()
        if R.settings.powerHud then return end
        if hud.bg then
            for _,line in ipairs(hud.lines) do pcall(function() line.Visible=false end) end
            pcall(function() hud.bg.Visible=false end)
        end
        state.hudSignature=nil
    end

    local function paintHud(frame)
        if not R.settings.powerHud then syncHudVisibility();return end
        local lines={}
        for _,line in ipairs(splitLines(frame.PowerCurrent)) do lines[#lines+1]=line end
        for _,line in ipairs(splitLines(frame.Teleport)) do
            if not line:find("落点预览",1,true) and not line:find("镜头方向估算落点",1,true) then lines[#lines+1]=line end
        end
        for _,line in ipairs(splitLines(frame.SerumStatus)) do
            if #lines>=hud.count then break end
            if not line:find("PastPower",1,true) then lines[#lines+1]=line end
        end
        local compact={}
        for i=1,math.min(#lines,hud.count) do compact[i]=shortText(lines[i],68) end
        while #compact<4 do compact[#compact+1]="" end
        local signature=table.concat(compact,"\n")
        if state.hudSignature==signature and hud.bg then return end
        if not hud.bg then
            local gui=ensurePowerGui()
            if not gui then return end
            local ok,bg,hudLabels=pcall(function()
                local bg=Instance.new("Frame")
                bg.Name="HudBg";bg.BackgroundColor3=Color3.fromRGB(10,12,18);bg.BackgroundTransparency=0.28
                bg.BorderSizePixel=0;bg.Visible=false;bg.Parent=gui
                local created={}
                for i=1,hud.count do
                    local line=Instance.new("TextLabel")
                    line.Name="HudLine"..i;line.BackgroundTransparency=1;line.BorderSizePixel=0
                    line.TextSize=14;line.Font=Enum.Font.GothamBold;line.TextColor3=Color3.fromRGB(232,236,244)
                    line.TextStrokeTransparency=0;line.TextStrokeColor3=Color3.fromRGB(0,0,0)
                    line.TextXAlignment=Enum.TextXAlignment.Left;line.AnchorPoint=Vector2.new(0,0)
                    line.Size=UDim2.fromOffset(380,18);line.Visible=false;line.Parent=gui
                    created[i]=line
                end
                return bg,created
            end)
            if not ok or not bg or not hudLabels then return end
            hud.bg=bg
            for i=1,hud.count do hud.lines[i]=hudLabels[i] end
        end
        local camera=Workspace.CurrentCamera
        local x=16
        local y=camera and math.max(70,camera.ViewportSize.Y*0.1) or 90
        hud.bg.Position=UDim2.fromOffset(x-6,y-4)
        hud.bg.Size=UDim2.fromOffset(380,hud.count*20+10)
        hud.bg.Visible=true
        for i=1,hud.count do
            local line=hud.lines[i]
            local text=compact[i] or ""
            line.Text=text
            line.Position=UDim2.fromOffset(x,y+(i-1)*20)
            line.TextColor3=i==1 and Color3.fromRGB(255,215,110) or Color3.fromRGB(232,236,244)
            line.Visible=text~=""
        end
        state.hudSignature=signature
        state.stats.hudPaints+=1
    end

    function panel.collect()
        assert(R.queue.isOwner(),"能力/血清面板数据必须在入口线程读取，不能在界面绘制协程中调用游戏模块")
        state.stats.collected+=1
        local st=R.settings
        if not st.powerPanel and not st.powerHud then
            return table.freeze(offFrame())
        end
        local character=R.Player.Character
        local Powers=moduleOk("Powers",{"Of","Get","Rank","Boosted","BarHits","Wear","Teleports"},{"RANKS"})
        local SerumV=moduleOk("SerumRules",{"Ends","Pending","Overdosing","Refusal","CanRaise","BoostChance"})
        local now=serverNow()
        local frame={}
        frame.PowerCurrent=readField("PowerCurrent",function()
            if not Powers then error("Powers 模块未就绪") end
            if not character then return "等待角色生成…" end
            return powerSummary(Powers,SerumV,character,now)
        end,"自身能力不可用")
        frame.PowerMastery=readField("PowerMastery",function()
            local Mastery=moduleOk("MasteryRules",{"Progress"})
            local Perks=moduleOk("PowerPerksRules",{"Step"})
            if not Powers or not Mastery then error("熟练度模块未就绪") end
            return masteryText(Powers,Mastery,Perks)
        end,"熟练度不可用")
        frame.PowerPerks=state.perkDetail~="" and state.perkDetail or "当前没有激活能力明细"
        frame.SerumStatus=readField("SerumStatus",function()
            if not SerumV or not Powers then error("SerumV 模块未就绪") end
            if not character then return "等待角色生成…" end
            local status,doseItem=serumStatusText(SerumV,Powers,character,now)
            return status.."\n\n"..doseText(SerumV,character,doseItem)
        end,"血清状态不可用")
        frame.Teleport=readField("Teleport",function()
            if not Powers then error("Powers 模块未就绪") end
            if not character then return "等待角色生成…" end
            if Powers.Of(character)~="Teleport" then return "瞬移预览：当前能力不是 Jumper（Teleport）" end
            return teleportText(moduleOk("TeleportRules"),Powers,character,now)
        end,"瞬移信息不可用")
        frame.SerumProb=readField("SerumProb",function()
            if not SerumV or not Powers then error("SerumV 模块未就绪") end
            local doseItem=character and selectDose(character,SerumV) or (st.serumDose~="自动（手持优先）" and st.serumDose or "SerumV")
            return serumProbability(SerumV,Powers,doseItem)
        end,"概率信息不可用")
        local frozen={}
        for _,key in ipairs(LABEL_KEYS) do frozen[key]=frame[key] end
        return table.freeze(frozen)
    end

    local function paintLabels(frame)
        state.stats.painted+=1
        if R.labelsReady and R.powerLabels then
            for _,key in ipairs(LABEL_KEYS) do
                local text=frame[key]
                assert(type(text)=="string","能力面板快照包含非文本字段："..key)
                local label=R.powerLabels[key]
                if label then
                    if applied[key]==text then state.stats.skipped+=1
                    else
                        local ok,message=pcall(label.SetText,label,text)
                        if not ok then state.stats.writeFailures+=1;error(message,0) end
                        applied[key]=text;state.stats.writes+=1
                    end
                end
            end
        end
    end

    function R:bindPowerPanelLabels(labels)
        assert(type(labels)=="table","能力面板标签表无效")
        R.powerLabels=labels
        R.labelsReady=true
        paint=R.queue.owned(paintLabels,"latest","832 power panel")
        if R.powerPanelLastFrame then paint(R.powerPanelLastFrame) end
        return true
    end

    function panel.enqueue(frame)
        if paint then paint(frame) end
    end

    function panel.snapshot()
        local copy=table.clone(state.stats)
        copy.readErrors=table.clone(state.readErrors)
        copy.hudActive=hud.bg~=nil
        copy.hudVisible=hud.bg~=nil and hud.bg.Visible==true
        copy.markerActive=marker~=nil
        return copy
    end

    function panel.guiState()
        return {gui=powerGui,bg=hud.bg,lines=hud.lines,marker=marker}
    end

    local function clearHudObjects()
        marker=nil
        if powerGui then pcall(function() powerGui:Destroy() end);powerGui=nil end
        for i=1,#hud.lines do hud.lines[i]=nil end
        hud.bg=nil
        state.hudSignature=nil
    end

    local function cleanup()
        clearHudObjects()
        applied={}
        R.powerPanelLastFrame=nil
    end
    function R:stopPowerPanel() cleanup() end
    function R:clearPowerPanelForUnload() cleanup() end

    R:every("UI/powerPanel",0.5,function()
        if not R.settings.powerPanel and not R.settings.powerHud then
            if not state.offLabelSent then
                state.offLabelSent=true
                state.perkDetail=""
                local off=table.freeze(offFrame())
                if paint then paint(off) end
                state.hudSignature=nil
                if hud.bg or marker then clearHudObjects() end
            end
            return
        end
        state.offLabelSent=false
        if not R.labelsReady and not R.settings.powerHud then return end
        local frame=panel.collect()
        R.powerPanelLastFrame=frame
        if paint then paint(frame) end
        paintHud(frame)
        syncHudVisibility()
    end,{"powerPanel","powerHud"})

    R.powerPanel=panel
    return panel
end

end)()

local BuildUI = (function()
return function(R, MakeLibrary, InstallStatus)
    local library=MakeLibrary(function(gui) R:mount(gui) end,R.queue,function() return R.focused and R.running end,function(value) R.library=value end)
    R.library=library
    library.ToggleKeybind=Enum.KeyCode.RightShift
    local window=library:CreateWindow({Title="83200528182906 · Obs",Footer="v"..R.version.." · RightShift 菜单 / F8 停止 / End 卸载",Center=true,AutoShow=true,Resizable=true})
    local tabs={}
    for _,name in ipairs({"视觉","瞄准","枪械","移动与能力","能力血清","超级速度","载具","攻击","自动化","设置"}) do tabs[name]=window:AddTab(name) end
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
        if (key=="silent" or key=="aim" or key=="trigger") and type(object.AddKeyPicker)=="function" then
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
    left:AddLabel("改准星：改写 AimProvider 取点方向，让准星指向目标（视角不变，默认）。改子弹：不改准星取点，直接改写发出的 Fire 包与本地弹道的飞行方向，让子弹从真实枪口飞到目标终点。",true)
    toggle(left,"aimHeld","自瞄按住右键生效")
    dropdown(left,"aimPart","目标部位",{"头部","躯干"})
    slider(left,"fov","FOV 像素半径",30,600)
    slider(left,"range","目标距离",50,1500)
    slider(left,"smooth","自瞄跟随速度",1,35)
    toggle(left,"prediction","移动与弹道下坠预判")
    toggle(left,"bulletTeleport","子弹传送（开火起点写到目标前）")
    left:AddLabel("预判按每把枪的弹速 / 重力 / 射程求解拦截点，发射器按游戏投掷物飞行模型计算；空中目标计入重力。",true)
    left:AddLabel("子弹传送把 Fire 包与本地子弹的开火起点移到瞄准目标前约 1.5 格，直线逼近时直接命中；服务端仍会校验视线，墙后 / 无视线时不改写。",true)
    toggle(left,"remoteFire","Remote fire（直调原生开火例程）")
    left:AddLabel("Remote fire 直接调用游戏原生开火例程发送开火包并生成本地子弹 / Hit 声明，不再合成鼠标输入；仍按枪械射速节流，并遵守可行动 / 换弹 / 空弹 / 转向就绪等原生门控；按住真实开火键时让回原生输入。",true)
    toggle(left,"bulletRay","子弹射线（3D 炫彩渐变）")
    left:AddLabel("子弹射线挂钩原生 Bullets.Fire 取起点，包裹 OnHit 取终点（命中时间对应的弹道位置或命中点；未命中时用射程终点），从起点到终点画一条关闭碰撞（CanCollide / CanQuery / CanTouch 全关）的 3D 光束，颜色为随时间流动的彩虹渐变。",true)
    toggle(left,"autoWall","Auto-Wall（自动穿墙锁定 / 开火）")
    left:AddLabel("仅当弹道可穿透墙体并到达目标时生效；需持枪，可与静默瞄准 / 自瞄 / 自动扳机叠加；穿透参数取自当前武器。",true)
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
    toggle(left,"ragebot","启用 Ragebot（默认开启远程直调开火）")
    toggle(left,"ragebotPlayers","锁定玩家")
    toggle(left,"ragebotNPCs","锁定 NPC")
    slider(left,"ragebotRange","Ragebot 锁定距离",50,2000)
    toggle(left,"ragebotWall","允许对墙后可见弹道目标开火（有遮挡检查）")
    toggle(left,"ragebotVisibleFirst","优先攻击无遮挡目标")
    toggle(left,"ragebotLaunchers","允许发射器自动开火")
    toggle(left,"ragebotStream","允许喷火器持续开火")
    toggle(left,"ragebotRemote","使用 Remote fire 直调原生开火（关则用原生扳机）")
    left:AddLabel("原理：Ragebot 在 360° 范围内按距离选择目标，通过静默瞄准同一套 AimProvider 钩子（GetAimRay / GetAimPoint / GetAimCFrame）把弹道的瞄准点、起点方向与预判锁到目标部位上，不改变视角；再自动触发开火（默认直调原生 FireOne，也可切回原生 PrimaryInput 扳机），子弹照常走 ShotAim → 弹道模拟 → Hit 声明。",true)
    left:AddLabel("提示：服务器仍会校验 Fire 包起点、视线与命中合理性；隔墙或超过射程的目标无法仅靠静默锁点稳定命中。默认只锁玩家，避免误伤普通任务目标。",true)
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
    left=tabs["能力血清"]:AddLeftGroupbox("能力状态与熟练度")
    toggle(left,"powerPanel","启用能力血清面板")
    local powerCurrentLabel=left:AddLabel("未开启（开启「启用能力血清面板」后显示）",true)
    left=tabs["能力血清"]:AddLeftGroupbox("全能力熟练度（8 能力）")
    local powerMasteryLabel=left:AddLabel("未开启",true)
    left=tabs["能力血清"]:AddLeftGroupbox("当前能力 Perks / 专长说明")
    local powerPerksLabel=left:AddLabel("当前没有激活能力明细",true)
    left:AddLabel("熟练度读取自 PlayerState Progression.PowerMastery，与原生能力菜单同源；不修改熟练度或属性。",true)
    right=tabs["能力血清"]:AddRightGroupbox("血清状态与概率")
    dropdown(right,"serumDose","针剂详情目标",{"自动（手持优先）","SerumV","SerumV1","SerumV1Lab","SerumV1Patriot","TempV","TempVTutorial","VIncubator","SerumVBound","SerumV1Bound","TempVBound","VIncubatorBound"})
    local serumStatusLabel=right:AddLabel("未开启",true)
    right=tabs["能力血清"]:AddRightGroupbox("抽取概率与保底（只读预测）")
    local serumProbLabel=right:AddLabel("未开启",true)
    right:AddLabel("概率来自客户端 SerumV 权重表与本地 SerumPity 计数预测；实际抽取结果由服务器决定。",true)
    left=tabs["能力血清"]:AddLeftGroupbox("Jumper 瞬移参数与预览")
    toggle(left,"teleportPreview","显示瞬移落点预览（镜头射线 + 屏幕标记）")
    local teleportLabel=left:AddLabel("未开启",true)
    right=tabs["能力血清"]:AddRightGroupbox("屏幕精简悬浮")
    toggle(right,"powerHud","显示屏幕精简面板（左上）")
    right:AddLabel("精简面板在屏幕左上，避开右上角威胁面板；关闭、F8 或卸载即清除绘制。",true)
    right:AddLabel("整个面板只读：不发远程请求、不写角色属性、不修改任何游戏函数。",true)
    if type(R.bindPowerPanelLabels)=="function" then
        R:bindPowerPanelLabels({PowerCurrent=powerCurrentLabel,PowerMastery=powerMasteryLabel,PowerPerks=powerPerksLabel,
            SerumStatus=serumStatusLabel,Teleport=teleportLabel,SerumProb=serumProbLabel})
    end
    left=tabs["超级速度"]:AddLeftGroupbox("1 · 极速与加速")
    toggle(left,"ssMotion","启用极速 / 起步 / 加速度配置")
    slider(left,"ssSpeedScale","四档极速倍率",0.5,3,2)
    slider(left,"ssEntry","起步速度（studs/s）",50,600)
    slider(left,"ssAccelScale","加速度倍率",0.5,5,2)
    left:AddLabel("需要 ATrain；使用游戏原来的能力键启停。关闭菜单后应用配置。",true)
    left=tabs["超级速度"]:AddLeftGroupbox("2 · 自动升档")
    toggle(left,"ssShift","启用自定义自动升档")
    slider(left,"ssStrideAt","Stride 升档时间（秒）",0.1,10,2)
    slider(left,"ssMachAt","Mach 升档时间（秒）",0.2,20,2)
    slider(left,"ssHyperAt","Hyper 升档时间（秒）",0.3,30,2)
    dropdown(left,"ssMaxStage","最高自动档",{"Burst","Stride","Mach","Hyper"})
    left:AddLabel("升档时间须依次递增；Hyper 仍需要原有强化状态。",true)
    right=tabs["超级速度"]:AddRightGroupbox("固定心率 / 原生状态")
    toggle(right,"heartLock","固定心率（仅本地读数）")
    slider(right,"heartBpm","固定心率 BPM",70,200)
    local speedAbilityLabel=right:AddLabel("适配已关闭",true)
    right:AddLabel("同步影响本地心率 HUD；下方同时显示原生心率，不阻止服务器心脏病。",true)
    right:AddLabel("ATrain 奔跑时，地面驱动和导航暂时让路。",true)
    right=tabs["超级速度"]:AddRightGroupbox("10 · 急停 / 甩尾 / 转向")
    toggle(right,"ssHandling","启用操控配置")
    slider(right,"ssTurnScale","转向倍率",0.5,4,2)
    slider(right,"ssBrakeScale","减速力度倍率",0.5,4,2)
    slider(right,"ssStopTime","急停基准时长（秒）",0.08,1.5,2)
    slider(right,"ssDriftTurn","甩尾转向比例",0.05,1,2)
    slider(right,"ssDriftHold","进入甩尾所需奔跑时间（秒）",0,10,2)
    slider(right,"ssDriftTime","甩尾持续时长倍率",0.25,2,2)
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
    toggle(left,"autoRaid","自动 Raid：撬锁提示 / 金库取物")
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
    left:AddLabel("自动 Raid 的撬环 / 烧焊仍由原生界面或服务器校验，被拒绝会显示在状态中。",true)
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
        if type(setclipboard)=="function" then setclipboard(encoded) else print("[832 Obs] "..encoded) end
    end)
    right=tabs["设置"]:AddRightGroupbox("控制")
    toggle(right,"showKeybinds","显示 Keybinds 悬浮面板")
    right:AddLabel("Obs Keybinds 悬浮列表（可拖动）；关闭后隐藏，快捷键默认全部为 None。",true)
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
    R.statusRenderer=InstallStatus(R,{status=statusLabel,job=jobLabel,gun=gunLabel,fist=fistLabel,melee=meleeLabel,profile=profileLabel,speed=speedAbilityLabel,car=carLabel})
    applyKeybindPanel()
    library:Notify("已加载 · 16 项功能分组 · RightShift 菜单",5)
end

end)()

local Start = (function()
return function(Core, NewScheduler, MakeLibrary, InstallCombat, InstallWorld, InstallMotion, InstallAutomation, InstallSupport, BuildUI, NewUIContext, MakeMeleeSweep, InstallSuperSpeed, InstallConfiguration, InstallStatus, InstallCharacterControl, InstallAdvanced, environment, InstallPowerPanel)
    local KEY = "__Place83200528182906Obs"
    if game.PlaceId ~= 83200528182906 then warn("[832 Obs] PlaceId 不匹配，已停止初始化"); return end
    local uiContext=NewUIContext()
    local previous = environment[KEY]
    if type(previous) == "table" and type(previous.Unload) == "function" then
        local ok, message = pcall(previous.Unload, previous)
        if not ok or previous.running or previous.cleanupIncomplete then warn("[832 Obs] 旧实例未完成卸载：" .. tostring(message)); return end
    end
    local deadline = os.clock()+15
    local Players = game:GetService("Players")
    while (not game:IsLoaded() or not Players.LocalPlayer) and os.clock()<deadline do task.wait(0.1) end
    if not game:IsLoaded() or not Players.LocalPlayer then warn("[832 Obs] 等待加载超时"); return end
    local R: {[string]: any} = {running=true,version="1.13.2",focused=true,connections={},nativeTasks={},modules={},requests={},issues={},status={},uiContext=uiContext,MakeMeleeSweep=MakeMeleeSweep,
        controls={},loops={},lastWarning={},ledger=Core.makeLedger(),Core=Core,settings={
            esp=false,espPlayers=true,espNPCs=true,espLoot=true,espVehicles=true,espTasks=true,espAirdrops=true,espPowerBoxes=true,espRange=1400,
            aim=false,silent=false,silentMode="改准星",autoCombat=false,trigger=false,autoScope=false,aimHeld=true,aimPart="头部",fov=160,range=700,smooth=12,
            teamCheck=true,wallCheck=true,autoWall=false,prediction=true,bulletTeleport=false,remoteFire=false,bulletRay=false,showFov=true,ragebot=false,ragebotPlayers=true,ragebotNPCs=false,ragebotWall=true,ragebotVisibleFirst=true,ragebotLaunchers=false,ragebotStream=false,ragebotRemote=true,ragebotRange=700,weaponMods=false,fullAuto=false,rateScale=1,reloadScale=1,recoilScale=1,spreadScale=1,
            wallPreview=false,minDamage=1,speed=false,walkSpeed=32,jump=false,jumpPower=65,bhop=false,
            tk=false,tkAutoGrab=false,tkThrow=false,tkMode="物体优先",laser=false,laserFire=false,vehicle=false,vehicleScale=1.5,vehicleBrake=1.3,
            farm=false,farmDistance=35,robbery=false,tasks=false,loot=false,pocket=false,lockpick=false,autoNavigate=false,navMoveMode="原生 Humanoid:Move",
            farmRange=400,interactRange=180,lowHealth=20,autoEquip=false,farmWeapon="",taskId="",taskPreset="不指定",manager=false,routeMode="任务 → 抢劫 → 搜刮 → NPC",routeLoop=true,
            infiniteStamina=false,quickInteract=false,quickHold=0.05,fistRange=false,fistScale=2,meleeRange=false,meleeScale=2,
            fistSpeed=false,fistInterval=2,fistAction=2,fistRecovery=0.5,
            heartLock=false,heartBpm=70,
            ssMotion=false,ssShift=false,ssHandling=false,ssSpeedScale=1,ssEntry=210,ssAccelScale=1,ssStrideAt=1.6,ssMachAt=5,ssHyperAt=8,ssMaxStage="Hyper",
            ssTurnScale=1,ssBrakeScale=1,ssStopTime=0.55,ssDriftTurn=0.25,ssDriftHold=5,ssDriftTime=1,profileName="默认",profileChoice="默认",showKeybinds=false,
            -- v1.4 advanced / aggressive additions (default OFF)
            autoRaid=false,autoSerumBox=false,autoPowerBox=false,autoAirdrop=false,autoBank=false,autoDoor=false,autoCuff=false,
            autoEscape=false,autoMugging=false,autoExit=false,advRange=12,lootPriority=false,autoSafes=false,
            lockpickPerfect=false,pocketPerfect=false,testFlags=false,skillNoCooldown=false,
            autoPowers=false,autoCloak=false,autoTrain=false,autoSilk=false,teleportAim=false,skillSilentAim=false,flightUseGear=false,powerRange=80,
            autoThrow=false,autoCombo=false,infiniteAmmo=false,smartTarget=false,
            zeroGunSway=false,weaponDamageScale=1,weaponHeadScale=1,weaponPierce=0,weaponProjectileScale=1,weaponPelletScale=1,weaponRangeScale=1,
            autoVehicle=false,autoDrive=false,threatPanel=false,threatRange=120,
            -- v1.8 read-only power / serum panel (default OFF, no network or hooks)
            powerPanel=false,powerHud=false,teleportPreview=false,serumDose="自动（手持优先）",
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
        SpeedClient="Client/SuperSpeed",SpeedRules="Gameplay/Movement/SuperSpeed",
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
        SerumRules="Gameplay/Weapons/SerumV",MasteryRules="Gameplay/Progression/PowerMastery",
        TeleportRules="Gameplay/Movement/Teleport",PowerPerksRules="Client/PowerPerks",Localization="Utility/Localization"}
    R.paths=paths
    function R:issue(key,message)
        message=tostring(message)
        self.issues[key]=message
        if self.lastWarning[key]~=message then self.lastWarning[key]=message; warn("[832 Obs/"..key.."] "..message) end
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
        error("无法挂载 Obs 界面")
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
    R.values=type(R.values)=="table" and R.values or {};R.values.silentMode={"改准星","改子弹"}
    R.stopKeys={"aim","silent","autoCombat","trigger","autoWall","weaponMods","fullAuto","bulletTeleport","remoteFire","bulletRay","ragebot","fistRange","fistSpeed","meleeRange","speed","jump","bhop","tk","laser","vehicle","farm","robbery","tasks","loot","pocket","lockpick","manager","infiniteStamina","quickInteract","autoNavigate","ssMotion","ssShift","ssHandling","heartLock",
        "autoRaid","autoSerumBox","autoPowerBox","autoAirdrop","autoBank","autoDoor","autoCuff","autoEscape","autoMugging","autoExit",
        "lootPriority","autoSafes","lockpickPerfect","pocketPerfect","testFlags","skillNoCooldown","autoPowers","autoCloak","autoTrain","autoSilk","teleportAim","skillSilentAim","flightUseGear",
        "autoThrow","autoCombo","infiniteAmmo","smartTarget","zeroGunSway","autoVehicle","autoDrive","threatPanel","powerPanel","powerHud","teleportPreview"}
    function R:Stop(keepReset)
        local keys=self.stopKeys
        for _,name in ipairs(keys) do self.settings[name]=false end
        if not keepReset and self.cancelReset then self:cancelReset() end
        self.pause=false
        for _,method in ipairs({"releaseInputs","unwatchPrimaryInput","stopBulletRay","restoreHeart","restoreSuperSpeed","restoreMelee","stopNavigation","stopMotion","clearMinigames","endPrompt","stopAdvanced","stopSupport","stopPowerPanel"}) do
            if self[method] then
                local ok,message=pcall(self[method],self)
                if not ok then self:issue("stop/"..method,message) end
            end
        end
        for _,group in ipairs({"aim","gun","vehicle","motion","mini","adv","teleport","ray","silentBullet"}) do self.ledger:restore(group) end
        self.pendingControls={};for _,name in ipairs(keys) do self.pendingControls[name]=false end
        self.revision=(self.revision or 0)+1
        self.automationStatus="已停止"
        self.status.RemoteFire=nil;self.remoteFacing=nil;self.status.BulletRay=nil;self.ragebotTarget=nil;self.status.Ragebot=nil
    end
    function R:Unload()
        if self.unloading then return end
        self.unloading=true
        self:Stop()
        self.running=false
        if self.clearPowerPanelForUnload then pcall(self.clearPowerPanelForUnload,self) end
        for _,connection in ipairs(self.connections) do pcall(function()connection:Disconnect()end) end
        self.cleanupIncomplete=self.staminaHook~=nil or self.primaryWatch~=nil or self.ledger.Groups.ray~=nil or self.meleeHook~=nil or self.superSpeedHook~=nil or self.heartHook~=nil or self.groundDrive~=nil or self.ledger.Groups.teleport~=nil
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
            automation=self.automationStatus,target=self.target and self.target.Model.Name or nil,settings=table.clone(self.settings),queue=self.queue.snapshot(),uiContext=self.uiContext.snapshot(),statusUI=self.statusRenderer and self.statusRenderer.snapshot() or nil,powerPanel=self.powerPanel and self.powerPanel.snapshot() or nil}
    end
    InstallWorld(R);InstallCombat(R);InstallMotion(R);InstallAutomation(R);InstallSupport(R);InstallSuperSpeed(R);InstallConfiguration(R);InstallCharacterControl(R);InstallAdvanced(R)
    if type(InstallPowerPanel)=="function" then InstallPowerPanel(R) end
    environment[KEY]=R
    R:connect(R.Services.Input.WindowFocusReleased,function()
        R.focused=false;R:releaseInputs();R:stopNavigation();R:releaseGroundDrive()
    end,true)
    R:connect(R.Services.Input.WindowFocused,function() R.focused=true end,true)
    R:connect(R.Player.CharacterAdded,function() R.target=nil;R:releaseInputs();R:stopNavigation();R:stopMotion();assert(R:restoreHeart(),"重生时心率读数接口恢复失败");assert(R:restoreSuperSpeed(),"重生时超级速度引用恢复失败");assert(R:restoreMelee(),"重生时拳头引用恢复失败");R.ledger:restore("gun");if R.advReset then R:advReset() end end,true)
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
                                ["advanced/hud"]=true,["UI/powerPanel"]=true,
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
                        if name=="powers/superSpeed" then pcall(R.restoreSuperSpeed,R) end
                        if name=="character/heart" then pcall(R.restoreHeart,R) end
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
local runtime = Start(Core, NewScheduler, MakeLibrary, InstallCombat, InstallWorld, InstallMotion, InstallAutomation, InstallSupport, BuildUI, NewUIContext, MakeMeleeSweep, InstallSuperSpeed, InstallConfiguration, InstallStatus, InstallCharacterControl, InstallAdvanced, environment, InstallPowerPanel)
if runtime and runtime.running then runtime:Run() end
return runtime
