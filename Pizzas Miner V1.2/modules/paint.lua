-- modules/paint.lua
-- Premium HUD for Pizza's Miner V1.2.
---@diagnostic disable: undefined-global

local paint_mod = {}

local function fmt_time(s)
    if not s or s <= 0 then return "0:00:00" end
    local h  = math.floor(s / 3600)
    local m  = math.floor((s % 3600) / 60)
    local sc = math.floor(s % 60)
    return string.format("%d:%02d:%02d", h, m, sc)
end

function paint_mod.create(script)
    local b = paint.builder()

    b:position(10, 10)
    b:size(270, 0)
    b:bg_color(5, 14, 22, 235)
    b:text_color(185, 215, 235, 255)
    b:with_header(false)

    -- Title
    b:add_static("Pizza's Miner V1.2")

    -- Runtime & Skill tracking
    b:add_runtime()
    b:track_skill("Mining")

    -- Ore tracked per hour by the engine (most accurate)
    b:track_item({ name_contains = "ore" }, "Ores", { per_hour = true })
    b:track_item({ name = "Clay" }, "Clay", { per_hour = true })
    b:track_item({ name = "Amethyst" }, "Amethyst", { per_hour = true })
    b:track_item({ name_contains = "Granite" }, "Granite", { per_hour = true })
    b:track_item({ name_contains = "Sandstone" }, "Sandstone", { per_hour = true })

    -- Divider
    b:add_static("- - - - - - - - - - - - - - -")

    -- Session Stats
    b:add_labeled("Status:", function()
        return tostring(script.status or "IDLE")
    end)

    b:add_labeled("Mode:", function()
        local options = _G.options or {}
        if options.use_banking then return "Banking" end
        return "Powermine"
    end)

    b:add_labeled("Ore Type:", function()
        local options = _G.options or {}
        local t = options.ore_type or "iron"
        return t:sub(1,1):upper() .. t:sub(2)
    end)

    b:add_labeled("Bank Trips:", function()
        return tostring(script.bank_trips or 0)
    end)

    b:add_labeled("Iron Guard:", function()
        local options = _G.options or {}
        if not options.iron_crash_detection then return "Disabled" end
        return string.format("Active (R:%d)", options.iron_crash_radius or 5)
    end)

    b:add_labeled("Terminating In:", function()
        local options = _G.options or {}
        if options.logout_timer_enabled then
            local limit     = (options.logout_timer_minutes or 60) * 60
            local elapsed   = os.time() - (script.script_start_time or os.time())
            local remaining = limit - elapsed
            return remaining > 0 and fmt_time(remaining) or "STOPPING..."
        end
        return "Disabled"
    end)

    script.paint_id = b:build()
    return script.paint_id
end

function paint_mod.update(script) end

function paint_mod.remove(script)
    if script and script.paint_id then
        pcall(function() paint.remove(script.paint_id) end)
    end
end

return paint_mod
