local addonName, ns = ...

local ApiCompat = {}
ns.ApiCompat = ApiCompat

function ApiCompat:IsCombatLocked()
    return type(InCombatLockdown) == "function" and InCombatLockdown() or false
end
function ApiCompat:IsTBC()
    return WOW_PROJECT_ID ~= nil
        and WOW_PROJECT_BURNING_CRUSADE_CLASSIC ~= nil
        and WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC
end

function ApiCompat:IsForever()
    return WOW_PROJECT_ID ~= nil and WOW_PROJECT_CAMELOT ~= nil
        and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
end

function ApiCompat:IsSoD()
    return C_Seasons and Enum and Enum.SeasonID
        and Enum.SeasonID.SeasonOfDiscovery ~= nil
        and type(C_Seasons.GetActiveSeason) == "function"
        and C_Seasons.GetActiveSeason() == Enum.SeasonID.SeasonOfDiscovery or false
end

function ApiCompat:IsRogue()
    if type(UnitClass) ~= "function" then
        return true
    end
    local _, classToken = UnitClass("player")
    return classToken == "ROGUE"
end

function ApiCompat:GetItemCount(itemID)
    if type(GetItemCount) == "function" then
        return tonumber(GetItemCount(itemID, false, false)) or 0
    end
    if C_Item and type(C_Item.GetItemCount) == "function" then
        return tonumber(C_Item.GetItemCount(itemID, false, false, false)) or 0
    end
    return 0
end

function ApiCompat:CanUsePoisonRank(itemID)
    if not self:IsRogue() then
        return false
    end

    return self:MeetsItemLevel(itemID)
end

function ApiCompat:MeetsItemLevel(itemID)
    local requiredLevel
    if C_Item and type(C_Item.GetItemInfo) == "function" then
        requiredLevel = select(5, C_Item.GetItemInfo(itemID))
    elseif type(GetItemInfo) == "function" then
        requiredLevel = select(5, GetItemInfo(itemID))
    end
    local playerLevel = type(UnitLevel) == "function" and tonumber(UnitLevel("player"))
    requiredLevel = tonumber(requiredLevel)
    -- IsUsableItem describes the current player state, not rank eligibility.
    -- Keep the hardware-click macro while dead or while item data is loading;
    -- Blizzard validates the actual use. Item-data events refine the rank.
    return not requiredLevel or not playerLevel or playerLevel <= 0
        or playerLevel >= requiredLevel
end

function ApiCompat:GetItemIcon(itemID)
    if type(GetItemIcon) == "function" then
        return GetItemIcon(itemID)
    end
    if C_Item and type(C_Item.GetItemIconByID) == "function" then
        return C_Item.GetItemIconByID(itemID)
    end
    if type(GetItemInfoInstant) == "function" then
        local _, _, _, _, icon = GetItemInfoInstant(itemID)
        return icon
    end
    return nil
end

function ApiCompat:GetItemName(itemID)
    local name
    if type(GetItemInfo) == "function" then name = GetItemInfo(itemID) end
    if not name and C_Item and type(C_Item.GetItemNameByID) == "function" then
        name = C_Item.GetItemNameByID(itemID)
    end
    if not name and C_Item and type(C_Item.GetItemInfo) == "function" then
        name = C_Item.GetItemInfo(itemID)
    end
    return name
end

function ApiCompat:GetItemSpellName(itemID)
    if C_Item and type(C_Item.GetItemSpell) == "function" then return C_Item.GetItemSpell(itemID) end
    if type(GetItemSpell) == "function" then return GetItemSpell(itemID) end
end

function ApiCompat:RequestItemData(itemID)
    -- Failed loads also emit item-data events. Bound retries per item to avoid
    -- a request -> failure event -> request loop while metadata is unavailable.
    local now = type(GetTime) == "function" and GetTime() or 0
    self.itemRequestTimes = self.itemRequestTimes or {}
    local previous = self.itemRequestTimes[itemID]
    if previous and now - previous < 30 then return end
    self.itemRequestTimes[itemID] = now
    if C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
        C_Item.RequestLoadItemDataByID(itemID)
        return
    end
    if type(GetItemInfo) == "function" then
        GetItemInfo(itemID)
    end
end

