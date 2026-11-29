-- Jokers du deck, de la taille de main et des cartes gardées.
-- Les images viennent de l'atlas du mod (préfixe ajouté par SMODS).
local M = {}
VB_HAND_SIZE_021 = M

local function owned(card)
    return card and card.added_to_deck and not card.REMOVED and not card.removed and not card.getting_sliced
end

local function in_hand(target)
    for _, other in ipairs(G.hand.cards) do
        if other == target then return true end
    end
    return false
end

-- playing_card change après une destruction ; sort_id reste sauvegardé et
-- propre à la carte physique, même si Death copie ses propriétés.
local function waiting_target(extra)
    if not extra.vb_waiting_sort_id then return end
    for _, other in ipairs(G.playing_cards) do
        if other.sort_id == extra.vb_waiting_sort_id then return other end
    end
end

local function clear_waiting(extra, reveal_own)
    local target = waiting_target(extra)
    if target then
        if reveal_own and extra.turned_by_room and in_hand(target) and target.facing == 'back' then
            target:flip()
        end
    end
    extra.vb_waiting_sort_id = nil
    extra.turned_by_room = nil
end

local function waiting_reserved(target)
    for _, joker in ipairs(G.jokers.cards) do
        local extra = joker.ability.extra
        if type(extra) == 'table' and extra.vb_waiting_sort_id == target.sort_id then return true end
    end
    return false
end

-- Compte les rangs du deck ; les cartes de Pierre n'ont pas de rang.
local function rna_counts()
    local counts, best = {}, 0
    for _, other in ipairs(G.playing_cards or {}) do
        local rank = other.base and other.base.value
        if rank and not SMODS.has_no_rank(other) then
            counts[rank] = (counts[rank] or 0) + 1
            best = math.max(best, counts[rank])
        end
    end
    return counts, best
end

