--[[
  AntiFlood / Anti-Lag-Machine  —  The Chosen One
  LocalScript for common executors (Synapse, Script-Ware, etc.)

  Flow:
    1) Monitor Workspace.Bricks player containers (ChildAdded)
    2) Sliding-window rate detect (strict defaults)
    3) On flag: chat warn + teleport to offender + confirm prompt
    4) Only after YES: server Delete tool + local hide of recent bricks
    5) NO / timeout: dismiss (no delete) → fewer false-positive fights

  RightShift toggles the panel. Config is at the top.
]]

----------------------------------------------------------------
-- CONFIG (edit these)
----------------------------------------------------------------
local CONFIG = {
	-- Detection (stricter than before)
	Threshold        = 40,   -- bricks inside WindowSeconds
	WindowSeconds    = 6,    -- sliding window length
	MinSpanSeconds   = 1.2,  -- must be spread in time (not one packet)
	MinBuckets       = 3,    -- distinct 0.5s buckets with activity
	BurstThreshold   = 55,   -- instant dump size
	BurstSpanSeconds = 0.55,

	-- Streaming / join grace
	StartupGrace     = 1.5,  -- ignore global flood right after run
	SettleSeconds    = 2.5,  -- per-player settle when StreamingEnabled

	-- Response
	Cooldown         = 12,   -- seconds before same player can re-prompt
	PromptTimeout    = 10,   -- auto-dismiss fight prompt
	TeleportDuration = 0.35, -- smooth teleport seconds
	PurgeLookback    = 8,    -- seconds of recent bricks to target
	PurgeDuration    = 6,    -- base purge length after YES
	PurgeExtendBelow = 0.30, -- keep purging if still placing >= Threshold * this
	MaxPurgeSeconds  = 20,

	-- Delete tool
	ServerDelete     = true, -- FireServer via Delete tool when possible
	DeleteRateLimit  = 0.04, -- min seconds between FireServer calls
	DeleteFailCutoff = 8,    -- consecutive fails → stop server delete this session
	LocalHide        = true, -- always hide locally (client-side relief)

	-- Attribution
	IgnoreSelf       = true,
	ProximityFallback = true,
	ProximityMaxStuds = 28,

	-- UI
	Accent           = Color3.fromRGB(80, 220, 255),
	PanelW           = 300,
	PanelH           = 420,
	ToggleKey        = Enum.KeyCode.RightShift,
	ChatWarn         = true,
	AutoTeleport     = true, -- always TP when flagged (before prompt)
}

----------------------------------------------------------------
-- SERVICES
----------------------------------------------------------------
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local TextChatService  = game:GetService("TextChatService")
local Workspace        = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local PlayerGui   = LocalPlayer:WaitForChild("PlayerGui")

----------------------------------------------------------------
-- STATE
----------------------------------------------------------------
local enabled       = true
local startedAt     = os.clock()
local streaming     = Workspace.StreamingEnabled == true

-- playerUserId -> state
-- recent: { {part, t, pos}, ... }
-- times: list of placement clocks (for window)
local playerState = {}
local containerBind = {} -- container Instance -> {child, ancestry}
local bricksFolder  = nil

local purge = {
	active   = false,
	targetId = nil,
	untilT   = 0,
	lastSend = 0,
	fails    = 0,
	serverOk = true,
}

local pendingPrompt = nil -- {userId, name, expires}
local lastFlagAt    = {}  -- userId -> clock

local conns = {}
local gui, scaleObj, statusLbl, logList, promptFrame, promptLbl
local phase = "IDLE" -- IDLE | MONITOR | PROMPT | PURGE

