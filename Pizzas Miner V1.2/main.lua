-- Pizza's Miner Pro V1.2.3 (Premium Overhaul)
---@diagnostic disable: undefined-global, undefined-field

local config    = require("modules.config")
local paint_mod = require("modules.paint")
local mining    = require("modules.mining")
local antiban   = require("modules.antiban")
local banking   = require("modules.banking")
local world_hop = require("modules.world_hopping")
local ai_chat   = require("modules.ai_chat")

local logger    = _G["logger"]
local players   = _G["players"]
local worlds    = _G["worlds"]
local sleep     = _G["sleep"]
local skills    = _G["skills"]
local inventory = _G["inventory"]
local mouse     = _G["mouse"]

local script    = {
    name              = "Pizza's Miner V1.2",
    version           = "1.2.3",
    status            = "INIT",
    ore_mined         = 0,
    start_xp          = 0,
    start_level       = 0,
    last_hop_time     = 0,
    last_chat_time    = 0,
    script_start_time = 0,
    start_tile        = nil,
    bank_trips        = 0
}

-- ─────────────── CONFIGURATION ───────────────

function script:on_config_request(values)
    return config.get_schema(values)
end

function script:on_config_changed(values)
    _G.options = values
    return config.get_schema(values)
end

-- ─────────────── STARTUP ───────────────

function script:on_start(values)
    _G.options = values or _G.options or {}
    _G.current_script_instance = self
    
    self.script_start_time = os.time()
    self.start_xp          = _G["skills"]:experience("Mining")
    self.start_level       = _G["skills"]:real_level("Mining")
    
    paint_mod.create(self)
    logger:info("=== Pizza's Miner V1.2 (ULTIMATE) Starting ===")
    
    local lp = players:local_player()
    if lp then
        self.start_tile = lp:tile()
        logger:info("[Start] Captured start tile: " .. tostring(self.start_tile))
    end

    self.find_rock_failures = 0
    self.status = "IDLE"
    return true
end

-- ─────────────── CRASH PROTECTION (IRON GUARD) ───────────────

function script:check_crasher()
    local options = _G.options or {}
    if not options.iron_crash_detection then return false end
    
    local radius = options.iron_crash_radius or 5
    local local_player = players:local_player()
    if not local_player then return false end
    
    local nearby_players = players:find_all({
        within_distance_of_local = radius
    })
    
    for _, p in ipairs(nearby_players) do
        if p:name() ~= local_player:name() then
            -- Detection of 'aggressive' mining nearby
            if p:animation_id() ~= -1 then 
                logger:warn("[Iron Guard] Crasher detected: " .. p:name())
                
                -- Social Retaliation (Trash Talk)
                if options.ai_chat_enabled then
                    ai_chat.say_crash_talk()
                    sleep(math.random(1000, 2000))
                end
                
                -- Evasion (World Hopping)
                if options.iron_crash_hop then
                    self:execute_hop("Crasher Detected")
                    return true
                end
            end
        end
    end
    return false
end

-- Logic moved to modules/world_hopping.lua
function script:execute_hop(reason)
    return world_hop.execute_hop(self, reason)
end

-- ─────────────── CORE ORCHESTRATION ───────────────

function script:on_chat_message(msg)
    local options = _G.options or {}
    if not options.ai_chat_enabled then return end
    
    if options.hop_on_chat then
        self:execute_hop("Social Evasion")
        return
    end
    
    ai_chat.handle_social(msg, options)
end

function script:poll()
    local options = _G.options
    
    -- ⏲️ Logout Timer
    if options.logout_timer_enabled then
        local elapsed = (os.time() - (self.script_start_time or os.time())) / 60
        if elapsed >= (options.logout_timer_minutes or 60) then
            logger:info("[Timer] Session complete. Logging out.")
            pcall(function() _G["game"]:logout() end)
            pcall(function() _G["script_manager"]:stop() end)
            return
        end
    end

    -- 🥊 Iron Guard (Priority 1)
    if self:check_crasher() then return end
    
    -- 👥 Crowd Management (Priority 2)
    if options.sentimental_hop then
        local count = #players:find_all({within_distance_of_local = 15})
        if count > (options.hop_player_threshold or 3) then
            self:execute_hop("Mine is packed (" .. count .. " players)")
            return
        end
    end

    -- 💠 Runite Scarcity Hop (Priority 3)
    if options.hop_empty_rune and options.ore_type == "runite" then
        local radius = options.search_radius or 20
        local rocks = _G["game_objects"]:find_all({ name_contains = "Rocks", actions_contains = "Mine", within_distance_of_local = radius })
        if #rocks == 0 then
            self:execute_hop("Runite scarcity")
            return
        end
    end

    -- 🧭 Walk-Back Logic (Priority 4)
    if options.walk_back_enabled and self.start_tile then
        local lp = players:local_player()
        if lp and lp:tile():distance_to(self.start_tile) > 10 then
            self.status = "WALKING BACK"
            _G["movement"]:walk_to(self.start_tile)
            sleep(math.random(1000, 2000))
            return
        end
    end

    -- 🛡️ Anti-Ban Rituals
    antiban.tick(options)
    
    -- ⛏️ Core Loop
    if mining.is_mining() then
        self.status = "MINING"
        
        -- Camera Follow: keep camera pointed at the rock
        if options.camera_style == "follow" then
            pcall(function()
                local rock = _G["game_objects"]:find_nearest({ actions_contains = "Mine", within_distance_of_local = 10 })
                if rock then _G["camera"]:turn_to(rock) end
            end)
        end
    else
        self.status = "IDLE"
        
        -- Inventory Logistics
        local threshold = options.drop_threshold or 28
        if inventory:count() >= threshold then
            if options.use_banking then
                self.status = "BANKING"
                if not banking.bank_all(self, options.bank_location) then
                    logger:warn("[Logistics] Banking failed.")
                end
                return
            else
                if mining.check_and_drop(options) then return end
            end
        end
        
        -- Mining Action
        if mining.mine(options) then
            self.ore_mined = self.ore_mined + 1
            self.find_rock_failures = 0
        else
            self.find_rock_failures = self.find_rock_failures + 1
            logger:warn(string.format("[Mining] Successive search failures: %d/3", self.find_rock_failures))
            
            if self.find_rock_failures >= 3 then
                if self.start_tile then
                    logger:info("[Navigation] Lost? Forcing return to start tile.")
                    self.status = "WALKING BACK"
                    _G["movement"]:walk_to(self.start_tile)
                    sleep(math.random(1000, 2000))
                end
                self.find_rock_failures = 0
            end
        end
    end
    
    sleep(math.random(200, 400))
end

return script
