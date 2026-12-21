-- A small explicit UI mock: unknown methods fail instead of silently succeeding.
local combat = false
local methods = {}
local function widget(name)
    local object = setmetatable({ scripts = {}, name = name }, { __index = methods })
    if name then _G[name] = object end
    if SIMPLEPOISONS_WIDGETS then
        object.id = #SIMPLEPOISONS_WIDGETS + 1
        SIMPLEPOISONS_WIDGETS[object.id] = object
    end
    return object
end
local function protectedChange(self)
    assert(not (combat and self.protected), "protected layout mutated during combat")
end
function methods:Enable() self.enabled = true end
function methods:Disable() self.enabled = false end
function methods:EnableKeyboard(value) self.keyboardEnabled = value end
function methods:EnableGamePadButton() error("capture must register the handler without changing gamepad input flags") end
function methods:EnableMouseWheel(value) self.wheelEnabled = value end
function methods:RegisterForDrag(...) self.dragButtons = { ... } end
function methods:SetPropagateKeyboardInput(value) self.propagate = value end
function methods:SetVerticalScroll(value) self.scroll = value end
function methods:GetVerticalScroll() return self.scroll or 0 end
function methods:SetScrollChild(child) self.scrollChild = child end
function methods:SetScript(event, callback) self.scripts[event] = callback end
function methods:RegisterEvent(event) self.events = self.events or {}; self.events[event] = true end
function methods:UnregisterEvent(event) self.events[event] = nil end
function methods:SetPoint(...) protectedChange(self); self.point = { ... } end
function methods:SetAllPoints(relative) protectedChange(self); self.relative = relative end
function methods:GetPoint() return "CENTER", UIParent, "CENTER", 0, 0 end
function methods:ClearAllPoints() protectedChange(self) end
function methods:SetSize(width, height) protectedChange(self); self.width, self.height = width, height end
function methods:SetScale() protectedChange(self) end
function methods:Show() protectedChange(self); self.shown = true end
function methods:Hide()
    protectedChange(self)
    self.shown = false
    if self.scripts.OnHide then self.scripts.OnHide(self) end
end
function methods:IsShown() return self.shown end
function methods:SetText(value) self.text = value end
function methods:SetTexture(value) self.texture = value end
function methods:SetChecked(value) self.checked = value end
function methods:GetChecked() return self.checked end
function methods:SetFont(_, size) self.fontSize = size end
function methods:GetFont() return "font", self.fontSize or 13, "" end
function methods:SetBackdropBorderColor(...) self.border = { ... } end
function methods:SetValue(value)
    self.value = value
    if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self, value) end
end
function methods:SetAttribute(key, value)
    assert(not combat, "secure attributes mutated during combat")
    self.attributes = self.attributes or {}
    self.attributes[key] = value
end
function methods:CreateTexture(name, layer)
    local texture = widget(name)
    texture.parent, texture.kind = self, "Texture"
    texture.layer = layer
    return texture
end
function methods:CreateFontString(_, _, font)
    local label = widget(); label.parent, label.kind, label.font = self, "Text", font; return label
end
function methods:GetHighlightTexture() return widget() end
for _, name in ipairs({
    "SetMovable", "SetClampedToScreen", "RegisterForClicks", "EnableMouse",
    "SetFrameStrata", "SetFrameLevel", "SetNormalTexture", "SetHighlightTexture", "SetAlpha", "SetTexCoord",
    "SetBlendMode", "SetColorTexture", "SetVertexColor", "SetTextColor", "SetJustifyH",
    "SetShadowOffset", "SetBackdrop", "SetBackdropColor", "SetDesaturated", "SetWidth",
    "SetHeight", "SetMinMaxValues", "SetValueStep", "SetObeyStepOnDrag", "StartMoving",
    "StopMovingOrSizing",
}) do methods[name] = function() end end

function methods:SetWidth(value) self.width = value end
function methods:SetHeight(value) self.height = value end
function methods:SetAlpha(value) protectedChange(self); self.alpha = value end
function methods:SetColorTexture(...) self.color = { ... } end
function methods:SetFrameStrata(value) self.strata = value end
function methods:SetFrameLevel(value) self.frameLevel = value end
function methods:GetFrameLevel() return self.frameLevel or 1 end
function methods:SetBackdrop(value) self.backdrop = value end
function methods:SetBackdropColor(...) self.background = { ... } end
function methods:SetTextColor(...) self.color = { ... } end
function methods:StartMoving() protectedChange(self); self.moving = true end
function methods:StopMovingOrSizing() protectedChange(self); self.moving = false end

UIParent = widget()
Minimap = widget()
BackdropTemplateMixin = {}
CreateFrame = function(kind, name, parent, template)
    local frame = widget(name)
    frame.kind, frame.parent, frame.template = kind, parent, template
    if template and template:find("SecureActionButtonTemplate", 1, true) then
        frame.protected = true
        parent.protected = true
    elseif template == "OptionsSliderTemplate" then
        frame.height = 16
        for _, suffix in ipairs({ "Low", "High", "Text" }) do
            local label = widget(name .. suffix)
            label.kind, label.parent, label.font = "Text", frame, "GameFontHighlightSmall"
            label.width, label.height = suffix == "Text" and 278 or 35, 18
            label:SetPoint(suffix == "High" and "TOPRIGHT" or "TOPLEFT", 0, suffix == "Text" and 23 or -17)
        end
    elseif template == "InterfaceOptionsCheckButtonTemplate" then
        frame.width, frame.height = 26, 26
        frame.Text = widget()
        frame.Text.kind, frame.Text.parent, frame.Text.font = "Text", frame, "GameFontHighlightSmall"
        frame.Text:SetPoint("LEFT", frame, "RIGHT", 0, 0)
    end
    return frame
end
UIDropDownMenu_SetWidth = function(frame, width) frame.width, frame.height = width + 50, 32 end
UIDropDownMenu_SetSelectedValue = function() end
UIDropDownMenu_SetText = function(frame, value) frame.text = value end
local menuItems
UIDropDownMenu_Initialize = function(frame, initialize)
    frame.initialize = initialize
    local previous = menuItems
    menuItems = {}
    -- Blizzard immediately calls (self, level, menuList), even during creation.
    initialize(frame, nil, nil)
    menuItems = previous
