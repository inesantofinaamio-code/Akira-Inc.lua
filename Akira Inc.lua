--[[
    ✧ AKIRA INC. ✧
    Magical Executor GUI
    "THE ART OF PROTECTION"
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Cleanup previous instance
local existing = CoreGui:FindFirstChild("AkiraInc") or PlayerGui:FindFirstChild("AkiraInc")
if existing then existing:Destroy() end

-- Color Palette
local Colors = {
    Background = Color3.fromHex("#21132F"),
    Secondary = Color3.fromHex("#35204F"),
    Primary = Color3.fromHex("#9457E8"),
    Lavender = Color3.fromHex("#C39AFF"),
    Gold = Color3.fromHex("#FFDA9B"),
    Text = Color3.fromHex("#F5EEFF"),
    DarkText = Color3.fromHex("#B8A9D9"),
    Success = Color3.fromHex("#7CFFB2"),
    Error = Color3.fromHex("#FF7C9A"),
    Glow = Color3.fromHex("#6B3FA0"),
}

-- Utility
local function Create(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            obj[k] = v
        end
    end
    if props and props.Parent then
        obj.Parent = props.Parent
    end
    return obj
end

local function Tween(obj, props, duration, style, dir)
    local info = TweenInfo.new(duration or 0.25, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
    local tw = TweenService:Create(obj, info, props)
    tw:Play()
    return tw
end

-- Main ScreenGui
local ScreenGui = Create("ScreenGui", {
    Name = "AkiraInc",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    IgnoreGuiInset = true,
    Parent = CoreGui,
})

-- Notification system
local NotificationHolder = Create("Frame", {
    Name = "Notifications",
    BackgroundTransparency = 1,
    Size = UDim2.new(0, 320, 1, 0),
    Position = UDim2.new(1, -340, 0, 20),
    Parent = ScreenGui,
})

local function Notify(title, message, isSuccess)
    local notif = Create("Frame", {
        Name = "Notif",
        BackgroundColor3 = Colors.Secondary,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 0),
        ClipsDescendants = true,
        Parent = NotificationHolder,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = notif})
    Create("UIStroke", {
        Color = isSuccess and Colors.Success or Colors.Error,
        Thickness = 1.5,
        Transparency = 0.3,
        Parent = notif,
    })

    local accent = Create("Frame", {
        BackgroundColor3 = isSuccess and Colors.Success or Colors.Error,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 4, 1, 0),
        Parent = notif,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = accent})

    local titleLabel = Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 16, 0, 8),
        Size = UDim2.new(1, -28, 0, 20),
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = isSuccess and Colors.Success or Colors.Error,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = notif,
    })

    local msgLabel = Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 16, 0, 28),
        Size = UDim2.new(1, -28, 0, 36),
        Font = Enum.Font.Gotham,
        Text = message,
        TextColor3 = Colors.Text,
        TextSize = 12,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = notif,
    })

    Tween(notif, {Size = UDim2.new(1, 0, 0, 70)}, 0.35)
    task.delay(3.5, function()
        Tween(notif, {Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1}, 0.3)
        task.wait(0.35)
        notif:Destroy()
    end)
end

-- Main Window
local MainFrame = Create("Frame", {
    Name = "Main",
    BackgroundColor3 = Colors.Background,
    BorderSizePixel = 0,
    Size = UDim2.new(0, 460, 0, 420),
    Position = UDim2.new(0.5, -230, 0.5, -210),
    Parent = ScreenGui,
})
Create("UICorner", {CornerRadius = UDim.new(0, 16), Parent = MainFrame})
Create("UIStroke", {
    Color = Colors.Primary,
    Thickness = 1.8,
    Transparency = 0.35,
    Parent = MainFrame,
})

