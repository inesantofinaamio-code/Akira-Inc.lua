--[[
    AKIRA INC.
    mobile + pc
]]

-- scripts
local AUTO_BUILD = "https://raw.githubusercontent.com/chanorii58-afk/Scripts/refs/heads/main/BuildSaver_3_4_0%20(1).lua"
local ANTI_GRIEF = "https://raw.githubusercontent.com/chanorii58-afk/Scripts/refs/heads/main/AutoFix%20(16).lua"
local AUTO_COMMAND = "https://raw.githubusercontent.com/inesantofinaamio-code/Akira-Inc.lua/refs/heads/main/AutoCommand.lua"
local DRUNKEN_GODDESS = "https://raw.githubusercontent.com/chanorii58-afk/Scripts-that-are-under-testing/refs/heads/main/DrunkenGoddessReflux%20(4).lua"

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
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

local BASE_W, BASE_H = 520, 420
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
        TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
        goals
    )
    tw:Play()
    return tw
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function runUrl(url)
    local src = game:HttpGet(url)
    if not src or #src < 10 then error("empty response") end
    local fn, loadErr = loadstring(src)
    if not fn then error(loadErr or "compile failed") end
    fn()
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
    local sx = (v.X * 0.94) / BASE_W
    local sy = (v.Y * 0.9) / BASE_H
    scaler.Scale = math.clamp(math.min(sx, sy), 0.55, 1.25)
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
    Size = UDim2.fromOffset(260, 320),
    Position = UDim2.new(1, -12, 0, 12),
    Parent = gui,
})
local notifScale = Create("UIScale", { Scale = 1, Parent = notifs })
local function syncNotif()
    notifScale.Scale = math.clamp(scaler.Scale, 0.7, 1.15)
end
syncNotif()

local function Notify(title, msg, ok)
    local n = Create("Frame", {
        BackgroundColor3 = C.Fill,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 54),
        Position = UDim2.new(1, 30, 0, 0),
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
        Size = UDim2.new(1, -16, 0, 16),
        Font = Enum.Font.Code,
        Text = title,
        TextColor3 = ok and C.Ok or C.Bad,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = n,
    })
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 22),
        Size = UDim2.new(1, -16, 0, 26),
        Font = Enum.Font.Code,
        Text = msg,
        TextColor3 = C.Text,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = n,
    })
    Tween(n, { Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0.22 }, 0.24)
    Tween(stroke, { Transparency = 0.2 }, 0.24)
    task.delay(2.4, function()
        if not n.Parent then return end
        Tween(n, { BackgroundTransparency = 1 }, 0.18)
        Tween(stroke, { Transparency = 1 }, 0.18)
        task.wait(0.2)
        n:Destroy()
    end)
end

local main = Create("Frame", {
    BackgroundColor3 = C.Fill,
    BackgroundTransparency = 1,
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

local function Corner(ax, ay, ox, oy)
    local f = Create("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(ax, ay),
        Position = UDim2.new(ax, ox, ay, oy),
        Size = UDim2.fromOffset(12, 12),
        ZIndex = 4,
        Parent = main,
    })
    Create("Frame", {
        BackgroundColor3 = C.Line,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 1),
        AnchorPoint = Vector2.new(0, ay),
        Position = UDim2.fromScale(0, ay),
        Parent = f,
    })
    Create("Frame", {
        BackgroundColor3 = C.Line,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 1, 1, 0),
        AnchorPoint = Vector2.new(ax, 0),
        Position = UDim2.fromScale(ax, 0),
        Parent = f,
    })
end
Corner(0, 0, 6, 6)
Corner(1, 0, -6, 6)
Corner(0, 1, 6, -6)
Corner(1, 1, -6, -6)

local scan = Create("Frame", {
    BackgroundColor3 = C.Line,
    BackgroundTransparency = 0.9,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 16),
    Position = UDim2.new(0, 0, 0, -20),
    ZIndex = 2,
    Parent = main,
})

local titleBar = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 46),
    ZIndex = 6,
    Parent = main,
})

local title = Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 14, 0, 4),
    Size = UDim2.new(1, -140, 0, 22),
    Font = Enum.Font.Code,
    Text = "",
    TextColor3 = C.Line,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 6,
    Parent = titleBar,
})
local caret = Create("Frame", {
    BackgroundColor3 = C.Line,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(8, 2),
    Position = UDim2.fromOffset(14, 24),
    ZIndex = 6,
    Parent = titleBar,
})
local sub = Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 14, 0, 26),
    Size = UDim2.new(1, -140, 0, 14),
    Font = Enum.Font.Code,
    Text = "",
    TextColor3 = C.Dim,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 6,
    Parent = titleBar,
})

