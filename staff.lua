-- staff.lua
local util = dofile(minetest.get_modpath("just_ranks").."/util.lua")

local staff = {}

staff.name = "Staff"
staff.tag = "STAFF"
staff.color = "#00FF00" -- verde
staff.privs = {
    kick=true,
    mute=true,
    assign_build=true, -- Priv especial: solo puede asignar rangos Build
}

-- Función para asignar Staff a un jugador
function staff.set_staff(player)
    local pname = player:get_player_name()
    local meta = player:get_meta()
    meta:set_string("rank", staff.name)
    meta:set_string("tag", staff.tag)
    meta:set_string("color", staff.color)
    meta:set_int("join_time", os.time())

    -- Dar los privs definidos
    minetest.set_player_privs(pname, staff.privs)
end

-- Comando para asignar Staff (solo los que tengan el priv "assign_staff")
minetest.register_chatcommand("set_staff", {
    description = "Asignar rango Staff a un jugador",
    privs = {assign_staff=true},
    func = function(name, param)
        local target = minetest.get_player_by_name(param)
        if not target then
            return false, "Player not found"
        end
        staff.set_staff(target)
        minetest.chat_send_all(
            "Player ["..param.."] has been promoted to Staff of Just-Craft, congratulations!"
        )
        return true
    end,
})

-- Panel Staff: muestra jugadores con rangos Build conectados, con horas y minutos
minetest.register_chatcommand("panel_staff", {
    description = "Mostrar panel de Staff (Builds only)",
    privs = {assign_build=true}, -- solo Staff puede usarlo
    func = function(name, param)
        local players = minetest.get_connected_players()
        local msg = "=== Panel Staff ===\n"
        for _, player in ipairs(players) do
            local rank, hours, minutes = util.get_stats(player)
            if string.sub(rank, 1, 5) == "Build" then
                local display_name, color = util.get_tagged_name(player)
                msg = msg..string.format("%s [%s] - Tiempo jugado: %dh %dm\n", minetest.colorize(color, display_name), rank, hours, minutes)
            end
        end
        minetest.chat_send_player(name, msg)
    end,
})