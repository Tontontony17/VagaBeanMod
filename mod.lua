-- VagaBeanMod First Attempt, NOAI.

SMODS.Atlas {
key = 'vagabean_atlas',
path = 'AtlasVB.png',
px = 71,
py = 95,
}

-- Icône du mod dans le menu Mods : tête flottante du Joker VagaBean.
SMODS.Atlas {
    key = 'modicon',
    path = 'modicon.png',
    px = 34,
    py = 34,
}

-- Onglet Credits du menu du mod (déclaré plus bas dans extra_tabs, après Tuto NW).
local function credits_tab()
    local lines = {
        'Thanks to Inokori for the art of',
        '"Greenish Pea", "White Jokester",',
        '"Big Hand", "Waiting Room",',
        '"Packed Lunch" & "Loose Thread" :).',
    }
    local rows = {}
    for _, line in ipairs(lines) do
        rows[#rows + 1] = {n = G.UIT.R, config = {align = 'cm', padding = 0.05}, nodes = {
            {n = G.UIT.T, config = {text = line, scale = 0.45, colour = G.C.UI.TEXT_LIGHT, shadow = true}},
        }}
    end
    return {n = G.UIT.ROOT, config = {
        emboss = 0.05, minh = 6, r = 0.1, minw = 6, align = 'cm', padding = 0.2, colour = G.C.BLACK,
    }, nodes = rows}
end

