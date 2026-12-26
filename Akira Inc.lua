--[[
    AKIRA INC.
    Scaled minimal executor
]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

pcall(function()
    local old = CoreGui:FindFirstChild("AkiraInc")
    if old then old:Destroy() end
end)

local C = {
    Line = Color3.fromRGB(140, 220, 255),
    Dim = Color3.fromRGB(120, 150, 170),
    Text = Color3.fromRGB(220, 240, 255),
    Gold = Color3.fromRGB(255, 214, 140),
    Ok = Color3.fromRGB(120, 230, 170),
    Bad = Color3.fromRGB(255, 120, 140),
    Fill = Color3.fromRGB(8, 12, 18),
}

local BASE_W, BASE_H = 560, 380
local alive = true

local function Create(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then inst[k] = v end
    end
    if props and props.Parent then inst.Parent = props.Parent end
    return inst
end

local function Tween(obj, goals, t, style)
    local tw = TweenService:Create(
        obj,
        TweenInfo.new(t or 0.22, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        goals
    )
    tw:Play()
    return tw
end

local gui = Create("ScreenGui", {
    Name = "AkiraInc",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    Parent = CoreGui,
})

local root = Create("Frame", {
    Name = "Root",
    BackgroundTransparency = 1,
    Size = UDim2.fromOffset(BASE_W, BASE_H),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Parent = gui,
})

local scaler = Create("UIScale", { Scale = 1, Parent = root })

local function fitScale()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local v = cam.ViewportSize
    if v.X < 2 or v.Y < 2 then return end
    local sx = (v.X * 0.92) / BASE_W
    local sy = (v.Y * 0.88) / BASE_H
    scaler.Scale = math.clamp(math.min(sx, sy), 0.62, 1.35)
end

fitScale()
local camConn
task.defer(function()
    local cam = workspace.CurrentCamera
    if cam then
        camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale)
    end
end)

local notifs = Create("Frame", {
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 0),
    Size = UDim2.fromOffset(280, 400),
    Position = UDim2.new(1, -16, 0, 16),
    Parent = gui,
})
local notifScale = Create("UIScale", { Scale = 1, Parent = notifs })
local function syncNotifScale()
    notifScale.Scale = math.clamp(scaler.Scale, 0.75, 1.2)
end
syncNotifScale()

local function Notify(title, msg, ok)
    local n = Create("Frame", {
        BackgroundColor3 = C.Fill,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 58),
        Position = UDim2.new(1, 40, 0, 0),
        Parent = notifs,
    })
    local stroke = Create("UIStroke", {
        Color = ok and C.Ok or C.Bad,
        Thickness = 1,
        Transparency = 1,
        Parent = n,
    })
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 6),
        Size = UDim2.new(1, -20, 0, 16),
        Font = Enum.Font.Code,
        Text = title,
        TextColor3 = ok and C.Ok or C.Bad,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = n,
    })
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 24),
        Size = UDim2.new(1, -20, 0, 28),
        Font = Enum.Font.Code,
        Text = msg,
        TextColor3 = C.Text,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = n,
    })
    Tween(n, { Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0.25 }, 0.28)
    Tween(stroke, { Transparency = 0.15 }, 0.28)
    task.delay(2.6, function()
        if not n.Parent then return end
        Tween(n, { Position = UDim2.new(1, 24, 0, 0), BackgroundTransparency = 1 }, 0.22)
        Tween(stroke, { Transparency = 1 }, 0.22)
        task.wait(0.24)
        n:Destroy()
    end)
end

local main = Create("Frame", {
    BackgroundColor3 = C.Fill,
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Size = UDim2.fromScale(1, 1),
    ClipsDescendants = true,
    Parent = root,
})
local mainStroke = Create("UIStroke", {
    Color = C.Line,
    Thickness = 1,
    Transparency = 1,
    Parent = main,
})

-- Corner ticks
local function Corner(ax, ay, px, py)
    local f = Create("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(ax, ay),
        Position = UDim2.fromScale(ax, ay),
        Size = UDim2.fromOffset(14, 14),
        ZIndex = 4,
        Parent = main,
    })
    Create("Frame", {
        BackgroundColor3 = C.Line,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.fromScale(0, ay),
        AnchorPoint = Vector2.new(0, ay),
        Parent = f,
    })
    Create("Frame", {
        BackgroundColor3 = C.Line,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.fromScale(ax, 0),
        AnchorPoint = Vector2.new(ax, 0),
        Parent = f,
    })
    f.Position = UDim2.new(ax, px, ay, py)
