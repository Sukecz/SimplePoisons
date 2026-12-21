# Changelog

## 0.4.5

- WoW Forever players can now apply and track Wizard Oils and Mana Oils. Open **/sp → Assignments**, click an effect icon and choose the oil you carry. Use the weapon button, a shortcut or an action bar macro. The timer and low-time alert follow the effect on your weapon.
- Both Lesser Wizard Oil items share one assignment. Brilliant and Blessed oils are supported when available.

## 0.4.4

- Support the additional Rough Sharpening Stone item in WoW Forever. The existing Rough Sharpening Stone assignment and Weapon Stone Auto both recognize it in your bags.
- In WoW Forever, action bar macros created with empty bags now use the standard Rough or Elemental Sharpening Stone item. Recreate an existing macro if it points to a different variant than the item you carry.

## 0.4.3

- Drag an assignment’s **MH** or **OH** icon from the **Action bar** column to a WoW action slot. Use that slot’s existing keyboard or gamepad binding. Set up macros with empty bags and keep them on the bar as your stock changes.
- Select and track **Frost Oil**. In Forever, the weapon button can show its remaining time alongside an active poison when the client reports both effects.
- Choose the secondary timer’s normal color under **Appearance → Stone / oil bar color**. The bar uses orange when the effect runs low.
- Keep open assignment previews and tooltips up to date as stock and weapon effects change. Show **NO WEAPON** for a shield with no active temporary enhancement in manual two-hand display.

## 0.4.2

- Show one button per equipped weapon by default. A two-handed weapon or a weapon paired with a shield shows one button. Equipment changes made in combat update the layout when combat ends.
- Choose **Both hands** under **Appearance → Visible weapons** to always show two buttons. **Main hand only** and **Off hand only** are also available. Existing profiles using the previous two-hand default switch to **Automatic**.

## 0.4.1

- Reduce SimplePoisons' overhead during Auctionator full scans. Item data events refresh weapon buttons only when a supported poison, stone, or equipped weapon finishes loading. Events received together share one refresh.

## 0.4.0

- Enable an optional spoken reminder when poison runs low on time or charges. Set its volume from 0% to 300% and use **Play** to hear the selected level.
- Dim healthy poison buttons to any opacity from 0% to 100%. Hover to reveal a button or let it return to full visibility when an effect needs attention.
- Track poison and a weapon stone together on the same weapon in WoW Forever. A blue bar shows the stone's remaining time and turns orange when the stone runs low. Hover for the exact time.
- Assign a supported gamepad button through **Set binding** and choose which hand to apply the effect to.
- Open **Test display** in `/sp` to preview six weapon states and try the reminder on any class.

The reminder is off by default. Healthy poison buttons start at 100% opacity.

## 0.3.0

- Redesign settings with a wider two-column layout, eight visible assignment cards, page controls for larger lists, and an icon-based poison and stone picker with item tooltips.
- Replace the fixed three-click configuration with up to 40 editable assignments. Preserve existing click choices when upgrading; new assignments start unbound.
- Capture mouse buttons, keyboard shortcuts, mouse-wheel input, and Shift/Ctrl/Alt combinations directly in the binding dialog. Reject duplicate bindings and allow assignments to be cleared or removed.
- Keep mouse clicks on the two weapon buttons as the primary controls. Add optional global keyboard shortcuts with the target hand selected only in their binding dialog. The same poison or stone can have both controls through separate assignments.
- Add a native game AddOns settings entry, automatic window scaling for smaller screens, and a transparent header logo.
- Add automatic UI localization for English, Brazilian Portuguese, German, French, Spanish (Spain and Latin America), Italian, Russian, Korean, Simplified Chinese, and Traditional Chinese, with an English fallback.
- Improve localized tooltip matching using client-provided item and spell names, including enchant text that omits the item's Roman rank. Avoid matching poison names inside weapon proc descriptions.
- Recover delayed equipment and enchant data after entering the world with a finite set of refreshes, fixing a startup path that could leave an equipped weapon showing NO WEAPON until reload.
- Limit repeated item-data requests, safely finish interrupted move operations after combat, and stop minimap drag updates when the button is hidden.
- Extend regression coverage for saved settings, dual mouse/keyboard controls, stale binding cleanup, combat deferral, localization, cold login, native options integration, and logo transparency.