local function getItemClass(itemID)
    local classID, subclassID
    if C_Item and type(C_Item.GetItemInfoInstant) == "function" then
        classID, subclassID = select(6, C_Item.GetItemInfoInstant(itemID))
    elseif type(GetItemInfoInstant) == "function" then
        classID, subclassID = select(6, GetItemInfoInstant(itemID))
    end
    if not classID then
        if C_Item and type(C_Item.GetItemInfo) == "function" then
            classID, subclassID = select(12, C_Item.GetItemInfo(itemID))
        elseif type(GetItemInfo) == "function" then
            classID, subclassID = select(12, GetItemInfo(itemID))
        end
    end
    return classID, subclassID
end

local function isWeaponItem(api, itemID)
    if not itemID then return false end
    local classID = getItemClass(itemID)
    if not classID then api:RequestItemData(itemID) end
    -- Keep occupied slots visible until the client can identify the item.
    return not classID or classID == 2
end

local function setActiveEnchant(state, info)
    state.hasEnchant = true
    state.expirationMS = tonumber(info.timeLeft) or 0
    state.hasExpirationTime = state.expirationMS > 0
    state.charges = tonumber(info.charges) or 0
    state.enchantID = tonumber(info.enchantID)
    return state
end

function ApiCompat:GetWeaponState(slotID)
    local itemID = type(GetInventoryItemID) == "function" and GetInventoryItemID("player", slotID)
    local state = {
        weaponItemID = itemID or nil,
        hasWeapon = type(GetInventoryItemID) ~= "function" or isWeaponItem(self, itemID),
        hasEnchant = false,
        expirationMS = 0,
        hasExpirationTime = false,
        charges = 0,
        enchantID = nil,
    }

    if C_Item and type(C_Item.GetWeaponEnchantInfo) == "function"
        and Enum and Enum.WeaponSlot and Enum.ItemEnchantType then
        local weaponSlot = slotID == ns.Constants.MAIN_HAND_SLOT
            and Enum.WeaponSlot.MainHand or Enum.WeaponSlot.OffHand
        local enchants = C_Item.GetWeaponEnchantInfo(weaponSlot)
        local fallback, poison, stone
        local trackStone = self:IsForever()
        for _, enchantInfo in pairs(enchants or {}) do
            if enchantInfo.hasEnchant
                and (enchantInfo.enchantType == Enum.ItemEnchantType.Temporary
                    or enchantInfo.enchantType == Enum.ItemEnchantType.Imbue) then
                -- In Forever the temporary stone or oil can coexist with the poison imbue.
                if ns.PoisonData:GetFamilyByEnchantID(enchantInfo.enchantID) then
                    poison = poison or enchantInfo
                elseif trackStone and ns.SharpeningData:GetByEnchantID(enchantInfo.enchantID) then
                    stone = stone or enchantInfo
                elseif not fallback or enchantInfo.enchantType == Enum.ItemEnchantType.Temporary then
                    fallback = enchantInfo
                end
            end
        end
        local activeEnchant = poison or stone or fallback
        if activeEnchant then setActiveEnchant(state, activeEnchant) end
        if poison and stone then state.secondaryStone = setActiveEnchant({}, stone) end
        return state
    end

    if C_PaperDollInfo and type(C_PaperDollInfo.GetTemporaryEnchantmentInfo) == "function" then
        local enchantInfo = C_PaperDollInfo.GetTemporaryEnchantmentInfo(slotID)
        if enchantInfo then
            state.hasEnchant = true
            state.expirationMS = tonumber(enchantInfo.remainingTimeMs) or 0
            state.hasExpirationTime = enchantInfo.hasExpirationTime ~= false
            state.charges = tonumber(enchantInfo.chargesRemaining) or 0
            state.enchantID = tonumber(enchantInfo.enchantID)
        end
        return state
    end

    if type(GetWeaponEnchantInfo) == "function" then
        local mh, mhExpiration, mhCharges, mhEnchantID,
            oh, ohExpiration, ohCharges, ohEnchantID = GetWeaponEnchantInfo()
        if slotID == ns.Constants.MAIN_HAND_SLOT then
            state.hasEnchant = mh and true or false
            state.expirationMS = tonumber(mhExpiration) or 0
            state.charges = tonumber(mhCharges) or 0
            state.enchantID = tonumber(mhEnchantID)
        else
            state.hasEnchant = oh and true or false
            state.expirationMS = tonumber(ohExpiration) or 0
            state.charges = tonumber(ohCharges) or 0
            state.enchantID = tonumber(ohEnchantID)
        end
    end
    state.hasExpirationTime = state.hasEnchant and state.expirationMS > 0
    return state
end

function ApiCompat:GetWeaponTexture(slotID)
    if type(GetInventoryItemTexture) == "function" then
        return GetInventoryItemTexture("player", slotID)
    end
    return nil
