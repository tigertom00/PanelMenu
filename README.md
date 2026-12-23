# PanelMenu

A Titan Panel plugin for **World of Warcraft: Forever** (interface `16001`). It's a single button that opens a list of every game panel. Click one to open it.

## Panels

Character, Spellbook, Talents, Professions, Quest Log, Achievements, Social, Guild, Group Finder, PvP, Collections, Adventure Guide, World Map, Bags, Macros, Calendar, Options, AddOns, Help and the Game Menu (opened directly, since its micro button doesn't respond to a click on this client).

The list only shows panels your client actually has. Most panel entries do the same as clicking the game's own micro button (a secure click), so panels like the spellbook and talents open exactly as if you clicked the button yourself, without addon taint.

## Use

- **Left-click** the plugin to open the list, and click a panel to open it.
- **Right-click** opens a second list with **Reload UI**, **Log Out** and **Exit Game**. These run the `/reload`, `/logout` and `/quit` commands, the same as typing them.
- The list closes when you pick something, press Escape, or move the mouse away.
- The list can't be opened in combat: the game doesn't let addons show secure buttons then. If it's open when combat starts, it closes.

PanelMenu is a LibDataBroker data source, so it also works in other LDB displays. The needed libraries are bundled.

## Installation

- **With [WowUp](https://wowup.io):** choose **Get Addons**, then **Install from URL**, and paste `https://github.com/tigertom00/PanelMenu`. WowUp then keeps it up to date.
- **By hand:** download the zip of the [latest release](https://github.com/tigertom00/PanelMenu/releases/latest) and unpack it in `World of Warcraft/_forever_/Interface/AddOns/`.

Restart the game if it's running, as it only finds new addons when it starts. Then add it in Titan: right-click the bar → **Plugins** → **PanelMenu**.

## License

MIT — see [LICENSE](LICENSE).
