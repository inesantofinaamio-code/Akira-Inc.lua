local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local mouse = player:GetMouse()

local tool = Instance.new("Tool")
tool.Name = "AutoCommandsTool"
tool.RequiresHandle = false
tool.ToolTip = "Auto Commands"
tool.CanBeDropped = false

local handle = Instance.new("Part")
handle.Name = "Handle"
handle.Size = Vector3.new(0.5, 0.5, 0.5)
handle.BrickColor = BrickColor.new("Bright blue")
handle.Material = Enum.Material.SmoothPlastic
handle.CanCollide = false
handle.Massless = true
handle.Parent = tool

tool.Parent = player.Backpack

player.CharacterAdded:Connect(function(char)
character = char
for _, list in pairs(blockAssignments) do
for _, entry in ipairs(list) do
if entry.connection then entry.connection:Disconnect() end
if entry.highlight then entry.highlight:Destroy() end
end
end
blockAssignments = {}
selectedCommandId = nil
mainFrame.Visible = false
popupFrame.Visible = false
tool:Destroy()
end)

local commands = {}
local blockAssignments = {}
local nextId = 1
local toolEquipped = false
local selectedCommandId = nil
local chatSpamUntil = 0

local restartButton = nil

local debugLines = {}
local debugLabel = nil

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AutoCommandsGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player.PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 130, 0, 160)
mainFrame.Position = UDim2.new(0, 8, 0.5, -80)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 7)
uiCorner.Parent = mainFrame

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 26)
titleBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleBarCorner = Instance.new("UICorner")
titleBarCorner.CornerRadius = UDim.new(0, 7)
titleBarCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -28, 1, 0)
titleLabel.Position = UDim2.new(0, 6, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Auto Commands"
titleLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
titleLabel.TextScaled = true
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

local addButton = Instance.new("TextButton")
addButton.Size = UDim2.new(0, 22, 0, 22)
addButton.Position = UDim2.new(1, -24, 0, 2)
addButton.BackgroundColor3 = Color3.fromRGB(0, 180, 80)
addButton.Text = "+"
addButton.TextColor3 = Color3.fromRGB(255, 255, 255)
addButton.TextScaled = true
addButton.Font = Enum.Font.GothamBold
addButton.BorderSizePixel = 0
addButton.Parent = titleBar

local addBtnCorner = Instance.new("UICorner")
addBtnCorner.CornerRadius = UDim.new(0, 5)
addBtnCorner.Parent = addButton

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -6, 1, -30)
scrollFrame.Position = UDim2.new(0, 3, 0, 28)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 3
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 3)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollFrame

local popupFrame = Instance.new("Frame")
popupFrame.Size = UDim2.new(0, 160, 0, 145)
popupFrame.Position = UDim2.new(0, 145, 0.5, -72)
popupFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
popupFrame.BorderSizePixel = 0
popupFrame.Visible = false
popupFrame.ZIndex = 10
popupFrame.Parent = screenGui

local popupCorner = Instance.new("UICorner")
popupCorner.CornerRadius = UDim.new(0, 7)
popupCorner.Parent = popupFrame

local popupHeader = Instance.new("TextLabel")
popupHeader.Size = UDim2.new(1, 0, 0, 20)
popupHeader.Position = UDim2.new(0, 0, 0, 4)
popupHeader.BackgroundTransparency = 1
popupHeader.Text = "New Command"
popupHeader.TextColor3 = Color3.fromRGB(200, 200, 200)
popupHeader.TextScaled = true
popupHeader.Font = Enum.Font.GothamBold
popupHeader.ZIndex = 11
popupHeader.Parent = popupFrame

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -10, 0, 14)
titleLbl.Position = UDim2.new(0, 5, 0, 26)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "Title:"
titleLbl.TextColor3 = Color3.fromRGB(180, 180, 180)
titleLbl.TextScaled = true
titleLbl.Font = Enum.Font.Gotham
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.ZIndex = 11
titleLbl.Parent = popupFrame

local titleInput = Instance.new("TextBox")
titleInput.Size = UDim2.new(1, -10, 0, 22)
titleInput.Position = UDim2.new(0, 5, 0, 41)
titleInput.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
titleInput.BorderSizePixel = 0
titleInput.Text = ""
titleInput.PlaceholderText = "Enter title..."
titleInput.TextColor3 = Color3.fromRGB(220, 220, 220)
titleInput.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
titleInput.TextScaled = true
titleInput.Font = Enum.Font.Gotham
titleInput.ClearTextOnFocus = false
titleInput.ZIndex = 11
titleInput.Parent = popupFrame

