-- Custom Chat System (Client)
-- Receives chat messages from the server and displays them as styled
-- system messages with name colors.
-- For players in the Middle East, North Africa, or Russia: also disables the
-- default chat input bar and shows a minimal, scaled, draggable custom
-- textbox that submits messages through the same RemoteEvent.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local LocalizationService = game:GetService("LocalizationService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

if game.CreatorId ~= 4049465436 then
	script:Destroy()
	return
end

local LocalPlayer = Players.LocalPlayer

-- The single RemoteEvent used by the whole system
local remote = ReplicatedStorage:WaitForChild("CustomChatRemote", 10)
if not remote then
	return
end

-- Classic chat name color palette (same 8 colors Roblox's legacy chat used)
local NAME_COLORS = {
	Color3.fromRGB(253, 41, 67), -- red
	Color3.fromRGB(1, 162, 255), -- blue
	Color3.fromRGB(2, 207, 56), -- green
	Color3.fromRGB(175, 89, 225), -- purple
	Color3.fromRGB(252, 220, 107), -- yellow
	Color3.fromRGB(230, 119, 11), -- orange
	Color3.fromRGB(32, 218, 206), -- teal
	Color3.fromRGB(228, 218, 218) -- grey
}

-- Cache of formatted hex strings, keyed by Color3
local HEX_CACHE = {}

-- Rich-text escape replacements, used by escapeRichText
local ESCAPE_MAP = { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;" }

local function getNameColor(player)
	if player.Team then
		return player.Team.TeamColor.Color
	end

	local name = tostring(player.Name or "")
	local value = 0

	for i = 1, string.len(name) do
		local c = string.sub(name, i, i)
		local digit = tonumber(c)

		if digit then
			value += digit
		elseif c >= "a" and c <= "z" then
			value += 10 + string.byte(c) - string.byte("a")
		elseif c == "_" then
			value += 36
		end
	end

	local index = ((value + string.len(name)) % #NAME_COLORS) + 1

	return NAME_COLORS[index]
end

local function toHex(color)
	-- Memoized: the palette colors and team colors repeat constantly, so
	-- each color is only formatted once instead of on every message.
	local cached = HEX_CACHE[color]
	if cached then
		return cached
	end
	local hex = string.format("%02X%02X%02X", math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
	HEX_CACHE[color] = hex
	return hex
end

local function getGeneralChannel()
	local channels = TextChatService:WaitForChild("TextChannels", 10)
	if not channels then
		return nil
	end
	return channels:FindFirstChild("RBXGeneral") or channels:WaitForChild("RBXGeneral", 10)
end

local generalChannel = getGeneralChannel()

local function escapeRichText(text)
	-- Single pass over the string instead of three chained scans
	return (text:gsub("[&<>]", ESCAPE_MAP))
end

-- (The sender sees the native Roblox message; the server blocks native
-- delivery to everyone else and sends only them this styled version.)

-- Display broadcast messages as styled system messages
remote.OnClientEvent:Connect(function(player, message)
	if not player or not generalChannel then
		return
	end

	local nameColor = getNameColor(player)
	local hex = toHex(nameColor)
	local line = string.format(
		"<font color='#%s'>%s:</font> %s",
		hex,
		escapeRichText(player.DisplayName),
		escapeRichText(message)
	)

	-- Native delivery is suppressed, so show the chat bubble ourselves
	local character = player.Character
	if character then
		TextChatService:DisplayBubble(character, message)
	end

	generalChannel:DisplaySystemMessage(line)
end)

-- ========================================================================
-- Region textbox (Middle East, North Africa, Russia)
-- ========================================================================

local CUSTOM_REGIONS = {
	-- Middle East
	"AE", "SA", "QA", "KW", "BH", "OM", "YE", "IQ", "IR", "IL", "JO", "LB", "SY", "PS",
	-- North Africa
	"EG", "MA", "DZ", "TN", "LY", "SD",
	-- Russia
	"RU",
}

local regionOK, region = pcall(function()
	return LocalizationService:GetCountryRegionForPlayerAsync(LocalPlayer)
end)

if not regionOK or not region or not table.find(CUSTOM_REGIONS, region) then
	return -- Player is not in a target region; keep the default chat input
end

-- Disable the default chat input bar
local inputConfig = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
if inputConfig then
	inputConfig.Enabled = false
end

-- Services
local ContextActionService = game:GetService("ContextActionService")

-- Custom Chat Textbox GUI

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RegionChatBox"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 50
screenGui.IgnoreGuiInset = false

local frame = Instance.new("Frame")
frame.Name = "ChatBox"
frame.AnchorPoint = Vector2.new(0, 1)
frame.Position = UDim2.new(0.02, 0, 0.92, 0)
frame.Size = UDim2.new(0.36, 0, 0.055, 0)
frame.BackgroundColor3 = Color3.fromRGB(24, 34, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screenGui

-- Rounded Corners

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1, 0)
corner.Parent = frame

-- Green Outline

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 105, 83)
stroke.Thickness = 1.2
stroke.Transparency = 0.25
stroke.Parent = frame

-- Textbox

local textBox = Instance.new("TextBox")
textBox.Name = "Input"
textBox.AnchorPoint = Vector2.new(0, 0.5)
textBox.Position = UDim2.new(0.055, 0, 0.5, 0)
textBox.Size = UDim2.new(0.77, 0, 0.8, 0)
textBox.BackgroundTransparency = 1
textBox.Text = ""
textBox.PlaceholderText = "To chat click here or press / key"
textBox.TextColor3 = Color3.fromRGB(235, 240, 237)
textBox.PlaceholderColor3 = Color3.fromRGB(130, 145, 137)
textBox.Font = Enum.Font.Gotham
textBox.TextSize = 15
textBox.TextScaled = true
textBox.ClearTextOnFocus = false
textBox.TextXAlignment = Enum.TextXAlignment.Left
textBox.TextYAlignment = Enum.TextYAlignment.Center
textBox.TextWrapped = false
textBox.ClipsDescendants = true
textBox.Parent = frame

local textConstraint = Instance.new("UITextSizeConstraint")
textConstraint.MinTextSize = 11
textConstraint.MaxTextSize = 16
textConstraint.Parent = textBox

-- Send Button

local sendButton = Instance.new("TextButton")
sendButton.Name = "Send"
sendButton.AnchorPoint = Vector2.new(1, 0.5)
sendButton.Position = UDim2.new(0.96, 0, 0.5, 0)
sendButton.Size = UDim2.new(0.15, 0, 0.75, 0)
sendButton.BackgroundTransparency = 1
sendButton.AutoButtonColor = false
sendButton.Text = "Send"
sendButton.TextColor3 = Color3.fromRGB(190, 210, 198)
sendButton.Font = Enum.Font.GothamMedium
sendButton.TextSize = 14
sendButton.TextScaled = true
sendButton.Parent = frame

local sendTextConstraint = Instance.new("UITextSizeConstraint")
sendTextConstraint.MinTextSize = 10
sendTextConstraint.MaxTextSize = 14
sendTextConstraint.Parent = sendButton

-- Parent GUI

screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Sending Messages

local function sendMessage()
	local text = textBox.Text

	if text ~= "" then
		remote:FireServer(text)
		textBox.Text = ""
	end
end

sendButton.MouseButton1Click:Connect(sendMessage)

textBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		sendMessage()
	end
end)

-- PC Slash Key Chat Focus

local function focusChat(actionName, inputState)
	if inputState ~= Enum.UserInputState.Begin then
		return Enum.ContextActionResult.Pass
	end

	-- Don't intercept slash when already typing
	if textBox:IsFocused() then
		return Enum.ContextActionResult.Pass
	end

	textBox:CaptureFocus()

	-- Prevent slash from being inserted
	return Enum.ContextActionResult.Sink
end

ContextActionService:BindActionAtPriority(
	"RegionChatFocus",
	focusChat,
	false,
	Enum.ContextActionPriority.High.Value + 1,
	Enum.KeyCode.Slash
)

-- Draggable GUI

local dragging = false
local dragStart = nil
local startPos = nil

frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		dragging = true
		dragStart = input.Position
		startPos = frame.Position
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then

		dragging = false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging
		and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then

		local delta = input.Position - dragStart

		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)
