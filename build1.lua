-- build1.lua
local util = dofile(minetest.get_modpath("just_ranks").."/util.lua")

local builds = {
    {name="Build1", tag="BUILD1", color="#FFA500"}, -- naranja
    {name="Build2", tag="BUILD2", color="#FFFF00"}, -- amarillo
    {name="Build3", tag="BUILD3", color="#FF4500"}, -- rojo-anaranjado
    {name="Build4", tag="BUILD4", color="#ADFF2F"}, -- verde lima
    {name="Build5", tag="BUILD5", color="#00CED1"}, -- azul turquesa
    {name="Build6", tag="BUILD6", color="#9400D3"}, -- morado
    {name="Build7", tag="BUILD7", color="#FF69B4"}, -- rosa fuerte
    {name="Build8", tag="BUILD8", color="#1E90FF"}, -- azul fuerte
    {name="Build9", tag="BUILD9", color="#8B4513"}, -- marrón
}

-- Función general para asignar cualquier Build del 1 al 9
local function set_build(player, build_index)
    if not builds[build_index] then return end
    local build = builds[build_index]
    local pname = player:get_player_name()
    local meta = player:get_meta()
    meta:set_string("rank", build.name)
    meta:set_string("tag", build.tag)
    meta:set_string("color", build.color)
    meta:set_int("join_time", os.time())
    minetest.set_player_privs(pname, {}) -- sin privs extra
end

-- Registrar comandos /set_build1 ... /set_build9
for i = 1, 9 do
    minetest.register_chatcommand("set_build"..i, {
        description = "Asignar rango "..builds[i].name.." a un jugador",
        privs = {assign_build=true}, -- solo Staff puede asignar
        func = function(name, param)
            local target = minetest.get_player_by_name(param)
            if not target then return false, "Player not found" end
            set_build(target, i)
            local display_name, color = util.get_tagged_name(target)
            minetest.chat_send_all("Player "..minetest.colorize(color, display_name).." has been promoted to "..builds[i].name.." of Just-Craft!")
            return true
        end,
    })
end

-- Panel opcional para ver jugadores Build1–9 con horas y minutos
minetest.register_chatcommand("panel_builds", {
    description = "Mostrar todos los jugadores Builds 1-9",
    privs = {assign_build=true},
    func = function(name, param)
        local players = minetest.get_connected_players()
        local msg = "=== Panel Builds 1-9 ===\n"
        for _, player in ipairs(players) do
            local rank, hours, minutes = util.get_stats(player)
            if string.sub(rank,1,5) == "Build" then
                local display_name, color = util.get_tagged_name(player)
                msg = msg..string.format("%s [%s] - Tiempo jugado: %dh %dm\n", minetest.colorize(color, display_name), rank, hours, minutes)
            end
        end
        minetest.chat_send_player(name, msg)
    end,
})