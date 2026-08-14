-- Hardened World Hopping Engine for Pizzas Miner V1.2
---@diagnostic disable: undefined-global, undefined-field

local antiban = require("modules.antiban")
local logger  = _G["logger"]
local worlds  = _G["worlds"]
local sleep   = _G["sleep"]

local M = {}

function M.execute_hop(script_instance, reason)
    if not worlds then 
        logger:error("[World] SDK 'worlds' module not found!")
        return false 
    end

    logger:info("[World] Triggering Hop: " .. reason)
    script_instance.status = "HOPPING: " .. reason
    
    local options = _G.options or {}
    local current_w = worlds:current()
    local is_current_members = current_w and current_w:is_members()
    
    -- Auto-detect type if not explicitly set to something else
    local world_type = options.hop_world_type
    if not world_type or world_type == "Auto" then
        world_type = is_current_members and "P2P" or "F2P"
    end
    local all_worlds = worlds:all()
    if not all_worlds or #all_worlds == 0 then
        logger:warn("[World] No worlds found in list!")
        return false
    end

    -- Robust Candidate Filtering
    local candidates = {}
    for _, w in ipairs(all_worlds) do
        local is_match = false
        if world_type == "P2P" and w:is_members() then is_match = true
        elseif world_type == "F2P" and not w:is_members() then is_match = true
        elseif world_type == "Any" then is_match = true end

        local current_world = worlds:current()
        local is_current = current_world and current_world:number() == w:number()
        
        -- HARDENED FILTER: Skip PVP, High Population, and Specialty worlds (Skill total, Penguin, etc)
        if is_match and not is_current and not w:is_pvp() and w:population() < 600 then
            if w:specialty() == "NONE" or w:specialty() == "" then
                table.insert(candidates, w)
            end
        end
    end
    
    if #candidates > 0 then
        local best = candidates[math.random(#candidates)]
        logger:info("[World] Hopping to W" .. best:number())
        
        -- Use antiban delay before hopping
        antiban.sleep(800, 1500)
        
        if worlds:hop_to(best:number()) then
            script_instance.last_hop_time = os.time()
            sleep(5000) -- Wait for re-init
            return true
        end
    end
    
    logger:warn("[World] No suitable worlds found to hop.")
    return false
end

return M