-- La cible reste tant qu'elle fait partie des maximums ; sinon tirage parmi les ex aequo.
local function rna_update(card)
    local extra = card.ability.extra
    local counts, best = rna_counts()
    if best <= 4 then extra.rank = nil; extra.mult = 0; return 0 end
    if counts[extra.rank or ''] ~= best then
        local tied = {}
        for rank, n in pairs(counts) do
            if n == best then tied[#tied + 1] = rank end
        end
        table.sort(tied)
        extra.rank = pseudorandom_element(tied, pseudoseed('vb_rna'))
    end
    extra.mult = 3 * (best - 4)
    return extra.mult
end

-- Le getter du jeu inclut les bonus de l'amélioration et les bonus permanents.
-- Foil reste ajouté séparément, comme dans le Big Hand d'origine.
local function held_chips(other)
    if not other or other.debuff then return 0 end
    local chips = other:get_chip_bonus()
    if other.edition and other.edition.foil then
        chips = chips + (other.edition.chips or 50)
    end
    return chips
end

-- Appelé au même endroit que le drapeau vb_turtle_expired (patchs Lovely).
-- unlock_card ignore déjà les runs seedées et les défis, comme en vanilla.
function M.unlock_bean()
    local center = G.P_CENTERS.j_vb_magical_bean
    if center and center.unlocked == false then unlock_card(center) end
end

-- Une hausse gagnée par Magical Bean ne doit pas piocher immédiatement.
local function quiet_hand_gain(amount)
    local limits = G.hand.config.card_limits
    if limits then
        limits.old_slots = math.min(limits.old_slots or limits.total_slots or 0, limits.total_slots or 0)
    end
    G.hand:change_size(amount)
    if limits then
        limits.old_slots = (limits.base or 0) + (limits.mod or 0) + (limits.extra_slots or 0)
    end
end

SMODS.Joker {
    key = 'rna', atlas = 'vagabean_atlas', pos = {x = 6, y = 0}, rarity = 1, cost = 5,
    blueprint_compat = true, eternal_compat = true, perishable_compat = true,
    config = {extra = {mult = 0}},
    loc_txt = {name = 'RNA', text = {
        '{C:mult}+3{} Mult for each',
        'copy above {C:attention}4{} of the',
        'most common rank in',
        'your deck',
        '{C:inactive}(Rank: {C:attention}#1#{C:inactive},',
        '{C:inactive}currently {C:mult}+#2#{C:inactive} Mult)'
    }},
    loc_vars = function(self, info_queue, card)
        -- Lecture seule : aucun tirage ici, valeurs sauvegardées par le dernier calcul.
        local extra = card.ability.extra
        local rank = extra.rank and localize(extra.rank, 'ranks') or 'None'
        return {vars = {rank, extra.mult or 0}}
    end,
    calculate = function(self, card, context)
        -- Le Mult ne dépend que du maximum ; seule la carte d'origine choisit la cible.
        local own = not context.blueprint and not context.retrigger_joker
        if own and (context.playing_card_added or context.setting_blind
            or (context.end_of_round and context.main_eval)) then
            rna_update(card)
        end
        if context.joker_main then
            local _, best = rna_counts()
            if own then rna_update(card) end
            if best > 4 then return {mult = 3 * (best - 4)} end
        end
    end,
    add_to_deck = function(self, card, from_debuff)
        if G.playing_cards then rna_update(card) end
    end,
}

SMODS.Joker {
    key = 'hand_size_chips', atlas = 'vagabean_atlas', pos = {x = 4, y = 0}, rarity = 1, cost = 4,
    blueprint_compat = true, eternal_compat = true, perishable_compat = true,
    loc_txt = {name = 'Big Hand', text = {
        'Each card held in',
        'hand gives {C:chips}+Chips{}',
        'equal to {C:attention}twice{} its',
        'Chip value'
    }},
    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.hand and not context.end_of_round then
            local chips = 2 * held_chips(context.other_card)
            if chips > 0 then return {chips = chips, card = context.other_card, juice_card = card} end
        end
    end,
}

SMODS.Joker {
    key = 'magical_bean', atlas = 'vagabean_atlas', pos = {x = 7, y = 0}, rarity = 3, cost = 9,
    blueprint_compat = false, eternal_compat = true, perishable_compat = true,
    yes_pool_flag = 'vb_turtle_expired', unlocked = false,
    config = {extra = {eaten = 0, hand_size = 0}},
    loc_txt = {name = 'Magical Bean', text = {
        'After each draw to',
        'hand, destroys {C:attention}1{}',
        'random held card',
        'Gains {C:attention}+1{} hand size',
        'for every {C:attention}6{} cards',
        'it destroys',
        'Hand size gained is',
        '{C:attention}permanent{}',
        '{C:inactive}(#1#/6 eaten,',
        '{C:inactive}+#2# hand size)'
    }, unlock = {'Eat a {C:attention}Bean{} to', 'unlock this Joker'}},
    loc_vars = function(self, info_queue, card)
        return {vars = {card.ability.extra.eaten, card.ability.extra.hand_size}}
    end,
    in_pool = function(self)
        return G.GAME.pool_flags.vb_turtle_expired == true
    end,
    calculate = function(self, card, context)
        if context.hand_drawn and G.STATE == G.STATES.DRAW_TO_HAND
            and not context.blueprint and not context.retrigger_joker then
            -- Attend le passage à SELECTING_HAND : aucun refill récursif.
            G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function()
                if not owned(card) or card.debuff or G.STATE ~= G.STATES.SELECTING_HAND then return true end
                local choices = {}
                for _, other in ipairs(G.hand.cards) do
                    if not other.getting_sliced and not other.REMOVED and not other.removed then choices[#choices + 1] = other end
                end
                if #choices == 0 then return true end
                local victim = pseudorandom_element(choices, pseudoseed('vb_magical_bean'))
                local destroyed = SMODS.destroy_cards({victim}, {immediate = true}) or {}
                if #destroyed == 0 then return true end
                -- Le compteur attend le retrait réel, pas la seule tentative.
                G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.8, func = function()
                    local gone = victim.removed or victim.REMOVED
                    if not gone then
                        gone = true
                        for _, other in ipairs(G.playing_cards) do
                            if other == victim then gone = false; break end
                        end
                    end
                    if gone and owned(card) then
                        local extra = card.ability.extra
                        extra.eaten = extra.eaten + 1
                        if extra.eaten >= 6 then
                            extra.eaten = extra.eaten - 6
                            extra.hand_size = extra.hand_size + 1
                            quiet_hand_gain(1)
                            card_eval_status_text(card, 'extra', nil, nil, nil,
                                {message = '+1 Hand Size', colour = G.C.FILTER})
                        end
                    end
                    return true
                end}))
                return true
            end}))
        end
    end,
}

