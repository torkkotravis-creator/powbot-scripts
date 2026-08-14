-- modules/antiban.lua
-- Advanced Behavioral Humanizer for Pizza's Miner V1.2
-- 100% Manifest Parity - ULTIMATE RESTORE

local M = {}

local logger     = _G["logger"]
local camera     = _G["camera"]
local skills     = _G["skills"]
local sleep      = _G["sleep"]
local mouse      = _G["mouse"]
local components = _G["components"]
local players    = _G["players"]

-- ─────────────── PROFILE SCALING ───────────────

local function get_reaction_scalar(profile)
    if profile == "sweaty" then return 0.5
    elseif profile == "relaxed" then return 1.8
    else return 1.0 end -- human/natural
end

local function get_fatigue_scalar()
    local options = _G.options
    if not options.fatigue_simulation then return 1.0 end
    
    local script = _G.current_script_instance
    if not script or not script.script_start_time then return 1.0 end
    
    local elapsed_mins = (os.time() - script.script_start_time) / 60
    -- Increase delay by 0.5% per minute, up to 1.5x
    return math.min(1.5, 1.0 + (elapsed_mins * 0.005))
end

function M.sleep(min, max)
    local options = _G.options
    local profile_scalar = get_reaction_scalar(options.reaction_time_profile)
    local fatigue_scalar = get_fatigue_scalar()
    
    local s_min = math.floor(min * profile_scalar * fatigue_scalar)
    local s_max = math.floor(max * profile_scalar * fatigue_scalar)
    _G["sleep"](math.random(s_min, s_max))
end

-- ─────────────── BEHAVIORAL RITUALS ───────────────

function M.tick(options)
    if not options.enable_antiban then return end
    
    local intensity = options.antiban or "light"
    local chance = 0.001
    if intensity == "medium" then chance = 0.003
    elseif intensity == "heavy" then chance = 0.008 end
    
    if math.random() < chance then
        M.run_random_ritual(options)
    end
    
    if options.afk_enabled and math.random() < 0.0005 then
        M.run_afk_break(options)
    end
end

function M.run_random_ritual(options)
    local r = math.random(1, 5)
    if r == 1 then
        local style = options.camera_style or "random"
        if style == "none" then return end
        
        logger:info("[Anti-Ban] Looking around (Stochastic Glance)")
        local yaw = camera:yaw_angle()
        camera:angle_degrees((yaw + math.random(-45, 45)) % 360)
    elseif r == 2 then
        logger:info("[Anti-Ban] Checking Mining XP")
        local g = components:find_first({group_id=160, actions_contains="Setup"}) -- Skill tab glance simulation
        if g then pcall(function() g:interact("") end) end
    elseif r == 3 then
        logger:info("[Anti-Ban] Micro-Camera Jitter")
        local yaw = camera:yaw_angle()
        camera:angle_degrees((yaw + math.random(-8, 8)) % 360)
    elseif r == 4 then
        logger:info("[Anti-Ban] Checking nearby competitors")
        local p = players:find_all({within_distance_of_local=10})
        if #p > 0 then pcall(function() camera:turn_to(p[math.random(#p)]) end) end
    elseif r == 5 then
        logger:info("[Anti-Ban] Simulated distraction (Camera Drift)")
        local behavior = options.mouse_behaviour or "drifting"
        local yaw = camera:yaw_angle()
        if behavior == "direct" then
            -- No drift
        elseif behavior == "overshoot" then
            camera:angle_degrees((yaw + math.random(-60, 60)) % 360)
            sleep(math.random(100, 300))
            camera:angle_degrees(yaw % 360)
        else -- drifting
            camera:angle_degrees((yaw + math.random(-30, 30)) % 360)
        end
    end
end

function M.run_afk_break(options)
    local depth = options.afk_intensity or "light"
    local wait = math.random(5000, 15000) -- Water sip
    
    if depth == "medium" then wait = math.random(30000, 90000) -- Sandwich
    elseif depth == "heavy" then wait = math.random(120000, 300000) end -- Stretch end
    
    logger:info(string.format("[Anti-Ban] Triggering %s break (%ds)", depth, math.floor(wait/1000)))
    
    if options.afk_move_offscreen then
        mouse:move_to(-100, -100)
    end
    
    sleep(wait)
end

return M
