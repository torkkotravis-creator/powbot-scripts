-- modules/mining.lua
-- Core Mining & Disposal Engines for Pizza's Miner V1.2
-- 100% Manifest Parity - ULTIMATE RESTORE

local M = {}
M.last_mine_time = 0     -- Track when we last saw a mining animation
M.last_mined_tile = nil  -- Track tile of last mined rock (for iron hover)

local logger       = _G["logger"]
local players      = _G["players"]
local game_objects = _G["game_objects"]
local inventory    = _G["inventory"]
local mouse        = _G["mouse"]
local skills       = _G["skills"]
local camera       = _G["camera"]
local sleep        = _G["sleep"]
local antiban      = require("modules.antiban")

-- Comprehensive Ore Dataset (Matches Manifest & Options)
local ore_data = {
    iron       = { rock = "Rocks", id = {11364, 11365}, ore = "Iron ore" },
    clay       = { rock = "Rocks", id = {11362, 11363}, ore = "Clay" },
    copper     = { rock = "Rocks", id = {11360, 11361}, ore = "Copper ore" },
    tin        = { rock = "Rocks", id = {11366, 11367}, ore = "Tin ore" },
    silver     = { rock = "Rocks", id = {11368, 11369}, ore = "Silver ore" },
    coal       = { rock = "Rocks", id = {11366, 11367}, ore = "Coal" },
    gold       = { rock = "Rocks", id = {11370, 11371}, ore = "Gold ore" },
    mithril    = { rock = "Rocks", id = {11372, 11373}, ore = "Mithril ore" },
    adamantite = { rock = "Rocks", id = {11374, 11375}, ore = "Adamantite ore" },
    runite     = { rock = "Rocks", id = {11376, 11377}, ore = "Runite ore" },
    amethyst   = { rock = "Amethyst crystals", id = {11388, 11389, 11380, 11381}, ore = "Amethyst" },
    blurite    = { rock = "Rocks", id = 700, ore = "Blurite ore" },
    granite    = { rock = "Rocks", id = 11386, ore = "Granite" },
    sandstone  = { rock = "Rocks", id = 11384, ore = "Sandstone" },
    calcified  = { rock = "Calcified Rocks", id = 50622, ore = "Calcified deposit" },
    daeyalt    = { rock = "Daeyalt essence", id = 39126, ore = "Daeyalt essence" }
}

-- Amethyst Node Prediction Data
local amethyst_nodes = {}

-- ─────────────── DISPOSAL PATTERNS ───────────────

local base_patterns = { "row", "column", "snake", "zigzag", "s_pattern", "reverse_column", "sloppy" }

