# SimplePoisons

![SimplePoisons](assets/logo-wide.png)

SimplePoisons is a focused, dependency-free poison and weapon-stone monitor
and click-to-apply helper for Rogues, Warriors, and other weapon users in WoW Classic Era, Classic Hardcore, Burning Crusade Classic,
and the WoW Forever beta.
It replaces sprawling poison menus and detached warnings with one compact pair
of weapon buttons.

It keeps everything on two buttons:

- the left button represents the main-hand weapon;
- the right button represents the off-hand weapon;
- weapon labels and charges appear above each button, with remaining time below;
  disable `Show MH/OH labels` under Appearance to hide only the hand labels;
- an orange border and glow mean the poison or weapon stone is running low;
- a red border means the weapon has no temporary enchant;
- a gray border and weapon icon indicate an unidentified or other temporary enchant;
- active sharpening stones and weightstones show their own icon and remaining time
  with a gray border until the low-time warning turns it orange;
- three editable slots initially use left, right, and middle click; add further slots
  with `+ Add slot` and choose a binding and poison or stone for each;
- show both weapon buttons, only the main hand, or only the off hand.
- a small gear on the pair and an optional `SP` minimap button open settings;
  both can be hidden independently in settings. `/sp` always opens settings.
  When LibDBIcon and LibDataBroker are supplied by another addon (such as
  Leatrix Plus), SimplePoisons registers a standard launcher so minimap-button
  collectors receive the correct logo, click action and tooltip. Otherwise
  the addon creates its own button; no additional addon installation is needed.

The settings window uses a wide two-column layout, eight visible assignment
cards, and page controls for larger lists. No three-row assignment scrollbar
is used. Click an effect to open an icon grid; hovering a card shows its item
tooltip. Appearance and warning controls stay visible alongside assignments.
The header logo has a transparent background, and the window scales down to
fit smaller screens. Settings are available through `/sp`, the gear/minimap
button and the game's Interface/AddOns list (or the modern AddOns settings list).

Click **Set binding**, press a key or supported gamepad button, or turn the
mouse wheel, then click **Assign**.
Use the dedicated capture area for ordinary left/right/middle/side clicks,
including Shift/Ctrl/Alt combinations. Esc cancels; **Clear binding** removes
the binding while retaining the effect. Duplicate assignments are rejected.
New rows start unbound and do not change any existing assignments.

Mouse-button bindings apply to the weapon button clicked. Keyboard, gamepad, wheel and
additional mouse-button bindings use the Main hand / Off hand selection in
the binding dialog. The hand selector is only shown for these bindings; the
assignment table has no Weapon column. To keep both controls for the same effect,
add a second assignment with that effect and a keyboard shortcut; the existing
mouse assignment remains intact. The keyboard shortcut works anywhere, without
hovering either weapon button. Global bindings are temporary overrides while the addon is enabled;
the original WoW binding is shown before assignment and is not rewritten with
`SetBinding` or `SaveBindings`. All assignments can only be edited out of combat;
protected action updates wait until combat ends. Up to 40 assignments are saved.
Existing three-click choices and newer mouse-slot settings migrate unchanged,
including repeated reloads. Unassigned modifier clicks do nothing rather than
applying a plain-click poison.