SMODS.Joker {
    key = 'paper_kingdom', atlas = 'vagabean_atlas', pos = {x = 0, y = 0}, rarity = 2, cost = 7,
    blueprint_compat = true, eternal_compat = true, perishable_compat = true,
    loc_txt = {name = 'Paper Kingdom', text = {
        '{C:attention}Stone Cards{} held in',
        'hand at end of round',
        'permanently gain',
        '{X:chips,C:white}X1.5{} their Chip value'
    }},
    calculate = function(self, card, context)
        -- Ce contexte individuel est rejoué par Mime et les Sceaux rouges.
        local other = context.other_card
        if context.end_of_round and context.individual and context.cardarea == G.hand
            and other and not other.debuff and SMODS.has_enhancement(other, 'm_stone') then
            local actuel = other:get_chip_bonus()
            local gain = math.floor(actuel * 1.5 + 0.5) - actuel
            other.ability.perma_bonus = (other.ability.perma_bonus or 0) + gain
            card:juice_up(0.5, 0.5)
            return {message = localize('k_upgrade_ex'), colour = G.C.CHIPS, card = other}
        end
    end,
}

SMODS.Joker {
    key = 'waiting_room', atlas = 'vagabean_atlas', pos = {x = 1, y = 0}, rarity = 2, cost = 6,
    blueprint_compat = false, eternal_compat = true, perishable_compat = true,
    config = {extra = {}},
    loc_txt = {name = 'Waiting Room', text = {
        'With {C:attention}7{} or fewer max',
        'hand size, hides a',
        'random unsealed card',
        'at round start',
        'If still held when the',
        'Blind is defeated,',
        'reveals it and adds',
        'a random {C:attention}Seal{}'
    }},
    remove_from_deck = function(self, card, from_debuff)
        clear_waiting(card.ability.extra, true)
    end,
    calculate = function(self, card, context)
        if context.blueprint or context.retrigger_joker then return end
        local extra = card.ability.extra
        if context.setting_blind then clear_waiting(extra, true) end
        if context.first_hand_drawn then
            local limits = G.hand.config.card_limits
            local maximum = limits and limits.total_slots or G.hand.config.card_limit
            -- Seuil d'activation : 7 cartes de taille de main maximum ou moins.
            if maximum <= 7 then
                G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.1, func = function()
                    if not owned(card) or card.debuff then return true end
                    local choices = {}
                    for _, other in ipairs(G.hand.cards) do
                        if not other.seal and not other.getting_sliced and not waiting_reserved(other) then
                            choices[#choices + 1] = other
                        end
                    end
                    if #choices > 0 then
                        local chosen = pseudorandom_element(choices, pseudoseed('vb_waiting_room'))
                        extra.vb_waiting_sort_id = chosen.sort_id
                        extra.turned_by_room = chosen.facing == 'front'
                        if extra.turned_by_room then chosen:flip() end
                    end
                    return true
                end}))
            end
        end
        -- Quitter la main annule l'attente ; les déplacements natifs gèrent le verso.
        if context.pre_discard or context.before or context.hand_drawn then
            local target = waiting_target(extra)
            if not target or not in_hand(target) then
                clear_waiting(extra, false)
            elseif context.pre_discard then
                for _, other in ipairs(context.full_hand or {}) do
                    if other == target then clear_waiting(extra, false); break end
                end
            end
        end
        if context.end_of_round and not context.individual and not context.repetition then
            local target = waiting_target(extra)
            local held = target and in_hand(target)
            clear_waiting(extra, context.game_over)
            if held and not context.game_over then
                if target.facing == 'back' then target:flip() end
                -- Même répartition des quatre Sceaux que Certificate.
                local seals = {'Purple', 'Gold', 'Blue', 'Red'}
                target:set_seal(pseudorandom_element(seals, pseudoseed('vb_waiting_seal')), true)
                return {message = 'Sealed!', colour = G.C.FILTER, card = target}
            end
            -- En cas d'échec, ne retourne pas les cartes cachées par un Boss.
        end
    end,
}

