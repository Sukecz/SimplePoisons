local addonName, ns = ...

local SecureActions = {}
ns.SecureActions = SecureActions
local MACRO_TOOLTIP_ICON = 134400

function SecureActions:BuildMacro(itemID, slotID)
    if not tonumber(itemID) then
        return nil
    end
    return string.format("/use item:%d\n/use %d", itemID, slotID)
end

function SecureActions:PickupActionBarMacro(choice, slotID)
    if ns.ApiCompat:IsCombatLocked() then
        ns.Core:Print(ns.L.COMBAT_LOCKED)
        return
    end

    local limits = Constants and Constants.MacroConsts
    local accountLimit = limits and limits.MAX_ACCOUNT_MACROS or MAX_ACCOUNT_MACROS
    local characterLimit = limits and limits.MAX_CHARACTER_MACROS or MAX_CHARACTER_MACROS
    if not accountLimit or not characterLimit or not GetNumMacros or not GetMacroInfo
        or not CreateMacro or not PickupMacro or not GetCursorInfo then
        ns.Core:Print(ns.L.ACTION_BAR_UNAVAILABLE)
        return
    end
    if GetCursorInfo() then return end

    local itemID = ns.ApplicationData:GetActionBarItem(choice, slotID)
    local macro = self:BuildMacro(itemID, slotID)
    if not macro then
        ns.Core:Print(string.format(ns.L.ACTION_BAR_NO_ITEM, ns.ApplicationData:GetLabel(choice)))
        return
    end

    local body = string.format("#showtooltip item:%d\n%s", itemID, macro)
    local accountCount, characterCount = GetNumMacros()
    local usedNames = {}
    for index = 1, accountCount do
        local name = GetMacroInfo(index)
        if name then usedNames[name] = true end
    end
    for index = accountLimit + 1, accountLimit + characterCount do
        local name, _, existingBody = GetMacroInfo(index)
        if existingBody == body then
            PickupMacro(index)
            return
        end
        if name then usedNames[name] = true end
    end
    if characterCount >= characterLimit then
        ns.Core:Print(ns.L.ACTION_BAR_MACROS_FULL)
        return
    end

    local hand = slotID == ns.Constants.OFF_HAND_SLOT and "OH" or "MH"
    local baseName = string.format("SP %s %d", hand, itemID)
    local name, suffix = baseName, 1
    while usedNames[name] do
        suffix = suffix + 1
        name = string.format("%s %d", baseName, suffix)
    end
    local icon = ns.ApiCompat:GetItemIcon(itemID) or MACRO_TOOLTIP_ICON
    local created, index = pcall(CreateMacro, name, icon, body, true)
    if created and type(index) == "number" and index > accountLimit then
        PickupMacro(index)
    else
        ns.Core:Print(ns.L.ACTION_BAR_CREATE_FAILED)
    end
end

function SecureActions:ConfigureButton(button)
    if not button then
        return
    end
    if ns.ApiCompat:IsCombatLocked() then
        self.refreshPending = true
        return
    end

    button:SetAttribute("useOnKeyDown", false)
    -- Clear the complete binding space, including removed or reassigned slots.
    button.availableItems = {}
    button.boundChoices = {}
    for bind, attribute in pairs(ns.Bindings.attributes) do
        local choice = ns.Database:GetClick(bind)
        local itemID = choice and ns.ApplicationData:GetAvailableItem(choice, button.slotID)
        local macro = self:BuildMacro(itemID, button.slotID)
        local prefix, suffix = attribute.prefix, attribute.suffix
        button:SetAttribute(prefix .. "type" .. suffix, macro and "macro" or (prefix ~= "" and "" or nil))
        button:SetAttribute(prefix .. "macrotext" .. suffix, macro)
        button.availableItems[bind] = itemID
        button.boundChoices[bind] = choice
    end
    self.refreshPending = false
end

function SecureActions:RefreshKeyboard()
    if ns.ApiCompat:IsCombatLocked() then self.refreshPending = true; return end
    if type(SetOverrideBindingClick) ~= "function" or type(ClearOverrideBindings) ~= "function" then return end
    self.keyButtons = self.keyButtons or {}
    self.bindingOwner = self.bindingOwner or CreateFrame("Frame", "SimplePoisonsBindingOwner", UIParent)
    local owner = self.bindingOwner
    ClearOverrideBindings(owner)
    self.keyState = {}
    for _, button in pairs(self.keyButtons) do
        button:SetAttribute("type", nil)
        button:SetAttribute("macrotext", nil)
    end
    for index, slot in ipairs(ns.Database:GetSlots()) do
        if ns.Bindings:IsKeyboard(slot.bind) then
            local button = self.keyButtons[index]
            local name = "SimplePoisonsKeySlot" .. index
            if not button then
                button = CreateFrame("Button", name, UIParent, "SecureActionButtonTemplate")
                button:RegisterForClicks("AnyUp")
                button:SetAttribute("useOnKeyDown", false)
                self.keyButtons[index] = button
            end
            local itemID = ns.ApplicationData:GetAvailableItem(slot.choice, slot.target or 16)
            local macro = self:BuildMacro(itemID, slot.target or 16)
            button:SetAttribute("type", macro and "macro" or nil)
            button:SetAttribute("macrotext", macro)
            self.keyState[slot.bind] = { choice = slot.choice, itemID = itemID, target = slot.target or 16 }
            SetOverrideBindingClick(owner, true, slot.bind:sub(5), name, "LeftButton")
        end
    end
end

function SecureActions:RefreshAll()
    if ns.ApiCompat:IsCombatLocked() then
        self.refreshPending = true
        return
    end
    if ns.Buttons.mainButton then
        self:ConfigureButton(ns.Buttons.mainButton)
        self:ConfigureButton(ns.Buttons.offButton)
        self:RefreshKeyboard()
    end
end

function SecureActions:OnCombatEnded()
    if self.refreshPending then
        self:RefreshAll()
    end
end
