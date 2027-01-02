ShadowGrid 1.4.1   |   World of Warcraft Forever 1.60.2   |   Priest

UPDATE
Close WoW and replace the ShadowGrid folder under
World of Warcraft\_forever_\Interface\AddOns\
Check that AddOns\ShadowGrid\ShadowGrid.toc exists with one ShadowGrid
folder. Keep the saved settings. Enable enemy nameplates (usually V).
Drag the title to reposition the grid while out of combat.

RAID MARKERS
All eight raid icons can appear beside enemy names. Changing or clearing
a mark updates the row. The gold > still shows your current target.
Use /shgrid test to preview the skull and cross.

ORDER
Use Tab and your regular spell keys. The gold name, bar and > follow
your current target. The two list modes have the same ordering rules.
When an enemy dies, its row disappears and the rows below slide up.
The remaining enemies keep their relative order. New rows always go
at the bottom, even if WoW reuses an old nameplate number.

  /shgrid order all
  Default. Show every tracked enemy. The opening target goes first,
  then the other enemies in the order the addon discovers them.
  The count shows visible rows. A plus indicates additional enemies
  beyond the row limit. There is no zero when the grid is idle.

  /shgrid order tab
  Show a row the first time you select each enemy. If you Tab through
  the pack once, the grid records that first pass. For example, 2/5
  means you have selected two of five currently tracked enemies.
  Switching back to a mob already listed leaves it in place.
  Forever reports target changes without identifying the input or
  revealing future Tab order. Mouse clicks and macros also count.
  A later Tab cycle may follow a different path.

Change modes outside combat. The choice is saved for this character.
If WoW stops exposing an enemy and it is no longer your target, the
row drops out. A returning enemy gets a new place at the bottom, or
appears when selected again in tab mode. Combat end, changing worlds
and UI reload reset the list. Outside combat, the header and any
selected enemy remain visible. Hidden plates, range and restricted
threat data can affect which enemies appear.

BREAKABLE CROWD CONTROL
An amber outline and a NO DOT banner warn that damage can break crowd
control on this enemy. The icon identifies the effect and the countdown
shows its remaining time. If effects overlap, the one expiring last wins.
The banner covers the three spell cells until the last matching effect
expires or breaks early. It never blocks casting or changes row order.

ShadowGrid checks effects from any caster on the enemies already shown.
It tracks Polymorph, Sap, Blind, Gouge, Freezing Trap, Scatter Shot,
Wyvern Sting, Hibernate, Shackle Undead, Seduction and Repentance.
It does not warn for stuns, roots or fears. A sapped enemy outside the
fight may first appear when you select it. Use /shgrid test to preview
Polymorph and Sap, or /shgrid debug to check warning setup.

HEADER COOLDOWNS
The icons are Shadow Word: Pain, Devouring Plague and Vampiric Embrace.
Hover over an icon for its name. Plague and Embrace have a red outline,
dark swipe and native countdown during their own cooldowns. The global
cooldown is excluded. A normal icon does not guarantee you have the
spell, mana, range or line of sight to cast it.

ENEMY ROWS
Row timers show your own effects on each enemy. These can keep ticking
while the corresponding header icon is on cooldown.

  Green countdown     At least 4 seconds remaining
  Orange countdown    Less than 4 seconds remaining
  Red dash            No matching effect displayed
  Exclamation mark    Timer setup error

The client draws live timers. If dynamic coloring is unavailable, the
timers stay green. The grid is display only. Existing optional mouseover
bindings still work. No changes are made to your Tab key or action bars.

COMMANDS
  /shgrid order tab   List enemies as you first select them
  /shgrid order all   Restore the full list
  /shgrid scale 0.8   Resize to 80 percent (range 0.5 to 2)
  /shgrid scale 1     Restore normal size
  /shgrid reset       Reset size and position
  /shgrid rows 20     Choose 1 to 40 rows, then type /reload
  /shgrid test        Toggle sample rows. Header cooldowns stay live.
  /shgrid debug       Show version, mode, cooldown and timer setup
  /shgrid             Help