local titleInputCorner = Instance.new("UICorner")
titleInputCorner.CornerRadius = UDim.new(0, 4)
titleInputCorner.Parent = titleInput

local chatLbl = Instance.new("TextLabel")
chatLbl.Size = UDim2.new(1, -10, 0, 14)
chatLbl.Position = UDim2.new(0, 5, 0, 66)
chatLbl.BackgroundTransparency = 1
chatLbl.Text = "Chat text:"
chatLbl.TextColor3 = Color3.fromRGB(180, 180, 180)
chatLbl.TextScaled = true
chatLbl.Font = Enum.Font.Gotham
chatLbl.TextXAlignment = Enum.TextXAlignment.Left
chatLbl.ZIndex = 11
chatLbl.Parent = popupFrame

local textInput = Instance.new("TextBox")
textInput.Size = UDim2.new(1, -10, 0, 22)
textInput.Position = UDim2.new(0, 5, 0, 81)
textInput.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
textInput.BorderSizePixel = 0
textInput.Text = ""
textInput.PlaceholderText = "Enter chat text..."
textInput.TextColor3 = Color3.fromRGB(220, 220, 220)
textInput.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
textInput.TextScaled = true
textInput.Font = Enum.Font.Gotham
textInput.ClearTextOnFocus = false
textInput.ZIndex = 11
textInput.Parent = popupFrame

local textInputCorner = Instance.new("UICorner")
textInputCorner.CornerRadius = UDim.new(0, 4)
textInputCorner.Parent = textInput

local saveButton = Instance.new("TextButton")
saveButton.Size = UDim2.new(0.48, -3, 0, 22)
saveButton.Position = UDim2.new(0, 5, 1, -26)
saveButton.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
saveButton.Text = "Save"
saveButton.TextColor3 = Color3.fromRGB(255, 255, 255)
saveButton.TextScaled = true
saveButton.Font = Enum.Font.GothamBold
saveButton.BorderSizePixel = 0
saveButton.ZIndex = 11
saveButton.Parent = popupFrame

local saveBtnCorner = Instance.new("UICorner")
saveBtnCorner.CornerRadius = UDim.new(0, 4)
saveBtnCorner.Parent = saveButton

local deleteButton = Instance.new("TextButton")
deleteButton.Size = UDim2.new(0.48, -3, 0, 22)
deleteButton.Position = UDim2.new(0.52, 0, 1, -26)
deleteButton.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
deleteButton.Text = "Cancel"
deleteButton.TextColor3 = Color3.fromRGB(255, 255, 255)
deleteButton.TextScaled = true
deleteButton.Font = Enum.Font.GothamBold
deleteButton.BorderSizePixel = 0
deleteButton.ZIndex = 11
deleteButton.Parent = popupFrame

local deleteBtnCorner = Instance.new("UICorner")
deleteBtnCorner.CornerRadius = UDim.new(0, 4)
deleteBtnCorner.Parent = deleteButton

local debugFrame = Instance.new("Frame")
debugFrame.Name = "DebugFrame"
debugFrame.Size = UDim2.new(0, 220, 0, 140)
debugFrame.Position = UDim2.new(0, 8, 1, -148)
debugFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
debugFrame.BorderSizePixel = 0
debugFrame.Visible = false
debugFrame.ZIndex = 5
debugFrame.Parent = screenGui

local debugCorner = Instance.new("UICorner")
debugCorner.CornerRadius = UDim.new(0, 6)
debugCorner.Parent = debugFrame

local debugTitle = Instance.new("TextLabel")
debugTitle.Size = UDim2.new(1, -40, 0, 20)
debugTitle.Position = UDim2.new(0, 6, 0, 2)
debugTitle.BackgroundTransparency = 1
debugTitle.Text = "🛠 Debug Log"
debugTitle.TextColor3 = Color3.fromRGB(255, 200, 0)
debugTitle.TextScaled = true
debugTitle.Font = Enum.Font.GothamBold
debugTitle.TextXAlignment = Enum.TextXAlignment.Left
debugTitle.ZIndex = 6
debugTitle.Parent = debugFrame

