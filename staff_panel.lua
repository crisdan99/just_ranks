-- staff_panel.lua
local util = dofile(minetest.get_modpath("just_ranks").."/util.lua")

-- Comando /staff para abrir panel (solo quien tiene priv staff)
minetest.register_chatcommand("staff", {
    description = "Assign Staff rank to a player (only users with priv 'staff')",
    privs = {staff=true},
    func = function(name, param)
        local formspec = "formspec_version[4]"..
                         "size[6,4]"..
                         "field[0.5,0.5;5,1;player_name;Player Name:;]"..
                         "checkbox[0.5,1.5;priv_kick;Kick;true]"..
                         "checkbox[0.5,2;priv_mute;Mute;true]"..
                         "button_exit[2,3;2,1;assign;Assign Staff]"
        minetest.show_formspec(name, "just_ranks:staff_panel", formspec)
    end
})

-- Callback del formspec para asignar Staff
minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "just_ranks:staff_panel" then return end

    local moderator_name = player:get_player_name()
    local target_name = fields.player_name

    if fields.assign and target_name ~= "" then
        local target = minetest.get_player_by_name(target_name)
        if not target then
            minetest.chat_send_player(moderator_name, "Player not found!")
            return
        end

        -- Asignar meta del rango
        local meta = target:get_meta()
        meta:set_string("rank", "Staff")
        meta:set_string("tag", "STAFF")
        meta:set_string("color", "#00FF00")  -- verde

        -- Asignar privs según checkboxes
        local privs = target:get_player_privs()
        if fields.priv_kick then privs.kick = true end
        if fields.priv_mute then privs.mute = true end
        target:set_player_privs(privs)

        -- Mensaje global en inglés
        minetest.chat_send_all(
            "Player ["..target_name.."] has been promoted to Staff of Just-Craft, congratulations!"
        )
    end
end)