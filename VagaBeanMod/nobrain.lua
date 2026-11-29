SMODS.Joker{
    key = "rna",
    loc_txt = {
        name = "RNA",
        text = {
            "{C:mult}+2{} Mult for each",
            "card add to the deck",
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
        return { vars = { card.ability.extra.mult } }
    end,
    calculate = function(self, card, context)
        -- Hologram code mixé avec Errosion code
        if context.playing_card_added and not context.blueprint then
                    local added = #G.playing_cards - G.GAME.starting_deck_size
                    if added < 0 then added = 0 end
                    card.ability.extra.mult = added * 2
                    return {
                        message = localize{type = 'variable', key = 'a_mult', vars = {card.ability.extra.mult}},
                        colour = G.C.MULT
                    }
                end

        -- MAJ pour checker à chaque modif de deck en plus de chaque main joué
        if context.joker_main then
                    return {
                        mult = card.ability.extra.mult
                    }
                end
    end
}



-- 2.

SMODS.Joker{
    key = "hand_size_chips",
    loc_txt = {
        name = "Big Hand",
        text = {
            "{C:chips}+10{} for each card held in hand",
            "{C:inactive}(Actuellement {C:chips}+#1#{C:inactive} Chips)"
        }
    },
    rarity = 2,
    cost = 6,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = { extra = { chips = 0 } },
    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.chips } }
    end,
    calculate = function(self, card, context)
        if context.joker_main then
            local hand_size = #G.hand.cards
            card.ability.extra.chips = hand_size * 10
            return {
                chips = card.ability.extra.chips
            }
        end
    end
}