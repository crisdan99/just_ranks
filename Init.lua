-- init.lua
-- Just Ranks Mod

just_ranks = {}

-- Cargar util.lua
dofile(minetest.get_modpath("just_ranks").."/util.lua")

--------------------------------------------------
-- REGISTRAR PRIVILEGIOS PERSONALIZADOS
--------------------------------------------------

minetest.register_privilege("assign_staff", {
    description = "Can assign Staff rank",
    give_to_singleplayer = false
})

minetest.register_privilege("assign_guardian", {
    description = "Can assign Guardian rank",
    give_to_singleplayer = false
})

minetest.register_privilege("assign_build", {
    description = "Can assign Build ranks",
    give_to_singleplayer = false
})

minetest.register_privilege("remove_rank", {
    description = "Can remove player rank",
    give_to_singleplayer = false
})

--------------------------------------------------
-- Cargar rangos (DESPUÉS de registrar privs)
--------------------------------------------------

dofile(minetest.get_modpath("just_ranks").."/owner.lua")
dofile(minetest.get_modpath("just_ranks").."/moderator.lua")
dofile(minetest.get_modpath("just_ranks").."/staff.lua")
dofile(minetest.get_modpath("just_ranks").."/guardian.lua")
dofile(minetest.get_modpath("just_ranks").."/build1.lua")
dofile(minetest.get_modpath("just_ranks").."/build10.lua")

--------------------------------------------------
-- SISTEMA BASE
--------------------------------------------------

local default_privs = {
    interact = true,
    shout = true,
}

function just_ranks.remove_rank(player)
    local pname = player:get_player_name()
    local meta = player:get_meta()

    meta:set_string("rank", "Player")
    meta:set_string("tag", "")
    meta:set_string("color", "#FFFFFF")
    meta:set_int("join_time", os.time())

    minetest.set_player_privs(pname, default_privs)
end

minetest.register_chatcommand("remove_rank", {
    description = "Remove rank from a player",
    privs = {remove_rank = true},
    func = function(name, param)
        if param == "" then
            return false, "Usage: /remove_rank <player>"
        end

        local target = minetest.get_player_by_name(param)
        if not target then
            return false, "Player not found"
        end

        just_ranks.remove_rank(target)

        minetest.chat_send_all(
            "Player ["..param.."] is now a normal player."
        )

        return true
    end,
})

minetest.log("action", "[Just Ranks] Mod cargado correctamente")