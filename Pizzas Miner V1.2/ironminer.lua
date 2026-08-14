return {
    name = "IronPowerminer",
    version = "1.0",
    
    on_loop = function()
        local inventory = inventory
        local game_objects = game_objects  
        local bot = bot
        
        -- SIMPLIFIED DEBUG VERSION - Just mines and drops
        local IRON_ORE_IDS = {440}
        local IRON_ROCK_IDS = {209, 210, 211, 248}
        
        -- Drop if full
        if inventory:is_full() then
            local items = inventory:find_all({ids = IRON_ORE_IDS})
            for _, item in ipairs(items) do
                item:interact("Drop")
            end
            return 500
        end
        
        -- Find and mine nearest iron rock
        local rock = game_objects:find_nearest({ids = IRON_ROCK_IDS})
        if rock then
            rock:interact("Mine")
            return 1200  -- Mining time
        end
        
        return 200  -- No rock found, wait
    end
}