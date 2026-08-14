-- modules/ai_chat.lua
-- Ultimate Social Engine for Pizza's Miner V1.2
-- 100% Manifest Parity - Fully Restored Phrase Library

local M = {}

local logger   = _G["logger"]
local keyboard = _G["keyboard"]

-- Comprehensive 52-Phrase Library (Matches Config & Manifest)
local phrases = {
    phrase_q_triple      = "???",
    phrase_lol           = "lol",
    phrase_hi            = "hi",
    phrase_hlo           = "hlo",
    phrase_hithey        = "hi they",
    phrase_hello_excl    = "hello!",
    phrase_umm_hi        = "umm hi",
    phrase_ohhey         = "oh hey",
    phrase_supman        = "sup man",
    phrase_morning       = "morning",
    phrase_talktome      = "talk to me",
    phrase_yes           = "yes",
    phrase_hmmm          = "hmmm",
    phrase_grill         = "any mining grills here?",
    phrase_luck          = "gl on pet",
    phrase_golem_hope    = "hope i get golem soon",
    phrase_boring        = "mining is so boring",
    phrase_boredddd      = "so boredddd",
    phrase_botted        = "you botted?",
    phrase_bot_lmao      = "bot lmao",
    phrase_r2d2          = "beep boop i am r2d2",
    phrase_efficiency    = "efficiency is key",
    phrase_music         = "just jamming to music",
    phrase_world         = "this world is so laggy",
    phrase_packed        = "spot is packed",
    phrase_world_hop     = "gonna hop soon",
    phrase_again         = "again?",
    phrase_nopet         = "still no pet",
    phrase_nopet_unlucky = "so unlucky on pet",
    phrase_slow          = "xp is so slow here",
    phrase_nextlvl       = "almost next lvl",
    phrase_kpop          = "any kpop fans?",
    phrase_discord       = "checking discord",
    phrase_afk           = "semi afk rn",
    phrase_fell_asleep   = "fell asleep lol",
    phrase_iron_meta     = "iron is the meta",
    phrase_hate_mining   = "i hate mining lol",
    phrase_pain_lol      = "the pain lol",
    phrase_almost_goal   = "almost at my goal",
    phrase_movie_rn      = "watching a movie rn",
    phrase_snacks        = "getting some snacks",
    phrase_thanks_dude   = "thanks dude",
    phrase_nice_cape     = "nice cape man",
    phrase_grind_real    = "the grind is real",
    phrase_zalcano_soon  = "zalcano soon hopefully",
    phrase_pickaxe_upgrade = "need a pickaxe upgrade",
    phrase_work_click    = "at work just clicking",
    phrase_life_saver    = "life saver",
    phrase_crasher_idk   = "crasher idk why",
    phrase_wtf_bot       = "wtf is this bot doing",
    phrase_robot_guess   = "robot guess?",
    phrase_fk_bots       = "fuck bots honestly"
}

-- Specialized Iron Guard Sub-Pool (Trash Talk)
local crash_pool = {
    "phrase_crasher_idk", "phrase_wtf_bot", "phrase_robot_guess", "phrase_fk_bots", "phrase_bot_lmao", "phrase_q_triple"
}

function M.say(text)
    if not text then return end
    local options = _G.options
    
    -- Sentimental Response Waiting
    if options.sentimental_social then
        _G["sleep"](math.random(1500, 3500))
    end
    
    keyboard:type_text(text)
    keyboard:press_enter()
    logger:info("[Social] Sent: " .. text)
end

function M.say_crash_talk()
    local options = _G.options
    local pool = {}
    for _, id in ipairs(crash_pool) do
        if options[id] ~= false then
            table.insert(pool, phrases[id])
        end
    end
    
    if #pool > 0 then
        M.say(pool[math.random(#pool)])
    end
end

function M.handle_social(msg, options)
    local pool = {}
    for id, text in pairs(phrases) do
        if options[id] ~= false then
            table.insert(pool, text)
        end
    end
    
    if #pool > 0 and math.random(1, 10) == 1 then -- 10% response rate for human feel
        M.say(pool[math.random(#pool)])
    end
end

return M
