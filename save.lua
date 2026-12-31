-- Custom Chat System (Server)
-- Captures player chat messages, filters them, and sends them to all clients
-- to be displayed as styled system messages.

local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if game.CreatorId ~= 4049465436 then
	script:Destroy()
	return
end

-- The whole system uses a single RemoteEvent:
--   Server -> Clients: FireAllClients(player, message) to broadcast styled messages
--   Client -> Server: FireServer(text) to submit a message from the custom region textbox
local remote = ReplicatedStorage:WaitForChild("CustomChatRemote", 30)

if not remote then
	warn("CustomChatServer: CustomChatRemote not found, chat system disabled")
	return
end

-- Suppress the native delivery of player messages so the default chat window
-- copy doesn't appear next to the styled version this system broadcasts.
-- (Player.Chatted still fires, so messages are still captured above.)
local TextChatService = game:GetService("TextChatService")

local function suppressChannel(channel)
	if not channel:IsA("TextChannel") then
		return
	end
	-- Only block channels that carry player messages; leave system and
	-- whisper channels delivering normally.
	if channel.Name == "RBXGeneral" or channel.Name:sub(1, 7) == "RBXTeam" then
		channel.ShouldDeliverCallback = function(message, textSource)
			-- Deliver only to the sender. The sender's client shows their raw
			-- text locally the moment they hit enter; the server's filtered
			-- echo is what replaces it. Blocking the sender too left them stuck
			-- with the unfiltered local copy while everyone else saw the
			-- filtered styled version.
			return message.TextSource ~= nil and textSource.UserId == message.TextSource.UserId
		end
	end
end

local textChannels = TextChatService:FindFirstChild("TextChannels")
	or TextChatService:WaitForChild("TextChannels", 30)
if textChannels then
	for _, channel in textChannels:GetChildren() do
		suppressChannel(channel)
	end
	-- Team channels are created/removed dynamically while teams are in use
	textChannels.ChildAdded:Connect(suppressChannel)
else
	warn("CustomChatServer: TextChannels not found, native messages may duplicate")
end

local function filterMessage(message, player)
	-- Filter the message so it's safe to display to other players.
	-- NOTE: GetNonChatStringForBroadcastAsync is the only valid broadcast
	-- filtering method on TextFilterResult; the chat-specific ones are
	-- deprecated (chat filtering is handled internally by TextChatService).
	local success, result = pcall(function()
		local filtered = TextService:FilterStringAsync(message, player.UserId)
		return filtered:GetNonChatStringForBroadcastAsync()
	end)

	if success then
		return result
	end

	return ""
end

local function broadcast(player, message, includeSender)
	-- Don't render empty messages
	if message == "" then
		return
	end

	-- Strip any rich-text tags the player tried to include (keeps formatting controlled by our system only)
	local cleaned = message:gsub("<[^<>]->", "")
	local filtered = filterMessage(cleaned, player)

	if filtered == "" then
		return
	end

	-- Messages sent through the native chat skip the sender: they already
	-- see the native Roblox message (with its automatic bubble), so they
	-- would otherwise get a duplicate.
	-- Messages sent through the custom region textbox include the sender:
	-- those bypass TextChatService, so the styled version is the only copy
	-- the sender will ever see.
	for _, recipient in Players:GetPlayers() do
		if includeSender or recipient ~= player then
			remote:FireClient(recipient, player, filtered)
		end
	end
end

-- Messages submitted through the custom region textbox GUI
local lastMessage = {}
remote.OnServerEvent:Connect(function(player, message)
	-- Validate the message is a reasonable string
	if type(message) ~= "string" then
		return
	end

	-- Basic rate limit: ignore messages sent less than 0.5s apart
	local now = os.clock()
	if lastMessage[player] and now - lastMessage[player] < 0.5 then
		return
	end
	lastMessage[player] = now

	broadcast(player, message:sub(1, 200), true)
end)

Players.PlayerRemoving:Connect(function(player)
	lastMessage[player] = nil
end)

local function onPlayerAdded(player)
	player.Chatted:Connect(function(message)
		broadcast(player, message)
	end)
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
