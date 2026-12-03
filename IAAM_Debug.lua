local _, IAAM = ...

--============================================================
--============================================================
--
--             Variables
--

IAAM.DEBUG         = {}
IAAM.DEBUG.Enabled = false

if IAAM.DEBUG.Enabled == true then
    SLASH_RELOADUI1       = "/rl"
    SlashCmdList.RELOADUI = ReloadUI

    SLASH_FRAMESTK1       = "/fs"
    SlashCmdList.FRAMESTK = function()
        C_AddOns.LoadAddOn("Blizzard_DebugTools")
        FrameStackTooltip_Toggle()
    end

    for i = 1, Constants.ChatFrameConstants.MaxChatWindows do
        _G["ChatFrame"..i.."EditBox"]:SetAltArrowKeyMode(false)
    end
end

--============================================================
--============================================================
--
--             Global functions
--

--============================================================
--
--             IAAM.DEBUG.Print()
--
--  Print a message if debug mode is on. It is possible to
--  force output, even if debug mode is disabled.
--
function IAAM.DEBUG.Print(Force, ...)
    if IAAM.DEBUG.Enabled == true or Force == true then
        print("IAAM >> ", ...)
    end
end

--============================================================
--
--             IAAM.DEBUG.SetEnabled()
--
--  Debug mode, switched with /iaam debug on|off and saved for the
--  account, so it survives /reload:
--
--    * Debug messages are printed to the chat, including every addon
--      message sent and received (see IAAM.NET.LogMessage).
--    * This character takes part in the communication like any other
--      player: it is listed in the merchant tracker, gets HELLO
--      messages and can open its own shop over the network. This
--      tests the whole communication with only one client.
--
function IAAM.DEBUG.SetEnabled(Enabled)
    IAAM.DEBUG.Enabled = Enabled == true
    IAAM_Account.Debug = IAAM.DEBUG.Enabled or nil
    IAAM.NET.OnDebugChanged()
end

function IAAM.DEBUG.HandleCommand(Argument)
    Argument = string.lower(Argument or "")
    if Argument == "on" then
        IAAM.DEBUG.SetEnabled(true)
        print("IAmAMerchant: Debug mode on. Your character is now listed in the merchant tracker, so you can test the communication with yourself. Turn it off with /iaam debug off.")
    elseif Argument == "off" then
        IAAM.DEBUG.SetEnabled(false)
        print("IAmAMerchant: Debug mode off.")
    else
        print("IAmAMerchant: Debug mode is "..(IAAM.DEBUG.Enabled and "on" or "off")..". Use /iaam debug on or /iaam debug off.")
    end
end