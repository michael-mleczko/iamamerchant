# IAmAMerchant (v3.0.0-alpha.2) for WoW Forever

> **⚠ Alpha version – still in development**
>
> This version of IAmAMerchant is an **alpha** and still in development. It's made public because
> the addon can only be tested and developed further when other players are using it: it needs
> other players with the addon to show their shops and to find yours.
>
> **You can help a lot by installing the addon and adding at least one item to your vendor
> window** (see the quick guide below), so other players can find your shop.
>
> Expect bugs and changes. Version 3 can't talk to version 2 (WoW Classic), so all players need
> version 3.

## Purpose
This addon allows you to offer items you want to sell to other players and browse the items other players want to sell by using the vendor window used by NPCs.
Items that you want to sell can be added to your vendor window with an optional price and an optional stack number.
The vendor window automatically shows the quantity of each item that was added to the vendor window including items located on the bank.
Merchants can be found with the merchant tracker, which lists the other players who use IAmAMerchant.

## Quick Guide
- The default key bindings are Shift-Ctrl-F5 to open your vendor window to edit your items for sale, Shift-Ctrl-F6 to open the merchant tracker
  and Shift-Ctrl-F7 to open the shop of your target.
- Open your vendor window and drag and drop an item from your bag into the vendor window.
- A dialogue window will open. Enter the stack size and the copper price per stack and press Enter or click on "Add Item".
  A price of 1234567 means 123 gold, 45 silver and 67 copper.
- You can remove items from your list by right clicking on them.
  If you want to remove all items, you can also type "/iaam clear" into the chat.
- Give your shop a name with the "Shop name" button in your vendor window or with "/iaam name <name>" (up to 64 characters).
  Other players see it above your character name.
- Open the merchant tracker to find other merchants. Click on a merchant to see their items for sale.
  The tracker refreshes itself every minute while it's open; the refresh button next to the search box asks all players again right away.
- Players with items for sale have a small coin icon above their nameplate. It works with any nameplate addon.
  Friendly player nameplates must be enabled in the game's options to see it. "/iaam nameplates off" turns the icons off.
- Other ways to open a player's shop: target them and press Shift-Ctrl-F7, right-click them (their portrait or their name in the chat)
  and choose "Show shop", or type "/iaam open <name>".
- Get in contact with the player to buy items.
- Type "/iaam" for a list of commands.

## Known limitations on WoW Forever
- **Internal realms:** WoW Forever runs several internal realms per ruleset (shown by `/run print(GetRealmName())`).
  Addon messages between players on different internal realms usually don't arrive, even though the players see each other.
  The merchant tracker still lists these players, greyed out under "Not reachable", and keeps trying to reach them.
  You can always whisper them directly to trade.
- Merchants without items are hidden in the merchant tracker. "/iaam toggleshowall" shows them as well.
- Trial and veteran accounts can't send addon messages. They can browse other shops, but other players can't see theirs.
- In instances, the game hides player names from addons, so nameplate icons and the "Show shop" menu entry don't appear there.

## Commands
- `/iaam` – list of commands
- `/iaam add <item link> <stack size> <price>` – add an item to your shop
- `/iaam clear` – remove all items from your shop
- `/iaam name [<name>]` – set the name of your shop; without a name, a window opens
- `/iaam open [<name>]` – open a player's shop; without a name, your target's. "anna", "Anna-Smith" and "Anna Smith" all work.
- `/iaam nameplates on` / `/iaam nameplates off` – coin icon on the nameplates of players with items for sale (on by default)
- `/iaam toggleshowall` – also list merchants without items
- `/iaam diag`, `/iaam diag <player name>`, `/iaam diag show` – communication test, e.g. for bug reports
- `/iaam debug on` / `/iaam debug off` – debug mode: lists your own character in the merchant tracker (marked "(you)"), so you can test the whole communication alone, and prints every addon message sent and received in the chat. Clicking your own entry opens your shop as other players receive it. Stays on after `/reload` until you turn it off.

## Bug reports
If any bugs were found, please report them with a detailed description on how to reproduce the bug.
Bugs can be reported on the addon's CurseForge site or by messaging me on reddit (NukiWolf2).

Your bug report should answer following question:

    - Describe the bug: What is not working as expected?
    - Which IAmAMerchant version are you using?
    - How can the bug be reproduced?
    - Does the bug also occur if all other addons are disabled?
    - If not: Which addons are you using?

For problems with finding other merchants, the report of `/iaam diag` helps a lot.

