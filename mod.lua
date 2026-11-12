-- VagaBeanMod First Attempt, NOAI.

SMODS.Atlas {
key = 'vagabean_atlas',
path = 'AtlasVB.png',
px = 71,
py = 95,
}

SMODS.current_mod.vb_debt_options = {
    overdue_rent_cost = 8,
}
assert(SMODS.load_file('debt_jokers.lua'))()

-- Les Jokers liés au deck et aux cartes gardées sont regroupés ici.
assert(SMODS.load_file('hand_size_jokers.lua'))()

-- Cartes Neon White (consommables à usages multiples).
assert(SMODS.load_file('neon_white.lua'))()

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




