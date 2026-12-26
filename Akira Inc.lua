--[[
    AKIRA INC.
    Magical Executor GUI
    "THE ART OF PROTECTION"
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Cleanup any previous instance
pcall(function()
    local old = CoreGui:FindFirstChild("AkiraInc")
    if old then old:Destroy() end
end)

-- Color Palette (matching reference)
local C = {
    BG          = Color3.fromHex("#1A0F28"),
    Panel       = Color3.fromHex("#241538"),
    Card        = Color3.fromHex("#2C1A45"),
    Primary     = Color3.fromHex("#9B5CFF"),
    Lavender    = Color3.fromHex("#C9A0FF"),
    Gold        = Color3.fromHex("#FFD98A"),
    GoldDark    = Color3.fromHex("#E8B86D"),
    Text        = Color3.fromHex("#F4EDFF"),
    TextDim     = Color3.fromHex("#A890C8"),
    Success     = Color3.fromHex("#7DFFB2"),
    Error       = Color3.fromHex("#FF7A9A"),
    Stroke      = Color3.fromHex("#6B3FA0"),
}

local function Create(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            inst[k] = v
        end
    end
    if props and props.Parent then
        inst.Parent = props.Parent
    end
    return inst
end

local function Tween(obj, goals, time, style, dir)
    local tw = TweenService:Create(obj, TweenInfo.new(time or 0.22, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), goals)
    tw:Play()
    return tw
end

-- ScreenGui
local ScreenGui = Create("ScreenGui", {
    Name = "AkiraInc",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    Parent = CoreGui,
})

-- Notification system
local NotifHolder = Create("Frame", {
    Name = "Notifs",
    BackgroundTransparency = 1,
    Size = UDim2.new(0, 300, 1, 0),
    Position = UDim2.new(1, -320, 0, 16),
    Parent = ScreenGui,
})

local function Notify(title, msg, success)
    local n = Create("Frame", {
        BackgroundColor3 = C.Panel,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        ClipsDescendants = true,
        Parent = NotifHolder,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = n})
    Create("UIStroke", {
        Color = success and C.Success or C.Error,
        Thickness = 1.4,
        Transparency = 0.35,
        Parent = n,
    })

    Create("Frame", {
        BackgroundColor3 = success and C.Success or C.Error,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 4, 1, 0),
        Parent = n,
    })

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 16, 0, 8),
        Size = UDim2.new(1, -24, 0, 18),
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = success and C.Success or C.Error,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = n,
    })

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 16, 0, 28),
        Size = UDim2.new(1, -24, 0, 32),
        Font = Enum.Font.Gotham,
        Text = msg,
        TextColor3 = C.Text,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = n,
    })

    Tween(n, {Size = UDim2.new(1, 0, 0, 68)}, 0.3)
    task.delay(3.2, function()
        Tween(n, {Size = UDim2.new(1, 0, 0, 0)}, 0.25)
        task.wait(0.3)
        n:Destroy()
    end)
end

-- Main Window
local Main = Create("Frame", {
    Name = "Main",
    BackgroundColor3 = C.BG,
    BorderSizePixel = 0,
    Size = UDim2.new(0, 680, 0, 460),
    Position = UDim2.new(0.5, -340, 0.5, -230),
    Parent = ScreenGui,
})
Create("UICorner", {CornerRadius = UDim.new(0, 18), Parent = Main})
Create("UIStroke", {
    Color = C.Primary,
    Thickness = 1.6,
    Transparency = 0.4,
    Parent = Main,
})

-- Soft outer glow
local Glow = Create("ImageLabel", {
    BackgroundTransparency = 1,
    Image = "rbxassetid://5028857084",
    ImageColor3 = Color3.fromHex("#5A2D9E"),
    ImageTransparency = 0.75,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(24, 24, 276, 276),
    Size = UDim2.new(1, 70, 1, 70),
    Position = UDim2.new(0, -35, 0, -35),
    ZIndex = 0,
    Parent = Main,
})

