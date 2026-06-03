-- name: Private Messages
-- description: Adds a private messaging command into sm64coopdx. (Since there isn't one.)
-- category: Utility
-- author: jsaucer3

local function command_msg(msg)
    local first_space = string.find(msg, " ")
    if not first_space then
        djui_chat_message_create("Usage: /msg [NAME|ID] [message]")
        return true
    end

    local target_str = string.sub(msg, 1, first_space - 1)
    local message_body = string.sub(msg, first_space + 1)

    message_body = string.gsub(message_body, "^%s*(.-)%s*$", "%1")
    if message_body == "" then
        djui_chat_message_create("Usage: /msg [NAME|ID] [message]")
        return true
    end

    local target_player = nil
    local target_id = tonumber(target_str)

    for i = 0, (MAX_PLAYERS - 1) do
        if gNetworkPlayers[i] and gNetworkPlayers[i].connected then
            if target_id and gNetworkPlayers[i].globalIndex == target_id then
                target_player = gNetworkPlayers[i]
                break
            elseif string.find(string.lower(gNetworkPlayers[i].name), string.lower(target_str), 1, true) then
                target_player = gNetworkPlayers[i]
                break
            end
        end
    end

    if not target_player then
        djui_chat_message_create("Player '" .. target_str .. "' not found.")
        return true
    end

    local local_player = gNetworkPlayers[0]

    local outgoing_msg = string.format("[PM to %s]: %s", target_player.name, message_body)
    local incoming_msg = string.format("[PM from %s]: %s", local_player.name, message_body)

    djui_chat_message_create(outgoing_msg)

    if target_player.localIndex ~= 0 then
        local packet = {
            isPrivateMessageMod = true,
            msg = incoming_msg
        }
        network_send_to(target_player.localIndex, false, packet)
    end

    return true
end

local function on_packet_receive(packet)
    if packet and packet.isPrivateMessageMod and packet.msg then
        djui_chat_message_create(packet.msg)
    end
end

hook_chat_command("msg", "[NAME|ID] [message] - Send a private message", command_msg)
hook_event(HOOK_ON_PACKET_RECEIVE, on_packet_receive)