end
Corner(0, 0, 6, 6)
Corner(1, 0, -6, 6)
Corner(0, 1, 6, -6)
Corner(1, 1, -6, -6)

-- Scanline
local scan = Create("Frame", {
    BackgroundColor3 = C.Line,
    BackgroundTransparency = 0.88,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 18),
    Position = UDim2.new(0, 0, 0, -20),
    ZIndex = 3,
    Parent = main,
})
Create("UIGradient", {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.15),
        NumberSequenceKeypoint.new(1, 1),
    }),
    Rotation = 90,
    Parent = scan,
})

-- Ambient dots
local dots = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 2,
    Parent = main,
})

local titleBar = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 48),
    ZIndex = 5,
    Parent = main,
})

local title = Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 16, 0, 6),
    Size = UDim2.new(1, -150, 0, 22),
    Font = Enum.Font.Code,
    Text = "",
    TextColor3 = C.Line,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 5,
    Parent = titleBar,
})

local caret = Create("Frame", {
    BackgroundColor3 = C.Line,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(8, 2),
    Position = UDim2.fromOffset(16, 26),
    ZIndex = 5,
    Parent = titleBar,
})

local sub = Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 16, 0, 28),
    Size = UDim2.new(1, -150, 0, 14),
    Font = Enum.Font.Code,
    Text = "",
    TextColor3 = C.Dim,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 5,
    Parent = titleBar,
})

local tick = Create("TextLabel", {
    BackgroundTransparency = 1,
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -78, 0, 8),
    Size = UDim2.fromOffset(70, 16),
    Font = Enum.Font.Code,
    Text = "00:00",
    TextColor3 = C.Dim,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Right,
    ZIndex = 5,
    Parent = titleBar,
})

local function MakeBtn(text, x)
    local b = Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(28, 22),
        Position = UDim2.new(1, x, 0, 12),
        Font = Enum.Font.Code,
        Text = text,
        TextColor3 = C.Dim,
        TextSize = 14,
        ZIndex = 6,
        Parent = titleBar,
    })
    b.MouseEnter:Connect(function() Tween(b, { TextColor3 = C.Text }, 0.12) end)
    b.MouseLeave:Connect(function() Tween(b, { TextColor3 = C.Dim }, 0.12) end)
    return b
end

local minBtn = MakeBtn("_", -64)
local closeBtn = MakeBtn("x", -32)

local tabBar = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -32, 0, 26),
    Position = UDim2.new(0, 16, 0, 52),
    ZIndex = 5,
    Parent = main,
})

local function MakeTab(name, x)
    return Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(90, 20),
        Position = UDim2.fromOffset(x, 0),
        Font = Enum.Font.Code,
        Text = name,
        TextColor3 = C.Dim,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
        Parent = tabBar,
    })
end

local mainTab = MakeTab("[ main ]", 0)
local rulesTab = MakeTab("[ rules ]", 100)

local underline = Create("Frame", {
    BackgroundColor3 = C.Line,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(52, 1),
    Position = UDim2.fromOffset(0, 20),
    ZIndex = 5,
    Parent = tabBar,
})

local content = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -32, 1, -90),
    Position = UDim2.new(0, 16, 0, 82),
    ClipsDescendants = true,
    ZIndex = 5,
    Parent = main,
})

local mainPage = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 5,
    Parent = content,
})

local status = Create("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 18),
    Position = UDim2.new(0, 0, 1, -18),
    Font = Enum.Font.Code,
    Text = "> ready",
    TextColor3 = C.Dim,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 5,
    Parent = mainPage,
})