-- Onglet Tuto NW : 2 pages pour présenter les cartes Neon White, avec les vraies cartes du mod.
-- Découpe d'un texte en lignes d'au plus width caractères, mot par mot.
local function wrap_text(text, width)
    local lines, line = {}, ''
    for word in text:gmatch('%S+') do
        if line ~= '' and #line + 1 + #word > width then
            lines[#lines + 1] = line
            line = word
        else
            line = line == '' and word or (line .. ' ' .. word)
        end
    end
    if line ~= '' then lines[#lines + 1] = line end
    return lines
end

-- Cadre de description façon infobulle : fond blanc, texte sombre.
local function tuto_box(text)
    local rows = {}
    for _, line in ipairs(wrap_text(text, 42)) do
        rows[#rows + 1] = {n = G.UIT.R, config = {align = 'cm', padding = 0.02}, nodes = {
            {n = G.UIT.T, config = {text = line, scale = 0.36, colour = G.C.UI.TEXT_DARK}},
        }}
    end
    return {n = G.UIT.R, config = {align = 'cm', padding = 0.08}, nodes = {
        {n = G.UIT.C, config = {align = 'cm', padding = 0.05, r = 0.12, colour = lighten(G.C.JOKER_GREY, 0.5), emboss = 0.05}, nodes = {
            {n = G.UIT.C, config = {align = 'cm', padding = 0.12, r = 0.1, minw = 7, colour = G.C.WHITE}, nodes = rows},
        }},
    }}
end

-- Vraie carte du mod, affichée seule dans une zone sans sélection (pas de boutons actifs).
local function tuto_card(key, scale)
    local center = G.P_CENTERS[key]
    local w, h = G.CARD_W * scale, G.CARD_H * scale
    local area = CardArea(G.ROOM.T.x + 0.2 * G.ROOM.T.w / 2, G.ROOM.T.h, w * 1.1, h,
        {card_limit = 1, type = 'title', highlight_limit = 0, collection = true})
    if center then
        local card = Card(area.T.x + area.T.w / 2, area.T.y, w, h, nil, center,
            {bypass_discovery_center = true, bypass_discovery_ui = true})
        area:emplace(card)
    end
    return {n = G.UIT.R, config = {align = 'cm', padding = 0.05, no_fill = true}, nodes = {
        {n = G.UIT.O, config = {object = area}},
    }}
end

-- Boutons Discard et Use dessinés à côté d'Elevate, comme sur une carte sélectionnée ; purement visuels.
local function tuto_mock_buttons()
    return {n = G.UIT.C, config = {align = 'cl', padding = 0.15}, nodes = {
        {n = G.UIT.R, config = {align = 'cl'}, nodes = {
            {n = G.UIT.C, config = {align = 'cr', padding = 0.1, r = 0.08, minw = 1.25, shadow = true, colour = G.C.GREEN}, nodes = {
                {n = G.UIT.B, config = {w = 0.1, h = 0.6}},
                {n = G.UIT.C, config = {align = 'cm'}, nodes = {
                    {n = G.UIT.T, config = {text = 'Discard', colour = G.C.UI.TEXT_LIGHT, scale = 0.4, shadow = true}},
                }},
            }},
        }},
        {n = G.UIT.R, config = {align = 'cl'}, nodes = {
            {n = G.UIT.C, config = {align = 'cr', padding = 0.1, r = 0.08, minw = 1.25, minh = 1, shadow = true, colour = G.C.RED}, nodes = {
                {n = G.UIT.B, config = {w = 0.1, h = 0.6}},
                {n = G.UIT.T, config = {text = localize('b_use'), colour = G.C.UI.TEXT_LIGHT, scale = 0.55, shadow = true}},
            }},
        }},
    }}
end

local tuto_texts = {
    {
        "Neon White cards can't be sold for money or gain sell value. Instead, they have a chance to trigger an effect. Each time the same card is used, this chance goes down by one step if it's a bonus effect (1 in 3 becomes 1 in 4), and up by one step if it's a negative effect.",
        'Neon White cards have multiple uses. Uses are stackable, and their order depends on the position of your NW cards in your consumable slots.',
    },
    {
        'Some content is made for Multiplayer only: those cards will never show up in singleplayer.',
        "Jesus's Asteroid debuffs a random poker hand of your opponent on each use. This Spectral card won't work if 12 or more hands are already debuffed.",
    },
}

-- Contenu d'une page : cartes à gauche, deux cadres à droite. Taille fixe pour que les deux pages se remplacent sans décalage.
local function tuto_page(page)
    local left
    if page == 1 then
        left = {n = G.UIT.C, config = {align = 'cm', minw = 4}, nodes = {
            {n = G.UIT.C, config = {align = 'cm'}, nodes = {tuto_card('c_vb_elevate', 1)}},
            tuto_mock_buttons(),
        }}
    else
        left = {n = G.UIT.C, config = {align = 'cm', minw = 4}, nodes = {
            tuto_card('c_vb_fireball', 0.72),
            tuto_card('c_vb_jesus_asteroid', 0.72),
        }}
    end
    local texts = tuto_texts[page]
    return {n = G.UIT.ROOT, config = {align = 'cm', colour = G.C.CLEAR, minw = 12, minh = 4.6}, nodes = {
        left,
        {n = G.UIT.C, config = {align = 'cm', padding = 0.1}, nodes = {tuto_box(texts[1]), tuto_box(texts[2])}},
    }}
end

G.FUNCS.vb_tuto_nw_page = function(args)
    local holder = G.OVERLAY_MENU and G.OVERLAY_MENU:get_UIE_by_ID('vb_tuto_nw_page')
    if not (holder and args and args.cycle_config) then return end
    if holder.config.object then holder.config.object:remove() end
    holder.config.object = UIBox {
        definition = tuto_page(args.cycle_config.current_option),
        config = {offset = {x = 0, y = 0}, align = 'cm', parent = holder},
    }
end

local function tuto_tab()
    return {n = G.UIT.ROOT, config = {
        emboss = 0.05, minh = 6, r = 0.1, minw = 6, align = 'cm', padding = 0.2, colour = G.C.BLACK,
    }, nodes = {
        {n = G.UIT.R, config = {align = 'cm'}, nodes = {
            {n = G.UIT.O, config = {id = 'vb_tuto_nw_page', object = UIBox {
                definition = tuto_page(1), config = {offset = {x = 0, y = 0}, align = 'cm'},
            }}},
        }},
        {n = G.UIT.R, config = {align = 'cm'}, nodes = {
            create_option_cycle({
                options = {localize('k_page') .. ' 1/2', localize('k_page') .. ' 2/2'},
                w = 4.5, cycle_shoulders = true, opt_callback = 'vb_tuto_nw_page',
                focus_args = {snap_to = true, nav = 'wide'}, current_option = 1, colour = G.C.RED, no_pips = true,
            }),
        }},
    }}
end

-- Ordre des onglets : SMODS place Additions juste après la description, puis les onglets en plus.
-- Credits passe donc ici, après Tuto NW : VagaBean Mod, Additions, Tuto NW, Credits.
SMODS.current_mod.extra_tabs = function()
    return {
        {label = 'Tuto NW', tab_definition_function = tuto_tab},
        {label = localize('b_credits'), tab_definition_function = credits_tab},
    }
end

SMODS.current_mod.vb_debt_options = {
    overdue_rent_cost = 8,
}
assert(SMODS.load_file('debt_jokers.lua'))()

-- Les Jokers liés au deck et aux cartes gardées sont regroupés ici.
assert(SMODS.load_file('hand_size_jokers.lua'))()

-- Cartes Neon White (consommables à usages multiples).
local NW = assert(SMODS.load_file('neon_white.lua'))()

-- Vouchers de boutique et Subathon Deck.
assert(SMODS.load_file('vouchers_decks.lua'))()

-- Just me. I think I'll add 2 legendaries, one for VagaBean with like a coinjoind art style, still don't know
-- his purpose, and this one for me. Most of my personnality is based on giving, that explain my nickname, so
-- the idea of made the "Jesus joker" an economic or generative joker is appropriate.

-- TurtleBond (ex-Jesus, même clé et même sprite) : Légendaire du multi, il fait payer l'adversaire.
-- Chaque exemplaire garde son compteur : vendu ou détruit avant l'envoi, le compteur part avec lui.
SMODS.Joker{
    key = "jesus",
    atlas = 'vagabean_atlas',
    pos = {x = 7, y = 8},
    soul_pos = {x = 7, y = 9},
    loc_txt = {
        name = "TurtleBond",
        text = {
            "At the start of the",
            "next {C:attention}PvP Blind{},",
            "your opponent loses",
            "{C:money}$1{} per {C:attention}consumable{}",
            "you used",
            "{C:inactive}(Neon White cards",
            "{C:inactive}count once){}",
            "{C:inactive}(Currently {C:money}$#1#{C:inactive}){}",
        }
    },
    rarity = 4,
    cost = 20,
    config = {extra = {count = 0}},
    -- Une copie Blueprint/Brainstorm ajoute +1 au compteur du TurtleBond copié : un seul compteur, un seul total.
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    in_pool = function(self, args) return NW.is_multiplayer() end,
    loc_vars = function(self, info_queue, card)
        local extra = card.ability.extra
        return {vars = {type(extra) == 'table' and extra.count or 0}}
    end,
    calculate = function(self, card, context)
        local used = context.using_consumeable and NW.counts_for_turtlebond(context.consumeable)
        if not used and not context.vb_nw_spent then return end
        -- card est toujours le TurtleBond copié, même via une copie ; vieille sauvegarde de Jesus : pas encore de compteur.
        if type(card.ability.extra) ~= 'table' then card.ability.extra = {count = 0} end
        card.ability.extra.count = (card.ability.extra.count or 0) + 1
        return {message = '+' .. localize('$') .. '1', colour = G.C.MONEY}
    end
}


SMODS.Joker {
    key = 'vagabean',
    atlas = 'vagabean_atlas',
    pos = { x = 2, y = 8 },
    soul_pos = { x = 2, y = 9 },  -- Floating head
    loc_txt = {
        name = 'VAGABEAN',
        text = {
            'After each {C:attention}Ante{}',
            'passed, gain {C:attention}+#1#{}',
            'hand size and {C:attention}+#2#{}',
            'consumable slots',
            '{C:inactive}(Now that\'s the true',
            '{C:inactive}power of friendship){}',
        },
    },
    rarity = 4,
    cost = 20,
    unlocked = true,
    blueprint_compat = false,
    config = {
        extra = { hand_size = 2, consumable_slots = 1 },
    },
    loc_vars = function(self, info_queue, card)
        local extra = card.ability.extra
        return { vars = { extra.hand_size, extra.consumable_slots } }
    end,
    calculate = function(self, card, context)
        local delta = context.ante_change
        if not context.main_eval
            or context.blueprint
            or context.retrigger_joker
            or type(delta) ~= 'number'
            or delta <= 0
        then
            return
        end

        local extra = card.ability.extra
        G.hand:change_size(extra.hand_size * delta)
        G.consumeables:change_size(extra.consumable_slots * delta)

        return {
            message = 'Permanent !',
            colour = G.C.FILTER,
            no_retrigger = true,
        }
    end,
}




