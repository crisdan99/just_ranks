local util = {}

-- =========================
-- CONTROL DE JOINS
-- =========================

util.joined_players = {}

-- =========================
-- OBTENER NOMBRE CON TAG
-- =========================

function util.get_tagged_name(player)

    if type(player) == "string" then
        player = minetest.get_player_by_name(player)
    end

    if not player then
        return "Unknown", "#FFFFFF"
    end

    local meta = player:get_meta()
    local tag = meta:get_string("tag")
    local color = meta:get_string("color")

    if tag == "" then tag = "Player" end
    if color == "" then color = "#FFFFFF" end

    local name = player:get_player_name()

    return "[" .. tag .. "]" .. name, color
end

-- =========================
-- TIEMPO DE JUEGO
-- =========================

function util.update_playtime(player, leaving)

    if type(player) == "string" then
        player = minetest.get_player_by_name(player)
    end

    if not player then return end

    local meta = player:get_meta()
    local pname = player:get_player_name()

    local join_time = meta:get_int("join_time")
    local total_time = meta:get_int("time_total")
    local now = os.time()

    if leaving then

        if join_time and join_time > 0 then
            local session = math.floor((now - join_time) / 60)
            meta:set_int("time_total", total_time + session)
        end

        util.joined_players[pname] = nil

    else
        meta:set_int("join_time", now)
    end
end

-- =========================
-- MENSAJE JOIN PERSONALIZADO
-- =========================

local function custom_join_msg(player)

    if not player then return end

    local pname = player:get_player_name()

    if util.joined_players[pname] then
        return
    end

    local display_name, color = util.get_tagged_name(player)

    minetest.chat_send_all(
        "*** " .. minetest.colorize(color, display_name) .. " joined server"
    )

    util.joined_players[pname] = true
end

minetest.register_on_joinplayer(function(player)

    util.update_playtime(player, false)

    -- pequeño delay seguro
    minetest.after(0.2, function()
        if player and player:get_player_name() then
            custom_join_msg(player)
        end
    end)
end)

minetest.register_on_leaveplayer(function(player)
    util.update_playtime(player, true)
end)

-- =========================
-- CHAT PERSONALIZADO
-- =========================

minetest.register_on_chat_message(function(name, message)

    -- NO interceptar comandos
    if message:sub(1,1) == "/" then
        return false
    end

    local player = minetest.get_player_by_name(name)
    if not player then return false end

    local display_name, color = util.get_tagged_name(player)

    minetest.chat_send_all(
        minetest.colorize(color, display_name) .. ": " .. message
    )

    return true
end)

-- =========================
-- ESTADÍSTICAS
-- =========================

function util.get_stats(player_or_name)

    local player

    if type(player_or_name) == "string" then
        player = minetest.get_player_by_name(player_or_name)
    else
        player = player_or_name
    end

    if not player then
        return "Ninguno", 0, 0
    end

    local meta = player:get_meta()

    local rank = meta:get_string("rank")
    if rank == "" then
        rank = "Ninguno"
    end

    local total_minutes = meta:get_int("time_total")

    -- sumar sesión actual SIN usar is_player_connected
    local join_time = meta:get_int("join_time")
    if join_time and join_time > 0 then
        total_minutes = total_minutes +
            math.floor((os.time() - join_time) / 60)
    end

    local hours = math.floor(total_minutes / 60)
    local minutes = total_minutes % 60

    return rank, hours, minutes
end

return util