-- Soft outer glow
local Glow = Create("ImageLabel", {
    Name = "Glow",
    BackgroundTransparency = 1,
    Image = "rbxassetid://5028857084",
    ImageColor3 = Colors.Glow,
    ImageTransparency = 0.72,
    ScaleType = Enum.ScaleType.Slice,
    SliceCenter = Rect.new(24, 24, 276, 276),
    Size = UDim2.new(1, 60, 1, 60),
    Position = UDim2.new(0, -30, 0, -30),
    ZIndex = 0,
    Parent = MainFrame,
})

-- Gradient background
local Gradient = Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromHex("#2A1840")),
        ColorSequenceKeypoint.new(1, Colors.Background),
    }),
    Rotation = 135,
    Parent = MainFrame,
})

-- Title Bar
local TitleBar = Create("Frame", {
    Name = "TitleBar",
    BackgroundColor3 = Colors.Secondary,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 52),
    Parent = MainFrame,
})
Create("UICorner", {CornerRadius = UDim.new(0, 16), Parent = TitleBar})
-- Fix bottom corners of title bar
Create("Frame", {
    BackgroundColor3 = Colors.Secondary,
    BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 16),
    Position = UDim2.new(0, 0, 1, -16),
    Parent = TitleBar,
})

local Title = Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 18, 0, 6),
    Size = UDim2.new(1, -100, 0, 26),
    Font = Enum.Font.GothamBold,
    Text = "✧ AKIRA INC. ✧",
    TextColor3 = Colors.Gold,
    TextSize = 20,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = TitleBar,
})

local Subtitle = Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 18, 0, 30),
    Size = UDim2.new(1, -100, 0, 16),
    Font = Enum.Font.Gotham,
    Text = "THE ART OF PROTECTION",
    TextColor3 = Colors.Lavender,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = TitleBar,
})

-- Minimize Button
local MinimizeBtn = Create("TextButton", {
    Name = "Minimize",
    BackgroundColor3 = Colors.Primary,
    BackgroundTransparency = 0.7,
    BorderSizePixel = 0,
    Size = UDim2.new(0, 28, 0, 28),
    Position = UDim2.new(1, -72, 0.5, -14),
    Font = Enum.Font.GothamBold,
    Text = "–",
    TextColor3 = Colors.Text,
    TextSize = 18,
    Parent = TitleBar,
})
Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = MinimizeBtn})

-- Close Button
local CloseBtn = Create("TextButton", {
    Name = "Close",
    BackgroundColor3 = Color3.fromHex("#E85A7A"),
    BackgroundTransparency = 0.4,
    BorderSizePixel = 0,
    Size = UDim2.new(0, 28, 0, 28),
    Position = UDim2.new(1, -38, 0.5, -14),
    Font = Enum.Font.GothamBold,
    Text = "×",
    TextColor3 = Colors.Text,
    TextSize = 18,
    Parent = TitleBar,
})
Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = CloseBtn})

-- Tab Buttons
local TabContainer = Create("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -24, 0, 36),
    Position = UDim2.new(0, 12, 0, 60),
    Parent = MainFrame,
})

local MainTabBtn = Create("TextButton", {
    Name = "MainTab",
    BackgroundColor3 = Colors.Primary,
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0,
    Size = UDim2.new(0.5, -6, 1, 0),
    Font = Enum.Font.GothamBold,
    Text = "Main",
    TextColor3 = Colors.Text,
    TextSize = 14,
    Parent = TabContainer,
})
Create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = MainTabBtn})

local RulesTabBtn = Create("TextButton", {
    Name = "RulesTab",
    BackgroundColor3 = Colors.Secondary,
    BackgroundTransparency = 0.3,
    BorderSizePixel = 0,
    Size = UDim2.new(0.5, -6, 1, 0),
    Position = UDim2.new(0.5, 6, 0, 0),
    Font = Enum.Font.GothamBold,
    Text = "Rules of Usage",
    TextColor3 = Colors.DarkText,
    TextSize = 14,
    Parent = TabContainer,
})
Create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = RulesTabBtn})

