-- build10.lua
local util = dofile(minetest.get_modpath("just_ranks").."/util.lua")

local build10 = {}
build10.name = "Build10"
build10.tag = "BUILD10"
build10.color = "#C0C0C0" -- plateado/gris
build10.privs = {} -- sin privs, se dará manualmente

-- Función para asignar Build10
function build10.set_build(player)
    local pname = player:get_player_name()
    local meta = player:get_meta()
    meta:set_string("rank", build10.name)
    meta:set_string("tag", build10.tag)
    meta:set_string("color", build10.color)
    meta:set_int("join_time", os.time())
    minetest.set_player_privs(pname, build10.privs) -- sin privs, se asigna manualmente
end

-- Comando para asignar Build10 (solo Staff con assign_build)
minetest.register_chatcommand("set_build10", {
    description = "Asignar rango Build10 a un jugador (Staff only)",
    privs = {assign_build=true},
    func = function(name, param)
        local target = minetest.get_player_by_name(param)
        if not target then return false, "Player not found" end
        build10.set_build(target)
        local display_name, color = util.get_tagged_name(target)
        minetest.chat_send_all("Player "..minetest.colorize(color, display_name).." has been promoted to Build10 of Just-Craft!")
        return true
    end,
})

-- Panel Build10
minetest.register_chatcommand("panel_build10", {
    description = "Mostrar panel Build10",
    privs = {assign_build=true},
    func = function(name, param)
        local players = minetest.get_connected_players()
        local msg = "=== Panel Build10 ===\n"
        for _, player in ipairs(players) do
            local rank, hours, minutes = util.get_stats(player)
            if rank == "Build10" then
                local display_name, color = util.get_tagged_name(player)
                msg = msg..string.format("%s [%s] - Tiempo jugado: %dh %dm\n", minetest.colorize(color, display_name), rank, hours, minutes)
            end
        end
        minetest.chat_send_player(name, msg)
    end,
})