local function Feature(parent, name, desc, y, url)
    local row = Create("Frame", {
        BackgroundColor3 = C.Fill,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 92),
        Position = UDim2.fromOffset(0, y + 10),
        ZIndex = 5,
        Parent = parent,
    })
    local stroke = Create("UIStroke", { Color = C.Line, Thickness = 1, Transparency = 0.7, Parent = row })

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 10),
        Size = UDim2.new(1, -130, 0, 20),
        Font = Enum.Font.Code,
        Text = name,
        TextColor3 = C.Text,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
        Parent = row,
    })
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 34),
        Size = UDim2.new(1, -130, 0, 40),
        Font = Enum.Font.Code,
        Text = desc,
        TextColor3 = C.Dim,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
        Parent = row,
    })

    local btn = Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(96, 28),
        Position = UDim2.new(1, -108, 0.5, -14),
        Font = Enum.Font.Code,
        Text = "[ run ]",
        TextColor3 = C.Line,
        TextSize = 13,
        ZIndex = 6,
        Parent = row,
    })

    row.MouseEnter:Connect(function()
        Tween(row, { BackgroundTransparency = 0.32 }, 0.16)
        Tween(stroke, { Transparency = 0.2 }, 0.16)
    end)
    row.MouseLeave:Connect(function()
        Tween(row, { BackgroundTransparency = 0.55 }, 0.16)
        Tween(stroke, { Transparency = 0.7 }, 0.16)
    end)
    btn.MouseEnter:Connect(function() Tween(btn, { TextColor3 = C.Gold }, 0.12) end)
    btn.MouseLeave:Connect(function()
        if btn.Text == "[ run ]" then Tween(btn, { TextColor3 = C.Line }, 0.12) end
    end)

    local busy = false
    btn.MouseButton1Click:Connect(function()
        if busy then return end
        busy = true
        btn.Text = "[ ... ]"
        Tween(btn, { TextColor3 = C.Gold }, 0.1)
        Tween(status, { TextColor3 = C.Gold }, 0.12)
        status.Text = "> loading " .. name
        task.spawn(function()
            local ok, err = pcall(function()
                local src = game:HttpGet(url)
                if not src or #src < 10 then error("empty response") end
                local fn, loadErr = loadstring(src)
                if not fn then error(loadErr or "compile failed") end
                fn()
            end)
            if ok then
                status.Text = "> " .. name .. " ok"
                Tween(status, { TextColor3 = C.Ok }, 0.12)
                Notify("ok", name .. " executed", true)
                btn.Text = "[ ok ]"
                Tween(btn, { TextColor3 = C.Ok }, 0.1)
            else
                status.Text = "> failed"
                Tween(status, { TextColor3 = C.Bad }, 0.12)
                Notify("err", tostring(err):sub(1, 64), false)
                btn.Text = "[ err ]"
                Tween(btn, { TextColor3 = C.Bad }, 0.1)
            end
            task.wait(1.35)
            btn.Text = "[ run ]"
            Tween(btn, { TextColor3 = C.Line }, 0.15)
            status.Text = "> ready"
            Tween(status, { TextColor3 = C.Dim }, 0.15)
            busy = false
        end)
    end)

    task.delay(0.32 + y * 0.001, function()
        if row.Parent then Tween(row, { Position = UDim2.fromOffset(0, y) }, 0.34) end
    end)
end

Feature(mainPage, "auto-build", "restore authorized saved builds", 0,
    "https://raw.githubusercontent.com/chanorii58-afk/Scripts/refs/heads/main/BuildSaver_3_1%20(1).lua")
Feature(mainPage, "anti-grief", "protect and restore authorized builds", 104,
    "https://raw.githubusercontent.com/chanorii58-afk/Scripts/refs/heads/main/AutoFix%20(16).lua")

local rulesPage = Create("ScrollingFrame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    CanvasSize = UDim2.fromOffset(0, 340),
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = C.Line,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 5,
    Parent = content,
})

local rules = {
    "1. use auto-build only on builds you own or may modify",
    "2. use anti-grief only to protect builds from unauthorized destruction",
    "3. never interfere with other players' creations",
    "4. respect other players and their property",
    "5. do not abuse the tools or use them maliciously",
    "6. use akira inc. responsibly and for constructive purposes",
    "",
    "akira inc. promotes responsible building, protection,",
    "and restoration. use every feature with respect",
    "and integrity.",
}

for i, line in ipairs(rules) do
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(4, (i - 1) * 28),
        Size = UDim2.new(1, -12, 0, 26),
        Font = Enum.Font.Code,
        Text = line,
        TextColor3 = (i >= 8) and C.Dim or C.Text,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
        Parent = rulesPage,
    })
end

local currentTab = "main"
local function SetTab(which)
    if which == currentTab then return end
    currentTab = which
    local onMain = which == "main"
    Tween(mainTab, { TextColor3 = onMain and C.Line or C.Dim }, 0.16)
    Tween(rulesTab, { TextColor3 = onMain and C.Dim or C.Line }, 0.16)
    Tween(underline, {
        Position = UDim2.fromOffset(onMain and 0 or 100, 20),
        Size = UDim2.fromOffset(onMain and 52 or 58, 1),
    }, 0.22)
    local outPage = onMain and rulesPage or mainPage
    local inPage = onMain and mainPage or rulesPage
    Tween(outPage, { Position = UDim2.fromOffset(onMain and 16 or -16, 0) }, 0.12)
    task.delay(0.1, function()
        if currentTab ~= which then return end
        outPage.Visible = false
        outPage.Position = UDim2.fromOffset(0, 0)
        inPage.Visible = true
        inPage.Position = UDim2.fromOffset(onMain and -12 or 12, 0)
        Tween(inPage, { Position = UDim2.fromOffset(0, 0) }, 0.2)
    end)
