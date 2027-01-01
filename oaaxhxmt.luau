-- Place 83200528182906 · Zenth UI (Aether slim) 1.17.25-zenth · RightShift / F8 stop / End unload
--!nolint
-- Maintained sources: Place_83200528182906-analysis/practical/README.md
-- Zenth UI: https://github.com/ZenthHub/zenth-ui (vendor-zenth/library_slim.lua, sha256 in vendor-zenth/SOURCE.json)
-- Adapter patch: AddInput blur-commit opt-in (CommitOnBlur); remote icon pack fetch disabled in zenth-adapter.luau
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
local Lib: {[string]: any}={Version="4.0.0",Name="Aether",ConfigFolder="Aether",Flags={},Options={},Toggles={},Registry={},Connections={},Keybinds={},Panels={},Rainbows={},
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
				local n=key.Name if (key.EnumType :: any)==Enum.UserInputType then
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
		box.FocusLost:Connect(function (enter)Tween(stroke,{Color=Lib.Theme.Stroke,Transparency=0.3},0.1)if info.Finished and not enter and not info.CommitOnBlur then return end box.Text=Clean(box.Text)obj.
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
		if not p.Key then return false end if typeof(p.Key)=="EnumItem"and (p.Key.EnumType :: any)==Enum.UserInputType then return input.UserInputType==p.Key end return input.KeyCode==p.Key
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
					;(modal :: any):SaveLayout()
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
			if cfg.Resizable~=false and (tonumber(saved.w) :: number) and tonumber(saved.h) then
				local nw=math.max(defMin.X,(tonumber(saved.w) :: number))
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
		"EnumItem"and (k.EnumType :: any)==Enum.KeyCode)and k or Enum.KeyCode.Unknown end})
		menu:AddLabel("Minimize keybind"):AddKeyPicker("MinimizeKey",{Default=(Lib.MinimizeKey and Lib.MinimizeKey~=Enum.KeyCode.Unknown)and Lib.MinimizeKey.Name or "None",Mode="Always",ChangedCallback=function (k)Lib.MinimizeKey=(typeof(k)==
		"EnumItem"and (k.EnumType :: any)==Enum.KeyCode)and k or Enum.KeyCode.Unknown end})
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
		Type="warn"})return end local pick=pool[math.random(1,math.min(#pool,10))];(Lib :: any):JoinServer(game.PlaceId,pick.id,"a server with "..pick.playing.." players")end)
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
			local rem=(tonumber(ki.expiresAt) :: number)-os.time()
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
local MakeLibrary = (function()
-- Zenth UI (Aether slim) ⇄ Obsidian 风格 Library 门面。
-- BuildUI 只通过该门面调用 CreateWindow / Notify / OnUnload / Unload / KeybindFrame。
-- 外层作用域需提供 LoadZenthLibrary()：返回一份全新的 Zenth Lib 表（每次调用重新创建）。
return function(__mount, __scheduler, __canToggle, __capture)
    local Lib = LoadZenthLibrary()
    assert(type(Lib) == "table", "Zenth UI 库加载失败")
    -- 不从 GitHub 拉取图标包并用 loadstring 执行远端代码；图标退化为字母占位。
    Lib.IconSources = {}
    -- 关闭常驻屏幕的悬浮胶囊按钮（RightShift 菜单已足够，减少画面元素）。
    Lib.ShowPill = false

    local compat = {Unloaded = false, Toggled = false, KeybindFrame = nil}
    setmetatable(compat, {
        __newindex = function(self, key, value)
            rawset(self, key, value)
            if key == "ToggleKeybind" then Lib.ToggleKey = value end
        end,
    })

    -- 同步「菜单是否打开」给 runtime 的 R:blocked()，以及卸载状态。
    local rawSetVisible = Lib.SetVisible
    function Lib:SetVisible(state)
        local ok, message = pcall(rawSetVisible, self, state)
        compat.Toggled = self.Visible == true
        if not ok then error(message, 0) end
    end
    local rawUnload = Lib.Unload
    function Lib:Unload()
        if self.Unloaded then
            compat.Unloaded, compat.Toggled = true, false
            return
        end
        rawUnload(self)
        compat.Unloaded, compat.Toggled = true, false
    end
    -- 界面暂停/失焦/停止后不响应 RightShift 显隐（与 Old Library 一样由 __canToggle 闸门控制）。
    if type(__canToggle) == "function" then
        local rawToggleVisible = Lib.ToggleVisible
        function Lib:ToggleVisible()
            if not __canToggle() then return end
            rawToggleVisible(self)
        end
    end

    -- Keybinds 悬浮列表：ui.luau 通过 library.KeybindFrame.Visible 控制显隐。
    local keybindVisible = false
    local keybindFrame = {}
    setmetatable(keybindFrame, {
        __index = function(_, key)
            if key == "Visible" then return keybindVisible end
            return nil
        end,
        __newindex = function(frame, key, value)
            if key == "Visible" then
                keybindVisible = value == true
                local list = Lib.KeybindList
                if list and type(list.SetVisible) == "function" then pcall(list.SetVisible, list, keybindVisible) end
            else
                rawset(frame, key, value)
            end
        end,
    })
    compat.KeybindFrame = keybindFrame

    function compat:UpdateKeybindFrame()
        local list = Lib.KeybindList
        if list and type(list.SetVisible) == "function" then pcall(list.SetVisible, list, keybindVisible) end
    end

    function compat:Notify(text, duration)
        local info
        if type(text) == "table" then info = text else info = {Title = "83200528182906", Text = tostring(text)} end
        if info.Duration == nil and type(duration) == "number" then info.Duration = duration end
        if info.Type == nil then info.Type = "info" end
        pcall(Lib.Notify, Lib, info)
    end

    function compat:OnUnload(callback)
        Lib.OnUnload = callback
    end

    function compat:Unload()
        Lib:Unload()
        compat.Unloaded = true
        compat.Toggled = false
    end

    function compat:CreateWindow(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local window = Lib:CreateWindow({
            Title = cfg.Title or "超级",
            Subtitle = cfg.Footer or "",
            Icon = "layout-grid",
            ToggleKey = self.ToggleKeybind or Enum.KeyCode.RightShift,
            Folder = "Place83200528182906Zenth",
            Sidebar = "full",
            Accent = Color3.fromRGB(139, 92, 246),
            MinSize = Vector2.new(400, 280),
        })
        assert(window, "Zenth UI 创建窗口失败")
        -- Zenth 自带设置页（主题 / 缩放 / 配置）与 Keybind 悬浮列表，均为可选。
        pcall(function() if type(Lib.BuildSettingsTab) == "function" then Lib:BuildSettingsTab(window) end end)
        pcall(function()
            if type(Lib.CreateKeybindList) == "function" and not Lib.KeybindList then
                Lib:CreateKeybindList({Position = UDim2.new(0, 10, 0.64, 0)})
            end
        end)
        pcall(function() Lib:SetVisible(true) end)
        compat.Toggled = Lib.Visible == true
        if type(__mount) == "function" and Lib.Gui then __mount(Lib.Gui) end
        return window
    end

    if type(__capture) == "function" then pcall(__capture, compat) end
    return compat
end

end)()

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
    local function Intersect(p34: any, p35, p36: any, p37: vector, p38: number, _isBody: boolean, p40: number, p41) -- Line: 100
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

    local function BoxesOf(p62: any, p63) -- Line: 150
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
        if self.stopPayloadCorridor then pcall(self.stopPayloadCorridor, self) end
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
    -- FPS boost only switches the local Roblox render quality to the lowest
    -- explicit (mobile-class) level. It never edits Workspace streaming radius,
    -- StreamingEnabled or any other load-distance configuration.
    local function gameQualitySettings()
        local service=R.Services.UserGameSettings
        if service then return service end
        if type(UserSettings)=="function" then
            local ok,user=pcall(UserSettings)
            if ok and user then
                local got,value=pcall(function() return user:GetService("UserGameSettings") end)
                if not got or not value then got,value=pcall(function() return user.GameSettings end) end
                if got and value then R.Services.UserGameSettings=value;return value end
            end
        end
        return nil
    end
    local function renderQualitySettings()
        if type(settings)=="function" then
            local ok,render=pcall(function() return settings().Rendering end)
            if ok and render then return render end
        end
        local ok,service=pcall(function() return game:GetService("RenderSettings") end)
        if ok and service then return service end
        return nil
    end
    local function captureFpsQuality()
        local original={}
        local gs=gameQualitySettings()
        if gs then
            local ok,value=pcall(function() return gs.SavedQualityLevel end)
            if ok then original.Saved=value end
        end
        local rs=renderQualitySettings()
        if rs then
            local ok,value=pcall(function() return rs.QualityLevel end)
            if ok then original.Render=value end
        end
        return original
    end
    function R:applyFpsQuality()
        if self.fpsQualityActive then return true end
        local original=captureFpsQuality()
        local gs=gameQualitySettings()
        local rs=renderQualitySettings()
        if not gs and not rs then
            self.status.FPS="当前执行器不支持修改 Roblox 画质"
            return false
        end
        if original.Saved==nil and original.Render==nil then
            self.status.FPS="无法读取当前 Roblox 画质，已取消修改"
            return false
        end
        local savedTarget=Enum and Enum.SavedQualitySetting and Enum.SavedQualitySetting.QualityLevel1
        local renderTarget=Enum and Enum.QualityLevel and Enum.QualityLevel.Level01
        local applied=false
        if gs and original.Saved~=nil and savedTarget~=nil then
            local ok=pcall(function() gs.SavedQualityLevel=savedTarget end)
            if ok then applied=true end
        end
        if rs and original.Render~=nil then
            local ok=pcall(function() rs.QualityLevel=renderTarget or 1 end)
            if ok then applied=true end
        end
        if not applied then
            self.status.FPS="Roblox 画质修改被当前执行器拒绝"
            return false
        end
        self.fpsQualityOriginal=original
        self.fpsQualityActive=true
        self.status.FPS="画质 Level1（手机档）· 加载距离未改"
        return true
    end
    function R:restoreFpsQuality()
        local original=self.fpsQualityOriginal
        self.fpsQualityActive=false
        self.fpsQualityOriginal=nil
        if original then
            local gs=gameQualitySettings()
            if gs and original.Saved~=nil then pcall(function() gs.SavedQualityLevel=original.Saved end) end
            local rs=renderQualitySettings()
            if rs and original.Render~=nil then pcall(function() rs.QualityLevel=original.Render end) end
        end
        self.status.FPS=nil
    end
    R.stopFpsBoost=function(self) self:restoreFpsQuality() end
    R:every("world/fpsBoost",0.25,function()
        if R.settings.fpsBoost then
            if not R.fpsQualityActive then
                if not R:applyFpsQuality() then R:off("fpsBoost",R.status.FPS or "FPS 优化不可用") end
            end
        elseif R.fpsQualityActive or R.fpsQualityOriginal then
            R:restoreFpsQuality()
        end
    end,{"fpsBoost"})
    local prior=R.onSetting
    R.onSetting=function(self,name,value)
        if prior then prior(self,name,value) end
        if name=="esp" and not value then self:clearESP() end
        if name=="fpsBoost" then
            if value then
                if not self:applyFpsQuality() then self:off("fpsBoost",self.status.FPS or "FPS 优化不可用") end
            else
                self:restoreFpsQuality()
            end
        end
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
        local now=os.clock()
        local tracks=self.motionTracks
        if not tracks then tracks={};self.motionTracks=tracks end
        local velocity=entry.Root and entry.Root.AssemblyLinearVelocity
        local replication=self:module("Replication")
        if replication and type(replication.GetVelocity)=="function" then
            local ok,value=pcall(replication.GetVelocity,entry.Model)
            if ok and C.vector(value) then velocity=value end
        end
        if not C.vector(velocity) then velocity=Vector3.new(0,0,0) end
        -- Fallback visual velocity from the aim part's own rendered pose history.
        -- Some custom-replicated entities expose no velocity sample at all (nil or
        -- zero, anchored root moved by CFrame), which silently turns movement lead
        -- into zero; use the recent position delta in that case (or when the
        -- replicated sample is clearly stale/slower than live visible motion).
        local position=part and part.Position
        if C.vector(position) then
            local sample=tracks[part]
            if not sample then
                tracks[part]={At=now,Pos=position}
            else
                local age=now-(sample.At or now)
                if age>=0.06 then
                    local measured=Vector3.new((position.X-sample.Pos.X)/age,(position.Y-sample.Pos.Y)/age,(position.Z-sample.Pos.Z)/age)
                    if C.vector(measured) and measured.Magnitude<=400 then
                        sample.Vel=measured;sample.VelAt=now
                    end
                    sample.At=now;sample.Pos=position
                end
                if sample.Vel and now-(sample.VelAt or 0)<=0.3 then
                    local history=sample.Vel
                    local speed=velocity.Magnitude
                    if speed<1 or (history.Magnitude>3 and speed<history.Magnitude*0.35) then
                        velocity=history
                    end
                end
            end
        end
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
    -- originOverride lets silent "改子弹" re-solve the aim point at the fire
    -- instant from the real packet origin O instead of the cached muzzle.
    -- ignoreTeleport forces the full-flight lead model for a bullet that really
    -- flies (改子弹), even if the fast-forward teleport option is also enabled.
    function R:predictPoint(entry,part,gun,originOverride,ignoreTeleport)
        local raw=part.Position
        local origin=C.vector(originOverride) and originOverride or self:aimOrigin(gun)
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
        if not ignoreTeleport and self.settings.bulletTeleport and bulletTeleportable(gun) then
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
        if R:blocked() then R:restoreSilentBulletHooks();if R.ledger.Groups.aim then R.ledger:restore("aim") end;R.target=nil;R.autoWallTarget=nil;R:releaseInputs();return end
        local st=R.settings
        local taskFight=R.taskNeedsKill and R:taskNeedsKill()
        if not (st.aim or st.silent or st.ragebot or st.autoCombat or st.trigger or st.autoWall or st.farm or st.manager or st.tk or st.laser or st.wallPreview or R.advAimEnabled or st.smartTarget or st.autoThrow or st.autoCombo or st.autoPowers or st.autoCloak or st.autoTrain or st.autoSilk or st.teleportAim or st.skillSilentAim or st.bulletTeleport or st.muzzlePeek or st.muzzleExtend or taskFight) then R:restoreSilentBulletHooks();if R.ledger.Groups.aim then R.ledger:restore("aim") end;R.target=nil;R.ragebotTarget=nil;R.autoWallTarget=nil;return end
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
        local st=self.settings
        if (st.silent or st.ragebot) and st.silentMode=="改子弹" and st.bulletTeleportMode=="改包传送" then return nil end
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
    -- Shared Network.Send chain coordinator.
    -- Howitzer (channel "Howitzer") and teleport/closeDir/silentBullet (Weapons Fire,
    -- mutually exclusive with one another) all share network.Send. Previously each
    -- group overwrote network.Send independently and asserted ledger:owned, while
    -- ensureHowitzerGrabHook re-wrapped network.Send on top every 0.2s. That made the
    -- next combat/targets tick throw "改子弹模式接口所有权改变" and disabled 26 combat
    -- switches at once. One per-instance chain composes cached layer closures in a
    -- fixed order (howitzerGrab innermost -> teleport -> closeDir -> silentBullet
    -- outermost) and mirrors ledger entries so ledger:owned(group) is true while
    -- active, and ledger:restore(group) unlinks only that layer (entry.Original is
    -- the cached chain function without this layer). No per-tick field writes when
    -- the composed top function has not changed.
    local NET_SEND_LAYERS={"howitzerGrab","teleport","closeDir","silentBullet"}
    local netSendLayerFactories={}
    local function netSendChainState(self,network)
        local st=self.netSendChain
        if st and st.Network==network and type(st.Base)=="function" then
            if network.Send~=self.netSendTop and not st.Known[network.Send] then
                st.Base=network.Send
                st.Known={[st.Base]=true}
                st.Desired={}
                st.Cache={}
                for _,key in ipairs(NET_SEND_LAYERS) do
                    local entries=self.ledger.Groups[key]
                    if entries then
                        local kept={}
                        for i=1,#entries do
                            local e=entries[i]
                            if not (e.Object==network and e.Key=="Send") then kept[#kept+1]=e end
                        end
                        self.ledger.Groups[key]=#kept>0 and kept or nil
                    end
                end
            end
            return st
        end
        st={Network=network,Base=network.Send,Desired={},Cache={},Known={}}
        if type(st.Base)=="function" then st.Known[st.Base]=true end
        self.netSendChain=st
        self.netSendTop=nil
        return st
    end
    function R:syncNetworkSendChain(network)
        network=network or self:module("Network")
        if type(network)~="table" or type(network.Send)~="function" then return false end
        local st=netSendChainState(self,network)
        local function wrapLayer(key,nextFn)
            local byNext=st.Cache[key]
            if not byNext then byNext={};st.Cache[key]=byNext end
            local hit=byNext[nextFn]
            if hit then return hit end
            local factory=netSendLayerFactories[key]
            assert(type(factory)=="function","缺少 Network.Send 层工厂: "..tostring(key))
            local fn=factory(network,nextFn)
            assert(type(fn)=="function","Network.Send 层工厂返回非函数: "..tostring(key))
            byNext[nextFn]=fn
            st.Known[fn]=true
            return fn
        end
        local function build(skipKey)
            local fn=st.Base
            for _,key in ipairs(NET_SEND_LAYERS) do
                if key~=skipKey and st.Desired[key] then fn=wrapLayer(key,fn) end
            end
            return fn
        end
        local top=build(nil)
        if network.Send~=top then network.Send=top end
        assert(network.Send==top,"Network.Send 写入回读失败")
        self.netSendTop=top
        for _,key in ipairs(NET_SEND_LAYERS) do
            local entries=self.ledger.Groups[key]
            if st.Desired[key] then
                local sendEntry=nil
                local kept={}
                for i=1,#(entries or {}) do
                    local e=entries[i]
                    if e.Object==network and e.Key=="Send" then
                        if not sendEntry then sendEntry=e end
                    else
                        kept[#kept+1]=e
                    end
                end
                sendEntry=sendEntry or {}
                sendEntry.Object,sendEntry.Key,sendEntry.Original,sendEntry.Value=network,"Send",build(key),top
                kept[#kept+1]=sendEntry
                self.ledger.Groups[key]=kept
            elseif entries then
                local kept={}
                for i=1,#entries do
                    local e=entries[i]
                    if not (e.Object==network and e.Key=="Send") then kept[#kept+1]=e end
                end
                self.ledger.Groups[key]=#kept>0 and kept or nil
            end
        end
        return true
    end
    function R:setNetworkSendLayer(group,active,network)
        network=network or self:module("Network")
        if type(network)~="table" then return false end
        local st=netSendChainState(self,network)
        local previous=st.Desired[group]==true
        st.Desired[group]=active==true
        local ok,message=pcall(function() self:syncNetworkSendChain(network) end)
        if not ok then
            st.Desired[group]=previous
            pcall(function() self:syncNetworkSendChain(network) end)
            error(message,0)
        end
        return true
    end
    function R:resetNetworkSendChain()
        local st=self.netSendChain
        self.netSendChain=nil
        self.netSendTop=nil
        if st and type(st.Network)=="table" and type(st.Base)=="function" then
            if st.Known[st.Network.Send] or st.Network.Send==st.Base then
                pcall(function() st.Network.Send=st.Base end)
            end
        end
    end

    netSendLayerFactories.teleport=function(network,nextFn)
        return function(a1,a2,a3,a4,a5)
            local networkSelf,channel,payload,extra1,extra2
            if a1==network then
                networkSelf,channel,payload,extra1,extra2=a1,a2,a3,a4,a5
            else
                networkSelf,channel,payload,extra1,extra2=nil,a1,a2,a3,a4
            end
            local called,shifted=pcall(R.teleportPacket,R,channel,payload)
            local targetPayload=(called and shifted) and shifted or payload
            if networkSelf then return nextFn(networkSelf,channel,targetPayload,extra1,extra2) end
            return nextFn(channel,targetPayload,extra1,extra2)
        end
    end
    function R:installTeleportHooks()
        local network=self:module("Network")
        local presentation=self:module("GunPresentation")
        if not (type(network)=="table" and type(network.Send)=="function"
            and type(presentation)=="table" and type(presentation.Shot)=="function") then
            return false
        end
        self.sendShotInstalled=self.sendShotInstalled or {}
        local currentShot=self.sendShotInstalled.teleport
        local ok,message=pcall(function()
            if not (currentShot and currentShot.Presentation==presentation and currentShot.Network==network
                and presentation.Shot==currentShot.Fn and self.ledger.Groups.teleport) then
                if self.ledger.Groups.teleport then self.ledger:restore("teleport") end
                local nativeShot=presentation.Shot
                local shotFn=function(a1,a2,a3,a4,a5,a6,a7,a8,a9)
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
                end
                self:patch("teleport",presentation,"Shot",shotFn)
                currentShot={Presentation=presentation,Network=network,Fn=shotFn}
                self.sendShotInstalled.teleport=currentShot
            end
            self:setNetworkSendLayer("teleport",true,network)
        end)
        if not ok then
            self.sendShotInstalled.teleport=nil
            if self.ledger.Groups.teleport then self.ledger:restore("teleport") end
            local okN,curNet=pcall(function() return self:module("Network") end)
            if okN and type(curNet)=="table" then pcall(function() self:setNetworkSendLayer("teleport",false,curNet) end) end
            self:issue("teleport",message)
            return false
        end
        return true
    end
    function R:restoreTeleportHooks()
        self.teleportShot=nil
        if self.sendShotInstalled then self.sendShotInstalled.teleport=nil end
        if self.ledger.Groups.teleport then self.ledger:restore("teleport") end
        local okN,network=pcall(function() return self:module("Network") end)
        if okN and type(network)=="table" then pcall(function() self:setNetworkSendLayer("teleport",false,network) end) end
        return true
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
        local st=R.settings
        local closeMuzzleMode=st.bulletTeleport and st.bulletTeleportMode=="枪口贴近"
        -- 改子弹 predicts along the real projectile flight. Teleport fast-forward
        -- resolves bullets against the current rendered pose (and rewrites D for
        -- near-crosshair shots), which cancels movement lead; let 改子弹 win until
        -- silent/ragebot is off or the principle is switched back to 改准星.
        local silentBulletPriority=(st.silent or st.ragebot) and st.silentMode=="改子弹" and not closeMuzzleMode
        if silentBulletPriority then
            R:restoreTeleportHooks();R.teleportList=nil
            R.status.BulletTeleport=st.bulletTeleport and "改子弹静默使用中，子弹传送已暂停" or nil
            return
        end
        if st.bulletTeleport and st.bulletTeleportMode~="改包传送" then
            R:restoreTeleportHooks();R.teleportList=nil
            return
        end
        -- Never wrap legacy teleport hooks around still-installed closeDir hooks.
        if R.restoreCloseDirHooks then R:restoreCloseDirHooks() end
        if not st.bulletTeleport or R:blocked() then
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
        if not target then return nil end
        local point=C.vector(target.Point) and target.Point or nil
        local gun=self:gunDefinition()
        local part=target.Part
        if C.vector(origin) and gun and self.settings.prediction then
            local aimPart=(part and C.vector(part.Position)) and part or (C.vector(point) and {Position=point} or nil)
            if aimPart then
                -- Re-solve movement lead + bullet drop at the actual fire origin O
                -- on the live aim-part pose, so the prediction switch also works
                -- in "改子弹" mode (no AimProvider hook / no cached aim tick).
                local partOk,value=pcall(self.predictPoint,self,target,aimPart,gun,origin,true)
                if partOk and C.vector(value) then point=value end
            end
        end
        if not point then return nil end
        local delta=point-origin
        if delta.Magnitude<0.5 then return nil end
        return delta.Unit,point
    end
    netSendLayerFactories.silentBullet=function(network,nextFn)
        return function(a1,a2,a3,a4,a5)
            local networkSelf,channel,payload,extra1,extra2
            if a1==network then
                networkSelf,channel,payload,extra1,extra2=a1,a2,a3,a4,a5
            else
                networkSelf,channel,payload,extra1,extra2=nil,a1,a2,a3,a4
            end
            if channel=="Weapons" or channel=="WeaponsUnreliable" then
                if type(payload)=="table" and payload.A=="Fire" and C.vector(payload.O) then
                    local now=os.clock()
                    local key=nil
                    if payload.I~=nil and C.finite(payload.T) then
                        key=tostring(channel)..":"..tostring(payload.I)..":"..tostring(payload.T)
                    end
                    local prior=R.silentBulletSent
                    if key and prior and prior.Key==key and now-prior.At<0.3 and (prior.Origin-payload.O).Magnitude<0.01 then
                        -- WeaponsUnreliable resends the exact same Fire table 0.05s
                        -- later. Reuse the first predicted direction and do not arm
                        -- another local Shot record (that Shot already happened);
                        -- re-solving later would send a second, further-lead packet
                        -- for the same shot id and desync the server bullet.
                        local copy=table.clone(payload)
                        copy.D=prior.Direction
                        if networkSelf then return nextFn(networkSelf,channel,copy,extra1,extra2) end
                        return nextFn(channel,copy,extra1,extra2)
                    end
                    local okDir,dir,point=pcall(R.silentBulletDirection,R,payload.O)
                    if okDir and dir then
                        local copy=table.clone(payload)
                        copy.D=dir
                        if key then R.silentBulletSent={At=now,Key=key,Origin=payload.O,Direction=dir,Point=point} end
                        R.silentBulletShot={At=now,Origin=payload.O,Direction=dir,Point=point}
                        if networkSelf then return nextFn(networkSelf,channel,copy,extra1,extra2) end
                        return nextFn(channel,copy,extra1,extra2)
                    end
                end
            end
            if networkSelf then return nextFn(networkSelf,channel,payload,extra1,extra2) end
            return nextFn(channel,payload,extra1,extra2)
        end
    end
    function R:installSilentBulletHooks()
        local network=self:module("Network")
        local presentation=self:module("GunPresentation")
        if not (type(network)=="table" and type(network.Send)=="function"
            and type(presentation)=="table" and type(presentation.Shot)=="function") then
            return false
        end
        self.sendShotInstalled=self.sendShotInstalled or {}
        local currentShot=self.sendShotInstalled.silentBullet
        local ok,message=pcall(function()
            if not (currentShot and currentShot.Presentation==presentation and currentShot.Network==network
                and presentation.Shot==currentShot.Fn and self.ledger.Groups.silentBullet) then
                if self.ledger.Groups.silentBullet then self.ledger:restore("silentBullet") end
                local nativeShot=presentation.Shot
                local shotFn=function(a1,a2,a3,a4,a5,a6,a7,a8,a9)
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
                end
                self:patch("silentBullet",presentation,"Shot",shotFn)
                currentShot={Presentation=presentation,Network=network,Fn=shotFn}
                self.sendShotInstalled.silentBullet=currentShot
            end
            self:setNetworkSendLayer("silentBullet",true,network)
        end)
        if not ok then
            self.sendShotInstalled.silentBullet=nil
            if self.ledger.Groups.silentBullet then self.ledger:restore("silentBullet") end
            local okN,curNet=pcall(function() return self:module("Network") end)
            if okN and type(curNet)=="table" then pcall(function() self:setNetworkSendLayer("silentBullet",false,curNet) end) end
            self.silentBulletShot=nil
            self:issue("silentMode",message)
            return false
        end
        return true
    end
    function R:restoreSilentBulletHooks()
        self.silentBulletShot=nil
        self.silentBulletSent=nil
        if self.sendShotInstalled then self.sendShotInstalled.silentBullet=nil end
        if self.ledger.Groups.silentBullet then self.ledger:restore("silentBullet") end
        local okN,network=pcall(function() return self:module("Network") end)
        if okN and type(network)=="table" then pcall(function() self:setNetworkSendLayer("silentBullet",false,network) end) end
        return true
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
    netSendLayerFactories.closeDir=function(network,nextFn)
        local closeDir={}
        return function(a1,a2,a3,a4,a5)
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
                    if networkSelf then return nextFn(networkSelf,channel,copy,extra1,extra2) end
                    return nextFn(channel,copy,extra1,extra2)
                end
            end
            if networkSelf then return nextFn(networkSelf,channel,payload,extra1,extra2) end
            return nextFn(channel,payload,extra1,extra2)
        end
    end
    function R:installCloseDirHooks()
        local network=self:module("Network")
        local presentation=self:module("GunPresentation")
        if not (type(network)=="table" and type(network.Send)=="function"
            and type(presentation)=="table" and type(presentation.Shot)=="function") then
            return false
        end
        self.sendShotInstalled=self.sendShotInstalled or {}
        local currentShot=self.sendShotInstalled.closeDir
        local ok,message=pcall(function()
            if not (currentShot and currentShot.Presentation==presentation and currentShot.Network==network
                and presentation.Shot==currentShot.Fn and self.ledger.Groups.closeDir) then
                if self.ledger.Groups.closeDir then self.ledger:restore("closeDir") end
                local nativeShot=presentation.Shot
                local shotFn=function(a1,a2,a3,a4,a5,a6,a7,a8,a9)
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
                end
                self:patch("closeDir",presentation,"Shot",shotFn)
                currentShot={Presentation=presentation,Network=network,Fn=shotFn}
                self.sendShotInstalled.closeDir=currentShot
            end
            self:setNetworkSendLayer("closeDir",true,network)
        end)
        if not ok then
            self.sendShotInstalled.closeDir=nil
            if self.ledger.Groups.closeDir then self.ledger:restore("closeDir") end
            local okN,curNet=pcall(function() return self:module("Network") end)
            if okN and type(curNet)=="table" then pcall(function() self:setNetworkSendLayer("closeDir",false,curNet) end) end
            self.closeDirShot=nil
            self:issue("muzzle/closeDir",message)
            return false
        end
        self.closeDirNetwork=network
        return true
    end
    function R:restoreCloseDirHooks()
        self.closeDirShot=nil
        if self.sendShotInstalled then self.sendShotInstalled.closeDir=nil end
        if self.ledger.Groups.closeDir then self.ledger:restore("closeDir") end
        local okN,network=pcall(function() return self:module("Network") end)
        if okN and type(network)=="table" then pcall(function() self:setNetworkSendLayer("closeDir",false,network) end) end
        self.closeDirNetwork=nil
        return true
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

    -- ===== Supe Slayer 旋转猛击锁定（v1.17.18） =====
    -- 源码依据：
    --   0570 Client/MeleeLeap：只有带 Leap 的招（SupeSlayer 中仅 Skill 旋转猛击有 Leap）会启动；
    --   MeleeLeap.Start 一进入前摇（0.3s）就启动 FacePointer（OwnerId="HeavyLeap"..N），Land/Finish 时 Stop。
    --   MeleeLeap 导出未冻结子表 Test（u5.Test = {}），Aim() 优先读 Test.Move（非 nil 时优先于移动输入），
    --   驱动 u31 转向，进而控制 BodyVelocity 飞跃向量与 FacePointer 瞄准点（Root.Position + u31*40）。
    --   0962 SupeSlayer.Skill：HitTime=1.31、Leap.Land=1.28、Wave.Point=(0,0,-6.2) 在 Root 正前方，因此
    --   除喂 Test.Move 外同步保持 Root 水平朝向对准锁定目标（位置与线速度不变），直到落地命中结算完成。
    local SPIN_SLAM_ITEM="SupeSlayer"
    local SPIN_SLAM_PREFIX="HeavyLeap"

    local function spinSlamNow(self)
        if type(self.spinSlamClock)=="function" then
            local ok,t=pcall(self.spinSlamClock)
            if ok and C.finite(t) then return t end
        end
        return os.clock()
    end

    local function spinSlamTimings(self)
        local land,hit=1.28,1.31
        local rules=self:module("MeleeRules")
        if type(rules)=="table" and type(rules.Get)=="function" then
            local ok,spec=pcall(rules.Get,SPIN_SLAM_ITEM)
            if ok and type(spec)=="table" and type(spec.Skill)=="table" then
                local sk=spec.Skill
                if type(sk.Leap)=="table" and C.finite(sk.Leap.Land) and sk.Leap.Land>0 then land=sk.Leap.Land end
                if C.finite(sk.HitTime) and sk.HitTime>0 then hit=sk.HitTime end
            end
        end
        return land,hit
    end

    function R:spinSlamWindowActive(character)
        if not character or type(character.GetAttribute)~="function" then return false end
        local ok,fp,owner=pcall(function()
            return character:GetAttribute("FacingPointer"),character:GetAttribute("FacingPointerOwner")
        end)
        if not ok or fp~=true or type(owner)~="string" then return false end
        return owner:sub(1,9)==SPIN_SLAM_PREFIX
    end

    function R:selectSpinSlamTarget(character,root)
        local camera=S.Workspace.CurrentCamera
        if not camera or not root or not root.Position then return nil end
        local maxRange=tonumber(self.settings.spinSlamLockRange) or 120
        local cx,cy=400,300
        if camera.ViewportSize and camera.ViewportSize.X then cx,cy=camera.ViewportSize.X*0.5,camera.ViewportSize.Y*0.5 end
        local best,bestPixels=nil,math.huge
        for _,entry in ipairs(self.actors or {}) do
            local model=type(entry)=="table" and entry.Model or nil
            local eroot=type(entry)=="table" and (entry.Root or (model and model:FindFirstChild("HumanoidRootPart"))) or nil
            local hum=type(entry)=="table" and (entry.Humanoid or (model and model:FindFirstChildOfClass("Humanoid"))) or nil
            local okCandidate=model~=nil and model~=character and model.Parent~=nil and eroot~=nil and hum~=nil
            if okCandidate and hum.Health~=nil and hum.Health<=0 then okCandidate=false end
            if okCandidate and type(model.GetAttribute)=="function" then
                local okDead,dead=pcall(function() return model:GetAttribute("Dead") end)
                if okDead and dead==true then okCandidate=false end
            end
            if okCandidate and self.settings.teamCheck~=false and not entry.NPC and entry.Friendly==true then okCandidate=false end
            if okCandidate and eroot.Position then
                local pos=eroot.Position
                local dx,dy,dz=pos.X-root.Position.X,pos.Y-root.Position.Y,pos.Z-root.Position.Z
                local distance=math.sqrt(dx*dx+dy*dy+dz*dz)
                if distance<=maxRange then
                    local ok,screenPos,onScreen=pcall(function() return camera:WorldToViewportPoint(pos) end)
                    if ok and screenPos and onScreen~=false and (screenPos.Z==nil or screenPos.Z>0) then
                        local ox,oy=screenPos.X-cx,screenPos.Y-cy
                        local pixels=math.sqrt(ox*ox+oy*oy)
                        if pixels<bestPixels then
                            bestPixels=pixels
                            best={Model=model,Root=eroot,Humanoid=hum,NPC=entry.NPC==true,LastPos=pos}
                        end
                    end
                end
            end
        end
        return best
    end

    function R:clearSpinSlamLock()
        local state=self.spinSlamLockState
        self.spinSlamLockState=nil
        if state and state.TestTable then
            local ok,current=pcall(function() return state.TestTable.Move end)
            if ok and current==state.WrittenMove then
                pcall(function() state.TestTable.Move=state.PreviousMove end)
            end
        end
    end

    function R:stopSpinSlamLock()
        self:clearSpinSlamLock()
        self.spinSlamPrevWindow=true
        return true
    end

    function R:updateSpinSlamLock()
        local wasActive=self.spinSlamPrevWindow==true
        if not self.settings.spinSlamLock then
            self:clearSpinSlamLock()
            self.spinSlamPrevWindow=true
            self.status.SpinSlamLock="已关闭"
            return
        end
        local character,humanoid,root=self:body()
        local inventory=self:module("Inventory")
        local equipped=nil
        if type(inventory)=="table" and type(inventory.GetEquippedItem)=="function" then
            local ok,item=pcall(function() return inventory.GetEquippedItem() end)
            if ok then equipped=item end
        end
        local activeWindow=false
        if character and equipped==SPIN_SLAM_ITEM then activeWindow=self:spinSlamWindowActive(character) end
        local now=spinSlamNow(self)
        local state=self.spinSlamLockState

        if state and state.Character~=character then
            self:clearSpinSlamLock()
            state=nil
        end

        if state then
            local elapsed=now-state.StartAt
            local shouldEnd=false
            if not activeWindow then
                if elapsed<state.LandTime-0.1 then
                    -- 前摇取消 / 没放出来：立即解锁
                    shouldEnd=true
                else
                    -- 已落地（原生 FacePointer.Stop）：把朝向多保持到命中结算时刻后再放开
                    state.LandedAt=state.LandedAt or now
                    if now>=math.max(state.LandedAt,state.StartAt+state.HitTime+0.04) then shouldEnd=true end
                end
            end
            if elapsed>=state.HardEndAt then shouldEnd=true end
            if shouldEnd then
                self:clearSpinSlamLock()
                state=nil
                self.status.SpinSlamLock="已落地解锁 · 下次出招重新选目标"
            end
        end

        -- 上升沿（本次旋转猛击开始）：只在这里选一次目标；没找到也建空目标会话，本次中途绝不补选/换目标
        if state==nil and activeWindow and not wasActive and character and root then
            local land,hit=spinSlamTimings(self)
            state={Character=character,StartAt=now,LandTime=land,HitTime=hit,HardEndAt=math.max(land,hit+0.06)+0.85}
            local ml=self:module("MeleeLeap")
            if type(ml)=="table" and type(ml.Test)=="table" then
                state.TestTable=ml.Test
                state.PreviousMove=ml.Test.Move
            end
            state.Target=self:selectSpinSlamTarget(character,root)
            self.spinSlamLockState=state
        end

        if state and state.Target then
            local target=state.Target
            local liveRoot=target.Root
            local validModel=false
            if target.Model then
                local okP,parent=pcall(function() return target.Model.Parent end)
                validModel=okP and parent~=nil
            end
            if validModel and type(target.Model.FindFirstChild)=="function" then
                local okR,r=pcall(function() return target.Model:FindFirstChild("HumanoidRootPart") end)
                if okR and r then liveRoot=r end
            end
            if liveRoot and liveRoot.Position then
                local okPos,p=pcall(function() return liveRoot.Position end)
                if okPos and p and p.X then target.LastPos=p end
            end
            local targetPos=target.LastPos
            if targetPos and root and root.Position then
                local dx,dz=targetPos.X-root.Position.X,targetPos.Z-root.Position.Z
                local flat=math.sqrt(dx*dx+dz*dz)
                if flat>=0.05 then
                    local dir=Vector3.new(dx/flat,0,dz/flat)
                    state.WrittenMove=dir
                    if state.TestTable then
                        pcall(function() state.TestTable.Move=dir end)
                    end
                    local yaw=math.atan2(-dx,-dz)
                    pcall(function() root.CFrame=CFrame.new(root.Position)*CFrame.Angles(0,yaw,0) end)
                    local label="生物"
                    if target.Model and type(target.Model.Name)=="string" then label=target.Model.Name end
                    self.status.SpinSlamLock="锁定中（至落地）："..label
                else
                    self.status.SpinSlamLock="锁定目标在正上/正下方 · 等待落地"
                end
            end
        elseif state then
            self.status.SpinSlamLock="本次准星附近无目标 · 本次不锁定至落地"
        end

        self.spinSlamPrevWindow=activeWindow
    end

    R:every("combat/spinSlamLock",0.016,function()
        local ok,err=pcall(R.updateSpinSlamLock,R)
        if not ok then
            R:stopSpinSlamLock()
            error(err,0)
        end
    end,{"spinSlamLock"})

    local priorSpinSetting=R.onSetting
    R.onSetting=function(self,name,value)
        if priorSpinSetting then priorSpinSetting(self,name,value) end
        if name=="spinSlamLock" and not value then self:stopSpinSlamLock() end
    end
    -- Howitzer (Bomb Site skill: lunge -> grab NPC/player -> explode).
    -- Captured wire packets on channel "Howitzer" (plain table, non-buffered):
    --   {D = Vector3(horizontal unit), T = serverTime}              lunge / direction
    --   {Turn = Vector3(horizontal unit), T = same T}                steer during lunge
    --   {E = T - ~0.095, T = same T, C = T + ~0.35, Hit = number}    grabbed target CharacterId -> explosion
    -- CharacterId is the numeric model attribute Character:GetAttribute("CharacterId")
    -- (cross-confirmed in source 0118 L68 / Ragdoll.luau L5047 & L5174 and ohdump RagdollStateResync 86 / 107).
    R.limits=R.limits or {}
    R.limits.howitzerRange={15,80}
    R.values.howitzerMode={"准星最近","距离最近"}

    -- Extra module loader for Bomb Site modules absent from the 2026-12-24
    -- scripts.json snapshot index (never added to R.paths so snapshot-index
    -- contracts stay intact). Standard require() shares the exact module table
    -- returned to Client.Howitzer / Client.Payload by Roblox's require cache.
    local extraModuleCache,extraModuleLoading,extraModuleRetry={},{},{}
    function R:findComponentModule(relative)
        if type(relative)~="string" or relative=="" then return nil end
        local ok,inst=pcall(function()
            local rsRoot=S.RS or S.ReplicatedStorage
            local node=rsRoot and rsRoot:FindFirstChild("Shared")
            node=node and node:FindFirstChild("Components")
            for part in relative:gmatch("[^/]+") do
                node=node and node:FindFirstChild(part)
            end
            return node
        end)
        if not ok or not inst then return nil end
        local okM,isMod=pcall(function() return inst:IsA("ModuleScript") end)
        if okM and isMod==false then return nil end
        return inst
    end
    function R:extraModule(key,relative)
        if type(self.powerModules)=="table" and self.powerModules[key]~=nil then return self.powerModules[key] end
        if extraModuleCache[key]~=nil then return extraModuleCache[key] end
        if type(relative)~="string" then return nil end
        local now=os.clock()
        if extraModuleLoading[key] or (extraModuleRetry[key] and now<extraModuleRetry[key]) then return nil end
        local inst=self:findComponentModule(relative)
        if not inst then
            extraModuleRetry[key]=now+3
            return nil
        end
        extraModuleLoading[key]=true
        local started=pcall(function()
            task.spawn(function()
                local okReq,result=pcall(require,inst)
                extraModuleLoading[key]=nil
                if okReq and type(result)=="table" then
                    extraModuleCache[key]=result
                else
                    extraModuleRetry[key]=os.clock()+3
                end
            end)
        end)
        if not started then
            extraModuleLoading[key]=nil
            extraModuleRetry[key]=now+3
        end
        return extraModuleCache[key]
    end

    local function skillLocalClock(self,field)
        if type(self[field])=="function" then
            local ok,v=pcall(self[field])
            if ok and C.finite(v) then return v end
        end
        return os.clock()
    end
    local function vec3Of(v)
        if v==nil then return nil end
        local ok,x,y,z=pcall(function() return tonumber(v.X),tonumber(v.Y),tonumber(v.Z) end)
        if not ok or not (C.finite(x) and C.finite(y) and C.finite(z)) then return nil end
        return Vector3.new(x,y,z)
    end
    local function vecPos(part)
        if not part then return nil end
        local ok,p=pcall(function() return part.Position end)
        if not ok then return nil end
        return vec3Of(p)
    end
    local function attrOf(model,key)
        if not model or type(model.GetAttribute)~="function" then return nil end
        local ok,v=pcall(function() return model:GetAttribute(key) end)
        if ok then return v end
        return nil
    end
    local function numAttr(model,key)
        local n=tonumber(attrOf(model,key))
        if n and C.finite(n) then return n end
        return nil
    end
    local function rootOfModel(model)
        if not model or type(model.FindFirstChild)~="function" then return nil end
        local ok,part=pcall(function() return model:FindFirstChild("HumanoidRootPart") end)
        if ok and part then return part end
        return nil
    end
    local function flatDirBetween(fromPos,toPos)
        local dx,dz=toPos.X-fromPos.X,toPos.Z-fromPos.Z
        local len=math.sqrt(dx*dx+dz*dz)
        if len<0.05 then return nil end
        return Vector3.new(dx/len,0,dz/len)
    end

    -- ================= Howitzer (#4) true rush tracking =================
    -- Source-verified facts (live Client.Howitzer / Client.Howitzer.Motion /
    -- Gameplay.Combat.Howitzer read via read-only game bridge):
    --   Press sends Network:Send("Howitzer", {T=ServerTimeNow, D=Motion.Aim(...).Look, Cut?})
    --   after Motion.Aim(Character, pos) returns (flatLook, targetRootPart|nil, heightFactor).
    --   Motion.Dash drives root with BodyVelocity named "Howitzer" only AFTER Coil
    --   (0.24s); native Reach() box/raycast contact sets u44 and next step sends
    --   {T=Key, Hit=CharacterId, C=now, E=contactStamp} then immediately calls Land
    --   (Phase="Catch"); a whiff sends {Stop=true, T=Key} and enters Miss.
    --   Server confirms Catch via HowitzerFX Kind="Catch" (Target Model), then Blast.
    -- Therefore we never rewrite/forge Hit or Stop and never teleport CFrame:
    --   1) hook Motion.Aim so Look, Guide target (u34) and outgoing D all point at target;
    --   2) safety net in Network.Send clones only {T,D} lunge start packet's D field;
    --   3) during Dash only (native horizontal speed >= 50), steer BodyVelocity.Velocity
    --      and AssemblyLinearVelocity horizontal direction toward live target position
    --      while keeping native speed magnitude (capped 230) and native Y velocity;
    --   4) the instant native {Hit} or {Stop} leaves Network.Send, drop our steering
    --      session so Catch slide / Miss stumble / Blast belong 100% to native code.
    local HOWITZER_STEER_WINDOW=0.62
    local HOWITZER_MIN_DASH_SPEED=50
    local HOWITZER_SPEED_CAP=230

    local function howitzerEntryGeometryValid(self,entry,character,rootPos,maxRange)
        if type(entry)~="table" or entry.Friendly==true then return false end
        local model=entry.Model
        if not model or model==character then return false end
        local okP,parent=pcall(function() return model.Parent end)
        if not okP or parent==nil then return false end
        if entry.Humanoid then
            local okH,hp=pcall(function() return entry.Humanoid.Health end)
            if okH and hp~=nil and hp<=0 then return false end
        end
        if attrOf(model,"Dead")==true or attrOf(model,"Grabbed")==true or attrOf(model,"ForceField")==true or attrOf(model,"Cloaked")==true then return false end
        local cid=tonumber(attrOf(model,"CharacterId"))
        if not cid or not C.finite(cid) then return false end
        local targetRoot=entry.Root or rootOfModel(model)
        local tpos=vecPos(targetRoot)
        if not tpos or not rootPos then return false end
        local dx,dz=tpos.X-rootPos.X,tpos.Z-rootPos.Z
        local flatDist=math.sqrt(dx*dx+dz*dz)
        local dy=tpos.Y-rootPos.Y
        if flatDist>maxRange+1e-6 then return false end
        -- Native Howitzer.Motion.Aim height gate (Tuning.Close/Tuning.Range curve).
        if math.abs(dy)>2.25+0.26*math.max(flatDist,1) then return false end
        return true,{Model=model,Root=targetRoot,Pos=tpos,Cid=cid,Distance=flatDist}
    end

    function R:selectHowitzerRushTarget(character,root)
        if not character then
            local c,_,r=self:body()
            character=c
            if not root then root=r end
        end
        if not character then return nil end
        if not root then local _,_,r=self:body();root=r end
        local rootPos=vecPos(root)
        if not rootPos then return nil end
        local maxRange=tonumber(self.settings.howitzerRange) or 45
        local mode=self.settings.howitzerMode=="距离最近" and "距离最近" or "准星最近"
        local camera=S.Workspace.CurrentCamera
        local centerX,centerY=0,0
        if mode=="准星最近" and camera then
            local okVp,vp=pcall(function() return camera.ViewportSize end)
            if okVp and vp and tonumber(vp.X) and tonumber(vp.Y) then
                centerX,centerY=tonumber(vp.X)/2,tonumber(vp.Y)/2
            end
        end
        local best,bestScore=nil,math.huge
        for _,entry in ipairs(self.actors or {}) do
            local ok,rec=howitzerEntryGeometryValid(self,entry,character,rootPos,maxRange)
            if ok then
                local score=nil
                if mode=="距离最近" or not camera or type(camera.WorldToViewportPoint)~="function" then
                    score=rec.Distance
                else
                    local okS,sp,onScreen=pcall(function() return camera:WorldToViewportPoint(rec.Pos) end)
                    if okS and onScreen==true then
                        local sv=vec3Of(sp)
                        if sv and sv.Z>0 then
                            local dx,dy=sv.X-centerX,sv.Y-centerY
                            score=math.sqrt(dx*dx+dy*dy)
                        end
                    end
                end
                if score and score<bestScore then
                    bestScore=score
                    best=rec
                end
            end
        end
        return best
    end

    local function liveHowitzerTargetPos(target)
        if not target or not target.Model then return nil end
        local root=rootOfModel(target.Model) or target.Root
        local p=vecPos(root)
        if p then
            target.Root=root
            target.Pos=p
        end
        return target.Pos
    end

    local function howitzerLockedTargetUsable(target,character)
        if type(target)~="table" or not target.Model or target.Model==character then return false end
        local okP,parent=pcall(function() return target.Model.Parent end)
        if not okP or parent==nil then return false end
        if type(target.Model.FindFirstChildOfClass)=="function" then
            local okH,hum=pcall(function() return target.Model:FindFirstChildOfClass("Humanoid") end)
            if okH and hum then
                local okHp,hp=pcall(function() return hum.Health end)
                if okHp and hp~=nil and hp<=0 then return false end
            end
        end
        if attrOf(target.Model,"Dead")==true or attrOf(target.Model,"Grabbed")==true or attrOf(target.Model,"ForceField")==true or attrOf(target.Model,"Cloaked")==true then return false end
        local cid=tonumber(attrOf(target.Model,"CharacterId"))
        if not cid or not C.finite(cid) then return false end
        return liveHowitzerTargetPos(target)~=nil
    end

    local function makeHowitzerMotionAimWrapper(self,priorAim,motionTable)
        return function(...)
            local pack=table.pack(...)
            if self.settings.howitzerGrab and self.running then
                local ok,dirFlat,rootPart,hf,target=pcall(function()
                    local character=(pack[1]==motionTable) and pack[2] or pack[1]
                    local myChar,_,myRoot=self:body()
                    if not character or character~=myChar or not myRoot then return nil end
                    local picked=self:selectHowitzerRushTarget(character,myRoot)
                    if not picked then return nil end
                    local rootPos=vecPos(myRoot)
                    local tpos=liveHowitzerTargetPos(picked) or picked.Pos
                    if not rootPos or not tpos then return nil end
                    local flat=flatDirBetween(rootPos,tpos)
                    if not flat then return nil end
                    local d=(tpos-rootPos).Magnitude
                    local heightFactor=math.clamp((tpos.Y-rootPos.Y)/math.max(d,1),-0.22,0.25)
                    return flat,picked.Root,heightFactor,picked
                end)
                if ok and dirFlat and rootPart then
                    self.howitzerAimPick={Target=target,At=skillLocalClock(self,"howitzerClock")}
                    return dirFlat,rootPart,hf
                end
            end
            return priorAim(table.unpack(pack,1,pack.n))
        end
    end

    local function makeHowitzerNetworkSendWrapper(self,priorSend,network)
        return function(...)
            local pack=table.pack(...)
            local colon=pack[1]==network
            local ch=colon and pack[2] or pack[1]
            local payload=colon and pack[3] or pack[2]
            if self.settings.howitzerGrab and self.running and ch=="Howitzer" and type(payload)=="table" then
                local now=skillLocalClock(self,"howitzerClock")
                if payload.Hit~=nil then
                    -- Native Reach found a target and Land() runs immediately after
                    -- this send returns: stop steering velocity right now.
                    local rush=self.howitzerRush
                    if rush and (payload.T==nil or payload.T==rush.Key) then
                        self.howitzerRush=nil
                        self.howitzerStatusText="Howitzer：原生已撞到目标 · 交由原生抓取爆炸"
                    end
                    self.howitzerLastHitAt=now
                elseif payload.Stop~=nil then
                    local rush=self.howitzerRush
                    if rush and (payload.T==nil or payload.T==rush.Key) then
                        self.howitzerRush=nil
                        self.howitzerStatusText="Howitzer：本次原生突进未抓到 · 已交还原生"
                    end
                elseif payload.Turn==nil and type(payload.T)=="number" and vec3Of(payload.D)~=nil then
                    local ok,copy=pcall(function()
                        local character,_,root=self:body()
                        if not character or not root then return nil end
                        local rootPos=vecPos(root)
                        if not rootPos then return nil end
                        local target=nil
                        local pick=self.howitzerAimPick
                        if pick and type(pick.At)=="number" and now-pick.At>=0 and now-pick.At<0.5 and howitzerLockedTargetUsable(pick.Target,character) then
                            target=pick.Target
                        else
                            target=self:selectHowitzerRushTarget(character,root)
                        end
                        if not target or not howitzerLockedTargetUsable(target,character) then
                            self.howitzerRush=nil
                            self.howitzerStatusText=("Howitzer：%d 格内无可抓目标 · 按原生方向突进"):format(math.floor(tonumber(self.settings.howitzerRange) or 45))
                            return nil
                        end
                        local tpos=liveHowitzerTargetPos(target) or target.Pos
                        local dirFlat=tpos and flatDirBetween(rootPos,tpos) or nil
                        if not dirFlat then return nil end
                        local clone=table.clone(payload)
                        clone.D=dirFlat
                        self.howitzerRush={Character=character,Target=target,Key=payload.T,StartAt=now,LastPos=tpos}
                        self.howitzerStatusText=("Howitzer：锁定 %s（%.1f 格）· 冲脸自瞄追踪中"):format(tostring(target.Model.Name or "目标"),tonumber(target.Distance) or 0)
                        return clone
                    end)
                    if ok and copy then
                        pack[colon and 3 or 2]=copy
                    end
                end
            end
            return priorSend(table.unpack(pack,1,pack.n))
        end
    end

    netSendLayerFactories.howitzerGrab=function(network,nextFn)
        return makeHowitzerNetworkSendWrapper(R,nextFn,network)
    end
    function R:ensureHowitzerGrabHook()
        if not self.ledger then return end
        if self.settings.howitzerGrab and self.running then
            local network=self:module("Network")
            if type(network)=="table" and type(network.Send)=="function" then
                self.howitzerNetworkRef=network
                -- Cooperative chain layer: never steals Network.Send from silentBullet /
                -- teleport / closeDir and never re-wraps it on every 0.2s tick.
                self:setNetworkSendLayer("howitzerGrab",true,network)
                self.howitzerHookRef=network.Send
            end
        else
            local okN,network=pcall(function() return self:module("Network") end)
            if okN and type(network)=="table" then pcall(function() self:setNetworkSendLayer("howitzerGrab",false,network) end) end
            self.howitzerNetworkRef,self.howitzerHookRef,self.howitzerOriginalSend=nil,nil,nil
        end
        local motion=self:extraModule("HowitzerMotion","Client/Howitzer/Motion")
        if type(motion)=="table" and type(motion.Aim)=="function" then
            local needAim=self.howitzerMotionRef~=motion or motion.Aim~=self.howitzerAimHookRef
            if needAim then
                pcall(function() self.ledger:restore("howitzerAim") end)
                self.howitzerMotionRef,self.howitzerAimHookRef,self.howitzerOriginalAim=nil,nil,nil
                local priorAim=motion.Aim
                local wrappedAim=makeHowitzerMotionAimWrapper(self,priorAim,motion)
                local okAim=pcall(function() self:patch("howitzerAim",motion,"Aim",wrappedAim) end)
                if okAim and motion.Aim==wrappedAim then
                    self.howitzerMotionRef=motion
                    self.howitzerAimHookRef=motion.Aim
                    self.howitzerOriginalAim=priorAim
                end
            end
        end
    end

    function R:clearHowitzerRush()
        self.howitzerRush=nil
        self.howitzerAimPick=nil
    end

    function R:stopHowitzerGrab()
        if self.ledger then
            local okN,network=pcall(function() return self:module("Network") end)
            if okN and type(network)=="table" then
                pcall(function() self:setNetworkSendLayer("howitzerGrab",false,network) end)
            end
            if self.ledger.Groups.howitzerGrab then pcall(function() self.ledger:restore("howitzerGrab") end) end
            pcall(function() self.ledger:restore("howitzerAim") end)
        end
        self.howitzerNetworkRef,self.howitzerHookRef,self.howitzerOriginalSend=nil,nil,nil
        self.howitzerMotionRef,self.howitzerAimHookRef,self.howitzerOriginalAim=nil,nil,nil
        self.howitzerRush,self.howitzerAimPick,self.howitzerLastHitAt=nil,nil,nil
        self.howitzerStatusText="Howitzer 冲脸自瞄未开启"
        return true
    end

    function R:updateHowitzerRush()
        local rush=self.howitzerRush
        if not self.settings.howitzerGrab or not self.running then
            if rush then self:clearHowitzerRush() end
            return
        end
        if not rush then return end
        local now=skillLocalClock(self,"howitzerClock")
        local elapsed=now-rush.StartAt
        local character,_,bodyRoot=self:body()
        if not character or character~=rush.Character or not bodyRoot or elapsed<0 or elapsed>=HOWITZER_STEER_WINDOW then
            self.howitzerRush=nil
            self.howitzerAimPick=nil
            return
        end
        if attrOf(character,"Grabbing")==true or attrOf(character,"Grabbed")==true or attrOf(character,"Ragdolled")==true or attrOf(character,"Dead")==true then
            self.howitzerRush=nil
            self.howitzerStatusText="Howitzer：角色进入抓取/受控状态 · 已交还原生"
            return
        end
        if not howitzerLockedTargetUsable(rush.Target,character) then
            self.howitzerRush=nil
            self.howitzerStatusText="Howitzer：锁定目标已失效 · 已停止追踪干预"
            return
        end
        local targetPos=liveHowitzerTargetPos(rush.Target) or rush.LastPos
        local rootPos=vecPos(bodyRoot)
        if not rootPos or not targetPos then return end
        rush.LastPos=targetPos

        local okBv,bv=pcall(function() return bodyRoot:FindFirstChild("Howitzer") end)
        if not okBv or not bv then return end
        local okIsa,isBv=pcall(function() return bv:IsA("BodyVelocity") end)
        if not okIsa or not isBv then return end
        local okV,rawVel=pcall(function() return bv.Velocity end)
        local vel=okV and vec3Of(rawVel) or nil
        if not vel then return end
        local flatSpeed=math.sqrt(vel.X*vel.X+vel.Z*vel.Z)
        -- Before Coil finishes or during tiny ramp steps, native velocity is small;
        -- never accelerate it from standstill, only redirect once native dash is moving.
        if flatSpeed<HOWITZER_MIN_DASH_SPEED then return end
        local dirFlat=flatDirBetween(rootPos,targetPos)
        if not dirFlat then return end
        local speed=math.min(flatSpeed,HOWITZER_SPEED_CAP)
        local newVel=Vector3.new(dirFlat.X*speed,vel.Y,dirFlat.Z*speed)
        pcall(function() bv.Velocity=newVel end)
        pcall(function() bodyRoot.AssemblyLinearVelocity=newVel end)
        local dist=(targetPos-rootPos).Magnitude
        self.howitzerStatusText=("Howitzer：物理追踪逼近 %s（剩 %.1f 格 · 速度 %.0f）"):format(tostring(rush.Target.Model.Name or "目标"),dist,speed)
    end

    R:every("combat/howitzerGrab",0.2,function()
        if not R.settings.howitzerGrab then
            if R.howitzerHookRef or R.howitzerAimHookRef or R.howitzerRush then pcall(R.stopHowitzerGrab,R) end
            R.howitzerStatusText="Howitzer 冲脸自瞄未开启"
            return
        end
        R:restoreEntryIdentity()
        local ok=pcall(R.ensureHowitzerGrabHook,R)
        if ok and R.settings.howitzerGrab and (R.howitzerStatusText==nil or R.howitzerStatusText=="Howitzer 冲脸自瞄未开启") then
            R.howitzerStatusText="Howitzer 冲脸自瞄待命 · 按原生键释放自动锁人"
        end
    end,{"howitzerGrab"})

    R:every("combat/howitzerRush",0.016,function()
        local ok=pcall(R.updateHowitzerRush,R)
        if not ok then pcall(R.clearHowitzerRush,R) end
    end,{})

    -- ================= Payload (#3) 3D blue shockwave corridor preview =================
    -- Source-verified Combat.Payload math (Held / Row / Way / Reach / Width), rendered
    -- as a real 3D blue corridor volume with a fixed pool of 16 BaseParts inside one
    -- Folder under workspace.CurrentCamera (renders in 3D like FPS viewmodels, not in
    -- Workspace root GetChildren()). All parts: Anchored=true, CanCollide=false,
    -- CanQuery=false, CanTouch=false (physics, raycasts and overlap queries ignore them).
    -- Zero per-frame instance creation, zero network packets, zero parameter changes.
    local PAYLOAD_TAP={Mouth=3,Flare=13,Range=30,Side=0,Cooldown=6}
    local PAYLOAD_FULL={Mouth=7,Flare=48,Range=137,Side=34,Cooldown=27}
    local PAYLOAD_BLUE=Color3.fromRGB(40,150,255)
    local PAYLOAD_BLUE_FILL=Color3.fromRGB(35,125,255)
    local PAYLOAD_TEXT_BLUE=Color3.fromRGB(170,220,255)
    local PAYLOAD_3D_COUNT=16
    local PAYLOAD_BOX_EDGES={
        {1,2},{2,3},{3,4},{4,1}, -- near square frame
        {5,6},{6,7},{7,8},{8,5}, -- far square frame
        {1,5},{2,6},{3,7},{4,8}, -- four longitudinal edges
    }
    local PAYLOAD_CORNER_SIGNS={ {-1,-1},{1,-1},{1,1},{-1,1} }

    local function payloadCrossVec(a,b)
        return Vector3.new(a.Y*b.Z-a.Z*b.Y,a.Z*b.X-a.X*b.Z,a.X*b.Y-a.Y*b.X)
    end
    local function payloadUnitOr(v,fallback)
        if not v then return fallback end
        local m=math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z)
        if not C.finite(m) or m<0.0001 then return fallback end
        return Vector3.new(v.X/m,v.Y/m,v.Z/m)
    end
    local function payloadWayFallback(dir)
        local flatUnit=payloadUnitOr(Vector3.new(dir.X,0,dir.Z),Vector3.new(0,0,-1))
        local dm=math.sqrt(dir.X*dir.X+dir.Y*dir.Y+dir.Z*dir.Z)
        local uy=dm>0.0001 and math.clamp(dir.Y/dm,-1,1) or 0
        local pitch=math.clamp(math.asin(uy),math.rad(-62),math.rad(78))
        return flatUnit*math.cos(pitch)+Vector3.new(0,math.sin(pitch),0)
    end
    local function payloadWidthAt(row,dist)
        local t=math.clamp(dist/math.max(row.Range,1),0,1)
        return row.Mouth+(row.Flare-row.Mouth)*t
    end

    -- Restore executor thread identity BEFORE touching container children so Destroy
    -- cannot fail with "lacking capability Plugin" and leave orphan GUI behind.
    local function restoreIdentityForCleanup(self)
        pcall(function() if self.tryContainerIdentity then self:tryContainerIdentity() end end)
        pcall(function() if self.restoreEntryIdentity then self:restoreEntryIdentity() end end)
    end

    local function listChildrenSafe(inst)
        if not inst then return {} end
        local ok,ch=pcall(function() return inst:GetChildren() end)
        if ok and type(ch)=="table" then return ch end
        return {}
    end

    -- Even if Destroy() is refused, force Enabled=false / Transparency=1 on contents
    -- and detach Parent=nil so nothing can stay visible on the player's screen.
    local function safeDestroyVisual(inst,kind)
        if not inst then return end
        if kind=="gui" then
            pcall(function() inst.Enabled=false end)
            for _,sub in ipairs(listChildrenSafe(inst)) do pcall(function() sub.Visible=false end) end
            local okD=pcall(function() inst:Destroy() end)
            if not okD then
                for _,sub in ipairs(listChildrenSafe(inst)) do pcall(function() sub.Visible=false end) end
                pcall(function() inst.Parent=nil end)
            end
        else
            local kids=listChildrenSafe(inst)
            for _,sub in ipairs(kids) do pcall(function() sub.Transparency=1 end) end
            local okD=pcall(function() inst:Destroy() end)
            if not okD then
                for _,sub in ipairs(kids) do pcall(function() sub.Transparency=1 end) end
                pcall(function() inst.Parent=nil end)
            end
        end
    end

    -- Sweep named preview instances from previous versions / failed destroys.
    -- Pass excludeGui/excludeFolder to keep the currently active pair alive.
    function R:cleanupOrphanedPayloadPreview(excludeGui,excludeFolder)
        restoreIdentityForCleanup(self)
        local seen={}
        local guiContainers={}
        local function addGuiContainer(c)
            if c and not seen[c] then seen[c]=true;guiContainers[#guiContainers+1]=c end
        end
        if type(gethui)=="function" then local ok,g=pcall(gethui);if ok and g then addGuiContainer(g) end end
        local okCore,core=pcall(function() return game:GetService("CoreGui") end)
        if okCore and core then addGuiContainer(core) end
        local okPg,pg=pcall(function() return self.Player and self.Player:FindFirstChildOfClass("PlayerGui") end)
        if okPg and pg then addGuiContainer(pg) end
        if type(self.hiddenContainer)=="function" then local okH,hc=pcall(self.hiddenContainer,self);if okH and hc then addGuiContainer(hc) end end
        for _,cont in ipairs(guiContainers) do
            for _,kid in ipairs(listChildrenSafe(cont)) do
                local okN,name=pcall(function() return kid.Name end)
                if okN and name=="Obs832PayloadCorridor" and kid~=excludeGui then
                    safeDestroyVisual(kid,"gui")
                end
            end
        end
        local cam=S.Workspace and S.Workspace.CurrentCamera
        local modelContainers={}
        if cam then modelContainers[#modelContainers+1]=cam end
        if S.Workspace then modelContainers[#modelContainers+1]=S.Workspace end
        local seenM={}
        for _,cont in ipairs(modelContainers) do
            if cont and not seenM[cont] then
                seenM[cont]=true
                for _,kid in ipairs(listChildrenSafe(cont)) do
                    local okN,name=pcall(function() return kid.Name end)
                    if okN and name=="Obs832Payload3D" and kid~=excludeFolder then
                        safeDestroyVisual(kid,"folder")
                    end
                end
            end
        end
        return true
    end

    function R:stopPayloadCorridor()
        self:cleanupOrphanedPayloadPreview(nil,nil)
        restoreIdentityForCleanup(self)
        if self.payloadCorridorGui then safeDestroyVisual(self.payloadCorridorGui,"gui") end
        if self.payload3DFolder then safeDestroyVisual(self.payload3DFolder,"folder") end
        self.payloadCorridorGui,self.payloadCorridorLabel,self.payloadCorridorLines=nil,nil,nil
        self.payload3DFolder,self.payload3DParts,self.payload3DCamera=nil,nil,nil
        self.payloadChargeStartClock,self.payloadCorridorPreview=nil,nil
        self.payloadStatusText="Payload 预览未开启（蓄力时显示）"
        return true
    end

    -- Single HUD TextLabel only (no Frame line pool, no per-frame allocation).
    local function ensurePayloadHudGui(self)
        if self.payloadCorridorGui and self.payloadCorridorLabel then
            local okP,parent=pcall(function() return self.payloadCorridorGui.Parent end)
            if okP and parent then return self.payloadCorridorLabel end
        end
        restoreIdentityForCleanup(self)
        if self.payloadCorridorGui then safeDestroyVisual(self.payloadCorridorGui,"gui") end
        self.payloadCorridorGui,self.payloadCorridorLabel=nil,nil
        self:cleanupOrphanedPayloadPreview(nil,self.payload3DFolder)
        local hidden=self.hiddenContainer and self:hiddenContainer()
        if not hidden then return nil end
        restoreIdentityForCleanup(self)
        local createdScreen=nil
        local ok,gui,label=pcall(function()
            local screen=Instance.new("ScreenGui")
            createdScreen=screen
            screen.Name="Obs832PayloadCorridor"
            screen.ResetOnSpawn=false
            screen.IgnoreGuiInset=true
            screen.DisplayOrder=951
            screen.Archivable=false
            local text=Instance.new("TextLabel")
            text.Name="Info"
            text.BackgroundTransparency=0.35
            text.BackgroundColor3=Color3.fromRGB(10,28,52)
            text.BorderSizePixel=0
            text.TextSize=15
            text.Font=Enum.Font.GothamBold
            text.TextColor3=PAYLOAD_TEXT_BLUE
            text.TextStrokeTransparency=0.5
            text.AnchorPoint=Vector2.new(0.5,0.5)
            text.Position=UDim2.fromScale(0.5,0.4)
            text.Size=UDim2.fromOffset(480,28)
            text.Visible=false
            text.Parent=screen
            screen.Parent=hidden
            return screen,text
        end)
        if not ok or not gui or not label then
            if createdScreen then safeDestroyVisual(createdScreen,"gui") end
            return nil
        end
        self.payloadCorridorGui,self.payloadCorridorLabel=gui,label
        return label
    end

    local function setupPayloadPart(part,isBeam)
        pcall(function()
            part.Name=isBeam and "PreviewBeam" or "PreviewPane"
            part.Anchored=true
            part.CanCollide=false
            part.CanQuery=false
            part.CanTouch=false
            part.CastShadow=false
            part.Massless=true
            part.Archivable=false
            if Enum.Material then
                if isBeam and Enum.Material.Neon then part.Material=Enum.Material.Neon
                elseif Enum.Material.SmoothPlastic then part.Material=Enum.Material.SmoothPlastic end
            end
            part.Color=isBeam and PAYLOAD_BLUE or PAYLOAD_BLUE_FILL
            part.Transparency=1
        end)
    end

    local function ensurePayload3DPool(self)
        local camera=S.Workspace and S.Workspace.CurrentCamera
        if not camera then return nil end
        if self.payload3DFolder and self.payload3DParts then
            local okP,parent=pcall(function() return self.payload3DFolder.Parent end)
            if okP and parent then
                if parent~=camera then
                    pcall(function() self.payload3DFolder.Parent=camera end)
                end
                self.payload3DCamera=camera
                return self.payload3DParts
            end
            safeDestroyVisual(self.payload3DFolder,"folder")
            self.payload3DFolder,self.payload3DParts,self.payload3DCamera=nil,nil,nil
        end
        -- Guarantee at most ONE 3D preview folder under camera before creating pool.
        self:cleanupOrphanedPayloadPreview(self.payloadCorridorGui,nil)
        restoreIdentityForCleanup(self)
        local createdFolder=nil
        local ok,folder,pool=pcall(function()
            local f=Instance.new("Folder")
            createdFolder=f
            f.Name="Obs832Payload3D"
            f.Archivable=false
            local parts={}
            for i=1,PAYLOAD_3D_COUNT do
                local part=Instance.new("Part")
                setupPayloadPart(part,i<=12)
                part.Parent=f
                parts[i]=part
            end
            f.Parent=camera
            return f,parts
        end)
        if not ok or not folder or not pool then
            if createdFolder then safeDestroyVisual(createdFolder,"folder") end
            return nil
        end
        self.payload3DFolder,self.payload3DParts,self.payload3DCamera=folder,pool,camera
        return pool
    end

    local function placeBeam3D(part,pA,pB,thickness,color,transparency)
        local dx,dy,dz=pB.X-pA.X,pB.Y-pA.Y,pB.Z-pA.Z
        local len=math.sqrt(dx*dx+dy*dy+dz*dz)
        if len<0.05 then pcall(function() part.Transparency=1 end);return end
        local mid=Vector3.new((pA.X+pB.X)*0.5,(pA.Y+pB.Y)*0.5,(pA.Z+pB.Z)*0.5)
        pcall(function()
            part.CFrame=CFrame.lookAt(mid,pB)
            part.Size=Vector3.new(thickness,thickness,len)
            part.Color=color
            part.Transparency=transparency
        end)
    end

    local function placePlate3D(part,center,way,sizeXY,thickness,color,transparency)
        pcall(function()
            part.CFrame=CFrame.lookAt(center,center+way*10)
            part.Size=Vector3.new(sizeXY,sizeXY,thickness)
            part.Color=color
            part.Transparency=transparency
        end)
    end

    local function hidePayload3DVisuals(self)
        if self.payload3DParts then
            for _,part in ipairs(self.payload3DParts) do
                pcall(function() part.Transparency=1 end)
            end
        end
        if self.payloadCorridorLabel then pcall(function() self.payloadCorridorLabel.Visible=false end) end
    end

    function R:computePayloadCorridorPreview(character,root)
        local rules=self:extraModule("PayloadRules","Gameplay/Combat/Payload")
        local nowLocal=skillLocalClock(self,"payloadClock")
        if not self.payloadChargeStartClock then self.payloadChargeStartClock=nowLocal end
        local elapsed=nowLocal-self.payloadChargeStartClock
        local wsNow=nil
        if S.Workspace then
            local okS,v=pcall(function() return S.Workspace:GetServerTimeNow() end)
            if okS and C.finite(v) then wsNow=v end
        end
        local stamp=numAttr(character,"Payload")
        if wsNow and stamp and wsNow-stamp>=-0.2 and wsNow-stamp<=20 then
            elapsed=math.max(0,wsNow-stamp)
        end
        if elapsed<0 then elapsed=0 end
        local lost=numAttr(character,"PayloadFed") or 0

        local power=nil
        if type(rules)=="table" and type(rules.Held)=="function" then
            local ok,v=pcall(rules.Held,elapsed,lost,character)
            if ok and C.finite(v) then power=math.clamp(v,0,1) end
        end
        if not power then
            power=math.clamp((elapsed+math.min(math.max(lost,0),0.75)*0.0125-0.28)/2.72,0,1)
        end

        local row=nil
        if type(rules)=="table" and type(rules.Row)=="function" then
            local ok,r=pcall(rules.Row,power)
            if ok and type(r)=="table" and C.finite(r.Range) and C.finite(r.Mouth) and C.finite(r.Flare) then row=r end
        end
        if not row then
            row={}
            for _,k in ipairs({"Mouth","Flare","Range","Side","Cooldown"}) do
                row[k]=PAYLOAD_TAP[k]+(PAYLOAD_FULL[k]-PAYLOAD_TAP[k])*power
            end
        end

        local camera=S.Workspace.CurrentCamera
        local dir=camera and camera.CFrame and vec3Of(camera.CFrame.LookVector) or nil
        if not dir then dir=Vector3.new(0,0,-1) end
        local rootPos=vecPos(root)
        if not rootPos then return nil end
        local flatRef=Vector3.new(dir.X,0,dir.Z)
        if flatRef.Magnitude<0.001 then flatRef=Vector3.new(0,0,-1) end

        local way=nil
        if type(rules)=="table" and type(rules.Way)=="function" then
            local ok,w=pcall(rules.Way,dir,flatRef)
            if ok then way=vec3Of(w) end
        end
        if not way then way=payloadWayFallback(dir) end
        way=payloadUnitOr(way,Vector3.new(0,0,-1))

        local reach=nil
        if type(rules)=="table" and type(rules.Reach)=="function" then
            local ok,r=pcall(rules.Reach,row,way)
            if ok and C.finite(r) and r>0 then reach=r end
        end
        if not reach then
            local ratio=math.clamp(math.abs(math.asin(math.clamp(way.Y,-1,1)))/math.rad(78),0,1)
            reach=row.Range*(1-0.15*ratio)
        end

        local origin=nil
        if type(rules)=="table" and type(rules.Leaves)=="function" then
            local ok,o=pcall(function() return rules.Leaves(root.CFrame,way,power) end)
            if ok then origin=vec3Of(o) end
        end
        if not origin then
            local unitH=payloadUnitOr(Vector3.new(way.X,0,way.Z),Vector3.new(0,0,-1))
            origin=rootPos+unitH*2.3+Vector3.new(0,1.2,0)
        end

        local widthFn=nil
        if type(rules)=="table" and type(rules.Width)=="function" then
            widthFn=function(d)
                local ok,v=pcall(rules.Width,row,d)
                if ok and C.finite(v) then return v end
                return payloadWidthAt(row,d)
            end
        else
            widthFn=function(d) return payloadWidthAt(row,d) end
        end

        local hitCount=0
        for _,entry in ipairs(self.actors or {}) do
            if type(entry)=="table" and entry.Friendly~=true and entry.Model and entry.Model~=character then
                local okP,parent=pcall(function() return entry.Model.Parent end)
                local alive=true
                if entry.Humanoid then local okH,hp=pcall(function() return entry.Humanoid.Health end);if okH and hp~=nil and hp<=0 then alive=false end end
                if okP and parent~=nil and alive and attrOf(entry.Model,"Dead")~=true then
                    local tp=vecPos(entry.Root) or vecPos(rootOfModel(entry.Model))
                    if tp then
                        local rel=tp-origin
                        local proj=rel:Dot(way)
                        if proj>=-1.5 and proj<=reach then
                            local perpVec=rel-way*proj
                            local perp=math.sqrt(perpVec.X*perpVec.X+perpVec.Y*perpVec.Y+perpVec.Z*perpVec.Z)
                            if perp<=widthFn(math.max(proj,0))+1.5 then hitCount+=1 end
                        end
                    end
                end
            end
        end

        return {
            Power=power,Row=row,Way=way,Reach=reach,Origin=origin,
            Cooldown=tonumber(row.Cooldown) or (6+21*power),HitCount=hitCount,
            Mouth=row.Mouth,Flare=row.Flare,Side=tonumber(row.Side) or 0,
            WidthFn=widthFn,
        }
    end

    function R:updatePayloadCorridor()
        if not self.settings.payloadCorridor then
            if self.payloadCorridorGui or self.payload3DFolder or self.payloadChargeStartClock then self:stopPayloadCorridor() end
            self.payloadStatusText="Payload 预览未开启（蓄力时显示）"
            return
        end
        local character,humanoid,root=self:body()
        if not character or not root then
            self.payloadChargeStartClock=nil
            self.payloadCorridorPreview=nil
            hidePayload3DVisuals(self)
            self.payloadStatusText="Payload 预览：等待角色"
            return
        end
        local localFlag=attrOf(character,"PayloadLocal")==true
        local tagFlag=false
        if not localFlag and S.Collection and type(S.Collection.HasTag)=="function" then
            local okT,tv=pcall(function() return S.Collection:HasTag(character,"Payload") end)
            tagFlag=okT and tv==true
        end
        if not (localFlag or tagFlag) then
            self.payloadChargeStartClock=nil
            self.payloadCorridorPreview=nil
            hidePayload3DVisuals(self)
            self.payloadStatusText="Payload 预览就绪 · 按住 Payload 键蓄力时显示 3D 蓝色走廊"
            return
        end

        local info=self:computePayloadCorridorPreview(character,root)
        self.payloadCorridorPreview=info
        if not info then
            hidePayload3DVisuals(self)
            return
        end

        local parts=ensurePayload3DPool(self)
        if parts then
            local origin,way,reach=info.Origin,info.Way,info.Reach
            local flatU=payloadUnitOr(Vector3.new(way.X,0,way.Z),Vector3.new(0,0,-1))
            local right=payloadUnitOr(Vector3.new(-flatU.Z,0,flatU.X),Vector3.new(1,0,0))
            local up=payloadUnitOr(payloadCrossVec(right,way),Vector3.new(0,1,0))
            local widthFn=info.WidthFn or function(d) return payloadWidthAt(info.Row,d) end
            local wNear=math.max(widthFn(0),1.2)
            local wFar=math.max(widthFn(reach),1.2)
            local fCenter=origin+way*reach
            local corners={}
            for i=1,4 do
                local s=PAYLOAD_CORNER_SIGNS[i]
                corners[i]=origin+right*(wNear*s[1])+up*(wNear*s[2])
                corners[i+4]=fCenter+right*(wFar*s[1])+up*(wFar*s[2])
            end
            for i=1,12 do
                local edge=PAYLOAD_BOX_EDGES[i]
                placeBeam3D(parts[i],corners[edge[1]],corners[edge[2]],0.28,PAYLOAD_BLUE,0.1)
            end
            local cA,cB=origin+way*(reach*0.35),origin+way*(reach*0.7)
            placePlate3D(parts[13],cA,way,math.max(widthFn(reach*0.35),1.2)*2,0.08,PAYLOAD_BLUE_FILL,0.86)
            placePlate3D(parts[14],cB,way,math.max(widthFn(reach*0.7),1.2)*2,0.08,PAYLOAD_BLUE_FILL,0.86)
            placePlate3D(parts[15],fCenter,way,wFar*2,0.12,PAYLOAD_BLUE_FILL,0.78)
            placePlate3D(parts[16],origin,way,1.3,1.3,PAYLOAD_BLUE,0.05)
        end

        local label=ensurePayloadHudGui(self)
        local labelText=string.format("Payload 蓄力 %d%% · 射程 %.0fm · 走廊内 %d 人 · 冷却约 %.1fs",math.floor(info.Power*100+0.5),info.Reach,info.HitCount,info.Cooldown)
        if label then
            pcall(function()
                label.Text=labelText
                label.TextColor3=PAYLOAD_TEXT_BLUE
                label.Visible=true
            end)
        end
        self.payloadStatusText=labelText
    end

    R:every("combat/payloadCorridor",0.03,function()
        pcall(R.restoreEntryIdentity,R)
        local ok=pcall(R.updatePayloadCorridor,R)
        if not ok then
            -- Never throw to R:Run (prevents releaseInputs / auto-off); hide preview parts on transient errors.
            if R.payload3DParts then for _,p in ipairs(R.payload3DParts) do pcall(function() p.Transparency=1 end) end end
        end
    end,{})

    -- Clean any orphaned Payload corridor GUIs left by v1.17.22 immediately on load.
    pcall(function() R:cleanupOrphanedPayloadPreview() end)

    local priorHowitzerSetting=R.onSetting
    R.onSetting=function(self,name,value)
        if priorHowitzerSetting then priorHowitzerSetting(self,name,value) end
        if name=="howitzerGrab" then
            if not value then
                self:stopHowitzerGrab()
            else
                self.howitzerStatusText="Howitzer 冲脸自瞄待命 · 按原生键释放自动锁人"
            end
        elseif name=="payloadCorridor" then
            if not value then
                self:stopPayloadCorridor()
            else
                self.payloadStatusText="Payload 预览就绪 · 按住 Payload 键蓄力时显示 3D 蓝色走廊"
            end
        end
    end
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
        if self.clearSpinSlamLock then self:clearSpinSlamLock() end
        self:stopNavigation();self:releaseGroundDrive()
        self.jumpHeld=false;self.jumpAt=nil
        if self.stopWheelHeight then self:stopWheelHeight() end
        if self.stopWaterDrive then self:stopWaterDrive() end
        if self.stopNoFallOff then self:stopNoFallOff() end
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
        local ride=tonumber(R.settings.vehicleRideHeight) or 0
        local driftAssist=R.settings.driftAssist==true
        if not R.settings.vehicle and math.abs(ride)<=0.001 and not driftAssist then R.ledger:restore("vehicle");R.carPatch=nil;return end
        local drive=R:need("Drive",{"GetCar","IsDriving"})
        local car=drive.GetCar()
        if not car or not drive.IsDriving() then R.ledger:restore("vehicle");R.carPatch=nil;return end
        if car==R.carPatch and R.carRevision==R.revision then assert(R.ledger:owned("vehicle"),"载具参数被其他代码更新");return end
        R.ledger:restore("vehicle")
        assert(type(car.Kind)=="table" and type(car.Sim)=="table" and type(car.Sim.Tune)=="table","载具模拟接口不匹配")
        local kind=table.clone(car.Kind)
        if R.settings.vehicle then
            if C.finite(kind.TopSpeed) then kind.TopSpeed*=R.settings.vehicleScale end
            if C.finite(kind.Brake) then kind.Brake*=R.settings.vehicleBrake end
            if type(kind.Engine)=="table" then
                kind.Engine=table.clone(kind.Engine)
                if C.finite(kind.Engine.Torque) then kind.Engine.Torque*=R.settings.vehicleScale end
            end
        end
        if math.abs(ride)>0.001 and type(kind.Suspension)=="table" then
            kind.Suspension=table.clone(kind.Suspension)
            local rest=tonumber(kind.Suspension.Rest) or 0.5
            kind.Suspension.Rest=math.max(0.12,rest+ride)
        end
        local physics=R:need("VehiclePhysics",{"Tune"})
        local tune=physics.Tune(kind)
        if driftAssist and type(tune)=="table" then
            local grip=tonumber(tune.DriftGrip) or 1
            if grip<1 and type(kind)=="table" and not kind.Flight and not kind.Boat then
                tune=table.clone(tune)
                if type(tune.Drift)=="table" then tune.Drift=table.clone(tune.Drift) end
                tune.DriftGrip=math.min(grip,0.52)
                tune.DriftHold={Angle=math.rad(36),Gain=0.6,Damp=0.1,Swing=0.6,Keep=0.3}
            end
        end
        local ok,message=pcall(function()
            R:patch("vehicle",car,"Kind",kind)
            if car.Sim.Kind~=nil then R:patch("vehicle",car.Sim,"Kind",kind) end
            R:patch("vehicle",car.Sim,"Tune",tune)
        end)
        if not ok then R.ledger:restore("vehicle");error(message,0) end
        R.carPatch,R.carRevision=car,R.revision
    end,{"vehicle","vehicleRideHeight","driftAssist"})

    -- Independent per-wheel height: wraps Client/Vehicles/Body.SetWheels only for the current
    -- vehicle Built of the local player (driver seat via Drive.GetCar, passenger seat via the
    -- numeric Vehicle attribute + Presentation.Get(Id).Built). Body.SetWheels places wheel i at
    -- body-space Spec.Mount - Vector3.new(0, ext[i], 0), so ext[i] - h raises wheel i by h studs.
    local MAX_WHEEL_SLIDERS=16
    R.wheelHeightMaxSliders=MAX_WHEEL_SLIDERS
    R.wheelHeightCount=0
    R.wheelHeightShownCount=0
    R.wheelHeightStatusText="未开启 · 需在载具上开启（自动识别轮子数量）"
    R.limits=R.limits or {}
    for i=1,MAX_WHEEL_SLIDERS do R.limits["wheelHeight"..i]={-1,10} end

    function R:stopWheelHeight()
        self.wheelHeightBuilt=nil
        self.wheelHeightCount=0
        self.wheelHeightShownCount=0
        self.wheelHeightActive=false
        self.wheelHeightPendingSince=nil
        if self.ledger and self.ledger.Groups and self.ledger.Groups.wheelHeight then
            self.ledger:restore("wheelHeight")
        end
    end

    function R:resolveWheelVehicle()
        local character,humanoid=self:body()
        if humanoid and humanoid.Health<=0 then return nil,0,false,"角色已死亡" end
        local drive=self:module("Drive")
        if drive and type(drive.GetCar)=="function" and type(drive.IsDriving)=="function" then
            local ok,car,driving=pcall(function() return drive.GetCar(),drive.IsDriving() end)
            if ok and driving and type(car)=="table" then
                local built=type(car.Built)=="table" and car.Built or nil
                local n=built and type(built.Wheels)=="table" and #built.Wheels or 0
                if built and n>0 then return built,n,true,"驾驶位" end
                return nil,0,true,"当前驾驶载具轮组准备中"
            end
        end
        if character and type(character.GetAttribute)=="function" then
            local okA,vid=pcall(character.GetAttribute,character,"Vehicle")
            if okA and type(vid)=="number" then
                local pres=self:module("VehiclePresentation")
                if pres and type(pres.Get)=="function" then
                    local okP,view=pcall(pres.Get,vid)
                    if okP and type(view)=="table" and type(view.Built)=="table" then
                        local built=view.Built
                        local n=type(built.Wheels)=="table" and #built.Wheels or (type(view.Kind)=="table" and type(view.Kind.Wheels)=="table" and #view.Kind.Wheels or 0)
                        if n>0 then return built,n,true,"乘客位" end
                    end
                end
                return nil,0,true,"载具轮组准备中"
            end
        end
        return nil,0,false,"未在载具上"
    end

    function R:ensureWheelHeightHook()
        local bodyMod=self:module("VehicleBody")
        if bodyMod==nil then return false,"等待载具外观模块（Body）就绪" end
        if type(bodyMod)~="table" or type(bodyMod.SetWheels)~="function" then error("VehicleBody.SetWheels 接口缺失",0) end
        if not (self.ledger.Groups and self.ledger.Groups.wheelHeight) then
            local original=bodyMod.SetWheels
            self.wheelHeightOriginal=original
            self:patch("wheelHeight",bodyMod,"SetWheels",function(b,pose,ext,steer,spins,extra,...)
                local target=R.wheelHeightBuilt
                if R.running and R.settings.wheelHeight and target~=nil and b==target then
                    local n=tonumber(R.wheelHeightShownCount) or 0
                    if n>0 then
                        local anyOffset=false
                        for i=1,n do
                            if (tonumber(R.settings["wheelHeight"..i]) or 0)~=0 then anyOffset=true;break end
                        end
                        if anyOffset then
                            local out={}
                            for i=1,n do
                                local base=type(ext)=="table" and (tonumber(ext[i]) or 0) or (tonumber(ext) or 0)
                                local h=math.clamp(tonumber(R.settings["wheelHeight"..i]) or 0,-1,10)
                                out[i]=base-h
                            end
                            return original(b,pose,out,steer,spins,extra,...)
                        end
                    end
                end
                return original(b,pose,ext,steer,spins,extra,...)
            end)
        end
        return true
    end

    function R:syncWheelHeight()
        if not self.settings.wheelHeight then
            if self.wheelHeightActive or self.wheelHeightBuilt~=nil or (self.ledger.Groups and self.ledger.Groups.wheelHeight) then
                self:stopWheelHeight()
            end
            self.wheelHeightStatusText="未开启 · 需在载具上开启（自动识别轮子数量）"
            return true
        end
        local built,count,inVehicle,why=self:resolveWheelVehicle()
        if not inVehicle then
            self:stopWheelHeight()
            self.wheelHeightStatusText="不在载具上，已自动关闭"
            self:off("wheelHeight","轮子高度仅在载具上开启，不在载具上已自动关闭")
            return false
        end
        local okHook,hookErr=self:ensureWheelHeightHook()
        if built and count>0 then
            self.wheelHeightPendingSince=nil
            self.wheelHeightCount=count
            self.wheelHeightShownCount=math.min(count,MAX_WHEEL_SLIDERS)
            self.wheelHeightBuilt=okHook and built or nil
            self.wheelHeightActive=okHook==true
            if not okHook then
                self.wheelHeightStatusText=hookErr or "载具外观模块尚未就绪"
            elseif count>MAX_WHEEL_SLIDERS then
                self.wheelHeightStatusText=string.format("已适配：%d 个轮子（%s），滑块池上限 %d 个，仅前 %d 个生效",count,tostring(why),MAX_WHEEL_SLIDERS,MAX_WHEEL_SLIDERS)
            else
                self.wheelHeightStatusText=string.format("已适配当前载具：%d 个轮子（%s）· 显示 %d 个滑块",count,tostring(why),count)
            end
            return true
        end
        self.wheelHeightBuilt=nil
        self.wheelHeightCount=0
        self.wheelHeightShownCount=0
        self.wheelHeightActive=false
        self.wheelHeightPendingSince=self.wheelHeightPendingSince or os.clock()
        if os.clock()-self.wheelHeightPendingSince>3 then
            self:stopWheelHeight()
            self.wheelHeightStatusText="当前载具没有可调轮子，已自动关闭"
            self:off("wheelHeight","当前载具没有可调轮子（3 秒内未识别到轮组），已自动关闭")
            return false
        end
        self.wheelHeightStatusText=okHook and "已就座，正在识别当前载具的轮子…" or tostring(hookErr or "载具轮组准备中")
        return true
    end

    R:every("motion/wheelHeight",0.1,function()
        local ok,message=pcall(R.syncWheelHeight,R)
        if not ok then
            pcall(R.stopWheelHeight,R)
            R.wheelHeightStatusText="运行异常，已关闭并还原"
            R:off("wheelHeight",tostring(message))
        end
    end)
    -- 水上开：只在当前驾驶的陆地载具自己的 Sim 实例表上覆盖 Step（不碰共享 VehiclePhysics 元表，其他车/AI 车不受影响）。
    -- 本地隐形托板顶面放在实时水面高度，平时 CanCollide=false；只在同步调用原生 Step 期间临时 CanCollide=true，
    -- 同时把托板加入 Overlap 过滤表使车体碰撞盒检测查不到它（原数组引用不改、调用后原样恢复），物理求解器永远看不到可碰撞托板。
    local WATER_PLATE_THICK=2
    local WATER_PLATE_SIZE=240
    R.waterDriveStatusText="未开启 · 开启后驾驶陆地载具可在水面行驶"
    R.waterDriveActive=false

    local function waterDriveMaxReach(sim)
        local reach=0
        local tune=type(sim.Tune)=="table" and sim.Tune or nil
        local wheels=tune and type(tune.Wheels)=="table" and tune.Wheels or nil
        if wheels then
            for _,w in ipairs(wheels) do
                if type(w)=="table" then
                    local mountY=type(w.Mount)=="table" and (tonumber(w.Mount.Y) or 0) or 0
                    local travel=tonumber(w.Travel) or 1.5
                    local radius=tonumber(w.Radius) or 1.5
                    reach=math.max(reach,-mountY+travel+radius)
                end
            end
        end
        if reach<=0 then return 6 end
        return math.clamp(reach+1,4.5,16)
    end

    local function clearWaterDrive(R,statusText)
        R.waterDriveWaterY=nil
        R.waterDriveTerrainY=nil
        R.waterDriveTerrainAt=nil
        R.waterDriveTerrainPos=nil
        R.waterDriveActive=false
        if R.ledger and R.ledger.Groups and R.ledger.Groups.waterDrive then
            R.ledger:restore("waterDrive")
        end
        R.waterDriveSim=nil
        if R.waterDrivePlate~=nil then
            local plate=R.waterDrivePlate
            R.waterDrivePlate=nil
            pcall(function() plate:Destroy() end)
        end
        if statusText then R.waterDriveStatusText=statusText end
    end

    function R:stopWaterDrive()
        clearWaterDrive(self,"未开启 · 开启后驾驶陆地载具可在水面行驶")
    end

    local function ensureWaterDrivePlate(R)
        local plate=R.waterDrivePlate
        if plate~=nil then return plate end
        local ok,part=pcall(function()
            local p=Instance.new("Part")
            p.Name="LocalWaterDriveSurface"
            p.Anchored=true
            p.CanCollide=false
            p.CanQuery=true
            p.Transparency=1
            p.Size=Vector3.new(WATER_PLATE_SIZE,WATER_PLATE_THICK,WATER_PLATE_SIZE)
            p.Material=(Enum.Material and Enum.Material.Asphalt) or nil
            p.CollisionGroup="Default"
            p.CanTouch=false
            p.CastShadow=false
            p.Parent=R.Services.Workspace
            return p
        end)
        if not ok or part==nil then
            if part then pcall(function() part:Destroy() end) end
            return nil
        end
        R.waterDrivePlate=part
        return part
    end

    function R:waterDriveWaterAt(x,z,refY)
        local sea=self:module("Sea")
        if type(sea)=="table" and type(sea.SurfaceAt)=="function" then
            local ok,surf=pcall(sea.SurfaceAt,x,z)
            if ok and C.finite(surf) then return surf end
        end
        -- Sea.SurfaceAt 在内陆水域（内陆湖/河/泳池）按设计返回 nil，这些水域用 Terrain 水体射线兜底（0.1s 缓存避免子步重复打射线）。
        local now=os.clock()
        if self.waterDriveTerrainAt~=nil and now-self.waterDriveTerrainAt<0.1 and self.waterDriveTerrainPos~=nil
            and math.abs(self.waterDriveTerrainPos[1]-x)<6 and math.abs(self.waterDriveTerrainPos[2]-z)<6 then
            return self.waterDriveTerrainY
        end
        self.waterDriveTerrainAt=now
        self.waterDriveTerrainPos={x,z}
        self.waterDriveTerrainY=nil
        local ws=self.Services.Workspace
        local terrain=ws and ws.Terrain
        if terrain and type(ws.Raycast)=="function" and type(RaycastParams)=="table" and type(RaycastParams.new)=="function" then
            local rp=self.waterDriveTerrainParams
            if rp==nil then
                local okP,created=pcall(function()
                    local params=RaycastParams.new()
                    params.FilterType=Enum.RaycastFilterType.Include
                    params.FilterDescendantsInstances={terrain}
                    params.IgnoreWater=false
                    params.RespectCanCollide=false
                    return params
                end)
                if okP and created~=nil then rp=created;self.waterDriveTerrainParams=rp end
            end
            if rp~=nil then
                local okR,hit=pcall(function()
                    return ws:Raycast(Vector3.new(x,refY+4,z),Vector3.new(0,-80,0),rp)
                end)
                if okR and hit~=nil and type(hit.Position)=="table" and C.finite(hit.Position.Y)
                    and Enum.Material~=nil and hit.Material==Enum.Material.Water then
                    self.waterDriveTerrainY=hit.Position.Y
                end
            end
        end
        return self.waterDriveTerrainY
    end

    -- 返回值约定：(true, ...) 正常完成（含托板支撑或纯原生透传）；(false, errMsg) 表示原生 Step 自身报错（调用方负责清理且不重复执行）。
    -- 函数体内 pcall(original,...) 之后只做普通表字段置值；因此外层 pcall 捕获到的意外抛错只可能发生在原生 Step 执行之前。
    function R:stepWaterDrive(sim,original,dt,input)
        local kind=type(sim.Kind)=="table" and sim.Kind or nil
        local tune=type(sim.Tune)=="table" and sim.Tune or nil
        local pose=type(sim.Pose)=="table" and sim.Pose or nil
        local pos=pose and type(pose.Position)=="table" and pose.Position or nil
        if (kind and (kind.Boat~=nil or kind.Flight~=nil)) or (tune and (tune.Boat~=nil or tune.Flight~=nil))
            or not pos or type(sim.Params)~="table" or type(sim.Overlap)~="table" then
            self.waterDriveActive=false
            return true,original(sim,dt,input)
        end
        local px,py,pz=tonumber(pos.X),tonumber(pos.Y),tonumber(pos.Z)
        if not (px and py and pz and C.finite(px) and C.finite(py) and C.finite(pz)) then
            self.waterDriveActive=false
            return true,original(sim,dt,input)
        end
        local surf=self:waterDriveWaterAt(px,pz,py)
        if not C.finite(surf) then
            self.waterDriveActive=false
            return true,original(sim,dt,input)
        end
        -- 垂直窗口：水面低于车轮悬挂最大下探范围（桥/高架高于水面很多）或高于车身原点 3 studs 以上时不干预。
        -- 岸边的沙地/路面若高于水面，原生悬挂射线会优先命中更高更近的陆地，因此上下岸自然过渡。
        local maxReach=waterDriveMaxReach(sim)
        if surf<py-maxReach or surf>py+3 then
            self.waterDriveActive=false
            return true,original(sim,dt,input)
        end
        local plate=ensureWaterDrivePlate(self)
        if not plate then
            self.waterDriveActive=false
            return true,original(sim,dt,input)
        end
        plate.CFrame=CFrame.new(px,surf-WATER_PLATE_THICK*0.5,pz)
        local overlap=sim.Overlap
        local oldFilter=overlap.FilterDescendantsInstances
        local newFilter={}
        if type(oldFilter)=="table" then
            for _,inst in ipairs(oldFilter) do newFilter[#newFilter+1]=inst end
        end
        newFilter[#newFilter+1]=plate
        overlap.FilterDescendantsInstances=newFilter
        plate.CanCollide=true
        local packed=table.pack(pcall(original,sim,dt,input))
        plate.CanCollide=false
        overlap.FilterDescendantsInstances=oldFilter
        if not packed[1] then
            return false,tostring(packed[2])
        end
        -- 清掉本步子步的水阻残留（只在支撑于水面时），让轮胎按 Asphalt 干地抓地与极速行驶。
        sim.Sunk=0
        sim.Water=nil
        if type(sim.Wheels)=="table" then
            for _,w in ipairs(sim.Wheels) do
                if type(w)=="table" then w.Wet=0 end
            end
        end
        self.waterDriveWaterY=surf
        self.waterDriveActive=true
        return true,table.unpack(packed,2,packed.n)
    end

    function R:ensureWaterDriveSim(sim)
        if type(sim)~="table" or type(sim.Step)~="function" then return false,"当前载具物理实例尚未就绪" end
        local hooked=self.waterDriveSim~=nil and self.waterDriveSim==sim and self.ledger.Groups~=nil and self.ledger.Groups.waterDrive~=nil
        if hooked then return true end
        if self.waterDriveSim~=nil or (self.ledger.Groups and self.ledger.Groups.waterDrive) then
            clearWaterDrive(self,nil)
        end
        local original=sim.Step
        local function wrappedStep(stepSelf,dt,input)
            if not R.running or not R.settings.waterDrive or stepSelf~=R.waterDriveSim or type(dt)~="number" then
                return original(stepSelf,dt,input)
            end
            local results=table.pack(pcall(R.stepWaterDrive,R,stepSelf,original,dt,input))
            if results[1] and results[2]==true then
                return table.unpack(results,3,results.n)
            end
            if results[1] then
                -- 原生 Step 自身报错：只清理一次并向外抛出原错误，绝不重复执行一次原生物理步进。
                pcall(clearWaterDrive,R,nil)
                pcall(R.off,R,"waterDrive","水上开运行异常已自动关闭："..tostring(results[3]))
                error(results[3],0)
            end
            -- 托板准备/参数处理在调用原生 Step 之前抛错：清理并补跑一次原生 Step，保证车辆物理不断帧。
            pcall(clearWaterDrive,R,nil)
            pcall(R.off,R,"waterDrive","水上开准备阶段异常已自动关闭："..tostring(results[2]))
            return original(stepSelf,dt,input)
        end
        self.waterDriveSim=sim
        self.waterDriveOrigStep=original
        local ok,err=pcall(function() self:patch("waterDrive",sim,"Step",wrappedStep) end)
        if not ok then
            self.waterDriveSim=nil
            self.ledger:restore("waterDrive")
            return false,tostring(err)
        end
        return true
    end

    function R:syncWaterDrive()
        if not self.settings.waterDrive then
            if self.waterDriveSim~=nil or self.waterDrivePlate~=nil or (self.ledger.Groups and self.ledger.Groups.waterDrive) then
                self:stopWaterDrive()
            else
                self.waterDriveStatusText="未开启 · 开启后驾驶陆地载具可在水面行驶"
            end
            return true
        end
        local drive=self:module("Drive")
        if type(drive)~="table" or type(drive.GetCar)~="function" or type(drive.IsDriving)~="function" then
            self.waterDriveActive=false
            self.waterDriveStatusText="等待载具驾驶模块（Drive）就绪"
            return true
        end
        local ok,car,driving=pcall(function() return drive.GetCar(),drive.IsDriving() end)
        if not ok or not driving or type(car)~="table" then
            if self.waterDriveSim~=nil or self.waterDrivePlate~=nil then clearWaterDrive(self,nil) end
            self.waterDriveActive=false
            self.waterDriveStatusText="待命 · 当前未驾驶载具（开关保持开启，驾驶陆地载具后自动生效）"
            return true
        end
        local sim=car.Sim
        local kind=(type(sim)=="table" and type(sim.Kind)=="table" and sim.Kind) or (type(car.Kind)=="table" and car.Kind or nil)
        local tune=type(sim)=="table" and type(sim.Tune)=="table" and sim.Tune or nil
        if (kind and (kind.Boat~=nil or kind.Flight~=nil)) or (tune and (tune.Boat~=nil or tune.Flight~=nil)) then
            if self.waterDriveSim~=nil or self.waterDrivePlate~=nil then clearWaterDrive(self,nil) end
            self.waterDriveActive=false
            self.waterDriveStatusText="当前为船只/飞行器 · 原生已能在水中/空中行驶，本功能不干预（换陆地载具后自动生效）"
            return true
        end
        local okHook,err=self:ensureWaterDriveSim(sim)
        if not okHook then
            self.waterDriveActive=false
            self.waterDriveStatusText="待命 · "..tostring(err)
            return true
        end
        if self.waterDriveActive and self.waterDriveWaterY~=nil then
            self.waterDriveStatusText=string.format("水面行驶中 · 实时水面高度 %.2f（轮胎抓地按干地计算）",self.waterDriveWaterY)
        else
            self.waterDriveStatusText="已生效待命 · 驶上水面自动托住车轮（陆地/桥面上方保持原生物理）"
        end
        return true
    end

    R:every("motion/waterDrive",0.1,function()
        local ok,message=pcall(R.syncWaterDrive,R)
        if not ok then
            pcall(clearWaterDrive,R,nil)
            R.waterDriveStatusText="运行异常，已关闭并还原"
            R:off("waterDrive",tostring(message))
        end
    end)
    -- 不摔车（摩托专用，Kind.Class == "Bike"）：拦截原生 BikeThrow 甩车与布娃娃强制下车。
    -- 原生链路：摩托超速且撞击水平 Δv 达阈值时 Damage.Throws(Kind,...) 返回 true -> Frame(v582) 或 Drive.Crash 调 ThrowOff
    --   -> u10.Stop("thrown") 本地下车 + Thrown.Throw(抛飞 Root、扣 Humanoid.Health、Ragdoll.Ahead 并 SetAttribute("Ragdolled",true)，
    --      再发 Network:Send("Vehicles", {Action="Thrown",...}, true) 请服务端正式甩下摩托)。
    -- 另 Character.Ragdolled 属性变 true 时信号回调调 u10.Stop("ragdoll")。
    -- 本功能只包装三个模块表的公开字段（Damage.Throws / Thrown.Throw / Drive.Stop），不改 Network 字段、不发伪造包，
    -- 反而彻底拦掉原生 Thrown 请求包；手动按 F 下车（exit/bail）、server/died/lost/fell 等停止原因一律放行。
    R.noFallOffStatusText="未开启 · 开启后摩托碰撞、撞击不再把你甩下车"
    R.noFallOffActive=false
    R.noFallOffInstalled=nil
    R.noFallOffBikeCache=false
    R.noFallOffBikeCacheAt=0

    local function isBikeKind(kind)
        return type(kind)=="table" and kind.Class=="Bike"
    end

    local function sessionIsBike(session)
        if type(session)~="table" then return false end
        if isBikeKind(session.Kind) then return true end
        if type(session.Sim)=="table" and isBikeKind(session.Sim.Kind) then return true end
        return false
    end

    function R:stopNoFallOff()
        self.noFallOffActive=false
        self.noFallOffInstalled=nil
        self.noFallOffBikeCache=false
        self.noFallOffBikeCacheAt=0
        if self.ledger and self.ledger.Groups and self.ledger.Groups.noFallOff then
            self.ledger:restore("noFallOff")
        end
    end

    function R:isRidingBikeNow()
        local now=os.clock()
        if now-(self.noFallOffBikeCacheAt or 0)<0.25 then return self.noFallOffBikeCache==true end
        local riding=false
        local drive=self:module("Drive")
        if type(drive)=="table" and type(drive.GetCar)=="function" then
            local ok,car=pcall(drive.GetCar)
            if ok and type(car)=="table" and car.Ended~=true then
                riding=sessionIsBike(car)
            end
        end
        self.noFallOffBikeCache=riding==true
        self.noFallOffBikeCacheAt=now
        return self.noFallOffBikeCache==true
    end

    function R:ensureNoFallOffHooks(damage,thrown,drive)
        local installed=self.noFallOffInstalled
        if installed~=nil and self.ledger:owned("noFallOff") then
            local ok=true
            for _,item in ipairs(installed) do
                if item.Object[item.Key]~=item.Value then ok=false;break end
            end
            if ok then
                local readyCount=0
                if type(damage)=="table" and type(damage.Throws)=="function" then readyCount+=1 end
                if type(thrown)=="table" and type(thrown.Throw)=="function" then readyCount+=1 end
                if type(drive)=="table" and type(drive.Stop)=="function" then readyCount+=1 end
                if readyCount==#installed then return #installed>0 end
            end
        end
        if self.ledger.Groups and self.ledger.Groups.noFallOff then self:stopNoFallOff() end
        local list={}
        self.noFallOffInstalled=list

        if type(damage)=="table" and type(damage.Throws)=="function" then
            local origThrows=damage.Throws
            self:patch("noFallOff",damage,"Throws",function(kind,speed,dv,...)
                if R.running and R.settings.noFallOff and isBikeKind(kind) then return false end
                return origThrows(kind,speed,dv,...)
            end)
            list[#list+1]={Object=damage,Key="Throws",Value=damage.Throws}
        end

        if type(thrown)=="table" and type(thrown.Throw)=="function" then
            local origThrow=thrown.Throw
            self:patch("noFallOff",thrown,"Throw",function(session,...)
                if R.running and R.settings.noFallOff and sessionIsBike(session) then return end
                return origThrow(session,...)
            end)
            list[#list+1]={Object=thrown,Key="Throw",Value=thrown.Throw}
        end

        if type(drive)=="table" and type(drive.Stop)=="function" then
            local origStop=drive.Stop
            self:patch("noFallOff",drive,"Stop",function(reason,...)
                if R.running and R.settings.noFallOff and (reason=="thrown" or reason=="ragdoll") and R:isRidingBikeNow() then
                    return
                end
                return origStop(reason,...)
            end)
            list[#list+1]={Object=drive,Key="Stop",Value=drive.Stop}
        end

        self.noFallOffActive=#list>0
        return #list>0
    end

    function R:syncNoFallOff()
        if not self.settings.noFallOff then
            if self.noFallOffActive or self.noFallOffInstalled~=nil or (self.ledger.Groups and self.ledger.Groups.noFallOff) then
                self:stopNoFallOff()
            end
            self.noFallOffStatusText="未开启 · 开启后摩托碰撞、撞击不再把你甩下车"
            return true
        end
        local damage=self:module("VehicleDamage")
        local thrown=self:module("DriveThrown")
        local drive=self:module("Drive")
        local okHook=self:ensureNoFallOffHooks(damage,thrown,drive)
        if not okHook then
            self.noFallOffStatusText="正在加载摩托车载模块（Drive / Thrown / Damage）…"
            return true
        end
        if self:isRidingBikeNow() then
            self.noFallOffStatusText="保护中：当前在摩托上 · 撞车不甩人、不扣摔车血、不因布娃娃下车（按 F 正常下车）"
        else
            self.noFallOffStatusText="已就绪待命：开关保持开启，骑上摩托自动生效（不影响四轮汽车）"
        end
        return true
    end

    R:every("motion/noFallOff",0.1,function()
        local ok,message=pcall(R.syncNoFallOff,R)
        if not ok then
            pcall(R.stopNoFallOff,R)
            R.noFallOffStatusText="运行异常，已关闭并还原"
            R:off("noFallOff",tostring(message))
        end
    end)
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

    -- ===== 动画播放器（游戏原生 AnimationManager / CustomAnimation 库）=====
    R.animationNames={
        "BaseballBat/Heavy",
        "BaseballBat/M1/1",
        "BaseballBat/M1/2",
        "BaseballBat/M1/3",
        "BaseballBat/M1/4",
        "Baton/Heavy",
        "Baton/Idle",
        "Baton/M1/1",
        "Baton/M1/2",
        "Baton/M1/3",
        "Baton/M1/4",
        "CandyCane/Heavy",
        "CandyCane/M1/1",
        "CandyCane/M1/2",
        "CandyCane/M1/3",
        "CandyCane/M1/4",
        "CandyCane/M1/5",
        "Crowbar/Heavy",
        "Crowbar/M1/1",
        "Crowbar/M1/2",
        "Crowbar/M1/3",
        "Crowbar/M1/4",
        "Default/Getup",
        "Default/Idle",
        "Fists/Block/Idle",
        "Fists/Block/Reactions/1",
        "Fists/Block/Reactions/2",
        "Fists/Block/Reactions/3",
        "Fists/Brawl/M1/1",
        "Fists/Brawl/M1/2",
        "Fists/Brawl/M1/3",
        "Fists/Brawl/M1/4",
        "Fists/Brawl/M1/5",
        "Fists/Equip",
        "Fists/Heavy",
        "Fists/M1/1",
        "Fists/M1/2",
        "Fists/M1/3",
        "Fists/M1/4",
        "Fists/M1/5",
        "Fists/Stomp",
        "HitReactions/1",
        "HitReactions/2",
        "HitReactions/3",
        "HitReactions/4",
        "HitReactions/DodgePassive/1",
        "HitReactions/DodgePassive/2",
        "HitReactions/Mild/1",
        "HitReactions/Mild/2",
        "Knife/Heavy",
        "Knife/M1/1",
        "Knife/M1/2",
        "Knife/M1/3",
        "Knife/M1/4",
        "Knockback/Air/Falling",
        "Knockback/Air/Impact",
        "Knockback/Air/Landing",
        "Knockback/Pounce/DoubleKnockback",
        "Knockback/Roll/KnockbackRoll",
        "Knockback/Wallsplat/Knockback",
        "Knockback/Wallsplat/WallStun",
        "Locomotion/Fall",
        "Locomotion/Jump",
        "Locomotion/Quick Run/1",
        "Locomotion/Quick Run/2",
        "Locomotion/Roblox/Cheer",
        "Locomotion/Roblox/Click To Move Failure",
        "Locomotion/Roblox/Climb",
        "Locomotion/Roblox/Dance 1/1",
        "Locomotion/Roblox/Dance 1/2",
        "Locomotion/Roblox/Dance 1/3",
        "Locomotion/Roblox/Dance 2/1",
        "Locomotion/Roblox/Dance 2/2",
        "Locomotion/Roblox/Dance 2/3",
        "Locomotion/Roblox/Dance 3/1",
        "Locomotion/Roblox/Dance 3/2",
        "Locomotion/Roblox/Dance 3/3",
        "Locomotion/Roblox/Fall",
        "Locomotion/Roblox/Idle/1",
        "Locomotion/Roblox/Idle/2",
        "Locomotion/Roblox/Jump",
        "Locomotion/Roblox/Laugh",
        "Locomotion/Roblox/Point",
        "Locomotion/Roblox/Sit",
        "Locomotion/Roblox/Tool Lunge",
        "Locomotion/Roblox/Tool None",
        "Locomotion/Roblox/Tool Slash",
        "Locomotion/Roblox/Walk",
        "Locomotion/Roblox/Wave",
        "Locomotion/Run",
        "Locomotion/Walk",
        "Medkit/Revive",
        "Movement/Boosts/WallBoost",
        "Movement/Bounce/1",
        "Movement/Climb",
        "Movement/Crouch/Down",
        "Movement/Crouch/Idle",
        "Movement/Crouch/Walk",
        "Movement/Dash/Back",
        "Movement/Dash/Forward",
        "Movement/Dash/Left",
        "Movement/Dash/Right",
        "Movement/Land/Hard",
        "Movement/Land/Soft",
        "Movement/Limbs/Crawl",
        "Movement/Roll",
        "Movement/Slide",
        "Movement/SlideEnd",
        "Movement/SlideKneel",
        "Movement/SlideLoop",
        "Movement/SlideStart",
        "Movement/Swim/Breast",
        "Movement/Swim/Crawl",
        "Movement/Swim/Hover",
        "Movement/Swim/Tread",
        "Movement/Swim/Under",
        "Movement/Vault/Vault1",
        "Movement/Vault/Vault2",
        "Movement/Vault/Vault3",
        "Movement/Vault/Vault4",
        "Movement/Vault/Vault5",
        "Movement/WallRun/Left/Jump",
        "Movement/WallRun/Left/Run",
        "Movement/WallRun/Left/Slide",
        "Movement/WallRun/Left/Start",
        "Movement/WallRun/Right/Jump",
        "Movement/WallRun/Right/Run",
        "Movement/WallRun/Right/Slide",
        "Movement/WallRun/Right/Start",
        "Movement/WallWalk/Gojo/WallLand",
        "Movement/WallWalk/Gojo/WallTakeoff",
        "Powers/Homelander/Fly/Back",
        "Powers/Homelander/Fly/Cruise",
        "Powers/Homelander/Fly/Fast",
        "Powers/Homelander/Fly/Forward",
        "Powers/Homelander/Fly/Hyper",
        "Powers/Homelander/Fly/Idle",
        "Powers/Homelander/Fly/Land",
        "Powers/Homelander/Fly/Left",
        "Powers/Homelander/Fly/Right",
        "Powers/Homelander/Fly/Takeoff",
        "Powers/Homelander/Fly/Thrust",
        "Powers/Homelander/Fly/Up",
        "Powers/Homelander/Obtain",
        "Shield/M1/1",
        "Shield/M1/2",
        "Shield/M1/3",
        "Shield/M1/4",
        "Shield/Slam",
        "Status/Burning",
        "Status/Ignite",
    }
    R.animationNameSet={}
    for _,name in ipairs(R.animationNames) do R.animationNameSet[name]=true end
    R.animationCustomJoints={"腰部"}
    R.animationCustomJointNames={["腰部"]="Waist"}
    local function readClientAnimator(character)
        local candidates={}
        local ok,value=pcall(function() return _G and rawget(_G,"ClientAnimator") end)
        if ok then candidates[#candidates+1]=value end
        ok,value=pcall(function() return shared and rawget(shared,"ClientAnimator") end)
        if ok then candidates[#candidates+1]=value end
        for _,animator in ipairs(candidates) do
            if type(animator)=="table" and animator.Entity==character and not animator._Destroyed and type(animator.Play)=="function" then return animator end
        end
        return nil
    end
    function R:animationManager()
        local character=self.Player and self.Player.Character
        assert(character and character.Parent~=nil and character:FindFirstChildOfClass("Humanoid"),"等待角色")
        local existing=readClientAnimator(character)
        if existing then
            if self.animationOwnedManager and self.animationOwnedManager.Entity~=character then
                pcall(self.animationOwnedManager.Destroy,self.animationOwnedManager);self.animationOwnedManager=nil
            end
            return existing,character
        end
        local owned=self.animationOwnedManager
        if owned and owned.Entity==character and not owned._Destroyed then return owned,character end
        if owned then pcall(owned.Destroy,owned);self.animationOwnedManager=nil end
        local module=self:need("AnimationManager",{"new"})
        owned=module.new(character)
        self.animationOwnedManager=owned
        return owned,character
    end
    local function collectAnimationTracks(track,companion,companions)
        local list,seen={},{}
        local function add(value)
            if value and not seen[value] then seen[value]=true;list[#list+1]=value end
        end
        add(track)
        if type(companion)=="table" then
            for _,value in ipairs(companion) do add(value) end
        elseif companion~=track then add(companion) end
        if type(companions)=="table" then for _,value in ipairs(companions) do add(value) end end
        return list
    end
    local function animationTrackList(record)
        if type(record)~="table" then return {} end
        local list=record.Tracks
        if type(list)~="table" or #list==0 then list={record.Track} end
        return list
    end
    local function markAnimationTracks(self,tracks)
        self.animationOwnedTracks=self.animationOwnedTracks or {}
        for _,track in ipairs(tracks or {}) do if track then self.animationOwnedTracks[track]=true end end
    end
    local function isLocalVisualTrack(track)
        local ok,options=pcall(function() return track.RuntimeOptions end)
        return ok and type(options)=="table" and (options.Origin=="LocalVisual" or options.NoReplicate==true)
    end
    local function destroyAnimationTrack(manager,track)
        if not track then return end
        pcall(function() if type(track.Destroy)=="function" then track:Destroy() end end)
        if manager and not manager._Destroyed then
            pcall(function()
                if type(manager.LocalTracks)=="table" then manager.LocalTracks[track]=nil end
                if type(manager.TrackPaths)=="table" then manager.TrackPaths[track]=nil end
                if type(manager.PlaybackByTrack)=="table" then manager.PlaybackByTrack[track]=nil end
            end)
        end
    end
    local function animationTrackIdle(track)
        local ok,playing=pcall(function() return track.IsPlaying end)
        return ok and playing==false
    end
    local function activeAnimationTracks(self)
        local active={}
        for _,record in ipairs(self.animationTracks or {}) do
            if not record.Retired then
                for _,track in ipairs(animationTrackList(record)) do if track then active[track]=true end end
            end
        end
        return active
    end
    local function reclaimAnimationTracks(self,manager)
        if not manager or manager._Destroyed then return 0 end
        local owned=self.animationOwnedTracks or {}
        local active=activeAnimationTracks(self)
        local candidates={}
        local okTracks,localTracks=pcall(function() return manager.LocalTracks end)
        if okTracks and type(localTracks)=="table" then
            for track in pairs(localTracks) do
                if track and not active[track] and (owned[track] or isLocalVisualTrack(track)) then candidates[#candidates+1]=track end
            end
        end
        for track in pairs(owned) do
            if track and not active[track] then candidates[#candidates+1]=track end
        end
        local destroyed,seen=0,{}
        for _,track in ipairs(candidates) do
            if not seen[track] then
                seen[track]=true
                if animationTrackIdle(track) then
                    owned[track]=nil
                    destroyAnimationTrack(manager,track)
                    destroyed+=1
                end
            end
        end
        return destroyed
    end
    local function retireAnimationRecord(self,record,fade)
        if type(record)~="table" or record.Retired then return end
        record.Retired=true
        local manager=record.Manager
        if manager and not manager._Destroyed then pcall(manager.StopTrack,manager,record.Track,fade or 0.1) end
        local tracks=animationTrackList(record)
        local delay=math.max(tonumber(fade) or 0.1,0)+0.15
        local function release()
            local owned=self.animationOwnedTracks
            for _,track in ipairs(tracks) do
                if owned then owned[track]=nil end
                destroyAnimationTrack(manager,track)
            end
        end
        local scheduled=false
        if type(task)=="table" and type(task.delay)=="function" then
            local ok,thread=pcall(task.delay,delay,release)
            if ok then scheduled=true;if thread and self.nativeTasks then self.nativeTasks[thread]=true end end
        end
        if not scheduled then release() end
    end
    local function animationTrackPlaying(track)
        if not track then return false end
        local ok,playing=pcall(function() return track.IsPlaying end)
        return not ok or playing~=false
    end
    local function stopAnimationRecords(self,fade)
        local records=self.animationTracks or {}
        self.animationTracks={}
        for _,record in ipairs(records) do retireAnimationRecord(self,record,fade or 0.1) end
    end
    function R:animationTrackSpeed()
        if self.settings.fixedAnimation or self.settings.animationPause then return 0 end
        return math.clamp(tonumber(self.settings.animationSpeed) or 1,0.1,5)
    end
    function R:animationFadeValue()
        return math.clamp(tonumber(self.settings.animationFade) or 0.1,0,1)
    end
    function R:refreshAnimationStatus()
        local records=self.animationTracks or {}
        if #records==0 then
            if self.settings.animationPlay then
                self.status.Animation=self.animationWaitPath and ("等待动画资源："..tostring(self.animationWaitPath)) or "等待播放"
            else
                self.status.Animation=nil
            end
            return
        end
        local record=records[#records]
        local prefix="播放中"
        if self.settings.fixedAnimation then
            prefix=string.format("固定动画 %d%%",math.floor(math.clamp(tonumber(self.settings.animationFixedTime) or 0,0,100)+0.5))
        elseif self.settings.animationPause then prefix="已暂停" end
        self.status.Animation=prefix.."："..tostring(record.Path)
    end
    function R:applyAnimationState()
        local records=self.animationTracks or {}
        local speed=self:animationTrackSpeed()
        local fixed=self.settings.fixedAnimation==true
        local percent=math.clamp(tonumber(self.settings.animationFixedTime) or 0,0,100)
        for _,record in ipairs(records) do
            for _,track in ipairs(record.Tracks or {record.Track}) do
                pcall(function() track:AdjustSpeed(speed) end)
                if fixed and animationTrackPlaying(track) then
                    local ok,length=pcall(function() return tonumber(track.Length) or 0 end)
                    length=ok and length or 0
                    if length>0 then
                        local position=math.clamp(length*percent/100,0,math.max(0,length-0.001))
                        pcall(function() track.TimePosition=position end)
                    end
                end
            end
        end
        self:refreshAnimationStatus()
    end
    function R:replayAnimation(record,fade)
        local manager=record.Manager
        if not manager or manager._Destroyed then return false end
        local position=nil
        pcall(function() position=tonumber(record.Track.TimePosition) end)
        local loop=record.Looped==true
        local opts={
            FadeTime=math.clamp(fade,0,1),Weight=1,
            Speed=math.clamp(tonumber(self.settings.animationSpeed) or 1,0.1,5),
            Looped=loop,Priority=record.Priority or self.settings.animationPriority or "Action4",Reusable=loop,
        }
        if record.LocalOnly then opts.NoReplicate=true;opts.Origin="LocalVisual" end
        retireAnimationRecord(self,record,0)
        local ok,track,companion,companions=pcall(manager.Play,manager,record.Path,opts)
        if ok and not track then
            if reclaimAnimationTracks(self,manager)>0 then ok,track,companion,companions=pcall(manager.Play,manager,record.Path,opts) end
        end
        if not ok or not track then
            self.animationPlayPath=nil
            self.animationWaitPath=record.Path
            return false
        end
        if position and position>0 then pcall(function() track.TimePosition=position end) end
        local nextRecord={Manager=manager,Track=track,Tracks=collectAnimationTracks(track,companion,companions),Path=record.Path,At=record.At,
            FadeTime=opts.FadeTime,Speed=opts.Speed,Looped=loop,Priority=opts.Priority,LocalOnly=record.LocalOnly}
        markAnimationTracks(self,nextRecord.Tracks)
        local replaced=false
        for i,value in ipairs(self.animationTracks or {}) do
            if value==record then self.animationTracks[i]=nextRecord;replaced=true;break end
        end
        if not replaced then self.animationTracks=self.animationTracks or {};self.animationTracks[#self.animationTracks+1]=nextRecord end
        return true
    end
    function R:stopAnimation(path,fade)
        local records=self.animationTracks or {}
        local keep={}
        for _,record in ipairs(records) do
            if record.Path==path then retireAnimationRecord(self,record,fade or 0.1)
            else keep[#keep+1]=record end
        end
        self.animationTracks=keep
        if #keep==0 then
            if self.settings.animationPlay then
                self.status.Animation=self.animationWaitPath and ("等待动画资源："..tostring(self.animationWaitPath)) or "等待播放"
            else
                self.status.Animation=nil
            end
        end
    end
    function R:animationReset()
        self.animationPlayPath=nil
        self.animationWaitPath=nil
        self.animationPlayRetryAt=nil
        stopAnimationRecords(self,0.05)
        if self.stopCustomAnimation then pcall(self.stopCustomAnimation,self) end
        if self.animationOwnedManager then pcall(self.animationOwnedManager.Destroy,self.animationOwnedManager);self.animationOwnedManager=nil end
        if self.settings.animationPlay or self.settings.animationPause then
            self.settings.animationPlay=false;self.settings.animationPause=false
            self.pendingControls=self.pendingControls or {};self.pendingControls.animationPlay=false;self.pendingControls.animationPause=false
        end
        self.status.Animation=nil
    end
    function R:stopAllAnimations(fade)
        self.animationPlayPath=nil
        self.animationWaitPath=nil
        self.animationPlayRetryAt=nil
        stopAnimationRecords(self,fade)
        if self.stopCustomAnimation then pcall(self.stopCustomAnimation,self) end
        if self.animationOwnedManager then pcall(self.animationOwnedManager.Destroy,self.animationOwnedManager);self.animationOwnedManager=nil end
        self.status.Animation=nil
    end

    R.customAnimPresets={"腰部 Y 轴 +90°","腰部 Y 轴 -90°"}
    local customPresetAngles={["腰部 Y 轴 +90°"]=90,["腰部 Y 轴 -90°"]=-90}
    local function customWaistAngleY(settings)
        return customPresetAngles[settings and settings.customAnimPreset] or 90
    end
    local function findCharacterJoint(character,name)
        if not character then return nil end
        local ok,value=pcall(function() return character:FindFirstChild(name,true) end)
        if not ok or not value then return nil end
        local okType,isJoint=pcall(function()
            if type(value.IsA)~="function" then return true end
            return value:IsA("Motor6D") or value:IsA("AnimationConstraint") or value:IsA("Bone")
        end)
        if okType then return isJoint and value or nil end
        return value
    end
    function R:stopCustomAnimation(keepFlags)
        self.customAnimSampleTime=nil
        self.customAnimLastAt=nil
        self.customAnimPlaying=false
        self.customAnimActive=false
        if self.customAnimConnection then
            pcall(function() self.customAnimConnection:Disconnect() end)
            self.customAnimConnection=nil
        end
        self.customAnimCharacter=nil
        self.customAnimJoints=nil
        if not keepFlags then
            if self.settings.customAnimPlay then
                self.settings.customAnimPlay=false
                self.pendingControls=self.pendingControls or {}
                self.pendingControls.customAnimPlay=false
            end
        end
        self.status.CustomAnimation=nil
    end
    function R:ensureCustomAnimation(character)
        if not character then return false end
        local moduleValue=self:module("CustomAnimation")
        if type(moduleValue)~="table" or type(moduleValue.AddModifier)~="function" then
            self.status.CustomAnimation="等待 CustomAnimation 模块"
            return false
        end
        if self.customAnimConnection and self.customAnimCharacter==character then return true end
        if self.customAnimConnection then
            pcall(function() self.customAnimConnection:Disconnect() end)
            self.customAnimConnection=nil
        end
        local joints={}
        for _,name in ipairs(R.animationCustomJoints) do
            local engineName=R.animationCustomJointNames[name] or name
            local joint=findCharacterJoint(character,engineName)
            if joint then joints[name]=joint end
        end
        self.customAnimJoints=joints
        self.customAnimCharacter=character
        local ok,connection=pcall(moduleValue.AddModifier,character,300,function(rig,pose)
            if not self.customAnimActive or type(pose)~="table" then return end
            local angleY=customWaistAngleY(self.settings)
            local joint=joints["腰部"]
            local index=joint and rig and rig.Index and rig.Index[joint]
            if not index then return end
            local base=CFrame.identity
            local okC0,c0=pcall(function() return joint.C0 end)
            if okC0 and typeof(c0)=="CFrame" and typeof(c0.Rotation)=="CFrame" then base=c0.Rotation end
            local delta=base:Inverse()*CFrame.Angles(0,math.rad(angleY),0)*base
            pose[index]=(pose[index] or CFrame.identity)*delta
        end)
        if not ok or not connection then
            self.status.CustomAnimation="自定义动画修改器创建失败："..tostring(connection)
            self.customAnimCharacter=nil;self.customAnimJoints=nil
            return false
        end
        if connection.Connected==false then
            pcall(function() connection:Disconnect() end)
            self.status.CustomAnimation="等待角色骨骼 Rig 就绪"
            self.customAnimCharacter=nil;self.customAnimJoints=nil
            return false
        end
        self.customAnimConnection=connection
        return true
    end
    function R:syncCustomAnimation(force)
        local character=self.Player and self.Player.Character
        local playing=self.settings.customAnimPlay==true
        if not playing then
            if self.customAnimConnection or self.customAnimActive then self:stopCustomAnimation(true) end
            return
        end
        if not character or not character.Parent then
            self.customAnimActive=false
            self.status.CustomAnimation="等待角色"
            return
        end
        if not self:ensureCustomAnimation(character) then self.customAnimActive=false;return end
        self.customAnimActive=true
        self.customAnimPlaying=true
        local angleY=customWaistAngleY(self.settings)
        self.status.CustomAnimation=string.format("播放自定义动画 · 腰部 Y %d°",angleY)
    end
    R:every("motion/customAnim",0.016,function()
        local ok,message=pcall(R.syncCustomAnimation,R)
        if not ok then
            pcall(R.stopCustomAnimation,R)
            R:off("customAnimPlay",message)
        end
    end,{"customAnimPlay","customAnimPreset"})
    function R:playAnimation(path,override,soft)
        path=path or self.settings.animationName
        assert(type(path)=="string" and self.animationNameSet[path],"未知动画："..tostring(path))
        local options=override or {}
        local manager=self:animationManager()
        local loop=options.loop;if loop==nil then loop=self.settings.animationLoop==true end
        local localOnly=options.localOnly;if localOnly==nil then localOnly=self.settings.animationLocalOnly==true end
        local opts={
            FadeTime=math.clamp(tonumber(options.fade or self.settings.animationFade) or 0.1,0,1),
            Weight=1,
            Speed=math.clamp(tonumber(options.speed or self.settings.animationSpeed) or 1,0.1,5),
            Looped=loop==true,
            Priority=options.priority or self.settings.animationPriority or "Action4",
            Reusable=loop==true,
        }
        if localOnly then opts.NoReplicate=true;opts.Origin="LocalVisual" end
        self:stopAnimation(path,0.05)
        reclaimAnimationTracks(self,manager)
        local ok,track,companion,companions=pcall(manager.Play,manager,path,opts)
        if ok and not track then
            if reclaimAnimationTracks(self,manager)>0 then ok,track,companion,companions=pcall(manager.Play,manager,path,opts) end
        end
        if not ok or not track then
            if soft then return nil end
            local reason=ok and "动画轨道未就绪或轨道容量已满" or tostring(track)
            error("动画播放失败："..path.."（"..reason.."）")
        end
        self.animationTracks=self.animationTracks or {}
        local record={Manager=manager,Track=track,Tracks=collectAnimationTracks(track,companion,companions),Path=path,At=os.clock(),
            FadeTime=opts.FadeTime,Speed=opts.Speed,Looped=opts.Looped,Priority=opts.Priority,LocalOnly=localOnly==true}
        markAnimationTracks(self,record.Tracks)
        table.insert(self.animationTracks,record)
        self.animationWaitPath=nil
        self.animationPlayRetryAt=nil
        self:applyAnimationState()
        return track
    end
    function R:syncAnimation()
        if self.settings.animationPlay then
            local desired=self.settings.animationName
            if self.animationPlayPath~=desired then
                stopAnimationRecords(self,0.05)
                self.animationPlayPath=desired
                self.animationPlayRetryAt=0
                self.animationWaitPath=nil
            end
            local hasTrack=false
            for _,record in ipairs(self.animationTracks or {}) do
                if record.Path==desired and not record.Retired then hasTrack=true;break end
            end
            if not hasTrack and os.clock()>=(self.animationPlayRetryAt or 0) then
                local ok,result=pcall(self.playAnimation,self,desired,nil,true)
                if not ok then error(result) end
                if result then
                    self.animationWaitPath=nil;self.animationPlayRetryAt=nil
                else
                    self.animationWaitPath=desired;self.animationPlayRetryAt=os.clock()+1
                end
            end
        elseif self.animationPlayPath~=nil then
            local previous=self.animationPlayPath
            self.animationPlayPath=nil
            self.animationWaitPath=nil
            self.animationPlayRetryAt=nil
            self:stopAnimation(previous,self:animationFadeValue())
        end
        local fade=self:animationFadeValue()
        local active=table.clone(self.animationTracks or {})
        for _,record in ipairs(active) do
            if animationTrackPlaying(record.Track) and math.abs((tonumber(record.FadeTime) or -1)-fade)>1e-6 then
                self:replayAnimation(record,fade)
            end
        end
        self:applyAnimationState()
    end
    R:every("motion/animation",0.05,function()
        local ok,message=pcall(R.syncAnimation,R)
        if not ok then
            pcall(R.stopAllAnimations,R,0.05)
            R:off("animationPlay",message)
            R:off("animationPause",message,true)
        end
    end,{"animationPlay","animationName","animationSpeed","animationFade","animationPause","fixedAnimation","animationFixedTime"})
    local function flatYaw(look)
        if not look then return nil end
        local x,z=tonumber(look.X),tonumber(look.Z)
        if not x or not z then return nil end
        local length=math.sqrt(x*x+z*z)
        if length<0.001 then return nil end
        return math.atan2(-x,-z)
    end
    local function ensureOrientationBlock(self,state)
        local character,humanoid=state.Character,state.Humanoid
        if character then
            local ok,noFacing=pcall(function() return character:GetAttribute("ClientNoFacing") end)
            if ok and noFacing~=true then
                if state.NativeNoFacing then state.ForceDirect=true end
                pcall(function() character:SetAttribute("ClientNoFacing",true) end)
            end
            local okFacing,facing=pcall(function() return character:GetAttribute("FacingPointer") end)
            if okFacing and facing==true then
                pcall(function() character:SetAttribute("FacingPointer",false) end)
            end
            local okCamera,locked=pcall(function() return character:GetAttribute("CameraLocked") end)
            if okCamera and locked==true then
                pcall(function() character:SetAttribute("CameraLocked",false) end)
            end
        end
        if humanoid and humanoid.AutoRotate~=false then
            pcall(function() humanoid.AutoRotate=false end)
        end
    end
    local function orientationTargetYaw(self,state,root)
        local baseYaw
        if self.settings.orientationMode=="自己生物(玩家/NPC)" then
            if self.orientationBaseYaw==nil then
                local yaw=flatYaw(root.CFrame and root.CFrame.LookVector)
                self.orientationBaseYaw=yaw or 0
            end
            baseYaw=self.orientationBaseYaw
        else
            local camera=self.Services and self.Services.Workspace and self.Services.Workspace.CurrentCamera
            local yaw=camera and flatYaw(camera.CFrame and camera.CFrame.LookVector)
            if not yaw then yaw=flatYaw(root.CFrame and root.CFrame.LookVector) or 0 end
            baseYaw=yaw
        end
        local angle=math.clamp(tonumber(self.settings.orientationAngle) or 0,-180,180)
        return baseYaw+math.rad(angle),angle
    end
    local function applyOrientationPose(self,state)
        local root=state.Root
        if not root or not root.Parent or root.Anchored then return nil end
        local target,angle=orientationTargetYaw(self,state,root)
        root.CFrame=CFrame.new(root.Position)*CFrame.Angles(0,target,0)
        return true,angle
    end
    local function bindOrientationRender(self,state)
        if state.RenderConnection then return end
        local signal=self.Services and self.Services.RunService and self.Services.RunService.PreRender
        if not signal then return end
        local ok,connection=pcall(function()
            return signal:Connect(function()
                if self.orientationState~=state or not self.settings.orientation then return end
                if self:blocked() then return end
                local root,humanoid=state.Root,state.Humanoid
                if not root or not root.Parent or root.Anchored then return end
                if not humanoid or (humanoid.Health and humanoid.Health<=0) or humanoid.SeatPart or humanoid.PlatformStand then return end
                pcall(ensureOrientationBlock,self,state)
                pcall(applyOrientationPose,self,state)
            end)
        end)
        if ok then state.RenderConnection=connection end
    end
    function R:stopOrientation()
        local state=self.orientationState
        if state then
            if state.RenderConnection then pcall(function() state.RenderConnection:Disconnect() end) end
            local character=state.Character
            if character then
                if state.NoFacingRelease then pcall(state.NoFacingRelease) end
                if (not state.NativeNoFacing) or state.ForceDirect then
                    local original=state.ClientNoFacingOriginal
                    pcall(function()
                        if original==nil then character:SetAttribute("ClientNoFacing",nil)
                        else character:SetAttribute("ClientNoFacing",original==true) end
                    end)
                end
            end
            local humanoid=state.Humanoid
            if humanoid then pcall(function() humanoid.AutoRotate=state.AutoRotate end) end
        end
        self.orientationState=nil;self.orientationBaseYaw=nil;self.status.Orientation=nil
        return true
    end
    function R:updateOrientation()
        local st=self.settings
        if not st.orientation then
            if self.orientationState or self.orientationBaseYaw then self:stopOrientation() end
            return
        end
        -- 旋转猛击锁定期间完全让出水平朝向（清理 NoFacing/PreRender 连接并保留开关，落地后自动恢复）
        if self.spinSlamLockState then
            if self.orientationState or self.orientationBaseYaw then self:stopOrientation() end
            return
        end
        local character,humanoid,root=self:body()
        local blocked=self:blocked()
        if not character or not humanoid or not root or blocked or (humanoid.Health and humanoid.Health<=0) or root.Anchored or humanoid.SeatPart or humanoid.PlatformStand then
            if self.orientationState or self.orientationBaseYaw then self:stopOrientation() end
            return
        end
        local state=self.orientationState
        if not state or state.Character~=character or state.Humanoid~=humanoid or state.Root~=root then
            if state then self:stopOrientation() end
            local originalNoFacing
            local okOriginal,value=pcall(function() return character:GetAttribute("ClientNoFacing") end)
            if okOriginal then originalNoFacing=value end
            state={Character=character,Humanoid=humanoid,Root=root,AutoRotate=humanoid.AutoRotate,ClientNoFacingOriginal=originalNoFacing}
            local handler
            if self.module then
                local okModule,value=pcall(self.module,self,"Character")
                if okModule then handler=value end
            end
            if type(handler)=="table" and type(handler.AcquireNoFacing)=="function" then
                local ok,release=pcall(handler.AcquireNoFacing)
                if ok and type(release)=="function" then
                    local okAttr,noFacing=pcall(function() return character:GetAttribute("ClientNoFacing") end)
                    if okAttr and noFacing==true then
                        state.NoFacingRelease=release;state.NativeNoFacing=true
                    end
                end
            end
            if not state.NativeNoFacing then
                pcall(function() character:SetAttribute("ClientNoFacing",true) end)
            end
            self.orientationState=state;self.orientationBaseYaw=nil
        end
        ensureOrientationBlock(self,state)
        bindOrientationRender(self,state)
        local ok,applied,angle=pcall(applyOrientationPose,self,state)
        if not ok then error("朝向写入失败："..tostring(applied),0) end
        if not applied then self:stopOrientation();return end
        self.status.Orientation=string.format("%s · 角度 %d°",tostring(st.orientationMode),angle)
    end
    R:every("motion/orientation",0.016,function()
        if R.settings.orientation then
            local ok,message=pcall(R.updateOrientation,R)
            if not ok then pcall(R.stopOrientation,R);R:off("orientation",message) end
        elseif R.orientationState or R.orientationBaseYaw then
            pcall(R.stopOrientation,R)
        end
    end,{"orientation","orientationMode"})
    local priorSetting=R.onSetting
    R.onSetting=function(self,name,value)
        if priorSetting then priorSetting(self,name,value) end
        if name=="animationPlay" or name=="animationName" or name=="animationFade" then
            if name=="animationName" and self.settings.animationPlay then self.animationPlayPath=nil end
            if name=="animationPlay" and not value then
                local previous=self.animationPlayPath or self.settings.animationName
                self.animationPlayPath=nil
                self.animationWaitPath=nil
                self.animationPlayRetryAt=nil
                self:stopAnimation(previous,self:animationFadeValue())
                return
            end
            self:syncAnimation()
        elseif name=="animationPause" or name=="fixedAnimation" or name=="animationFixedTime" or name=="animationSpeed" then
            self:applyAnimationState()
        elseif name=="customAnimPlay" then
            self:syncCustomAnimation(true)
        elseif name=="customAnimPreset" then
            if self.settings.customAnimPlay then self:syncCustomAnimation(true) end
        elseif name=="orientation" then
            if value then
                local ok,message=pcall(self.updateOrientation,self)
                if not ok then self:stopOrientation();error(message,0) end
            else
                self:stopOrientation()
            end
        elseif name=="orientationMode" then
            self.orientationBaseYaw=nil
            if self.settings.orientation then
                local ok,message=pcall(self.updateOrientation,self)
                if not ok then self:stopOrientation();error(message,0) end
            end
        elseif name=="wheelHeight" then
            if value then
                local ok,message=pcall(self.syncWheelHeight,self)
                if not ok then
                    self:stopWheelHeight();self.wheelHeightStatusText="开启失败，已自动关闭"
                    self:off("wheelHeight",tostring(message))
                end
            else
                self:stopWheelHeight();self.wheelHeightStatusText="未开启 · 需在载具上开启（自动识别轮子数量）"
            end
        elseif name=="waterDrive" then
            local ok,message=pcall(self.syncWaterDrive,self)
            if not ok then
                pcall(self.stopWaterDrive,self)
                self:off("waterDrive",tostring(message))
            end
        elseif name=="noFallOff" then
            local ok,message=pcall(self.syncNoFallOff,self)
            if not ok then
                pcall(self.stopNoFallOff,self)
                self.noFallOffStatusText="开启失败，已自动关闭"
                self:off("noFallOff",tostring(message))
            end
        end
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
            if typeof(key)=="EnumItem" and sendKey(key,true) then heldKey=key end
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
    function R:updateQuickSwitch()
        local groups=self.ledger.Groups.quickSwitch
        if not self.settings.quickSwitch then
            if groups then assert(self.ledger:restore("quickSwitch"),"快速切枪接口恢复失败") end
            self.status.QuickSwitch="已关闭"
            return
        end
        if groups then
            assert(self.ledger:owned("quickSwitch"),"快速切枪接口已被其他代码修改，不能重新接入")
            self.status.QuickSwitch="快速切枪：开启"
            return
        end
        local inventory=self:need("Inventory",{"GetEquippedItem","ToggleEquip"})
        local original=inventory.ToggleEquip
        self:patch("quickSwitch",inventory,"ToggleEquip",function(slot,...)
            if self.settings.quickSwitch and self.running then
                local target=type(slot)=="number" and inventory.Slots and inventory.Slots[slot]
                if type(target)=="string" and target~="" and target~=inventory.GetEquippedItem() then
                    local gunsmith=self:module("Gunsmith")
                    local isGun=true
                    if gunsmith and type(gunsmith.For)=="function" then
                        local ok,definition=pcall(gunsmith.For,self.Player,target)
                        isGun=ok and definition~=nil
                    end
                    if isGun then
                        local presentation=self:module("GunPresentation")
                        if presentation and type(presentation.Quick)=="function" then pcall(presentation.Quick,target,0.01) end
                    end
                end
            end
            return original(slot,...)
        end)
        self.status.QuickSwitch="快速切枪：开启"
    end
    R:every("automation/quickSwitch",0.1,function()
        if R.settings.quickSwitch then
            if not R.ledger.Groups.quickSwitch then
                local ok,message=pcall(R.updateQuickSwitch,R)
                if not ok then R:off("quickSwitch",message) end
            elseif not R.ledger:owned("quickSwitch") then
                R:off("quickSwitch","快速切枪接口已变化，已关闭")
            end
        elseif R.ledger.Groups.quickSwitch then
            local ok,message=pcall(R.ledger.restore,R.ledger,"quickSwitch")
            if not ok then R:off("quickSwitch",message) end
        end
    end,{"quickSwitch"})
    local priorSetting=R.onSetting
    R.onSetting=function(self,name,value)
        if priorSetting then priorSetting(self,name,value) end
        if name=="quickSwitch" then
            if value then self:updateQuickSwitch()
            elseif self.ledger.Groups.quickSwitch then assert(self.ledger:restore("quickSwitch"),"快速切枪接口恢复失败") end
        end
    end
    -- Gear protection: native insurance (auto cover/collect), home vault store/take,
    -- pre-death snapshot, own ground drop pickup and post-respawn re-equip.
    -- Uses native client/shared modules and serialized native Network:Send requests only.
    local function gpMod(self,key)
        local ok,m=pcall(self.module,self,key)
        if ok and type(m)=="table" then return m end
        return nil
    end
    local function gpAttr(obj,name)
        if obj==nil then return nil end
        local ok,v=pcall(function() return obj:GetAttribute(name) end)
        if ok then return v end
        return nil
    end
    local function gpVecXYZ(v)
        if v==nil then return nil end
        local ok,x,y,z=pcall(function() return tonumber(v.X),tonumber(v.Y),tonumber(v.Z) end)
        if ok and x and y and z then return x,y,z end
        return nil
    end
    local function gpDist(a,b)
        local ax,ay,az=gpVecXYZ(a)
        local bx,by,bz=gpVecXYZ(b)
        if not (ax and bx) then return math.huge end
        local dx,dy,dz=ax-bx,ay-by,az-bz
        return math.sqrt(dx*dx+dy*dy+dz*dz)
    end
    local function gpCopyArray(t)
        local out={}
        if type(t)=="table" then for i,v in ipairs(t) do out[i]=v end end
        return out
    end
    local function gpShallowMap(t)
        local out={}
        if type(t)=="table" then for k,v in pairs(t) do out[k]=v end end
        return out
    end

    function R:gearProtectNow()
        if type(self.gearProtectClock)=="function" then
            local ok,v=pcall(self.gearProtectClock)
            if ok and type(v)=="number" then return v end
        end
        return os.clock()
    end
    function R:gearProtectState()
        if not self.gearProtectData then
            local now=self:gearProtectNow()
            self.gearProtectData={
                active=false,liveSnap=nil,frozenDeath=nil,hadDeath=false,
                lastChar=nil,spawnAt=now,wasAlive=false,nextSnapAt=0,
                missing={},recoveredDone={},intentionalStored={},deathSnapshotCounts=nil,
                wearAttempts={},wearNextAt=0,equipAttempts=0,equipNextAt=0,
                equipUserOverride=false,lastObservedEq=nil,autoEquipping=false,localBusy={},
                netBusy=false,netToken=0,netStartAt=0,nextNetAt=0,cancelSeq=0,backoff={},
                browseShop=nil,insChainActive=false,insChainManual=false,insChainToken=0,insChainStart=0,
                vaultChainActive=false,vaultChainManual=false,vaultChainToken=0,vaultChainStart=0,
                insureCooldownUntil=0,nextInsureCheckAt=0,nextPickupAt=0,vaultNextAt=0,
                travel=nil,travelChar=nil,navNextAt=0,eventText=nil,eventUntil=0,
            }
        end
        return self.gearProtectData
    end
    function R:gearProtectNotify(text)
        text=tostring(text or "")
        if text=="" then return end
        if type(self.notify)=="function" then pcall(self.notify,self,text);return end
        if self.library and type(self.library.Notify)=="function" then pcall(self.library.Notify,self.library,text,4) end
    end
    function R:gearProtectSetStatus(text)
        self.gearProtectStatusText=tostring(text or "")
    end
    function R:gearProtectEvent(text,duration,notifyToo)
        local st=self:gearProtectState()
        st.eventText=tostring(text or "")
        st.eventUntil=self:gearProtectNow()+(duration or 12)
        self:gearProtectSetStatus(st.eventText)
        if notifyToo then self:gearProtectNotify(st.eventText) end
    end
    function R:gearProtectInstancePos(instance)
        if instance==nil then return nil end
        local okP,p=pcall(function() return instance.Position end)
        if okP and gpVecXYZ(p)~=nil then return p end
        local okM,mp=pcall(function()
            if type(instance.IsA)=="function" and instance:IsA("BasePart") then return instance.Position end
            local part=instance.PrimaryPart or instance:FindFirstChild("HumanoidRootPart") or instance:FindFirstChild("Root")
            if part and part.Position then return part.Position end
            return instance:GetPivot().Position
        end)
        if okM and gpVecXYZ(mp)~=nil then return mp end
        return nil
    end
    function R:gearProtectRootState()
        local character=self.Player and self.Player.Character
        if character==nil then return nil,nil,nil,false end
        local humanoid=nil
        local okH,h=pcall(function() return character:FindFirstChildOfClass("Humanoid") end)
        if okH then humanoid=h end
        local root=nil
        local okR,r=pcall(function() return character:FindFirstChild("HumanoidRootPart") end)
        if okR then root=r end
        local hp=humanoid and tonumber(humanoid.Health) or 0
        local alive=(humanoid~=nil and root~=nil and hp>0 and gpAttr(character,"Dead")~=true)
        if alive then
            local ds=gpMod(self,"DeathState")
            if ds and type(ds.IsAlive)=="function" then
                local okD,v=pcall(ds.IsAlive,character)
                if okD and type(v)=="boolean" then alive=alive and v end
            end
        end
        return character,humanoid,root,alive
    end
    function R:gearProtectInCombat()
        local tag=tonumber(gpAttr(self.Player,"CombatTag")) or 0
        if tag<=0 then return false end
        local serverNow=os.clock()
        local okT,t=pcall(function() return self.Services.Workspace:GetServerTimeNow() end)
        if okT and type(t)=="number" then serverNow=t end
        return serverNow<tag
    end
    function R:gearProtectAbleToCounter()
        local _,_,root,alive=self:gearProtectRootState()
        if not alive or not root then return false,"dead" end
        if self:gearProtectInCombat() then return false,"combat" end
        for _,attr in ipairs({"Cuffed","Jailed","Ragdolled","Downed"}) do
            if gpAttr(self.Player,attr)==true then return false,attr end
        end
        return true,nil
    end
    function R:gearProtectRawSlots()
        local inv=self:module("Inventory")
        local raw=(inv and type(inv.Slots)=="table") and inv.Slots or {}
        local emptyVal=nil
        local ir=gpMod(self,"InventoryRules")
        if ir and type(ir.Empty)=="string" then emptyVal=ir.Empty end
        local unique,seen,nonEmpty={},{},{}
        for _,v in ipairs(raw) do
            if type(v)=="string" and v~="" and v~=emptyVal then
                nonEmpty[#nonEmpty+1]=v
                if not seen[v] then seen[v]=true;unique[#unique+1]=v end
            end
        end
        return raw,unique,nonEmpty
    end
    function R:gearProtectEquippedId()
        local inv=self:module("Inventory")
        if inv and type(inv.GetEquippedItem)=="function" then
            local ok,id=pcall(inv.GetEquippedItem)
            if ok and type(id)=="string" and id~="" then return id end
        end
        if inv and type(inv.Equipped)=="number" and type(inv.Slots)=="table" then
            local id=inv.Slots[inv.Equipped]
            if type(id)=="string" and id~="" then return id end
        end
        return nil
    end
    function R:gearProtectCarriedIds()
        local _,unique=self:gearProtectRawSlots()
        local character=self.Player and self.Player.Character
        if character then
            for _,attr in ipairs({"Vest","Helmet","Bag"}) do
                local w=gpAttr(character,attr)
                if type(w)=="string" and w~="" and not table.find(unique,w) then unique[#unique+1]=w end
            end
        end
        return unique
    end
    function R:gearProtectCleanCover(raw,kitOverride)
        local out={Items={},Claims={},Kit={},Recovering={},Tier=1,Record=0,Vip=false,First=false,Daily=false}
        if type(raw)=="table" then
            if type(raw.Items)=="table" then for k,v in pairs(raw.Items) do if type(k)=="string" and v then out.Items[k]=true end end end
            if type(raw.Claims)=="table" then for _,v in ipairs(raw.Claims) do out.Claims[#out.Claims+1]=v end end
            if type(raw.Kit)=="table" then out.Kit=raw.Kit end
            if type(raw.Recovering)=="table" then for k,v in pairs(raw.Recovering) do if type(k)=="string" and v then out.Recovering[k]=true end end end
            out.Tier=math.clamp(math.floor(tonumber(raw.Tier) or 1),1,4)
            out.Record=tonumber(raw.Record) or 0
            out.Vip=raw.Vip==true
            out.First=raw.First==true
            out.Daily=raw.Daily==true
        end
        if type(kitOverride)=="table" then out.Kit=kitOverride end
        return out
    end
    function R:gearProtectCoverState()
        local ps=gpMod(self,"State")
        local raw=nil
        if ps and type(ps.GetPath)=="function" then
            local ok,v=pcall(ps.GetPath,self.Player,"Progression",{"Cover"})
            if ok and type(v)=="table" then raw=v end
        end
        return self:gearProtectCleanCover(raw,nil)
    end
    function R:gearProtectCashBank()
        local ps=gpMod(self,"State")
        local cash,bank=nil,nil
        if ps and type(ps.GetPath)=="function" then
            local ok1,c=pcall(ps.GetPath,self.Player,"Progression",{"Cash"})
            if ok1 and type(c)=="number" then cash=c end
            local ok2,b=pcall(ps.GetPath,self.Player,"Progression",{"Bank"})
            if ok2 and type(b)=="number" then bank=b end
        end
        return cash,bank
    end
    function R:gearProtectWeightInfo(character,nonEmpty)
        local ir=gpMod(self,"InventoryRules")
        local inv=self:module("Inventory")
        local maxLoad=nil
        if ir and type(ir.Limit)=="function" then
            local ok,v=pcall(ir.Limit,character)
            if ok and type(v)=="number" and v>0 then maxLoad=v end
            if not maxLoad then local ok2,v2=pcall(ir.Limit,nil);if ok2 and type(v2)=="number" and v2>0 then maxLoad=v2 end end
        end
        if not maxLoad and inv and type(inv.Max)=="number" and inv.Max>0 then maxLoad=inv.Max end
        if not maxLoad then maxLoad=math.huge end
        local function wOf(id)
            if ir and type(ir.Weight)=="function" then local ok,v=pcall(ir.Weight,id);if ok and type(v)=="number" then return math.max(0,v) end end
            return 0
        end
        local load=0
        if ir and type(ir.Load)=="function" then
            local ok,v=pcall(ir.Load,nonEmpty,character)
            if ok and type(v)=="number" then load=v end
        else
            for _,id in ipairs(nonEmpty) do load+=wOf(id) end
        end
        return load,maxLoad,wOf
    end
    function R:gearProtectBill(ins,list,cover)
        if type(ins.Bill)=="function" then
            local ok,bill=pcall(ins.Bill,list,{Record=cover.Record or 0,First=cover.First==true,Daily=cover.Daily==true,Vip=cover.Vip==true})
            if ok and type(bill)=="table" and type(bill.Total)=="number" then return bill end
        end
        local total=0
        for _,id in ipairs(list) do
            local p=nil
            if type(ins.Premium)=="function" then local ok,v=pcall(ins.Premium,id,cover.Record or 0,cover.Vip==true);if ok and type(v)=="number" then p=v end end
            if not p and type(ins.Value)=="function" then local ok,v=pcall(ins.Value,id);if ok and type(v)=="number" then p=math.max(20,math.ceil(v*0.2/10)*10) end end
            total+=tonumber(p) or 0
        end
        return {Total=total,Value=0,Off=0}
    end
    function R:gearProtectPlanInsure(slotsIds,cover,budget)
        local ins=gpMod(self,"InsuranceRules")
        local res={picked={},bill={Total=0,Value=0},overLimit={},overBudget={},blocked={},coveredCount=0,limit=0,straight=false,shortFunds=false,unavailable=false}
        if not ins or type(ins.Listed)~="function" or type(ins.Value)~="function" or type(ins.Refusal)~="function" then
            res.unavailable=true
            return res
        end
        local tier=cover.Tier or 1
        if type(ins.Limit)=="function" then local ok,l=pcall(ins.Limit,tier,cover.Vip==true);if ok and type(l)=="number" then res.limit=l end end
        if type(ins.Tier)=="function" then local ok,t=pcall(ins.Tier,tier);if ok and type(t)=="table" and t.Straight==true then res.straight=true end end
        local unique,seen={},{}
        for _,id in ipairs(slotsIds) do
            if type(id)=="string" and id~="" and not seen[id] then seen[id]=true;unique[#unique+1]=id end
        end
        local usedValue=0
        for _,id in ipairs(unique) do
            if cover.Items and cover.Items[id] then
                res.coveredCount+=1
                local ok,v=pcall(ins.Value,id)
                if ok and type(v)=="number" then usedValue+=math.max(0,v) end
            end
        end
        local remLimit=math.max(0,res.limit-usedValue)
        local maxClaims=20
        if type(ins.TUNING)=="table" and tonumber(ins.TUNING.MaxClaims) then maxClaims=tonumber(ins.TUNING.MaxClaims) end
        local remainingSlots=res.straight and math.huge or math.max(0,maxClaims-#(cover.Claims or {}))
        local cands={}
        for _,id in ipairs(unique) do
            if not (cover.Items and cover.Items[id]) then
                local okL,listed=pcall(ins.Listed,id)
                if not (okL and listed==true) then
                    res.blocked[#res.blocked+1]=id
                else
                    local okR,refusal=pcall(ins.Refusal,id,cover.Kit or {},res.limit)
                    if not okR or refusal~=nil then
                        res.blocked[#res.blocked+1]=id
                        res.blockReasons=res.blockReasons or {}
                        if okR and type(refusal)=="string" then res.blockReasons[id]=refusal end
                    else
                        local okV,val=pcall(ins.Value,id)
                        cands[#cands+1]={id=id,val=(okV and type(val)=="number") and math.max(0,val) or 0}
                    end
                end
            end
        end
        table.sort(cands,function(a,b) if a.val~=b.val then return a.val>b.val end return a.id<b.id end)
        local cash,bank=self:gearProtectCashBank()
        local hasFunds=(type(cash)=="number" or type(bank)=="number")
        local funds=(tonumber(cash) or 0)+(tonumber(bank) or 0)
        budget=tonumber(budget) or tonumber(self.settings.gearProtectBudget) or 20000
        local picked={}
        local totalBill={Total=0,Value=0}
        for _,c in ipairs(cands) do
            if #picked>=remainingSlots then
                res.overLimit[#res.overLimit+1]=c.id
            elseif c.val>remLimit then
                res.overLimit[#res.overLimit+1]=c.id
            else
                local tryList=gpCopyArray(picked)
                tryList[#tryList+1]=c.id
                local bill=self:gearProtectBill(ins,tryList,cover)
                if bill.Total>budget then
                    res.overBudget[#res.overBudget+1]=c.id
                elseif hasFunds and bill.Total>funds then
                    res.shortFunds=true
                else
                    picked[#picked+1]=c.id
                    remLimit-=c.val
                    totalBill=bill
                end
            end
        end
        res.picked=picked
        res.bill=totalBill
        return res
    end
    function R:gearProtectPlanCollect(cover,nonEmpty,character)
        local ir=gpMod(self,"InventoryRules")
        local inSlots={}
        for _,id in ipairs(nonEmpty) do inSlots[id]=(inSlots[id] or 0)+1 end
        local load,maxLoad,wOf=self:gearProtectWeightInfo(character,nonEmpty)
        local ready,blocked=0,0
        for _,entry in ipairs(cover.Claims or {}) do
            local id=(type(entry)=="table" and entry.Id) or (type(entry)=="string" and entry or nil)
            if type(id)=="string" and id~="" then
                local repeats=false
                if ir and type(ir.Repeats)=="function" then local ok,v=pcall(ir.Repeats,id);if ok and v==true then repeats=true end end
                local w=wOf(id)
                if (not inSlots[id] or repeats) and (maxLoad==math.huge or load+w<=maxLoad) then
                    ready+=1
                    load+=w
                    if not repeats then inSlots[id]=(inSlots[id] or 0)+1 end
                else
                    blocked+=1
                end
            end
        end
        return ready,blocked
    end
    function R:gearProtectShopRange()
        local sr=gpMod(self,"ShopsRules")
        if sr and type(sr.TUNING)=="table" and type(sr.TUNING.Range)=="number" then return sr.TUNING.Range end
        return 10
    end
    function R:gearProtectFindKeeper(rootPos)
        local models,seen={},{}
        local function add(m)
            if m and type(m)=="table" and not seen[m] then
                if gpAttr(m,"Shop")=="Insurance" and gpAttr(m,"Dead")~=true then
                    local okP,p=pcall(function() return m.Parent end)
                    if okP and p~=nil then seen[m]=true;models[#models+1]=m end
                end
            end
        end
        local col=self.Services and (self.Services.Collection or self.Services.CollectionService)
        if col and type(col.GetTagged)=="function" then
            local tag="ShopKeeper"
            local sr=gpMod(self,"ShopsRules")
            if sr and type(sr.KEEPER_TAG)=="string" then tag=sr.KEEPER_TAG end
            local ok,list=pcall(function() return col:GetTagged(tag) end)
            if ok and type(list)=="table" then for _,m in ipairs(list) do add(m) end end
        end
        if #models==0 then
            local sr=gpMod(self,"ShopsRules")
            if sr and type(sr.Keeper)=="function" then
                local ok,m=pcall(sr.Keeper,"Insurance")
                if ok then add(m) end
            end
        end
        if #models==0 then
            local okSh,sh=pcall(function() return self.Services.Workspace:FindFirstChild("Shops") end)
            if okSh and sh and type(sh.GetChildren)=="function" then
                local okC,children=pcall(function() return sh:GetChildren() end)
                if okC and type(children)=="table" then for _,m in ipairs(children) do add(m) end end
            end
        end
        local best,bestDist=nil,math.huge
        local bestPos=nil
        for _,m in ipairs(models) do
            local pos=self:gearProtectInstancePos(m)
            if pos then
                local d=gpDist(pos,rootPos)
                if d<bestDist then best,bestDist,bestPos=m,d,pos end
            end
        end
        local shopId="Insurance"
        if best then local s=gpAttr(best,"Shop");if type(s)=="string" and s~="" then shopId=s end end
        return best,(best and bestDist or math.huge),shopId,bestPos
    end
    function R:gearProtectRequest(kind,channel,payload,opts,onDone)
        if type(opts)=="function" then onDone=opts;opts=nil end
        opts=type(opts)=="table" and opts or {}
        if not self.running then return false,"not running" end
        local st=self:gearProtectState()
        if st.netBusy then return false,"busy" end
        local network=self:module("Network")
        if not network or type(network.Send)~="function" then return false,"network unavailable" end
        local now=self:gearProtectNow()
        st.netBusy=true
        st.netToken=st.netToken+1
        local myToken=st.netToken
        local mySeq=st.cancelSeq
        st.netStartAt=now
        local gap=tonumber(opts.gap) or 1.2
        st.nextNetAt=now+gap
        task.spawn(function()
            local co=coroutine.running()
            if co and self.nativeTasks then self.nativeTasks[co]=true end
            local ok,res=pcall(function() return network:Send(channel,payload,true) end)
            if co and self.nativeTasks then self.nativeTasks[co]=nil end
            local isCurrent=(st.netToken==myToken)
            if isCurrent then st.netBusy=false end
            if not isCurrent or not self.running or st.cancelSeq~=mySeq then return end
            if type(onDone)=="function" then
                local okCb,err=pcall(onDone,self,res,ok)
                if not okCb and type(self.issue)=="function" then pcall(self.issue,self,"gearProtect",tostring(err)) end
            end
        end)
        return true
    end
    function R:gearProtectCloseBrowse(shopId)
        local st=self.gearProtectData
        local sid=shopId or (st and st.browseShop)
        if st and (not shopId or st.browseShop==shopId) then st.browseShop=nil end
        if sid then
            local network=gpMod(self,"Network")
            if network and type(network.Send)=="function" then
                pcall(function() network:Send("Shops",{Action="Browse",Open=false,Shop=sid}) end)
            end
        end
    end
    function R:gearProtectReasonText(reason)
        local map={
            ["Fighting"]="战斗中冷却",["Over your limit"]="超过保额上限",
            ["Kit items can't be covered"]="套装物品不能投保",["Mythic gear can't be covered"]="Mythic 神话装备不能投保",
        }
        if map[reason] then return map[reason] end
        return tostring(reason or "请求未通过")
    end
    function R:gearProtectRunInsurance(manual)
        local st=self:gearProtectState()
        local now=self:gearProtectNow()
        if st.insChainActive then return false,"chain active" end
        if not manual and now<(st.backoff.insure or 0) then return false,"backoff" end
        local character,_,root,alive=self:gearProtectRootState()
        if not alive or not root then
            self:gearProtectEvent("角色死亡中：保留死亡前快照，复活后自动领理赔/捡掉落/重穿",4,manual==true)
            return false,"dead"
        end
        local able,why=self:gearProtectAbleToCounter()
        if not able then
            local msg=(why=="combat" and "战斗中冷却：脱离战斗后自动投保/领理赔" or "当前状态受限（被铐/倒地/入狱）：恢复后自动处理")
            self:gearProtectEvent(msg,5,manual==true)
            return false,"not able"
        end
        local keeper,keeperDist,shopId=self:gearProtectFindKeeper(root.Position)
        local allowRemote=self.settings.gearProtectRangeMode=="尝试远程请求"
        local rangeLimit=math.max(4,self:gearProtectShopRange()-1)
        if not keeper then
            self:gearProtectEvent("未找到保险商人（Insurance Guy）· 快照与死亡掉落找回仍运行",6,manual==true)
            return false,"no keeper"
        end
        if not allowRemote and keeperDist>rangeLimit then
            self:gearProtectEvent("靠近保险商人后自动投保/领理赔（当前距离 "..math.floor(keeperDist).." 格）",3,false)
            if manual then self:gearProtectNotify("未投保：需站在保险商人旁（9 格内）或将范围改为「尝试远程请求」") end
            return false,"range"
        end
        local _,uniqueIds,nonEmpty=self:gearProtectRawSlots()
        if not manual then
            if now<(st.insureCooldownUntil or 0) then return false,"cooldown" end
            local cover=self:gearProtectCoverState()
            local insPlan=self.settings.gearProtectInsure and self:gearProtectPlanInsure(uniqueIds,cover,self.settings.gearProtectBudget) or nil
            local collectReady=0
            if self.settings.gearProtectCollect then collectReady=self:gearProtectPlanCollect(cover,nonEmpty,character) end
            if (not insPlan or #insPlan.picked==0) and collectReady<=0 then
                st.insureCooldownUntil=now+6
                return false,"nothing"
            end
        end
        st.insChainActive=true
        st.insChainManual=manual==true
        st.insChainStart=now
        st.insChainToken=(st.insChainToken or 0)+1
        local chainToken=st.insChainToken
        local budget=self.settings.gearProtectBudget
        local collectPrefix=""
        local function validChain()
            if not self.running or st.insChainToken~=chainToken then return false end
            if not manual and not self.settings.gearProtect then return false end
            return true
        end
        local function finishChain(text,delay,notifyUser)
            if st.insChainToken==chainToken then st.insChainActive=false end
            if delay then st.insureCooldownUntil=self:gearProtectNow()+delay end
            self:gearProtectCloseBrowse(shopId)
            self:gearProtectEvent(text,delay and math.min(20,math.max(8,delay)) or 12,notifyUser==true)
        end
        local doCoverStep,doCollectStep
        doCoverStep=function(freshCover)
            if not validChain() then self:gearProtectCloseBrowse(shopId);return end
            if not manual and not self.settings.gearProtectInsure then
                finishChain(collectPrefix~="" and collectPrefix or "已领取理赔（自动投保开关未开启）",10,false)
                return
            end
            local allIds=self:gearProtectCarriedIds()
            local plan=self:gearProtectPlanInsure(allIds,freshCover,budget)
            local note=collectPrefix
            collectPrefix=""
            if plan.unavailable then
                finishChain("保险规则模块尚未加载，稍后重试",8,manual)
                return
            end
            if #plan.picked==0 then
                local msg
                if #plan.overBudget>0 then
                    msg=note.."部分未保：保费超单次预算上限（可调高预算滑块）；已保 "..plan.coveredCount.." 件"
                elseif plan.shortFunds then
                    msg=note.."现金/银行余额不足以支付保费；已保 "..plan.coveredCount.." 件"
                elseif #plan.overLimit>0 then
                    msg=note.."部分装备超档位保额上限（Tier "..tostring(freshCover.Tier).." 上限 $"..tostring(math.floor(plan.limit)).."）；已保 "..plan.coveredCount.." 件"
                elseif #plan.blocked>0 then
                    msg=note.."可保装备已投保（已保 "..plan.coveredCount.." 件）；Mythic/Session/套装等游戏禁止投保"
                else
                    msg=note.."装备均已受保险覆盖（已保 "..plan.coveredCount.." 件）"
                end
                finishChain(msg,12,manual)
                return
            end
            local started=self:gearProtectRequest("insureCover","Shops",{Do="Cover",Action="Insurance",Shop=shopId,Items=plan.picked},{gap=1.5},function(r,res,ok)
                if not validChain() then self:gearProtectCloseBrowse(shopId);return end
                if ok and type(res)=="table" and res.Ok==true then
                    local paid=tonumber(res.Paid) or plan.bill.Total or 0
                    local coveredCount=plan.coveredCount+#plan.picked
                    if type(res.View)=="table" then
                        local vc=self:gearProtectCleanCover(res.View,res.Kit)
                        coveredCount=0
                        for _,id in ipairs(self:gearProtectCarriedIds()) do if vc.Items[id] then coveredCount+=1 end end
                    end
                    finishChain(note.."已投保 "..tostring(#plan.picked).." 件（保费 $"..math.floor(paid+0.5).."），身上已保 "..coveredCount.." 件",10,true)
                else
                    local reason=(type(res)=="table" and type(res.Reason)=="string") and res.Reason or "请求未通过"
                    st.backoff.insure=self:gearProtectNow()+25
                    finishChain(note.."投保被服务器拒绝（"..self:gearProtectReasonText(reason).."），25 秒后重试",25,manual)
                end
            end)
            if not started then finishChain("保险网络通道暂忙，稍后自动重试",8,manual) end
        end
        doCollectStep=function(freshCover)
            if not validChain() then self:gearProtectCloseBrowse(shopId);return end
            local ready=0
            if manual or self.settings.gearProtectCollect then
                local _,_,nonEmptyNow=self:gearProtectRawSlots()
                ready=self:gearProtectPlanCollect(freshCover,nonEmptyNow,character)
            end
            if ready<=0 then doCoverStep(freshCover);return end
            local started=self:gearProtectRequest("insureCollect","Shops",{Do="Collect",Action="Insurance",Shop=shopId},{gap=1.5},function(r,res,ok)
                if not validChain() then self:gearProtectCloseBrowse(shopId);return end
                if ok and type(res)=="table" and res.Ok==true then
                    local got=type(res.Collected)=="table" and #res.Collected or ready
                    collectPrefix="已领回理赔 "..tostring(got).." 件；"
                    local nextCover=type(res.View)=="table" and self:gearProtectCleanCover(res.View,res.Kit) or freshCover
                    doCoverStep(nextCover)
                else
                    local reason=(type(res)=="table" and type(res.Reason)=="string") and res.Reason or "领取未通过"
                    st.backoff.collect=self:gearProtectNow()+20
                    collectPrefix="领理赔未成功（"..self:gearProtectReasonText(reason).."）；"
                    doCoverStep(freshCover)
                end
            end)
            if not started then finishChain("保险领取请求暂忙，稍后重试",10,manual) end
        end
        local function sendOpenStep()
            if not validChain() then self:gearProtectCloseBrowse(shopId);return end
            local started=self:gearProtectRequest("insureOpen","Shops",{Do="Open",Action="Insurance",Shop=shopId},{gap=1.0},function(r,res,ok)
                if not validChain() then self:gearProtectCloseBrowse(shopId);return end
                if ok and type(res)=="table" and res.Ok==true and type(res.View)=="table" then
                    doCollectStep(self:gearProtectCleanCover(res.View,res.Kit))
                else
                    local reason=(type(res)=="table" and type(res.Reason)=="string") and res.Reason or "查询失败"
                    st.backoff.insure=self:gearProtectNow()+20
                    finishChain("保险状态查询被拒绝（"..self:gearProtectReasonText(reason).."）",20,manual)
                end
            end)
            if not started then finishChain("保险查询通道暂忙，稍后重试",10,manual) end
        end
        if st.browseShop~=shopId then
            st.browseShop=shopId
            local started=self:gearProtectRequest("browseOpen","Shops",{Action="Browse",Open=true,Shop=shopId},{gap=0.8},function(r,res,ok)
                if not validChain() then self:gearProtectCloseBrowse(shopId);return end
                if ok then sendOpenStep()
                else
                    st.backoff.insure=self:gearProtectNow()+20
                    finishChain("打开保险柜台会话失败，20 秒后重试",20,manual)
                end
            end)
            if not started then finishChain("网络通道暂忙，稍后重试",10,manual) end
        else
            sendOpenStep()
        end
        return true
    end
    function R:gearProtectFindVault(rootPos,perm)
        local pc=gpMod(self,"PropertiesClient")
        if not pc then return nil,false end
        local function okCall(fn,...)
            if type(fn)~="function" then return nil end
            local ok,v=pcall(fn,...)
            if ok then return v end
            return nil
        end
        local candidates={}
        local function push(v) if type(v)=="string" and v~="" and not table.find(candidates,v) then candidates[#candidates+1]=v end end
        push(okCall(pc.At))
        push(okCall(pc.Home))
        push(okCall(pc.Warehouse))
        local propsR=gpMod(self,"Properties")
        if propsR and type(propsR.Sites)=="function" then
            local sites=okCall(propsR.Sites)
            if type(sites)=="table" then for _,s in ipairs(sites) do push(s) end end
        end
        local ownedFallback=nil
        for _,site in ipairs(candidates) do
            local allowed=false
            if type(pc.Can)=="function" then allowed=(okCall(pc.Can,site,perm)==true)
            elseif type(pc.Mine)=="function" then allowed=(okCall(pc.Mine,site)==true) end
            if allowed then
                if not ownedFallback then ownedFallback=site end
                local inReach=false
                if type(pc.VaultReach)=="function" then
                    local reach=okCall(pc.VaultReach,site)
                    if type(reach)=="function" then inReach=(okCall(reach,rootPos,0)==true)
                    else inReach=(okCall(pc.At)==site) end
                else
                    inReach=(okCall(pc.At)==site)
                end
                if inReach then return site,true end
            end
        end
        return ownedFallback,false
    end
    function R:gearProtectCopyBoxes(rawBoxes)
        local out={}
        if type(rawBoxes)~="table" then return out end
        for _,b in ipairs(rawBoxes) do
            if type(b)=="table" and type(b.Box)=="string" then
                local slots={}
                local rawSlots=type(b.Slots)=="table" and b.Slots or {}
                local size=math.max(tonumber(b.Size) or 0,#rawSlots)
                for i=1,size do slots[i]=rawSlots[i] end
                out[b.Box]={Box=b.Box,Size=size,Slots=slots,Revision=tonumber(b.Revision) or 0}
            end
        end
        return out
    end
    function R:gearProtectPlanStoreOps(rawSlots,boxes,character)
        local sr=gpMod(self,"StorageRules")
        local ops={}
        if not sr or type(sr.BoxFor)~="function" or type(sr.Lock)~="function" then return ops end
        local freeCount={}
        for name,box in pairs(boxes) do
            local free=0
            for i=1,(box.Size or #box.Slots) do
                local v=box.Slots[i]
                if type(v)~="string" or v=="" then free+=1 end
            end
            freeCount[name]=free
        end
        local wornMap={}
        if character then
            for _,attr in ipairs({"Vest","Helmet","Bag"}) do
                local w=gpAttr(character,attr)
                if type(w)=="string" and w~="" then wornMap[w]=true end
            end
        end
        local equippedId=self:gearProtectEquippedId()
        local kit=(self:gearProtectCoverState().Kit) or {}
        for slotIdx,id in ipairs(rawSlots) do
            if type(id)=="string" and id~="" then
                local inHand=(id==equippedId)
                local worn=(wornMap[id]==true)
                local okB,boxName=pcall(sr.BoxFor,id)
                if okB and type(boxName)=="string" and boxName~="" and boxes[boxName] and (freeCount[boxName] or 0)>0 then
                    local okL,reason=pcall(sr.Lock,id,inHand,worn,kit[id]==true,boxName)
                    if okL and (reason==nil or reason==false) then
                        ops[#ops+1]={id=id,from=slotIdx,box=boxName}
                        freeCount[boxName]=freeCount[boxName]-1
                    end
                end
            end
        end
        return ops
    end
    function R:gearProtectPlanTakeOps(boxes,rawSlots,character,maxCount)
        local ir=gpMod(self,"InventoryRules")
        local haveCounts={}
        for _,id in ipairs(rawSlots) do if type(id)=="string" and id~="" then haveCounts[id]=(haveCounts[id] or 0)+1 end end
        local load,maxLoad,wOf=self:gearProtectWeightInfo(character,rawSlots)
        local missing=self:gearProtectState().missing or {}
        local order={GunRack=1,VestRack=2,Vault=3,Serums=4}
        local boxList={}
        for name in pairs(boxes) do boxList[#boxList+1]=name end
        table.sort(boxList,function(a,b) return (order[a] or 9)<(order[b] or 9) end)
        local cands={}
        for _,boxName in ipairs(boxList) do
            local box=boxes[boxName]
            for i=1,(box.Size or #box.Slots) do
                local id=box.Slots[i]
                if type(id)=="string" and id~="" then
                    local repeats=false
                    if ir and type(ir.Repeats)=="function" then local ok,v=pcall(ir.Repeats,id);if ok and v==true then repeats=true end end
                    cands[#cands+1]={box=boxName,slot=i,id=id,repeats=repeats,priority=(missing[id] and missing[id]>0) and 0 or 1}
                end
            end
        end
        table.sort(cands,function(a,b) if a.priority~=b.priority then return a.priority<b.priority end return a.slot<b.slot end)
        local ops={}
        for _,c in ipairs(cands) do
            if #ops>=(maxCount or 20) then break end
            local duplicate=(haveCounts[c.id] or 0)>0 and not c.repeats
            local w=wOf(c.id)
            if not duplicate and (maxLoad==math.huge or load+w<=maxLoad) then
                ops[#ops+1]={box=c.box,slot=c.slot,id=c.id}
                haveCounts[c.id]=(haveCounts[c.id] or 0)+1
                load+=w
            end
        end
        return ops
    end
    function R:gearProtectRunVault(action,manual)
        local st=self:gearProtectState()
        local now=self:gearProtectNow()
        if st.vaultChainActive or st.netBusy then return false,"busy" end
        if not manual and now<(st.vaultNextAt or 0) then return false,"cooldown" end
        local _,_,root,alive=self:gearProtectRootState()
        if not alive or not root then return false,"dead" end
        if not self:gearProtectAbleToCounter() then
            if manual then self:gearProtectEvent("战斗中或状态受限，无法操作自家仓库",5,true) end
            return false,"combat"
        end
        local perm=(action=="store") and "Store" or "Take"
        local site,inReach=self:gearProtectFindVault(root.Position,perm)
        if not site then
            if manual then self:gearProtectEvent("未找到你有权限的自家房产仓库 / 小队仓库",6,true) else st.vaultNextAt=now+12;self:gearProtectEvent("仓库保护待命：未找到有存取权限的自家房产仓库",5,false) end
            return false,"no site"
        end
        if not inReach then
            local msg="需站在自家房产仓库（金库 / 枪架）旁再"..(action=="store" and "存入" or "取回")
            if manual then self:gearProtectEvent(msg,8,true) else st.vaultNextAt=now+8;self:gearProtectEvent("仓库保护待命：靠近自家仓库（8 格内）自动存非手持装备",5,false) end
            return false,"vault range"
        end
        st.vaultChainActive=true
        st.vaultChainManual=manual==true
        st.vaultChainStart=now
        st.vaultChainToken=(st.vaultChainToken or 0)+1
        local token=st.vaultChainToken
        local boxes={}
        local completed=0
        local function validChain()
            if not self.running or st.vaultChainToken~=token then return false end
            if not manual and not self.settings.gearProtect then return false end
            return true
        end
        local function finishVault(text,delay,notifyUser)
            if st.vaultChainToken==token then st.vaultChainActive=false end
            st.vaultNextAt=self:gearProtectNow()+(delay or 6)
            self:gearProtectEvent(text,(delay and math.min(18,math.max(6,delay))) or 10,notifyUser==true)
        end
        local stepNext
        stepNext=function()
            if not validChain() then st.vaultChainActive=false;return end
            local rawSlots=self:gearProtectRawSlots()
            local ops={}
            if action=="store" then
                ops=self:gearProtectPlanStoreOps(rawSlots,boxes,self.Player and self.Player.Character)
            else
                ops=self:gearProtectPlanTakeOps(boxes,rawSlots,self.Player and self.Player.Character,2)
            end
            local op=ops[1]
            if not op or completed>=(manual and 20 or 6) then
                if action=="store" then st.vaultNextAt=self:gearProtectNow()+(manual and 2 or 15) end
                local doneText
                if completed>0 then doneText=(action=="store" and "已存入自家仓库 "..completed.." 件装备（绝不掉落）" or "已从自家仓库取回 "..completed.." 件装备")
                else doneText=(action=="store" and "仓库旁检查完成：没有可继续存入的非手持装备（手中/穿戴/Mythic 除外）" or "仓库中暂时没有适合取回的空余装备（或背包已满/已有同款）") end
                finishVault(doneText,action=="store" and (manual and 4 or 10) or 4,manual or completed>0)
                return
            end
            local payload,kind
            local box=boxes[op.box]
            if action=="store" then
                payload={Action="Store",Site=site,Box=op.box,Item=op.id,From=op.from,Revision=box.Revision}
                kind="vaultStore"
            else
                if box.Slots[op.slot]~=op.id then
                    local found=nil
                    for i=1,(box.Size or #box.Slots) do if box.Slots[i]==op.id then found=i;break end end
                    if not found then finishVault("仓库物品列表已变化，重新查询后重试",5,manual);return end
                    op.slot=found
                end
                payload={Action="Take",Site=site,Box=op.box,Slot=op.slot,Revision=box.Revision}
                kind="vaultTake"
            end
            local started=self:gearProtectRequest(kind,"Storage",payload,{gap=1.0},function(r,res,ok)
                if not validChain() then st.vaultChainActive=false;return end
                if ok and type(res)=="table" and res.Ok==true then
                    local updated=false
                    if type(res.Box)=="table" and type(res.Box.Box)=="string" then
                        local c=self:gearProtectCopyBoxes({res.Box})
                        for k,v in pairs(c) do boxes[k]=v end
                        updated=true
                    elseif type(res.Boxes)=="table" then
                        boxes=self:gearProtectCopyBoxes(res.Boxes)
                        updated=true
                    end
                    completed+=1
                    if action=="store" then st.intentionalStored[op.id]=(st.intentionalStored[op.id] or 0)+1
                    else
                        st.intentionalStored[op.id]=math.max(0,(st.intentionalStored[op.id] or 0)-1)
                        st.lastTakenAt=self:gearProtectNow()
                    end
                    if not updated then
                        finishVault((action=="store" and "已存入 " or "已取回 ")..completed.." 件（仓库状态将在下次同步后继续）",4,manual)
                        return
                    end
                    stepNext()
                else
                    local reason=(type(res)=="table" and type(res.Reason)=="string") and res.Reason or "服务器未接受"
                    st.backoff.vault=self:gearProtectNow()+12
                    finishVault((completed>0 and ("已处理 "..completed.." 件后") or "").."仓库操作停止（"..reason.."）",10,manual or true)
                end
            end)
            if not started then finishVault("仓库请求通道忙，稍后重试",6,manual) end
        end
        local started=self:gearProtectRequest("vaultAll","Storage",{Action="All",Site=site},{gap=1.0},function(r,res,ok)
            if not validChain() then st.vaultChainActive=false;return end
            if ok and type(res)=="table" and res.Ok==true and type(res.Boxes)=="table" then
                boxes=self:gearProtectCopyBoxes(res.Boxes)
                stepNext()
            else
                local reason=(type(res)=="table" and type(res.Reason)=="string") and res.Reason or "查询仓库失败"
                finishVault("查询仓库被拒绝（"..reason.."）",10,manual)
            end
        end)
        if not started then finishVault("仓库网络通道暂忙",5,manual) end
        return started
    end
    function R:gearProtectManualInsure()
        return self:gearProtectRunInsurance(true)
    end
    function R:gearProtectManualVault(action)
        if action~="store" and action~="take" then return false end
        return self:gearProtectRunVault(action,true)
    end
    function R:gearProtectToggleTravel(kind)
        local st=self:gearProtectState()
        if st.travel==kind then
            st.travel=nil
            if type(self.stopNavigation)=="function" then pcall(self.stopNavigation,self) end
            self:gearProtectEvent("已停止自动前往目标",5,false)
            return false
        end
        if kind~="insurance" and kind~="drop" then return false end
        st.travel=kind
        st.travelChar=self.Player and self.Player.Character
        st.navNextAt=0
        self:gearProtectEvent(kind=="insurance" and "开始自动前往最近的保险商人（按 WASD 可取消）" or "开始自动前往掉落装备 / 死亡地点（按 WASD 可取消）",6,true)
        return true
    end
    function R:gearProtectGroundMissingInfo(rootPos,scanRange)
        local okMisc,misc=pcall(function() return self.Services.Workspace:FindFirstChild("Misc") end)
        if not okMisc or not misc then return nil,math.huge end
        local okW,weapons=pcall(function() return misc:FindFirstChild("Weapons") end)
        if not okW or not weapons or type(weapons.GetChildren)~="function" then return nil,math.huge end
        local okC,children=pcall(function() return weapons:GetChildren() end)
        if not okC or type(children)~="table" then return nil,math.huge end
        local st=self:gearProtectState()
        local missing=st.missing or {}
        local nearestPos,nearestDist=nil,math.huge
        local bestPickup,bestPickupDist,bestId=nil,math.huge,nil
        local count=0
        for _,m in ipairs(children) do
            count+=1
            if count>120 then break end
            local okN,name=pcall(function() return m.Name end)
            if okN and type(name)=="string" and (missing[name] or 0)>0 then
                local pos=self:gearProtectInstancePos(m)
                if pos then
                    local d=gpDist(pos,rootPos)
                    if d<nearestDist then nearestDist=d;nearestPos=pos end
                    local prompt=nil
                    local okPr,p=pcall(function() return m:FindFirstChild("Pickup",true) end)
                    if okPr and p then prompt=p end
                    local promptEnabled=true
                    local maxAct=8
                    if prompt then
                        local okE,enabled=pcall(function() return prompt.Enabled end)
                        if okE and enabled==false then promptEnabled=false end
                        local okM,ma=pcall(function() return prompt.MaxActivationDistance end)
                        if okM and type(ma)=="number" and ma>0 then maxAct=math.min(10,ma) else maxAct=8 end
                        local okT,ptext=pcall(function() return prompt.ActionText end)
                        if okT and type(ptext)=="string" and string.find(ptext,"Swap",1,true) then
                            local eqHeld=self:gearProtectEquippedId()
                            if eqHeld and eqHeld~="" and eqHeld~=name then promptEnabled=false end
                        end
                    end
                    if d<=maxAct and d<=scanRange then
                        local ir=gpMod(self,"InventoryRules")
                        local repeats=false
                        if ir and type(ir.Repeats)=="function" then local ok,v=pcall(ir.Repeats,name);if ok and v==true then repeats=true end end
                        local _,_,nonEmpty=self:gearProtectRawSlots()
                        local already=table.find(nonEmpty,name)~=nil
                        if repeats or not already then
                            local character=self.Player and self.Player.Character
                            local load,maxLoad,wOf=self:gearProtectWeightInfo(character,nonEmpty)
                            if (maxLoad==math.huge or load+wOf(name)<=maxLoad) and promptEnabled and d<bestPickupDist then
                                bestPickup,bestPickupDist,bestId=m,d,name
                            end
                        end
                    end
                end
            end
        end
        return {pickup=bestPickup,pickupDist=bestPickupDist,pickupId=bestId,nearestPos=nearestPos,nearestDist=nearestDist,scanned=count},nearestDist
    end
    function R:gearProtectTick()
        local st=self:gearProtectState()
        local now=self:gearProtectNow()
        if st.netBusy and now-(st.netStartAt or 0)>25 then
            st.netToken=st.netToken+1
            st.netBusy=false
        end
        if st.insChainActive and now-(st.insChainStart or 0)>30 then
            st.insChainToken=st.insChainToken+1
            st.insChainActive=false
            self:gearProtectCloseBrowse()
        end
        if st.vaultChainActive and now-(st.vaultChainStart or 0)>30 then
            st.vaultChainToken=st.vaultChainToken+1
            st.vaultChainActive=false
        end

        -- Manual travel works independently of the master switch until stopped, death or manual WASD.
        if st.travel then
            local character,_,root,alive=self:gearProtectRootState()
            if not alive or not root or character~=st.travelChar then
                st.travel=nil
                if type(self.stopNavigation)=="function" then pcall(self.stopNavigation,self) end
            else
                local manualMove=false
                local inputObj=self.Services and self.Services.Input
                if inputObj and type(inputObj.IsKeyDown)=="function" then
                    for _,code in ipairs({"W","A","S","D"}) do
                        local key=Enum.KeyCode[code]
                        local okK,down=pcall(function() return inputObj:IsKeyDown(key) end)
                        if okK and down==true then manualMove=true;break end
                    end
                end
                if manualMove then
                    st.travel=nil
                    if type(self.stopNavigation)=="function" then pcall(self.stopNavigation,self) end
                    self:gearProtectEvent("检测到手动 WASD 输入，已停止装备导航",6,false)
                else
                    local targetPos,arriveRange,label=nil,7,""
                    if st.travel=="insurance" then
                        local _,_,_,kp=self:gearProtectFindKeeper(root.Position)
                        targetPos=kp
                        arriveRange=math.max(4,math.min(7,self:gearProtectShopRange()-3))
                        label="保险商人"
                    else
                        local info=self:gearProtectGroundMissingInfo(root.Position,10)
                        if info and info.nearestPos and next(st.missing)~=nil then
                            targetPos=info.nearestPos;label="掉落装备"
                        elseif st.deathPos and type(st.deathPos)=="table" then
                            targetPos=st.deathPos;label="死亡地点"
                        end
                    end
                    if not targetPos then
                        st.travel=nil
                        if type(self.stopNavigation)=="function" then pcall(self.stopNavigation,self) end
                        self:gearProtectEvent("未找到对应目标位置，无法自动导航",6,true)
                    else
                        local d=gpDist(targetPos,root.Position)
                        if d<=arriveRange then
                            st.travel=nil
                            if type(self.stopNavigation)=="function" then pcall(self.stopNavigation,self) end
                            self:gearProtectEvent("已到达"..label.."旁"..(self.settings.gearProtect and "，继续执行装备保护" or "（装备保护总开关未开，可点立即投保）"),8,true)
                        else
                            self:gearProtectSetStatus("导航中：前往"..label.."（剩余 "..math.floor(d).." 格，按 WASD 停止）")
                            if now>=(st.navNextAt or 0) then
                                st.navNextAt=now+0.75
                                if type(self.navigate)=="function" then pcall(self.navigate,self,targetPos,math.max(3,arriveRange-1),true) end
                            end
                        end
                    end
                end
            end
        end

        if not self.settings.gearProtect then
            self:stopGearProtection(true)
            if not st.travel and not st.insChainActive and not st.vaultChainActive and not st.netBusy then
                if st.eventText and now<st.eventUntil then
                    self:gearProtectSetStatus(st.eventText)
                else
                    self:gearProtectSetStatus("未开启（可用下方手动按钮投保/领理赔/存取仓库/自动导航）")
                end
            end
            return
        end
        st.active=true
        local character,humanoid,root,alive=self:gearProtectRootState()
        if character~=st.lastChar then
            st.lastChar=character
            st.spawnAt=now
            st.wasAlive=false
            st.equipAttempts=0
            st.wearAttempts={}
            st.equipNextAt=0
            st.wearNextAt=0
            st.equipUserOverride=false
            st.lastObservedEq=nil
            st.cancelSeq=st.cancelSeq+1
        end

        local inv=self:module("Inventory")
        local rawSlots,_,nonEmpty=self:gearProtectRawSlots()
        local eqNow=self:gearProtectEquippedId()

        if alive then
            if st.wasAlive==false then
                st.spawnAt=now
                if st.frozenDeath and type(st.frozenDeath.counts)=="table" and st.liveEverSnapped then
                    local curCounts={}
                    for _,id in ipairs(nonEmpty) do curCounts[id]=(curCounts[id] or 0)+1 end
                    local missing={}
                    local ir=gpMod(self,"InventoryRules")
                    local deathCounts=gpShallowMap(st.frozenDeath.counts)
                    for id,want in pairs(deathCounts) do
                        local have=curCounts[id] or 0
                        local ignore=math.min(have,tonumber(st.intentionalStored[id]) or 0)
                        local lack=math.max(0,want-have-ignore)
                        if lack>0 then
                            local skipMissing=false
                            if ir and type(ir.GetItem)=="function" then
                                local ok,item=pcall(ir.GetItem,id)
                                if ok and type(item)=="table" and (item.Kept==true or item.Starter==true or item.Role==true or item.Session==true) then skipMissing=true end
                            end
                            if not skipMissing then missing[id]=lack end
                        end
                    end
                    st.missing=missing
                    st.recoveredDone={}
                    st.deathSnapshotCounts=deathCounts
                    st.deathPos=st.frozenDeath.pos
                    st.hadDeath=true
                    st.recoverWorn=gpShallowMap(st.frozenDeath.worn)
                    st.recoverEquipped=st.frozenDeath.equipped
                end
                st.equipUserOverride=false
                st.equipAttempts=0
                st.wearAttempts={}
                st.wasAlive=true
            end
            if eqNow~=st.lastObservedEq then
                if st.lastObservedEq~=nil and not st.autoEquipping and (now-st.spawnAt)>3 and eqNow~=st.recoverEquipped then
                    st.equipUserOverride=true
                end
                st.lastObservedEq=eqNow
            end
            if now>=(st.nextSnapAt or 0) then
                st.nextSnapAt=now+0.5
                if type(rawSlots)=="table" then
                    local worn={}
                    for _,attr in ipairs({"Vest","Helmet","Bag"}) do worn[attr]=gpAttr(character,attr) end
                    local counts={}
                    for _,id in ipairs(nonEmpty) do counts[id]=(counts[id] or 0)+1 end
                    st.liveSnap={counts=counts,worn=worn,equipped=eqNow,pos=root.Position,at=now}
                    st.frozenDeath=st.liveSnap
                    st.liveEverSnapped=true
                    if next(st.missing)~=nil and type(st.deathSnapshotCounts)=="table" then
                        local curCounts={}
                        for _,id in ipairs(nonEmpty) do curCounts[id]=(curCounts[id] or 0)+1 end
                        for id in pairs(st.missing) do
                            if st.recoveredDone[id] then
                                st.missing[id]=nil
                            else
                                local want=tonumber(st.deathSnapshotCounts[id]) or 0
                                local remain=math.max(0,want-(curCounts[id] or 0))
                                if remain<=0 then st.missing[id]=nil;st.recoveredDone[id]=true else st.missing[id]=remain end
                            end
                        end
                    end
                end
            end

            if (self.settings.gearProtectInsure or self.settings.gearProtectCollect) and now>=(st.nextInsureCheckAt or 0) and not st.insChainActive and not st.netBusy then
                st.nextInsureCheckAt=now+2.0
                self:gearProtectRunInsurance(false)
            end

            if self.settings.gearProtectPickup and next(st.missing)~=nil then
                if not st.netBusy and now>=(st.nextPickupAt or 0) then
                    local info=self:gearProtectGroundMissingInfo(root.Position,10)
                    st.groundInfo=info
                    if info and info.pickup and info.pickupId then
                        local targetModel=info.pickup
                        st.nextPickupAt=now+0.9
                        self:gearProtectRequest("pickup","Inventory",{Action="PickUp",Gun=targetModel},{gap=0.8},function(r,res,ok)
                            local s2=r:gearProtectState()
                            s2.nextPickupAt=r:gearProtectNow()+(ok and 0.4 or 3)
                        end)
                    end
                elseif now-(st.nextPickupScanAt or 0)>1.5 then
                    st.nextPickupScanAt=now
                    st.groundInfo=self:gearProtectGroundMissingInfo(root.Position,10)
                end
            end

            if self.settings.gearProtectReequip and st.hadDeath and st.recoverWorn and inv and inv.Wear and type(inv.Wear.Fire)=="function" and (now-st.spawnAt)>=2.0 and now>=(st.wearNextAt or 0) and not st.localBusy.wear then
                for _,kind in ipairs({"Vest","Helmet","Bag"}) do
                    local targetId=st.recoverWorn[kind]
                    if type(targetId)=="string" and targetId~="" and gpAttr(character,kind)~=targetId and table.find(nonEmpty,targetId) and (st.wearAttempts[kind] or 0)<4 then
                        st.wearAttempts[kind]=(st.wearAttempts[kind] or 0)+1
                        st.wearNextAt=now+2.2
                        st.localBusy.wear=true
                        task.spawn(function()
                            local co=coroutine.running()
                            if co and self.nativeTasks then self.nativeTasks[co]=true end
                            pcall(function() inv.Wear:Fire(targetId) end)
                            if co and self.nativeTasks then self.nativeTasks[co]=nil end
                            st.localBusy.wear=false
                        end)
                        break
                    end
                end
            end
            if self.settings.gearProtectReequip and st.hadDeath and type(st.recoverEquipped)=="string" and st.recoverEquipped~="" and not st.equipUserOverride and (now-st.spawnAt)>=2.5 and st.equipAttempts<4 and now>=(st.equipNextAt or 0) and inv and type(inv.ToggleEquip)=="function" and not st.localBusy.equip then
                if eqNow~=st.recoverEquipped then
                    local slotIdx=nil
                    for i,v in ipairs(rawSlots) do if v==st.recoverEquipped then slotIdx=i;break end end
                    local ir=gpMod(self,"InventoryRules")
                    local canHold=true
                    if slotIdx and ir and type(ir.CanHold)=="function" then local ok,ch=pcall(ir.CanHold,character,st.recoverEquipped);if ok and ch==false then canHold=false end end
                    if slotIdx and canHold then
                        local targetSlot=slotIdx
                        st.equipAttempts=st.equipAttempts+1
                        st.equipNextAt=now+3.0
                        st.localBusy.equip=true
                        st.autoEquipping=true
                        task.spawn(function()
                            local co=coroutine.running()
                            if co and self.nativeTasks then self.nativeTasks[co]=true end
                            pcall(inv.ToggleEquip,targetSlot)
                            if co and self.nativeTasks then self.nativeTasks[co]=nil end
                            st.autoEquipping=false
                            st.localBusy.equip=false
                        end)
                    end
                end
            end

            if self.settings.gearProtectVaultAuto and now>=(st.vaultNextAt or 0) and not st.vaultChainActive and not st.netBusy then
                self:gearProtectRunVault("store",false)
            end

            if not st.insChainActive and not st.travel and now>=st.eventUntil then
                local cover=self:gearProtectCoverState()
                local carried=self:gearProtectCarriedIds()
                local insuredN=0
                for _,id in ipairs(carried) do if cover.Items[id] then insuredN+=1 end end
                local claimsN=#cover.Claims
                local missN=0
                for _,n in pairs(st.missing) do if type(n)=="number" and n>0 then missN+=n end end
                local text="保护中 · 身上已保 "..insuredN.." 件"
                if claimsN>0 then text=text.." · 待领理赔 "..claimsN.." 件" end
                if missN>0 then text=text.." · 待找回掉落 "..missN.." 件" end
                if claimsN==0 and insuredN==0 and missN==0 then text="保护中 · 正在监测背包与投保状态" end
                self:gearProtectSetStatus(text)
            end
        else
            if st.wasAlive then
                st.wasAlive=false
                st.deathPos=root and root.Position or (st.liveSnap and st.liveSnap.pos)
                st.cancelSeq=st.cancelSeq+1
                st.insChainToken=st.insChainToken+1
                st.insChainActive=false
                st.vaultChainToken=st.vaultChainToken+1
                st.vaultChainActive=false
                self:gearProtectCloseBrowse()
            end
            if now>=st.eventUntil or not st.eventText then
                self:gearProtectSetStatus("死亡保护已介入 · 保险理赔待领 / 掉落快照已保存，复活后自动执行恢复")
            end
        end
    end
    function R:stopGearProtection(fromAutoLoop)
        local st=self.gearProtectData
        local autoOnly=(fromAutoLoop==true)
        if st then
            if not autoOnly or not st.insChainManual then
                st.insChainToken=(st.insChainToken or 0)+1
                st.insChainActive=false
                st.insChainManual=false
            end
            if not autoOnly or not st.vaultChainManual then
                st.vaultChainToken=(st.vaultChainToken or 0)+1
                st.vaultChainActive=false
                st.vaultChainManual=false
            end
            if not autoOnly then
                st.active=false
                st.localBusy={}
                st.autoEquipping=false
                st.travel=nil
                if type(self.stopNavigation)=="function" then pcall(self.stopNavigation,self) end
            end
            st.nextInsureCheckAt=0
            st.insureCooldownUntil=0
        end
        if not autoOnly or not st or not st.browseShop or not st.insChainManual then
            self:gearProtectCloseBrowse()
        end
        if not autoOnly then self.gearProtectStatusText="已关闭 · 可用下方手动按钮投保/领理赔/存取仓库" end
    end
    R.values=R.values or {}
    R.values.gearProtectRangeMode=R.values.gearProtectRangeMode or {"靠近 NPC/仓库才发","尝试远程请求"}
    local priorGearSetting=R.onSetting
    R.onSetting=function(self,name,value)
        if priorGearSetting then priorGearSetting(self,name,value) end
        if name=="gearProtect" and not value then self:stopGearProtection(false) end
    end
    R:every("automation/gearProtect",0.25,function()
        R:gearProtectTick()
    end,{"gearProtect"})

    -- Shop talk packets (StashAll / Quote / RefillAll / Repair).
    -- Verified from native Client/Trade and capture remote_011102_2189calls.ohdump:
    --   Network:Send("Shops", {Action="StashAll", Shop=shopId}, true) -> {Ok=true, Left=remainingStacks}
    --   Network:Send("Shops", {Action="Quote", Shop=shopId}, true) -> {Count=..., Price=...}
    --   Network:Send("Shops", {Action="RefillAll", Shop=shopId}, true) -> {Ok=true, Paid=...}
    --   Network:Send("Shops", {Action="Repair", Shop=shopId, Item=vestId}, true) -> {Ok=true, Paid=...}
    -- None of these four open a Browse session in native code; failures carry Reason or Why.
    local SHOPTOOL_GAP=1.2
    local function shopToolReason(self,res)
        if type(res)=="table" then
            local raw=res.Reason or res.Why
            if type(raw)=="string" and raw~="" then
                local loc=gpMod(self,"Localization")
                if loc and type(loc.Match)=="function" then
                    local okLoc,txt=pcall(loc.Match,raw)
                    if okLoc and type(txt)=="string" and txt~="" then return txt end
                end
                local map={["Fighting"]="战斗中冷却",["Too far"]="距离太远",["Wrong store."]="商店类型不对"}
                return map[raw] or raw
            end
        elseif res==false then
            return "服务器未在时限内响应（可能超距或被限流）"
        elseif type(res)=="string" and res~="" then
            return res
        end
        return "请求未通过"
    end
    function R:shopToolNow()
        if type(self.shopToolClock)=="function" then
            local ok,v=pcall(self.shopToolClock)
            if ok and type(v)=="number" then return v end
        end
        return os.clock()
    end
    function R:shopToolState()
        if not self.shopToolData then
            self.shopToolData={
                netBusy=false,netToken=0,netStartAt=0,nextNetAt=0,cancelSeq=0,
                chainActive=false,chainManual=false,chainToken=0,chainStartAt=0,chainKind=nil,pendingStep=nil,
                backoff={stash=0,supply=0},cooldown={stash=0,supply=0,refill=0,items={}},
                eventText=nil,eventUntil=0,
            }
        end
        return self.shopToolData
    end
    function R:shopToolSetStatus(text)
        self.shopToolStatusText=tostring(text or "")
    end
    function R:shopToolEvent(text,duration,notifyUser)
        local st=self:shopToolState()
        st.eventText=tostring(text or "")
        st.eventUntil=self:shopToolNow()+(duration or 12)
        self:shopToolSetStatus(st.eventText)
        if notifyUser then
            if type(self.notify)=="function" then pcall(self.notify,self,st.eventText)
            elseif self.library and type(self.library.Notify)=="function" then pcall(self.library.Notify,self.library,st.eventText,4) end
        end
    end
    function R:shopToolRange()
        return tonumber(self.settings.shopToolRange) or 10
    end
    function R:shopToolBudget()
        return tonumber(self.settings.shopToolBudget) or 10000
    end
    function R:shopToolIsSmith(shopId)
        local sr=gpMod(self,"ShopsRules")
        if sr and type(sr.IsSmith)=="function" and type(shopId)=="string" then
            local ok,v=pcall(sr.IsSmith,shopId)
            if ok then return v==true end
        end
        return false
    end
    function R:shopToolFindShop(maxRange,requireSmith)
        local _,_,root,alive=self:gearProtectRootState()
        if not root then return nil,nil end
        local rootPos=root.Position or root
        local models,seen={},{}
        local function addModel(m)
            if m and not seen[m] then
                local shopId=gpAttr(m,"Shop")
                if type(shopId)=="string" and shopId~="" and gpAttr(m,"Dead")~=true and gpAttr(m,"Downed")~=true then
                    seen[m]=true;models[#models+1]=m
                end
            end
        end
        local sr=gpMod(self,"ShopsRules")
        local tag=(sr and type(sr.KEEPER_TAG)=="string") and sr.KEEPER_TAG or "ShopKeeper"
        local col=self.Services.Collection
        if col and type(col.GetTagged)=="function" then
            local ok,list=pcall(function() return col:GetTagged(tag) end)
            if ok and type(list)=="table" then for _,m in ipairs(list) do addModel(m) end end
        end
        if #models==0 then
            local okSh,sh=pcall(function() return self.Services.Workspace:FindFirstChild("Shops") end)
            if okSh and sh and type(sh.GetChildren)=="function" then
                local okC,children=pcall(function() return sh:GetChildren() end)
                if okC and type(children)=="table" then for _,m in ipairs(children) do addModel(m) end end
            end
        end
        local best,nearest=nil,nil
        for _,m in ipairs(models) do
            local sid=gpAttr(m,"Shop")
            if (not requireSmith) or self:shopToolIsSmith(sid) then
                local pos=self:gearProtectInstancePos(m)
                local d=pos and gpDist(pos,rootPos) or math.huge
                if d<math.huge then
                    local info={model=m,shopId=sid,dist=d}
                    if not nearest or d<nearest.dist then nearest=info end
                    if d<=maxRange and (not best or d<best.dist) then best=info end
                end
            end
        end
        return best,nearest
    end
    function R:shopToolCarriedLoot()
        local ps=gpMod(self,"State")
        if ps and type(ps.GetPath)=="function" then
            local ok,loot=pcall(ps.GetPath,self.Player,"Progression",{"Loot"})
            if ok and type(loot)=="table" and type(loot.Carried)=="table" then
                if next(loot.Carried)==nil then return false,0 end
                local n=0
                for _,v in pairs(loot.Carried) do
                    if type(v)=="number" then n=n+math.max(1,v) else n=n+1 end
                end
                return n>0,n
            end
        end
        return nil,nil
    end
    function R:shopToolVestDefs()
        local out={}
        local vr=gpMod(self,"VestRules")
        local vests=(vr and type(vr.VESTS)=="table") and vr.VESTS or nil
        if vests then
            for k,v in pairs(vests) do
                if type(k)=="string" and type(v)=="table" and tonumber(v.Armor) then
                    out[#out+1]={id=k,max=tonumber(v.Armor)}
                end
            end
        end
        if #out==0 then
            local fallback={{"LightVest",200},{"ScrapVest",300},{"MediumVest",400},{"HeavyVest",700},{"QuartzVest",1000}}
            for _,row in ipairs(fallback) do
                local id,mx=row[1],row[2]
                if vr and type(vr.Get)=="function" then
                    local ok,def=pcall(vr.Get,id)
                    if ok and type(def)=="table" and tonumber(def.Armor) then mx=tonumber(def.Armor)
                    elseif ok and def==nil then mx=nil end
                end
                if mx then out[#out+1]={id=id,max=mx} end
            end
        end
        table.sort(out,function(a,b) if a.max~=b.max then return a.max<b.max end return a.id<b.id end)
        return out
    end
    function R:shopToolRepairCandidates(shopId,ignoreCooldown)
        local out={}
        if not self:shopToolIsSmith(shopId) then return out end
        local st=self:shopToolState()
        local now=self:shopToolNow()
        local char=self.Player and self.Player.Character
        local _,_,nonEmpty=self:gearProtectRawSlots()
        local inBag={}
        for _,id in ipairs(nonEmpty) do inBag[id]=true end
        local vr=gpMod(self,"VestRules")
        local sr=gpMod(self,"ShopsRules")
        local attrFn=(vr and type(vr.ArmorAttribute)=="function") and function(id)
            local ok,n=pcall(vr.ArmorAttribute,id)
            if ok and type(n)=="string" then return n end
            return "Armor_"..id
        end or function(id) return "Armor_"..id end
        local hasPriceFn=(sr and type(sr.RepairPrice)=="function")
        for _,def in ipairs(self:shopToolVestDefs()) do
            local id,mx=def.id,def.max
            if ignoreCooldown or (tonumber(st.cooldown.items[id]) or 0)<=now then
                local cur=nil
                if char and gpAttr(char,"Vest")==id then
                    cur=tonumber(gpAttr(char,"Armor"))
                elseif inBag[id] then
                    cur=tonumber(gpAttr(self.Player,attrFn(id)))
                end
                if cur and mx and mx>0 and cur<mx then
                    local price=nil
                    if hasPriceFn then
                        local okP,p=pcall(sr.RepairPrice,id,mx-cur,mx)
                        if okP and type(p)=="number" and p>0 then price=p end
                    else
                        price=math.max(50,math.ceil((mx-cur)/mx*2000))
                    end
                    if price then out[#out+1]={item=id,price=price,cur=cur,max=mx} end
                end
            end
        end
        table.sort(out,function(a,b) if a.price~=b.price then return a.price<b.price end return a.item<b.item end)
        return out
    end
    function R:shopToolGearProtectBusy()
        local gp=self.gearProtectData
        if type(gp)=="table" then
            return gp.netBusy==true or gp.insChainActive==true or gp.vaultChainActive==true
        end
        return false
    end
    function R:shopToolSend(payload,onDone)
        local st=self:shopToolState()
        if not self.running or st.netBusy then return false end
        local network=gpMod(self,"Network")
        if not network or type(network.Send)~="function" then return false end
        local now=self:shopToolNow()
        st.netBusy=true;st.netToken=st.netToken+1
        local myToken=st.netToken
        local mySeq=st.cancelSeq
        st.netStartAt=now
        st.nextNetAt=now+SHOPTOOL_GAP
        task.spawn(function()
            local co=coroutine.running()
            if co and self.nativeTasks then self.nativeTasks[co]=true end
            local ok,res=pcall(function() return network:Send("Shops",payload,true) end)
            if co and self.nativeTasks then self.nativeTasks[co]=nil end
            local isCurrent=(st.netToken==myToken)
            if isCurrent then st.netBusy=false end
            if not isCurrent or not self.running or st.cancelSeq~=mySeq then return end
            if type(onDone)=="function" then
                local okCb,err=pcall(onDone,self,res,ok)
                if not okCb and type(self.issue)=="function" then pcall(self.issue,self,"shopTool",tostring(err)) end
            end
        end)
        return true
    end
    function R:shopToolPump()
        local st=self:shopToolState()
        if not st.chainActive or type(st.pendingStep)~="function" then return end
        if st.netBusy then return end
        local now=self:shopToolNow()
        if now<st.nextNetAt then return end
        if not st.chainManual and self:shopToolGearProtectBusy() then return end
        local fn=st.pendingStep
        st.pendingStep=nil
        local ok,err=pcall(fn)
        if not ok then
            local manual=st.chainManual
            st.chainActive=false;st.pendingStep=nil;st.chainKind=nil
            self:shopToolEvent("商店请求中断（"..tostring(err).."）",10,manual)
        end
    end
    function R:shopToolRunStash(manual)
        local st=self:shopToolState()
        if st.chainActive or st.netBusy then
            self:shopToolSetStatus("商店请求正在处理中，请稍候再点")
            return false
        end
        local _,_,_,alive=self:gearProtectRootState()
        if not alive then
            if manual then self:shopToolEvent("角色当前未存活，未发送存包请求",8,true) end
            return false
        end
        local now=self:shopToolNow()
        if not manual then
            if not self.settings.shopToolStash then return false end
            if (st.backoff.stash or 0)>now or (st.cooldown.stash or 0)>now then return false end
            local canCounter=select(1,self:gearProtectAbleToCounter())
            if not canCounter then
                self:shopToolSetStatus("战斗/被铐/倒地状态，自动存包暂不执行")
                return false
            end
            local hasLoot,count=self:shopToolCarriedLoot()
            if not hasLoot then
                self:shopToolSetStatus(hasLoot==false and "身上暂无携带战利品 · 自动存包待命" or "携带战利品状态未就绪 · 自动存包待命")
                return false
            end
        end
        local range=self:shopToolRange()
        local shop,nearest=self:shopToolFindShop(range,false)
        if not shop then
            if manual then
                local detail=nearest and string.format("；最近店主 %s 距离 %.1f 格",nearest.shopId,nearest.dist) or "；未找到有效店主模型"
                self:shopToolEvent(string.format("不在商店距离内（上限 %d 格%s），未发包",range,detail),10,true)
            else
                self:shopToolSetStatus(string.format("附近有战利品但未靠近商店（自动存包范围 %d 格）",range))
            end
            return false
        end
        local token=st.chainToken+1
        local seq=st.cancelSeq
        st.chainToken=token;st.chainActive=true;st.chainManual=manual;st.chainKind="stash";st.chainStartAt=now
        local shopId=shop.shopId
        st.pendingStep=function()
            if not self.running or st.cancelSeq~=seq or st.chainToken~=token then return end
            if not manual and not self.settings.shopToolStash then st.chainActive=false;return end
            local sent=self:shopToolSend({Action="StashAll",Shop=shopId},function(self,res,ok)
                if not self.running or st.cancelSeq~=seq or st.chainToken~=token then return end
                st.chainActive=false;st.pendingStep=nil;st.chainKind=nil
                local doneAt=self:shopToolNow()
                if ok and type(res)=="table" and res.Ok==true then
                    local left=tonumber(res.Left)
                    local msg
                    if left and left>0 then
                        msg=string.format("部分战利品已存入仓库，剩 %d 堆未存（仓库已满） [%s]",math.floor(left),shopId)
                        st.cooldown.stash=doneAt+25
                    else
                        msg=string.format("携带战利品已存入个人仓库（死亡不掉落） [%s]",shopId)
                        st.cooldown.stash=doneAt+3
                    end
                    self:shopToolEvent(msg,10,true)
                else
                    st.backoff.stash=doneAt+25
                    self:shopToolEvent(string.format("存包未完成（%s），25 秒后再自动尝试",shopToolReason(self,res)),12,manual)
                end
            end)
            if not sent then
                st.chainActive=false;st.chainKind=nil
                self:shopToolEvent("网络通道暂忙，存包未发送，请稍后再试",8,manual)
            end
        end
        self:shopToolPump()
        return true
    end
    function R:shopToolRunSupply(manual,wantRefill,wantRepair)
        local st=self:shopToolState()
        if st.chainActive or st.netBusy then
            self:shopToolSetStatus("商店请求正在处理中，请稍候再点")
            return false
        end
        local _,_,_,alive=self:gearProtectRootState()
        if not alive then
            if manual then self:shopToolEvent("角色当前未存活，未发送补给请求",8,true) end
            return false
        end
        wantRefill=(wantRefill~=false)
        wantRepair=(wantRepair~=false)
        if not wantRefill and not wantRepair then
            if manual then self:shopToolEvent("补弹与修甲子开关均未开启",8,true) end
            return false
        end
        local now=self:shopToolNow()
        local range=self:shopToolRange()
        if not manual then
            if not self.settings.shopToolSupply then return false end
            if (st.backoff.supply or 0)>now or (st.cooldown.supply or 0)>now then return false end
            local canCounter=select(1,self:gearProtectAbleToCounter())
            if not canCounter then
                self:shopToolSetStatus("战斗/被铐/倒地状态，自动补给暂不执行")
                return false
            end
        end
        local shop,nearest=self:shopToolFindShop(range,true)
        if not shop then
            if manual then
                local detail=nearest and string.format("；最近武器商 %s 距离 %.1f 格",nearest.shopId,nearest.dist) or "；附近未找到武器商（需 Dealer 类商店）"
                self:shopToolEvent(string.format("不在武器商距离内（上限 %d 格%s），未发包",range,detail),10,true)
            else
                self:shopToolSetStatus(string.format("未在武器商范围内（自动补给距离 %d 格）",range))
            end
            return false
        end
        local budget=self:shopToolBudget()
        if not manual then
            local cands=self:shopToolRepairCandidates(shop.shopId,false)
            local anyAffordable=false
            for _,c in ipairs(cands) do if c.price<=budget then anyAffordable=true;break end end
            local refillDue=wantRefill and (st.cooldown.refill or 0)<=now
            if not anyAffordable and not refillDue then
                self:shopToolSetStatus(string.format("当前无预算内可修护甲且补弹冷却中 · %s（%.1f 格）",shop.shopId,shop.dist))
                return false
            end
        else
            st.cooldown.items={}
        end
        local token=st.chainToken+1
        local seq=st.cancelSeq
        st.chainToken=token;st.chainActive=true;st.chainManual=manual;st.chainKind="supply";st.chainStartAt=now
        local shopId=shop.shopId
        local spent=0
        local notes={}
        local startRepairStep,startRefillStep
        local function validChain()
            if not self.running or st.cancelSeq~=seq or st.chainToken~=token or not st.chainActive then return false end
            if not manual and not self.settings.shopToolSupply then return false end
            return true
        end
        local function shopStillNear()
            local pos=self:gearProtectInstancePos(shop.model)
            local _,_,root=self:gearProtectRootState()
            local rp=root and (root.Position or root)
            if not pos or not rp then return false end
            return gpDist(pos,rp)<=range+2
        end
        local function finishSupply(text,notifyUser,delay)
            if st.chainToken~=token then return end
            st.chainActive=false;st.pendingStep=nil;st.chainKind=nil
            st.cooldown.supply=self:shopToolNow()+(delay or (manual and 3 or 10))
            self:shopToolEvent(text,delay and math.min(15,math.max(8,delay)) or 10,notifyUser==true)
        end
        local function refuseAndStop(prefix,label,res)
            st.backoff.supply=self:shopToolNow()+25
            local body=(#notes>0 and (table.concat(notes,"；").."｜") or "")..(prefix or "")
            body=body..label.."被服务器拒绝（"..shopToolReason(self,res).."），25 秒后重试"
            st.chainActive=false;st.pendingStep=nil;st.chainKind=nil
            st.cooldown.supply=self:shopToolNow()+25
            self:shopToolEvent(body,15,manual)
        end
        local function goRepairs()
            st.pendingStep=startRepairStep
            self:shopToolPump()
        end
        local priceHolder={amount=0}
        local function goRefillNow()
            st.pendingStep=function()
                if not validChain() then return end
                local sentRefill=self:shopToolSend({Action="RefillAll",Shop=shopId},function(self,r2,ok2)
                    if not validChain() then return end
                    local at2=self:shopToolNow()
                    if ok2 and type(r2)=="table" and r2.Ok==true then
                        local paid=tonumber(r2.Paid) or priceHolder.amount
                        spent=spent+paid
                        st.cooldown.refill=at2+8
                        notes[#notes+1]=string.format("弹药已补满（$%d）",math.floor(paid+0.5))
                        goRepairs()
                    else
                        refuseAndStop("","补弹",r2)
                    end
                end)
                if not sentRefill then refuseAndStop("","补弹",false) end
            end
            self:shopToolPump()
        end
        startRepairStep=function()
            if not validChain() then return end
            local wantNow=manual and wantRepair or (wantRepair and self.settings.shopToolDoRepair~=false)
            if not wantNow then
                finishSupply(#notes>0 and (table.concat(notes,"；")..string.format("（本次花费 $%d）",math.floor(spent+0.5))) or string.format("当前无需补弹或修甲 [%s]",shopId),manual or #notes>0,manual and 3 or 10)
                return
            end
            local remain=budget-spent
            local cands=self:shopToolRepairCandidates(shopId,false)
            local picked=nil
            for _,c in ipairs(cands) do if c.price<=remain then picked=c;break end end
            if not picked then
                local msg
                if #notes>0 then
                    msg=table.concat(notes,"；")..string.format("（本次花费 $%d）",math.floor(spent+0.5))
                    if #cands>0 then msg=msg.."；部分护甲超单次预算未修" end
                elseif #cands>0 then
                    msg="有护甲破损但修复价超单次预算（可调高预算滑块）"
                else
                    msg=string.format("当前无需补弹或修甲 [%s]",shopId)
                end
                finishSupply(msg,manual or #notes>0 or #cands>0,manual and 3 or 10)
                return
            end
            if not shopStillNear() then
                local prefix=(#notes>0 and (table.concat(notes,"；").."｜")) or ""
                finishSupply(prefix.."中途离开商店范围，已停止后续补给",manual,6)
                return
            end
            local sent=self:shopToolSend({Action="Repair",Shop=shopId,Item=picked.item},function(self,res,ok)
                if not validChain() then return end
                local doneAt=self:shopToolNow()
                if ok and type(res)=="table" and res.Ok==true then
                    local paid=tonumber(res.Paid) or picked.price
                    spent=spent+paid
                    st.cooldown.items[picked.item]=doneAt+12
                    notes[#notes+1]=string.format("修好 %s（$%d）",picked.item,math.floor(paid+0.5))
                    goRepairs()
                else
                    refuseAndStop("","修甲",res)
                end
            end)
            if not sent then
                refuseAndStop("","修甲",false)
            end
        end
        startRefillStep=function()
            if not validChain() then return end
            local allowRefill=manual and wantRefill or (wantRefill and self.settings.shopToolDoRefill~=false)
            if not allowRefill then goRepairs();return end
            local sent=self:shopToolSend({Action="Quote",Shop=shopId},function(self,res,ok)
                if not validChain() then return end
                local doneAt=self:shopToolNow()
                if ok and type(res)=="table" then
                    local count=tonumber(res.Count) or 0
                    local price=tonumber(res.Price) or 0
                    if count>0 and price>0 then
                        if price>budget then
                            st.cooldown.refill=doneAt+20
                            notes[#notes+1]=string.format("补弹报价 $%d 超单次预算",math.floor(price+0.5))
                            goRepairs()
                            return
                        end
                        local cash=self:gearProtectCashBank()
                        if type(cash)=="number" and cash<price then
                            st.cooldown.refill=doneAt+20
                            notes[#notes+1]=string.format("现金 $%d 不足补弹（需 $%d）",math.floor(cash+0.5),math.floor(price+0.5))
                            goRepairs()
                            return
                        end
                        priceHolder.amount=price
                        goRefillNow()
                        return
                    else
                        st.cooldown.refill=doneAt+15
                        if manual then notes[#notes+1]="弹药已充足（Quote Count=0）" end
                        goRepairs()
                        return
                    end
                end
                refuseAndStop("","弹药报价查询",res)
            end)
            if not sent then refuseAndStop("","弹药报价查询",false) end
        end
        st.pendingStep=startRefillStep
        self:shopToolPump()
        return true
    end
    function R:shopToolManualStash()
        return self:shopToolRunStash(true)
    end
    function R:shopToolManualSupply()
        return self:shopToolRunSupply(true,true,true)
    end
    function R:shopToolTick()
        local st=self:shopToolState()
        local now=self:shopToolNow()
        if st.netBusy and now-(st.netStartAt or 0)>25 then
            st.netBusy=false;st.netToken=st.netToken+1
            if st.chainActive then
                st.chainToken=st.chainToken+1;st.chainActive=false;st.pendingStep=nil;st.chainKind=nil
                st.backoff.supply=now+20;st.backoff.stash=now+20
                self:shopToolSetStatus("商店请求超时未回，已重置通道，20 秒后重试")
            end
        end
        if st.chainActive and (now-(st.chainStartAt or now))>45 then
            st.chainToken=st.chainToken+1;st.chainActive=false;st.pendingStep=nil;st.chainKind=nil
            self:shopToolSetStatus("商店操作长时间未完成，已自动取消后续步骤")
        end
        self:shopToolPump()
        if st.chainActive or st.netBusy or type(st.pendingStep)=="function" then return end
        if not self.settings.shopToolStash and not self.settings.shopToolSupply then return end
        if self.settings.shopToolStash and (st.backoff.stash or 0)<=now and (st.cooldown.stash or 0)<=now then
            local canCounter=select(1,self:gearProtectAbleToCounter())
            local hasLoot=self:shopToolCarriedLoot()
            if canCounter and hasLoot==true then
                if self:shopToolRunStash(false) then return end
            end
        end
        if self.settings.shopToolSupply and (st.backoff.supply or 0)<=now and (st.cooldown.supply or 0)<=now then
            self:shopToolRunSupply(false,self.settings.shopToolDoRefill,self.settings.shopToolDoRepair)
        end
    end
    function R:stopShopTool()
        local st=self.shopToolData
        if st then
            st.cancelSeq=(st.cancelSeq or 0)+1
            st.chainToken=(st.chainToken or 0)+1
            st.netToken=(st.netToken or 0)+1
            st.netBusy=false;st.chainActive=false;st.chainManual=false;st.chainKind=nil;st.pendingStep=nil
        end
        self.shopToolStatusText="已停止自动存包/补给 · 可直接点按钮手动执行"
    end
    local priorShopToolSetting=R.onSetting
    R.onSetting=function(self,name,value)
        if priorShopToolSetting then priorShopToolSetting(self,name,value) end
        if (name=="shopToolStash" or name=="shopToolSupply") and not value then
            local st=self.shopToolData
            if st and st.chainActive and not st.chainManual then
                if (name=="shopToolStash" and st.chainKind=="stash") or (name=="shopToolSupply" and st.chainKind=="supply") or not self.settings.shopToolStash and not self.settings.shopToolSupply then
                    st.cancelSeq=st.cancelSeq+1;st.chainToken=st.chainToken+1;st.chainActive=false;st.chainKind=nil;st.pendingStep=nil
                end
            end
        end
    end
    R:every("automation/shopTool",0.25,function()
        R:shopToolTick()
    end,{"shopToolStash","shopToolSupply"})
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
    local KEY_MODES={Toggle=true,Hold=true,Always=true}
    R.configFS=api or {read=readfile,write=writefile,list=listfiles,exists=isfile,folder=isfolder,mkdir=makefolder,delete=delfile}
    local function keyName(raw)
        if raw==nil then return "None" end
        if type(raw)=="string" then return raw end
        local ok,name=pcall(function() return raw.Name end)
        if ok and type(name)=="string" then return name end
        return nil
    end
    local function encodeKeybind(picker)
        if type(picker)~="table" then return nil end
        local key,mode
        local value=picker.Value
        if type(value)=="table" then
            if type(value.Key)=="string" then key=value.Key end
            if type(value.Mode)=="string" then mode=value.Mode end
        end
        if key==nil then key=keyName(picker.Key) end
        if mode==nil then mode=picker.Mode end
        if type(key)~="string" or #key<1 or #key>40 or not key:match("^[%w_]+$") then return nil end
        if type(mode)~="string" or not KEY_MODES[mode] then return nil end
        return {Key=key,Mode=mode}
    end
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
        local route={}
        for i,point in ipairs(self.route or {}) do
            assert(i<=120 and C.vector(point),"巡逻路线格式无效")
            route[i]={point.X,point.Y,point.Z}
        end
        local keybinds={}
        if type(self.keybindPickers)=="table" then
            for feature,picker in pairs(self.keybindPickers) do
                if type(feature)=="string" and feature:match("^[%w_]+$") then
                    local entry=encodeKeybind(picker)
                    if entry then keybinds[feature]=entry end
                end
            end
        end
        local encoded=self.Services.Http:JSONEncode({version=2,scope=SCOPE,name=canonical,settings=settings,route=route,keybinds=keybinds})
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
        local route={}
        assert(value.route==nil or type(value.route)=="table","巡逻路线格式无效")
        for i,point in ipairs(value.route or {}) do
            assert(i<=120 and type(point)=="table" and C.finite(point[1]) and C.finite(point[2]) and C.finite(point[3]),"巡逻路线坐标无效")
            route[i]=Vector3.new(point[1],point[2],point[3])
        end
        local keyUpdates={}
        assert(value.keybinds==nil or type(value.keybinds)=="table","快捷键配置格式无效")
        if value.keybinds~=nil then
            local count=0
            for feature,entry in pairs(value.keybinds) do
                count+=1
                assert(count<=32 and type(feature)=="string" and #feature>=1 and #feature<=48 and feature:match("^[%w_]+$"),"快捷键配置字段无效")
                assert(type(entry)=="table" and type(entry.Key)=="string" and #entry.Key>=1 and #entry.Key<=40 and entry.Key:match("^[%w_]+$"),"快捷键按键无效："..tostring(feature))
                assert(type(entry.Mode)=="string" and KEY_MODES[entry.Mode],"快捷键模式无效："..tostring(feature))
                keyUpdates[feature]={Key=entry.Key,Mode=entry.Mode}
            end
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
        -- KeyPicker writes touch live UI controls, so they are queued for a
        -- fresh owned UI job just like pendingControls (never from the native
        -- filesystem/helper worker that can execute loadProfile).
        self.pendingKeybinds=(next(keyUpdates)~=nil) and keyUpdates or nil
        self.route=route;self.settings.profileName=canonical;self.activeProfile=canonical
        -- Native cleanup and filesystem/JSON operations must finish before UI
        -- painting. The runtime applies this data from a fresh owned UI job.
        self.pendingControls=self.pendingControls or {}
        for key,setting in pairs(self.settings) do if key~="profileChoice" then self.pendingControls[key]=setting end end
        self.status.Profiles=(legacy and "已读取旧版默认配置" or "已读取："..canonical).."；开关、参数、快捷键与路线同步恢复"
        return canonical
    end
    function R:applyKeybinds(updates)
        if type(self.keybindPickers)~="table" or type(updates)~="table" then return end
        for feature,entry in pairs(updates) do
            local picker=self.keybindPickers[feature]
            if type(picker)=="table" and type(entry)=="table" then
                if type(picker.SetValue)=="function" then
                    picker:SetValue({Key=entry.Key,Mode=entry.Mode},true)
                else
                    picker.Key=entry.Key;picker.Mode=entry.Mode
                    picker.Value={Key=entry.Key,Mode=entry.Mode}
                end
                if picker.Mode=="Always" then picker.State=true
                elseif picker.Mode=="Hold" then picker.State=false
                elseif picker.Mode=="Toggle" then
                    if type(self.settings[feature])=="boolean" then picker.State=self.settings[feature]
                    else picker.State=false end
                end
            end
        end
        if self.library and type(self.library.UpdateKeybindFrame)=="function" then pcall(self.library.UpdateKeybindFrame,self.library) end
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
    local keys={"status","job","gun","profile","car"}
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
    local state: {[string]: any}={inputs={},pulses={},ownedKeys={},virtualCount={},ownedOwners={},serum={},powerBox={},raid={},escape={},hud=nil,claimed=nil}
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

    -- Virtual keyboard input for vehicle driving / ATrain. Ref-counted per owner.
    local vim=nil
    pcall(function() vim=game:GetService("VirtualInputManager") end)
    local function sendVirtual(key,down)
        if not vim then return false end
        return (pcall(function() vim:SendKeyEvent(down,key,false,game) end))
    end

    -- ===== 自动挣脱：连按空格走原生挣脱链 =====
    -- 原生协议全部由按键触发，不是靠外部直接拼包：
    --   * 祖国人抓取 Client_NeckGrab / 锁喉 Client_Cloak：监听 UserInputService.JumpRequest 与
    --     InputBegan(Space|ButtonA) 调 TryStruggle/TryChokeStruggle，由客户端自己限速并发 NeckGrab {Action="Struggle"} / Cloak {Choke="Struggle"}；
    --   * 蛛网炸弹 / 绳索 / 电击 / 蛛丝拖拽 Client_Rope_Struggle：监听 ActionHandler.JumpAttempt（JumpIntent 默认键 Space），
    --     按下时走 SilkBomb.Struggle() 发 SilkBomb {S="Struggle"}，或累计 RopeFast {N=..}，或发 SilkTug {Round,Tap}。
    -- 因此被抓住期间反复“按下→松开”空格即可，限速、体力、Tap 计数、PressSide 全由原生代码处理。
    -- spaceApi 取值：key-enum（UNC keypress/keyrelease 收 Enum.KeyCode）→ key-vk（Real 收 Windows VK 32）
    --                → vim（VirtualInputManager）→ action（ActionHandler JumpIntent 兜底）。
    local spaceApi=nil
    local function pressSpace(down)
        for _=1,4 do
            if spaceApi==nil then
                if type(keypress)=="function" and type(keyrelease)=="function" then spaceApi="key-enum"
                elseif vim then spaceApi="vim"
                else spaceApi="action" end
            end
            if spaceApi=="key-enum" then
                local fn=down and keypress or keyrelease
                if pcall(fn,Enum.KeyCode.Space) then return true end
                spaceApi="key-vk"
            elseif spaceApi=="key-vk" then
                local fn=down and keypress or keyrelease
                if pcall(fn,32) then return true end
                spaceApi=vim and "vim" or "action"
            elseif spaceApi=="vim" then
                if sendVirtual(Enum.KeyCode.Space,down) then return true end
                spaceApi="action"
            else
                return rawFire("JumpIntent",down,"escape")
            end
        end
        return false
    end
    local function releaseEscapeSpace()
        local esc=state.escape
        if type(esc)=="table" and esc.spaceHeld then
            pressSpace(false)
            esc.spaceHeld=false
        end
    end

    function R:advReleaseInputs()
        releaseEscapeSpace()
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

    -- 被抓住的判定：返回当前挣脱类型（用于状态栏显示），未受困返回 nil。
    local function escapeReason(character)
        if character:GetAttribute("SilkCaught")==true then return "蛛网炸弹" end
        if character:GetAttribute("Grabbed")~=nil or typeof(character:GetAttribute("GrabEscape"))=="number" then return "祖国人抓取" end
        if character:GetAttribute("Choking")~=nil or typeof(character:GetAttribute("ChokeEscape"))=="number" then return "锁喉" end
        if character:GetAttribute("RopedBy")~=nil or character:GetAttribute("TasedBy")~=nil or typeof(character:GetAttribute("RopeStruggle"))=="number" then return "绳索/电击" end
        local round=character:GetAttribute("SilkTowRound")
        if typeof(round)=="number" and round~=0 then return "蛛丝拖拽" end
        return nil
    end

    -- 兜底直连协议：只在平台既没有 keypress/keyrelease 也没有 VirtualInputManager（spaceApi=="action"）时使用。
    -- grabOnly=true 时只补 ActionHandler 链覆盖不到的颈抓/锁喉直连包；false 时全部直连（含蛛网/绳索/蛛丝）。
    local function directEscape(character,clock,grabOnly)
        local esc=state.escape
        if character:GetAttribute("Grabbed")~=nil and typeof(character:GetAttribute("GrabEscape"))=="number" and clock>=(esc.nextGrabAt or 0) then
            esc.nextGrabAt=clock+0.145
            netSend("NeckGrab",{Action="Struggle"},false)
        end
        if (character:GetAttribute("Choking")~=nil or typeof(character:GetAttribute("ChokeEscape"))=="number") and clock>=(esc.nextChokeAt or 0) then
            esc.nextChokeAt=clock+0.145
            netSend("Cloak",{Choke="Struggle"},false)
        end
        if grabOnly then return end
        local caught=character:GetAttribute("SilkCaught")==true
        if caught then
            if clock>=(esc.nextWebAt or 0) then esc.nextWebAt=clock+0.08;netSend("SilkBomb",{S="Struggle"},false) end
        else
            esc.nextWebAt=0
        end
        local roped=character:GetAttribute("RopedBy")~=nil
        local tased=character:GetAttribute("TasedBy")~=nil
        if (roped or tased) and not caught and typeof(character:GetAttribute("RopeStruggle"))=="number" and clock>=(esc.nextRopeAt or 0) then
            esc.nextRopeAt=clock+0.1
            netSend("RopeFast",{N=4},false)
        end
        local round=character:GetAttribute("SilkTowRound")
        if typeof(round)=="number" and round~=0 and not caught and not roped and not tased then
            if esc.silkRound~=round then esc.silkRound=round;esc.silkTaps=0 end
            if clock>=(esc.nextSilkAt or 0) then
                esc.nextSilkAt=clock+0.065
                esc.silkTaps=(esc.silkTaps or 0)+1
                netSend("SilkTug",{Round=math.abs(round),Tap=esc.silkTaps},false)
            end
        else
            esc.silkRound=nil;esc.silkTaps=0
        end
    end

    local function runEscape()
        if not R.settings.autoEscape then
            releaseEscapeSpace()
            state.escape={}
            return
        end
        local character=R:body()
        local reason=character and escapeReason(character) or nil
        if not reason then
            releaseEscapeSpace()
            return
        end
        local esc=state.escape
        if esc.spaceHeld then
            -- 上一拍按下 → 这一拍松开，形成一次完整按键（InputBegan/JumpAttempt 只在按下时触发一次）。
            pressSpace(false)
            esc.spaceHeld=false
        else
            local pressed=pressSpace(true)
            esc.spaceHeld=pressed
            if pressed then
                if spaceApi=="action" then directEscape(character,now(),true) end
            else
                directEscape(character,now(),false)
            end
        end
        setStatus("自动挣脱："..reason.." · 连按空格")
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
        if R:blocked() then releaseEscapeSpace();return end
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
    local function nearestFuelPump(root)
        if not Collection or type(Collection.GetTagged)~="function" then return nil end
        local ok,list=pcall(Collection.GetTagged,Collection,"FuelPump")
        if not ok or type(list)~="table" then return nil end
        local best,bestDistance=nil,math.huge
        for _,instance in ipairs(list) do
            local pos=R:position(instance)
            if pos then
                local distance=(pos-root.Position).Magnitude
                if distance<bestDistance then best,bestDistance=pos,distance end
            end
        end
        return best,bestDistance
    end
    local function driveDestination(root)
        local st=R.settings
        local mode=st.autoDriveMode or "任务 / 撤离 / 巡逻"
        if mode=="地图标记" then
            local markers=mod("Markers",{"List","Resolve"})
            if markers then
                local ok,list=pcall(markers.List)
                local entry=ok and type(list)=="table" and list.Waypoint
                if entry then
                    local rok,point=pcall(markers.Resolve,entry.Target)
                    if rok and typeof(point)=="Vector3" then return point,"地图标记" end
                end
            end
        elseif mode=="最近加油站" then
            local point=nearestFuelPump(root)
            if point then return point,"最近加油站" end
        end
        if mode=="任务 / 撤离 / 巡逻" then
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
    local function driveObstacleSteer(chassis,look,character)
        local ok,result=pcall(function()
            local filter={character,chassis}
            if chassis.Parent and chassis.Parent~=Workspace then filter[#filter+1]=chassis.Parent end
            local params=RaycastParams.new()
            params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances=filter
            local origin=chassis.Position+Vector3.new(0,1.8,0)+look*3
            local hit=Workspace:Raycast(origin,look*10,params)
            if not hit or hit.Distance>=9 then return nil end
            local right=Vector3.new(-look.Z,0,look.X)
            local left=-right
            local center=chassis.Position+Vector3.new(0,1.8,0)
            local rightParams=RaycastParams.new();rightParams.FilterType=Enum.RaycastFilterType.Exclude;rightParams.FilterDescendantsInstances=filter
            local leftParams=RaycastParams.new();leftParams.FilterType=Enum.RaycastFilterType.Exclude;leftParams.FilterDescendantsInstances=filter
            local rightHit=Workspace:Raycast(center,right*7,rightParams)
            local leftHit=Workspace:Raycast(center,left*7,leftParams)
            local rightDistance=rightHit and rightHit.Distance or 99
            local leftDistance=leftHit and leftHit.Distance or 99
            if leftDistance>rightDistance+1 then return 1 end
            if rightDistance>leftDistance+1 then return -1 end
            local normal=hit.Normal
            if normal then
                local side=normal.X*right.X+normal.Z*right.Z
                if math.abs(side)>0.15 then return side>0 and 1 or -1 end
            end
            return -1
        end)
        return ok and result or nil
    end
    R:every("advanced/vehicle",0.1,function()
        local st=R.settings
        local character,_,root=rootBody()
        local drive,_,chassis=driveModule()
        state.driving=drive~=nil
        if not st.autoVehicle and not st.autoDrive then
            R:advPulse("VehicleExit",false,0.08,0.9)
            releaseOwned("drive");state.drive=nil
            return
        end
        if not character or not root or R:blocked() then releaseOwned("drive");return end
        if drive then
            if not st.autoDrive then R:advPulse("VehicleExit",false,0.08,0.9);releaseOwned("drive");state.drive=nil;return end
            local destination,label=driveDestination(root)
            if not destination then releaseOwned("drive");state.drive=nil;setStatus("自动驾驶：无目标");return end
            local clock=now()
            local driveState=state.drive
            if type(driveState)~="table" or driveState.vehicle~=chassis then driveState={vehicle=chassis};state.drive=driveState end
            local position=chassis.Position
            local flat=Vector3.new(destination.X-position.X,0,destination.Z-position.Z)
            local distance=flat.Magnitude
            local velocity=chassis.AssemblyLinearVelocity
            local speed=velocity and Vector3.new(velocity.X,0,velocity.Z).Magnitude or 0
            if distance<=8 and (speed<4.5 or distance<=4.5) then
                releaseOwned("drive");state.drive=nil
                R:advPulse("VehicleExit",true,0.08,0.9)
                setStatus("自动驾驶：到达并停车下车")
                return
            end
            R:advPulse("VehicleExit",false,0.08,0.9)
            local look=chassis.CFrame.LookVector;look=Vector3.new(look.X,0,look.Z)
            if look.Magnitude<0.01 then look=Vector3.new(0,0,-1) else look=look.Unit end
            local direction=flat.Magnitude>0.01 and flat.Unit or look
            local cross=look:Cross(direction).Y
            local dot=look:Dot(direction)
            local camera=Workspace.CurrentCamera
            if camera then pcall(function() camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position,Vector3.new(destination.X,position.Y+2,destination.Z)),0.1) end) end
            if clock<(driveState.reverseUntil or 0) then
                holdKey("drive",Enum.KeyCode.W,false)
                holdKey("drive",Enum.KeyCode.S,true)
                holdKey("drive",Enum.KeyCode.A,cross>0)
                holdKey("drive",Enum.KeyCode.D,cross<0)
                setStatus("自动驾驶：倒车脱困")
                return
            end
            local obstacle=driveObstacleSteer(chassis,look,character)
            local sharp=math.abs(cross)>0.75
            local wantThrottle=dot>-0.35 and distance>16 and (not sharp or speed<10)
            local wantBrake=dot<=-0.35 or (distance<=18 and speed>4.5 and dot>-0.5)
            if wantThrottle and speed<2 and dot>0.3 and distance>14 then
                driveState.stuckSince=driveState.stuckSince or clock
                if clock-driveState.stuckSince>1.2 then
                    driveState.reverseUntil=clock+1.0;driveState.stuckSince=nil
                    holdKey("drive",Enum.KeyCode.W,false);holdKey("drive",Enum.KeyCode.S,true)
                    setStatus("自动驾驶：倒车脱困")
                    return
                end
            else
                driveState.stuckSince=nil
            end
            holdKey("drive",Enum.KeyCode.W,wantThrottle)
            holdKey("drive",Enum.KeyCode.S,wantBrake)
            local steer=cross+(obstacle or 0)
            holdKey("drive",Enum.KeyCode.A,steer>0.15)
            holdKey("drive",Enum.KeyCode.D,steer<-0.15)
            local suffix=obstacle and (obstacle>0 and " · 左绕" or " · 右绕") or ""
            setStatus("自动驾驶："..label..string.format(" %.0f格",distance)..suffix)
            return
        end
        releaseOwned("drive");state.drive=nil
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
    local drift={held=false,untilAt=0,cooldown=0}
    R:every("advanced/drift",0.05,function()
        local st=R.settings
        local function releaseDrift()
            if drift.held then
                setInput("VehicleHandbrake",false)
                drift.held=false
            end
        end
        local drive,car,chassis=driveModule()
        if not st.driftAssist or not drive or R:blocked() then releaseDrift();return end
        local kind=type(car)=="table" and car.Kind or nil
        local sim=type(car)=="table" and car.Sim or nil
        if type(kind)=="table" and (kind.Flight or kind.Boat) then releaseDrift();return end
        local velocity=chassis.AssemblyLinearVelocity
        local speed=velocity and Vector3.new(velocity.X,0,velocity.Z).Magnitude or 0
        local steer=tonumber(car and car.SteerAngle) or 0
        local minSpeed=math.max(tonumber(st.driftMinSpeed) or 25,8)
        local clock=now()
        if speed<minSpeed*0.65 or math.abs(steer)<0.08 then
            releaseDrift();return
        end
        local drifting=type(sim)=="table" and sim.Drifting==true
        if not drift.held and not drifting and speed>=minSpeed and math.abs(steer)>=0.16 and clock>=(drift.cooldown or 0) then
            if setInput("VehicleHandbrake",true) then
                drift.held=true;drift.untilAt=clock+0.16;drift.cooldown=clock+0.55
            end
        end
        if drift.held and clock>=drift.untilAt then releaseDrift() end
        setStatus("漂移辅助："..(drifting and "反打维持" or (drift.held and "起漂" or "就绪")))
    end,{"driftAssist","driftMinSpeed"})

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
        state.comboHeld=nil;state.reloadHeld=nil;state.driving=false;state.drive=nil;state.enterAt=0
        state.escape={}
        if state.hud then hideHud(false) end
    end
    function R:stopAdvanced()
        R:advReleaseInputs()
        releaseOwned(nil)
        state.comboHeld=nil;state.reloadHeld=nil;state.driving=false;state.drive=nil;state.enterAt=0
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

    local state: {[string]: any} = {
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
    local window=library:CreateWindow({Title="超级",Footer="v"..R.version.." · RightShift 菜单 / F8 停止 / End 卸载",Center=true,AutoShow=true,Resizable=true})
    local tabs={}
    for _,name in ipairs({"视觉","瞄准","枪械","移动与能力","载具","攻击","自动化","动画","设置"}) do tabs[name]=window:AddTab(name) end
    local syncing=false
    R.keybindPickers={}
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
        if (key=="silent" or key=="aim" or key=="trigger" or key=="ragebot" or key=="gearProtect" or key=="shopToolStash" or key=="shopToolSupply" or key=="howitzerGrab") and type(object.AddKeyPicker)=="function" then
            local picker=object:AddKeyPicker("P832_"..key.."Key",{
                Default=(key=="trigger") and "Q" or "None",
                Mode="Toggle",
                Modes={"Toggle"},
                SyncToggleState=true,
                Text=label,
                NoUI=false,
            })
            R.keybindPickers[key]=picker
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
            local ok,message=xpcall(callback,function(err) return tostring(err).."\n"..debug.traceback("",2) end)
            if not ok then R:issue(label,message);library:Notify((tostring(message):match("^[^\n]*") or tostring(message)),5) end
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
    right=tabs["视觉"]:AddRightGroupbox("FPS 优化")
    toggle(right,"fpsBoost","降低 Roblox 画质提升 FPS")
    right:AddLabel("开启后降为手机低画质档（QualityLevel1）；不修改流式加载半径与加载距离。关闭、F8 停止或 End 卸载会恢复原画质。",true)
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
    right=tabs["枪械"]:AddRightGroupbox("快速切枪")
    toggle(right,"quickSwitch","快速切枪")
    right:AddLabel("切枪时调用原生 GunPresentation.Quick，跳过本机拔枪动画与开火前等待。",true)
    right:AddLabel("只加快本地表现；服务器仍按原规则处理装备请求，不会解除服务器冷却。",true)
    right=tabs["枪械"]:AddRightGroupbox("旋转猛击锁定")
    toggle(right,"spinSlamLock","旋转猛击锁定")
    slider(right,"spinSlamLockRange","锁定最大距离（格）",20,500,0)
    local spinSlamLabel=right:AddLabel("手持 Supe Slayer 大剑时生效",true)
    R:every("UI/spinSlamLock",0.15,function()
        local text=R.status.SpinSlamLock or (R.settings.spinSlamLock and "待命：旋转猛击时锁定准星最近生物" or "已关闭")
        pcall(function() spinSlamLabel:SetText(text) end)
    end)
    right:AddLabel("出招瞬间选一次距离准星最近的存活生物（玩家/NPC，受队伍过滤约束），追踪至旋转猛击落地。",true)
    left=tabs["移动与能力"]:AddLeftGroupbox("7 · 人物移动")
    toggle(left,"speed","独立 WASD 高速移动")
    slider(left,"walkSpeed","地面速度",16,100)
    toggle(left,"jump","独立增强跳跃")
    slider(left,"jumpPower","起跳垂直速度",30,120)
    toggle(left,"bhop","按住空格连续跳跃")
    toggle(left,"infiniteStamina","无限体力（客户端锁满）")
    left:AddLabel("人物移动不调用游戏加速技能；导航独立跟随路径点。",true)
    left=tabs["移动与能力"]:AddLeftGroupbox("自定义朝向")
    toggle(left,"orientation","朝向")
    slider(left,"orientationAngle","角度",-180,180,0)
    dropdown(left,"orientationMode","朝向模式",{"玩家本地视角","自己生物(玩家/NPC)"})
    left:AddLabel("开启后功能接管人物水平朝向，并禁止游戏原本的移动转向、视角锁、瞄准等朝向控制。玩家本地视角：镜头水平朝向+角度；自己生物(玩家/NPC)：开启时自身角色朝向为基准+角度。",true)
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
    right=tabs["移动与能力"]:AddRightGroupbox("Howitzer 冲脸追踪自瞄")
    toggle(right,"howitzerGrab","Howitzer 冲脸追踪自瞄")
    dropdown(right,"howitzerMode","索敌优先级",{"准星最近","距离最近"})
    slider(right,"howitzerRange","索敌最大距离（格）",15,80,0)
    local howitzerLabel=right:AddLabel("Howitzer 冲脸自瞄未开启",true)
    local lastHowitzerText="Howitzer 冲脸自瞄未开启"
    R:every("UI/howitzerGrab",0.25,function()
        local text=tostring(R.howitzerStatusText or "Howitzer 冲脸自瞄未开启")
        if text~=lastHowitzerText then lastHowitzerText=text;pcall(function() howitzerLabel:SetText(text) end) end
    end)
    right:AddLabel("依据实时客户端源码重做，替代旧版改 Hit / 抓空补发（旧逻辑已删除）：只在你手动按出 Howitzer 时介入，绝不自动放技能、绝不改或补发任何 Hit / Stop 包、绝不瞬移。①释放瞬间通过 Motion.Aim 把突进方向 D、本地 Look 和原生辅助追踪目标统一指向锁定目标（下拉选准星最近 / 距离最近，默认 45 格内，排除队友/死亡/被抓/隐身/超距及高差过大目标），原生发出的起步包方向自动一致，另有 Network.Send 起步包 D 兜底；②突进冲刺阶段用原生 BodyVelocity 当前水平速度大小（不超过原生上限，保留原生垂直速度与高度弧线）把速度方向实时修正到目标当前位置，让你真正冲进去撞到目标，由原生代码自己发合法 {T,Hit,C,E} 触发服务端抓取爆炸；③原生一旦发出 Hit（抓住）或 Stop（扑空）立即停止速度干预，抱人滑行与爆炸 100% 交还原生。原生突进为 0.24 秒转体蓄力后冲刺约 38 格，距离滑块建议保持 38~48 格；KeyPicker 快捷键沿用原绑定并随配置保存。",true)
    right=tabs["移动与能力"]:AddRightGroupbox("Payload 冲击波预览走廊")
    toggle(right,"payloadCorridor","冲击波预览走廊")
    local payloadLabel=right:AddLabel("Payload 预览未开启（蓄力时显示）",true)
    local lastPayloadText="Payload 预览未开启（蓄力时显示）"
    R:every("UI/payloadCorridor",0.25,function()
        local text=tostring(R.payloadStatusText or "Payload 预览未开启（蓄力时显示）")
        if text~=lastPayloadText then lastPayloadText=text;pcall(function() payloadLabel:SetText(text) end) end
    end)
    right:AddLabel("3D 蓝色体积走廊（已修复旧版画面线条/文字叠加残留问题）：按住 Payload 蓄力时，在 3D 场景里直接画出蓝色发光的冲击波走廊立体方管轮廓与半透明的蓝色横向截面，并固定显示单条蓝色信息条（蓄力百分比、射程、走廊内敌人数与预计冷却 6~27 秒）。预览零件挂在 Camera 下（不在 Workspace 根目录生成物体），关闭碰撞、关闭射线与空间查询（CanCollide/CanQuery/CanTouch=false）且 Anchored，不影响角色移动、不挡子弹、不发任何网络包、不改技能参数。固定 16 个零件循环复用、绝不每帧新建；关闭开关、松开蓄力或按 F8/End 立即隐藏或销毁清除，并自动清扫上一版残留的预览实例。数值按 Combat.Payload 共享公式计算，方向以镜头朝向为基准，实机以服务端判定为准。",true)
    right=tabs["移动与能力"]:AddRightGroupbox("飞行限制解除")
    toggle(right,"flightUseGear","解除飞行禁止（飞行时可拿枪 / 炸弹 / 近战）")
    right:AddLabel("仅本地角色在 Flying 状态下让 Inventory.Aloft 返回 false，服务端仍可能拒绝装备或开火；关闭 / 卸载 / 重生恢复原函数。",true)
    left=tabs["载具"]:AddLeftGroupbox("13 · 驾驶强化")
    toggle(left,"vehicle","启用当前驾驶载具强化")
    slider(left,"vehicleScale","动力 / 最高速度倍率",1,3,2)
    slider(left,"vehicleBrake","制动倍率",1,3,2)
    slider(left,"vehicleRideHeight","车身高度偏移（格，负=降低）",-5,5,2)
    local carLabel=left:AddLabel("等待驾驶",true)
    left:AddLabel("车身高度单独生效；动力 / 制动在启用强化时生效。只修改当前驾驶的模拟实例，退出 / 关闭 / F8 还原。",true)
    left=tabs["载具"]:AddLeftGroupbox("独立轮子高度")
    toggle(left,"wheelHeight","轮子高度")
    local wheelStatusLabel=left:AddLabel("未开启 · 需在载具上开启（自动识别轮子数量）",true)
    local wheelBox=left
    local wheelSliders={}
    local maxWheelSliders=16
    for i=1,maxWheelSliders do
        local obj=slider(wheelBox,"wheelHeight"..i,"轮子 "..i.." 高度",-1,10,1)
        if obj.SetVisible then obj:SetVisible(false) end
        wheelSliders[i]=obj
    end
    left:AddLabel("规则：只在载具上才能开启（驾驶位/乘客位均可），不在载具上自动关闭。开启后按当前车实际轮子数量显示对应数量滑块。正数抬高该轮子、负数降低（单位 studs，范围 -1~10，默认 0 原位），只调整该轮与车身的相对位置，不改整车悬挂弹簧。",true)
    local lastWheelVis={}
    for i=1,maxWheelSliders do lastWheelVis[i]=false end
    local lastWheelText="未开启 · 需在载具上开启（自动识别轮子数量）"
    local paintWheelUI=R.queue.owned(function(data)
        for i=1,maxWheelSliders do
            if data.vis[i]~=lastWheelVis[i] then
                lastWheelVis[i]=data.vis[i]
                wheelSliders[i]:SetVisible(data.vis[i])
            end
        end
        if data.text~=lastWheelText then
            lastWheelText=data.text
            wheelStatusLabel:SetText(data.text)
        end
    end,"latest","832 wheelHeight UI")
    local function syncWheelUI()
        local on=R.settings.wheelHeight==true
        local shown=math.clamp(math.floor(tonumber(R.wheelHeightShownCount) or 0),0,maxWheelSliders)
        if not on then shown=0 end
        local text=tostring(R.wheelHeightStatusText or (on and "正在识别当前载具的轮子" or "未开启 · 需在载具上开启（自动识别轮子数量）"))
        local data={text=text,vis={}}
        for i=1,maxWheelSliders do data.vis[i]=on and i<=shown end
        paintWheelUI(data)
    end
    R:every("UI/wheelHeight",0.1,syncWheelUI)
    left=tabs["载具"]:AddLeftGroupbox("水上开")
    toggle(left,"waterDrive","水上开")
    local waterDriveStatusLabel=left:AddLabel("未开启 · 开启后驾驶陆地载具可在水面行驶",true)
    left:AddLabel("开启后驾驶汽车驶上水面时自动托住车轮，可在水面直接行驶；开回岸上自动恢复陆地物理。待命式开关：没上车也保持开启，F8/停止/卸载关闭并清理。船和飞行器不干预；桥或高架在水面上方时不会把车吸到水面。",true)
    local lastWaterDriveText="未开启 · 开启后驾驶陆地载具可在水面行驶"
    R:every("UI/waterDrive",0.15,function()
        local text=tostring(R.waterDriveStatusText or "未开启")
        if text~=lastWaterDriveText then lastWaterDriveText=text;waterDriveStatusLabel:SetText(text) end
    end)
    left=tabs["载具"]:AddLeftGroupbox("不摔车")
    toggle(left,"noFallOff","不摔车")
    local noFallOffStatusLabel=left:AddLabel("未开启 · 开启后摩托碰撞、撞击不再把你甩下车",true)
    left:AddLabel("摩托专用：开启后撞墙、撞车、剧烈减速不再触发游戏原生甩车（[BikeThrow]），不把人抛下摩托、不扣摔车伤害、不因布娃娃强制下车，也不会向服务端发送原生 Thrown 下车请求包。手动按 F 下车、主动高速跳车、死亡、掉出地图、服务端改座位均照常有效；四轮汽车不受影响。待命式开关：没骑摩托也保持开启，上车自动生效，F8/End 自动关闭并还原。",true)
    local lastNoFallOffText="未开启 · 开启后摩托碰撞、撞击不再把你甩下车"
    R:every("UI/noFallOff",0.15,function()
        local text=tostring(R.noFallOffStatusText or "未开启")
        if text~=lastNoFallOffText then lastNoFallOffText=text;pcall(function() noFallOffStatusLabel:SetText(text) end) end
    end)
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
    toggle(right,"autoDrive","自动驶向目标并停车下车")
    dropdown(right,"autoDriveMode","自动驾驶目的地",{"任务 / 撤离 / 巡逻","地图标记","最近加油站"})
    toggle(right,"driftAssist","漂移辅助（自动手刹 + 反打稳定）")
    slider(right,"driftMinSpeed","漂移触发速度（格/秒）",10,80,0)
    right:AddLabel("通过原生 Drive 提示上车；自动驾驶带避障绕行、低速倒车脱困、到点刹停下车，依赖 VirtualInputManager。",true)
    right:AddLabel("地图标记读取 Markers.Waypoint；最近加油站读取 CollectionService FuelPump 标签；漂移辅助仅对原生可漂移车辆生效。",true)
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
    left=tabs["自动化"]:AddLeftGroupbox("装备找回与家庭仓库")
    toggle(left,"gearProtectPickup","自动捡回死亡掉落的自身装备")
    toggle(left,"gearProtectVaultAuto","自家仓库旁自动存非手持装备")
    button(left,"立即投保 / 领取理赔",function()R:gearProtectManualInsure()end)
    button(left,"自动走到保险商人（再按一次停止）",function()R:gearProtectToggleTravel("insurance")end)
    button(left,"去捡掉落装备 / 回死亡点（自动走）",function()R:gearProtectToggleTravel("drop")end)
    button(left,"立即存可存装备进自家仓库",function()R:gearProtectManualVault("store")end)
    button(left,"立即从自家仓库取回装备",function()R:gearProtectManualVault("take")end)
    left:AddLabel("规则说明：死亡掉落由服务器判定，本地改属性挡不住服务器掉装。本功能叠加游戏原生 4 层机制尽量保住：①原生保险投保（Platinum 档死亡直接留身上；低档死后进理赔区自动领回）②自家房产仓库（存进去绝不掉，人在仓库旁才生效）③死亡前快照 + 地上掉落自动拾回 ④重生后自动重穿甲/头/包、拿回原枪（你手动切枪后立即停手不抢控制）。",true)
    left:AddLabel("服务端硬性限制：Mythic 神话装备（如 Supe Slayer）禁止投保且不可存仓库；Session/职业/初始/套装物品不可投保；保额上限分档位 Basic $4000 / Silver $10000 / Gold $25000 / Platinum $40000，理赔格上限 20；保费约为估值 20% 扣现金/银行余额；战斗中（CombatTag）禁止投保与领理赔；掉在地上被他人先捡走的装备无法追回。手动按钮均支持总开关关闭时单独使用。",true)
    right=tabs["自动化"]:AddRightGroupbox("装备保护（防死亡掉落）")
    toggle(right,"gearProtect","装备保护（死亡保装备）")
    toggle(right,"gearProtectInsure","自动投保可保装备（原生保险）")
    slider(right,"gearProtectBudget","单次投保预算上限（$）",0,100000,0)
    dropdown(right,"gearProtectRangeMode","保险/仓库请求范围",{"靠近 NPC/仓库才发","尝试远程请求"})
    toggle(right,"gearProtectCollect","自动领取保险理赔装备")
    toggle(right,"gearProtectReequip","重生后自动重穿护甲/拿回原枪")
    local gearProtectLabel=right:AddLabel("装备保护未开启",true)
    local lastGearProtectText="装备保护未开启"
    R:every("UI/gearProtect",0.2,function()
        local text=tostring(R.gearProtectStatusText or "未开启")
        if text~=lastGearProtectText then lastGearProtectText=text;pcall(function() gearProtectLabel:SetText(text) end) end
    end)
    right=tabs["自动化"]:AddRightGroupbox("商店战利品存包与补给")
    toggle(right,"shopToolStash","自动存战利品进仓库（StashAll）")
    toggle(right,"shopToolSupply","自动商店补给（武器商补弹 + 修甲）")
    toggle(right,"shopToolDoRefill","补给包含补满弹药（Quote → RefillAll）")
    toggle(right,"shopToolDoRepair","补给包含修理护甲（Repair）")
    slider(right,"shopToolRange","商店触发距离（格）",4,16,0)
    slider(right,"shopToolBudget","单次补给预算上限（$）",500,50000,0)
    button(right,"一键存战利品进仓库",function()R:shopToolManualStash()end)
    button(right,"一键补满弹药 + 修甲",function()R:shopToolManualSupply()end)
    local shopToolLabel=right:AddLabel("商店存包/补给未开启",true)
    local lastShopToolText="商店存包/补给未开启"
    R:every("UI/shopTool",0.25,function()
        local text=tostring(R.shopToolStatusText or "未开启")
        if text~=lastShopToolText then lastShopToolText=text;pcall(function() shopToolLabel:SetText(text) end) end
    end)
    right:AddLabel("走原生对话包 Network:Send（与抓包里的 StashAll/Quote/RefillAll/Repair 一致），不打开商店窗口。存进个人 Stash 的战利品死亡不掉落；仓库满会提示剩余未存堆数。补弹与修甲只在武器商（Dealer 类，如 DealerHood / DealerEast）距离内触发，补弹先 Quote 查价，预算与现金足够才扣款；修甲用原生 RepairPrice 核价并跳过满甲/刚修过的甲。两个自动开关支持快捷键且随配置保存，默认关闭；手动按钮不依赖自动开关可直接用。自动模式战斗中/被铐/倒地不发包。",true)
    left=tabs["动画"]:AddLeftGroupbox("动画播放器（本机角色）")
    dropdown(left,"animationName","选择动画",R.animationNames or {"Locomotion/Roblox/Wave"})
    toggle(left,"animationLoop","循环播放")
    slider(left,"animationSpeed","播放速度倍率",0.25,3,2)
    slider(left,"animationFade","淡入时间（秒）",0,1,2)
    dropdown(left,"animationPriority","播放优先级",{"Action4","Action3","Action2","Action","Movement","Idle","Core"})
    toggle(left,"animationLocalOnly","仅本地播放（不向服务器同步）")
    toggle(left,"animationPlay","动画播放")
    toggle(left,"animationPause","动画暂停")
    toggle(left,"fixedAnimation","固定动画")
    slider(left,"animationFixedTime","固定动画时间点（0~100）",0,100,0)
    button(left,"停止全部脚本动画",function()
        if R.settings.animationPlay then R:Set("animationPlay",false) end
        R:stopAllAnimations(0.1)
        library:Notify("已停止全部脚本播放的动画",3)
    end)
    left:AddLabel("“动画播放”开启即播放当前选中动画，关闭即停止；播放速度与淡入滑块实时作用于当前动画。",true)
    left:AddLabel("“动画暂停”停在当前帧。“固定动画”开启后按 0~100 调动画进度并停住（0%=开头，100%=结尾）；关闭后从该位置按播放速度继续。",true)
    left:AddLabel("通过游戏原生 AnimationManager 播放 CustomAnimation 动画库；关闭 / 卸载 / 重生会停止脚本播放的动画。",true)
    left:AddLabel("仅本地播放不向服务器同步；关闭后动画可能对其他玩家可见并受服务器校验。",true)
    right=tabs["动画"]:AddRightGroupbox("自定义动画")
    dropdown(right,"customAnimPreset","选择动画",R.customAnimPresets or {"腰部 Y 轴 +90°","腰部 Y 轴 -90°"})
    toggle(right,"customAnimPlay","动画播放")
    right:AddLabel("两个固定动画：「腰部 Y 轴 +90°」与「腰部 Y 轴 -90°」，开启开关即播放当前选中的一个。",true)
    right:AddLabel("只修改腰部（Waist）的 Y 轴旋转（+90° / -90°），X/Z 轴与其他关节均不改动；播放中切换下拉框立即生效。",true)
    right:AddLabel("关闭开关、「停止全部脚本动画」、重生或卸载时自动停止还原；仅本地角色生效。",true)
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
    left:AddLabel("支持中文名称；读取后恢复所有开关、参数、快捷键与路线。默认配置可读取旧版文件。",true)
    button(left,"重新读取失败模块",function()
        for key,request in pairs(R.requests) do if request.Done and not R.modules[key] then R.requests[key]=nil;R:module(key) end end
    end)
    button(left,"复制诊断",function()
        local encoded=R.Services.Http:JSONEncode(R:Diagnostics())
        if type(setclipboard)=="function" then setclipboard(encoded) else print("[832 Zenth] "..encoded) end
    end)
    right=tabs["设置"]:AddRightGroupbox("控制")
    toggle(right,"showKeybinds","显示 Keybinds 悬浮面板")
    right:AddLabel("Zenth Keybinds 悬浮列表（可拖动）；关闭后隐藏，快捷键默认全部为 None。",true)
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
    R.statusRenderer=InstallStatus(R,{status=statusLabel,job=jobLabel,gun=gunLabel,profile=profileLabel,car=carLabel})
    applyKeybindPanel()
    library:Notify("已加载 · 9 个选项卡 · RightShift 菜单",5)
end

end)()

local Start = (function()
return function(Core, NewScheduler, MakeLibrary, InstallCombat, InstallWorld, InstallMotion, InstallAutomation, InstallSupport, BuildUI, NewUIContext, MakeMeleeSweep, InstallConfiguration, InstallStatus, InstallCharacterControl, InstallAdvanced, environment, InstallMinigames)
    local KEY = "__Place83200528182906Obs"
    -- 允许同体验的多个 Place：主服 83200528182906、困难模式 Pro Servers 108406836722993，以及同 Universe 下的其他子 Place。
    local PLACE_IDS={[83200528182906]=true,[108406836722993]=true}
    local UNIVERSE_ID=10772501568
    if not PLACE_IDS[game.PlaceId] and game.GameId~=UNIVERSE_ID then warn("[832 Zenth] PlaceId 不匹配（"..tostring(game.PlaceId).."），已停止初始化"); return end
    local uiContext=NewUIContext()
    local previous = environment[KEY]
    if type(previous) == "table" and type(previous.Unload) == "function" then
        local ok, message = pcall(previous.Unload, previous)
        if not ok or previous.running or previous.cleanupIncomplete then warn("[832 Zenth] 旧实例未完成卸载：" .. tostring(message)); return end
    end
    local deadline = os.clock()+15
    local Players = game:GetService("Players")
    while (not game:IsLoaded() or not Players.LocalPlayer) and os.clock()<deadline do task.wait(0.1) end
    if not game:IsLoaded() or not Players.LocalPlayer then warn("[832 Zenth] 等待加载超时"); return end
    local R: {[string]: any} = {running=true,version="1.17.25-zenth",focused=true,connections={},nativeTasks={},modules={},requests={},issues={},status={},uiContext=uiContext,MakeMeleeSweep=MakeMeleeSweep,
        controls={},loops={},lastWarning={},ledger=Core.makeLedger(),Core=Core,settings={
            esp=false,espPlayers=true,espNPCs=true,espLoot=true,espVehicles=true,espTasks=true,espAirdrops=true,espPowerBoxes=true,espRange=1400,
            aim=false,silent=false,silentMode="改准星",autoCombat=false,trigger=false,autoScope=false,aimHeld=true,aimPart="头部",fov=160,range=700,smooth=12,
            teamCheck=true,wallCheck=true,autoWall=false,prediction=true,bulletTeleport=false,bulletTeleportMode="枪口贴近",bulletTeleportCloseDist=2,bulletTeleportReach=80,muzzleExtend=false,muzzleExtendDist=2,muzzlePeek=false,muzzlePeekDist=2.5,bulletRay=false,showFov=true,ragebot=false,ragebotPlayers=true,ragebotNPCs=false,ragebotWall=true,ragebotVisibleFirst=true,ragebotLaunchers=false,ragebotStream=false,ragebotRange=700,weaponMods=false,fullAuto=false,rateScale=1,reloadScale=1,recoilScale=1,spreadScale=1,
            wallPreview=false,minDamage=1,speed=false,walkSpeed=32,jump=false,jumpPower=65,bhop=false,
            tk=false,tkAutoGrab=false,tkThrow=false,tkMode="物体优先",laser=false,laserFire=false,vehicle=false,vehicleScale=1.5,vehicleBrake=1.3,vehicleRideHeight=0,wheelHeight=false,waterDrive=false,noFallOff=false,wheelHeight1=0,wheelHeight2=0,wheelHeight3=0,wheelHeight4=0,wheelHeight5=0,wheelHeight6=0,wheelHeight7=0,wheelHeight8=0,wheelHeight9=0,wheelHeight10=0,wheelHeight11=0,wheelHeight12=0,wheelHeight13=0,wheelHeight14=0,wheelHeight15=0,wheelHeight16=0,
            farm=false,farmDistance=35,robbery=false,tasks=false,loot=false,pocket=false,lockpick=false,autoNavigate=false,navMoveMode="原生 Humanoid:Move",
            farmRange=400,interactRange=180,lowHealth=20,autoEquip=false,farmWeapon="",taskId="",taskPreset="不指定",manager=false,routeMode="任务 → 抢劫 → 搜刮 → NPC",routeLoop=true,
            infiniteStamina=false,quickInteract=false,quickHold=0.05,quickSwitch=false,spinSlamLock=false,spinSlamLockRange=120,gearProtect=false,gearProtectInsure=true,gearProtectBudget=20000,gearProtectCollect=true,gearProtectReequip=true,gearProtectPickup=true,gearProtectVaultAuto=false,gearProtectRangeMode="靠近 NPC/仓库才发",howitzerGrab=false,howitzerMode="准星最近",howitzerRange=45,payloadCorridor=false,
            shopToolStash=false,shopToolSupply=false,shopToolDoRefill=true,shopToolDoRepair=true,shopToolRange=10,shopToolBudget=10000,
            profileName="默认",profileChoice="默认",showKeybinds=false,fpsBoost=false,
            animationName="Locomotion/Roblox/Dance 1/1",animationLoop=true,animationSpeed=1,animationFade=0.1,animationPriority="Action4",animationLocalOnly=true,
            animationPlay=false,animationPause=false,fixedAnimation=false,animationFixedTime=0,
            customAnimPreset="腰部 Y 轴 +90°",customAnimPlay=false,
            orientation=false,orientationAngle=0,orientationMode="玩家本地视角",
            -- v1.4 advanced / aggressive additions (default OFF)
            autoRaid=false,autoSerumBox=false,autoPowerBox=false,autoAirdrop=false,autoBank=false,autoDoor=false,autoCuff=false,
            autoEscape=false,autoMugging=false,autoExit=false,advRange=12,lootPriority=false,autoSafes=false,
            lockpickPerfect=false,pocketPerfect=false,testFlags=false,skillNoCooldown=false,
            autoPowers=false,autoCloak=false,autoTrain=false,autoSilk=false,teleportAim=false,skillSilentAim=false,flightUseGear=false,powerRange=80,
            autoThrow=false,autoCombo=false,infiniteAmmo=false,smartTarget=false,
            zeroGunSway=false,weaponDamageScale=1,weaponHeadScale=1,weaponPierce=0,weaponProjectileScale=1,weaponPelletScale=1,weaponRangeScale=1,
            autoVehicle=false,autoDrive=false,autoDriveMode="任务 / 撤离 / 巡逻",driftAssist=false,driftMinSpeed=25,threatPanel=false,threatRange=120,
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
        Gunsmith="Gameplay/Weapons/Gunsmith",Ballistics="Gameplay/Weapons/Ballistics",Bullets="Gameplay/Weapons/Bullets",Inventory="Client/Inventory",MeleeLeap="Client/MeleeLeap",MeleeRules="Gameplay/Combat/Melee",
        AnimationManager="Gameplay/AnimationManager",CustomAnimation="Gameplay/CustomAnimation",
        Network="Networking/Network",
        State="Data/PlayerState",Character="Client/CharacterHandler",Replication="Gameplay/Replication/FullCustomReplication",Stamina="Client/Stamina",StaminaRules="Gameplay/Character/Stamina",TK="Client/Telekinesis",TKRules="Gameplay/Combat/Telekinesis",
        Laser="Client/LaserEyes",LaserRules="Gameplay/Combat/LaserEyes",Drive="Client/Vehicles/Drive",Vehicles="Gameplay/World/Vehicles",VehiclePhysics="Gameplay/World/Vehicles/Physics",Sea="Gameplay/World/Sea",VehicleBody="Client/Vehicles/Body",VehiclePresentation="Client/Vehicles/Presentation",DriveThrown="Client/Vehicles/Thrown",VehicleDamage="Gameplay/World/Vehicles/Damage",
        Tasks="Client/Tasks",TaskDefs="Gameplay/Progression/Tasks",Heist="Client/Heist",HeistRules="Gameplay/World/Heist",
        Loot="Client/Loot",Lock="Client/Lockpick",LockRing="Client/Lockpick/Ring",LockRules="Gameplay/World/Lockpick",
        Pocket="Client/Pickpocket",PocketBar="Client/Pickpocket/Bar",PocketRules="Gameplay/World/Pickpocket",
        PowerBoxRules="Gameplay/World/PowerBox",PowerBoxClient="Client/PowerBox",
        SerumBoxRules="Gameplay/World/SerumBox",SerumBoxClient="Client/SerumBox",
        CuffsRules="Gameplay/Weapons/Cuffs",CuffsClient="Client/Cuffs",
        CloakRules="Gameplay/Combat/Cloak",Powers="Gameplay/Character/Powers",TestFlags="Gameplay/Character/TestFlags",
        ThrowRules="Gameplay/Weapons/Throwables",Properties="Gameplay/World/Properties",
        InventoryRules="Gameplay/Inventory",InsuranceRules="Gameplay/World/Insurance",StorageRules="Gameplay/World/Properties/Storage",PropertiesClient="Client/Properties",ShopsRules="Gameplay/World/Shops",VestRules="Gameplay/Weapons/Vests",DeathState="Client/CharacterHandler/DeathState",
        Markers="Client/Markers",RigDial="Client/Rig/Dial",
        RaidCut="Client/Raids/Cut",RaidTools="Client/Raids/Tools",CutRules="Gameplay/World/Properties/Cut",Localization="Utility/Localization"}
    R.paths=paths
    function R:issue(key,message)
        message=tostring(message)
        self.issues[key]=message
        if self.lastWarning[key]~=message then self.lastWarning[key]=message; warn("[832 Zenth v"..tostring(self.version or "?").."/"..key.."] "..(message:gsub("\n"," ↑ "))) end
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
        error("无法挂载 Zenth 界面")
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
    R.values=type(R.values)=="table" and R.values or {};R.values.silentMode={"改准星","改子弹"};R.values.bulletTeleportMode={"枪口贴近","改包传送"};R.values.orientationMode={"玩家本地视角","自己生物(玩家/NPC)"};R.values.gearProtectRangeMode={"靠近 NPC/仓库才发","尝试远程请求"};R.values.animationPriority={"Action4","Action3","Action2","Action","Movement","Idle","Core"};R.values.howitzerMode={"准星最近","距离最近"}
    R.stopKeys={"aim","silent","autoCombat","trigger","autoWall","weaponMods","fullAuto","bulletTeleport","muzzleExtend","muzzlePeek","bulletRay","ragebot","quickSwitch","spinSlamLock","speed","jump","bhop","tk","laser","vehicle","farm","robbery","tasks","loot","pocket","lockpick","manager","infiniteStamina","quickInteract","autoNavigate","autoCut",
        "autoRaid","autoSerumBox","autoPowerBox","autoAirdrop","autoBank","autoDoor","autoCuff","autoEscape","autoMugging","autoExit",
        "lootPriority","autoSafes","lockpickPerfect","pocketPerfect","testFlags","skillNoCooldown","autoPowers","autoCloak","autoTrain","autoSilk","teleportAim","skillSilentAim","flightUseGear",
        "autoThrow","autoCombo","infiniteAmmo","smartTarget","zeroGunSway","autoVehicle","autoDrive","driftAssist","threatPanel","fpsBoost","animationPlay","animationPause","fixedAnimation","orientation","gearProtect","wheelHeight","waterDrive","noFallOff","shopToolStash","shopToolSupply","howitzerGrab","payloadCorridor"}
    function R:Stop(keepReset)
        local keys=self.stopKeys
        for _,name in ipairs(keys) do self.settings[name]=false end
        if self.settings.vehicleRideHeight then self.settings.vehicleRideHeight=0 end
        if not keepReset and self.cancelReset then self:cancelReset() end
        self.pause=false
        for _,method in ipairs({"releaseInputs","stopBulletRay","stopNavigation","stopMotion","stopWaterDrive","stopNoFallOff","clearMinigames","endPrompt","stopAdvanced","stopSupport","stopMinigames","stopAllAnimations","stopOrientation","stopFpsBoost","stopGearProtection","stopShopTool","restoreSilentBulletHooks","restoreTeleportHooks","restoreCloseDirHooks","stopHowitzerGrab","stopPayloadCorridor"}) do
            if self[method] then
                local ok,message=pcall(self[method],self)
                if not ok then self:issue("stop/"..method,message) end
            end
        end
        for _,group in ipairs({"aim","gun","vehicle","motion","mini","adv","teleport","muzzle","closeDir","ray","silentBullet","quickSwitch","wheelHeight","waterDrive","noFallOff","howitzerGrab","howitzerAim"}) do self.ledger:restore(group) end
        if self.resetNetworkSendChain then pcall(self.resetNetworkSendChain,self) end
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
        self.cleanupIncomplete=self.staminaHook~=nil or self.ledger.Groups.ray~=nil or self.groundDrive~=nil or self.ledger.Groups.teleport~=nil or self.ledger.Groups.quickSwitch~=nil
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
    R:connect(R.Player.CharacterAdded,function() R.target=nil;R:releaseInputs();R:stopNavigation();R:stopMotion();if R.animationReset then pcall(R.animationReset,R) end;if R.stopOrientation then pcall(R.stopOrientation,R) end;R.ledger:restore("gun");R.ledger:restore("quickSwitch");if R.advReset then R:advReset() end end,true)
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
            for name,loop in pairs(R.loops) do
                if now>=loop.At then
                    R:restoreEntryIdentity()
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
                                ["advanced/hud"]=true,["combat/payloadCorridor"]=true,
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
                                    elseif name=="combat/payloadCorridor" then
                                        if R.stopPayloadCorridor then pcall(R.stopPayloadCorridor,R) end
                                    end
                                end)
                                message=message..(okRec and "（已切换到可写容器重试）" or "（切换容器失败）")
                                continue
                            end
                        end
                        for _,flag in ipairs(loop.Flags) do R:off(flag,message,true) end
                        R:issue(name,message)
                        if name:sub(1,7)=="combat/" then pcall(R.releaseInputs,R) end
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
            if R.pendingControls or R.pendingKeybinds then
                local pending=R.pendingControls;R.pendingControls=nil
                local pendingKeybinds=R.pendingKeybinds;R.pendingKeybinds=nil
                R.queue.spawn(function()
                    if pendingKeybinds then
                        local ok,message=pcall(R.applyKeybinds,R,pendingKeybinds)
                        if not ok then R:issue("UI/keybind",message) end
                    end
                    if pending then
                        for name,value in pairs(pending) do
                            -- A newer user edit wins over an older queued paint.
                            if R.controls[name] and R.settings[name]==value then
                                local ok,message=pcall(R.controls[name].SetValue,R.controls[name],value)
                                if not ok then R:issue("UI/control/"..name,message) end
                            end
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
local runtime = Start(Core, NewScheduler, MakeLibrary, InstallCombat, InstallWorld, InstallMotion, InstallAutomation, InstallSupport, BuildUI, NewUIContext, MakeMeleeSweep, InstallConfiguration, InstallStatus, InstallCharacterControl, InstallAdvanced, environment, InstallMinigames)
if runtime and runtime.running then runtime:Run() end
return runtime
