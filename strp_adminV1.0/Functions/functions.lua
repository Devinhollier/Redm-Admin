ItemTable = {}

function AdminOnlyMsg()
    local src = source
    TriggerClientEvent('chat:addMessage', src, {
        color = {255, 0, 0},
        multiline = true,
        args = {"[SYSTEM] Admin use Only"}
       })
end

function ChatMessage(color, args, target)
    if target then -- Server Event
        TriggerClientEvent('chat:addMessage', target, {
            color = color,
            multiline = true,
            args = {args}
        })
    else -- Client Event
        TriggerEvent('chat:addMessage', {
            color = color,
            multiline = true,
            args = {args}
        })
    end
end

function AdminOnlyMsg()
    local src = source
    TriggerClientEvent('chat:addMessage', src, {
        color = {255, 0, 0},
        multiline = true,
        args = {"[SYSTEM] Admin use Only"}
       })
end

function FormatDate(timestamp)
    if not timestamp then return nil end
    if type(timestamp) == 'number' then
        local seconds = timestamp / 1000
        return os.date("%d-%m-%Y", seconds)
    else
        return nil
    end
end

function LogtoDiscord(messageData, type, reporter, webhook)
    if type == "ticket" then
        local timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")


        local charName = reporter.characterName or "Unknown"
        local steamName = reporter.steamName or "Unknown"
        
        local a = Admins[messageData.acceptedBy]
        local adminSteam = (a and a.steamName) or "Unknown"

        
        local data = {
            embeds = {
                {
                    title = "In game ticket",
                    color = 16711680,
                    fields = {
                        {
                            name = "Ticket ID",
                            value = "```" .. tostring(messageData.ticketId) .. "```",
                            inline = true
                        },
                        {
                            name = "Character Name",
                            value = "```" .. charName .. "```",
                            inline = true
                        },
                        {
                            name = "Steam Name",
                            value = "```" .. steamName .. "```",
                            inline = true
                        },
                        {
                            name = "Issue",
                            value = "```" .. messageData.reason .. "```",
                            inline = true
                        },
                        {
                            name = "Accepted By",
                            value = "```" .. adminSteam .. "```",
                            inline = true
                        },
                    },
                    footer = {
                        text = "🛡️ STRP_Admin"
                    },
                    timestamp = timestamp
                }
            }
        }

        PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode(data), {['Content-Type'] = 'application/json'})
    elseif type == "log" then
        local timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")

        local charName = reporter.characterName or "Unknown"
        local steamName = reporter.steamName or "Unknown"
        
        local data = {
            embeds = {
                {
                    title = "Admin Command",
                    color = 16711680,
                    fields = {
                        {
                            name = "ID",
                            value = "```" .. tostring(reporter.id) .. "```",
                            inline = true
                        },
                        {
                            name = "Character Name",
                            value = "```" .. charName .. "```",
                            inline = true
                        },
                        {
                            name = "Steam Name",
                            value = "```" .. steamName .. "```",
                            inline = true
                        },
                        {
                            name = "Command",
                            value = "```" .. messageData .. "```",
                            inline = true
                        }
                    },
                    footer = {
                        text = "🛡️ STRP_Admin"
                    },
                    timestamp = timestamp
                }
            }
        }

        PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode(data), {['Content-Type'] = 'application/json'})
    end
end

---Returns a table containing all of the player’s identifiers.
---@param player number|string The ID of the player to get the identifiers from.
---@return string[]

local resourceName = GetCurrentResourceName()

-- Item/weapon icons are pulled straight from vorp_inventory's shared image
-- folder (resources/[vorp_essentials]/vorp_inventory/html/img) instead of
-- shipping our own copies. vorp_inventory stores every icon lower-cased.
local INVENTORY_IMG = "nui://vorp_inventory/html/img/%s.png"

function PrepItemsForNUI()
    local preparedItems = {}
    local preparedWeapons = {}

    for _, item in ipairs(ItemTable) do
        preparedItems[#preparedItems + 1] = {
            id = item.id,
            item = item.item,
            label = item.label,
            imagePath = INVENTORY_IMG:format(tostring(item.item):lower())
        }
    end

    for i, weapon in ipairs(Config.weapons) do
        preparedWeapons[#preparedWeapons + 1] = {
            id = i,
            item = weapon.item,
            label = weapon.label,
            imagePath = INVENTORY_IMG:format(tostring(weapon.item):lower())
        }
    end

    return preparedItems, preparedWeapons
end