----------------------------------------------------------------
-- UTILS
----------------------------------------------------------------
local function track(c)
	conns[#conns + 1] = c
	return c
end

local function now()
	return os.clock()
end

local function getHRP(plr)
	local ch = plr and plr.Character
	return ch and ch:FindFirstChild("HumanoidRootPart")
end

local function getState(uid)
	local s = playerState[uid]
	if not s then
		s = {
			recent = {},
			times  = {},
			settledAt = now() + (streaming and CONFIG.SettleSeconds or 0),
			name = "?",
		}
		playerState[uid] = s
	end
	return s
end

local function pruneTimes(times, t)
	local cut = t - CONFIG.WindowSeconds
	local i = 1
	while i <= #times do
		if times[i] < cut then
			table.remove(times, i)
		else
			i = i + 1
		end
	end
end

local function pruneRecent(list, t)
	local cut = t - CONFIG.PurgeLookback
	local i = 1
	while i <= #list do
		local r = list[i]
		if not r.part or not r.part.Parent or r.t < cut then
			table.remove(list, i)
		else
			i = i + 1
		end
	end
	while #list > 400 do
		table.remove(list, 1)
	end
end

local function bucketCount(times, t)
	-- count distinct 0.5s buckets in window
	local seen = {}
	local n = 0
	for i = 1, #times do
		local b = math.floor(times[i] * 2)
		if not seen[b] then
			seen[b] = true
			n = n + 1
		end
	end
	return n
end

local function windowSpan(times)
	if #times < 2 then return 0 end
	return times[#times] - times[1]
end

local function chatWarn(msg)
	if not CONFIG.ChatWarn then return end
	pcall(function()
		local ch = TextChatService:FindFirstChild("TextChannels")
		local gen = ch and ch:FindFirstChild("RBXGeneral")
		if gen and gen.DisplaySystemMessage then
			gen:DisplaySystemMessage(msg)
			return
		end
	end)
	pcall(function()
		local StarterGui = game:GetService("StarterGui")
		StarterGui:SetCore("ChatMakeSystemMessage", {
			Text = msg,
			Color = CONFIG.Accent,
			Font = Enum.Font.Code,
		})
	end)
end

local function pushLog(text)
	if not logList then return end
	local row = Instance.new("TextLabel")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, -4, 0, 16)
	row.Font = Enum.Font.Code
	row.TextSize = 11
	row.TextXAlignment = Enum.TextXAlignment.Left
	row.TextColor3 = Color3.fromRGB(180, 210, 220)
	row.Text = text
	row.TextTruncate = Enum.TextTruncate.AtEnd
	row.Parent = logList
	-- keep last 5
	local kids = logList:GetChildren()
	local labels = {}
	for _, k in ipairs(kids) do
		if k:IsA("TextLabel") then labels[#labels + 1] = k end
	end
	while #labels > 5 do
		labels[1]:Destroy()
		table.remove(labels, 1)
	end
end

local function setPhase(p)
	phase = p
	if statusLbl then
		local map = {
			IDLE = "DISABLED",
			MONITOR = "MONITORING",
			PROMPT = "AWAITING CONFIRM",
			PURGE = "PURGING",
		}
		statusLbl.Text = map[p] or p
		statusLbl.TextColor3 = (p == "PURGE" and Color3.fromRGB(255, 120, 100))
			or (p == "PROMPT" and Color3.fromRGB(255, 200, 80))
			or (p == "MONITOR" and CONFIG.Accent)
			or Color3.fromRGB(140, 140, 140)
	end
end

----------------------------------------------------------------
-- TELEPORT
----------------------------------------------------------------
local function teleportToPlayer(plr)
	if not CONFIG.AutoTeleport or not plr then return end
	local hrp = getHRP(LocalPlayer)
	local target = getHRP(plr)
	if not hrp or not target then return end

	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function() hum.PlatformStand = true end)
	end

	local start = hrp.CFrame
	local goal = target.CFrame * CFrame.new(0, 3, 6)
	local t0 = now()
	local dur = CONFIG.TeleportDuration
	local conn
	conn = RunService.Heartbeat:Connect(function()
		if not hrp.Parent then
			conn:Disconnect()
			return
		end
		local a = math.clamp((now() - t0) / dur, 0, 1)
		-- smoothstep
		a = a * a * (3 - 2 * a)
		hrp.CFrame = start:Lerp(goal, a)
		if a >= 1 then
			conn:Disconnect()
			if hum then
				pcall(function() hum.PlatformStand = false end)
			end
		end
	end)
end

----------------------------------------------------------------
-- DELETE TOOL + LOCAL HIDE
----------------------------------------------------------------
local deleteEventCache = nil

local function findDeleteEvent()
	if deleteEventCache and deleteEventCache.Parent then
		return deleteEventCache
	end
	deleteEventCache = nil
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	local char = LocalPlayer.Character
	local function scan(root)
		if not root then return nil end
		for _, tool in ipairs(root:GetChildren()) do
			if tool:IsA("Tool") and (tool.Name == "Delete" or tool.Name:lower():find("delete")) then
				local scriptObj = tool:FindFirstChild("Script") or tool:FindFirstChildWhichIsA("LocalScript") or tool:FindFirstChildWhichIsA("Script")
				if scriptObj then
					local ev = scriptObj:FindFirstChild("Event")
					if ev and (ev:IsA("RemoteEvent") or ev:IsA("BindableEvent")) then
						return ev
					end
				end
				-- deep search
				for _, d in ipairs(tool:GetDescendants()) do
					if d:IsA("RemoteEvent") and d.Name == "Event" then
						return d
					end
				end
			end
		end
		return nil
	end
	deleteEventCache = scan(char) or scan(backpack)
	return deleteEventCache
end

local function hideLocal(part)
	if not CONFIG.LocalHide or not part or not part.Parent then return end
	pcall(function()
		if part:IsA("BasePart") then
			part.LocalTransparencyModifier = 1
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
			part.AssemblyLinearVelocity = Vector3.zero
			part.AssemblyAngularVelocity = Vector3.zero
		end
		for _, d in ipairs(part:GetDescendants()) do
			if d:IsA("BasePart") then
				d.LocalTransparencyModifier = 1
				d.CanCollide = false
			elseif d:IsA("Decal") or d:IsA("Texture") then
				d.Transparency = 1
			elseif d:IsA("ParticleEmitter") or d:IsA("Fire") or d:IsA("Smoke") or d:IsA("Sparkles") then
				d.Enabled = false
			end
		end
	end)
end

local function tryServerDelete(part)
	if not CONFIG.ServerDelete or not purge.serverOk then return false end
	if now() - purge.lastSend < CONFIG.DeleteRateLimit then return false end
	local ev = findDeleteEvent()
	if not ev then return false end
	purge.lastSend = now()
	local ok = pcall(function()
		if part:IsA("BasePart") then
			ev:FireServer(part, part.Position)
		else
			ev:FireServer(part)
		end
	end)
	if not ok then
		purge.fails = purge.fails + 1
		if purge.fails >= CONFIG.DeleteFailCutoff then
			purge.serverOk = false
			pushLog("server delete disabled (fails)")
		end
		return false
	end
	return true
end

local function stepPurge()
	if not purge.active then return end
	local t = now()
	if t > purge.untilT then
		purge.active = false
		setPhase(enabled and "MONITOR" or "IDLE")
		return
	end

	local st = playerState[purge.targetId]
	if not st then return end
	pruneRecent(st.recent, t)

	-- still flooding? extend
	pruneTimes(st.times, t)
	if #st.times >= math.floor(CONFIG.Threshold * CONFIG.PurgeExtendBelow) then
		purge.untilT = math.min(purge.untilT + 0.5, t + CONFIG.MaxPurgeSeconds)
	end

	-- process recent newest-first
	local budget = 12
	for i = #st.recent, 1, -1 do
		if budget <= 0 then break end
		local r = st.recent[i]
		if r and r.part and r.part.Parent then
			hideLocal(r.part)
			tryServerDelete(r.part)
			budget = budget - 1
		end
	end
end

local function startPurge(userId)
	purge.active = true
	purge.targetId = userId
	purge.untilT = now() + CONFIG.PurgeDuration
	purge.fails = 0
	setPhase("PURGE")
	pushLog("PURGE → " .. (playerState[userId] and playerState[userId].name or tostring(userId)))
end

----------------------------------------------------------------
-- PROMPT (confirm fight — reduces false positives)
----------------------------------------------------------------
local function hidePrompt()
	pendingPrompt = nil
	if promptFrame then
		promptFrame.Visible = false
	end
	if phase == "PROMPT" then
		setPhase(enabled and "MONITOR" or "IDLE")
	end
end

local function showPrompt(plr, userId)
	if not promptFrame or not promptLbl then return end
	pendingPrompt = {
		userId = userId,
		name = plr.Name,
		expires = now() + CONFIG.PromptTimeout,
	}
	promptLbl.Text = string.format(
		"@%s placing bricks very fast.\nTeleport done. Fight lag machine?",
		plr.Name
	)
	promptFrame.Visible = true
	setPhase("PROMPT")
end

local function onFlag(plr)
	if not enabled or not plr then return end
	local uid = plr.UserId
	local t = now()
	if lastFlagAt[uid] and (t - lastFlagAt[uid]) < CONFIG.Cooldown then
		return
	end
	-- already purging this target
	if purge.active and purge.targetId == uid then
		purge.untilT = math.min(purge.untilT + 1, t + CONFIG.MaxPurgeSeconds)
		return
	end
	-- prompt already open for someone
	if pendingPrompt then return end

	lastFlagAt[uid] = t
	local st = getState(uid)
	st.name = plr.Name

	chatWarn(string.format("[AntiFlood] @%s placing blocks too rapidly — lag machine suspected", plr.Name))
	pushLog("FLAG " .. plr.Name)
	teleportToPlayer(plr)
	showPrompt(plr, uid)
end

----------------------------------------------------------------
-- ATTRIBUTION + RECORD
----------------------------------------------------------------
local function playerFromContainer(folder)
	if not folder then return nil end
	-- name match
	local byName = Players:FindFirstChild(folder.Name)
	if byName and byName:IsA("Player") then return byName end
	-- userid name
	local asNum = tonumber(folder.Name)
	if asNum then
		for _, p in ipairs(Players:GetPlayers()) do
			if p.UserId == asNum then return p end
		end
	end
	-- Owner ObjectValue / attributes
	local owner = folder:FindFirstChild("Owner")
	if owner and owner:IsA("ObjectValue") and owner.Value and owner.Value:IsA("Player") then
		return owner.Value
	end
	local attr = folder:GetAttribute("UserId") or folder:GetAttribute("OwnerId") or folder:GetAttribute("Owner")
	if attr then
		for _, p in ipairs(Players:GetPlayers()) do
			if p.UserId == attr or p.Name == tostring(attr) then return p end
		end
	end
	return nil
end

local function nearestOther(pos)
	if not CONFIG.ProximityFallback then return nil end
	local best, bestD = nil, CONFIG.ProximityMaxStuds
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer or not CONFIG.IgnoreSelf then
			if p ~= LocalPlayer then
				local hrp = getHRP(p)
				if hrp then
					local d = (hrp.Position - pos).Magnitude
					if d < bestD then
						bestD = d
						best = p
					end
				end
			end
		end
	end
	return best
end

local function isBrickLike(inst)
	if not inst then return false end
	if inst:IsA("BasePart") then
		local n = inst.Name:lower()
		if n == "brick" or n:find("brick") or n == "part" or n == "block" then
			return true
		end
		-- TCO bricks are typically named Brick
		return inst.Name == "Brick" or inst:IsA("Part")
	end
	return false
end

local function record(plr, part)
	if not enabled or not plr or not part then return end
	if CONFIG.IgnoreSelf and plr == LocalPlayer then return end
	if now() - startedAt < CONFIG.StartupGrace then return end

	local uid = plr.UserId
	local st = getState(uid)
	st.name = plr.Name
	local t = now()
	if t < st.settledAt then return end

	st.times[#st.times + 1] = t
	st.recent[#st.recent + 1] = { part = part, t = t, pos = part:IsA("BasePart") and part.Position or nil }
	pruneTimes(st.times, t)
	pruneRecent(st.recent, t)

	local count = #st.times
	local span = windowSpan(st.times)
	local buckets = bucketCount(st.times, t)

	local sustained = count >= CONFIG.Threshold
		and span >= CONFIG.MinSpanSeconds
		and buckets >= CONFIG.MinBuckets
	local bomb = count >= CONFIG.BurstThreshold and span <= CONFIG.BurstSpanSeconds
	if sustained or bomb then
		onFlag(plr)
	end
end

local function consider(part, container)
	if not part or not isBrickLike(part) then return end
	-- small delay filters tool previews that vanish
	task.delay(0.08, function()
		if not part.Parent then return end
		local plr = playerFromContainer(container) or playerFromContainer(part.Parent)
		if not plr and part:IsA("BasePart") then
			plr = nearestOther(part.Position)
		end
		if plr then
			record(plr, part)
		end
	end)
end

----------------------------------------------------------------
-- BIND Workspace.Bricks
----------------------------------------------------------------
local function unbindContainer(folder)
	local b = containerBind[folder]
	if b then
		if b.child then b.child:Disconnect() end
		if b.ancestry then b.ancestry:Disconnect() end
		containerBind[folder] = nil
	end
end

local function bindContainer(folder)
	if not folder or containerBind[folder] then return end
	local childConn = folder.ChildAdded:Connect(function(ch)
		consider(ch, folder)
	end)
	local ancConn = folder.AncestryChanged:Connect(function(_, parent)
		if not parent then
			unbindContainer(folder)
		end
	end)
	containerBind[folder] = { child = childConn, ancestry = ancConn }
end

local function watchBricks(folder)
	bricksFolder = folder
	for _, ch in ipairs(folder:GetChildren()) do
		bindContainer(ch)
	end
	track(folder.ChildAdded:Connect(function(ch)
		bindContainer(ch)
	end))
	track(folder.ChildRemoved:Connect(function(ch)
		unbindContainer(ch)
	end))
end

local function findBricks()
	local b = Workspace:FindFirstChild("Bricks")
	if b then
		watchBricks(b)
		return
	end
	track(Workspace.ChildAdded:Connect(function(ch)
		if ch.Name == "Bricks" and not bricksFolder then
			watchBricks(ch)
		end
	end))
end

----------------------------------------------------------------
-- UI
----------------------------------------------------------------
local function applyScale()
	if not scaleObj then return end
	local cam = Workspace.CurrentCamera
	local vs = cam and cam.ViewportSize or Vector2.new(1280, 720)
	local base = math.min(vs.X, vs.Y)
	-- phones ~ smaller min dimension
	local s = 1
	if base < 500 then
		s = 0.72
	elseif base < 700 then
		s = 0.85
	elseif base > 1400 then
		s = 1.05
	end
	scaleObj.Scale = s
end

local function buildUI()
	local old = PlayerGui:FindFirstChild("AntiFloodGui")
	if old then old:Destroy() end

	gui = Instance.new("ScreenGui")
	gui.Name = "AntiFloodGui"
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.IgnoreGuiInset = true
	gui.Parent = PlayerGui

	scaleObj = Instance.new("UIScale")
	scaleObj.Parent = gui
	applyScale()

	-- main panel
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.Size = UDim2.fromOffset(CONFIG.PanelW, CONFIG.PanelH)
	panel.Position = UDim2.new(1, -CONFIG.PanelW - 16, 0.5, -CONFIG.PanelH / 2)
	panel.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
	panel.BackgroundTransparency = 0.08
	panel.BorderSizePixel = 0
	panel.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = panel

	local stroke = Instance.new("UIStroke")
	stroke.Color = CONFIG.Accent
	stroke.Thickness = 1.2
	stroke.Transparency = 0.35
	stroke.Parent = panel

	-- breathing stroke
	task.spawn(function()
		while stroke.Parent do
			local tw = TweenService:Create(stroke, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.55 })
			tw:Play(); tw.Completed:Wait()
			tw = TweenService:Create(stroke, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Transparency = 0.25 })
			tw:Play(); tw.Completed:Wait()
		end
	end)

	-- corner ticks
	local function tick(x, y, w, h)
		local f = Instance.new("Frame")
		f.BackgroundColor3 = CONFIG.Accent
		f.BorderSizePixel = 0
		f.Size = UDim2.fromOffset(w, h)
		f.Position = UDim2.new(0, x, 0, y)
		f.Parent = panel
	end
	tick(6, 6, 14, 2); tick(6, 6, 2, 14)
	tick(CONFIG.PanelW - 20, 6, 14, 2); tick(CONFIG.PanelW - 8, 6, 2, 14)
	tick(6, CONFIG.PanelH - 8, 14, 2); tick(6, CONFIG.PanelH - 20, 2, 14)
	tick(CONFIG.PanelW - 20, CONFIG.PanelH - 8, 14, 2); tick(CONFIG.PanelW - 8, CONFIG.PanelH - 20, 2, 14)

	-- header (drag)
	local header = Instance.new("TextButton")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, 36)
	header.BackgroundTransparency = 1
	header.Text = ""
	header.AutoButtonColor = false
	header.Parent = panel

	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, -50, 1, 0)
	title.Position = UDim2.fromOffset(12, 0)
	title.Font = Enum.Font.Code
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextColor3 = CONFIG.Accent
	title.Text = ""
	title.Parent = header

	-- typewriter title
	task.spawn(function()
		local full = "ANTIFLOOD // TCO"
		for i = 1, #full do
			if not title.Parent then return end
			title.Text = string.sub(full, 1, i) .. "_"
			task.wait(0.03)
		end
		title.Text = full
	end)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.fromOffset(28, 28)
	closeBtn.Position = UDim2.new(1, -34, 0, 4)
	closeBtn.BackgroundColor3 = Color3.fromRGB(30, 34, 40)
	closeBtn.Text = "–"
	closeBtn.Font = Enum.Font.Code
	closeBtn.TextSize = 16
	closeBtn.TextColor3 = CONFIG.Accent
	closeBtn.Parent = panel
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

	-- status
	statusLbl = Instance.new("TextLabel")
	statusLbl.BackgroundTransparency = 1
	statusLbl.Size = UDim2.new(1, -24, 0, 18)
	statusLbl.Position = UDim2.fromOffset(12, 40)
	statusLbl.Font = Enum.Font.Code
	statusLbl.TextSize = 12
	statusLbl.TextXAlignment = Enum.TextXAlignment.Left
	statusLbl.TextColor3 = CONFIG.Accent
	statusLbl.Text = "MONITORING"
	statusLbl.Parent = panel

	local sub = Instance.new("TextLabel")
	sub.BackgroundTransparency = 1
	sub.Size = UDim2.new(1, -24, 0, 16)
	sub.Position = UDim2.fromOffset(12, 58)
	sub.Font = Enum.Font.Code
	sub.TextSize = 10
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextColor3 = Color3.fromRGB(120, 140, 150)
	sub.Text = string.format("TH %d / %ds  ·  confirm before fight", CONFIG.Threshold, CONFIG.WindowSeconds)
	sub.Parent = panel

	-- enable toggle
	local function makeToggle(y, label, initial, cb)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -24, 0, 28)
		btn.Position = UDim2.fromOffset(12, y)
		btn.BackgroundColor3 = Color3.fromRGB(22, 26, 32)
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.Parent = panel
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
		local st = Instance.new("UIStroke")
		st.Color = Color3.fromRGB(40, 50, 60)
		st.Thickness = 1
		st.Parent = btn

		local lab = Instance.new("TextLabel")
		lab.BackgroundTransparency = 1
		lab.Size = UDim2.new(1, -50, 1, 0)
		lab.Position = UDim2.fromOffset(10, 0)
		lab.Font = Enum.Font.Code
		lab.TextSize = 12
		lab.TextXAlignment = Enum.TextXAlignment.Left
		lab.TextColor3 = Color3.fromRGB(200, 210, 220)
		lab.Text = label
		lab.Parent = btn

		local pip = Instance.new("Frame")
		pip.Size = UDim2.fromOffset(14, 14)
		pip.Position = UDim2.new(1, -24, 0.5, -7)
		pip.BorderSizePixel = 0
		pip.Parent = btn
		Instance.new("UICorner", pip).CornerRadius = UDim.new(1, 0)

		local on = initial
		local function paint()
			pip.BackgroundColor3 = on and CONFIG.Accent or Color3.fromRGB(60, 60, 70)
		end
		paint()
		btn.MouseButton1Click:Connect(function()
			on = not on
			paint()
			cb(on)
		end)
		return btn
	end

	makeToggle(82, "SYSTEM ENABLED", true, function(on)
		enabled = on
		setPhase(on and (purge.active and "PURGE" or "MONITOR") or "IDLE")
	end)
	makeToggle(114, "AUTO TELEPORT", CONFIG.AutoTeleport, function(on)
		CONFIG.AutoTeleport = on
	end)
	makeToggle(146, "CHAT WARNINGS", CONFIG.ChatWarn, function(on)
		CONFIG.ChatWarn = on
	end)
	makeToggle(178, "SERVER DELETE", CONFIG.ServerDelete, function(on)
		CONFIG.ServerDelete = on
		purge.serverOk = true
		purge.fails = 0
	end)

	-- sensitivity slider
	local slideLbl = Instance.new("TextLabel")
	slideLbl.BackgroundTransparency = 1
	slideLbl.Size = UDim2.new(1, -24, 0, 16)
	slideLbl.Position = UDim2.fromOffset(12, 214)
	slideLbl.Font = Enum.Font.Code
	slideLbl.TextSize = 11
	slideLbl.TextXAlignment = Enum.TextXAlignment.Left
	slideLbl.TextColor3 = Color3.fromRGB(160, 180, 190)
	slideLbl.Text = "THRESHOLD: " .. CONFIG.Threshold
	slideLbl.Parent = panel

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, -24, 0, 8)
	bar.Position = UDim2.fromOffset(12, 234)
	bar.BackgroundColor3 = Color3.fromRGB(30, 36, 44)
	bar.BorderSizePixel = 0
	bar.Parent = panel
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(math.clamp((CONFIG.Threshold - 20) / 80, 0, 1), 0, 1, 0)
	fill.BackgroundColor3 = CONFIG.Accent
	fill.BorderSizePixel = 0
	fill.Parent = bar
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local sliding = false
	local function setThreshFromX(x)
		local rel = math.clamp(x / bar.AbsoluteSize.X, 0, 1)
		CONFIG.Threshold = math.floor(20 + rel * 80 + 0.5) -- 20..100
		fill.Size = UDim2.new(rel, 0, 1, 0)
		slideLbl.Text = "THRESHOLD: " .. CONFIG.Threshold
		sub.Text = string.format("TH %d / %ds  ·  confirm before fight", CONFIG.Threshold, CONFIG.WindowSeconds)
	end
	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			setThreshFromX(input.Position.X - bar.AbsolutePosition.X)
		end
	end)
	track(UserInputService.InputChanged:Connect(function(input)
		if not sliding then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			setThreshFromX(input.Position.X - bar.AbsolutePosition.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end))

	-- log
	local logTitle = Instance.new("TextLabel")
	logTitle.BackgroundTransparency = 1
	logTitle.Size = UDim2.new(1, -24, 0, 16)
	logTitle.Position = UDim2.fromOffset(12, 256)
	logTitle.Font = Enum.Font.Code
	logTitle.TextSize = 11
	logTitle.TextXAlignment = Enum.TextXAlignment.Left
	logTitle.TextColor3 = Color3.fromRGB(120, 140, 150)
	logTitle.Text = "RECENT"
	logTitle.Parent = panel

	logList = Instance.new("Frame")
	logList.Size = UDim2.new(1, -24, 0, 90)
	logList.Position = UDim2.fromOffset(12, 274)
	logList.BackgroundColor3 = Color3.fromRGB(18, 22, 28)
	logList.BorderSizePixel = 0
	logList.Parent = panel
	Instance.new("UICorner", logList).CornerRadius = UDim.new(0, 6)
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 2)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = logList
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.Parent = logList

	local hint = Instance.new("TextLabel")
	hint.BackgroundTransparency = 1
	hint.Size = UDim2.new(1, -24, 0, 28)
	hint.Position = UDim2.fromOffset(12, CONFIG.PanelH - 40)
	hint.Font = Enum.Font.Code
	hint.TextSize = 10
	hint.TextWrapped = true
	hint.TextXAlignment = Enum.TextXAlignment.Left
	hint.TextColor3 = Color3.fromRGB(90, 110, 120)
	hint.Text = "RightShift toggle · YES only starts delete"
	hint.Parent = panel

	-- scanline during purge
	local scan = Instance.new("Frame")
	scan.Name = "Scan"
	scan.Size = UDim2.new(1, 0, 0, 2)
	scan.Position = UDim2.fromOffset(0, 0)
	scan.BackgroundColor3 = CONFIG.Accent
	scan.BackgroundTransparency = 0.5
	scan.BorderSizePixel = 0
	scan.Visible = false
	scan.Parent = panel
	task.spawn(function()
		while scan.Parent do
			if purge.active then
				scan.Visible = true
				scan.Position = UDim2.new(0, 0, 0, 0)
				local tw = TweenService:Create(scan, TweenInfo.new(0.9, Enum.EasingStyle.Linear), {
					Position = UDim2.new(0, 0, 1, -2),
				})
				tw:Play(); tw.Completed:Wait()
			else
				scan.Visible = false
				task.wait(0.2)
			end
		end
	end)

	-- drag panel
	local dragging, dragStart, startPos
	header.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = panel.Position
		end
	end)
	track(UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local d = input.Position - dragStart
			panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	local panelOpen = true
	closeBtn.MouseButton1Click:Connect(function()
		panelOpen = not panelOpen
		panel.Visible = panelOpen
	end)

	-- CONFIRM PROMPT (center)
	promptFrame = Instance.new("Frame")
	promptFrame.Name = "Prompt"
	promptFrame.Size = UDim2.fromOffset(280, 140)
	promptFrame.Position = UDim2.new(0.5, -140, 0.5, -70)
	promptFrame.BackgroundColor3 = Color3.fromRGB(10, 12, 16)
	promptFrame.BackgroundTransparency = 0.05
	promptFrame.BorderSizePixel = 0
	promptFrame.Visible = false
	promptFrame.ZIndex = 20
	promptFrame.Parent = gui
	Instance.new("UICorner", promptFrame).CornerRadius = UDim.new(0, 10)
	local ps = Instance.new("UIStroke")
	ps.Color = CONFIG.Accent
	ps.Thickness = 1.4
	ps.Parent = promptFrame

	local pTitle = Instance.new("TextLabel")
	pTitle.BackgroundTransparency = 1
	pTitle.Size = UDim2.new(1, -16, 0, 22)
	pTitle.Position = UDim2.fromOffset(8, 8)
	pTitle.Font = Enum.Font.Code
	pTitle.TextSize = 13
	pTitle.TextColor3 = CONFIG.Accent
	pTitle.Text = "LAG MACHINE?"
	pTitle.ZIndex = 21
	pTitle.Parent = promptFrame

	promptLbl = Instance.new("TextLabel")
	promptLbl.BackgroundTransparency = 1
	promptLbl.Size = UDim2.new(1, -16, 0, 48)
	promptLbl.Position = UDim2.fromOffset(8, 32)
	promptLbl.Font = Enum.Font.Code
	promptLbl.TextSize = 12
	promptLbl.TextWrapped = true
	promptLbl.TextColor3 = Color3.fromRGB(200, 210, 220)
	promptLbl.Text = ""
	promptLbl.ZIndex = 21
	promptLbl.Parent = promptFrame

	local function makePromptBtn(text, xScale, color, cb)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0.42, 0, 0, 32)
		b.Position = UDim2.new(xScale, 0, 1, -44)
		b.BackgroundColor3 = color
		b.Text = text
		b.Font = Enum.Font.Code
		b.TextSize = 13
		b.TextColor3 = Color3.fromRGB(10, 12, 16)
		b.ZIndex = 21
		b.Parent = promptFrame
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
		b.MouseButton1Click:Connect(cb)
		return b
	end

	makePromptBtn("YES — FIGHT", 0.05, CONFIG.Accent, function()
		local p = pendingPrompt
		hidePrompt()
		if p then
			startPurge(p.userId)
		end
	end)
	makePromptBtn("NO", 0.53, Color3.fromRGB(60, 70, 80), function()
		pushLog("skipped fight")
		hidePrompt()
	end)

	-- key toggle
	track(UserInputService.InputBegan:Connect(function(input, gp)
		if gp then return end
		if input.KeyCode == CONFIG.ToggleKey then
			panelOpen = not panelOpen
			panel.Visible = panelOpen
		end
	end))

	track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(applyScale))
	local cam = Workspace.CurrentCamera
	if cam then
		track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale))
	end

	setPhase("MONITOR")
	pushLog("system online")
end

----------------------------------------------------------------
-- HEARTBEAT (throttled)
----------------------------------------------------------------
local acc = 0
track(RunService.Heartbeat:Connect(function(dt)
	acc = acc + dt
	if pendingPrompt and now() > pendingPrompt.expires then
		pushLog("prompt timeout")
		hidePrompt()
	end
	if acc < 0.1 then return end -- 10 Hz logic
	acc = 0
	if purge.active then
		stepPurge()
	end
end))

----------------------------------------------------------------
-- CLEANUP
----------------------------------------------------------------
local function cleanup()
	for _, c in ipairs(conns) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(conns)
	for folder in pairs(containerBind) do
		unbindContainer(folder)
	end
	if gui then gui:Destroy() end
	playerState = {}
	purge.active = false
end

if script then
	track(script.Destroying:Connect(cleanup))
end

----------------------------------------------------------------
-- BOOT
----------------------------------------------------------------
buildUI()
findBricks()
setPhase("MONITOR")
print("[AntiFlood] ready — RightShift toggles panel; YES confirms fight")