end

mainTab.MouseButton1Click:Connect(function() SetTab("main") end)
rulesTab.MouseButton1Click:Connect(function() SetTab("rules") end)
mainTab.TextColor3 = C.Line

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        Tween(root, { Size = UDim2.fromOffset(BASE_W, 48) }, 0.26)
        task.delay(0.08, function()
            content.Visible = false
            tabBar.Visible = false
            scan.Visible = false
        end)
    else
        content.Visible = true
        tabBar.Visible = true
        scan.Visible = true
        Tween(root, { Size = UDim2.fromOffset(BASE_W, BASE_H) }, 0.28)
    end
end)

local function shutdown()
    alive = false
    if camConn then camConn:Disconnect() end
    gui:Destroy()
end

closeBtn.MouseButton1Click:Connect(function()
    Tween(main, { BackgroundTransparency = 1 }, 0.18)
    Tween(mainStroke, { Transparency = 1 }, 0.18)
    Tween(scaler, { Scale = scaler.Scale * 0.92 }, 0.18, Enum.EasingStyle.Quad)
    task.wait(0.2)
    shutdown()
end)

local dragging, dragStart, startPos = false, nil, nil
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = root.Position
    end
end)
titleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

Tween(main, { BackgroundTransparency = 0.35 }, 0.35)
Tween(mainStroke, { Transparency = 0.45 }, 0.4)

task.spawn(function()
    local a = "AKIRA INC."
    local b = "the art of protection"
    for i = 1, #a do
        if not title.Parent then return end
        title.Text = string.sub(a, 1, i)
        caret.Position = UDim2.fromOffset(16 + title.TextBounds.X + 2, 26)
        task.wait(0.04)
    end
    task.wait(0.08)
    for i = 1, #b do
        if not sub.Parent then return end
        sub.Text = string.sub(b, 1, i)
        task.wait(0.02)
    end
    while alive and caret.Parent do
        Tween(caret, { BackgroundTransparency = 1 }, 0.28)
        task.wait(0.48)
        if not caret.Parent then return end
        Tween(caret, { BackgroundTransparency = 0 }, 0.28)
        task.wait(0.48)
    end
end)

-- Scan loop
task.spawn(function()
    while alive and scan.Parent do
        scan.Position = UDim2.new(0, 0, 0, -24)
        Tween(scan, { Position = UDim2.new(0, 0, 1, 8) }, 4.6, Enum.EasingStyle.Linear)
        task.wait(5.4)
    end
end)

-- Border breath
task.spawn(function()
    while alive and mainStroke.Parent do
        Tween(mainStroke, { Transparency = 0.22 }, 1.6, Enum.EasingStyle.Sine)
        task.wait(1.7)
        if not mainStroke.Parent then return end
        Tween(mainStroke, { Transparency = 0.55 }, 1.6, Enum.EasingStyle.Sine)
        task.wait(1.7)
    end
end)

-- Clock
task.spawn(function()
    while alive and tick.Parent do
        local t = os.date("*t")
        tick.Text = string.format("%02d:%02d", t.min, t.sec)
        task.wait(1)
    end
end)

-- Dots: at most 6, one Heartbeat, cleaned on close
local active = 0
local acc = 0
local hb = RunService.Heartbeat:Connect(function(dt)
    if not alive then return end
    acc += dt
    if acc < 0.55 or active >= 6 then return end
    acc = 0
    active += 1
    local s = math.random(2, 3)
    local p = Create("Frame", {
        BackgroundColor3 = math.random() > 0.7 and C.Gold or C.Line,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(s, s),
        Position = UDim2.new(math.random(8, 92) / 100, 0, 1, 4),
        ZIndex = 2,
        Parent = dots,
    })
    local dur = 3.2 + math.random() * 2.2
    Tween(p, {
        Position = UDim2.new(p.Position.X.Scale + (math.random(-6, 6) / 100), 0, -0.05, 0),
        BackgroundTransparency = 1,
    }, dur, Enum.EasingStyle.Linear)
    task.delay(dur + 0.05, function()
        if p then p:Destroy() end
        active -= 1
    end)
end)

gui.Destroying:Connect(function()
    alive = false
    if hb then hb:Disconnect() end
    if camConn then camConn:Disconnect() end
end)

scaler:GetPropertyChangedSignal("Scale"):Connect(syncNotifScale)
