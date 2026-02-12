-- guardian.lua
local util = dofile(minetest.get_modpath("just_ranks").."/util.lua")

local guardian = {}

guardian.name = "Guardian"
guardian.tag = "GUARDIAN"
guardian.color = "#0000FF" -- azul
guardian.privs = {
    fast=true, -- solo correr rápido
}

-- Función para asignar Guardian a un jugador
function guardian.set_guardian(player)
    local pname = player:get_player_name()
    local meta = player:get_meta()
    meta:set_string("rank", guardian.name)
    meta:set_string("tag", guardian.tag)
    meta:set_string("color", guardian.color)
    meta:set_int("join_time", os.time())

    -- Dar los privs definidos
    minetest.set_player_privs(pname, guardian.privs)
end

-- Comando para asignar Guardian (solo los que tengan el priv "assign_guardian")
minetest.register_chatcommand("set_guardian", {
    description = "Asignar rango Guardian a un jugador",
    privs = {assign_guardian=true},
    func = function(name, param)
        local target = minetest.get_player_by_name(param)
        if not target then
            return false, "Player not found"
        end
        guardian.set_guardian(target)
        minetest.chat_send_all(
            "Player ["..param.."] has been promoted to Guardian of Just-Craft!"
        )
        return true
    end,
})

-- Panel Guardian: muestra jugadores Guardian conectados con horas y minutos
minetest.register_chatcommand("panel_guardian", {
    description = "Mostrar panel de Guardian",
    privs = {fast=true}, -- solo Guardian o quien tenga fast puede usarlo
    func = function(name, param)
        local players = minetest.get_connected_players()
        local msg = "=== Panel Guardian ===\n"
        for _, player in ipairs(players) do
            local rank, hours, minutes = util.get_stats(player)
            if rank == "Guardian" then
                local display_name, color = util.get_tagged_name(player)
                msg = msg..string.format("%s [%s] - Tiempo jugado: %dh %dm\n", minetest.colorize(color, display_name), rank, hours, minutes)
            end
        end
        minetest.chat_send_player(name, msg)
    end,
})