end

function ApiCompat:IsEquippedWeapon(itemID)
    if type(GetInventoryItemID) ~= "function" then return false end
    return itemID == GetInventoryItemID("player", ns.Constants.MAIN_HAND_SLOT)
        or itemID == GetInventoryItemID("player", ns.Constants.OFF_HAND_SLOT)
end

function ApiCompat:HasEquippedWeapon(slotID)
    if type(GetInventoryItemID) ~= "function" then return true end
    return isWeaponItem(self, GetInventoryItemID("player", slotID))
end

function ApiCompat:GetWeaponStoneKind(slotID)
    local itemID = type(GetInventoryItemID) == "function" and GetInventoryItemID("player", slotID)
    if not itemID then return nil end
    local classID, subclassID = getItemClass(itemID)
    if not classID then self:RequestItemData(itemID) end
    if classID ~= 2 then return nil end
    if subclassID == 4 or subclassID == 5 or subclassID == 10 or subclassID == 13 then
        return "weight"
    elseif subclassID == 0 or subclassID == 1 or subclassID == 6 or subclassID == 7
        or subclassID == 8 or subclassID == 15 then
        return "sharpen"
    end
    return nil
end

local function normalized(text)
    if type(text) ~= "string" then return "" end
    text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    text = text:gsub("\194\160", " "):gsub("%s+", " ")
    return (string.lower(text):gsub("^%s+", ""):gsub("%s+$", ""))
end

function ApiCompat:DetectPoisonFamily(slotID, enchantID)
    local familyKey = ns.PoisonData:GetFamilyByEnchantID(enchantID)
    if familyKey then
        return familyKey
    end

    if type(CreateFrame) ~= "function" or not UIParent then
        return nil
    end

    if not self.scanTooltip then
        self.scanTooltip = CreateFrame("GameTooltip", "SimplePoisonsScanTooltip", UIParent, "GameTooltipTemplate")
        self.scanTooltip:SetOwner(UIParent, "ANCHOR_NONE")
    end

    local tooltip = self.scanTooltip
    tooltip:ClearLines()
    local ok = pcall(tooltip.SetInventoryItem, tooltip, "player", slotID)
    if not ok then
        return nil
    end

    local lines = {}
    for index = 1, tooltip:NumLines() do
        local left = _G[tooltip:GetName() .. "TextLeft" .. index]
        local right = _G[tooltip:GetName() .. "TextRight" .. index]
        if left and left:GetText() then
            lines[#lines + 1] = normalized(left:GetText())
        end
        if right and right:GetText() then
            lines[#lines + 1] = normalized(right:GetText())
        end
    end

    for _, key in ipairs(ns.PoisonData.order) do
        local itemIDs = ns.PoisonData:GetItemIDs(key)
        for index = #itemIDs, 1, -1 do
            local itemID = itemIDs[index]
            local itemName, spellName = self:GetItemName(itemID), self:GetItemSpellName(itemID)
            -- Startup requests all poison data. Do not issue another explicit
            -- request here: failed loads emit item-data events that rescan us.
            for _, name in pairs({ item = itemName, spell = spellName }) do
                -- Item names may include a Roman rank that the enchant tooltip omits.
                local needle = normalized(name):gsub("%s+[ivx]+$", "")
                if needle ~= "" then
                    for _, line in ipairs(lines) do
                        local first, last = string.find(line, needle, 1, true)
                        local after = last and line:sub(last + 1, last + 1) or ""
                        if first == 1
                            and (after == "" or after:match("[%s%(:]") or line:sub(last + 1, last + 3) == "：") then return key end
                    end
                end
            end
        end
    end
    return nil
end

function ApiCompat:GetBuildReport()
    local version, build, date, interface = "unknown", "unknown", "unknown", "unknown"
    if type(GetBuildInfo) == "function" then
        version, build, date, interface = GetBuildInfo()
    end
    return string.format(
        "version=%s build=%s date=%s interface=%s project=%s weaponEnchantAPI=%s temporaryEnchantAPI=%s itemWeaponEnchantAPI=%s",
        tostring(version), tostring(build), tostring(date), tostring(interface),
        tostring(WOW_PROJECT_ID), tostring(type(GetWeaponEnchantInfo) == "function"),
        tostring(C_PaperDollInfo and type(C_PaperDollInfo.GetTemporaryEnchantmentInfo) == "function"),
        tostring(C_Item and type(C_Item.GetWeaponEnchantInfo) == "function")
    )
end