local function MakeBtn(text, x)
    local b = Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(36, 32),
        Position = UDim2.new(1, x, 0, 7),
        Font = Enum.Font.Code,
        Text = text,
        TextColor3 = C.Dim,
        TextSize = 16,
        ZIndex = 7,
        Parent = titleBar,
    })
    b.MouseEnter:Connect(function() Tween(b, { TextColor3 = C.Text }, 0.1) end)
    b.MouseLeave:Connect(function() Tween(b, { TextColor3 = C.Dim }, 0.1) end)
    return b
end
local minBtn = MakeBtn("_", -78)
local closeBtn = MakeBtn("x", -40)

local tabBar = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -24, 0, 28),
    Position = UDim2.new(0, 12, 0, 50),
    ZIndex = 6,
    Parent = main,
})
local function MakeTab(name, x)
    return Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(110, 26),
        Position = UDim2.fromOffset(x, 0),
        Font = Enum.Font.Code,
        Text = name,
        TextColor3 = C.Dim,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
        Parent = tabBar,
    })
end
local mainTab = MakeTab("[ main ]", 0)
local rulesTab = MakeTab("[ rules ]", 112)
local underline = Create("Frame", {
    BackgroundColor3 = C.Line,
    BorderSizePixel = 0,
    Size = UDim2.fromOffset(52, 1),
    Position = UDim2.fromOffset(0, 22),
    ZIndex = 6,
    Parent = tabBar,
})

local content = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -24, 1, -88),
    Position = UDim2.new(0, 12, 0, 80),
    ZIndex = 5,
    Parent = main,
})

local list = Create("ScrollingFrame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, -22),
    CanvasSize = UDim2.fromOffset(0, 0),
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.Line,
    BorderSizePixel = 0,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollingDirection = Enum.ScrollingDirection.Y,
    ElasticBehavior = Enum.ElasticBehavior.Never,
    ZIndex = 5,
    Parent = content,
})
Create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
    Parent = list,
})
Create("UIPadding", {
    PaddingRight = UDim.new(0, 6),
    Parent = list,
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
    ZIndex = 6,
    Parent = content,
})

local function Feature(order, name, desc, url)
    local row = Create("Frame", {
        BackgroundColor3 = C.Fill,
        BackgroundTransparency = 0.5,
        Size = UDim2.new(1, 0, 0, 78),
        LayoutOrder = order,
        ZIndex = 5,
        Parent = list,
    })
    local stroke = Create("UIStroke", { Color = C.Line, Thickness = 1, Transparency = 0.65, Parent = row })

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 10),
        Size = UDim2.new(1, -120, 0, 20),
        Font = Enum.Font.Code,
        Text = name,
        TextColor3 = C.Text,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 5,
        Parent = row,
    })
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 32),
        Size = UDim2.new(1, -120, 0, 36),
        Font = Enum.Font.Code,
        Text = desc,
        TextColor3 = C.Dim,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 5,
        Parent = row,
    })

    local btn = Create("TextButton", {
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(92, 36),
        Position = UDim2.new(1, -102, 0.5, -18),
        Font = Enum.Font.Code,
        Text = "[ run ]",
        TextColor3 = C.Line,
        TextSize = 14,
        ZIndex = 6,
        Parent = row,
    })

    btn.MouseEnter:Connect(function() Tween(btn, { TextColor3 = C.Gold }, 0.1) end)
    btn.MouseLeave:Connect(function()
        if btn.Text == "[ run ]" then Tween(btn, { TextColor3 = C.Line }, 0.1) end
    end)
    row.MouseEnter:Connect(function()
        Tween(stroke, { Transparency = 0.25 }, 0.12)
    end)
    row.MouseLeave:Connect(function()
        Tween(stroke, { Transparency = 0.65 }, 0.12)
    end)

    local busy = false
    btn.MouseButton1Click:Connect(function()
        if busy then return end
        busy = true
        btn.Text = "[ ... ]"
        Tween(btn, { TextColor3 = C.Gold }, 0.08)
        status.Text = "> loading " .. name
        status.TextColor3 = C.Gold
        task.spawn(function()
            local ok, err = pcall(runUrl, url)
            if ok then
                status.Text = "> " .. name .. " ok"
                status.TextColor3 = C.Ok
                Notify("ok", name .. " executed", true)
                btn.Text = "[ ok ]"
                btn.TextColor3 = C.Ok
            else
                status.Text = "> failed"
                status.TextColor3 = C.Bad
                Notify("err", tostring(err):sub(1, 60), false)
                btn.Text = "[ err ]"
                btn.TextColor3 = C.Bad
            end
            task.wait(1.2)
            if btn.Parent then
                btn.Text = "[ run ]"
                btn.TextColor3 = C.Line
            end
            status.Text = "> ready"
            status.TextColor3 = C.Dim
            busy = false
        end)
    end)
end

Feature(1, "auto-build", "restore authorized saved builds", AUTO_BUILD)
Feature(2, "anti-grief", "protect and restore authorized builds", ANTI_GRIEF)
Feature(3, "auto command block", "run the auto command script", AUTO_COMMAND)
Feature(4, "drunken goddess reflux", "run the reflux script", DRUNKEN_GODDESS)