local debugClearBtn = Instance.new("TextButton")
debugClearBtn.Size = UDim2.new(0, 34, 0, 16)
debugClearBtn.Position = UDim2.new(1, -38, 0, 3)
debugClearBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
debugClearBtn.Text = "Clear"
debugClearBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
debugClearBtn.TextScaled = true
debugClearBtn.Font = Enum.Font.Gotham
debugClearBtn.BorderSizePixel = 0
debugClearBtn.ZIndex = 6
debugClearBtn.Parent = debugFrame

local debugClearCorner = Instance.new("UICorner")
debugClearCorner.CornerRadius = UDim.new(0, 4)
debugClearCorner.Parent = debugClearBtn

local debugScroll = Instance.new("ScrollingFrame")
debugScroll.Size = UDim2.new(1, -6, 1, -26)
debugScroll.Position = UDim2.new(0, 3, 0, 24)
debugScroll.BackgroundTransparency = 1
debugScroll.BorderSizePixel = 0
debugScroll.ScrollBarThickness = 2
debugScroll.ScrollBarImageColor3 = Color3.fromRGB(80, 80, 80)
debugScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
debugScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
debugScroll.ZIndex = 6
debugScroll.Parent = debugFrame

local debugLayout = Instance.new("UIListLayout")
debugLayout.Padding = UDim.new(0, 1)
debugLayout.SortOrder = Enum.SortOrder.LayoutOrder
debugLayout.Parent = debugScroll

local debugToggleBtn = Instance.new("TextButton")
debugToggleBtn.Size = UDim2.new(0, 22, 0, 16)
debugToggleBtn.Position = UDim2.new(0, 3, 1, 2)
debugToggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
debugToggleBtn.Text = "DBG"
debugToggleBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
debugToggleBtn.TextScaled = true
debugToggleBtn.Font = Enum.Font.Gotham
debugToggleBtn.BorderSizePixel = 0
debugToggleBtn.ZIndex = 5
debugToggleBtn.Parent = mainFrame

local debugToggleCorner = Instance.new("UICorner")
debugToggleCorner.CornerRadius = UDim.new(0, 3)
debugToggleCorner.Parent = debugToggleBtn

debugToggleBtn.MouseButton1Click:Connect(function()
debugFrame.Visible = not debugFrame.Visible
end)

debugClearBtn.MouseButton1Click:Connect(function()
for _, c in ipairs(debugScroll:GetChildren()) do
if c:IsA("TextLabel") then c:Destroy() end
end
debugLines = {}
end)

restartButton = Instance.new("TextButton")
restartButton.Size = UDim2.new(1, -6, 0, 24)
restartButton.Position = UDim2.new(0, 3, 1, 22)
restartButton.BackgroundColor3 = Color3.fromRGB(220, 80, 0)
restartButton.Text = "⚠ Queue Stuck — Tap to Fix"
restartButton.TextColor3 = Color3.fromRGB(255, 255, 255)
restartButton.TextScaled = true
restartButton.Font = Enum.Font.GothamBold
restartButton.BorderSizePixel = 0
restartButton.Visible = false
restartButton.ZIndex = 5
restartButton.Parent = mainFrame

local restartCorner = Instance.new("UICorner")
restartCorner.CornerRadius = UDim.new(0, 4)
restartCorner.Parent = restartButton

restartButton.MouseButton1Click:Connect(function()
debugLog("RESTARTING script entirely...")

for _, list in pairs(blockAssignments) do
for _, entry in ipairs(list) do
if entry.connection then entry.connection:Disconnect() end
if entry.destroyConn then entry.destroyConn:Disconnect() end
if entry.highlight then entry.highlight:Destroy() end
end
end

screenGui:Destroy()
tool:Destroy()

local scripts = player:FindFirstChild("PlayerScripts")
if scripts then
local s = scripts:FindFirstChild("AutoCommandsTool")
if s then
local clone = s:Clone()
clone.Parent = scripts
clone.Disabled = false
end
end
end)

local function debugLog(msg)
local line = string.format("[%.1f] %s", os.clock() % 1000, msg)
table.insert(debugLines, line)
if #debugLines > 30 then table.remove(debugLines, 1) end

