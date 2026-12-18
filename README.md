# Ro-Ghoul Assistant (Studio prototype)

A dark/orange Roblox Studio UI prototype with tabs, runtime toggles, a RightShift show/hide hotkey, read-only leaderstats display, and a test-NPC boss tracker.

## Install
1. Open your own Roblox Studio place.
2. In Explorer, open `StarterPlayer` → `StarterPlayerScripts`.
3. Insert a `LocalScript` and paste `RoGhoulAssistant.client.lua`.
4. Press Play. Press **RightShift** to show or hide the menu.

## Boss tracker test contract
The tracker searches `Workspace` recursively for a Model named `Gyakusatsu`.
- Add a `Humanoid` to the model to display health.
- Add a numeric Model Attribute named `Hearts` with a value from 0 to 4.
- For distance display, add a `HumanoidRootPart` or set the model's `PrimaryPart`.

The script only reads these values. It does not attack, move the player, manipulate other players, call remote events, bypass anti-cheat, or automate a public game. UI preferences are runtime-only and reset when the LocalScript restarts. The Auto Start control is a preference placeholder, not an automation trigger.
