-- owner.lua
local util = dofile(minetest.get_modpath("just_ranks").."/util.lua")

local owner = {}

owner.name = "Owner"
owner.tag = "OWNER"
owner.color = "#000000" -- negro

--------------------------------------------------
-- Función para obtener TODOS los privilegios
--------------------------------------------------

local function get_all_privs()
    local privs = {}
    for priv,_ in pairs(minetest.registered_privileges) do
        privs[priv] = true
    end
    return privs
end

--------------------------------------------------
-- Función para asignar Owner
--------------------------------------------------

function owner.set_owner(player)
    local pname = player:get_player_name()
    local meta = player:get_meta()

    meta:set_string("rank", owner.name)
    meta:set_string("tag", owner.tag)
    meta:set_string("color", owner.color)
    meta:set_int("join_time", os.time())

    -- Dar TODOS los privilegios existentes
    minetest.set_player_privs(pname, get_all_privs())
end

--------------------------------------------------
-- Comando para asignar Owner
--------------------------------------------------

minetest.register_chatcommand("set_owner", {
    description = "Asignar rango Owner a un jugador",
    privs = {server=true}, -- solo Owner puede usarlo
    func = function(name, param)

        if param == "" then
            return false, "Usage: /set_owner <player>"
        end

        local target = minetest.get_player_by_name(param)
        if not target then
            return false, "Player not found"
        end

        owner.set_owner(target)

        minetest.chat_send_all(
            "Player ["..param.."] has been promoted to Owner of Just-Craft!"
        )

        return true
    end,
})

--------------------------------------------------
-- Panel Owner
--------------------------------------------------

minetest.register_chatcommand("panel_owner", {
    description = "Mostrar panel completo (Owner only)",
    privs = {server=true},
    func = function(name, param)

        local players = minetest.get_connected_players()
        local msg = "=== Panel Owner ===\n\n"

        for _, player in ipairs(players) do
            local rank, hours, minutes = util.get_stats(player)
            local display_name, color = util.get_tagged_name(player)

            msg = msg ..
                string.format(
                    "%s [%s] - Tiempo: %dh %dm\n",
                    minetest.colorize(color, display_name),
                    rank,
                    hours,
                    minutes
                )
        end

        minetest.chat_send_player(name, msg)

        return true
    end
})