-- Title Bar
local TitleBar = Create("Frame", {
    Name = "TitleBar",
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 58),
    Parent = Main,
})
Create("UICorner", {CornerRadius = UDim.new(0, 18), Parent = TitleBar})
Create("Frame", { -- fix bottom corners
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 18),
    Position = UDim2.new(0, 0, 1, -18),
    Parent = TitleBar,
})

-- Title
local Title = Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 22, 0, 6),
    Size = UDim2.new(1, -120, 0, 30),
    Font = Enum.Font.GothamBold,
    Text = "AKIRA INC.",
    TextColor3 = C.Gold,
    TextSize = 24,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = TitleBar,
})
Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromHex("#FFE4A8")),
        ColorSequenceKeypoint.new(0.5, C.Gold),
        ColorSequenceKeypoint.new(1, Color3.fromHex("#E8B86D")),
    }),
    Parent = Title,
})

local Subtitle = Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 22, 0, 34),
    Size = UDim2.new(1, -120, 0, 16),
    Font = Enum.Font.Gotham,
    Text = "THE ART OF PROTECTION",
    TextColor3 = C.Lavender,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = TitleBar,
})

-- Window controls
local function MakeControl(text, x, color)
    local b = Create("TextButton", {
        BackgroundColor3 = color,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(1, x, 0.5, -15),
        Font = Enum.Font.GothamBold,
        Text = text,
        TextColor3 = C.Text,
        TextSize = 16,
        Parent = TitleBar,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = b})
    return b
end

local MinBtn = MakeControl("-", -78, C.Primary)
local CloseBtn = MakeControl("X", -40, Color3.fromHex("#E05A7A"))

-- Tab bar
local TabBar = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -28, 0, 34),
    Position = UDim2.new(0, 14, 0, 66),
    Parent = Main,
})

local function MakeTab(name, xScale)
    local t = Create("TextButton", {
        BackgroundColor3 = C.Card,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 110, 1, 0),
        Position = UDim2.new(0, xScale, 0, 0),
        Font = Enum.Font.GothamBold,
        Text = name,
        TextColor3 = C.TextDim,
        TextSize = 13,
        Parent = TabBar,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = t})
    return t
end

local MainTab = MakeTab("MAIN", 0)
local RulesTab = MakeTab("RULES", 118)

-- Content area
local Content = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -28, 1, -118),
    Position = UDim2.new(0, 14, 0, 108),
    ClipsDescendants = true,
    Parent = Main,
})

-- ===================== MAIN PAGE =====================
local MainPage = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    Visible = true,
    Parent = Content,
})

-- Left column (feature cards)
local LeftCol = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(0.58, -8, 1, 0),
    Parent = MainPage,
})