The UI selects the client language automatically: English, Brazilian Portuguese,
German, French, Spanish (Spain and Latin America), Italian, Russian, Korean,
Simplified Chinese and Traditional Chinese. Missing translations fall back to
English. Item names come from the client, while application and primary enchant
identification use numeric IDs. Tooltip fallback also uses localized item/spell
names and tolerates an omitted Roman rank. Localization is covered by simulated
API tests; behavior and translated layout have not been verified in non-English
clients. Implementation references: [AceLocale](https://github.com/WoWUIDev/Ace3/blob/master/AceLocale-3.0/AceLocale-3.0.lua),
[WeakAuras locales](https://github.com/WeakAuras/WeakAuras2/tree/main/WeakAuras/Locales),
and [Blizzard secure templates](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_FrameXML/SecureTemplates.lua).

The addon automatically selects the highest owned rank of the configured
poison family that meets the Rogue's level requirement. While item data is
loading, the highest owned rank stays bound and Blizzard validates its use;
the selection updates when the data arrives. Temporary unusability, including
death, does not remove click assignments. Each click's tooltip shows the exact
bound rank and its own stock, including assignments waiting for a combat refresh.

The default low warning appears below 3 minutes or below 10 charges. Both
thresholds are adjustable. Weapon stones use the time threshold.

**Play poison reminder** gives one spoken reminder when a poison starts running low.
It is off by default. **Reminder volume** ranges from 0% to 300%, and **Play**
previews the selected level. **Healthy poison opacity** defaults to 100%. A dimmed
button lights up when you hover over it or when a warning appears.

In Forever, a stone active alongside a poison appears as a bar inside the poison
icon. The bar shrinks with the remaining time and turns orange when the stone runs
low. Hover for its name and exact time. **Test display** previews the different
states and the sound on any class.

Sharpening stones are detected on both weapons: Rough, Coarse, Heavy, Solid,
Dense, Elemental, Consecrated, Blackfathom where present, and Fel/Adamantite in
TBC. Each stone is selectable separately under `/sp` → Click assignments,
with the catalog duration beside its name. Weightstones also support Rough,
Coarse, Heavy, Solid and Dense in Era/Hardcore and Forever, plus Fel and
Adamantite in TBC, with the same application and monitoring controls.
Era/Forever regular stones last
30 minutes; TBC stones last 60 minutes; Consecrated is listed as 60 minutes.
Timers always use the client's actual remaining time. Forever's additional
Elemental item ID is supported; Blackfathom and the alternate Consecrated item
are selectable on Season of Discovery only. A database record does not imply
that an event item can currently be obtained.

Under Appearance → Visible weapons, Automatic is the default and shows one
button per equipped weapon. Equipment changes made in combat update the layout
when combat ends. Both hands always shows both buttons. Main hand only and Off
hand only are also available, and your choice survives `/reload`.
The addon and minimap button are available to Warriors and other classes.
Only Rogues see poison
choices; other classes start with Auto: max damage, including when migrating
old poison defaults. Existing explicit stone selections stay saved. Explicit stone selections keep their strength when stock runs out. Choose
`Weapon Stone (Auto: max damage)` to select the strongest stocked stone
meeting your level requirement: Adamantite → Fel → Dense → Solid → Heavy →
Coarse → Rough, filtered for the client and weapon in each hand. Maces, staves
and fist weapons use Weightstones; blades use Sharpening Stones. Empty hands,
shields and unknown weapon data have no Auto assignment until a supported
weapon is identified. `Weightstone (Auto: max damage)` selects only Weightstones.
Saved Auto assignments keep working under the new Weapon Stone label.
It switches after bag or equipment changes, or after
combat if necessary. Elemental (crit), Consecrated (undead) and Blackfathom
(BFD only) remain manual choices because their value depends on the situation. See the [full item, enchant and duration audit](docs/sharpening-stones.md).

## Commands

- `/sp` opens settings.
- `/sp move` unlocks the two-button anchor.
- `/sp lock` saves the current position.
- `/sp reset` restores defaults after confirmation.
- `/sp api` prints a short compatibility report.

Poison application always requires a hardware click. Secure click assignments
cannot be rebuilt during combat; bag or settings changes made during combat are
applied after combat ends. Blizzard replacement confirmations and errors remain
untouched.
Sliders cannot change protected button layout during combat, even if settings
were opened beforehand. Timer updates run only while a weapon has a timed enchant;
inventory and character events refresh idle buttons.

## Status

SimplePoisons 0.4.2 supports Classic Era, Hardcore, Burning Crusade Classic
2.5.6, and WoW Forever 1.60.1. Every client uses secure buttons for application
through your click or key press. Automated tests cover the display, bindings,
saved settings, and per-client APIs. In-game verification of the new gamepad
bindings and simultaneous Forever enchants is pending.

## Local Windows deployment

Shared deployment is maintained in
`/home/msminipc/projects/wow-addon-deployer`; this repository does not keep a
private copy. Run `/home/msminipc/bin/deploy-wow-addons-pc` on MINIPC. The
central registry installs SimplePoisons into Classic Era, Burning Crusade
Classic, and, when present, the Forever beta while preserving
`SimplePoisonsDB`. Deployment does not publish a release.