function PrepPlayersForNui()
    local preparedPlayers = {}

    for _, player in pairs(Players) do
        preparedPlayers[#preparedPlayers + 1] = player:ReadInfo()
    end

    return preparedPlayers
end

--[[function Loaditems()
    local limit = 500
    local offset = 0
    local fetchedItems

    while true do
        fetchedItems = MySQL.query.await("SELECT id, item, label FROM items ORDER BY id LIMIT ? OFFSET ?", {limit, offset})

        if #fetchedItems == 0 then
            break
        end

        for _, items in ipairs(fetchedItems) do
            table.insert(ItemTable, items)
        end

        offset = offset + limit

        print("Fetched " .. #fetchedItems .. " items, current offset: " .. offset)
    end
    print("Finished fetching items" .. #ItemTable)
end]]

-- =========================================================
-- ITEMS: Cache + Resolver + NUI Label List (chunked)
-- =========================================================

ItemTable = ItemTable or {} -- raw rows from DB: {id,item,label}
local ItemIndex = { 
    byItem = {}, -- itemKey -> row
    byLabel = {}, -- labelKey -> row (if duplicate labels exist, last wins)
    all = {}, -- list for fuzzy scans
}

-- NUI sanitized payload: labels only
local NuiItemLabels = {}        -- array of strings: ["Agarita", "Agarita Seed", ...]
local NuiLabelIndex = {}        -- optional: labelKey -> true (helps de-dupe if you want)

-- -------------------------
-- Normalization helpers
-- -------------------------

-- "Agarita Seed" -> "agarita seed"
local function normSpaces(s)
    s = trim(s):lower()
    s = s:gsub("[%c]", " ")     -- control -> space
    s = s:gsub("[%p]", " ")     -- punctuation -> space (for forgiving matching)
    s = s:gsub("%s+", " ")
    return s
end

-- "Agarita Seed" -> "agarita_seed", "Agarita_Seed" -> "agarita_seed"
local function normItem(s)
    s = trim(s):lower()
    s = s:gsub("%s+", "_")
    return s
end

-- -------------------------
-- Build indexes + NUI labels
-- -------------------------
local function RebuildItemIndex()
    ItemIndex.byItem  = {}
    ItemIndex.byLabel = {}
    ItemIndex.all     = {}

    NuiItemLabels = {}
    NuiLabelIndex = {}

    for _, row in ipairs(ItemTable) do
        -- Precompute keys once
        row._itemKey  = normItem(row.item)
        row._labelKey = normSpaces(row.label)

        ItemIndex.byItem[row._itemKey] = row
        ItemIndex.byLabel[row._labelKey] = row
        table.insert(ItemIndex.all, row)

        -- NUI label list (sanitized)
        local label = trim(row.label)
        if label ~= "" then
            -- If you want to de-dupe labels, keep this check:
            if not NuiLabelIndex[row._labelKey] then
                NuiLabelIndex[row._labelKey] = true
                table.insert(NuiItemLabels, label)
            end
        end
    end

    print(("[Items] Index built. Rows=%d, NUI labels=%d"):format(#ItemIndex.all, #NuiItemLabels))
end

-- -------------------------
-- DB loader (with index rebuild)
-- -------------------------
function Loaditems()
    ItemTable = {} -- reset
    local limit = 500
    local offset = 0

    while true do
        local fetchedItems = MySQL.query.await(
            "SELECT id, item, label FROM items ORDER BY id LIMIT ? OFFSET ?",
            { limit, offset }
        )

        if #fetchedItems == 0 then break end

        for _, row in ipairs(fetchedItems) do
            table.insert(ItemTable, row)
        end

        offset = offset + limit
        DebugPrint(("Fetched %d items, current offset: %d"):format(#fetchedItems, offset))
    end

    DebugPrint(("Finished fetching items: %d"):format(#ItemTable))

    RebuildItemIndex()
end

-- -------------------------
-- Resolver
--   - exact item match
--   - exact label match
--   - fuzzy suggestions (contains/prefix)
-- Returns:
--   { ok=true, row=row }
--   { ok=false, err="...", suggestions={row...} }
-- -------------------------
function ResolveItem(input, maxSuggestions)
    maxSuggestions = maxSuggestions or 8
    input = trim(input)

    if input == "" then
        return { ok=false, err="No item provided.", suggestions={} }
    end

    local keyAsItem  = normItem(input)
    local keyAsLabel = normSpaces(input)

    -- 1) exact item
    local row = ItemIndex.byItem[keyAsItem]
    if row then return { ok=true, row=row } end

    -- 2) exact label
    row = ItemIndex.byLabel[keyAsLabel]
    if row then return { ok=true, row=row } end

    -- 3) fuzzy scan
    local scored = {}

    for _, r in ipairs(ItemIndex.all) do
        local score = 0

        -- item matching
        if r._itemKey:sub(1, #keyAsItem) == keyAsItem then
            score = 300
        elseif r._itemKey:find(keyAsItem, 1, true) then
            score = 200
        end

        -- label matching
        if r._labelKey:sub(1, #keyAsLabel) == keyAsLabel then
            score = math.max(score, 250)
        elseif r._labelKey:find(keyAsLabel, 1, true) then
            score = math.max(score, 150)
        end

        if score > 0 then
            -- small penalty for far length difference (tie-breaker)
            local lenPenalty = math.abs(#r._labelKey - #keyAsLabel)
            score = score - (lenPenalty * 0.5)
            table.insert(scored, { s = score, r = r })
        end
    end

    table.sort(scored, function(a,b) return a.s > b.s end)

    if #scored == 1 then
        return { ok=true, row=scored[1].r }
    end

    local suggestions = {}
    for i = 1, math.min(#scored, maxSuggestions) do
        suggestions[#suggestions+1] = scored[i].r
    end

    return {
        ok = false,
        err = ("Could not uniquely resolve '%s'."):format(input),
        suggestions = suggestions
    }
end


-- =========================================================
-- NUI: label-only sync (chunked)
-- =========================================================

local function sliceArray(arr, startIdx, count)
    local out = {}
    local last = math.min(#arr, startIdx + count - 1)
    for i = startIdx, last do
        out[#out+1] = arr[i]
    end
    return out
end

-- Call this when NUI opens, or when an admin UI requests it.
-- `targetSrc` is the player server id who owns the NUI.
function SendItemLabelsToNui(targetSrc, chunkSize)
    chunkSize = chunkSize or 250  -- good default; safe for NUI
    targetSrc = tonumber(targetSrc)

    if not targetSrc then
        print("[Items] SendItemLabelsToNui failed: targetSrc nil")
        return
    end

    local total = #NuiItemLabels
    local sent = 0
    local chunkIndex = 0

    -- Optional "start" message so JS can clear UI list
    TriggerClientEvent("strp_admin:nuiItemsStart", targetSrc, total)

    for i = 1, total, chunkSize do
        chunkIndex = chunkIndex + 1
        local chunk = sliceArray(NuiItemLabels, i, chunkSize)
        sent = sent + #chunk

        TriggerClientEvent("strp_admin:nuiItemsChunk", targetSrc, chunkIndex, chunk)
    end

    -- Optional "done" message
    TriggerClientEvent("strp_admin:nuiItemsDone", targetSrc, total)

    print(("[Items] Sent NUI labels to %s: %d labels in %d chunks"):format(targetSrc, sent, chunkIndex))
end

local WeaponIndex = {
    byItem  = {},
    byLabel = {},
    all     = {},
}

function trim(s)
    return (tostring(s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function normSpaces(s)
    s = trim(s):lower()
    s = s:gsub("[%c]", " ")
    s = s:gsub("[%p]", " ")
    s = s:gsub("%s+", " ")
    return s
end

local function normWeaponItem(s)
    -- keep underscores, just normalize case + trim
    return trim(s):upper()
end

local function BuildWeaponIndex()
    WeaponIndex.byItem  = {}
    WeaponIndex.byLabel = {}
    WeaponIndex.all     = {}

    for _, w in ipairs(Config.weapons or {}) do
        local row = {
            item  = w.item,
            label = w.label,
        }
        row._itemKey  = normWeaponItem(w.item)   -- "WEAPON_LASSO"
        row._labelKey = normSpaces(w.label)      -- "reinforced lasso"

        WeaponIndex.byItem[row._itemKey] = row
        WeaponIndex.byLabel[row._labelKey] = row
        table.insert(WeaponIndex.all, row)
    end

    --DebugPrint(("[Weapons] Index built: %d weapons"):format(#WeaponIndex.all))
end

-- call this once after Config loads (e.g. in your server init)
CreateThread(function()
    BuildWeaponIndex()
end)

function ResolveWeapon(input, maxSuggestions)
    maxSuggestions = maxSuggestions or 8
    input = trim(input)
    if input == "" then
        return { ok=false, err="No weapon provided.", suggestions={} }
    end

    local itemKey  = normWeaponItem(input)  -- lets admins paste WEAPON_...
    local labelKey = normSpaces(input)      -- lets admins type "Reinforced Lasso"

    -- exact item
    local row = WeaponIndex.byItem[itemKey]
    if row then return { ok=true, row=row } end

    -- exact label
    row = WeaponIndex.byLabel[labelKey]
    if row then return { ok=true, row=row } end

    -- fuzzy
    local scored = {}
    for _, r in ipairs(WeaponIndex.all) do
        local score = 0

        -- item contains/prefix
        local itemLower = r._itemKey:lower()
        local inLower   = itemKey:lower()

        if itemLower:sub(1, #inLower) == inLower then
            score = 300
        elseif itemLower:find(inLower, 1, true) then
            score = 200
        end

        -- label contains/prefix
        if r._labelKey:sub(1, #labelKey) == labelKey then
            score = math.max(score, 250)
        elseif r._labelKey:find(labelKey, 1, true) then
            score = math.max(score, 150)
        end

        if score > 0 then
            table.insert(scored, { s=score, r=r })
        end
    end

    table.sort(scored, function(a,b) return a.s > b.s end)

    if #scored == 1 then
        return { ok=true, row=scored[1].r }
    end

    local suggestions = {}
    for i = 1, math.min(#scored, maxSuggestions) do
        suggestions[#suggestions+1] = scored[i].r
    end

    return {
        ok=false,
        err=("Could not uniquely resolve '%s'."):format(input),
        suggestions=suggestions
    }
end