local function CreateFeatureCard(parent, title, desc, y, isGold, scriptUrl)
    local card = Create("Frame", {
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 118),
        Position = UDim2.new(0, 0, 0, y),
        Parent = parent,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 14), Parent = card})
    Create("UIStroke", {
        Color = isGold and C.Gold or C.Primary,
        Thickness = 1.3,
        Transparency = 0.45,
        Parent = card,
    })

    -- Icon circle
    local iconBg = Create("Frame", {
        BackgroundColor3 = isGold and Color3.fromHex("#3A2A18") or Color3.fromHex("#2A1A40"),
        BorderSizePixel = 0,
        Size = UDim2.new(0, 52, 0, 52),
        Position = UDim2.new(0, 16, 0.5, -26),
        Parent = card,
    })
    Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = iconBg})
    Create("UIStroke", {
        Color = isGold and C.Gold or C.Primary,
        Thickness = 1.5,
        Transparency = 0.3,
        Parent = iconBg,
    })

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = isGold and "A" or "S",
        TextColor3 = isGold and C.Gold or C.Lavender,
        TextSize = 22,
        Parent = iconBg,
    })

    -- Title
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 82, 0, 18),
        Size = UDim2.new(1, -200, 0, 24),
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = isGold and C.Gold or C.Lavender,
        TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = card,
    })

    -- Description
    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 82, 0, 46),
        Size = UDim2.new(1, -200, 0, 40),
        Font = Enum.Font.Gotham,
        Text = desc,
        TextColor3 = C.TextDim,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = card,
    })

    -- Execute button
    local execBtn = Create("TextButton", {
        BackgroundColor3 = isGold and C.Gold or C.Primary,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 96, 0, 36),
        Position = UDim2.new(1, -114, 0.5, -18),
        Font = Enum.Font.GothamBold,
        Text = "Execute  >",
        TextColor3 = isGold and Color3.fromHex("#2A1A08") or C.Text,
        TextSize = 13,
        Parent = card,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = execBtn})

    local executing = false

    execBtn.MouseEnter:Connect(function()
        if executing then return end
        Tween(execBtn, {BackgroundTransparency = 0}, 0.15)
    end)
    execBtn.MouseLeave:Connect(function()
        if executing then return end
        Tween(execBtn, {BackgroundTransparency = 0.15}, 0.15)
    end)

    execBtn.MouseButton1Click:Connect(function()
        if executing then return end
        executing = true
        execBtn.Text = "Running..."
        Tween(execBtn, {BackgroundTransparency = 0.4}, 0.1)

        task.spawn(function()
            local ok, err = pcall(function()
                local src = game:HttpGet(scriptUrl)
                if not src or #src < 10 then
                    error("Empty or invalid response")
                end
                local fn, loadErr = loadstring(src)
                if not fn then
                    error(loadErr or "Compile failed")
                end
                fn()
            end)

            if ok then
                Notify("Success", title .. " executed.", true)
                execBtn.Text = "Done"
            else
                Notify("Error", tostring(err):sub(1, 70), false)
                execBtn.Text = "Failed"
            end

            task.wait(1.6)
            execBtn.Text = "Execute  >"
            Tween(execBtn, {BackgroundTransparency = 0.15}, 0.15)
            executing = false
        end)
    end)

    return card
end

CreateFeatureCard(LeftCol, "Auto-Build", "Restore your authorized\nsaved builds.", 6, true,
    "https://raw.githubusercontent.com/chanorii58-afk/Scripts/refs/heads/main/BuildSaver_3_1%20(1).lua")

CreateFeatureCard(LeftCol, "Anti-Grief", "Protect and restore\nauthorized builds.", 136, false,
    "https://raw.githubusercontent.com/chanorii58-afk/Scripts/refs/heads/main/AutoFix%20(16).lua")

-- Status bar
local StatusBar = Create("Frame", {
    BackgroundColor3 = C.Panel,
    BackgroundTransparency = 0.4,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 28),
    Position = UDim2.new(0, 0, 1, -32),
    Parent = LeftCol,
})
Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = StatusBar})

Create("Frame", {
    BackgroundColor3 = C.Success,
    BorderSizePixel = 0,
    Size = UDim2.new(0, 8, 0, 8),
    Position = UDim2.new(0, 12, 0.5, -4),
    Parent = StatusBar,
})
Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = StatusBar:FindFirstChildOfClass("Frame")})

Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 28, 0, 0),
    Size = UDim2.new(1, -36, 1, 0),
    Font = Enum.Font.Gotham,
    Text = "Ready to execute...",
    TextColor3 = C.TextDim,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = StatusBar,
})

-- Right column (Rules panel - always visible on Main)
local RightCol = Create("Frame", {
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0,
    Size = UDim2.new(0.42, -4, 1, -4),
    Position = UDim2.new(0.58, 8, 0, 0),
    Parent = MainPage,
})
Create("UICorner", {CornerRadius = UDim.new(0, 14), Parent = RightCol})
Create("UIStroke", {
    Color = C.Primary,
    Thickness = 1,
    Transparency = 0.55,
    Parent = RightCol,
})

Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 14, 0, 12),
    Size = UDim2.new(1, -28, 0, 22),
    Font = Enum.Font.GothamBold,
    Text = "Rules of Usage",
    TextColor3 = C.Lavender,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = RightCol,
})

