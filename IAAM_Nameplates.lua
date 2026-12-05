local AddonName, IAAM = ...

--============================================================
--
--             IAAM.NP
--
--  Shows a small coin icon above the nameplates of players who use the
--  addon and have items for sale.
--
--  Compatible with any nameplate addon: the icon is attached to the
--  nameplate frame the game itself provides (C_NamePlate.GetNamePlateForUnit),
--  not to Blizzard's or an addon's drawing of the nameplate. Nameplate
--  addons such as Plater or ElvUI draw their own frames on that same
--  frame, so the icon appears above them as well. Only the friendly
--  nameplates the player has enabled are affected; nameplates the game
--  keeps from addons (e.g. in instances) are left alone.
--
--  Which players have items comes from IAAM.NET.Peers. To keep it up to
--  date without the merchant tracker open, the channel member list is
--  read and new players are asked every few minutes (outside instances
--  and combat), and a player whose nameplate appears is asked if
--  nothing is known about them yet.
--
--  /iaam nameplates on|off switches the icons (saved for the account).
--

IAAM.NP = {}

IAAM.NP.ICON_SIZE          = 16
IAAM.NP.ICON_TEXTURE       = "Interface\\Icons\\inv_misc_coin_02"
IAAM.NP.BACKGROUND_REFRESH = 300   -- Seconds between background refreshes
IAAM.NP.FIRST_REFRESH      = 20    -- Seconds after login before the first one

IAAM.NP.Icons = {}   -- Icon frames by nameplate frame
IAAM.NP.Units = {}   -- Nameplate frames by unit token, while shown

function IAAM.NP.IsEnabled()
    return IAAM_Account.Nameplates ~= false
end

--
-- Name of the player a nameplate belongs to, or nil if it isn't a
-- player or the game keeps the name secret
--
function IAAM.NP.GetPlayerName(Unit)
    if not UnitIsPlayer(Unit) then
        return nil
    end
    return IAAM.CORE.GetName(Unit)
end

function IAAM.NP.HasItems(Name)
    local Peer = Name and IAAM.NET.Peers[Name]
    return Peer ~= nil and Peer.Reachable == true and (Peer.NumItems or 0) > 0
end

function IAAM.NP.GetIcon(Plate)
    local Icon = IAAM.NP.Icons[Plate]
    if Icon then
        return Icon
    end
    Icon = CreateFrame("Frame", nil, Plate)
    Icon:SetSize(IAAM.NP.ICON_SIZE, IAAM.NP.ICON_SIZE)
    Icon:SetPoint("BOTTOM", Plate, "TOP", 0, 2)
    Icon:SetFrameLevel(Plate:GetFrameLevel() + 50)
    Icon:EnableMouse(false)
    local Border = Icon:CreateTexture(nil, "BACKGROUND")
    Border:SetPoint("TOPLEFT", -1, 1)
    Border:SetPoint("BOTTOMRIGHT", 1, -1)
    Border:SetColorTexture(0, 0, 0, 0.85)
    local Texture = Icon:CreateTexture(nil, "ARTWORK")
    Texture:SetAllPoints()
    Texture:SetTexture(IAAM.NP.ICON_TEXTURE)
    Texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    Icon:Hide()
    IAAM.NP.Icons[Plate] = Icon
    return Icon
end

function IAAM.NP.UpdateUnit(Unit)
    local Plate = IAAM.NP.Units[Unit]
    if Plate == nil then
        return
    end
    local Name = IAAM.NP.IsEnabled() and IAAM.NP.GetPlayerName(Unit) or nil
    if IAAM.NP.HasItems(Name) then
        IAAM.NP.GetIcon(Plate):Show()
    elseif IAAM.NP.Icons[Plate] then
        IAAM.NP.Icons[Plate]:Hide()
    end
end

function IAAM.NP.UpdateAll()
    for Unit in pairs(IAAM.NP.Units) do
        IAAM.NP.UpdateUnit(Unit)
    end
end

function IAAM.NP.OnUnitAdded(Unit)
    local Plate = C_NamePlate.GetNamePlateForUnit(Unit)
    if Plate == nil then
        return
    end
    IAAM.NP.Units[Unit] = Plate
    IAAM.NP.UpdateUnit(Unit)
    --
    -- Ask a channel member whose state is unknown, so the icon can appear
    -- without opening the merchant tracker
    --
    if IAAM.NP.IsEnabled() then
        local Name = IAAM.NP.GetPlayerName(Unit)
        local Peer = Name and IAAM.NET.Peers[Name]
        if Peer and Peer.InChannel and Peer.Reachable == nil and not Peer.Pending then
            IAAM.NET.Ping(Peer)
        end
    end
end

function IAAM.NP.OnUnitRemoved(Unit)
    local Plate = IAAM.NP.Units[Unit]
    IAAM.NP.Units[Unit] = nil
    if Plate and IAAM.NP.Icons[Plate] then
        IAAM.NP.Icons[Plate]:Hide()
    end
end

--
-- Reads the channel member list and asks new players, while the
-- merchant tracker (which does this itself) is closed
--
function IAAM.NP.BackgroundRefresh()
    if not IAAM.NP.IsEnabled() or IAAM.NET.AutoPing then
        return
    end
    if InCombatLockdown() or IsInInstance() then
        return
    end
    IAAM.NET.Refresh(false)
end

function IAAM.NP.SetEnabled(Enabled)
    if Enabled then
        IAAM_Account.Nameplates = nil   -- on is the default
    else
        IAAM_Account.Nameplates = false
    end
    IAAM.NP.UpdateAll()
    if Enabled then
        IAAM.NP.BackgroundRefresh()
    end
end

function IAAM.NP.HandleCommand(Argument)
    Argument = string.lower(Argument or "")
    if Argument == "on" then
        IAAM.NP.SetEnabled(true)
        print("IAmAMerchant: Nameplate icons on. They show on friendly player nameplates, so these must be enabled in the game's options.")
    elseif Argument == "off" then
        IAAM.NP.SetEnabled(false)
        print("IAmAMerchant: Nameplate icons off.")
    else
        print("IAmAMerchant: Nameplate icons are "..(IAAM.NP.IsEnabled() and "on" or "off")..". Use /iaam nameplates on or /iaam nameplates off.")
    end
end

function IAAM.NP.Init()
    IAAM.NP.Frame = CreateFrame("Frame")
    IAAM.NP.Frame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
    IAAM.NP.Frame:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
    IAAM.NP.Frame:SetScript("OnEvent", function(self, Event, Unit)
        if Event == "NAME_PLATE_UNIT_ADDED" then
            IAAM.NP.OnUnitAdded(Unit)
        else
            IAAM.NP.OnUnitRemoved(Unit)
        end
    end)
    IAAM.NET.AddListener(IAAM.NP.UpdateAll)
    C_Timer.After(IAAM.NP.FIRST_REFRESH, IAAM.NP.BackgroundRefresh)
    C_Timer.NewTicker(IAAM.NP.BACKGROUND_REFRESH, IAAM.NP.BackgroundRefresh)
end