-- Content Area
local Content = Create("Frame", {
    Name = "Content",
    BackgroundTransparency = 1,
    Size = UDim2.new(1, -24, 1, -110),
    Position = UDim2.new(0, 12, 0, 104),
    ClipsDescendants = true,
    Parent = MainFrame,
})

-- MAIN TAB
local MainPage = Create("Frame", {
    Name = "MainPage",
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    Visible = true,
    Parent = Content,
})

local function CreateFeatureButton(parent, title, description, yPos, scriptUrl)
    local btn = Create("TextButton", {
        Name = title:gsub("%s+", ""),
        BackgroundColor3 = Colors.Secondary,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 110),
        Position = UDim2.new(0, 0, 0, yPos),
        AutoButtonColor = false,
        Text = "",
        Parent = parent,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 12), Parent = btn})
    Create("UIStroke", {
        Color = Colors.Primary,
        Thickness = 1.2,
        Transparency = 0.55,
        Parent = btn,
    })

    local titleLabel = Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 18, 0, 14),
        Size = UDim2.new(1, -36, 0, 24),
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = Colors.Lavender,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = btn,
    })

    local descLabel = Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 18, 0, 42),
        Size = UDim2.new(1, -36, 0, 36),
        Font = Enum.Font.Gotham,
        Text = description,
        TextColor3 = Colors.DarkText,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = btn,
    })

    local statusLabel = Create("TextLabel", {
        Name = "Status",
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 18, 1, -28),
        Size = UDim2.new(1, -36, 0, 18),
        Font = Enum.Font.Gotham,
        Text = "Ready",
        TextColor3 = Colors.Gold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = btn,
    })

    local executing = false

    btn.MouseEnter:Connect(function()
        if executing then return end
        Tween(btn, {BackgroundColor3 = Color3.fromHex("#3F2860")}, 0.2)
        Tween(btn:FindFirstChildOfClass("UIStroke"), {Transparency = 0.25}, 0.2)
    end)

    btn.MouseLeave:Connect(function()
        if executing then return end
        Tween(btn, {BackgroundColor3 = Colors.Secondary}, 0.2)
        Tween(btn:FindFirstChildOfClass("UIStroke"), {Transparency = 0.55}, 0.2)
    end)

    btn.MouseButton1Click:Connect(function()
        if executing then return end
        executing = true
        statusLabel.Text = "Loading..."
        statusLabel.TextColor3 = Colors.Gold
        Tween(btn, {BackgroundColor3 = Color3.fromHex("#4A3070")}, 0.15)

        task.spawn(function()
            local success, err = pcall(function()
                local source = game:HttpGet(scriptUrl)
                if not source or source == "" then
                    error("Empty response from server")
                end
                local fn, loadErr = loadstring(source)
                if not fn then
                    error(loadErr or "Failed to compile script")
                end
                fn()
            end)

            if success then
                statusLabel.Text = "Executed successfully"
                statusLabel.TextColor3 = Colors.Success
                Notify("Success", title .. " executed successfully.", true)
            else
                statusLabel.Text = "Execution failed"
                statusLabel.TextColor3 = Colors.Error
                Notify("Error", tostring(err):sub(1, 80), false)
            end

            task.wait(1.8)
            statusLabel.Text = "Ready"
            statusLabel.TextColor3 = Colors.Gold
            Tween(btn, {BackgroundColor3 = Colors.Secondary}, 0.2)
            executing = false
        end)
    end)

    return btn
end

CreateFeatureButton(
    MainPage,
    "✧ Auto-Build",
    "Restore your authorized saved builds.",
    8,
    "https://raw.githubusercontent.com/chanorii58-afk/Scripts/refs/heads/main/BuildSaver_3_1%20(1).lua"
)

CreateFeatureButton(
    MainPage,
    "❖ Anti-Grief",
    "Protect and restore authorized builds.",
    130,
    "https://raw.githubusercontent.com/chanorii58-afk/Scripts/refs/heads/main/AutoFix%20(16).lua"
)

