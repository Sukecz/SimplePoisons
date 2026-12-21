# SimplePoisons

![SimplePoisons](https://raw.githubusercontent.com/Sukecz/SimplePoisons/main/assets/logo-wide.png)

Apply and track poisons, sharpening stones, weightstones, and weapon oils with compact weapon buttons, adjustable alerts, and drag-and-drop action bar macros.

**WoW Forever caster oils** · Open **/sp → Assignments**, click an effect icon and select a Wizard Oil or Mana Oil. Select the exact rank you carry. Both Lesser Wizard Oil items share one choice. Availability depends on the current phase or event.

**Supported clients** · WoW Forever, Classic Era, Classic Hardcore, and Burning Crusade Classic. No additional addons required. [Download on CurseForge](https://www.curseforge.com/wow/addons/simple-poisons)

## Quick start

1. Type `/sp`. The gear, minimap button, and game’s AddOns settings also open the settings window.
2. Under **Assignments**, click an effect icon to choose a poison, stone, or oil. Hover a choice for its item tooltip.
3. Choose how you want to apply it. Click the **MH** or **OH** weapon button with your configured mouse binding, use a direct shortcut, or place a macro on your action bar.

### Mouse and direct shortcuts

The weapon button chooses the hand. For example, assign **Instant Poison** to **Left Click**, then click **MH** for the main hand or **OH** for the off hand. The three starting mouse assignments are editable. **+ Add slot** adds another assignment, up to 40 per character.

Click the existing binding or **Set binding**, then press a key or supported gamepad button, turn the mouse wheel, or use the capture area for a mouse click. Mouse clicks support Shift, Ctrl, and Alt. Direct shortcuts ask for a target hand and can be used without hovering over the addon. Confirm with **Assign**. The dialog shows the current game binding if the shortcut would override it while SimplePoisons is enabled. To keep both mouse and keyboard controls for the same effect, add a second assignment with that effect.

### Action bar and gamepad

Hold the left mouse button on **MH** or **OH** in an assignment’s **Action bar** column. Drag the icon to a WoW action slot and release it. You can also click the icon to pick up the macro and then click the destination slot. Use the slot’s existing gamepad or keyboard binding. In Forever’s controller interface, saved macros are also available through `/macro` and **Bind to Gamepad Action Bar**.

The addon creates a character macro and reuses an identical entry when you pick it up again. You can set it up with empty bags. The macro prefers a usable item you already carry and otherwise uses the selected item or highest eligible rank. Once on the bar, it keeps that item as your stock changes. Drag a new macro to switch ranks. Create macros and change assignments out of combat.

In Forever, a new macro for Rough or Elemental Sharpening Stone uses the standard crafted item when neither variant is in your bags. To switch variants, create the macro again with only the desired variant in your bags.

## Tracking and warnings

The button shows the effect icon, remaining time, and poison charges where supported by the client. A green border marks a healthy poison. Orange marks a low effect, red **MISSING** means there is no temporary enhancement, and gray marks a healthy stone or oil or an unidentified temporary enchant. Hover for the active effect and the exact items and stock assigned to the weapon button.

- The default low warning starts below **3 minutes** or **10 poison charges**. Stones and oils use the time threshold.
- **Play poison reminder** adds a spoken alert when a poison first runs low. Set the volume from 0% to 300% and use **Play** to try it.
- **Healthy poison opacity** can dim healthy poison buttons down to 0%. They return to full visibility on hover or when an alert needs attention.
- In Forever, when the client reports a stone or oil alongside a poison on the same weapon, the second effect appears as a bar inside the poison icon. Use **Appearance → Stone / oil bar color** to choose its normal color. Orange signals low time. Hover for the exact timer.
- Use **Test display** to preview the weapon states and reminder on any class.

## Item selection and layout

All classes can choose stones and oils. Only Rogues can choose poisons. Direct poison assignments use the highest eligible rank in your bags. **Weapon Stone (Auto: max damage)** chooses a stocked sharpening stone or weightstone for each equipped weapon. **Weightstone (Auto: max damage)** limits the selection to weightstones. Choose an oil or a situational stone explicitly. The client supplies the live timers and validates item eligibility and replacement confirmations. [Item and enchant reference](https://github.com/Sukecz/SimplePoisons/blob/main/docs/sharpening-stones.md)

Under **Appearance → Visible weapons**, **Automatic** shows one button per equipped weapon. A two-handed weapon or a weapon paired with a shield shows one button. **Both hands**, **Main hand only**, and **Off hand only** give you manual control. Use **Move Buttons**, drag the pair into place, and click **Save Position**. Orientation, scale, text size, hand labels, and the gear and minimap launchers are configurable. Settings are saved per character.

The interface follows your client language across 11 locales, including Brazilian Portuguese. Untranslated labels use English. The minimap launcher also works with LibDBIcon when another addon provides it.

## Help

- `/sp` opens settings.
- `/sp move` unlocks the weapon buttons for moving.
- `/sp lock` saves their current position.
- `/sp reset` restores defaults after confirmation.
- `/sp api` prints client and enchant API details.

For an issue, share your WoW client, the SimplePoisons version, the effect or binding involved, and any Lua error. [CurseForge comments](https://www.curseforge.com/wow/addons/simple-poisons/comments)

[Changelog](CHANGELOG.md) · [Client compatibility and verification](https://github.com/Sukecz/SimplePoisons/blob/main/COMPATIBILITY.md)