end
UIDropDownMenu_CreateInfo = function() return {} end
UIDropDownMenu_AddButton = function(info, level)
    assert(level == nil or type(level) == "number", "dropdown level must not be a frame")
    menuItems[#menuItems + 1] = info
end
local nativeCategories = {}
InterfaceOptions_AddCategory = function(category) nativeCategories[#nativeCategories + 1] = category end
StaticPopupDialogs = {}
SlashCmdList = {}

GetInventoryItemID = function() return 100 end
GetItemInfoInstant = function() return 100, nil, nil, nil, nil, 2, 7 end

local ns = {}
-- Load the shipped runtime order instead of maintaining a second file list.
for line in io.lines("SimplePoisons.toc") do
    if line:match("^[^#%s].*%.lua$") then
        local path = line:gsub("\\", "/")
        assert(loadfile(path))("SimplePoisons", ns)
    end
end
local states = {
    [16] = { hasWeapon = true, hasEnchant = false, expirationMS = 0, charges = 0 },
    [17] = { hasWeapon = true, hasEnchant = false, expirationMS = 0, charges = 0 },
}
local counts = { [8927] = 3, [8928] = 2 }
local playerLevel = 60
local itemLevels = { [8927] = 44, [8928] = 52 }
local itemDataLoaded = false
UnitLevel = function() return playerLevel end
GetItemInfo = function(id)
    if itemDataLoaded then
        return "item:" .. id, nil, nil, nil, itemLevels[id] or 20
    end
end
-- The client can report every poison unusable during login or while dead.
IsUsableItem = function() return false end
C_Item = { IsUsableItem = function() return false end }
local reads = 0
local realGetWeaponState = ns.ApiCompat.GetWeaponState
ns.ApiCompat.IsCombatLocked = function() return combat end
ns.ApiCompat.IsRogue = function() return true end
ns.ApiCompat.GetWeaponState = function(_, slot) reads = reads + 1; return states[slot] end
ns.ApiCompat.GetWeaponTexture = function(_, slot) return "weapon:" .. slot end
ns.ApiCompat.DetectPoisonFamily = function(_, _, enchant) return ns.PoisonData:GetFamilyByEnchantID(enchant) end
ns.ApiCompat.GetItemCount = function(_, id) return counts[id] or 0 end
ns.ApiCompat.GetItemIcon = function(_, id) return "poison:" .. id end
ns.ApiCompat.GetItemName = function(_, id) return id == 8928 and "Instant Poison VI" or nil end
ns.ApiCompat.RequestItemData = function() end
ns.Core.Print = function() end
ns.Core:OnEvent("ADDON_LOADED", "SimplePoisons")
ns.Options:Open()
local main = ns.Buttons.mainButton
local anchor = ns.Buttons.anchor
local settings = ns.Options.frame
local gear = ns.Buttons.settingsButton
local minimap = ns.MinimapButton.button
assert(settings.showHandLabels:GetChecked() and main.slotText.text == "MH")
assert(ns.Buttons.offButton.slotText.text == "OH")
local originalTime, originalCharges = main.timeText.text, main.chargeText.text
settings.showHandLabels:SetChecked(false)
settings.showHandLabels.scripts.OnClick(settings.showHandLabels)
assert(main.slotText.text == "" and ns.Buttons.offButton.slotText.text == "")
assert(main.timeText.text == originalTime and main.chargeText.text == originalCharges)
assert(main:IsShown() and ns.Buttons.offButton:IsShown(), "only the labels are hidden")
settings:Hide()
ns.Options:Open()
assert(not settings.showHandLabels:GetChecked(), "reopening settings preserves the preference")
combat = true
settings.showHandLabels:SetChecked(true)
settings.showHandLabels.scripts.OnClick(settings.showHandLabels)
assert(not settings.showHandLabels:GetChecked() and main.slotText.text == "")
assert(not ns.Database:Get("showHandLabels"), "combat rejects label changes")
combat = false
settings.showHandLabels:SetChecked(true)
settings.showHandLabels.scripts.OnClick(settings.showHandLabels)
assert(main.slotText.text == "MH" and ns.Buttons.offButton.slotText.text == "OH")
local layers = { BACKGROUND = 0, BORDER = 1, ARTWORK = 2, OVERLAY = 3, HIGHLIGHT = 4 }
assert(minimap and minimap:IsShown())
assert(_G.SimplePoisonsMinimapButtonIcon == minimap.icon, "collectors can resolve the named icon")
assert(layers[minimap.background.layer] < layers[minimap.icon.layer])
assert(layers[minimap.border.layer] < layers[minimap.icon.layer],
    "even an opaque stock border must not cover the custom minimap logo")
assert(minimap.icon.texture == "Interface\\AddOns\\SimplePoisons\\assets\\minimap-icon.tga")
assert(gear:IsShown() and settings.showSettingsIcon:GetChecked())
settings.showSettingsIcon:SetChecked(false)
settings.showSettingsIcon.scripts.OnClick(settings.showSettingsIcon)
assert(not gear:IsShown() and not ns.Database:Get("showSettingsIcon"))
assert(ns.Database:Get("showMinimap"), "hiding the gear preserves the minimap preference")
settings:Hide()
ns.SlashCommands:Handle("")
assert(settings:IsShown() and not settings.showSettingsIcon:GetChecked(),
    "/sp must still open settings with the gear hidden")
combat = true
settings.showSettingsIcon:SetChecked(true)
settings.showSettingsIcon.scripts.OnClick(settings.showSettingsIcon)
assert(not gear:IsShown() and not ns.Database:Get("showSettingsIcon"))
assert(not settings.showSettingsIcon:GetChecked(), "combat reverts the checkbox")
combat = false
settings.showSettingsIcon:SetChecked(true)
settings.showSettingsIcon.scripts.OnClick(settings.showSettingsIcon)
assert(gear:IsShown() and ns.Database:Get("showSettingsIcon"))
assert(not anchor.scripts.OnUpdate and not ns.Core.frame.scripts.OnUpdate, "idle means no polling")
assert(main.missingText.shown)
assert(main.availableItems.LeftButton == 8928,
    "cold item data and transient unusability must not remove the owned poison")
assert(main.attributes.macrotext1 == "/use item:8928\n/use 16")
assert(ns.Buttons.offButton.attributes.macrotext1 == "/use item:8928\n/use 17")
for _, family in ipairs({ "instant", "deadly", "crippling", "wound", "mindNumbing" }) do
    local ids = ns.PoisonData:GetItemIDs(family)
    local id = ids[#ids]
    counts[id] = 2
    assert(ns.PoisonData:GetAvailableItem(family) == id,
        "all owned Era poison families stay selectable before item data arrives")
    if family ~= "instant" then counts[id] = nil end
end
itemDataLoaded = true
ns.Core:OnEvent("ITEM_DATA_LOAD_RESULT", 8928, true)
assert(ns.Core.frame.events.ITEM_DATA_LOAD_RESULT)
assert(main.availableItems.LeftButton == 8928)

do
    local row = settings.slotRows[1]
    local count = counts[8928]
    assert(row.mainMacro.icon.texture == "poison:8928")
    counts[8928] = 0
    ns.Core:OnEvent("BAG_UPDATE_DELAYED")
    assert(row.mainMacro.icon.texture == "poison:8927" and row.choice.stock.text == string.format(ns.L.STOCK, 3),
        "open assignments follow stocked ranks and show the item that dragging will select")
    counts[8928] = count
    ns.Core:OnEvent("BAG_UPDATE_DELAYED")
    assert(row.mainMacro.icon.texture == "poison:8928")
end

-- A full auction scan must not schedule UI work for unrelated item loads.
do
    local callbacks = {}
    C_Timer = { After = function(_, callback) callbacks[#callbacks + 1] = callback end }
    local onEvent = ns.Core.frame.scripts.OnEvent
    local before, availableItems = reads, main.availableItems
    for itemID = 100000, 109999 do
        onEvent(ns.Core.frame, "GET_ITEM_INFO_RECEIVED", itemID, true)
        onEvent(ns.Core.frame, "ITEM_DATA_LOAD_RESULT", itemID, true)
    end
    onEvent(ns.Core.frame, "ITEM_DATA_LOAD_RESULT", 8928, false)
    onEvent(ns.Core.frame, "GET_ITEM_INFO_RECEIVED", 100, false)
    assert(#callbacks == 0 and reads == before and main.availableItems == availableItems,
        "unrelated and failed loads must leave weapon reads and secure bindings alone")

    onEvent(ns.Core.frame, "GET_ITEM_INFO_RECEIVED", 8928, true)
    onEvent(ns.Core.frame, "ITEM_DATA_LOAD_RESULT", 8928, true)
    onEvent(ns.Core.frame, "ITEM_DATA_LOAD_RESULT", 12404, true)
    assert(#callbacks == 1 and reads == before, "a burst of relevant loads shares one delayed refresh")
    callbacks[1]()
    assert(reads == before + 2 and main.availableItems ~= availableItems,
        "the refresh updates both hands and secure bindings")
    C_Timer = nil
end
print("Item data events: 20,000 unrelated loads ignored and relevant events batched")

-- A completed poison application can emit only the dedicated enchant event.
-- It must wake an idle monitor, including in combat, without changing clicks.
states[16] = { hasWeapon = true, hasEnchant = true, hasExpirationTime = true,
    expirationMS = 600000, charges = 100, enchantID = 625 }
combat = true
local boundMacro = main.attributes.macrotext1
ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
assert(not main.missingText.shown and main.icon.texture == "poison:8928")
assert(anchor.scripts.OnUpdate, "enchant events wake the idle timer")
assert(main.attributes.macrotext1 == boundMacro)
assert(ns.Core.frame.events.WEAPON_ENCHANT_CHANGED)
assert(ns.Core.frame.events.WEAPON_SLOT_CHANGED)
states[16] = { hasWeapon = true, hasEnchant = false, expirationMS = 0, charges = 0 }
ns.Core:OnEvent("WEAPON_SLOT_CHANGED")
assert(main.missingText.shown and not anchor.scripts.OnUpdate)
combat = false

-- Enter combat with settings already open, then drag every slider.
combat = true
for _, entry in ipairs({
    { settings.scale, "scale", 1.4 }, { settings.textSize, "textSize", 18 },
    { settings.lowTime, "lowMinutes", 8 }, { settings.lowCharges, "lowCharges", 30 },
}) do
    local old = ns.Database:Get(entry[2])
    entry[1]:SetValue(entry[3])
    assert(ns.Database:Get(entry[2]) == old)
    assert(entry[1].value == old, "slider must return to the saved value")
end
ns.Buttons:ApplyLayout()
ns.Buttons:ApplyTextStyle()
ns.Buttons:ApplyPosition()
assert(ns.Buttons.layoutPending and ns.Buttons.textStylePending and ns.Buttons.positionPending)
counts[8928] = 0
ns.Core:OnEvent("BAG_UPDATE_DELAYED")
assert(ns.SecureActions.refreshPending)
assert(main.availableItems.LeftButton == 8928, "combat preserves the exact bound item")

local tooltipLines = {}
GameTooltip = {
    SetOwner = function(self, owner) self.owner = owner; tooltipLines = {} end,
    IsOwned = function(self, owner) return self.owner == owner end,
    SetText = function() end,
    AddLine = function(_, text) tooltipLines[#tooltipLines + 1] = text end,
    AddDoubleLine = function(_, _, text) tooltipLines[#tooltipLines + 1] = text end,
    Show = function() end,
    Hide = function(self) self.owner = nil end,
}
ns.Buttons:ShowTooltip(main)
local tooltip = table.concat(tooltipLines, "\n")
assert(tooltip:find("Instant Poison VI (0 in bags)", 1, true))
assert(tooltip:find(ns.L.PENDING_REFRESH, 1, true))
combat = false
ns.Core:OnEvent("PLAYER_REGEN_ENABLED")
assert(not ns.Buttons.layoutPending and not ns.Buttons.textStylePending and not ns.Buttons.positionPending)
assert(main.availableItems.LeftButton == 8927)
assert(main.attributes.macrotext1 == "/use item:8927\n/use 16")
ns.Buttons:ShowTooltip(main)
assert(table.concat(tooltipLines, "\n"):find("Instant Poison (Rank 5) (3 in bags)", 1, true))
states[16] = { hasWeapon = true, hasEnchant = true, hasExpirationTime = true,
    expirationMS = 600000, charges = 20, enchantID = 625 }
ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
main.scripts.OnEnter(main)
states[16] = { hasWeapon = true, hasEnchant = true, hasExpirationTime = true,
    expirationMS = 240000, charges = 8, enchantID = 625 }
anchor.scripts.OnUpdate(anchor, 0.2)
tooltip = table.concat(tooltipLines, "\n")
assert(tooltip:find("Time left: 4m", 1, true) and tooltip:find("Charges: 8", 1, true),
    "an open tooltip follows the primary effect without leaving and re-entering")
counts[8927] = 2
ns.Core:OnEvent("BAG_UPDATE_DELAYED")
assert(table.concat(tooltipLines, "\n"):find("Instant Poison (Rank 5) (2 in bags)", 1, true))
counts[8927] = 3
states[16] = { hasWeapon = true, hasEnchant = false, expirationMS = 0, charges = 0 }
ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
assert(table.concat(tooltipLines, "\n"):find(ns.L.MISSING, 1, true))
main.scripts.OnLeave(main)
counts[8928] = 2
playerLevel = 51
ns.Core:OnEvent("BAG_UPDATE_DELAYED")
assert(main.availableItems.LeftButton == 8927)
playerLevel = 52
ns.Core:OnEvent("UNIT_LEVEL", "player")
assert(main.availableItems.LeftButton == 8928, "level unlock rebuilds the secure click")

-- Delayed metadata corrects the chosen rank without waiting for a bag event.
playerLevel = 51
itemDataLoaded = false
ns.Core:OnEvent("PLAYER_ENTERING_WORLD")
assert(main.availableItems.LeftButton == 8928)
itemDataLoaded = true
ns.Core:OnEvent("ITEM_DATA_LOAD_RESULT", 8928, true)
assert(main.availableItems.LeftButton == 8927)
assert(main.attributes.macrotext1 == "/use item:8927\n/use 16")
assert(ns.Buttons.offButton.attributes.macrotext1 == "/use item:8927\n/use 17")
playerLevel = 60
ns.Core:OnEvent("UNIT_LEVEL", "player")
combat = true
playerLevel = 51
ns.Core:OnEvent("ITEM_DATA_LOAD_RESULT", 8928, true)
assert(main.availableItems.LeftButton == 8928 and ns.SecureActions.refreshPending)
combat = false
ns.Core:OnEvent("PLAYER_REGEN_ENABLED")
assert(main.availableItems.LeftButton == 8927)
playerLevel = 60
ns.Core:OnEvent("UNIT_LEVEL", "player")

-- Inventory events wake the timer; no ticker remains after expiration.
states[16] = { hasWeapon = true, hasEnchant = true, hasExpirationTime = true,
    expirationMS = 600000, charges = 100, enchantID = 625 }
ns.Core:OnEvent("UNIT_INVENTORY_CHANGED", "player")
assert(anchor.scripts.OnUpdate)
assert(main.familyKey == "instant" and main.icon.texture == "poison:8928")
assert(main.visual.border[2] == 0.72 and not main.warningGlow.shown)
reads = 0
anchor.scripts.OnUpdate(anchor, 0.1)
assert(reads == 0)
anchor.scripts.OnUpdate(anchor, 0.1)
assert(reads == 2)
states[16].expirationMS = 60000
ns.Buttons:Refresh()
assert(main.warningGlow.shown)
states[16] = { hasWeapon = true, hasEnchant = false, expirationMS = 0, charges = 0 }
anchor.scripts.OnUpdate(anchor, 0.2)
assert(not anchor.scripts.OnUpdate and main.missingText.shown)

-- Non-poison enchants stay neutral even when nearly expired.
states[16] = { hasWeapon = true, hasEnchant = true, hasExpirationTime = true,
    expirationMS = 5000, charges = 0, enchantID = 999999 }
ns.Core:OnEvent("UNIT_INVENTORY_CHANGED", "player")
assert(main.familyKey == nil and main.icon.texture == "weapon:16")
assert(main.visual.border[1] == 0.55 and not main.warningGlow.shown)
assert(not main.missingText.shown)
ns.Buttons:ShowTooltip(main)
assert(table.concat(tooltipLines, "\n"):find(ns.L.OTHER_ENCHANT, 1, true))
states[16].hasExpirationTime = false
states[16].expirationMS = 0
ns.Buttons:Refresh()
assert(not anchor.scripts.OnUpdate and main.timeText.text == "")

-- One active off-hand timer is enough; zero charges do not warn in TBC.
states[17] = { hasWeapon = true, hasEnchant = true, hasExpirationTime = true,
    expirationMS = 3600000, charges = 0, enchantID = 625 }
ns.Core:OnEvent("UNIT_INVENTORY_CHANGED", "player")
assert(anchor.scripts.OnUpdate and not ns.Buttons.offButton.warningGlow.shown)
assert(ns.Buttons.offButton.chargeText.text == "")
states[17].hasEnchant = false
ns.Buttons:Refresh()
assert(not anchor.scripts.OnUpdate)

-- Stones replace the poison identity in combat without changing secure clicks.
combat = true
local stoneMacro = main.attributes.macrotext1
states[16] = { hasWeapon = true, hasEnchant = true, hasExpirationTime = true,
    expirationMS = 125000, charges = 0, enchantID = 1643 }
ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
assert(main.familyKey == nil and main.icon.texture == "poison:12404")
assert(main.timeText.text == "3m" and main.chargeText.text == "")
assert(not main.missingText.shown and anchor.scripts.OnUpdate)
assert(main.attributes.macrotext1 == stoneMacro)
ns.Buttons:ShowTooltip(main)
tooltip = table.concat(tooltipLines, "\n")
assert(tooltip:find("Dense Sharpening Stone", 1, true))
assert(not tooltip:find(ns.L.UNKNOWN_ENCHANT, 1, true))
assert(not tooltip:find(ns.L.OTHER_ENCHANT, 1, true))
states[16].expirationMS = 5000
anchor.scripts.OnUpdate(anchor, 0.2)
assert(main.timeText.text == "5s" and main.warningGlow.shown and main.visual.border[2] == 0.32)
states[16] = { hasWeapon = true, hasEnchant = false, expirationMS = 0, charges = 0 }
anchor.scripts.OnUpdate(anchor, 0.2)
assert(main.missingText.shown and main.icon.texture == "weapon:16")
assert(not anchor.scripts.OnUpdate and main.timeText.text == "")
assert(main.attributes.macrotext1 == stoneMacro)
combat = false

settings.textSize:SetValue(18)
assert(main.timeText.fontSize == 18)
settings.showSettingsIcon:SetChecked(false)
settings.showSettingsIcon.scripts.OnClick(settings.showSettingsIcon)
settings.showHandLabels:SetChecked(false)
settings.showHandLabels.scripts.OnClick(settings.showHandLabels)
StaticPopupDialogs.SIMPLEPOISONS_CONFIRM_RESET.OnAccept()
assert(main.timeText.fontSize == 13)
assert(gear:IsShown() and settings.showSettingsIcon:GetChecked(), "reset restores the gear")
assert(settings.showHandLabels:GetChecked() and main.slotText.text == "MH",
    "reset restores MH/OH labels")

-- Every supported client's families retain both-hand macros with a cold cache
-- and false usability, and after item-data completion or revival.
WOW_PROJECT_BURNING_CRUSADE_CLASSIC = 5
playerLevel = 70
local clients = {
    { name = "Era/Hardcore", project = 2, modern = false },
    { name = "TBC", project = 5, modern = true },
    { name = "Forever", project = 99, modern = true },
}
for _, client in ipairs(clients) do
    WOW_PROJECT_ID = client.project
    C_Item.GetItemInfo = client.modern and GetItemInfo or nil
    ns.ApplicationData:RequestItemData()
    for _, option in ipairs(ns.PoisonData:GetOptions()) do
        local ids = ns.PoisonData:GetItemIDs(option.value)
        local id = ids[#ids]
        counts[id] = 2
        ns.Database:SetClick("LeftButton", option.value)
        ns.Database:SetClick("RightButton", option.value)
        ns.Database:SetClick("MiddleButton", option.value)
        itemDataLoaded = false
        ns.Core:OnEvent("PLAYER_ENTERING_WORLD")
        for _, event in ipairs({ "ITEM_DATA_LOAD_RESULT", "GET_ITEM_INFO_RECEIVED", "PLAYER_ALIVE" }) do
            for _, button in ipairs({ main, ns.Buttons.offButton }) do
                for suffix = 1, 3 do
                    assert(button.attributes["macrotext" .. suffix]
                        == string.format("/use item:%d\n/use %d", id, button.slotID),
                        client.name .. " " .. option.value .. " must retain every hardware-click macro")
                end
            end
            itemDataLoaded = true
            local before = reads
            ns.Core:OnEvent(event, id, true)
            assert(reads == before + 2, client.name .. " " .. option.value .. " must refresh for " .. event)
        end
    end
end
assert(not anchor.scripts.OnUpdate and not ns.Core.frame.scripts.OnUpdate,
    "rank readiness must not add idle polling")
print("Rank readiness: Era/Hardcore, TBC, Forever, all families and clicks, both hands passed")
print("UI combat, tooltip, rank refresh, enchant state, and timer lifecycle tests passed")

-- Exercise the real dropdown callbacks, persisted one-hand layout and combat guard.
local function selectOption(dropdown, value)
    if dropdown.Select then dropdown:Select(value); return end
    menuItems = {}
    dropdown:initialize()
    for _, item in ipairs(menuItems) do
        if item.value == value then item.func(); return end
    end
    error("Missing menu option: " .. value)
end
ns.ApiCompat.IsRogue = function() return false end
WOW_PROJECT_CAMELOT = 18
WOW_PROJECT_ID = 18
counts[12404] = 5
selectOption(settings.leftClick, "stone:1643")
assert(main.attributes.macrotext1 == "/use item:12404\n/use 16")
assert(ns.Buttons.offButton.attributes.macrotext1 == "/use item:12404\n/use 17")
ns.Database:Set("orientation", "VERTICAL")
selectOption(settings.hands, "MAIN")
assert(main:IsShown() and not ns.Buttons.offButton:IsShown())
assert(anchor.width == 48 and anchor.height == 48)
assert(ns.Database:Initialize(SimplePoisonsDB).hands == "MAIN")
assert(ns.Database:GetClick("LeftButton") == "stone:1643")
selectOption(settings.hands, "OFF")
assert(not main:IsShown() and ns.Buttons.offButton:IsShown())
assert(anchor.width == 48 and anchor.height == 48)
assert(ns.Buttons.offButton.point[1] == "CENTER")
combat = true
selectOption(settings.hands, "BOTH")
selectOption(settings.leftClick, "stone:40")
assert(ns.Database:Get("hands") == "OFF" and ns.Database:GetClick("LeftButton") == "stone:1643")
counts[12404] = 0
counts[2862] = 5
ns.Core:OnEvent("BAG_UPDATE_DELAYED")
assert(main.attributes.macrotext1 == "/use item:12404\n/use 16")
ns.Database:Set("hands", "MAIN")
ns.Buttons:ApplyLayout()
assert(ns.Buttons.layoutPending and not main:IsShown())
combat = false
ns.Core:OnEvent("PLAYER_REGEN_ENABLED")
assert(main:IsShown() and not ns.Buttons.offButton:IsShown())
assert(not main.attributes.macrotext1, "an exhausted stone never silently substitutes a different strength")
selectOption(settings.hands, "BOTH")
assert(main:IsShown() and ns.Buttons.offButton:IsShown())
assert(anchor.width == 48 and anchor.height > 96)
selectOption(settings.orientation, "HORIZONTAL")
assert(anchor.width == 101 and anchor.height == 48)
-- A hidden hand's timer alone must not keep polling active.
states[16] = { hasWeapon = true, hasEnchant = false, expirationMS = 0, charges = 0 }
states[17] = { hasWeapon = true, hasEnchant = true, hasExpirationTime = true,
    expirationMS = 123000, charges = 0, enchantID = 1643 }
ns.Buttons:Refresh(true)
assert(anchor.scripts.OnUpdate)
selectOption(settings.hands, "MAIN")
assert(not anchor.scripts.OnUpdate)
selectOption(settings.hands, "OFF")
assert(anchor.scripts.OnUpdate and ns.Buttons.offButton.timeText.text == "3m")
StaticPopupDialogs.SIMPLEPOISONS_CONFIRM_RESET.OnAccept()
assert(ns.Database:Get("hands") == "AUTO" and main:IsShown() and ns.Buttons.offButton:IsShown())
print("Warrior stone clicks, one-hand geometry, persistence, combat deferral and visible timers passed")

do
    local getItemID, getItemInfoInstant = GetInventoryItemID, GetItemInfoInstant
    local equipped = { [16] = 100, [17] = 101 }
    local shieldLoaded = false
    local off = ns.Buttons.offButton
    GetInventoryItemID = function(_, slot) return equipped[slot] end
    GetItemInfoInstant = function(id)
        if id == 103 and not shieldLoaded then return end
        local shield = id == 102 or id == 103
        return id, nil, nil, nil, nil, shield and 4 or 2, shield and 6 or 7
    end
    assert(settings.hands.text == ns.L.AUTO_VISIBLE_WEAPONS)
    assert(main:IsShown() and off:IsShown())
    combat = true
    equipped[17] = nil
    ns.Core:OnEvent("PLAYER_EQUIPMENT_CHANGED", 17)
    assert(ns.Buttons.layoutPending and off:IsShown())
    combat = false
    ns.Core:OnEvent("PLAYER_REGEN_ENABLED")
    assert(main:IsShown() and not off:IsShown() and anchor.width == 48)
    assert(not anchor.scripts.OnUpdate, "the hidden off-hand timer must stop polling")
    equipped[17] = 102
    ns.Core:OnEvent("PLAYER_EQUIPMENT_CHANGED", 17)
    assert(not off:IsShown(), "a shield is not a second weapon")
    equipped[17] = 103
    ns.Core:OnEvent("PLAYER_EQUIPMENT_CHANGED", 17)
    assert(off:IsShown(), "an occupied slot stays visible while its item data loads")
    shieldLoaded = true
    ns.Core:OnEvent("ITEM_DATA_LOAD_RESULT", 103, true)
    assert(not off:IsShown(), "the loaded shield is hidden without another equipment change")
    equipped[16] = nil
    equipped[17] = 101
    ns.Core:OnEvent("UNIT_INVENTORY_CHANGED", "player")
    assert(not main:IsShown() and off:IsShown() and off.point[1] == "CENTER")
    equipped[17] = nil
    ns.Core:OnEvent("PLAYER_EQUIPMENT_CHANGED", 17)
    assert(not main:IsShown() and not off:IsShown() and gear:IsShown())
    selectOption(settings.hands, "BOTH")
    assert(settings.hands.text == ns.L.BOTH_HANDS)
    assert(main:IsShown() and off:IsShown() and anchor.width == 101)
    assert(ns.Database:Initialize(SimplePoisonsDB).hands == "BOTH")
    equipped[16] = 100
    equipped[17] = 102
    local getWeaponState = ns.ApiCompat.GetWeaponState
    ns.ApiCompat.GetWeaponState = realGetWeaponState
    ns.Core:OnEvent("PLAYER_EQUIPMENT_CHANGED", 17)
    assert(main:IsShown() and off:IsShown(), "manual Both hands ignores equipment changes")
    assert(off.missingText.text == ns.L.NO_WEAPON, "a visible shield should never claim a missing weapon buff")
    local getWeaponEnchantInfo = GetWeaponEnchantInfo
    GetWeaponEnchantInfo = function() return false, nil, nil, nil, true, 120000, 0, 2684 end
    ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
    assert(not off.missingText:IsShown() and off.icon.texture == "poison:23122" and off.timeText.text == "2m",
        "monitor a supported temporary enhancement when the client reports it on a shield")
    GetWeaponEnchantInfo = getWeaponEnchantInfo
    ns.ApiCompat.GetWeaponState = getWeaponState
    selectOption(settings.hands, "AUTO")
    assert(main:IsShown() and not off:IsShown() and anchor.width == 48)
    GetInventoryItemID, GetItemInfoInstant = getItemID, getItemInfoInstant
    ns.Core:OnEvent("PLAYER_EQUIPMENT_CHANGED", 16)
    assert(main:IsShown() and off:IsShown() and anchor.width == 101)
end
print("Automatic hand visibility: equipment, shields, cold data, layout, timers and combat deferral passed")

-- Auto choices rebind on bag events, preserving the real bound item in combat.
counts[12404], counts[7964], counts[2862] = 2, 3, 4
selectOption(settings.leftClick, "stone:auto")
assert(main.attributes.macrotext1 == "/use item:12404\n/use 16")
ns.Buttons:ShowTooltip(main)
assert(table.concat(tooltipLines, "\n"):find("Dense Sharpening Stone (2 in bags)", 1, true))
combat = true
counts[12404] = 0
ns.Core:OnEvent("BAG_UPDATE_DELAYED")
assert(main.attributes.macrotext1 == "/use item:12404\n/use 16")
ns.Buttons:ShowTooltip(main)
assert(table.concat(tooltipLines, "\n"):find("Dense Sharpening Stone (0 in bags)", 1, true))
combat = false
ns.Core:OnEvent("PLAYER_REGEN_ENABLED")
assert(main.attributes.macrotext1 == "/use item:7964\n/use 16")
assert(ns.Buttons.offButton.attributes.macrotext1 == "/use item:7964\n/use 17")
counts[12404] = 5
ns.Core:OnEvent("BAG_UPDATE_DELAYED")
assert(main.attributes.macrotext1 == "/use item:12404\n/use 16")
print("Auto stone UI: dropdown, exact tooltip, bag upgrades and combat-safe fallback passed")

-- Mixed weapons select independently and equipment swaps respect combat lockdown.
local weaponSubclasses = { [100] = 7, [101] = 4 }
local weapons = { [16] = 100, [17] = 101 }
GetInventoryItemID = function(_, slot) return weapons[slot] end
GetItemInfoInstant = function(id) return id, nil, nil, nil, nil, 2, weaponSubclasses[id] end
counts[12643] = 4
for _, project in ipairs({ 2, 5, 18 }) do
    WOW_PROJECT_ID = project
    ns.ApplicationData:RequestItemData()
    ns.Core:OnEvent("PLAYER_EQUIPMENT_CHANGED", 17)
    assert(main.attributes.macrotext1 == "/use item:12404\n/use 16")
    assert(ns.Buttons.offButton.attributes.macrotext1 == "/use item:12643\n/use 17")
end
ns.Buttons:ShowTooltip(ns.Buttons.offButton)
assert(table.concat(tooltipLines, "\n"):find("Dense Weightstone (4 in bags)", 1, true))
combat = true
weapons[16], weapons[17] = 101, 100
ns.Core:OnEvent("PLAYER_EQUIPMENT_CHANGED", 16)
assert(main.attributes.macrotext1 == "/use item:12404\n/use 16")
assert(ns.Buttons.offButton.attributes.macrotext1 == "/use item:12643\n/use 17")
combat = false
ns.Core:OnEvent("PLAYER_REGEN_ENABLED")
assert(main.attributes.macrotext1 == "/use item:12643\n/use 16")
assert(ns.Buttons.offButton.attributes.macrotext1 == "/use item:12404\n/use 17")
weapons[17] = nil
ns.Core:OnEvent("UNIT_INVENTORY_CHANGED", "player")
assert(not ns.Buttons.offButton.attributes.macrotext1, "empty hand has no auto macro")
weapons[17] = 102
ns.Core:OnEvent("PLAYER_EQUIPMENT_CHANGED", 17)
assert(not ns.Buttons.offButton.attributes.macrotext1, "unknown weapon waits for metadata")
weaponSubclasses[102] = 4
ns.Core:OnEvent("ITEM_DATA_LOAD_RESULT", 100, true)
assert(not ns.Buttons.offButton.attributes.macrotext1, "old weapon data must not refresh the new weapon")
ns.Core:OnEvent("ITEM_DATA_LOAD_RESULT", 102, true)
assert(ns.Buttons.offButton.attributes.macrotext1 == "/use item:12643\n/use 17")

counts[287980], counts[18262] = 1, 1
itemLevels[287980] = playerLevel + 1
itemDataLoaded = false
selectOption(settings.leftClick, "stone:2506")
assert(main.attributes.macrotext1 == "/use item:287980\n/use 16")
itemDataLoaded = true
ns.Core:OnEvent("GET_ITEM_INFO_RECEIVED", 287980, true)
assert(main.attributes.macrotext1 == "/use item:18262\n/use 16",
    "Forever's alternate elemental stone must refresh when its required level loads")
counts[287980], counts[18262], itemLevels[287980] = nil, nil, nil
selectOption(settings.leftClick, "weight:auto")
assert(main.attributes.macrotext1 == "/use item:12643\n/use 16")
print("Mixed weapons: per-hand Auto, all clients, equipment swaps, combat, empty/cold hand and dropdown passed")

for _, project in ipairs({ 2, 5, 18 }) do
    WOW_PROJECT_ID = project
    for _, row in ipairs({ { 40, 2862 }, { 13, 2863 }, { 14, 2871 }, { 483, 7964 },
        { 1643, 12404 }, { 2506, 18262 }, { 2684, 23122 }, { 7098, 211845 },
        { 2712, 23528 }, { 2713, 23529 }, { 19, 3239 }, { 20, 3240 }, { 21, 3241 },
        { 484, 7965 }, { 1703, 12643 }, { 2954, 28420 }, { 2955, 28421 } }) do
        if ns.SharpeningData:GetByEnchantID(row[1]) then
            for _, slot in ipairs({ 16, 17 }) do
                states[slot] = { hasWeapon = true, hasEnchant = true, hasExpirationTime = true,
                    expirationMS = 180000, charges = 1, enchantID = row[1] }
            end
            ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
            for _, button in ipairs({ main, ns.Buttons.offButton }) do
                assert(button.icon.texture == "poison:" .. row[2])
                assert(button.timeText.text == "3m" and button.visual.border[1] == 0.55)
                assert(not button.warningGlow.shown and not button.missingText.shown)
                ns.Buttons:ShowTooltip(button)
                assert(table.concat(tooltipLines, "\n"):find(
                    ns.SharpeningData:GetByEnchantID(row[1]).label, 1, true))
            end
            combat = true
            for _, slot in ipairs({ 16, 17 }) do
                states[slot].expirationMS = 179999
                states[slot].charges = 0
            end
            anchor.scripts.OnUpdate(anchor, 0.2)
            for _, button in ipairs({ main, ns.Buttons.offButton }) do
                assert(button.warningGlow.shown and button.visual.border[2] == 0.32,
                    "every known stone warns below the time threshold, including during combat")
                assert(button.chargeText.text == "")
            end
            combat = false
        end
    end
end
for _, slot in ipairs({ 16, 17 }) do
    states[slot] = { hasWeapon = true, hasEnchant = false, expirationMS = 0, charges = 0 }
end
ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
assert(not anchor.scripts.OnUpdate, "weightstone expiration stops timer polling")
print("Stone UI: all clients/types, both hands, threshold boundary, orange glow in combat, tooltip and expiration passed")

-- The collector's standard path must receive the actual logo, not guess a region.
-- Supply the libraries after addon initialization to exercise PLAYER_LOGIN retry.
local legacyMinimap = ns.MinimapButton.button
local registrations, registeredObject, registeredSettings = 0
local libraryButton = widget("LibDBIcon10_SimplePoisons")
libraryButton.icon = widget()
local library = {}
function library:Register(name, object, settings)
    assert(name == "SimplePoisons" and object.type == "launcher")
    registrations = registrations + 1
    registeredObject, registeredSettings = object, settings
    libraryButton.dataObject = object
    libraryButton.icon:SetTexture(object.icon)
end
function library:GetMinimapButton(name) assert(name == "SimplePoisons"); return libraryButton end
function library:Refresh(name, settings)
    assert(name == "SimplePoisons" and settings == registeredSettings)
    libraryButton.angle = settings.minimapPos
    if settings.hide then libraryButton:Hide() else libraryButton:Show() end
end
function library:Show(name) self:Refresh(name, registeredSettings) end
function library:Hide(name) assert(name == "SimplePoisons"); libraryButton:Hide() end
local broker = {}
function broker:NewDataObject(name, object) assert(name == "SimplePoisons"); return object end
LibStub = function(name, silent)
    assert(silent)
    if name == "LibDataBroker-1.1" then return broker end
    if name == "LibDBIcon-1.0" then return library end
end
ns.Core:OnEvent("PLAYER_LOGIN")
assert(registrations == 1 and ns.MinimapButton.button == libraryButton)
assert(not legacyMinimap:IsShown(), "the fallback must not leave a duplicate minimap button")
assert(libraryButton.icon.texture == "Interface\\AddOns\\SimplePoisons\\assets\\minimap-icon.tga")
assert(registeredObject.iconCoords[1] == 0 and registeredObject.iconCoords[2] == 1)
registeredObject.OnClick(libraryButton, "LeftButton")
assert(settings:IsShown(), "standard launcher clicks still open options")
registeredObject.OnTooltipShow(GameTooltip)
assert(table.concat(tooltipLines, "\n"):find(ns.L.MINIMAP_TOOLTIP, 1, true))
settings.showMinimap:SetChecked(false)
settings.showMinimap.scripts.OnClick(settings.showMinimap)
assert(registeredSettings.hide and not libraryButton:IsShown())
registeredSettings.minimapPos = -90
assert(ns.Database:Get("minimapAngle") == 270, "library drag angles preserve the original angle range")
assert(ns.Database:Initialize(SimplePoisonsDB).minimapAngle == 270)
assert(registeredSettings.minimapPos == 270 and registeredSettings.hide)
StaticPopupDialogs.SIMPLEPOISONS_CONFIRM_RESET.OnAccept()
assert(libraryButton:IsShown() and registeredSettings.minimapPos == ns.Defaults.minimapAngle)
assert(not registeredSettings.hide, "reset rebinds to the current database rather than an obsolete table")
ns.Core:OnEvent("PLAYER_LOGIN")
ns.MinimapButton:Create()
assert(registrations == 1, "repeated login/create must not register duplicate launchers")
-- First-load registration also skips creating a custom button entirely.
local fresh = { Database = ns.Database, Defaults = ns.Defaults, Options = ns.Options, L = ns.L }
assert(loadfile("MinimapButton.lua"))("SimplePoisons", fresh)
assert(fresh.MinimapButton:Create() == libraryButton)
assert(fresh.MinimapButton.library == library)
print("LibDBIcon: actual logo, late/early library registration, click/tooltip, visibility, drag, reset and no duplicates passed")

-- Exercise the dynamic slot UI, including the nested modifier menu.
ns.ApiCompat.IsRogue = function() return true end
WOW_PROJECT_ID = 2
ns.Database:Reset()
ns.Options:Refresh()
ns.SecureActions:RefreshAll()
local function selectBind(control, bind)
    control.scripts.OnClick()
    if ns.ApiCompat:IsCombatLocked() then return end
    ns.Options:SetCandidate(bind)
    ns.Options.capture.save.scripts.OnClick()
end
assert(#ns.Database:GetSlots() == 3 and #settings.slotRows == 3)
for index, bind in ipairs({ 'shift-LeftButton', 'ctrl-RightButton', 'alt-MiddleButton' }) do
    selectBind(settings.slotRows[index].bind, bind)
    assert(ns.Database:GetSlots()[index].bind == bind)
end
assert(not main.attributes.macrotext1 and not main.attributes.macrotext2 and not main.attributes.macrotext3)
settings.addSlot.scripts.OnClick()
assert(#ns.Database:GetSlots() == 4 and settings.slotRows[4]:IsShown())
assert(ns.Database:GetSlots()[4].bind == '')
selectBind(settings.slotRows[4].bind, 'LeftButton')
selectOption(settings.slotRows[4].choice, 'wound')
assert(ns.Database:GetClick('LeftButton') == 'wound')
assert(not settings.slotScroll, 'assignments do not use a three-row scrollbar')
combat = true
settings.addSlot.scripts.OnClick()
settings.slotRows[1].remove.scripts.OnClick()
selectBind(settings.slotRows[1].bind, 'Button5')
assert(#ns.Database:GetSlots() == 4 and ns.Database:GetSlots()[1].bind == 'shift-LeftButton')
combat = false
settings.slotRows[4].remove.scripts.OnClick()
assert(#ns.Database:GetSlots() == 3 and not settings.slotRows[4]:IsShown())
assert(ns.Options.page == 1, 'the first page remains visible')
assert(not main.attributes.macrotext1, 'removing a row clears the associated action')
ns.Database:Initialize(SimplePoisonsDB)
ns.Options:Refresh()
assert(ns.Database:GetSlots()[1].bind == 'shift-LeftButton')
settings.slotRows[1].remove.scripts.OnClick()
settings.slotRows[1].remove.scripts.OnClick()
settings.slotRows[1].remove.scripts.OnClick()
assert(#ns.Database:GetSlots() == 1 and settings.slotRows[1]:IsShown())
print('Slot UI: add/remove, every default bind editable, binding capture, choice persistence, wide layout, combat and stale actions passed')


-- Combat can start between the mouse press and release of a move operation.
combat = false
ns.Options:Open()
ns.Buttons:SetUnlocked(true)
ns.Buttons.moveHandle.scripts.OnDragStart()
assert(anchor.moving)
combat = true
ns.Buttons.moveHandle.scripts.OnDragStop()
settings:Hide()
assert(anchor.moving, 'protected move stop must be deferred during combat')
combat = false
ns.Core:OnEvent('PLAYER_REGEN_ENABLED')
assert(not anchor.moving and not ns.Buttons.unlocked and not ns.Buttons.moveControls:IsShown(),
    'finish the drag and lock after combat even if settings were closed')

-- Hiding the fallback minimap button while dragging must stop its polling.
legacyMinimap.scripts.OnDragStart()
assert(legacyMinimap.scripts.OnUpdate)
legacyMinimap:Hide()
assert(not legacyMinimap.scripts.OnUpdate, 'hidden minimap buttons must not keep an OnUpdate')
print('Audit: mid-drag combat, closing settings in combat and minimap drag cleanup passed')

-- Cold first login: equipment becomes available after all initial events,
-- without a subsequent inventory event or active enchant timer to refresh it.
local scheduled = {}
C_Timer = { After = function(delay, callback)
    assert(delay > 0)
    scheduled[#scheduled + 1] = callback
end }
local function runDelayed()
    local pending = scheduled
    scheduled = {}
    for _, callback in ipairs(pending) do callback() end
end
local inventoryLoaded, enchantLoaded = false, false
C_Item, C_PaperDollInfo, Enum = nil, nil, nil
GetInventoryItemID = function(_, slot)
    return inventoryLoaded and slot == 16 and 100 or nil
end
GetWeaponEnchantInfo = function()
    return enchantLoaded, enchantLoaded and 120000 or 0, 0, enchantLoaded and 625 or nil,
        false, 0, 0, nil
end
ns.ApiCompat.GetWeaponState = function(self, slot)
    reads = reads + 1
    return realGetWeaponState(self, slot)
end
ns.Core:OnEvent('PLAYER_LOGIN')
ns.Core:OnEvent('PLAYER_ENTERING_WORLD', true, false)
assert(main.missingText.text == ns.L.NO_WEAPON and not anchor.scripts.OnUpdate)
assert(#scheduled == 1, 'cold login must schedule a bounded equipment recheck')
-- Data appears without an event. Missing poison is different from missing weapon.
inventoryLoaded = true
runDelayed()
assert(main.state.hasWeapon and main.missingText.text == ns.L.MISSING)
-- An actually empty off hand must not keep retrying forever.
local retries = 1
while #scheduled > 0 do
    runDelayed()
    retries = retries + 1
    assert(retries <= 6, 'startup retries must be finite with empty slots')
end
assert(not anchor.scripts.OnUpdate and not ns.Core.frame.scripts.OnUpdate)
-- Repeated world entries invalidate old callbacks; leaving cancels the chain.
ns.Core:OnEvent('PLAYER_ENTERING_WORLD', false, false)
ns.Core:OnEvent('PLAYER_ENTERING_WORLD', false, false)
local before = reads
runDelayed()
assert(reads == before + 2, 'only the newest world entry may refresh equipment')
ns.Core:OnEvent('PLAYER_LEAVING_WORLD')
before = reads
runDelayed()
assert(reads == before and #scheduled == 0)
-- A delayed retry in combat updates the display but defers protected actions.
ns.Core:OnEvent('PLAYER_ENTERING_WORLD', true, false)
combat = true
enchantLoaded = true
runDelayed()
assert(main.familyKey == 'instant' and ns.SecureActions.refreshPending)
combat = false
ns.Core:OnEvent('PLAYER_REGEN_ENABLED')
assert(not ns.SecureActions.refreshPending)
while #scheduled > 0 do runDelayed() end
C_Timer = nil
print('Cold login: delayed equipment without events, bounded retries, empty hand, world transitions and combat passed')


do
    assert(#nativeCategories == 1 and nativeCategories[1].name == 'SimplePoisons')
    settings:Hide()
    nativeCategories[1].open.scripts.OnClick()
    assert(settings:IsShown(), 'the native Interface/AddOns entry opens full settings')
    local modern, registrations = {}, 0
    Settings = {
        RegisterCanvasLayoutCategory = function(canvas, name)
            assert(canvas == ns.Options.categoryPanel and name == 'SimplePoisons')
            return modern
        end,
        RegisterAddOnCategory = function(category) assert(category == modern); registrations = registrations + 1 end,
    }
    ns.Options.category = nil
    ns.Options:RegisterCategory()
    ns.Options:RegisterCategory()
    assert(registrations == 1 and ns.Options.category == modern)
    Settings = nil
    assert(settings.width == 1120 and settings.height == 780 and not settings.slotScroll)
    ns.Database:Reset()
    for index = 1, 6 do ns.Database:AddSlot() end
    ns.Options.page = 1
    ns.Options:Refresh()
    assert(settings.slotRows[8]:IsShown() and not settings.slotRows[9]:IsShown())
    settings.next.scripts.OnClick()
    assert(settings.slotRows[9]:IsShown() and not settings.slotRows[1]:IsShown())
    settings.previous.scripts.OnClick()
    ns.Options:OpenPicker(1)
    assert(ns.Options.picker:IsShown() and ns.Options.picker.cards[1].icon.texture)
    local card = ns.Options.picker.cards[2]
    card.scripts.OnClick(card)
    assert(ns.Database:GetSlots()[1].choice == card.value and not ns.Options.picker:IsShown())
    ns.Options:BeginCapture(1)
    local capture = ns.Options.capture
    assert(capture.keyboardEnabled and capture.propagate == false)
    capture.scripts.OnKeyDown(capture, 'LSHIFT')
    assert(ns.Options.candidate == 'LeftButton', 'a modifier alone does not change the binding')
    capture.scripts.OnKeyDown(capture, 'F8')
    assert(ns.Options.candidate == 'key:F8')
    capture.save.scripts.OnClick()
    assert(ns.Database:GetSlots()[1].bind == 'key:F8' and not capture.keyboardEnabled)
    assert(not settings.slotRows[1].target, 'the assignment table has no Weapon control')
    ns.Options:BeginCapture(1)
    assert(capture.target:IsShown() and capture.targetLabel:IsShown())
    capture.target.scripts.OnClick()
    assert(ns.Database:GetSlots()[1].target == 16, 'editing the hand waits for Assign')
    capture.save.scripts.OnClick()
    assert(ns.Database:GetSlots()[1].target == 17)
    ns.Options:BeginCapture(1)
    capture.target.scripts.OnClick()
    capture.cancel.scripts.OnClick()
    assert(ns.Database:GetSlots()[1].target == 17, 'cancel preserves the saved hand')
    ns.Options:BeginCapture(2)
    assert(not capture.target:IsShown() and not capture.targetLabel:IsShown(), 'mouse bindings have no hand selector')
    capture.scripts.OnKeyDown(capture, 'F8')
    assert(capture.target:IsShown(), 'only a keyboard candidate reveals the hand selector')
    capture.save.scripts.OnClick()
    assert(ns.Database:GetSlots()[2].bind == 'RightButton' and capture.warning.text == ns.L.DUPLICATE_BIND)
    capture.scripts.OnKeyDown(capture, 'ESCAPE')
    assert(not capture.keyboardEnabled and not capture:IsShown())
    ns.Options:BeginCapture(2)
    capture.area.scripts.OnMouseDown(capture.area, 'LeftButton')
    assert(ns.Options.candidate == 'LeftButton', 'ordinary mouse clicks are captured in the dedicated area')
    assert(not capture.target:IsShown(), 'switching to a mouse click hides the hand selector')
    capture.save.scripts.OnClick()
    assert(ns.Database:GetSlots()[2].bind == 'LeftButton')
    ns.Options:BeginCapture(2)
    capture.scripts.OnMouseWheel(capture, -1)
    assert(ns.Options.candidate == 'key:MOUSEWHEELDOWN')
    capture.clear.scripts.OnClick()
    capture.save.scripts.OnClick()
    assert(ns.Database:GetSlots()[2].bind == '')
    ns.Options:BeginCapture(2)
    combat = true
    ns.Core:OnEvent('PLAYER_REGEN_DISABLED')
    assert(not capture.keyboardEnabled and not capture:IsShown())
    combat = false
    ns.Options:BeginCapture(2)
    settings:Hide()
    assert(not capture.keyboardEnabled)
    print('Redesign: native options old/new APIs, 8 visible rows, paging, icon picker, key/click/wheel capture, duplicates, target and capture cleanup passed')
end

do
    local off = ns.Buttons.offButton
    local plays = 0
    PlaySoundFile = function(path, channel)
        assert(path == "Interface\\AddOns\\SimplePoisons\\assets\\poisons-goblin.ogg" and channel == "SFX")
        plays = plays + 1
    end

    WOW_PROJECT_ID = WOW_PROJECT_CAMELOT
    ns.Options:OpenPicker(1)
    local picker = ns.Options.picker
    local last = picker.cards[#ns.ApplicationData:GetOptions()]
    assert(last.value == "stone:2629" and -last.point[3] + last.height <= picker.height)
    last.scripts.OnClick(last)
    assert(ns.Database:GetSlots()[1].choice == "stone:2629")
    Enum = { WeaponSlot = { MainHand = 0, OffHand = 1 },
        ItemEnchantType = { Permanent = 1, Temporary = 2, Imbue = 3 } }
    local function poison(time, charges)
        return { hasEnchant = true, enchantType = 3, timeLeft = time, charges = charges, enchantID = 625 }
    end
    local stone = { hasEnchant = true, enchantType = 2, timeLeft = 1260000, enchantID = 1643 }
    local enchants = { [0] = { poison(1080000, 28), stone }, [1] = { poison(1080000, 28) } }
    C_Item = { GetWeaponEnchantInfo = function(slot) return enchants[slot] end }
    GetInventoryItemID = function(_, slot) return slot == 16 and 100 or 101 end

    ns.Database:Reset()
    ns.Buttons:ApplyLayout()
    ns.Buttons:Refresh()
    ns.Options:Open()
    assert(not settings.soundAlerts:GetChecked() and settings.healthyPoisonOpacity.value == 100)
    assert(main.stoneBar.shown and main.stoneTrack.height == 8 and main.stoneBar.height == 8)
    assert(main.stoneTrack.point[1] == "BOTTOM" and main.stoneTrack.point[2] == main.icon
        and main.stoneTrack.point[3] == "BOTTOM" and main.stoneTrack.point[4] == 0,
        "the stone track is centered on the icon")
    assert(main.timeText.text == "18m" and main.chargeText.text == "28" and not off.stoneBar.shown)
    assert(math.abs(main.stoneBar.width - 38 * 0.7) < 0.001 and main.stoneBar.color[3] == 1)

    local oil = { hasEnchant = true, enchantType = 2, timeLeft = 900000, enchantID = 26 }
    enchants[1] = { oil }
    ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
    assert(ns.ApplicationData:IsSupportedItem(3829))
    assert(off.icon.texture == "poison:3829" and off.timeText.text == "15m" and not off.stoneBar.shown)
    enchants[1][2] = poison(1080000, 28)
    ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
    assert(off.familyKey == "instant" and off.stoneBar.shown and off.stoneBar.width == 19)
    off.scripts.OnEnter(off)
    local oilTooltip = table.concat(tooltipLines, "\n")
    assert(oilTooltip:find("Frost Oil", 1, true) and oilTooltip:find("Time left: 15:00", 1, true))
    off.scripts.OnLeave(off)

    ColorPickerFrame = widget()
    function ColorPickerFrame:SetColorRGB(...)
        self.rgb = { ... }
        self.swatchFunc()
    end
    function ColorPickerFrame:GetColorRGB() return unpack(self.rgb) end
    function ColorPickerFrame:SetupColorPickerAndShow(info)
        assert(info.hasOpacity == false)
        self.swatchFunc, self.cancelFunc = info.swatchFunc, info.cancelFunc
        self:SetColorRGB(info.r, info.g, info.b)
        self:Show()
    end
    settings.testDisplay.scripts.OnClick()
    local preview = ns.Options.displayTest
    local chooseColor = settings.stoneBarColor.scripts.OnClick
    chooseColor(settings.stoneBarColor)
    assert(ColorPickerFrame:IsShown() and ColorPickerFrame.rgb[1] == 0.35)
    ColorPickerFrame:SetColorRGB(0.65, 0.3, 0.8)
    assert(main.stoneBar.color[1] == 0.65 and off.stoneBar.color[3] == 0.8)
    assert(preview.samples[1].stoneBar.color[1] == 0.65 and preview.samples[2].stoneBar.color[1] == 1)
    oil.timeLeft = 100000
    ns.Buttons:Refresh()
    assert(off.stoneLow and off.stoneBar.color[1] == 1 and main.stoneBar.color[1] == 0.65)
    ColorPickerFrame:Hide()
    ColorPickerFrame.cancelFunc()
    assert(main.stoneBar.color[1] == 0.35 and preview.samples[1].stoneBar.color[1] == 0.35)

    ColorPickerFrame.SetupColorPickerAndShow = nil
    chooseColor(settings.stoneBarColor)
    assert(ColorPickerFrame:IsShown() and ColorPickerFrame.hasOpacity == false)
    ColorPickerFrame:SetColorRGB(0.2, 0.8, 0.4)
    ColorPickerFrame:Hide()
    ns.Database:Initialize(SimplePoisonsDB)
    ns.Buttons:Refresh()
    assert(main.stoneBar.color[1] == 0.2 and ns.Database:Get("stoneBarColor").g == 0.8)
    ColorPickerFrame = nil
    ns.Database:Set("stoneBarColor", ns.Defaults.stoneBarColor)
    ns.Options:Refresh()
    preview:Hide()
    enchants[1] = { poison(1080000, 28) }
    ns.Buttons:Refresh()
    print("Frost Oil and bar colors: off-hand stacking, low warning, live preview, cancel and reload passed")

    settings.healthyPoisonOpacity:SetValue(0)
    assert(main.visual.alpha == 0 and off.visual.alpha == 0 and main:IsShown() and off:IsShown())
    ns.SlashCommands:Handle("move")
    assert(main.visual.alpha == 1 and off.visual.alpha == 1)
    ns.SlashCommands:Handle("lock")
    assert(main.visual.alpha == 0 and off.visual.alpha == 0)
    main.scripts.OnEnter(main)
    assert(main.visual.alpha == 1 and off.visual.alpha == 0)
    assert(table.concat(tooltipLines, "\n"):find("Dense Sharpening Stone", 1, true))
    assert(table.concat(tooltipLines, "\n"):find("Time left: 21:00", 1, true))
    combat = true
    stone.timeLeft = 140000
    anchor.scripts.OnUpdate(anchor, 0.2)
    assert(table.concat(tooltipLines, "\n"):find("Time left: 2:20", 1, true))
    main.scripts.OnLeave(main)
    assert(main.visual.alpha == 1 and off.visual.alpha == 0, "low stone reveals only its own hand")
    assert(main.stoneBar.color[1] == 1 and main.stoneBar.width < 4 and not main.warningGlow.shown)
    assert(plays == 0, "stone warnings are silent")

    stone.timeLeft = 1260000
    enchants[0][1] = poison(120000, 24)
    anchor.scripts.OnUpdate(anchor, 0.2)
    assert(main.warningGlow.shown and main.stoneBar.color[3] == 1 and plays == 0)
    stone.timeLeft = 140000
    anchor.scripts.OnUpdate(anchor, 0.2)
    assert(main.warningGlow.shown and main.stoneBar.color[1] == 1 and plays == 0)
    combat = false
    settings.soundAlerts:SetChecked(true)
    settings.soundAlerts.scripts.OnClick(settings.soundAlerts)
    assert(plays == 0, "enabling the setting while already low is silent")
    enchants[0][1] = poison(1080000, 28)
    ns.Buttons:Refresh()
    settings.lowCharges:SetValue(30)
    assert(plays == 0 and main.warningGlow.shown, "moving the threshold is silent")
    settings.lowCharges:SetValue(10)

    enchants[0][1], enchants[1][1] = poison(179999, 28), poison(1080000, 9)
    combat = true
    anchor.scripts.OnUpdate(anchor, 0.2)
    assert(plays == 1 and main.visual.alpha == 1 and off.visual.alpha == 1)
    anchor.scripts.OnUpdate(anchor, 0.2)
    assert(plays == 1, "one sound for simultaneous warnings, without repeats")
    combat = false
    enchants[0] = { stone }
    ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
    assert(main.icon.texture == "poison:12404" and main.timeText.text == "3m" and not main.stoneBar.shown)
    enchants[0] = { poison(1080000, 28), stone }
    ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
    enchants[0][1] = poison(120000, 28)
    ns.Core:OnEvent("PLAYER_EQUIPMENT_CHANGED", 16, true)
    assert(plays == 1, "equipping another weapon with the same item ID does not sound")
    enchants[0] = { poison(0, 28), stone }
    enchants[1] = {}
    ns.Buttons:Refresh()
    assert(anchor.scripts.OnUpdate, "a timed stone keeps updates running under a poison without a timer")
    enchants[0][2] = nil
    anchor.scripts.OnUpdate(anchor, 0.2)
    assert(not anchor.scripts.OnUpdate and not main.stoneBar.shown and main.visual.alpha == 0)
    enchants[0] = {}
    ns.Core:OnEvent("WEAPON_ENCHANT_CHANGED")
    assert(main.missingText.shown and main.visual.alpha == 1 and plays == 1, "missing poison shows at full opacity")
    print("Poison reminders, 0% hover/move recovery, independent stone timers and combat-safe graphics passed")
end

do
    local overrides = {}
    ClearOverrideBindings = function()
        assert(not combat)
        overrides = {}
    end
    SetOverrideBindingClick = function(_, priority, key, button, mouse)
        assert(not combat and priority and mouse == "LeftButton")
        overrides[key] = button
    end
    GetBindingAction = function(key) return key == "PAD1" and "JUMP" or "" end
    GetBindingText = function() return "" end
    BINDING_NAME_JUMP = "Jump"
    ns.Database:Initialize({})
    assert(ns.Database:AddSlot())
    ns.Options:BeginCapture(4)
    local capture = ns.Options.capture
    capture.scripts.OnGamePadButtonDown(capture, "PAD1")
    assert(ns.Options.candidate == "key:PAD1" and capture.value.text == "PAD1")
    assert(capture.target:IsShown() and capture.warning.text:find("Jump", 1, true))
    capture.target.scripts.OnClick()
    capture.save.scripts.OnClick()
    assert(not capture.scripts.OnGamePadButtonDown)
    assert(ns.Database:GetSlots()[4].target == 17 and ns.Database:GetSlots()[1].bind == "LeftButton")
    ns.Database:Initialize(SimplePoisonsDB)
    ns.SecureActions:RefreshAll()
    assert(_G[overrides.PAD1].attributes.macrotext == "/use item:8928\n/use 17")
    ns.Options:BeginCapture(4)
    combat = true
    ns.Core:OnEvent("PLAYER_REGEN_DISABLED")
    assert(not capture.scripts.OnGamePadButtonDown and not capture:IsShown())
    assert(overrides.PAD1, "combat cleanup preserves saved bindings")
    combat = false
    assert(ns.Database:RemoveSlot(4))
    ns.SecureActions:RefreshAll()
    assert(not overrides.PAD1 and main.attributes.macrotext1 == "/use item:8928\n/use 16")
    print("Gamepad capture, conflicts, hand targeting, combat cleanup and safe override removal passed")
end

do
    local saved = SimplePoisonsDB
    local getItemCount = ns.ApiCompat.GetItemCount
    local printMessage = ns.Core.Print
    local itemID, cursor, characterCount, message = 8928, nil, 0, nil
    local capacity = 2
    local macros = { [1] = { "SP OH 8928", 134400, "/say My own macro" } }
    Constants = { MacroConsts = { MAX_ACCOUNT_MACROS = 12, MAX_CHARACTER_MACROS = 2 } }
    GetNumMacros = function() return 1, characterCount end
    GetMacroInfo = function(index) return unpack(macros[index] or {}) end
    GetCursorInfo = function() return cursor and "macro", cursor end
    PickupMacro = function(index)
        assert(not combat and not cursor and macros[index])
        cursor = index
    end
    CreateMacro = function(name, icon, body, perCharacter)
        assert(not combat and not cursor and perCharacter == true and characterCount < capacity)
        characterCount = characterCount + 1
        local index = 12 + characterCount
        macros[index] = { name, icon, body }
        return index
    end
    ns.Core.Print = function(_, text) message = text end
    ns.ApiCompat.GetItemCount = function(_, id) return id == itemID and 1 or 0 end
    ns.Database:Initialize({ slots = { { bind = "", choice = "instant" } } })
    ns.Options:Open()
    local row = settings.slotRows[1]
    assert(row.mainMacro.icon.texture == "poison:8928" and row.offMacro.icon.texture == "poison:8928")
    assert(row.offMacro.dragButtons[1] == "LeftButton" and row.mainMacro.dragButtons[1] == "LeftButton")
    row.offMacro.scripts.OnDragStart(row.offMacro)
    assert(cursor == 13 and macros[cursor][1] == "SP OH 8928 2")
    assert(macros[cursor][3] == "#showtooltip item:8928\n/use item:8928\n/use 17")
    row.mainMacro.scripts.OnClick(row.mainMacro)
    assert(cursor == 13 and characterCount == 1, "the addon's icon leaves the occupied cursor alone")
    cursor = nil
    row.mainMacro.scripts.OnClick(row.mainMacro)
    assert(cursor == 14 and macros[cursor][3] == "#showtooltip item:8928\n/use item:8928\n/use 16")
    cursor, Constants = nil, nil
    MAX_ACCOUNT_MACROS, MAX_CHARACTER_MACROS = 12, 2
    row.offMacro.scripts.OnDragStart(row.offMacro)
    assert(cursor == 13 and characterCount == 2, "legacy macro indices reuse an existing macro even at capacity")
    cursor, itemID = nil, 8927
    row.offMacro.scripts.OnDragStart(row.offMacro)
    assert(not cursor and message == ns.L.ACTION_BAR_MACROS_FULL)
    combat = true
    row.mainMacro.scripts.OnDragStart(row.mainMacro)
    assert(not cursor and message == ns.L.COMBAT_LOCKED)
    combat, itemID = false, nil
    row.offMacro.scripts.OnDragStart(row.offMacro)
    assert(cursor == 13 and characterCount == 2, "running out of poison preserves and reuses the native macro")
    cursor, capacity, MAX_CHARACTER_MACROS = nil, 4, 4
    assert(ns.Database:SetSlot(1, "", "stone:1643"))
    ns.Options:Refresh()
    row.offMacro.scripts.OnDragStart(row.offMacro)
    local stoneMacro = macros[15]
    assert(cursor == 15 and stoneMacro[2] == "poison:12404" and stoneMacro[3] == "#showtooltip item:12404\n/use item:12404\n/use 17",
        "holding and dragging the off-hand icon creates a native macro with empty bags")
    cursor, itemID = nil, 12404
    ns.Core:OnEvent("BAG_UPDATE_DELAYED")
    itemID = nil
    ns.Core:OnEvent("BAG_UPDATE_DELAYED")
    ns.Database:Initialize(SimplePoisonsDB)
    ns.Options:Open()
    row.offMacro.scripts.OnDragStart(row.offMacro)
    assert(cursor == 15 and macros[15] == stoneMacro and characterCount == 3,
        "restocking, consuming the last stone and reloading preserve the same macro entry")
    cursor = nil
    row.mainMacro.scripts.OnDragStart(row.mainMacro)
    assert(cursor == 16 and macros[16][3] == "#showtooltip item:12404\n/use item:12404\n/use 16")
    assert(ns.Database:GetSlots()[1].bind == "" and macros[1][3] == "/say My own macro")

    MAX_ACCOUNT_MACROS, MAX_CHARACTER_MACROS = nil, nil
    GetNumMacros, GetMacroInfo, GetCursorInfo, PickupMacro, CreateMacro = nil, nil, nil, nil, nil
    ns.Core.Print, ns.ApiCompat.GetItemCount = printMessage, getItemCount
    ns.Database:Initialize(saved)
    print("Action bar macros: left drag, both hands, empty bags, restocking, reload, cursor, capacity and combat passed")
end

do
    WOW_PROJECT_ID = 2
    ns.ApiCompat.IsRogue = function() return false end
    ns.Database:Set("healthyPoisonOpacity", 0)
    ns.Database:Set("lowMinutes", 30)
    ns.Database:Set("lowCharges", 60)
    ns.Options:Open()
    local previousReads, liveState, saved = reads, main.state, SimplePoisonsDB
    local liveMacro = main.attributes.macrotext1
    local played = {}
    PlaySoundFile = function(path, channel)
        assert(channel == "SFX")
        played[#played + 1] = path
    end
    settings.testDisplay.scripts.OnClick()
    local preview = ns.Options.displayTest
    local both, lowStone, lowPoison, lowBoth, poisonOnly, stoneOnly = unpack(preview.samples)
    assert(preview:IsShown() and #preview.samples == 6)
    for _, sample in ipairs(preview.samples) do
        assert(not sample.protected and not sample.attributes and not sample.scripts.OnUpdate)
        assert(sample.visual.alpha == 1, "samples remain visible at 0% gameplay opacity")
    end
    assert(both.stoneBar.shown and both.stoneBar.color[3] == 1 and not both.warningGlow.shown)
    assert(lowStone.stoneBar.color[1] == 1 and not lowStone.warningGlow.shown)
    assert(lowPoison.stoneBar.color[3] == 1 and lowPoison.warningGlow.shown)
    assert(lowBoth.stoneBar.color[1] == 1 and lowBoth.warningGlow.shown)
    assert(poisonOnly.familyKey == "instant" and not poisonOnly.stoneBar.shown)
    assert(stoneOnly.icon.texture == "poison:12404" and not stoneOnly.stoneBar.shown)

    lowStone.scripts.OnEnter(lowStone)
    local details = table.concat(tooltipLines, "\n")
    assert(details:find("Instant Poison", 1, true) and details:find("Dense Sharpening Stone", 1, true))
    assert(details:find("Time left: 2:20", 1, true) and not details:find("in bags", 1, true))
    lowStone.scripts.OnLeave(lowStone)
    assert(#played == 0 and not ns.Database:Get("soundAlerts"))
    preview.sound.scripts.OnClick()
    assert(#played == 1 and played[1]:find("poisons-goblin.ogg", 1, true))
    assert(reads == previousReads and main.state == liveState and main.attributes.macrotext1 == liveMacro)
    assert(SimplePoisonsDB == saved and saved.healthyPoisonOpacity == 0)
    settings:Hide()
    assert(not preview:IsShown())
    ns.Options:Open()
    settings.reminderVolume:SetValue(67)
    assert(ns.Database:Get("reminderVolume") == 70 and #played == 1, "sliding is quiet")
    settings.playReminder.scripts.OnClick()
    assert(#played == 2 and played[2]:find("reminder\\70.ogg", 1, true))
    settings.testDisplay.scripts.OnClick()
    preview.sound.scripts.OnClick()
    assert(#played == 3 and played[3] == played[2] and not ns.Database:Get("soundAlerts"))
    settings:Hide()
    ns.Options:Open()
    settings.reminderVolume:SetValue(300)
    settings.playReminder.scripts.OnClick()
    assert(ns.Database:Get("reminderVolume") == 300 and played[4]:find("reminder\\300.ogg", 1, true))
    settings.reminderVolume:SetValue(0)
    settings.playReminder.scripts.OnClick()
    assert(ns.Database:Get("reminderVolume") == 0 and #played == 4, "0% mutes manual and automatic playback")
    settings:Hide()
    print("Display test: all six samples on a non-Rogue, shared warnings, tooltips and playback without touching live weapons")
end

if SIMPLEPOISONS_PREVIEW then SIMPLEPOISONS_PREVIEW(ns) end