local RulesScroll = Create("ScrollingFrame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -16, 1, -90),
    Position = UDim2.new(0, 8, 0, 40),
    CanvasSize = UDim2.new(0, 0, 0, 320),
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.Primary,
    BorderSizePixel = 0,
    Parent = RightCol,
})

local rules = {
    "Use Auto-Build only for restoring or managing builds you own or have permission to modify.",
    "Use Anti-Grief only to protect builds and prevent unauthorized destruction.",
    "Never use these tools to interfere with other players' creations.",
    "Respect other players and their property.",
    "Do not abuse the tools or use them for malicious purposes.",
    "Use Akira Inc. responsibly and for constructive purposes.",
}

local ry = 4
for i, rule in ipairs(rules) do
    local rf = Create("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -8, 0, 48),
        Position = UDim2.new(0, 0, 0, ry),
        Parent = RulesScroll,
    })

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 20, 0, 20),
        Position = UDim2.new(0, 4, 0, 2),
        Font = Enum.Font.GothamBold,
        Text = tostring(i) .. ".",
        TextColor3 = C.Gold,
        TextSize = 13,
        Parent = rf,
    })

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 26, 0, 0),
        Size = UDim2.new(1, -30, 1, 0),
        Font = Enum.Font.Gotham,
        Text = rule,
        TextColor3 = C.Text,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = rf,
    })

    ry = ry + 52
end
RulesScroll.CanvasSize = UDim2.new(0, 0, 0, ry + 10)

Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 12, 1, -42),
    Size = UDim2.new(1, -24, 0, 36),
    Font = Enum.Font.Gotham,
    Text = "Akira Inc. promotes responsible building, protection, and restoration. Use every feature with respect and integrity.",
    TextColor3 = C.TextDim,
    TextSize = 11,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = RightCol,
})

-- ===================== RULES PAGE (full) =====================
local RulesPage = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    Visible = false,
    Parent = Content,
})

local FullRules = Create("ScrollingFrame", {
    BackgroundColor3 = C.Panel,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 1, 0),
    CanvasSize = UDim2.new(0, 0, 0, 380),
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = C.Primary,
    Parent = RulesPage,
})
Create("UICorner", {CornerRadius = UDim.new(0, 14), Parent = FullRules})

Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 20, 0, 16),
    Size = UDim2.new(1, -40, 0, 26),
    Font = Enum.Font.GothamBold,
    Text = "Rules of Usage",
    TextColor3 = C.Lavender,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = FullRules,
})

local fy = 56
for i, rule in ipairs(rules) do
    local rf = Create("Frame", {
        BackgroundColor3 = C.Card,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Size = UDim2.new(1, -32, 0, 52),
        Position = UDim2.new(0, 16, 0, fy),
        Parent = FullRules,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = rf})

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 0),
        Size = UDim2.new(0, 28, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = tostring(i) .. ".",
        TextColor3 = C.Gold,
        TextSize = 15,
        Parent = rf,
    })

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 44, 0, 8),
        Size = UDim2.new(1, -56, 1, -16),
        Font = Enum.Font.Gotham,
        Text = rule,
        TextColor3 = C.Text,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = rf,
    })

    fy = fy + 62
end

Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 20, 0, fy + 12),
    Size = UDim2.new(1, -40, 0, 50),
    Font = Enum.Font.Gotham,
    Text = "Akira Inc. promotes responsible building, protection, and restoration. Use every feature with respect and integrity.",
    TextColor3 = C.Lavender,
    TextSize = 13,
    TextWrapped = true,
    Parent = FullRules,
})

FullRules.CanvasSize = UDim2.new(0, 0, 0, fy + 80)

