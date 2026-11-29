-- Vouchers de boutique et Subathon Deck.
local NW = VB_NEON_WHITE

-- Vouchers VagaBean : Gift Sub, Ko-fi Supply, NW Merchant et NW Tycoon, de gauche à droite.
SMODS.Atlas {
    key = 'vouchers',
    path = 'VBVouchers.png',
    px = 71,
    py = 95,
}

SMODS.Voucher {
    key = 'gift_sub',
    atlas = 'vouchers',
    pos = {x = 0, y = 0},
    cost = 10,
    config = {extra = 1},
    loc_txt = {
        name = 'Gift Sub',
        text = {
            '{C:attention}+#1#{} Booster Pack',
            'available in shop',
        },
    },
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra}}
    end,
    redeem = function(self, card)
        SMODS.change_booster_limit(self.config.extra)
    end,
}

SMODS.Voucher {
    key = 'kofi_supply',
    atlas = 'vouchers',
    pos = {x = 1, y = 0},
    cost = 10,
    requires = {'v_vb_gift_sub'},
    config = {extra = 1},
    loc_txt = {
        name = 'Ko-fi Supply',
        text = {
            'Choose {C:attention}+#1#{} card from',
            'every {C:attention}Booster Pack{}',
        },
    },
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra}}
    end,
    -- SMODS borne déjà le choix à la taille du paquet : jamais plus de choix que de cartes.
    redeem = function(self, card)
        G.GAME.modifiers.booster_choice_mod = (G.GAME.modifiers.booster_choice_mod or 0) + self.config.extra
    end,
}

SMODS.Voucher {
    key = 'nw_merchant',
    atlas = 'vouchers',
    pos = {x = 2, y = 0},
    cost = 10,
    -- Même taux que les Spectrales dans Ghost Deck (spectral_rate = 2).
    config = {extra = 2},
    loc_txt = {
        name = 'NW Merchant',
        text = {
            '{C:vbneonwhite}Neon White{} cards may',
            'appear in the shop',
        },
    },
    redeem = function(self, card)
        G.GAME[NW.rate_key] = self.config.extra
    end,
}

SMODS.Voucher {
    key = 'nw_tycoon',
    atlas = 'vouchers',
    pos = {x = 3, y = 0},
    cost = 10,
    requires = {'v_vb_nw_merchant'},
    loc_txt = {
        name = 'NW Tycoon',
        text = {
            '{C:vbneonwhite}Neon White{} cards created',
            'from now on have',
            '{C:attention}double{} uses',
        },
    },
    -- Lu par set_ability des cartes NW dans neon_white.lua pour les prochaines cartes.
    -- Déjà en boutique ou dans le paquet ouvert : doublées tout de suite. Celles déjà gardées ne bougent pas.
    redeem = function(self, card)
        G.GAME.vb_nw_tycoon = true
        for _, area in ipairs({G.shop_jokers, G.pack_cards}) do
            if area and not area.REMOVED and area.cards then
                for _, other in ipairs(area.cards) do NW.tycoon_double(other) end
            end
        end
    end,
}

-- Subathon Deck : peu de place au départ, le Joker VagaBean en rend à chaque Ante.
-- Art placeholder : dos du Challenge Deck vanilla.
SMODS.Back {
    key = 'subathon',
    pos = {x = 0, y = 4},
    config = {hand_size = -4, consumable_slot = -1},
    loc_txt = {
        name = 'Subathon Deck',
        text = {
            'Start with an {C:attention}Eternal{} {C:dark_edition}Negative{}',
            '{C:legendary}VAGABEAN{} and an {C:vbneonwhite}Elevate{},',
            '{C:attention}#1#{} hand size and',
            '{C:attention}#2#{} consumable slot',
        },
    },
    loc_vars = function(self, info_queue, back)
        local base = get_starting_params()
        return {vars = {base.hand_size + self.config.hand_size, base.consumable_slots + self.config.consumable_slot}}
    end,
    -- Comme les consommables des decks vanilla : créés par un événement, une fois les zones prêtes.
    apply = function(self, back)
        G.E_MANAGER:add_event(Event({func = function()
            SMODS.add_card {key = 'j_vb_vagabean', edition = 'e_negative', stickers = {'eternal'}, force_stickers = true}
            SMODS.add_card {key = 'c_vb_elevate'}
            return true
        end}))
    end,
}
