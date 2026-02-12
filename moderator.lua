-- moderator.lua
local util = dofile(minetest.get_modpath("just_ranks").."/util.lua")

local moderator = {}

moderator.name = "Moderator"
moderator.tag = "MODERATOR"
moderator.color = "#FF0000" -- rojo

-- Privilegios del Moderator
moderator.privs = {
    fly=true,
    fast=true,
    kick=true,
    ban=true,
    mute=true,
    tp=true,
    areas=true,

    -- Permisos de jerarquía
    assign_staff=true,
    assign_guardian=true,
    assign_build=true,
    remove_rank=true,
}

-- Función para asignar Moderator
function moderator.set_moderator(player)
    local pname = player:get_player_name()
    local meta = player:get_meta()

    meta:set_string("rank", moderator.name)
    meta:set_string("tag", moderator.tag)
    meta:set_string("color", moderator.color)
    meta:set_int("join_time", os.time())

    minetest.set_player_privs(pname, moderator.privs)
end

-- Solo Owner puede nombrar Moderator
minetest.register_chatcommand("set_moderator", {
    description = "Assign Moderator rank",
    privs = {server=true}, -- solo Owner
    func = function(name, param)
        if param == "" then
            return false, "Specify a player name."
        end

        local target = minetest.get_player_by_name(param)
        if not target then
            return false, "Player not found."
        end

        moderator.set_moderator(target)

        minetest.chat_send_all(
            "*** ["..moderator.tag.."] "..param.." is now a Moderator of Just-Craft."
        )

        return true
    end,
})

-- Panel Moderator
minetest.register_chatcommand("panel_moderator", {
    description = "Show Moderator panel",
    privs = {kick=true},
    func = function(name)

        local players = minetest.get_connected_players()
        local msg = "=== Moderator Panel ===\n"

        for _, player in ipairs(players) do
            local rank, hours, minutes = util.get_stats(player)
            local display_name, color = util.get_tagged_name(player)

            msg = msg ..
                string.format(
                    "%s [%s] - %dh %dm\n",
                    minetest.colorize(color, display_name),
                    rank,
                    hours,
                    minutes
                )
        end

        minetest.chat_send_player(name, msg)
        return true
    end,
})