-- Tab switching
local function SetTab(name)
    if name == "Main" then
        MainPage.Visible = true
        RulesPage.Visible = false
        MainTab.BackgroundColor3 = C.Primary
        MainTab.BackgroundTransparency = 0.1
        MainTab.TextColor3 = C.Text
        RulesTab.BackgroundColor3 = C.Card
        RulesTab.BackgroundTransparency = 0.25
        RulesTab.TextColor3 = C.TextDim
    else
        MainPage.Visible = false
        RulesPage.Visible = true
        RulesTab.BackgroundColor3 = C.Primary
        RulesTab.BackgroundTransparency = 0.1
        RulesTab.TextColor3 = C.Text
        MainTab.BackgroundColor3 = C.Card
        MainTab.BackgroundTransparency = 0.25
        MainTab.TextColor3 = C.TextDim
    end
end

MainTab.MouseButton1Click:Connect(function() SetTab("Main") end)
RulesTab.MouseButton1Click:Connect(function() SetTab("Rules") end)
SetTab("Main")

-- Control button hovers
MinBtn.MouseEnter:Connect(function() Tween(MinBtn, {BackgroundTransparency = 0.2}, 0.12) end)
MinBtn.MouseLeave:Connect(function() Tween(MinBtn, {BackgroundTransparency = 0.55}, 0.12) end)
CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn, {BackgroundTransparency = 0.15}, 0.12) end)
CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn, {BackgroundTransparency = 0.55}, 0.12) end)

-- Minimize / Close
local minimized = false
local fullSize = Main.Size

MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        Tween(Main, {Size = UDim2.new(0, 680, 0, 58)}, 0.28)
        Content.Visible = false
        TabBar.Visible = false
    else
        Tween(Main, {Size = fullSize}, 0.28)
        task.wait(0.12)
        Content.Visible = true
        TabBar.Visible = true
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    Tween(Main, {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1}, 0.22)
    Tween(Glow, {ImageTransparency = 1}, 0.22)
    task.wait(0.25)
    ScreenGui:Destroy()
end)

-- Dragging
local dragging, dragStart, startPos = false, nil, nil

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)

TitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Lightweight particles
local ParticleBox = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    ClipsDescendants = true,
    ZIndex = 1,
    Parent = Main,
})

local particles = {}
local function SpawnParticle()
    if #particles >= 7 or not ScreenGui.Parent then return end
    local s = math.random(2, 5)
    local p = Create("Frame", {
        BackgroundColor3 = (math.random() > 0.45) and C.Lavender or C.Gold,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        Size = UDim2.new(0, s, 0, s),
        Position = UDim2.new(math.random(), 0, 1.02, 0),
        ZIndex = 2,
        Parent = ParticleBox,
    })
    Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = p})
    table.insert(particles, p)

    local dur = math.random(4, 7)
    Tween(p, {
        Position = UDim2.new(p.Position.X.Scale + math.random(-12, 12)/100, 0, -0.08, 0),
        BackgroundTransparency = 1,
    }, dur, Enum.EasingStyle.Linear)

    task.delay(dur + 0.1, function()
        if p then p:Destroy() end
        for i, v in ipairs(particles) do
            if v == p then table.remove(particles, i) break end
        end
    end)
end

local particleConn
particleConn = RunService.Heartbeat:Connect(function()
    if not ScreenGui.Parent then
        particleConn:Disconnect()
        return
    end
    if math.random() < 0.014 then
        SpawnParticle()
    end
end)

-- Intro animation
Main.Size = UDim2.new(0, 0, 0, 0)
Main.BackgroundTransparency = 1
Glow.ImageTransparency = 1

task.defer(function()
    Tween(Main, {Size = UDim2.new(0, 680, 0, 460), BackgroundTransparency = 0}, 0.4, Enum.EasingStyle.Back)
    Tween(Glow, {ImageTransparency = 0.75}, 0.45)
end)

print("Akira Inc. loaded")