Assignments and layout changes remain locked during combat. Applying an item still requires a real mouse click or key press; Blizzard's replacement confirmations and item restrictions remain in effect. Forever support remains beta, and simulated tests do not replace live-client verification.

## 0.2.11

- Move the Show MH/OH labels option below the other appearance toggles to prevent it from overlapping the button layout selector.

## 0.2.10

- Add a per-character "Show MH/OH labels" option under Appearance. Hide only the hand labels while keeping timers, charges and weapon buttons visible. Labels stay enabled by default.
- Fix missing orange low-time warnings for sharpening stones and weightstones. All recognized stones now use the configured time threshold, including during combat; missing enchants still show the red warning.
- Keep unidentified temporary enchants neutral and apply charge warnings only to poisons.

## 0.2.9

- Add Rough, Coarse, Heavy, Solid and Dense Weightstones for Era/Hardcore and Forever, plus Fel and Adamantite for TBC, with individual click choices, exact icons, names and remaining timers.
- Add Weightstone Auto and extend the saved stone Auto choice to select sharpening stones or weightstones independently for each equipped weapon. Refresh on equipment changes, deferring secure updates during combat.
- Cover all seven weightstones, client restrictions, durations, all clicks/hands, stock and level fallback, weapon metadata, mixed weapons and combat swaps in regression tests.

## 0.2.8

- Keep the settings gear on the same frame strata as the weapon buttons so it no longer overlays normal game windows.

## 0.2.7

- Apply sharpening stones with Left, Right, or Middle Click on the selected weapon button, including on Warriors and other non-Rogue classes.
- Add "Sharpening Stone (Auto: max damage)" to choose the strongest stocked flat-damage stone allowed by the client and character level. Update after bag changes, with secure changes deferred until combat ends. Elemental and conditional stones remain explicit choices.
- Show only stone choices to non-Rogues and migrate their old poison defaults to Auto. Rogues keep both poisons and stones.
- Add Both hands, Main hand only, and Off hand only display modes, saved per character, with compact single-button positioning.
- Audit Era, TBC and Forever stone IDs and durations, including the additional Forever Elemental item and SoD-specific variants. Display catalog durations in settings; countdowns use actual client data.
- Fix the missing minimap logo and custom-button warning with Leatrix Plus by registering through existing LibDataBroker/LibDBIcon libraries. Preserve the standalone launcher, visibility preference and saved position when these optional libraries are absent.
- Add regression coverage for stone selection, automatic fallback, class filtering, single-hand layouts, combat safety, minimap integration and texture format.

No additional addon installation is required. Forever support remains beta; live Rogue application and all client-specific replacement confirmations still require verification.

## 0.2.6

- Add a per-character "Show settings icon" option to hide the small gear beside the weapon buttons.
- Keep the gear visible by default and control it independently of the minimap button. Settings remain accessible through `/sp`.

Forever support remains beta pending live rogue testing.

## 0.2.5

- Fix intermittent `no usable rank` and missing poison click actions when the client temporarily reports owned poisons unusable.
- Select ranks by bag stock, Rogue class, and cached minimum level instead of current item usability. Keep the highest owned rank bound while metadata loads, with Blizzard validating the actual click.
- Refresh rank assignments on item-data completion and retain combat deferral without adding polling.
- Add regression coverage for every supported client's poison families and all three clicks, cold item data, level restrictions, both hands, and item-data completion during combat.

This shared application fix covers Classic Era/Hardcore, Burning Crusade Classic, and WoW Forever beta. Forever support remains beta pending live rogue testing.

## 0.2.4

