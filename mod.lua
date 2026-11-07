-- VagaBeanMod First Attempt, NOAI.

SMODS.Atlas {
key = 'vagabean_atlas',
path = 'AtlasVB.png',
px = 71,
py = 95,
}

-- Joker à l'inverse de errosion, qui s'actualise comme hollograme en checkant quand une carte est ajouter ou retiré
-- du deck. Un peu le cousin rater de DNA, peux aider en high stake.
SMODS.Joker{
    key = "rna",
    pos = {x=5 , y=10},
    loc_txt = {
        name = "RNA",
        text = {
            "{C:mult}+2{} Mult for each card add to the deck",
            "{C:inactive}(Currently {C:mult}+#1#{C:inactive} Mult)"
        }
    },
    rarity = 1,
    cost = 5,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = { extra = { mult = 0 } },
    loc_vars = function(self, info_queue, card)
        local added = 0
        if G.playing_cards and G.GAME and G.GAME.starting_deck_size then
            added = math.max(0, #G.playing_cards - G.GAME.starting_deck_size)
        end
        card.ability.extra.mult = added * 2
        return { vars = { card.ability.extra.mult } }
    end,
    calculate = function(self, card, context)
        if context.playing_card_added and not context.blueprint and context.cards then
            local added = math.max(0, #G.playing_cards - G.GAME.starting_deck_size)
            local old_mult = card.ability.extra.mult
            card.ability.extra.mult = added * 2

            if card.ability.extra.mult ~= old_mult then
                return {
                    message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}},
                    colour = G.C.MULT
                }
            end
        end
        -- Scoring part
        if context.joker_main then
            return {
                mult = card.ability.extra.mult
            }
        end
    end
}

-- Chips joker, basé sur le nombre de carte tenu dans la main, récompense le fait d'avoir a big hand size.
-- Basé sur Blue joker pour le code, 4 fingers pour l'artwork

SMODS.Joker{
    key = "hand_size_chips",
    pos = {x=6 , y=6},
    loc_txt = {
        name = "Big Hand",
        text = {
            "Each card held in hand",
            "gives its Chip value"
        }
    },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        -- Looping the cards held in hand damn
        if context.cardarea == G.hand and context.individual and not context.end_of_round then
            local other = context.other_card
            if other and other.ability and not other.debuff then
                -- Carte value
                local chips = other.base.nominal or 0

                -- Stone Card (remplace la valeur de base)
                if other.ability.name == 'Stone Card' then
                    chips = 50
                elseif other.ability.name == 'Bonus' then
                    chips = chips + 30
                end

                -- Bonus d’édition (Foil)
                if other.edition and other.edition.foil then
                    chips = chips + 50
                end

                -- Bonus permanents (Hiker, etc.)
                if other.ability.perma_bonus then
                    chips = chips + other.ability.perma_bonus
                end

                if chips > 0 then
                    return {
                        chips = chips,
                        card = other,
                        juice_card = card
                    }
                end
            end
        end
    end
}




-- Like Bootsraps or bull, but reversed and stronger , référence direct à Vagabon, ou le play est de rester pauvre
-- pour une contrepartie intéressante, ici pas de tarot generation, mais du scoring brute.
SMODS.Joker{
    key = "debt_xmult",
    pos = {x=1 , y=10},
    loc_txt = {
        name = "The Bailiff",
        text = {
            "{X:mult,C:white}X0.25{} Mult for each {C:money}${} in dept",
            "{C:inactive}(Currently {X:mult,C:white}X#1#{C:inactive} Mult)"
        }
    },
    rarity = 3,
    cost = 8,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = { extra = { xmult = 1 } },
    loc_vars = function(self, info_queue, card)
        local debt = math.max(0, -G.GAME.dollars) -- 35min to discover that I can just do "-G"
        card.ability.extra.xmult = 1 + (debt * 0.25)
        return { vars = { card.ability.extra.xmult } }
    end,
    calculate = function(self, card, context)
        if context.joker_main then
            local debt = math.max(0, -G.GAME.dollars)  -- negativ mhuney
            card.ability.extra.xmult = 1 + (debt * 0.25)
            return {
                x_mult = card.ability.extra.xmult
            }
        end
    end
}

-- Just me. I think I'll add 2 legendaries, one for VagaBean with like a coinjoind art style, still don't know
-- his purpose, and this one for me. Most of my personnality is based on giving, that explain my nickname, so
-- the idea of made the "Jesus joker" an economic or generative joker is appropriate.

-- It might change but for now : Legendary that gives money when you do a basic repetitive action, I want it 
-- to be as exhaustive then campfire.
SMODS.Joker{
    key = "jesus",
    pos = {x=7 , y=8},
    loc_txt = {
        name = "Jesus",
        text = {
            "Earn {C:money}$3{} per consumable used",
        }
    },
    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context)
        if context.using_consumeable then
            ease_dollars(3)
            return {
                message = "+$3",
                colour = G.C.MONEY
            }
        end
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
            'After each {C:attention}Ante{} passed,',
            'gain {C:attention}+#1#{} Hand Size',
            'and {C:attention}+#2#{} consumable slots',
            '{C:inactive}(Now that\'s, the true power of friendship){}',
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


