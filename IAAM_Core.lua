local AddonName, IAAM = ...

_G.IAAM = IAAM

--============================================================
--============================================================
--
--             Variables
--
IAAM.CORE    = {}
-- The version is read from the TOC file, so it's only maintained there
IAAM.VERSION = C_AddOns.GetAddOnMetadata(AddonName, "Version") or "unknown"

--
-- Labels shown in the key bindings menu. The game looks them up as
-- global variables named BINDING_NAME_<binding name from Bindings.xml>,
-- so these must stay global.
--
BINDING_NAME_OPENPLAYER          = "Open vendor window"
BINDING_NAME_OPENMERCHANTTRACKER = "Open merchant tracker"
BINDING_NAME_OPENTARGET          = "Open target's shop"

--============================================================
--============================================================
--
--             Global functions
--

--============================================================
--
--             IAAM.CORE.AddItem()
--
function IAAM.CORE.AddItem(Table, Link, StackSize, Price, Quantity)
    IAAM.DEBUG.Print(false, "IAAM.CORE.AddItem(", Table, ", "..Link..", "..StackSize..", "..Price..", "..Quantity..")")
    Table[""..Link]           = {}
    Table[""..Link].Link      = Link
    Table[""..Link].StackSize = StackSize
    Table[""..Link].Price     = Price
    Table[""..Link].Quantity  = Quantity
    IAAM.CORE.QueryItemInfo(Table[""..Link])
end

--============================================================
--
--             IAAM.CORE.UpdateList()
--
function IAAM.CORE.UpdateList()
    for k, v in pairs(IAAM_Character.ItemsForSale) do
        v.Quantity = C_Item.GetItemCount(v.Link, true, true)
    end
end

--=============================================================
--
--             IAAM.CORE.IsValidUnitID()
--
function IAAM.CORE.IsValidUnitID(UnitID)
    return UnitIsPlayer(UnitID) and UnitExists(UnitID) and UnitIsFriend("player", UnitID)
end

--=============================================================
--
--             IAAM.CORE.IsValidName()
--
function IAAM.CORE.IsValidName(UnitName)
    return UnitName ~= _G["UNKNOWN"] and UnitName ~= _G["UNKNOWNOBJECT"]
end

--============================================================
--
--             Shop name
--
--  A name for the own shop, shown to other players above the character
--  name. At most 64 characters; also limited to 160 bytes, so that it
--  fits into one addon message together with the other HELLO fields.
--

IAAM.CORE.MAX_SHOP_NAME_LETTERS = 64
IAAM.CORE.MAX_SHOP_NAME_BYTES   = 160

--
-- Removes escape sequences ("|") and control characters, trims spaces
-- and cuts the text to the limits. Returns nil for an empty name.
--
function IAAM.CORE.CleanShopName(Text)
    if type(Text) ~= "string" then
        return nil
    end
    -- Whole escape sequences first (colors, links, textures), then any "|" left
    Text = string.gsub(Text, "|c%x%x%x%x%x%x%x%x", "")
    Text = string.gsub(Text, "|cn[^:]*:", "")
    Text = string.gsub(Text, "|r", "")
    Text = string.gsub(Text, "|H.-|h(.-)|h", "%1")
    Text = string.gsub(Text, "|[TA].-|[ta]", "")
    Text = string.gsub(Text, "|", "")
    Text = string.gsub(Text, "%c", " ")
    Text = string.match(Text, "^%s*(.-)%s*$")
    local Parts, Letters, Bytes = {}, 0, 0
    -- One UTF-8 character: a start byte followed by continuation bytes
    for Char in string.gmatch(Text, "[%z\1-\127\194-\244][\128-\191]*") do
        if Letters >= IAAM.CORE.MAX_SHOP_NAME_LETTERS or Bytes + #Char > IAAM.CORE.MAX_SHOP_NAME_BYTES then
            break
        end
        table.insert(Parts, Char)
        Letters = Letters + 1
        Bytes = Bytes + #Char
    end
    local Name = string.match(table.concat(Parts), "^(.-)%s*$")
    if Name == "" then
        return nil
    end
    return Name
end

function IAAM.CORE.GetShopName()
    return IAAM_Character.ShopName
end

--
-- Sets (or with nil/empty text removes) the own shop name and tells the
-- reachable merchants about it
--
function IAAM.CORE.SetShopName(Text)
    IAAM_Character.ShopName = IAAM.CORE.CleanShopName(Text)
    if IAAM_Character.ShopName then
        print("IAmAMerchant: Your shop is now called \""..IAAM_Character.ShopName.."\".")
    else
        print("IAmAMerchant: Your shop has no name now; other players see your character name.")
    end
    IAAM.NET.AnnounceShopName()
    if IAAM_VW:IsShown() and IAAM.VW.IsOwnShop() then
        IAAM_VW:SetTitle(IAAM.VW.GetTitle(IAAM_VW.Name))
    end
end