-- RULES TAB
local RulesPage = Create("Frame", {
    Name = "RulesPage",
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    Visible = false,
    Parent = Content,
})

local RulesScroll = Create("ScrollingFrame", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, -10),
    CanvasSize = UDim2.new(0, 0, 0, 340),
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Colors.Primary,
    BorderSizePixel = 0,
    Parent = RulesPage,
})

local RulesList = {
    "Use Auto-Build only for restoring or managing builds you own or have permission to modify.",
    "Use Anti-Grief only to protect builds and prevent unauthorized destruction.",
    "Never use these tools to interfere with other players' creations.",
    "Respect other players and their property.",
    "Do not abuse the tools or use them for malicious purposes.",
    "Use Akira Inc. responsibly and for constructive purposes.",
}

local yOffset = 8
for i, rule in ipairs(RulesList) do
    local ruleFrame = Create("Frame", {
        BackgroundColor3 = Colors.Secondary,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        Size = UDim2.new(1, -8, 0, 52),
        Position = UDim2.new(0, 0, 0, yOffset),
        Parent = RulesScroll,
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 10), Parent = ruleFrame})

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(0, 28, 1, 0),
        Font = Enum.Font.GothamBold,
        Text = tostring(i) .. ".",
        TextColor3 = Colors.Gold,
        TextSize = 14,
        Parent = ruleFrame,
    })

    Create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 40, 0, 6),
        Size = UDim2.new(1, -52, 1, -12),
        Font = Enum.Font.Gotham,
        Text = rule,
        TextColor3 = Colors.Text,
        TextSize = 13,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Parent = ruleFrame,
    })

    yOffset = yOffset + 60
end

local Disclaimer = Create("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 4, 0, yOffset + 8),
    Size = UDim2.new(1, -16, 0, 50),
    Font = Enum.Font.Gotham,
    Text = "Akira Inc. promotes responsible building, protection, and restoration. Use every feature with respect and integrity.",
    TextColor3 = Colors.Lavender,
    TextSize = 12,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = RulesScroll,
})

RulesScroll.CanvasSize = UDim2.new(0, 0, 0, yOffset + 70)

-- Tab Switching
local function SwitchTab(tab)
    if tab == "Main" then
        MainPage.Visible = true
        RulesPage.Visible = false
        Tween(MainTabBtn, {BackgroundTransparency = 0.15, BackgroundColor3 = Colors.Primary}, 0.2)
        MainTabBtn.TextColor3 = Colors.Text
        Tween(RulesTabBtn, {BackgroundTransparency = 0.3, BackgroundColor3 = Colors.Secondary}, 0.2)
        RulesTabBtn.TextColor3 = Colors.DarkText
    else
        MainPage.Visible = false
        RulesPage.Visible = true
        Tween(RulesTabBtn, {BackgroundTransparency = 0.15, BackgroundColor3 = Colors.Primary}, 0.2)
        RulesTabBtn.TextColor3 = Colors.Text
        Tween(MainTabBtn, {BackgroundTransparency = 0.3, BackgroundColor3 = Colors.Secondary}, 0.2)
        MainTabBtn.TextColor3 = Colors.DarkText
    end
end

MainTabBtn.MouseButton1Click:Connect(function() SwitchTab("Main") end)
RulesTabBtn.MouseButton1Click:Connect(function() SwitchTab("Rules") end)

-- Hover effects for tab buttons
for _, btn in ipairs({MainTabBtn, RulesTabBtn}) do
    btn.MouseEnter:Connect(function()
        if btn.BackgroundTransparency > 0.2 then
            Tween(btn, {BackgroundTransparency = 0.15}, 0.15)
        end
    end)
    btn.MouseLeave:Connect(function()
        if (btn == MainTabBtn and not MainPage.Visible) or (btn == RulesTabBtn and not RulesPage.Visible) then
            Tween(btn, {BackgroundTransparency = 0.3}, 0.15)
        end
    end)
