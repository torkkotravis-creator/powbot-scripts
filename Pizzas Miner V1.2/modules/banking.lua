-- Banking Logic for Pizza's Miner V1.2
---@diagnostic disable: undefined-global, undefined-field

local M = {}

local logger       = _G["logger"]
local bank         = _G["bank"]
local inventory    = _G["inventory"]
local movement     = _G["movement"]
local game_objects = _G["game_objects"]
local sleep        = _G["sleep"]
local players      = _G["players"]

local function ensure_quantity_all()
    if not bank:opened() then return end
    
    -- Using SDK methods is more reliable than checking component colors
    if bank:get_default_quantity() ~= -1 then
        logger:info("[Bank] Setting quantity to All...")
        bank:set_default_quantity(-1)
        sleep(math.random(600, 1000))
    end
end

function M.bank_all(script, location)
    script.status = "BANKING"
    
    local options = _G.options or {}
    local loc = location or options.bank_location or "varrock_west"
    
    -- Mining Guild: walk closer to chest first
    if loc == "mining_guild" then
        local chest = game_objects:find_nearest({ name_contains = "Bank chest", within_distance_of_local = 20 })
        if chest then
            local lp = players:local_player()
            local lp_tile = lp and lp:tile()
            local dist = lp_tile and chest:tile():distance_to(lp_tile) or 999
            if dist > 3 then
                movement:walk_to(chest:tile())
                local deadline = os.clock() + 6
                while os.clock() < deadline do
                    local p2 = players:local_player()
                    local t2 = p2 and p2:tile()
                    if t2 and chest:tile():distance_to(t2) <= 3 then break end
                    sleep(300)
                end
                sleep(math.random(400, 800))
            end
        end
    end

    -- Open bank
    if not bank:opened() then
        -- 🛡️ REDUNDANCY FIX: Be more patient while moving
        local lp = players:local_player()
        if lp and (lp:is_moving() or lp:animation_id() ~= -1) then
            logger:debug("[Banking] Character is busy or moving, waiting for stability...")
            local deadline = os.clock() + 6
            while os.clock() < deadline do
                if bank:opened() or (not lp:is_moving() and lp:animation_id() == -1) then break end
                sleep(200)
            end
        end

        if not bank:opened() then
            logger:info("[Bank] Interacting with booth...")
            local booth = game_objects:find_nearest({ name_contains = "Bank", actions_contains = "Bank", within_distance_of_local = 20 })
            if booth then
                booth:interact() -- Default interaction (Left-click)
                local deadline = os.clock() + 5
                while os.clock() < deadline do
                    if bank:opened() then break end
                    sleep(200)
                end
            else
                bank:open_nearest()
            end
        end
    end

    if bank:opened() then
        ensure_quantity_all()
        script.status = "DEPOSITING"
        logger:info("[Bank] Selective Deposit (Direct Clicking)...")

        local items = inventory:items() or {}
        local deposited_names = {}

        for _, item in ipairs(items) do
            if not bank:opened() then break end
            
            local iname = item:name()
            local iname_lower = iname:lower()

            -- 🛡️ PICKAXE PROTECTION
            local is_pickaxe = iname_lower:find("pickaxe")
            
            if not is_pickaxe and not deposited_names[iname] then
                -- Check if it's ore or loot
                local is_ore = iname_lower:find("ore") or iname_lower:find("granite") or iname_lower:find("sandstone") or iname_lower:find("amethyst") or iname_lower:find("clay") or iname_lower:find("calcified")
                local is_gem = iname_lower:find("uncut") or iname_lower:find("nest")

                if is_ore or is_gem then
                    local before_count = inventory:count({ name = iname })
                    item:click() -- Left click depositing 'All'
                    
                    -- Quick verification
                    local deadline = os.clock() + 2.0
                    while os.clock() < deadline do
                        if inventory:count({ name = iname }) < before_count then break end
                        sleep(100)
                    end
                    deposited_names[iname] = true
                    sleep(math.random(200, 400))
                end
            end
        end

        bank:close()
        script.bank_trips = (script.bank_trips or 0) + 1
        logger:info("[Bank] Banking complete.")
        return true
    end

    logger:warn("[Bank] Banking operation failed.")
    return false
end

return M
