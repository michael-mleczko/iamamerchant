# IAmAMerchant v3.0.0-alpha.2

**Alpha version for WoW Forever – still in development.** Please install it and add at least one item to your vendor window, so other players can find your shop.

- Coin icon above the nameplates of players with items for sale. Works with any nameplate addon; friendly player nameplates must be enabled. Turn it off with `/iaam nameplates off`.
- Open a player's shop from your target (new keybinding, default Shift-Ctrl-F7), from the right-click menu of players ("Show shop") or with `/iaam open <name>`.
- Merchants are found in the background every few minutes, also with the merchant tracker closed.

# IAmAMerchant v3.0.0-alpha.1

**Alpha version for WoW Forever – still in development.** Please install it and add at least one item to your vendor window, so other players can find your shop.

- Ported to WoW Forever (1.60.1). Only WoW Forever is supported.
- New communication between addon users (protocol v3); not compatible with version 2.
- New, compact merchant tracker with search, refresh button and greyed out players who can't be reached.
- Shop names: give your shop a name of up to 64 characters (`/iaam name` or the "Shop name" button).
- Item icons and names show up right away when opening another player's shop.
- Communication test with `/iaam diag`.
- Debug mode with `/iaam debug on` and `/iaam debug off`: lists yourself in the merchant tracker to test the communication alone and logs all addon messages.
- Many bug fixes.