end

-- Minimize / Close
local minimized = false
local originalSize = MainFrame.Size

MinimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        Tween(MainFrame, {Size = UDim2.new(0, 460, 0, 52)}, 0.3)
        Content.Visible = false
        TabContainer.Visible = false
    else
        Tween(MainFrame, {Size = originalSize}, 0.3)
        task.wait(0.15)
        Content.Visible = true
        TabContainer.Visible = true
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    Tween(MainFrame, {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1}, 0.25)
    Tween(Glow, {ImageTransparency = 1}, 0.25)
    task.wait(0.28)
    ScreenGui:Destroy()
end)

-- Hover for control buttons
MinimizeBtn.MouseEnter:Connect(function()
    Tween(MinimizeBtn, {BackgroundTransparency = 0.3}, 0.15)
end)
MinimizeBtn.MouseLeave:Connect(function()
    Tween(MinimizeBtn, {BackgroundTransparency = 0.7}, 0.15)
end)
CloseBtn.MouseEnter:Connect(function()
    Tween(CloseBtn, {BackgroundTransparency = 0.1}, 0.15)
end)
CloseBtn.MouseLeave:Connect(function()
    Tween(CloseBtn, {BackgroundTransparency = 0.4}, 0.15)
end)

-- Dragging
local dragging = false
local dragStart, startPos

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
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
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- Subtle magical particles (lightweight, limited count)
local ParticleContainer = Create("Frame", {
    Name = "Particles",
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 1, 0),
    ClipsDescendants = true,
    ZIndex = 1,
    Parent = MainFrame,
})

local activeParticles = {}
local maxParticles = 8

local function SpawnParticle()
    if #activeParticles >= maxParticles or not ScreenGui.Parent then return end

    local size = math.random(3, 6)
    local particle = Create("Frame", {
        BackgroundColor3 = (math.random() > 0.5) and Colors.Lavender or Colors.Gold,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
        Size = UDim2.new(0, size, 0, size),
        Position = UDim2.new(math.random(), 0, 1.05, 0),
        ZIndex = 2,
        Parent = ParticleContainer,
    })
    Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = particle})

    table.insert(activeParticles, particle)

    local duration = math.random(35, 55) / 10
    local endX = particle.Position.X.Scale + (math.random(-15, 15) / 100)

    Tween(particle, {
        Position = UDim2.new(endX, 0, -0.1, 0),
        BackgroundTransparency = 1,
    }, duration, Enum.EasingStyle.Linear)

    task.delay(duration + 0.1, function()
        if particle and particle.Parent then
            particle:Destroy()
        end
        for i, p in ipairs(activeParticles) do
            if p == particle then
                table.remove(activeParticles, i)
                break
            end
        end
    end)
end

local particleConnection
particleConnection = RunService.Heartbeat:Connect(function()
    if not ScreenGui.Parent then
        particleConnection:Disconnect()
        return
    end
    if math.random() < 0.018 then
        SpawnParticle()
    end
end)

-- Scale for different resolutions (simple safe scaling)
local function UpdateScale()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    local scale = math.clamp(math.min(viewport.X / 1920, viewport.Y / 1080), 0.75, 1.15)
    MainFrame.Size = UDim2.new(0, math.floor(460 * scale), 0, math.floor(420 * scale))
end

UpdateScale()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)

-- Final intro animation
MainFrame.Size = UDim2.new(0, 0, 0, 0)
MainFrame.BackgroundTransparency = 1
Glow.ImageTransparency = 1

task.defer(function()
    Tween(MainFrame, {
        Size = UDim2.new(0, 460, 0, 420),
        BackgroundTransparency = 0,
    }, 0.45, Enum.EasingStyle.Back)
    Tween(Glow, {ImageTransparency = 0.72}, 0.5)
end)

print("✧ Akira Inc. loaded successfully ✧")