## Release Notes
- v3.0.0-alpha.2
  - Coin icon above the nameplates of players with items for sale, compatible with any nameplate addon (`/iaam nameplates on|off`).
  - Open a player's shop from your target (Shift-Ctrl-F7), the right-click menu ("Show shop") or with `/iaam open <name>`.
  - Merchants are found in the background every few minutes, also with the merchant tracker closed.
- v3.0.0-alpha.1
  - Ported to WoW Forever (interface 16001). Only WoW Forever is supported.
  - New communication (protocol v3): addon users find each other through a hidden chat channel; item lists are compressed and sent in a few messages.
    Not compatible with version 2.
  - New, compact merchant tracker with search, refresh button and greyed out players who can't be reached.
  - Shop names: give your shop a name of up to 64 characters.
  - Item icons and names show up right away when opening another player's shop.
  - Communication test with "/iaam diag".
  - Debug mode with "/iaam debug on|off" to test the communication with yourself.
  - Many bug fixes.
- v2.3.0
  - Updated client version.
  - Fixed joining of IAmAMerchant channel.
    Channel will now only be joined when there's already another existing and visible channel.
    This shall prevent IAmAMerchant to be the first channel.
- v2.2.2
  - Improved popup for adding items.
    - Stack size can be specified.
    - The entered copper price is shown in gold, silver, and copper beneath the stack price input field.
  - Unfortunately, portraits of players might not always be shown due to technical reasons. Thus the portrait is removed in those cases.
- v2.2.1
  - Removed obsolete slash commands.
  - Fixed bug and removed unintentional chat output.
  - Replaced ReadMe.txt by README.md.
- v2.2.0
  - Replaced query surrounding functionality with query world.
    This allows to list all merchants that are online.
  - Fixed a bug that prevented other merchants to be listed in the merchant tracker when the player had to items for sale in his vendor window.
  - Removed automatic query, because of WoW Lua API functions that cannot be called from timer callbacks.
  - Removed merchant counter frame which is obsolete without the automatic query.
  - Keybindings:
    - Added default keybindings.
    - Keybindings are now listed in the "IAmAMerchant" category in the keybingind options instead of "AddOns".
  - Added the ChatThrottleLib library to improve communication and prevent possible disconnects.
- v2.1.4
  - Updated client version.
- v2.1.3
  - Disabled the bag button when the own character is targeted.
- v2.1.2
  - Added auto query feature that scans your surroundings for merchants every 30 seconds.
    If merchants were found, a small movable frame appears, showing the number of the found
    merchants. If sound is enabled (/iaam sound on), a sound is played if more merchants
    than before have been found. The auto scna is enabled by default and can be enabled or
    disabled with the check box in the merchant tracker window.
- v2.1.1
  - Minor improvements.
  - Query buttons are disabled for 10 seconds, to prevent spaming addon messages.
- v2.1.0
  - Added the "Merchant Tracker" windows which allows to search for for players near you or
    in your guild who have items for sale. Any player found will be shown in a list. The list
    item can then be clicked on to view the player's items for sale.
  - Some changes and optimizations regarding communication. Unfortunately, this will break
    compatibility with previous versions. However, since there aren't many users yet, and
    since there's no reason to not update the addon, this should be no issue.
- v2.0.0
  After years I plan to continue this addon, as I want to use it for WoW Classic Hardcore.
  - Removed nameplate feature and vendor list as this seems to be too complicated to inplement.
    Furthermore, there would be many problems with other nameplate addons.
    Instead, the addon will only check if targeted players are offering items for sale.
  - A button with a bag icon is shown when a player is targeted who has items for sale.
    This button can be moved using the square in the top left corner.
- v1.0.0
  - Brave step of going up to major version 1.0.0. The addon should be now in rather stable
    state for anyone to use. Please report any further bugs as well as how to reproduce them.
  - Fixed dropping an item into the frame when the mouse was released after starting
    the drag
  - New fix for "no player named ___ is currently playing"
  - Added security checks, that only requested item data will be processed.
  - Window can be closed with escape
  - add "/iaam sound <on/off>". If a merchant was found, a money sound is played if activated.
    This might be helpful while only few people are using this addon.
- v0.2.5
  - Implemented periodic update of the merchant frame to query item information of
    items which could not be queried on the first try
  - Added unit check to avoid sending data to not available characters resulting in
    a "no player named ___ is currently playing" warning message
- v0.2.4
  - Changed behavior of opening merchant window
  - fixed wrong display of available items
- v0.2.3
  - First official version for Classic WoW