- Show the exact icon, name, and remaining time of active sharpening stones on both weapon buttons.
- Recognize Rough, Coarse, Heavy, Solid, Dense, Elemental, Consecrated, and Blackfathom stones where available, plus Fel and Adamantite in TBC.
- Keep stone monitoring independent of bag contents, item usability, and cached item data.
- Keep sharpening stones monitoring-only with a neutral gray border; click assignments continue to apply poisons.
- Add regression coverage for all ten stone types, both hands, Era/TBC/Forever API paths, combat replacement, and timer expiration.

Forever support remains beta pending live rogue testing.

## 0.2.3

- Refresh poison status on weapon-enchant and weapon-slot changes so an idle monitor does not remain on `MISSING` after poison application.
- Read weapon enchants through the current Forever API, retaining support for earlier Forever builds and Classic Era/Hardcore/TBC.
- Ignore permanent enchants and prefer an applied poison when another temporary imbue is present.
- Extend `/sp api` reporting and regression tests for enchant events, both hands, and current Forever API compatibility.

Forever support remains beta pending live rogue testing.

## 0.2.2

- Display the icon of the poison actually applied to each weapon, including Crippling Poison versus Crippling Poison II.
- Keep applied-poison icons independent of bag contents and item usability while dead or a ghost.
- Apply the shared fixes to Classic Era/Hardcore, Burning Crusade Classic, and WoW Forever beta.

- Blocked slider changes during combat and deferred protected layout refreshes.
- Select the highest usable poison rank and refresh selections on character changes.
- Show the bound poison rank and its stock in each click's tooltip.
- Display unidentified temporary enchants with a neutral border and weapon icon.
- Stop timer updates when no timed weapon enchant is active.
- Respect enchants without expiration and restore font size when resetting settings.
- Added regression coverage for combat settings, poison catalogs, rank selection, and timer lifecycle.

## 0.2.0

- Added a dedicated Burning Crusade Classic TOC for client 2.5.6 / Interface 20506.
- Added Instant Poison VII, Deadly Poison VI and VII, and Wound Poison V.
- Added the TBC-only Anesthetic Poison family.
- Kept the separate WoW Forever client support in beta pending live server testing.

## 0.2.0-beta.1

- Added a dedicated WoW Forever beta TOC for client 1.60.1 / Interface 16001.
- Added the modern temporary-enchant API used by Forever while retaining the Classic Era fallback.
- Added direct poison-family detection from the beta client's weapon enchant IDs.
- Removed the invalid Distracting Poison option; item 9187 is Elixir of Greater Agility.
- Kept poison application on prebuilt secure macros and real hardware clicks.

## 0.1.3

- Kept the displayed poison tied to the actual weapon enchant until application finishes successfully.
- Prevented interrupted or cancelled poison casts from showing the selected poison as active.

## 0.1.2

- Requested poison item data during login so active-poison icons resolve promptly.
- Replaced the misleading weapon-icon fallback with a generic poison icon while poison data is loading.

## 0.1.1

- Made low-poison warnings much more prominent with a bright orange tint and glow.
- Made missing-poison warnings unmistakable with a strong red tint, glow, and white label.
- Kept normal and empty-weapon states free of warning glow.

## 0.1.0

- Promoted SimplePoisons to its first stable Classic Era and Hardcore release.
- Fixed secure poison clicks so Left, Right, and Middle Click run on mouse release.
- Added a movable settings window with a standard close button.
- Added a dedicated drag handle and Lock button for positioning the weapon buttons.
- Separated weapon labels, charges, and timers from the poison icons for readability.
- Added configurable text size with consistent font and color.
- Fixed overlapping appearance controls and improved horizontal and vertical spacing.

## 0.1.0-alpha.1

- Added linked main-hand and off-hand poison buttons.
- Added remaining time, charges, low-warning, and missing states.
- Added configurable Left, Right, and Middle Click poison assignments.
- Added automatic highest-available-rank selection.
- Added compact settings, movement, scale, orientation, and reset controls.
- Added direct gear access and a draggable green `SP` minimap button.
- Added Classic Era and Hardcore metadata and compatibility reporting.
