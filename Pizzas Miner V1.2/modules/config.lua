-- modules/config.lua
-- Premium Configuration for Pizza's Miner V1.2
---@diagnostic disable: undefined-global

local M = {}

function M.get_schema(values)
    return {
        version = "1.2.3",
        layout = {
            type = "tabs",
            children = {
                -- ═══════════════ TAB 1: MINING ═══════════════
                {
                    type = "tab",
                    label = "⛏️ Mining",
                    children = {
                        {
                            type = "section",
                            label = "⛏️ Rock Selection",
                            children = {
                                {
                                    type = "select",
                                    id = "ore_type",
                                    label = "🪨 Target Rock",
                                    description = "The ore type to mine. All standard OSRS ores are supported.",
                                    props = {
                                        options = {
                                            { value = "iron",       label = "⛏️ Iron" },
                                            { value = "clay",       label = "🏺 Clay" },
                                            { value = "copper",     label = "🟠 Copper" },
                                            { value = "tin",        label = "⚪ Tin" },
                                            { value = "silver",     label = "🥈 Silver" },
                                            { value = "coal",       label = "🌑 Coal" },
                                            { value = "gold",       label = "🥇 Gold" },
                                            { value = "mithril",    label = "🔵 Mithril" },
                                            { value = "adamantite", label = "🟢 Adamant" },
                                            { value = "runite",     label = "💠 Runite" },
                                            { value = "amethyst",   label = "💎 Amethyst" },
                                            { value = "blurite",    label = "❄️ Blurite" },
                                            { value = "granite",    label = "🪨 Granite" },
                                            { value = "sandstone",  label = "🏜️ Sandstone" },
                                            { value = "calcified",  label = "🦴 Calcified" },
                                            { value = "daeyalt",    label = "🟣 Daeyalt" }
                                        },
                                        default = (values and values.ore_type) or "iron"
                                    }
                                },
                                {
                                    type = "slider",
                                    id = "search_radius",
                                    label = "📡 Search Radius",
                                    description = "How far (in tiles) to search for rocks. Recommended 8-12.",
                                    props = { min = 1, max = 25, step = 1, default = (values and values.search_radius) or 10 }
                                },
                                {
                                    type = "checkbox",
                                    id = "walk_back_enabled",
                                    label = "🧭 Return to Start Tile",
                                    description = "Walk back to your starting tile if you drift more than 10 tiles away.",
                                    props = { default = (values and values.walk_back_enabled) or true }
                                }
                            }
                        },
                        {
                            type = "section",
                            label = "💎 Advanced Mining",
                            children = {
                                {
                                    type = "checkbox",
                                    id = "use_hover",
                                    label = "🖱️ Predictive Hover",
                                    description = "Hover the mouse over the next rock while mining. Gets you to the next rock faster after the current one depletes.",
                                    props = { default = (values and values.use_hover) or true }
                                },
                                {
                                    type = "select",
                                    id = "hover_style",
                                    label = "🖱️ Hover Speed",
                                    description = "How aggressively the cursor pre-positions on the next rock. Fast = instant snap, Dynamic = varies like a real player.",
                                    visible = { field = "use_hover", value = true },
                                    props = {
                                        options = {
                                            { value = "fast",    label = "⚡ Fast (Instant Snap)" },
                                            { value = "dynamic", label = "🧠 Dynamic (Human-Like)" },
                                            { value = "slow",    label = "🐌 Relaxed (Delayed)" }
                                        },
                                        default = (values and values.hover_style) or "dynamic"
                                    }
                                },
                                {
                                    type = "checkbox",
                                    id = "amethyst_fast_detect",
                                    label = "✨ Instant Crystal Detection",
                                    description = "Switches to a new Amethyst crystal the tick it depletes. Only relevant for Amethyst mining.",
                                    visible = { field = "ore_type", value = "amethyst" },
                                    props = { default = (values and values.amethyst_fast_detect) or true }
                                },
                                {
                                    type = "checkbox",
                                    id = "amethyst_predictive_hover",
                                    label = "🔮 Amethyst Prediction",
                                    description = "Pre-hovers the next likely Amethyst crystal based on neighbor proximity. Reduces reaction time between veins.",
                                    visible = { field = "ore_type", value = "amethyst" },
                                    props = { default = (values and values.amethyst_predictive_hover) or true }
                                }
                            }
                        },
                        {
                            type = "section",
                            label = "🪨 Iron Hover Engine",
                            description = "Special hover settings for iron mining. Since iron rocks deplete instantly, hovering the depleted tile means you can mine it the tick it respawns.",
                            visible = { field = "ore_type", value = "iron" },
                            children = {
                                {
                                    type = "checkbox",
                                    id = "iron_depleted_hover",
                                    label = "🎯 Hover Depleted Rock",
                                    description = "After mining an iron rock, keep your cursor on the depleted rock's tile. The instant it respawns, you mine it with zero delay.",
                                    props = { default = (values and values.iron_depleted_hover) or true }
                                },
                                {
                                    type = "checkbox",
                                    id = "iron_hover_dynamic",
                                    label = "🔀 Dynamic Hover Switching",
                                    description = "Randomly alternates between hovering the depleted rock and hovering a different nearby rock (40/60 split). Looks more human than always camping the same tile.",
                                    visible = { field = "iron_depleted_hover", value = true },
                                    props = { default = (values and values.iron_hover_dynamic) or false }
                                }
                            }
                        }
                    }
                },

                -- ═══════════════ TAB 2: LOGISTICS ═══════════════
                {
                    type = "tab",
                    label = "📦 Logistics",
                    children = {
                        {
                            type = "section",
                            label = "🏦 Banking",
                            children = {
                                {
                                    type = "checkbox",
                                    id = "use_banking",
                                    label = "📦 Enable Banking",
                                    description = "Walk to bank when inventory is full. Pickaxes are always kept.",
                                    props = { default = (values and values.use_banking) or false }
                                },
                                {
                                    type = "select",
                                    id = "bank_location",
                                    label = "📍 Bank Location",
                                    description = "Which bank to use for depositing ores.",
                                    visible = { field = "use_banking", value = true },
                                    props = {
                                        options = {
                                            { value = "varrock_west",    label = "🏰 Varrock West" },
                                            { value = "varrock_east",    label = "🏰 Varrock East" },
                                            { value = "falador_east",    label = "🛡️ Falador East" },
                                            { value = "falador_west",    label = "🛡️ Falador West" },
                                            { value = "grand_exchange",  label = "⚖️ Grand Exchange" },
                                            { value = "mining_guild",    label = "⚒️ Mining Guild" },
                                            { value = "alkharid",        label = "🌵 Al Kharid" }
                                        },
                                        default = (values and values.bank_location) or "varrock_west"
                                    }
                                },
                                {
                                    type = "checkbox",
                                    id = "drop_gems",
                                    label = "🗑️ Drop Uncut Gems",
                                    description = "Automatically drop uncut gems to save inventory space.",
                                    props = { default = (values and values.drop_gems) or true }
                                }
                            }
                        },
                        {
                            type = "section",
                            label = "🧹 Drop Settings",
                            children = {
                                {
                                    type = "checkbox",
                                    id = "use_shift_drop",
                                    label = "⌨️ Shift-Drop",
                                    description = "Use shift-click to drop items faster.",
                                    props = { default = (values and values.use_shift_drop) or true }
                                },
                                {
                                    type = "select",
                                    id = "drop_pattern",
                                    label = "📋 Drop Pattern",
                                    description = "Inventory traversal order when dropping ores. Each pattern has a distinct feel — Dynamic randomizes every drop.",
                                    props = {
                                        options = {
                                            { value = "row",            label = "↔️ Row (Left→Right, Top→Bottom)" },
                                            { value = "column",         label = "↕️ Column (Top→Bottom, Left→Right)" },
                                            { value = "snake",          label = "🐍 Snake (Alternating L↔R Per Row)" },
                                            { value = "s_pattern",      label = "〰️ S-Pattern (Snake + Skip Errors)" },
                                            { value = "zigzag",         label = "🔀 Zig-Zag (Snake + Random Swaps)" },
                                            { value = "reverse_column", label = "⬆️ Reverse Column (Bottom-Right→Up)" },
                                            { value = "sloppy",         label = "🥴 Sloppy (Mostly Row + Random)" },
                                            { value = "dynamic",        label = "🧠 Dynamic (Randomizes Each Drop)" }
                                        },
                                        default = (values and values.drop_pattern) or "row"
                                    }
                                },
                                {
                                    type = "select",
                                    id = "drop_speed",
                                    label = "⚡ Drop Speed",
                                    description = "How fast items are dropped. Faster = more efficient but less human.",
                                    props = {
                                        options = {
                                            { value = "fast",    label = "⚡ Fast" },
                                            { value = "normal",  label = "👤 Normal" },
                                            { value = "relaxed", label = "🛋️ Relaxed" }
                                        },
                                        default = (values and values.drop_speed) or "normal"
                                    }
                                },
                                {
                                    type = "number",
                                    id = "drop_threshold",
                                    label = "🎒 Drop/Bank Threshold",
                                    description = "Number of inventory slots filled before banking or dropping.",
                                    props = { min = 1, max = 28, step = 1, default = (values and values.drop_threshold) or 28 }
                                }
                            }
                        }
                    }
                },

                -- ═══════════════ TAB 3: ANTI-BAN ═══════════════
                {
                    type = "tab",
                    label = "🛡️ Anti-Ban",
                    children = {
                        {
                            type = "section",
                            label = "🧬 Humanizer",
                            children = {
                                {
                                    type = "checkbox",
                                    id = "enable_antiban",
                                    label = "🛰️ Enable Anti-Ban",
                                    description = "Activates behavioral humanizer: random camera, XP checks, idle glances.",
                                    props = { default = (values and values.enable_antiban) or true }
                                },
                                {
                                    type = "select",
                                    id = "antiban",
                                    label = "🌪️ Ritual Frequency",
                                    description = "How often the script performs random human-like actions.",
                                    props = {
                                        options = {
                                            { value = "light",  label = "🍃 Light" },
                                            { value = "medium", label = "⚖️ Medium" },
                                            { value = "heavy",  label = "🌪️ Heavy" }
                                        },
                                        default = (values and values.antiban) or "light"
                                    }
                                },
                                {
                                    type = "select",
                                    id = "reaction_time_profile",
                                    label = "🧠 Reaction Profile",
                                    description = "Simulates player alertness. Sweaty = fast reactions, Relaxed = slow.",
                                    props = {
                                        options = {
                                            { value = "sweaty",  label = "💦 Sweaty (Fast)" },
                                            { value = "human",   label = "👤 Human (Normal)" },
                                            { value = "relaxed", label = "🛋️ Relaxed (Slow)" }
                                        },
                                        default = (values and values.reaction_time_profile) or "human"
                                    }
                                },
                                {
                                    type = "select",
                                    id = "mouse_behaviour",
                                    label = "🖱️ Mouse Behavior",
                                    description = "How the mouse moves between targets.",
                                    props = {
                                        options = {
                                            { value = "direct",    label = "🎯 Direct" },
                                            { value = "drifting",  label = "〰️ Drifting" },
                                            { value = "overshoot", label = "🎢 Overshoot" }
                                        },
                                        default = (values and values.mouse_behaviour) or "drifting"
                                    }
                                },
                                {
                                    type = "select",
                                    id = "camera_style",
                                    label = "🎥 Camera Style",
                                    description = "How the script moves the camera while idle or mining.",
                                    props = {
                                        options = {
                                            { value = "none",   label = "🎞️ Static" },
                                            { value = "random", label = "🎲 Random Glance" },
                                            { value = "follow", label = "🎯 Follow Rock" }
                                        },
                                        default = (values and values.camera_style) or "random"
                                    }
                                },
                                {
                                    type = "checkbox",
                                    id = "fatigue_simulation",
                                    label = "🔋 Fatigue Simulation",
                                    description = "Gradually slows down reactions over time to mimic human tiredness.",
                                    props = { default = (values and values.fatigue_simulation) or true }
                                }
                            }
                        },
                        {
                            type = "section",
                            label = "☕ AFK Breaks",
                            children = {
                                {
                                    type = "checkbox",
                                    id = "afk_enabled",
                                    label = "🛌 Enable Micro-AFK",
                                    description = "Randomly pauses for short periods to simulate being distracted.",
                                    props = { default = (values and values.afk_enabled) or false }
                                },
                                {
                                    type = "select",
                                    id = "afk_intensity",
                                    label = "☕ Break Length",
                                    description = "How long AFK breaks last.",
                                    visible = { field = "afk_enabled", value = true },
                                    props = {
                                        options = {
                                            { value = "light",  label = "🥤 Short (5-15s)" },
                                            { value = "medium", label = "🥪 Medium (30-90s)" },
                                            { value = "heavy",  label = "🚶 Long (2-5m)" }
                                        },
                                        default = (values and values.afk_intensity) or "light"
                                    }
                                },
                                {
                                    type = "checkbox",
                                    id = "afk_move_offscreen",
                                    label = "🖱️ Move Mouse Off-Screen",
                                    description = "During AFK breaks, move the mouse outside the game window.",
                                    visible = { field = "afk_enabled", value = true },
                                    props = { default = (values and values.afk_move_offscreen) or true }
                                }
                            }
                        }
                    }
                },

                -- ═══════════════ TAB 4: IRON GUARD & WORLD HOP ═══════════════
                {
                    type = "tab",
                    label = "🥊 World Hop",
                    children = {
                        {
                            type = "section",
                            label = "🥊 Iron Guard (Crasher Detection)",
                            children = {
                                {
                                    type = "checkbox",
                                    id = "iron_crash_detection",
                                    label = "🛡️ Enable Crasher Detection",
                                    description = "Detects other players mining your rocks and responds.",
                                    props = { default = (values and values.iron_crash_detection) or true }
                                },
                                {
                                    type = "number",
                                    id = "iron_crash_radius",
                                    label = "📏 Detection Radius",
                                    description = "Tile radius to scan for competing miners.",
                                    visible = { field = "iron_crash_detection", value = true },
                                    props = { min = 1, max = 15, step = 1, default = (values and values.iron_crash_radius) or 5 }
                                },
                                {
                                    type = "checkbox",
                                    id = "iron_crash_hop",
                                    label = "🏃 Hop When Crashed",
                                    description = "Automatically hop worlds if a crasher is detected.",
                                    visible = { field = "iron_crash_detection", value = true },
                                    props = { default = (values and values.iron_crash_hop) or true }
                                }
                            }
                        },
                        {
                            type = "section",
                            label = "🌍 World Hopping",
                            children = {
                                {
                                    type = "checkbox",
                                    id = "sentimental_hop",
                                    label = "👥 Hop if Overcrowded",
                                    description = "Hop worlds if too many players are nearby.",
                                    props = { default = (values and values.sentimental_hop) or false }
                                },
                                {
                                    type = "number",
                                    id = "hop_player_threshold",
                                    label = "🚶 Player Threshold",
                                    description = "Maximum players allowed nearby before hopping.",
                                    visible = { field = "sentimental_hop", value = true },
                                    props = { min = 1, max = 30, step = 1, default = (values and values.hop_player_threshold) or 3 }
                                },
                                {
                                    type = "checkbox",
                                    id = "hop_on_chat",
                                    label = "⛔ Hop on Chat",
                                    description = "Immediately hop worlds if someone talks near you.",
                                    props = { default = (values and values.hop_on_chat) or false }
                                },
                                {
                                    type = "checkbox",
                                    id = "hop_empty_rune",
                                    label = "💠 Runite Scarcity Hop",
                                    description = "Hop if all Runite rocks in the area are depleted.",
                                    props = { default = (values and values.hop_empty_rune) or false }
                                },
                                {
                                    type = "select",
                                    id = "hop_world_type",
                                    label = "🌍 World Type",
                                    description = "Which world types to hop to.",
                                    props = {
                                        options = {
                                            { value = "P2P", label = "👑 Members" },
                                            { value = "F2P", label = "🧱 Free-to-Play" },
                                            { value = "Any", label = "🎲 Any" }
                                        },
                                        default = (values and values.hop_world_type) or "P2P"
                                    }
                                }
                            }
                        }
                    }
                },

                -- ═══════════════ TAB 5: SOCIAL AI ═══════════════
                {
                    type = "tab",
                    label = "🗣️ Social AI",
                    children = {
                        {
                            type = "section",
                            label = "🗣️ Chat Engine",
                            children = {
                                {
                                    type = "checkbox",
                                    id = "ai_chat_enabled",
                                    label = "🗨️ Enable Social Engine",
                                    description = "Allow the script to respond to nearby players with pre-set phrases.",
                                    props = { default = (values and values.ai_chat_enabled) or true }
                                },
                                {
                                    type = "checkbox",
                                    id = "sentimental_social",
                                    label = "🧠 Emotional Response Delay",
                                    description = "Adds a realistic random delay before responding to messages.",
                                    props = { default = (values and values.sentimental_social) or true }
                                }
                            }
                        },
                        {
                            type = "section",
                            label = "🗨️ Phrase Library",
                            description = "Enable or disable individual chat responses.",
                            children = {
                                { type = "checkbox", id = "phrase_q_triple",       label = "❓ ???",                    props = { default = true } },
                                { type = "checkbox", id = "phrase_lol",            label = "😂 lol",                   props = { default = true } },
                                { type = "checkbox", id = "phrase_hi",             label = "👋 hi",                    props = { default = true } },
                                { type = "checkbox", id = "phrase_hlo",            label = "👋 hlo",                   props = { default = true } },
                                { type = "checkbox", id = "phrase_hithey",         label = "👋 hi they",               props = { default = true } },
                                { type = "checkbox", id = "phrase_hello_excl",     label = "👋 hello!",                props = { default = true } },
                                { type = "checkbox", id = "phrase_umm_hi",         label = "👋 umm hi",                props = { default = true } },
                                { type = "checkbox", id = "phrase_ohhey",          label = "😲 oh hey",                props = { default = true } },
                                { type = "checkbox", id = "phrase_supman",         label = "🤝 sup man",               props = { default = true } },
                                { type = "checkbox", id = "phrase_morning",        label = "🌅 morning",               props = { default = true } },
                                { type = "checkbox", id = "phrase_talktome",       label = "🗣️ talk to me",           props = { default = true } },
                                { type = "checkbox", id = "phrase_yes",            label = "✅ yes",                   props = { default = true } },
                                { type = "checkbox", id = "phrase_hmmm",           label = "🤔 hmmm",                 props = { default = true } },
                                { type = "checkbox", id = "phrase_grill",          label = "⚒️ mining grills?",        props = { default = true } },
                                { type = "checkbox", id = "phrase_luck",           label = "🍀 gl on pet",             props = { default = true } },
                                { type = "checkbox", id = "phrase_golem_hope",     label = "🍀 golem soon",            props = { default = true } },
                                { type = "checkbox", id = "phrase_boring",         label = "😴 mining is boring",      props = { default = true } },
                                { type = "checkbox", id = "phrase_boredddd",       label = "😴 so boredddd",           props = { default = true } },
                                { type = "checkbox", id = "phrase_botted",         label = "🤖 you botted?",           props = { default = true } },
                                { type = "checkbox", id = "phrase_bot_lmao",       label = "🤖 bot lmao",             props = { default = true } },
                                { type = "checkbox", id = "phrase_r2d2",           label = "🦾 beep boop r2d2",        props = { default = true } },
                                { type = "checkbox", id = "phrase_efficiency",     label = "⚡ efficiency is key",     props = { default = true } },
                                { type = "checkbox", id = "phrase_music",          label = "🎶 jamming to music",      props = { default = true } },
                                { type = "checkbox", id = "phrase_world",          label = "🌍 world is laggy",        props = { default = true } },
                                { type = "checkbox", id = "phrase_packed",         label = "🌍 spot is packed",        props = { default = true } },
                                { type = "checkbox", id = "phrase_world_hop",      label = "🌍 gonna hop",             props = { default = true } },
                                { type = "checkbox", id = "phrase_again",          label = "🔃 again?",                props = { default = true } },
                                { type = "checkbox", id = "phrase_nopet",          label = "😿 still no pet",          props = { default = true } },
                                { type = "checkbox", id = "phrase_nopet_unlucky",  label = "😿 so unlucky",            props = { default = true } },
                                { type = "checkbox", id = "phrase_slow",           label = "🐌 xp is slow",            props = { default = true } },
                                { type = "checkbox", id = "phrase_nextlvl",        label = "📈 almost next lvl",       props = { default = true } },
                                { type = "checkbox", id = "phrase_kpop",           label = "🎤 any kpop fans?",        props = { default = true } },
                                { type = "checkbox", id = "phrase_discord",        label = "📱 checking discord",      props = { default = true } },
                                { type = "checkbox", id = "phrase_afk",            label = "☕ semi afk",              props = { default = true } },
                                { type = "checkbox", id = "phrase_fell_asleep",    label = "☕ fell asleep lol",        props = { default = true } },
                                { type = "checkbox", id = "phrase_iron_meta",      label = "⛓️ iron is the meta",     props = { default = true } },
                                { type = "checkbox", id = "phrase_hate_mining",    label = "💢 i hate mining",         props = { default = true } },
                                { type = "checkbox", id = "phrase_pain_lol",       label = "💢 the pain lol",          props = { default = true } },
                                { type = "checkbox", id = "phrase_almost_goal",    label = "🏁 almost at my goal",     props = { default = true } },
                                { type = "checkbox", id = "phrase_movie_rn",       label = "🎬 watching a movie",      props = { default = true } },
                                { type = "checkbox", id = "phrase_snacks",         label = "🍿 getting snacks",        props = { default = true } },
                                { type = "checkbox", id = "phrase_thanks_dude",    label = "🙏 thanks dude",           props = { default = true } },
                                { type = "checkbox", id = "phrase_nice_cape",      label = "🧥 nice cape",             props = { default = true } },
                                { type = "checkbox", id = "phrase_grind_real",     label = "🧗 grind is real",         props = { default = true } },
                                { type = "checkbox", id = "phrase_zalcano_soon",   label = "🏟️ zalcano soon",         props = { default = true } },
                                { type = "checkbox", id = "phrase_pickaxe_upgrade",label = "⛏️ pickaxe upgrade",      props = { default = true } },
                                { type = "checkbox", id = "phrase_work_click",     label = "🖱️ at work clicking",     props = { default = true } },
                                { type = "checkbox", id = "phrase_life_saver",     label = "🆘 life saver",            props = { default = true } },
                                { type = "checkbox", id = "phrase_crasher_idk",    label = "🥊 crasher idk",           props = { default = true } },
                                { type = "checkbox", id = "phrase_wtf_bot",        label = "🤨 wtf bot",               props = { default = true } },
                                { type = "checkbox", id = "phrase_robot_guess",    label = "🤨 robot guess?",          props = { default = true } },
                                { type = "checkbox", id = "phrase_fk_bots",        label = "🤬 hate bots",             props = { default = true } }
                            }
                        }
                    }
                },

                -- ═══════════════ TAB 6: SESSION ═══════════════
                {
                    type = "tab",
                    label = "⏱️ Session",
                    children = {
                        {
                            type = "section",
                            label = "⏱️ Session Control",
                            children = {
                                {
                                    type = "checkbox",
                                    id = "logout_timer_enabled",
                                    label = "⏲️ Auto-Logout Timer",
                                    description = "Automatically stop the script and log out after a set number of minutes.",
                                    props = { default = (values and values.logout_timer_enabled) or false }
                                },
                                {
                                    type = "number",
                                    id = "logout_timer_minutes",
                                    label = "⏳ Session Length (Minutes)",
                                    description = "How long to run before auto-logout. Recommended: 45-120.",
                                    visible = { field = "logout_timer_enabled", value = true },
                                    props = { min = 10, max = 480, step = 5, default = (values and values.logout_timer_minutes) or 60 }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
end

function M.get()
    return _G["options"] or {}
end

return M