local function get_drop_order(pattern)
    -- Dynamic: pick a random base pattern each time
    if pattern == "dynamic" then
        pattern = base_patterns[math.random(#base_patterns)]
        logger:info("[Disposal] Dynamic picked: " .. pattern)
    end

    local order = {}
    if pattern == "row" then
        for i = 0, 27 do table.insert(order, i) end

    elseif pattern == "column" then
        for col = 0, 3 do
            for row = 0, 6 do table.insert(order, col + row * 4) end
        end

    elseif pattern == "snake" then
        for row = 0, 6 do
            if row % 2 == 0 then
                for col = 0, 3 do table.insert(order, col + row * 4) end
            else
                for col = 3, 0, -1 do table.insert(order, col + row * 4) end
            end
        end

    elseif pattern == "zigzag" then
        for row = 0, 6 do
            if row % 2 == 0 then
                for col = 0, 3 do table.insert(order, col + row * 4) end
            else
                for col = 3, 0, -1 do table.insert(order, col + row * 4) end
            end
        end
        -- Swap adjacent pairs randomly for zigzag feel
        for i = 1, #order do
            if math.random() < 0.2 then
                local j = math.min(#order, i + 1)
                order[i], order[j] = order[j], order[i]
            end
        end

    elseif pattern == "s_pattern" then
        -- S-curve: row 0 left-right, row 1 right-left, col skip
        for row = 0, 6 do
            if row % 2 == 0 then
                for col = 0, 3 do table.insert(order, col + row * 4) end
            else
                for col = 3, 0, -1 do table.insert(order, col + row * 4) end
            end
        end
        -- Slight human error: occasionally skip-then-return
        for i = 1, #order - 2 do
            if math.random() < 0.1 then
                order[i], order[i+2] = order[i+2], order[i]
            end
        end

    elseif pattern == "reverse_column" then
        -- Bottom-right to top-left, column-first
        for col = 3, 0, -1 do
            for row = 6, 0, -1 do table.insert(order, col + row * 4) end
        end

    elseif pattern == "sloppy" then
        for i = 0, 27 do table.insert(order, i) end
        for i = 1, #order do
            if math.random() < 0.4 then
                local j = math.random(#order)
                order[i], order[j] = order[j], order[i]
            end
        end

    else -- random/fallback
        for i = 0, 27 do table.insert(order, i) end
        for i = #order, 2, -1 do
            local j = math.random(i)
            order[i], order[j] = order[j], order[i]
        end
    end
    return order
end

function M.drop_all(options)
    local pattern = options.drop_pattern or "row"
    local speed   = options.drop_speed or "normal"
    local shift   = options.use_shift_drop ~= false
    local order   = get_drop_order(pattern)
    
    local wait_min, wait_max = 120, 250
    if speed == "fast" then wait_min, wait_max = 60, 110
    elseif speed == "relaxed" then wait_min, wait_max = 300, 600 end

    logger:info(string.format("[Disposal] Audit: Pattern=%s, Speed=%s, BankingEnabled=%s", pattern, speed, tostring(options.use_banking)))
    
    if options.use_banking then
        logger:info("[Disposal] Safety Guard: Banking is enabled, skipping drop.")
        return
    else
        logger:info(string.format("[Disposal] Purging inventory (%s/%s)", pattern, speed))
    end
    
    -- Cache items by slot index
    local all_items = inventory:items() or {}
    local items_by_slot = {}
    for _, it in ipairs(all_items) do
        items_by_slot[it:index()] = it
    end

    for _, slot in ipairs(order) do
        local item = items_by_slot[slot]
        if item then
            local name = item:name():lower()
            local is_ore = name:find("ore") or name:find("granite") or name:find("sandstone") or name:find("amethyst")
            local is_gem = name:find("uncut")
            
            -- SAFETY CRITICAL: Never drop ores if banking is enabled
            if is_ore and options.use_banking then
                -- Skip dropping ores if we are supposed to bank
            elseif is_ore or (is_gem and options.drop_gems ~= false) then
                item:interact("Drop")
                sleep(math.random(wait_min, wait_max))
            end
        end
    end
end

-- ─────────────── MINING ROUTINES ───────────────

function M.mine(options)
    local ore_type = options.ore_type or "iron"
    local data = ore_data[ore_type] or ore_data.iron
    local rock_name = data.rock
    local radius = options.search_radius or 10

    local query = {
        name_contains = rock_name,
        actions_contains = "Mine",
        within_distance_of_local = radius
    }
    
    if type(data.id) == "table" then
        query.id_in = data.id
    elseif data.id then
        query.id = data.id
    end

    local rock = game_objects:find_nearest(query)

    if rock then
        -- ═══ HOVER ENGINE ═══
        if ore_type == "amethyst" and options.amethyst_predictive_hover then
            -- Amethyst: hover neighbor crystal
            local others = game_objects:find_all({ name_contains = rock_name, actions_contains = "Mine", within_distance_of_local = radius })
            if #others > 1 then
                for _, other in ipairs(others) do
                    if other:tile():distance_to(rock:tile()) > 1 then
                        other:move_mouse_to()
                        break
                    end
                end
            end

        elseif ore_type == "iron" and options.iron_depleted_hover then
            -- Iron: hover the depleted rock's tile so we click it instant on respawn
            if options.iron_hover_dynamic and math.random() < 0.4 then
                -- 40% of the time, hover a different nearby rock instead
                local others = game_objects:find_all(query)
                if #others > 1 then
                    for _, other in ipairs(others) do
                        if other:tile():distance_to(rock:tile()) > 1 then
                            other:move_mouse_to()
                            break
                        end
                    end
                else
                    rock:move_mouse_to() -- Only one rock, hover it
                end
            else
                -- Hover the current rock (which will deplete, cursor stays on tile)
                rock:move_mouse_to()
            end

        elseif options.use_hover then
            -- Standard Hover Pulse Engine
            local style = options.hover_style or "dynamic"
            if style == "fast" then
                rock:move_mouse_to()
            elseif style == "slow" then
                sleep(math.random(800, 2500))
                rock:move_mouse_to()
            elseif style == "dynamic" then
                if math.random() < 0.7 then
                    sleep(math.random(200, 1200))
                    rock:move_mouse_to()
                end
            end
        end
        
        -- Amethyst Fast Detect (Tick-perfect interaction)
        local interaction_wait = 1200
        if ore_type == "amethyst" and options.amethyst_fast_detect then
            interaction_wait = 400
        end

        -- Prevent interacting with depleted rocks
        local can_mine = false
        if rock:actions() then
            for _, act in pairs(rock:actions()) do
                if act == "Mine" then
                    can_mine = true
                    break
                end
            end
        end
        
        -- Abort if the rock has transformed into an Empty Wall or something else
        if not can_mine or (rock:name() and not string.find(rock:name():lower(), rock_name:lower())) then
            return false
        end

        if rock:interact("Mine") then
            M.last_mine_time = os.clock()
            M.last_mined_tile = rock:tile()  -- Save tile for iron hover
            antiban.sleep(interaction_wait, interaction_wait + 400)
            return true
        else
            -- 🛡️ INTERACTION HARDENING: If click failed, center camera and pitch
            if rock:is_valid() then
                logger:info("[Mining] Interaction failed, centering camera...")
                camera:turn_to(rock)
                antiban.sleep(200, 100)
                camera:set_pitch_percent(math.random(40, 60))
                antiban.sleep(300, 200)
                
                -- Second attempt with centered camera
                if rock:interact("Mine") then
                    M.last_mine_time = os.clock()
                    M.last_mined_tile = rock:tile()
                    antiban.sleep(interaction_wait, interaction_wait + 400)
                    return true
                end
            end
        end
    end
    return false
end

function M.check_and_drop(options)
    -- Hard safety guard: NEVER drop if banking is enabled
    if options.use_banking then return false end

    local threshold = options.drop_threshold or 28
    if inventory:count() >= threshold then
        M.drop_all(options)
        return true
    end
    return false
end

function M.is_mining()
    local lp = players:local_player()
    if not lp then return false end

    if lp:animation_id() ~= -1 then
        M.last_mine_time = os.clock()
        return true
    end

    -- Grace period: if we were mining less than 3s ago, assume we're still mining
    -- This prevents amethyst animation resets from triggering re-mine
    if (os.clock() - M.last_mine_time) < 3.0 then
        return true
    end

    return false
end

return M