local rulesPage = Create("ScrollingFrame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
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
        Size = UDim2.new(1, -8, 0, 28),
        Position = UDim2.fromOffset(2, (i - 1) * 28),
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

local current = "main"
local function SetTab(which)
    if which == current then return end
    current = which
    local onMain = which == "main"
    Tween(mainTab, { TextColor3 = onMain and C.Line or C.Dim }, 0.14)
    Tween(rulesTab, { TextColor3 = onMain and C.Dim or C.Line }, 0.14)
    Tween(underline, {
        Position = UDim2.fromOffset(onMain and 0 or 112, 22),
        Size = UDim2.fromOffset(onMain and 52 or 58, 1),
    }, 0.18)
    list.Visible = onMain
    status.Visible = onMain
    rulesPage.Visible = not onMain
end
mainTab.MouseButton1Click:Connect(function() SetTab("main") end)
rulesTab.MouseButton1Click:Connect(function() SetTab("rules") end)
mainTab.TextColor3 = C.Line

local minimized = false
minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        Tween(root, { Size = UDim2.fromOffset(BASE_W, 46) }, 0.22)
        content.Visible = false
        tabBar.Visible = false
        scan.Visible = false
    else
        content.Visible = true
        tabBar.Visible = true
        scan.Visible = true
        Tween(root, { Size = UDim2.fromOffset(BASE_W, BASE_H) }, 0.24)
    end
end)

local function shutdown()
    alive = false
    if camConn then camConn:Disconnect() end
    gui:Destroy()
end

closeBtn.MouseButton1Click:Connect(function()
    Tween(main, { BackgroundTransparency = 1 }, 0.16)
    Tween(mainStroke, { Transparency = 1 }, 0.16)
    task.wait(0.18)
    shutdown()
end)

local dragging, dragStart, startPos = false, nil, nil
titleBar.InputBegan:Connect(function(input)
    if isPress(input) then
        dragging = true
        dragStart = input.Position
        startPos = root.Position
    end
end)
titleBar.InputEnded:Connect(function(input)
    if isPress(input) then dragging = false end
end)
UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
        return
    end
    local d = input.Position - dragStart
    root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
end)
UserInputService.InputEnded:Connect(function(input)
    if isPress(input) then dragging = false end
end)

Tween(main, { BackgroundTransparency = 0.32 }, 0.3)
Tween(mainStroke, { Transparency = 0.4 }, 0.35)

task.spawn(function()
    local a, b = "AKIRA INC.", "the art of protection"
    for i = 1, #a do
        if not alive or not title.Parent then return end
        title.Text = string.sub(a, 1, i)
        caret.Position = UDim2.fromOffset(14 + title.TextBounds.X + 2, 24)
        task.wait(0.035)
    end
    for i = 1, #b do
        if not alive or not sub.Parent then return end
        sub.Text = string.sub(b, 1, i)
        task.wait(0.018)
    end
    while alive and caret.Parent do
        caret.BackgroundTransparency = 1
        task.wait(0.45)
        if not caret.Parent then return end
        caret.BackgroundTransparency = 0
        task.wait(0.45)
    end
end)

task.spawn(function()
    while alive and scan.Parent do
        scan.Position = UDim2.new(0, 0, 0, -20)
        Tween(scan, { Position = UDim2.new(0, 0, 1, 6) }, 6.5, Enum.EasingStyle.Linear)
        task.wait(7.2)
    end
end)

task.spawn(function()
    while alive and mainStroke.Parent do
        Tween(mainStroke, { Transparency = 0.25 }, 2.2, Enum.EasingStyle.Sine)
        task.wait(2.3)
        if not mainStroke.Parent then return end
        Tween(mainStroke, { Transparency = 0.55 }, 2.2, Enum.EasingStyle.Sine)
        task.wait(2.3)
    end
end)

task.spawn(function()
    local n = 0
    while alive and main.Parent do
        task.wait(1.1)
        if n >= 3 or minimized then continue end
        n += 1
        local p = Create("Frame", {
            BackgroundColor3 = C.Line,
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            Size = UDim2.fromOffset(2, 2),
            Position = UDim2.new(math.random(10, 90) / 100, 0, 1, 2),
            ZIndex = 2,
            Parent = main,
        })
        local dur = 4
        Tween(p, {
            Position = UDim2.new(p.Position.X.Scale, 0, -0.04, 0),
            BackgroundTransparency = 1,
        }, dur, Enum.EasingStyle.Linear)
        task.delay(dur + 0.05, function()
            if p then p:Destroy() end
            n -= 1
        end)
    end
end)

gui.Destroying:Connect(function()
    alive = false
    if camConn then camConn:Disconnect() end
end)
scaler:GetPropertyChangedSignal("Scale"):Connect(syncNotif)