--============================================================
--
--             IAAM.CORE.GetName()
--
--  Returns the name of a player unit as used for addon messages.
--
--  On WoW Forever, characters have a first name and a surname.
--  UnitName returns the surname where the realm used to be, and
--  addon messages arrive from "First Surname". The game provides the
--  separator as CHARACTERNAME_SURNAME_SEPARATOR (a space on Forever).
--
--
-- Returns the name of a unit as "First Surname", the form in which
-- addon messages name their sender. Returns nil if the unit has no name
-- or the game keeps the name secret (names of other players can be
-- restricted, e.g. in instances; see SecretWhenUnitNameIdentityRestricted
-- of UnitName).
--
function IAAM.CORE.GetName(UnitID)
    local Name, Surname = UnitName(UnitID)
    if IAAM.CORE.IsSecret(Name) or IAAM.CORE.IsSecret(Surname) then
        return nil
    end
    return IAAM.CORE.JoinName(Name, Surname)
end

function IAAM.CORE.JoinName(Name, Surname)
    if Name == nil or Name == "" then
        return nil
    end
    if Surname == nil or Surname == "" then
        return Name
    end
    local Separators = Constants and Constants.CharacterNameSeparatorConsts
    local Separator = type(Separators) == "table" and Separators.CHARACTERNAME_SURNAME_SEPARATOR or " "
    return Name..Separator..Surname
end

--
-- Secret values can't be compared or used as table keys by addons
--
function IAAM.CORE.IsSecret(Value)
    return issecretvalue ~= nil and Value ~= nil and issecretvalue(Value) == true
end

--============================================================
--
--             IAAM.CORE.GetNumItems()
--
function IAAM.CORE.GetNumItems(Table)
    local Num = 0
    for _, _ in pairs(Table) do
        Num = Num + 1
    end
    return Num
end

--============================================================
--
--             IAAM.CORE.GetData()
--
function IAAM.CORE.GetData(Data)
    IAAM.DEBUG.Print(false, "IAAM.CORE.GetData()")
    local Index = 1
    local Table = {}
    local Link, Data = IAAM.LINK.Get(Data)
    if Link ~= nil then
        Table.Link = Link
    end
    --
    -- Transform a string into an array (table).
    --
    for Word in string.gmatch(Data, "%w+") do
        local Number = tonumber(Word)
        if Number ~= nil then
            table.insert(Table, Number)
        else
            table.insert(Table, Word)
        end
    end
    return Table
end

--============================================================
--
--             IAAM.CORE.QueryItemInfo()
--
function IAAM.CORE.QueryItemInfo(Item)
    --
    -- Item ID and icon are always available right away
    --
    if Item.ID == nil or Item.Texture == nil then
        local ItemID, _, _, _, Icon = C_Item.GetItemInfoInstant(Item.Link)
        Item.ID      = ItemID
        Item.Texture = Icon
    end
    --
    -- The name needs the item data, which the game may still have to
    -- load (e.g. for items received from other players). Until then,
    -- the name is taken from the item link. GET_ITEM_INFO_RECEIVED
    -- fires once the data has been loaded.
    --
    if Item.Name == nil then
        Item.Name = C_Item.GetItemInfo(Item.Link)
        if Item.Name == nil and Item.ID then
            C_Item.RequestLoadItemDataByID(Item.ID)
        end
    end
end

--
-- Returns the name in square brackets of an item link
--
function IAAM.CORE.GetNameFromLink(Link)
    return string.match(Link or "", "%[(.-)%]")
end

--============================================================
--
--             IAAM.CORE.GetItemAt()
--
function IAAM.CORE.GetItemAt(Table, Index)
    --
    -- Iterate throgh all elements in the table and return
    -- the element at the position of Index. Need to used
    -- dictionary to avoid reordering of items in the array.
    ---
    for Key, Value in pairs(Table) do
        if Index == 1 then
            return Value
        end
        Index = Index - 1
    end
    return nil
end

--============================================================
--
--             IAAM.CORE.PrintCommands()
--
function IAAM.CORE.PrintCommands(index)
    print(" ")
    print("IAmAMerchant (v"..IAAM.VERSION..")")
    print(" ")
    print("Slash command list:")
    print("/iaam add <item_link> <item_count> <price>")
    print("/iaam toggleshowall")
    print("/iaam clear")
    print("/iaam name [<name>] - set the name of your shop (up to 64 characters)")
    print("/iaam open [<name>] - open a player's shop (without a name: your target's)")
    print("/iaam nameplates on|off - coin icon on the nameplates of players with items for sale")
    print("/iaam diag - test communication with this character only")
    print("/iaam diag <name> - test communication with another player")
    print("/iaam diag show - show the last diagnosis report")
    print("/iaam debug on|off - debug mode: list yourself in the merchant tracker to test the communication alone")
end

--============================================================
--
--             IAAM.CORE.CopyTable()
--
function IAAM.CORE.CopyTable(t)
  local t2 = {}
  for k,v in pairs(t) do
    t2[k] = v
  end
  return t2
end