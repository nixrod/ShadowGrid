# ShadowGrid

<img align="right" src="assets/ShadowGrid.png" width="160" alt="ShadowGrid logo with a hooded priest and an illustrated grid">

## Features

- **Track your spells on multiple enemies.** See the time left on your Shadow Word: Pain, Devouring Plague and Vampiric Embrace alongside each enemy’s health.
- **Spot targets to skip.** An amber **NO DOT** warning shows which crowd control effect damage could break and how long it has left.
- **Follow raid markers.** All eight raid icons appear beside enemy names when assigned. Changing or clearing a mark updates the row. The gold `>` still shows your current target.
- **Keep your place as you switch targets.** A gold marker follows your target. When an enemy dies, the remaining rows keep their relative order.
- **Track your cooldowns.** The header shows when Devouring Plague and Vampiric Embrace come off cooldown, even while their effects are active.
- **Customize the grid per character.** Move it, resize it, choose which enemies appear and display up to 40 rows.

**For Shadow Priests on World of Warcraft Forever 1.60.2.** No other addons are required.

[Get ShadowGrid on CurseForge](https://www.curseforge.com/wow/addons/shadowgrid) · [GitHub releases](https://github.com/nixrod/ShadowGrid/releases/latest) · [Installation](#installation) · [Configuration](#configuration) · [Using ShadowGrid](#using-shadowgrid) · [Troubleshooting](#troubleshooting)

## Installation

**CurseForge app.** Select your WoW Forever installation, search for [ShadowGrid by nixrod](https://www.curseforge.com/wow/addons/shadowgrid) and click **Install**. Then follow step 4 below.

**Manual installation**

1. Open the [latest release](https://github.com/nixrod/ShadowGrid/releases/latest). Click the **ShadowGrid ZIP** link at the top of the release notes. The **Source code** archives contain the developer files.
2. Close WoW. Extract the ZIP and copy the **ShadowGrid** folder into `World of Warcraft/_forever_/Interface/AddOns/`. If you’re updating, replace the old ShadowGrid folder. Your character settings are saved separately.
3. Check that the file path ends in `AddOns/ShadowGrid/ShadowGrid.toc`. If you see two nested ShadowGrid folders, move the inner one up a level.
4. Start WoW, enable **ShadowGrid** in the **AddOns** menu and log in on your priest. Turn on enemy nameplates with **V** if they’re hidden.

**Check your installation.** Type `/shgrid test` in chat outside combat. You should see sample enemies, timers and a **NO DOT** warning. Type the command again to return to live tracking.

### Try a preview

In the CurseForge app, select your **WoW Forever** installation. Under **My Addons**, open ShadowGrid’s menu and choose **Release Type → Alpha** for work in progress or **Beta** for release candidates. Use **Update** once a build is available. This setting applies to ShadowGrid alone.

A preview replaces the installed copy and uses the same character settings. To go back, select **Release** and install the latest stable file from **Versions** if needed.

## Configuration

Change settings **outside combat**. Drag the title bar with the left mouse button to move the grid. ShadowGrid remembers your settings for each character.

### Choose which enemies appear

| If you want to… | Type in chat | What happens |
| --- | --- | --- |
| See the whole fight | `/shgrid order all` | **Default.** Your opening target appears first, followed by other tracked enemies as ShadowGrid finds them. |
| Build a list as you switch targets | `/shgrid order tab` | Each enemy gets a row the first time you select it. Tab, clicks and macros all count. Selecting it again keeps it in place. |

In **tab** mode, `2/5` means you’ve selected two of the five enemies currently tracked. ShadowGrid records your selections. WoW still decides which enemy Tab selects next.

### Adjust the display

| Command | Result |
| --- | --- |
| `/shgrid scale 0.8` | Resize to 80%. Use any value from `0.5` to `2`, or `1` for normal size. |
| `/shgrid rows 20` | Show up to 20 rows. Choose 1–40, then type `/reload` to apply. The default is 16. |
| `/shgrid reset` | Restore the default position and scale. Your row limit and ordering stay the same. |
| `/shgrid test` | Toggle sample rows while you adjust the layout. Header cooldowns stay live. |
| `/shgrid` | Show command help. You can also use `/shadowgrid`. |

**Optional mouseover controls.** In **Key Bindings → AddOns → ShadowGrid**, you can assign keys to select, focus or cast one of the three tracked spells on the enemy under your pointer. The grid itself is display-only.

## Using ShadowGrid

1. **Target an enemy.** Outside combat, the grid shows the header and your selected enemy. During combat, more enemies appear according to your chosen mode.
2. **Follow the gold `>` marker** as you switch targets. The gold name and health bar identify your current target. A cyan highlight marks a different enemy under your pointer.
3. **Check for NO DOT first.** If the row has an amber outline, skip that enemy to avoid breaking crowd control. The warning never blocks a cast.
4. **Read the timers from left to right.** The columns show Shadow Word: Pain, Devouring Plague and Vampiric Embrace. Hover over a header icon to see its name. Cast with your usual spell keys.

| What you see | What it means |
| --- | --- |
| Green timer | Your effect has at least four seconds remaining. On clients without dynamic colors, timers stay green until they expire. |
| Orange timer | Less than four seconds remain on your effect. |
| Red dash | The grid shows no matching effect from you on this enemy. |
| Red outline and countdown on a header icon | Your spell is on cooldown. The global cooldown is excluded. |
| **NO DOT** with an icon and timer | Damage could break crowd control from you or another player. Normal timers return when the last tracked effect expires or breaks early. |

**Example.** If Devouring Plague shows `8s` on an enemy and `14s` in the header, the effect has eight seconds left on that enemy and the spell has fourteen seconds left on cooldown.

<details>
<summary>Which crowd control effects trigger NO DOT?</summary>

Polymorph, Sap, Blind, Gouge, Freezing Trap, Scatter Shot, Wyvern Sting, Hibernate, Shackle Undead, Seduction and Repentance.

When effects overlap, the warning shows the one that expires last. Stuns, roots and fears do not trigger this warning. An enemy sapped before combat may only appear once you target it.

</details>

## Troubleshooting

- **Only the header is visible.** Select a hostile target. In combat, check that enemy nameplates are on and nearby. If you want to see enemies before selecting them, switch to `/shgrid order all` outside combat.
- **Some enemies are missing.** A count like `16 +2` means two more enemies are tracked beyond the row limit. Increase the limit with `/shgrid rows 20`, then type `/reload`. Enemies that move out of nameplate range may disappear.
- **A timer shows `!` or a warning is missing.** Run `/shgrid debug`. If the problem persists, [open an issue](https://github.com/nixrod/ShadowGrid/issues) with the debug output, spell name and what happened.

[Changelog](CHANGELOG.md) · [MIT license](LICENSE) · [Development workflow](DEVELOPMENT.md) · [Release instructions](tools/RELEASING.md)
