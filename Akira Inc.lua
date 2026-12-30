-- This script was obfuscated to look more cooler :D

local AUTO_BUILD = "https://raw.githubusercontent.com/chanorii58-afk/Scripts-2/refs/heads/main/BuildSaver_3_4_0%20(3).lua"
local ANTI_GRIEF = "https://raw.githubusercontent.com/chanorii58-afk/Scripts/refs/heads/main/AutoFix%20(19).lua"
local AUTO_COMMAND = "https://raw.githubusercontent.com/inesantofinaamio-code/Akira-Inc.lua/refs/heads/main/AutoCommand.lua"
local DRUNKEN_GODDESS = "https://raw.githubusercontent.com/chanorii58-afk/Scripts-2/refs/heads/main/DrunkenGoddessReflux%20(7).lua"

local _0x1a,_0x2b,_0x3c=game:GetService("TweenService"),game:GetService("UserInputService"),game:GetService("CoreGui")
pcall(function()local a=_0x3c:FindFirstChild("AkiraInc")if a then a:Destroy()end end)
local _0x4d={_0x5e=Color3.fromRGB(140,220,255),_0x6f=Color3.fromRGB(120,150,170),_0x7g=Color3.fromRGB(220,240,255),_0x8h=Color3.fromRGB(255,214,140),_0x9i=Color3.fromRGB(120,230,170),_0xaj=Color3.fromRGB(255,120,140),_0xbk=Color3.fromRGB(8,12,18)}
local _0xcl,_0xdm=520,420
local _0xen=true
local function _0xfo(_0xgp,_0xhq)local _0xir=Instance.new(_0xgp)for _0xjs,_0xkt in pairs(_0xhq or{})do if _0xjs~="Parent"then _0xir[_0xjs]=_0xkt end end if _0xhq and _0xhq.Parent then _0xir.Parent=_0xhq.Parent end return _0xir end
local function _0xlu(_0xmv,_0xnw,_0xox,_0xpy)local _0xqz=_0x1a:Create(_0xmv,TweenInfo.new(_0xox or.2,_0xpy or Enum.EasingStyle.Quint,Enum.EasingDirection.Out),_0xnw)_0xqz:Play()return _0xqz end
local function _0xra(_0xsb)return _0xsb.UserInputType==Enum.UserInputType.MouseButton1 or _0xsb.UserInputType==Enum.UserInputType.Touch end
local function _0xtc(_0xud)local _0xve=game:HttpGet(_0xud)if not _0xve or#_0xve<10 then error("empty response")end local _0xwf,_0xwg=loadstring(_0xve)if not _0xwf then error(_0xwg or"compile failed")end _0xwf()end
local _0xvh=_0xfo("ScreenGui",{Name="AkiraInc",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=true,Parent=_0x3c})
local _0xwi=_0xfo("Frame",{Name="Root",BackgroundTransparency=1,Size=UDim2.fromOffset(_0xcl,_0xdm),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Parent=_0xvh})
local _0xmj=_0xfo("UIScale",{Scale=1,Parent=_0xwi})
local function _0xnk()local _0xol=workspace.CurrentCamera if not _0xol then return end local _0xpm=_0xol.ViewportSize if _0xpm.X<2 or _0xpm.Y<2 then return end local _0xqn=(_0xpm.X*.94)/_0xcl local _0xro=(_0xpm.Y*.9)/_0xdm _0xmj.Scale=math.clamp(math.min(_0xqn,_0xro),.55,1.25)end
_0xnk()
local _0xsp
task.defer(function()local _0xtq=workspace.CurrentCamera if _0xtq then _0xsp=_0xtq:GetPropertyChangedSignal("ViewportSize"):Connect(_0xnk)end end)
local _0xur=_0xfo("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(1,0),Size=UDim2.fromOffset(260,320),Position=UDim2.new(1,-12,0,12),Parent=_0xvh})
local _0xvs=_0xfo("UIScale",{Scale=1,Parent=_0xur})
local function _0xwt()_0xvs.Scale=math.clamp(_0xmj.Scale,.7,1.15)end
_0xwt()
local function _0xxu(_0xyv,_0xzw,_0xax)local _0xby=_0xfo("Frame",{BackgroundColor3=_0x4d._0xbk,BackgroundTransparency=1,Size=UDim2.new(1,0,0,54),Position=UDim2.new(1,30,0,0),Parent=_0xur})local _0xcz=_0xfo("UIStroke",{Color=_0xax and _0x4d._0x9i or _0x4d._0xaj,Thickness=1,Transparency=1,Parent=_0xby})
_0xfo("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,10,0,6),Size=UDim2.new(1,-16,0,16),Font=Enum.Font.Code,Text=_0xyv,TextColor3=_0xax and _0x4d._0x9i or _0x4d._0xaj,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,Parent=_0xby})
_0xfo("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,10,0,22),Size=UDim2.new(1,-16,0,26),Font=Enum.Font.Code,Text=_0xzw,TextColor3=_0x4d._0x7g,TextSize=12,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,Parent=_0xby})
_0xlu(_0xby,{Position=UDim2.new(0,0,0,0),BackgroundTransparency=.22},.24)_0xlu(_0xcz,{Transparency=.2},.24)
task.delay(2.4,function()if not _0xby.Parent then return end _0xlu(_0xby,{BackgroundTransparency=1},.18)_0xlu(_0xcz,{Transparency=1},.18)task.wait(.2)_0xby:Destroy()end)end
local _0xda=_0xfo("Frame",{BackgroundColor3=_0x4d._0xbk,BackgroundTransparency=1,Size=UDim2.fromScale(1,1),ClipsDescendants=true,Parent=_0xwi})
local _0xeb=_0xfo("UIStroke",{Color=_0x4d._0x5e,Thickness=1,Transparency=1,Parent=_0xda})
local function _0xfc(_0xgd,_0xhe,_0xif,_0xjg)local _0xkh=_0xfo("Frame",{BackgroundTransparency=1,AnchorPoint=Vector2.new(_0xgd,_0xhe),Position=UDim2.new(_0xgd,_0xif,_0xhe,_0xjg),Size=UDim2.fromOffset(12,12),ZIndex=4,Parent=_0xda})
_0xfo("Frame",{BackgroundColor3=_0x4d._0x5e,BorderSizePixel=0,Size=UDim2.new(1,0,0,1),AnchorPoint=Vector2.new(0,_0xhe),Position=UDim2.fromScale(0,_0xhe),Parent=_0xkh})
_0xfo("Frame",{BackgroundColor3=_0x4d._0x5e,BorderSizePixel=0,Size=UDim2.new(0,1,1,0),AnchorPoint=Vector2.new(_0xgd,0),Position=UDim2.fromScale(_0xgd,0),Parent=_0xkh})end
_0xfc(0,0,6,6)_0xfc(1,0,-6,6)_0xfc(0,1,6,-6)_0xfc(1,1,-6,-6)
local _0xli=_0xfo("Frame",{BackgroundColor3=_0x4d._0x5e,BackgroundTransparency=.9,BorderSizePixel=0,Size=UDim2.new(1,0,0,16),Position=UDim2.new(0,0,0,-20),ZIndex=2,Parent=_0xda})
local _0xmj2=_0xfo("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,46),ZIndex=6,Parent=_0xda})
local _0xnk2=_0xfo("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,4),Size=UDim2.new(1,-140,0,22),Font=Enum.Font.Code,Text="",TextColor3=_0x4d._0x5e,TextSize=16,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6,Parent=_0xmj2})
local _0xol2=_0xfo("Frame",{BackgroundColor3=_0x4d._0x5e,BorderSizePixel=0,Size=UDim2.fromOffset(8,2),Position=UDim2.fromOffset(14,24),ZIndex=6,Parent=_0xmj2})
local _0xpm2=_0xfo("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,14,0,26),Size=UDim2.new(1,-140,0,14),Font=Enum.Font.Code,Text="",TextColor3=_0x4d._0x6f,TextSize=11,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6,Parent=_0xmj2})
local function _0xqn2(_0xro2,_0xsp2)local _0xtq2=_0xfo("TextButton",{BackgroundTransparency=1,Size=UDim2.fromOffset(36,32),Position=UDim2.new(1,_0xsp2,0,7),Font=Enum.Font.Code,Text=_0xro2,TextColor3=_0x4d._0x6f,TextSize=16,ZIndex=7,Parent=_0xmj2})
_0xtq2.MouseEnter:Connect(function()_0xlu(_0xtq2,{TextColor3=_0x4d._0x7g},.1)end)_0xtq2.MouseLeave:Connect(function()_0xlu(_0xtq2,{TextColor3=_0x4d._0x6f},.1)end)return _0xtq2 end
local _0xur2=_0xqn2("_",-78)local _0xvs2=_0xqn2("x",-40)
local _0xwt2=_0xfo("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,-24,0,28),Position=UDim2.new(0,12,0,50),ZIndex=6,Parent=_0xda})
local function _0xxu2(_0xyv2,_0xzw2)return _0xfo("TextButton",{BackgroundTransparency=1,Size=UDim2.fromOffset(110,26),Position=UDim2.fromOffset(_0xzw2,0),Font=Enum.Font.Code,Text=_0xyv2,TextColor3=_0x4d._0x6f,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6,Parent=_0xwt2})end
local _0xax2=_0xxu2("[ main ]",0)local _0xby2=_0xxu2("[ rules ]",112)
local _0xcz2=_0xfo("Frame",{BackgroundColor3=_0x4d._0x5e,BorderSizePixel=0,Size=UDim2.fromOffset(52,1),Position=UDim2.fromOffset(0,22),ZIndex=6,Parent=_0xwt2})
local _0xda2=_0xfo("Frame",{BackgroundTransparency=1,Size=UDim2.new(1,-24,1,-88),Position=UDim2.new(0,12,0,80),ZIndex=5,Parent=_0xda})
local _0xeb2=_0xfo("ScrollingFrame",{BackgroundTransparency=1,Size=UDim2.new(1,0,1,-22),CanvasSize=UDim2.fromOffset(0,0),ScrollBarThickness=3,ScrollBarImageColor3=_0x4d._0x5e,BorderSizePixel=0,AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollingDirection=Enum.ScrollingDirection.Y,ElasticBehavior=Enum.ElasticBehavior.Never,ZIndex=5,Parent=_0xda2})
_0xfo("UIListLayout",{Padding=UDim.new(0,8),SortOrder=Enum.SortOrder.LayoutOrder,Parent=_0xeb2})
_0xfo("UIPadding",{PaddingRight=UDim.new(0,6),Parent=_0xeb2})
local _0xfc2=_0xfo("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,0,0,18),Position=UDim2.new(0,0,1,-18),Font=Enum.Font.Code,Text="> ready",TextColor3=_0x4d._0x6f,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=6,Parent=_0xda2})
local function _0xgd2(_0xhe2,_0xif2,_0xjg2,_0xkh2)local _0xli2=_0xfo("Frame",{BackgroundColor3=_0x4d._0xbk,BackgroundTransparency=.5,Size=UDim2.new(1,0,0,78),LayoutOrder=_0xhe2,ZIndex=5,Parent=_0xeb2})
local _0xmj3=_0xfo("UIStroke",{Color=_0x4d._0x5e,Thickness=1,Transparency=.65,Parent=_0xli2})
_0xfo("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,12,0,10),Size=UDim2.new(1,-120,0,20),Font=Enum.Font.Code,Text=_0xif2,TextColor3=_0x4d._0x7g,TextSize=15,TextXAlignment=Enum.TextXAlignment.Left,TextTruncate=Enum.TextTruncate.AtEnd,ZIndex=5,Parent=_0xli2})
_0xfo("TextLabel",{BackgroundTransparency=1,Position=UDim2.new(0,12,0,32),Size=UDim2.new(1,-120,0,36),Font=Enum.Font.Code,Text=_0xjg2,TextColor3=_0x4d._0x6f,TextSize=12,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=5,Parent=_0xli2})
local _0xnk3=_0xfo("TextButton",{BackgroundTransparency=1,Size=UDim2.fromOffset(92,36),Position=UDim2.new(1,-102,.5,-18),Font=Enum.Font.Code,Text="[ run ]",TextColor3=_0x4d._0x5e,TextSize=14,ZIndex=6,Parent=_0xli2})
_0xnk3.MouseEnter:Connect(function()_0xlu(_0xnk3,{TextColor3=_0x4d._0x8h},.1)end)
_0xnk3.MouseLeave:Connect(function()if _0xnk3.Text=="[ run ]"then _0xlu(_0xnk3,{TextColor3=_0x4d._0x5e},.1)end end)
_0xli2.MouseEnter:Connect(function()_0xlu(_0xmj3,{Transparency=.25},.12)end)
_0xli2.MouseLeave:Connect(function()_0xlu(_0xmj3,{Transparency=.65},.12)end)
local _0xol3=false
_0xnk3.MouseButton1Click:Connect(function()if _0xol3 then return end _0xol3=true _0xnk3.Text="[ ... ]"_0xlu(_0xnk3,{TextColor3=_0x4d._0x8h},.08)_0xfc2.Text="> loading ".._0xif2 _0xfc2.TextColor3=_0x4d._0x8h
task.spawn(function()local _0xpm3,_0xqn3=pcall(_0xtc,_0xkh2)if _0xpm3 then _0xfc2.Text="> ".._0xif2.." ok"_0xfc2.TextColor3=_0x4d._0x9i _0xxu("ok",_0xif2.." executed",true)_0xnk3.Text="[ ok ]"_0xnk3.TextColor3=_0x4d._0x9i else _0xfc2.Text="> failed"_0xfc2.TextColor3=_0x4d._0xaj _0xxu("err",tostring(_0xqn3):sub(1,60),false)_0xnk3.Text="[ err ]"_0xnk3.TextColor3=_0x4d._0xaj end
task.wait(1.2)if _0xnk3.Parent then _0xnk3.Text="[ run ]"_0xnk3.TextColor3=_0x4d._0x5e end _0xfc2.Text="> ready"_0xfc2.TextColor3=_0x4d._0x6f _0xol3=false end)end)end
_0xgd2(1,"auto-build","restore authorized saved builds",AUTO_BUILD)
_0xgd2(2,"anti-grief","protect and restore authorized builds",ANTI_GRIEF)
_0xgd2(3,"auto command block","run the auto command script",AUTO_COMMAND)
_0xgd2(4,"drunken goddess reflux","run the reflux script",DRUNKEN_GODDESS)
local _0xro3=_0xfo("ScrollingFrame",{BackgroundTransparency=1,Size=UDim2.fromScale(1,1),CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ScrollBarImageColor3=_0x4d._0x5e,BorderSizePixel=0,Visible=false,ZIndex=5,Parent=_0xda2})
local _0xsp3={"1. use auto-build only on builds you own or may modify","2. use anti-grief only to protect builds from unauthorized destruction","3. never interfere with other players' creations","4. respect other players and their property","5. do not abuse the tools or use them maliciously","6. use akira inc. responsibly and for constructive purposes","","akira inc. promotes responsible building, protection,","and restoration. use every feature with respect","and integrity."}
for _0xtq3,_0xur3 in ipairs(_0xsp3)do _0xfo("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,-8,0,28),Position=UDim2.fromOffset(2,(_0xtq3-1)*28),Font=Enum.Font.Code,Text=_0xur3,TextColor3=(_0xtq3>=8)and _0x4d._0x6f or _0x4d._0x7g,TextSize=13,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=5,Parent=_0xro3})end
local _0xvs3="main"
local function _0xwt3(_0xxu3)if _0xxu3==_0xvs3 then return end _0xvs3=_0xxu3 local _0xyv3=_0xxu3=="main"
_0xlu(_0xax2,{TextColor3=_0xyv3 and _0x4d._0x5e or _0x4d._0x6f},.14)
_0xlu(_0xby2,{TextColor3=_0xyv3 and _0x4d._0x6f or _0x4d._0x5e},.14)
_0xlu(_0xcz2,{Position=UDim2.fromOffset(_0xyv3 and 0 or 112,22),Size=UDim2.fromOffset(_0xyv3 and 52 or 58,1)},.18)
_0xeb2.Visible=_0xyv3 _0xfc2.Visible=_0xyv3 _0xro3.Visible=not _0xyv3 end
_0xax2.MouseButton1Click:Connect(function()_0xwt3("main")end)
_0xby2.MouseButton1Click:Connect(function()_0xwt3("rules")end)
_0xax2.TextColor3=_0x4d._0x5e
local _0xzw3=false
_0xur2.MouseButton1Click:Connect(function()_0xzw3=not _0xzw3 if _0xzw3 then _0xlu(_0xwi,{Size=UDim2.fromOffset(_0xcl,46)},.22)_0xda2.Visible=false _0xwt2.Visible=false _0xli.Visible=false else _0xda2.Visible=true _0xwt2.Visible=true _0xli.Visible=true _0xlu(_0xwi,{Size=UDim2.fromOffset(_0xcl,_0xdm)},.24)end end)
local function _0xax4()_0xen=false if _0xsp then _0xsp:Disconnect()end _0xvh:Destroy()end
_0xvs2.MouseButton1Click:Connect(function()_0xlu(_0xda,{BackgroundTransparency=1},.16)_0xlu(_0xeb,{Transparency=1},.16)task.wait(.18)_0xax4()end)
local _0xby4,_0xcz4,_0xda4=false,nil,nil
_0xmj2.InputBegan:Connect(function(_0xeb4)if _0xra(_0xeb4)then _0xby4=true _0xcz4=_0xeb4.Position _0xda4=_0xwi.Position end end)
_0xmj2.InputEnded:Connect(function(_0xfc4)if _0xra(_0xfc4)then _0xby4=false end end)
_0x2b.InputChanged:Connect(function(_0xgd4)if not _0xby4 then return end if _0xgd4.UserInputType~=Enum.UserInputType.MouseMovement and _0xgd4.UserInputType~=Enum.UserInputType.Touch then return end local _0xhe4=_0xgd4.Position-_0xcz4 _0xwi.Position=UDim2.new(_0xda4.X.Scale,_0xda4.X.Offset+_0xhe4.X,_0xda4.Y.Scale,_0xda4.Y.Offset+_0xhe4.Y)end)
_0x2b.InputEnded:Connect(function(_0xif4)if _0xra(_0xif4)then _0xby4=false end end)
_0xlu(_0xda,{BackgroundTransparency=.32},.3)_0xlu(_0xeb,{Transparency=.4},.35)
task.spawn(function()local _0xjg4,_0xkh4="AKIRA INC.","the art of protection"for _0xli4=1,#_0xjg4 do if not _0xen or not _0xnk2.Parent then return end _0xnk2.Text=string.sub(_0xjg4,1,_0xli4)_0xol2.Position=UDim2.fromOffset(14+_0xnk2.TextBounds.X+2,24)task.wait(.035)end for _0xmj4=1,#_0xkh4 do if not _0xen or not _0xpm2.Parent then return end _0xpm2.Text=string.sub(_0xkh4,1,_0xmj4)task.wait(.018)end while _0xen and _0xol2.Parent do _0xol2.BackgroundTransparency=1 task.wait(.45)if not _0xol2.Parent then return end _0xol2.BackgroundTransparency=0 task.wait(.45)end end)
task.spawn(function()while _0xen and _0xli.Parent do _0xli.Position=UDim2.new(0,0,0,-20)_0xlu(_0xli,{Position=UDim2.new(0,0,1,6)},6.5,Enum.EasingStyle.Linear)task.wait(7.2)end end)
task.spawn(function()while _0xen and _0xeb.Parent do _0xlu(_0xeb,{Transparency=.25},2.2,Enum.EasingStyle.Sine)task.wait(2.3)if not _0xeb.Parent then return end _0xlu(_0xeb,{Transparency=.55},2.2,Enum.EasingStyle.Sine)task.wait(2.3)end end)
task.spawn(function()local _0xnk4=0 while _0xen and _0xda.Parent do task.wait(1.1)if _0xnk4>=3 or _0xzw3 then continue end _0xnk4+=1 local _0xol4=_0xfo("Frame",{BackgroundColor3=_0x4d._0x5e,BackgroundTransparency=.4,BorderSizePixel=0,Size=UDim2.fromOffset(2,2),Position=UDim2.new(math.random(10,90)/100,0,1,2),ZIndex=2,Parent=_0xda})local _0xpm4=4 _0xlu(_0xol4,{Position=UDim2.new(_0xol4.Position.X.Scale,0,-.04,0),BackgroundTransparency=1},_0xpm4,Enum.EasingStyle.Linear)task.delay(_0xpm4+.05,function()if _0xol4 then _0xol4:Destroy()end _0xnk4-=1 end)end end)
_0xvh.Destroying:Connect(function()_0xen=false if _0xsp then _0xsp:Disconnect()end end)
_0xmj:GetPropertyChangedSignal("Scale"):Connect(_0xwt)