SMODS.Joker {
    key = 'packed_lunch', atlas = 'vagabean_atlas', pos = {x = 5, y = 0}, rarity = 1, cost = 5,
    blueprint_compat = true, eternal_compat = true, perishable_compat = true,
    loc_txt = {name = 'Packed Lunch', text = {
        'If no cards are held',
        'during scoring, fills',
        'empty consumable slots',
        'with random {C:tarot}Tarot{}',
        'or {C:planet}Planet{} cards'
    }},
    calculate = function(self, card, context)
        -- The Hook a déjà défaussé ses cartes avant joker_main ; pas encore de refill.
        if context.joker_main and #G.hand.cards == 0 then
            local free = math.max(0, math.floor(G.consumeables.config.card_limit
                - #G.consumeables.cards - (G.GAME.consumeable_buffer or 0)))
            if free > 0 then
                G.GAME.consumeable_buffer = (G.GAME.consumeable_buffer or 0) + free
                G.E_MANAGER:add_event(Event({trigger = 'before', delay = 0, func = function()
                    for i = 1, free do
                        -- Libère seulement notre réservation, même si un autre effet a réservé.
                        G.GAME.consumeable_buffer = math.max(0, (G.GAME.consumeable_buffer or 0) - 1)
                        if #G.consumeables.cards < G.consumeables.config.card_limit then
                            -- Pool natif Tarot + Planète, sans Spectrales.
                            local snack = create_card('Tarot_Planet', G.consumeables, nil, nil, nil, nil, nil, 'vb_lunch')
                            snack:add_to_deck()
                            G.consumeables:emplace(snack)
                        end
                    end
                    return true
                end}))
                return {message = '+' .. free, colour = G.C.PURPLE}
            end
        end
    end,
}

-- Raccord étroit après le calcul natif du nombre à piocher, Serpent compris.
-- On ne remplace ni les déplacements de cartes, ni les événements de pioche.
function M.adjust_draw(hand_space, cards_to_draw)
    local count = G.GAME.vb_loose_thread_draw or 0
    if count > 0 and G.GAME.facing_blind and G.STATE == G.STATES.DRAW_TO_HAND then
        G.GAME.vb_loose_thread_draw = nil
        local serpent = G.GAME.blind.name == 'The Serpent' and not G.GAME.blind.disabled
            and (G.GAME.current_round.hands_played > 0 or G.GAME.current_round.discards_used > 0)
        local target = math.min(#G.deck.cards, math.max(hand_space, (serpent and 3 or 1) + count))
        if target > hand_space then
            cards_to_draw = cards_to_draw or {}
            local selected = {}
            for _, other in ipairs(cards_to_draw) do selected[other] = true end
            for i = #G.deck.cards, 1, -1 do
                if #cards_to_draw >= target then break end
                local other = G.deck.cards[i]
                if not selected[other] then
                    cards_to_draw[#cards_to_draw + 1] = other
                    selected[other] = true
                end
            end
        end
        hand_space = target
    end
    return hand_space, cards_to_draw
end

SMODS.Joker {
    key = 'loose_thread', atlas = 'vagabean_atlas', pos = {x = 3, y = 0}, rarity = 1, cost = 4,
    blueprint_compat = false, eternal_compat = true, perishable_compat = true,
    loc_txt = {name = 'Loose Thread', text = {
        'When discarding',
        'exactly {C:attention}1{} card, draw',
        '{C:attention}1{} extra card, even',
        'above hand size',
        '{C:inactive}(Draws 2 normally,',
        '{C:inactive}4 with The Serpent)'
    }},
    calculate = function(self, card, context)
        if context.blueprint or context.retrigger_joker then return end
        if context.setting_blind or (context.end_of_round and not context.individual and not context.repetition) then
            G.GAME.vb_loose_thread_draw = nil
        end
        if context.pre_discard and not context.hook and #(context.full_hand or {}) == 1 then
            G.GAME.vb_loose_thread_draw = (G.GAME.vb_loose_thread_draw or 0) + 1
        end
    end,
}

-- Même pincement que Gros Michel ; effet seulement si la destruction a lieu.
-- Le drapeau spent bloque un second effet pour la même carte.
local function kamikaze_boom(c)
    if not SMODS.pinch_and_remove(c) then return false end
    c.ability.extra.spent = true
    G.jokers:change_size(1)
    return true
end

-- Sélection d'un Kamikaze possédé, quelle que soit son origine : la carte s'autodétruit et l'emplacement est perdu.
local function kamikaze_misfire(c)
    if not SMODS.pinch_and_remove(c) then return false end
    G.jokers:change_size(-1)
    return true
end

local function is_kamikaze(c)
    return c and c.config and c.config.center and c.config.center.key == 'j_vb_kamikaze'
end

-- Kamikaze possédé : dans les Jokers, ajouté au deck, ni fantôme du multi ni déjà en train de partir.
local function kamikaze_owned(c)
    return is_kamikaze(c) and G.jokers and c.area == G.jokers and owned(c)
        and G.STAGE == G.STAGES.RUN
        and not (PVP and type(PVP.is_phantom) == 'function' and PVP.is_phantom(c))
end

-- Explosion après le mélange : voisins de gauche et de droite selon le nouvel ordre.
-- destroy_cards épargne déjà les Eternal ; un Kamikaze voisin donne aussi son effet,
-- une seule fois, sans détruire ses propres voisins.
local function kamikaze_explode(card)
    local victims = {}
    for i, other in ipairs(G.jokers.cards) do
        if other == card then
            for _, j in ipairs({i - 1, i + 1}) do
                local near = G.jokers.cards[j]
                if near and not near.getting_sliced then
                    if is_kamikaze(near) then
                        SMODS.destroy_cards(near, {destroy_func = kamikaze_boom, immediate = true})
                    else
                        victims[#victims + 1] = near
                    end
                end
            end
            break
        end
    end
    card_eval_status_text(card, 'extra', nil, nil, nil, {message = 'KABOOM!', colour = G.C.RED, instant = true})
    if victims[1] then SMODS.destroy_cards(victims, {immediate = true}) end
    SMODS.destroy_cards(card, {destroy_func = kamikaze_boom, immediate = true})
end

-- Après 2 rounds : tous les Jokers sont retournés et mélangés comme avec The Amber Acorn,
-- puis l'explosion part de la nouvelle place du Kamikaze, et les survivants sont remis face visible.
-- Tous les événements sont ajoutés d'un coup, avant ceux de la fin de manche qui suivent.
local function kamikaze_sequence(card)
    local flipped = {}
    G.E_MANAGER:add_event(Event({func = function()
        if not kamikaze_owned(card) then return true end
        G.jokers:unhighlight_all()
        for _, other in ipairs(G.jokers.cards) do
            if other.facing == 'front' then
                other:flip()
                flipped[#flipped + 1] = other
            end
        end
        return true
    end}))
    delay(0.2)
    for _, pitch in ipairs({0.85, 1.15, 1}) do
        G.E_MANAGER:add_event(Event({func = function()
            if kamikaze_owned(card) and #G.jokers.cards > 1 then
                G.jokers:shuffle('vb_kamikaze')
                play_sound('cardSlide1', pitch)
            end
            return true
        end}))
        delay(0.15)
    end
    delay(0.35)
    G.E_MANAGER:add_event(Event({func = function()
        if kamikaze_owned(card) then kamikaze_explode(card) end
        return true
    end}))
    delay(0.3)
    G.E_MANAGER:add_event(Event({func = function()
        for _, other in ipairs(flipped) do
            if other.area == G.jokers and not other.getting_sliced and not other.removed
                and not other.REMOVED and other.facing == 'back' then
                other:flip()
            end
        end
        return true
    end}))
end

SMODS.Joker {
    key = 'kamikaze', atlas = 'vagabean_atlas', pos = {x = 2, y = 0}, rarity = 2, cost = 7,
    blueprint_compat = false, eternal_compat = false, perishable_compat = true,
    config = {extra = {rounds = 0}},
    loc_txt = {name = 'Kamikaze', text = {
        'After {C:attention}2{} rounds,',
        'shuffle all your',
        'Jokers, then explode:',
        'destroys itself and',
        'adjacent Jokers, and',
        'gives {C:attention}+1{} Joker slot',
        'If selected,',
        '{C:red}self-destructs{} and',
        'loses a Joker slot',
        '{C:inactive}(Eternals are spared)',
        '{C:inactive}(#1#/2 rounds)'
    }},
    loc_vars = function(self, info_queue, card)
        return {vars = {math.min(2, card.ability.extra.rounds)}}
    end,
    calculate = function(self, card, context)
        if context.blueprint or context.retrigger_joker then return end
        local extra = card.ability.extra
        if context.end_of_round and context.main_eval and not context.game_over
            and not extra.spent and not card.getting_sliced then
            extra.rounds = math.min(2, extra.rounds + 1)
            if extra.rounds < 2 then return {message = extra.rounds .. '/2', colour = G.C.FILTER} end
            -- Une seule explosion : le drapeau est posé avant le mélange et l'animation.
            extra.spent = true
            kamikaze_sequence(card)
        end
    end,
}

-- Toucher le Kamikaze une fois possédé (clic ou sélection à la manette) le fait sauter :
-- pas de boutons Vendre, autodestruction et -1 emplacement de Joker, une seule fois.
-- En boutique, dans un paquet ou en collection, la carte n'est pas dans G.jokers : rien ne se passe.
-- Pendant le compte à rebours de l'explosion (spent), la sélection est simplement refusée.
local highlight_ref = Card.highlight
function Card:highlight(is_highlighted)
    if is_highlighted and kamikaze_owned(self) and not self.debuff then
        local extra = self.ability.extra
        if self.area then self.area:remove_from_highlighted(self, true) end
        if type(extra) == 'table' and not extra.spent then
            extra.spent = true
            card_eval_status_text(self, 'extra', nil, nil, nil, {message = 'KABOOM!', colour = G.C.RED, instant = true})
            SMODS.destroy_cards(self, {destroy_func = kamikaze_misfire})
        end
        return
    end
    return highlight_ref(self, is_highlighted)
end

return M