local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(1, -4, 0, 14)
lbl.BackgroundTransparency = 1
lbl.Text = line
lbl.TextColor3 = Color3.fromRGB(180, 255, 180)
lbl.TextScaled = true
lbl.Font = Enum.Font.Code
lbl.TextXAlignment = Enum.TextXAlignment.Left
lbl.ZIndex = 7
lbl.LayoutOrder = #debugLines
lbl.Parent = debugScroll

task.defer(function()
debugScroll.CanvasPosition = Vector2.new(0, math.max(0, debugScroll.AbsoluteCanvasSize.Y - debugScroll.AbsoluteSize.Y))
end)

local labels = {}
for _, c in ipairs(debugScroll:GetChildren()) do
if c:IsA("TextLabel") then table.insert(labels, c) end
end
if #labels > 30 then
table.sort(labels, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
labels[1]:Destroy()
end
end

local function getArkenStone()
for _, item in ipairs(player.Backpack:GetChildren()) do
if item:IsA("Tool") and item.Name == "The Arkenstone" then
return item
end
end
local char = player.Character
if char then
for _, item in ipairs(char:GetChildren()) do
if item:IsA("Tool") and item.Name == "The Arkenstone" then
return item
end
end
end
return nil
end

local function equipArkenStone(arken)
local char = player.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if hum and arken then
hum:EquipTool(arken)
end
end

local function sendChat(text)
local sent = false

pcall(function()
if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
local channels = TextChatService:FindFirstChild("TextChannels")
local channel = channels and channels:FindFirstChild("RBXGeneral")
if channel then
local ok = pcall(function() channel:SendAsync(text) end)
if ok then
sent = true
debugLog("OK [TextChatService]: " .. text)
else
chatSpamUntil = os.clock() + 11
debugLog("ERR [TextChatService] spam block set")
end
end
end
end)

if sent then return end

local chatFolder = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
local sayMsg = chatFolder and chatFolder:FindFirstChild("SayMessageRequest")
if sayMsg then
local ok = pcall(function() sayMsg:FireServer(text, "All") end)
if ok then
sent = true
debugLog("OK [LegacyChat]: " .. text)
else
chatSpamUntil = os.clock() + 11
debugLog("ERR [LegacyChat] spam block set")
end
end

if sent then return end

local chatRemote = game:GetService("ReplicatedStorage"):FindFirstChild("SayMessageRequest")
if chatRemote then
local ok = pcall(function() chatRemote:FireServer(text, "All") end)
if ok then
debugLog("OK [DirectRemote]: " .. text)
else
debugLog("ERR [DirectRemote]: all methods failed")
end
else
debugLog("ERR: No chat method found for this game")
end
end

local RunService = game:GetService("RunService")
local lastWatchdogCheck = 0

RunService.Heartbeat:Connect(function()
if not toolEquipped then return end
local now = os.clock()
if (now - lastWatchdogCheck) < 2 then return end
lastWatchdogCheck = now

local oldestWait = 0
for _, item in ipairs(msgQueue) do
local age = now - (item.queuedAt or now)
if age > oldestWait then oldestWait = age end
end

local hasStuckMessages = #msgQueue > 0 and oldestWait > 5 and not workerBusy

if hasStuckMessages then
debugLog("WATCHDOG: " .. #msgQueue .. " msg(s) stuck for " .. string.format("%.0f",oldestWait) .. "s — restarting worker")

for _, item in ipairs(msgQueue) do item.queuedAt = now end
startWorker()

if restartButton then
restartButton.Visible = true
restartButton.Text = "⚠ Traffic was stuck — Fixed"
end
else
if restartButton and restartButton.Visible and not workerBusy and #msgQueue == 0 then
restartButton.Visible = false
end
end

updateStatusLabel()
end)
local function createHighlight(part, isSelected)
local box = Instance.new("SelectionBox")
box.Adornee = part
box.LineThickness = 0.05
box.SurfaceTransparency = 0.55
if isSelected then
box.Color3 = Color3.fromRGB(0, 120, 255)
box.SurfaceColor3 = Color3.fromRGB(0, 120, 255)
else
box.Color3 = Color3.fromRGB(255, 200, 0)
box.SurfaceColor3 = Color3.fromRGB(255, 200, 0)
end
box.Parent = workspace
return box
end

local function updateHighlightsForCommand(cmdId)
local list = blockAssignments[cmdId]
if not list then return end
local isSelected = (selectedCommandId == cmdId)
for _, entry in ipairs(list) do
if entry.highlight then
if isSelected then
entry.highlight.Color3 = Color3.fromRGB(0, 120, 255)
entry.highlight.SurfaceColor3 = Color3.fromRGB(0, 120, 255)
else
entry.highlight.Color3 = Color3.fromRGB(255, 200, 0)
entry.highlight.SurfaceColor3 = Color3.fromRGB(255, 200, 0)
end
end
end
end

local function removeBlockFromCommand(cmdId, part)
local list = blockAssignments[cmdId]
if not list then return end
for i, entry in ipairs(list) do
if entry.part == part then
if entry.connection then entry.connection:Disconnect() end
if entry.destroyConn then entry.destroyConn:Disconnect() end
if entry.highlight then entry.highlight:Destroy() end
table.remove(list, i)
return
end
end
end

local function isPartAssigned(cmdId, part)
local list = blockAssignments[cmdId]
if not list then return false end
for _, entry in ipairs(list) do
if entry.part == part then return true end
end
return false
end

local function clearCommandBlocks(cmdId)
local list = blockAssignments[cmdId]
if not list then return end
for _, entry in ipairs(list) do
if entry.connection then entry.connection:Disconnect() end
if entry.destroyConn then entry.destroyConn:Disconnect() end
if entry.highlight then entry.highlight:Destroy() end
end
blockAssignments[cmdId] = nil
end

local function refreshList()
for _, child in ipairs(scrollFrame:GetChildren()) do
if child:IsA("Frame") then child:Destroy() end
end

for _, cmd in ipairs(commands) do
local cmdId = cmd.id
local isSelected = (selectedCommandId == cmdId)
local blockCount = blockAssignments[cmdId] and #blockAssignments[cmdId] or 0

local row = Instance.new("Frame")
row.Size = UDim2.new(1, 0, 0, 26)
row.BackgroundTransparency = 1
row.LayoutOrder = cmdId
row.Parent = scrollFrame

local cmdBtn = Instance.new("TextButton")
cmdBtn.Size = UDim2.new(1, isSelected and -26 or 0, 1, 0)
cmdBtn.BackgroundColor3 = isSelected
and Color3.fromRGB(0, 100, 220)
or Color3.fromRGB(50, 50, 50)

cmdBtn.Text = blockCount > 0 and (cmd.title .. " [" .. blockCount .. "]") or cmd.title
cmdBtn.TextColor3 = Color3.fromRGB(230, 230, 230)
cmdBtn.TextScaled = true
cmdBtn.Font = Enum.Font.Gotham
cmdBtn.BorderSizePixel = 0
cmdBtn.ClipsDescendants = true
cmdBtn.Parent = row

local cmdBtnCorner = Instance.new("UICorner")
cmdBtnCorner.CornerRadius = UDim.new(0, 4)
cmdBtnCorner.Parent = cmdBtn

if isSelected then
local xBtn = Instance.new("TextButton")
xBtn.Size = UDim2.new(0, 22, 1, 0)
xBtn.Position = UDim2.new(1, -22, 0, 0)
xBtn.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
xBtn.Text = "✕"
xBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
xBtn.TextScaled = true
xBtn.Font = Enum.Font.GothamBold
xBtn.BorderSizePixel = 0
xBtn.Parent = row

local xCorner = Instance.new("UICorner")
xCorner.CornerRadius = UDim.new(0, 4)
xCorner.Parent = xBtn

xBtn.MouseButton1Click:Connect(function()
clearCommandBlocks(cmdId)
for i, c in ipairs(commands) do
if c.id == cmdId then table.remove(commands, i) break end
end
if selectedCommandId == cmdId then selectedCommandId = nil end
refreshList()
end)
end

cmdBtn.MouseButton1Click:Connect(function()
if selectedCommandId == cmdId then
updateHighlightsForCommand(cmdId)
selectedCommandId = nil

if blockAssignments[cmdId] then
for _, entry in ipairs(blockAssignments[cmdId]) do
entry.highlight.Color3 = Color3.fromRGB(255, 200, 0)
entry.highlight.SurfaceColor3 = Color3.fromRGB(255, 200, 0)
end
end
else
if selectedCommandId then
updateHighlightsForCommand(selectedCommandId)
end
selectedCommandId = cmdId
updateHighlightsForCommand(cmdId)
end
refreshList()
end)
end
end

local function assignBlock(part, cmdId)
local cmdText = ""
for _, c in ipairs(commands) do
if c.id == cmdId then cmdText = c.text break end
end

if not blockAssignments[cmdId] then
blockAssignments[cmdId] = {}
end

local isSelected = (selectedCommandId == cmdId)
local box = createHighlight(part, isSelected)

local entry = { part = part, highlight = box, connection = nil, destroyConn = nil }

local debounce = {}
local conn = part.Touched:Connect(function(hit)

local toucher = nil
local current = hit
for _ = 1, 5 do
if not current or not current.Parent then break end
local found = Players:GetPlayerFromCharacter(current.Parent)
if found then toucher = found break end
current = current.Parent
end
if not toucher then return end
if toucher == player then return end

if os.clock() < chatSpamUntil then
debugLog("BLOCKED (spam): touch by " .. toucher.Name)
return
end

local uid = toucher.UserId
local now = os.clock()
if debounce[uid] and (now - debounce[uid]) < 6 then
local remaining = math.ceil(6 - (now - debounce[uid]))
debugLog("COOLDOWN: " .. toucher.Name .. " (" .. remaining .. "s left on this block)")
return
end
debounce[uid] = now
debugLog("COOLDOWN START: " .. toucher.Name .. " — 6s on this block")

local toucherUser = toucher.Name:match("^([^_]+)") or toucher.Name
local toucherDisplayName = toucher.DisplayName:match("^([^_]+)") or toucher.DisplayName

local finalText = cmdText
:gsub("%(user%)", toucherUser)
:gsub("%(player%)", toucherDisplayName)
:gsub("%(name%)", toucherDisplayName)

debugLog("TOUCH: " .. toucherUser .. " → firing: " .. finalText)

task.spawn(function()
pcall(function()
local arken = getArkenStone()
if arken then
local char = player.Character
if char and arken.Parent ~= char then
debugLog("Equipping Arkenstone...")
equipArkenStone(arken)
task.wait(0.05)
end
end
end)

local ok = pcall(function() sendChat(finalText) end)
if ok then
debugLog("✓ SENT: " .. finalText)
else
debugLog("✗ FAILED: " .. finalText)
end
end)
end)

local destroyConn = part.Destroying:Connect(function()
if entry.connection then entry.connection:Disconnect() end
if entry.highlight then entry.highlight:Destroy() end
if entry.destroyConn then entry.destroyConn:Disconnect() end
local list = blockAssignments[cmdId]
if list then
for i, e in ipairs(list) do
if e == entry then table.remove(list, i) break end
end
end
refreshList()
end)

entry.connection = conn
entry.destroyConn = destroyConn
table.insert(blockAssignments[cmdId], entry)
end

tool.Equipped:Connect(function()
toolEquipped = true
character = player.Character
mainFrame.Visible = true
if restartButton then restartButton.Visible = true end
refreshList()
end)

tool.Unequipped:Connect(function()
toolEquipped = false
mainFrame.Visible = false
popupFrame.Visible = false
debugFrame.Visible = false
if restartButton then restartButton.Visible = false end
end)

tool.Activated:Connect(function()
if not selectedCommandId then return end
local target = mouse.Target
if not target or not target:IsA("BasePart") then return end
if Players:GetPlayerFromCharacter(target.Parent) then return end

if isPartAssigned(selectedCommandId, target) then
removeBlockFromCommand(selectedCommandId, target)
else

assignBlock(target, selectedCommandId)
end

refreshList()
end)

addButton.MouseButton1Click:Connect(function()
popupFrame.Visible = not popupFrame.Visible
if popupFrame.Visible then
titleInput.Text = ""
textInput.Text = ""
end
end)

saveButton.MouseButton1Click:Connect(function()
local t = titleInput.Text
local txt = textInput.Text
if t == "" or txt == "" then return end
table.insert(commands, { id = nextId, title = t, text = txt })
nextId = nextId + 1
popupFrame.Visible = false
refreshList()
end)

deleteButton.MouseButton1Click:Connect(function()
popupFrame.Visible = false
titleInput.Text = ""
textInput.Text = ""
end)
