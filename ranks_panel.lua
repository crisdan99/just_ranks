-- ranks_panel.lua
local util = dofile(minetest.get_modpath("just_ranks").."/util.lua")

-- Comando /moderator para abrir panel (solo Owner con priv moderator)
minetest.register_chatcommand("moderator", {
    description = "Assign Moderator rank to a player (Owner only)",
    privs = {moderator=true},
    func = function(name, param)
        local formspec = "formspec_version[4]"..
                         "size[6,4]"..
                         "field[0.5,0.5;5,1;player_name;Player Name:;]"..
                         "checkbox[0.5,1.5;priv_kick;Kick;true]"..
                         "checkbox[0.5,2;priv_mute;Mute;true]"..
                         "button_exit[2,3;2,1;assign;Assign Moderator]"
        minetest.show_formspec(name, "just_ranks:moderator_panel", formspec)
    end
})

-- Callback del formspec para asignar rango
minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "just_ranks:moderator_panel" then return end

    local owner_name = player:get_player_name()
    local target_name = fields.player_name

    if fields.assign and target_name ~= "" then
        local target = minetest.get_player_by_name(target_name)
        if not target then
            minetest.chat_send_player(owner_name, "Player not found!")
            return
        end

        -- Asignar meta del rango
        local meta = target:get_meta()
        meta:set_string("rank", "Moderator")
        meta:set_string("tag", "MODERATOR")
        meta:set_string("color", "#FF0000")  -- rojo

        -- Asignar privs según checkboxes
        local privs = target:get_player_privs()
        if fields.priv_kick then privs.kick = true end
        if fields.priv_mute then privs.mute = true end
        target:set_player_privs(privs)

        -- Mensaje global
        minetest.chat_send_all(
            "Player ["..target_name.."] has been promoted to Moderator of Just-Craft, congratulations!"
        )
    end
end)