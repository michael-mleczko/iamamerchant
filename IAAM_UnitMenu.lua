local AddonName, IAAM = ...

--============================================================
--
--             IAAM.MENU
--
--  Adds "Show shop" to the menu that opens when right-clicking a player:
--  their portrait (target, focus, party, raid), their name in the chat,
--  the channel member list, the guild and community member lists.
--
--  Blizzard tags these menus "MENU_UNIT_<menu name>" (see
--  UnitPopupManager:OpenMenu in Blizzard_UnitPopupShared). Addons extend
--  them with Menu.ModifyMenu, which doesn't taint the other entries.
--
--  contextData.name and contextData.surname hold the player's name. For
--  menus of a unit they come from UnitNameUnmodified and can be secret
--  values when names are restricted; the entry is left out then.
--

IAAM.MENU = {}

IAAM.MENU.TAGS = {
    "MENU_UNIT_SELF",                     -- only in debug mode
    "MENU_UNIT_PLAYER",
    "MENU_UNIT_PARTY",
    "MENU_UNIT_RAID_PLAYER",
    "MENU_UNIT_RAID",
    "MENU_UNIT_FOCUS",
    "MENU_UNIT_FRIEND",                   -- player names in the chat, friends list
    "MENU_UNIT_CHAT_ROSTER",              -- channel member list
    "MENU_UNIT_GUILD",
    "MENU_UNIT_COMMUNITIES_GUILD_MEMBER",
    "MENU_UNIT_COMMUNITIES_WOW_MEMBER",
    "MENU_UNIT_RECENT_ALLY",
}

--
-- Returns the player's name in the form addon messages use, or nil if
-- the menu is not about a player whose shop can be opened.
--
function IAAM.MENU.GetPlayerName(ContextData)
    if type(ContextData) ~= "table" then
        return nil
    end
    local Name, Surname, Unit = ContextData.name, ContextData.surname, ContextData.unit
    if IAAM.CORE.IsSecret(Name) or IAAM.CORE.IsSecret(Surname) or IAAM.CORE.IsSecret(Unit) then
        return nil
    end
    if type(Name) ~= "string" or Name == "" then
        return nil
    end
    if Unit and not UnitIsPlayer(Unit) then
        return nil
    end
    local FullName
    if type(Surname) == "string" and Surname ~= "" then
        FullName = IAAM.CORE.JoinName(Name, Surname)
    else
        FullName = IAAM.NET.ResolveName(Name)
    end
    if FullName == nil or (IAAM.NET.IsSelf(FullName) and not IAAM.DEBUG.Enabled) then
        return nil
    end
    return FullName
end

function IAAM.MENU.AddEntry(Owner, RootDescription, ContextData)
    local Name = IAAM.MENU.GetPlayerName(ContextData)
    if Name == nil then
        return
    end
    local Text = "Show shop"
    local Peer = IAAM.NET.Peers[Name]
    if Peer and Peer.Reachable and (Peer.NumItems or 0) > 0 then
        Text = Text.." ("..Peer.NumItems..(Peer.NumItems == 1 and " item)" or " items)")
    end
    RootDescription:CreateDivider()
    RootDescription:CreateTitle("IAmAMerchant")
    RootDescription:CreateButton(Text, function()
        IAAM.VW.OpenShop(Name)
    end)
end

function IAAM.MENU.Init()
    if Menu == nil or Menu.ModifyMenu == nil then
        return
    end
    for _, Tag in ipairs(IAAM.MENU.TAGS) do
        Menu.ModifyMenu(Tag, IAAM.MENU.AddEntry)
    end
end
