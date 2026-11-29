-- VAGABEAN Debt Jokers. Charger une seule fois dans le mod.
-- Raccords Lovely : 012 pour les achats, 013 pour les origines et la destruction.
local mod = assert(SMODS.current_mod, 'Load debt_jokers.lua from your mod')
if mod.vb_debt_pack then
    assert(type(mod.vb_debt_pack) == 'table' and mod.vb_debt_pack.version == '0.1.3'
        and mod.vb_debt_pack.structure_signature == 'native_purchase_pack_provenance_copy_destruction',
        'Debt pack: incompatible loaded structure; fully restart with matching debt_jokers.lua and lovely.toml')
    return mod.vb_debt_pack
end
local seams = rawget(_G, 'VB_DEBT_LP_012') or {}
for _, name in ipairs({'event', 'add', 'emplace', 'pay'}) do
    assert(seams[name] == 12, 'Debt pack 0.1.3: missing Lovely purchase seam '..name..
        '. Install lovely.toml in this mod and fully restart; inspect Lovely dump/log.')
end
assert(not rawget(_G, 'VB_DEBT_NATIVE_012'), 'Debt pack native bridge is already owned')
local origin_seams = rawget(_G, 'VB_DEBT_LP_013') or {}
for _, name in ipairs({'pack_select', 'pack_legacy', 'created', 'copy', 'emplace', 'add_result'}) do
    assert(origin_seams[name] == 13, 'Debt pack 0.1.3: missing Lovely origin seam '..name..
        '. Replace the complete Lovely file and fully restart; inspect dump/log.')
end
assert(not rawget(_G, 'VB_DEBT_ORIGIN_013'), 'Debt pack origin bridge is already owned')
local options = mod.vb_debt_options or {}
assert(origin_seams.destroy == 13, 'Debt pack 0.1.3: missing Lovely destruction seam; restart with matching lovely.toml')
local M = { version = '0.1.3', structure_signature = 'native_purchase_pack_provenance_copy_destruction', centers = {} }
local rent_cost = options.overdue_rent_cost
if rent_cost == nil then rent_cost = 8 end -- Prix provisoire, à balance : 8 $ si aucune option ne précise le prix de Rent.
assert(type(rent_cost) == 'number' and rent_cost >= 0, 'Invalid Overdue Rent price')
-- Fonctions communes : définies ici, appelées plus tard ; écrire une fonction ne l’exécute pas.
local function live_run()
    return G.STAGE == G.STAGES.RUN and G.STATE ~= G.STATES.GAME_OVER
end
local function owned(card)
    return live_run() and card and card.area == G.jokers
        and not (PVP and type(PVP.is_phantom) == 'function' and PVP.is_phantom(card))
        and not card.removed and not card.REMOVED and not card.getting_sliced and not card.destroyed
end
local function active(card) return owned(card) and card.added_to_deck and not card.debuff end
local function main(context)
    return context.main_eval and not context.blueprint and not context.retrigger_joker
        and not context.individual and not context.repetition
end
local function round_id() return G.GAME.round end
local function info(message)
    return {message = message, colour = G.C.FILTER, no_retrigger = true}
end
local function notify(card, message)
    card_eval_status_text(card, 'extra', nil, nil, nil,
        {message = message, colour = G.C.FILTER})
end
-- Préparer les apparences et centraliser la déclaration des nouveaux Jokers.
-- Apparences des Jokers de dette : cases de AtlasVB.png.
-- Nom d'atlas complet avec le préfixe du mod, car register() désactive l'ajout automatique du préfixe.
local sprites = {
    debt_xmult = {atlas = 'vb_vagabean_atlas', pos = {x = 8, y = 0}}, -- Bailiff
    greenish_pea = {atlas = 'vb_vagabean_atlas', pos = {x = 9, y = 0}}, -- Greenish Pea
    white_monster = {atlas = 'vb_vagabean_atlas', pos = {x = 0, y = 1}}, -- White Jokester
    loan_shark = {atlas = 'vb_vagabean_atlas', pos = {x = 1, y = 1}}, -- LoanShark
    overdue_rent = {atlas = 'vb_vagabean_atlas', pos = {x = 2, y = 1}}, -- Overdue Rent
}
local function register(def)
    local raw_key = def.key
    local sprite = (options.sprites or {})[def.key] or sprites[def.key]
    def.atlas, def.pos = sprite.atlas, {x = sprite.pos.x, y = sprite.pos.y}
    def.prefix_config = {atlas = false} -- Le nom d’atlas est déjà complet : ne pas lui ajouter le préfixe du mod.
    def.unlocked = true
    local probe = {key = def.key}
    SMODS.add_prefixes(SMODS.Joker, probe)
    assert(not (SMODS.Centers[probe.key] or G.P_CENTERS[probe.key]),
        'Duplicate '..probe.key..': REMOVE the old declaration first (especially debt_xmult)')
    local center = assert(SMODS.Joker(def), 'Joker registration failed')
    M.centers[raw_key] = center
    return center
end

-- Vérifier la Credit Card vanilla avant les déclarations pour éviter un conflit entre mods.
local old_credit = assert(SMODS.Centers.j_credit_card or G.P_CENTERS.j_credit_card,
    'Vanilla Credit Card is missing')
assert(not old_credit.taken_ownership and not old_credit.mod,
    'Credit Card is already owned by another mod: manual ownership review required')
assert(old_credit.name == 'Credit Card' and old_credit.config and old_credit.config.extra == 20,
    'Credit Card identity/config was changed by another mod: manual review required')
assert(not old_credit.calculate and not old_credit.add_to_deck
    and not old_credit.remove_from_deck and not old_credit.set_ability,
    'Credit Card already has custom lifecycle/calculation hooks: manual ownership review required')
-- Bailiff : calculer le multiplicateur depuis la dette actuelle, sans compteur à accumuler.
register {
    key = 'debt_xmult', rarity = 2, cost = 6, blueprint_compat = true,
    loc_txt = {name = 'Bailiff', text = {
        'Gives {X:mult,C:white}X1{} Mult, plus',
        '{X:mult,C:white}X#1#{} per {C:money}$1{} of debt',
        '{C:inactive}(Currently {X:mult,C:white}X#2#{C:inactive} Mult)',
    }},
    config = {extra = {rate = 0.2}},
    loc_vars = function(self, queue, card)
        local rate = card.ability.extra.rate
        local dollars = (G and G.GAME and G.GAME.dollars) or 0
        return {vars = {rate, 1 + rate * math.max(0, -dollars)}}
    end,
    calculate = function(self, card, context)
        if context.joker_main then
            return {xmult = 1 + card.ability.extra.rate * math.max(0, -G.GAME.dollars)}
        end
    end,
}
-- Greenish Pea : l'apparence suit les paliers de Mult des messages de fusion ('mooore !' puis 'MORE PEA !').
-- Palier 1 : case du haut ; paliers 2 et 3 : les cases juste en dessous, dans la même colonne.
local pea_stages = {{mult = 0, dy = 0}, {mult = 20, dy = 1}, {mult = 30, dy = 2}}
local function pea_stage(card)
    local e = card.ability and card.ability.extra
    local mult = type(e) == 'table' and tonumber(e.mult) or 0
    local stage = 1
    for i, s in ipairs(pea_stages) do
        if mult >= s.mult then stage = i end
    end
    return stage
end
-- Appliquer la case du palier ; ignorer une carte non découverte ou sans sprite de cet atlas.
local function refresh_pea_sprite(card)
    local sprite = card and card.children and card.children.center
    local base = ((options.sprites or {}).greenish_pea or sprites.greenish_pea)
    if not (sprite and sprite.atlas and sprite.atlas == SMODS.get_atlas(base.atlas)) then return end
    local stage = pea_stage(card)
    if card.vb_pea_stage == stage then return end
    card.vb_pea_stage = stage
    sprite:set_sprite_pos({x = base.pos.x, y = base.pos.y + pea_stages[stage].dy})
end
-- Greenish Pea : déclaration simple ; la fusion et les achats sont gérés plus bas.
local pea = register {
    key = 'greenish_pea', rarity = 1, cost = 2, blueprint_compat = true,
    eternal_compat = true, perishable_compat = true,
    inject = function(self)
        SMODS.Joker.inject(self)
        assert(M.install_purchase_gate, 'Debt pack purchase gate missing')()
    end,
    loc_txt = {name = 'Greenish Pea', text = {
        '{C:mult}+#1#{} Mult',
        'Fresh {C:attention}Peas{} merge into',
        'an eligible pile:',
        '{C:mult}+5{} Mult and {C:money}+$1{} sell',
        'value per added Pea',
        '{C:inactive}(Direct copies',
        '{C:inactive}stay separate)',
    }},
    config = {extra = {mult = 5, peas = 1}},
    in_pool = function(self, args) return true, {allow_duplicates = true} end,
    -- Au moins un Pea possédé : poids boutique x2 via le patch Lovely du pool.
    loc_vars = function(self, queue, card) return {vars = {card.ability.extra.mult}} end,
    calculate = function(self, card, context)
        if context.joker_main then return {mult = card.ability.extra.mult} end
    end,
    -- Sprite recréé (création, copie, collection) : repartir du palier actuel de la carte.
    set_sprites = function(self, card, front)
        card.vb_pea_stage = nil
        refresh_pea_sprite(card)
    end,
    -- Sauvegarde rechargée : le palier est recalculé dès que le sprite existe.
    load = function(self, card, card_table, other_card)
        card.vb_pea_stage = nil
    end,
    -- Suivre le Mult en direct, y compris pour une copie qui reçoit ses valeurs après sa création.
    update = function(self, card, dt)
        refresh_pea_sprite(card)
    end,
}

-- White : des mains pour le round courant, sans changer les mains de base ni la taille de main.
local function grant_white(card)
    if not active(card) then return end
    local e = card.ability.extra
    if e.remaining <= 0 or e.grant_round == round_id() then return end
    e.grant_round = round_id() -- Marquer le round avant le bonus : un second appel ne doit pas le redonner.
    ease_hands_played(e.remaining, true)
end
register {
    key = 'white_monster', rarity = 1, cost = 5, blueprint_compat = false,
    eternal_compat = false, perishable_compat = false,
    loc_txt = {name = 'White Jokester', text = {
        '{C:blue}+#1#{} Hands,',
        'Minus {C:blue}1{} hand when',
        '{C:attention}Blind{} is defeated',
    }},
    config = {extra = {remaining = 5}},
    loc_vars = function(self, queue, card) return {vars = {card.ability.extra.remaining}} end,
    add_to_deck = function(self, card, from_debuff)
        -- Le jeu a déjà marqué la carte comme ajoutée au deck avant cet appel.
        -- En boutique, attendre le Blind ; une copie conserve son round déjà accordé.
        if not from_debuff and G.GAME.facing_blind and
            (G.STATE == G.STATES.SELECTING_HAND or G.STATE == G.STATES.DRAW_TO_HAND
             or G.STATE == G.STATES.HAND_PLAYED) then
            -- La carte acquise n’est pas encore placée : revérifier sa présence un peu plus tard.
            local game, r = G.GAME, round_id()
            G.E_MANAGER:add_event(Event({func = function()
                if G.GAME == game and round_id() == r and G.GAME.facing_blind
                    and (G.STATE == G.STATES.SELECTING_HAND or G.STATE == G.STATES.DRAW_TO_HAND
                         or G.STATE == G.STATES.HAND_PLAYED) then grant_white(card) end
                return true
            end}))
        end
    end,
    calculate = function(self, card, context)
        if not main(context) or not active(card) then return end
        if context.setting_blind then
            grant_white(card)
        elseif context.end_of_round and not context.game_over then
            local e = card.ability.extra
            if e.grant_round ~= round_id() or e.wear_round == round_id() then return end
            e.wear_round = round_id()
            e.remaining = math.max(0, e.remaining - 1)
            if e.remaining == 0 then
                SMODS.destroy_cards(card, {pinch_anim = true})
                return info('Consumed!')
            end
            return info('-1 hand')
        end
    end,
}

-- Le jeu impose normalement un prix minimum de 1 $, même si le Joker coûte 0 $.
-- Pour LoanShark seulement, conserver la méthode de prix puis retirer ce minimum si nécessaire.
-- Installer cette adaptation sur la carte créée ou chargée, pas sur toutes les cartes du jeu.
local loan
local function install_loan_price(card)
    if card.vb_debt_loan_price then return end
    card.vb_debt_loan_price = true
    local native = assert(card.set_cost_value,
        "LoanShark requires Steamodded Card.set_cost_value support")
    card.set_cost_value = function(self, ...)
        native(self, ...)
        if self.config.center == loan and not self.ability.rental and self.cost == 1
            and math.floor((self.base_cost + self.extra_cost + 0.5)
                * (100 - G.GAME.discount_percent) / 100) <= 0 then
            self.cost = 0 -- Retirer seulement le minimum vanilla, pas un prix fixé autrement par un autre mod.
        end
    end
end
loan = register {
    key = 'loan_shark', rarity = 2, cost = 0, blueprint_compat = false,
    loc_txt = {name = 'LoanShark', text = {
        'Lose {C:money}$20{} when a Blind',
        'starts, earn {C:money}$25{}',
        'at cash out',
        '{C:inactive}(Losses may exceed',
        '{C:inactive}your credit limit)',
    }},
    config = {extra = {}},
    set_ability = function(self, card) install_loan_price(card) end,
    load = function(self, card) install_loan_price(card) end,
    calculate = function(self, card, context)
        if context.setting_blind and main(context) and active(card) then
            local e = card.ability.extra
            if e.debit_round == round_id() then return end
            e.debit_round = round_id()
            ease_dollars(-20, true) -- Perte forcée : elle peut dépasser la limite de crédit.
            return info('-$20')
        end
    end,
    calc_dollar_bonus = function(self, card)
        if active(card) then return 25 end -- Ajouter au total du cashout, sans verser cet argent immédiatement.
    end,
}
-- Overdue Rent : le prélèvement se fait seulement avec le bouton Payer, puis le multiplicateur gagné reste.
-- Montant payable : tout l'argent disponible, crédit compris ; 0 si la carte ne peut pas agir maintenant.
local function rent_amount(card)
    if not active(card) then return 0 end
    return math.max(0, G.GAME.dollars - G.GAME.bankrupt_at)
end
-- Mêmes verrous que Vendre : rien pendant le comptage, une animation bloquante ou un usage en cours.
local function rent_can_pay(card)
    if (G.play and #G.play.cards > 0) or G.CONTROLLER.locked
        or (G.GAME.STOP_USE and G.GAME.STOP_USE > 0) then return false end
    return rent_amount(card) > 0
end
local function rent_pay(card)
    local e = card.ability.extra
    local before = G.GAME.dollars
    local amount = rent_amount(card)
    if amount <= 0 then return end
    -- Débiter immédiatement : un second clic voit déjà le nouveau solde.
    ease_dollars(-amount, true)
    local paid = math.max(0, math.min(amount, before - G.GAME.dollars))
    e.xmult = e.xmult + math.floor(paid / 3) * 0.1
    notify(card, 'Paid $'..tostring(paid))
end
local rent = register {
    key = 'overdue_rent', rarity = 3, cost = rent_cost, blueprint_compat = true,
    loc_txt = {name = 'Overdue Rent', text = {
        'When activated, pay',
        'all available money,',
        '{C:attention}including credit{}',
        'Gain {X:mult,C:white}X0.1{} Mult per',
        'full {C:money}$3{} paid',
        '{C:inactive}(Remainder is lost',
        '{C:inactive}after each payment)',
        '{C:inactive}(Currently {X:mult,C:white}X#1#{C:inactive} Mult)',
    }},
    config = {extra = {xmult = 1}},
    loc_vars = function(self, queue, card) return {vars = {card.ability.extra.xmult}} end,
    calculate = function(self, card, context)
        if context.joker_main then return {xmult = card.ability.extra.xmult} end
    end,
}
-- Bouton Payer sous Vendre, seulement pour un Overdue Rent possédé (pas en boutique ni en collection).
G.FUNCS.vb_rent_can_pay = function(e)
    local card = e.config.ref_table
    card.vb_rent_label = tostring(rent_amount(card))
    if rent_can_pay(card) then
        e.config.colour = G.C.RED
        e.config.button = 'vb_rent_pay'
    else
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
    end
end
G.FUNCS.vb_rent_pay = function(e)
    local card = e.config.ref_table
    if card and rent_can_pay(card) then rent_pay(card) end
end
local rent_buttons_ref = G.UIDEF.use_and_sell_buttons
function G.UIDEF.use_and_sell_buttons(card)
    local definition = rent_buttons_ref(card)
    local column = definition and definition.nodes and definition.nodes[1]
    if card.config.center == rent and card.area == G.jokers and column and column.nodes then
        card.vb_rent_label = tostring(rent_amount(card))
        column.nodes[#column.nodes + 1] = {n = G.UIT.R, config = {align = 'cl'}, nodes = {
            {n = G.UIT.C, config = {align = 'cr'}, nodes = {
                {n = G.UIT.C, config = {ref_table = card, align = 'cr', padding = 0.1, r = 0.08, minw = 1.25,
                    hover = true, shadow = true, colour = G.C.UI.BACKGROUND_INACTIVE,
                    button = 'vb_rent_pay', func = 'vb_rent_can_pay'}, nodes = {
                    {n = G.UIT.B, config = {w = 0.1, h = 0.6}},
                    {n = G.UIT.C, config = {align = 'tm'}, nodes = {
                        {n = G.UIT.R, config = {align = 'cm', maxw = 1.25}, nodes = {
                            {n = G.UIT.T, config = {text = 'Pay', colour = G.C.UI.TEXT_LIGHT, scale = 0.4, shadow = true}},
                        }},
                        {n = G.UIT.R, config = {align = 'cm'}, nodes = {
                            {n = G.UIT.T, config = {text = localize('$'), colour = G.C.WHITE, scale = 0.4, shadow = true}},
                            {n = G.UIT.T, config = {ref_table = card, ref_value = 'vb_rent_label', colour = G.C.WHITE, scale = 0.55, shadow = true}},
                        }},
                    }},
                }},
            }},
        }}
    end
    return definition
end

-- Credit Card garde son nom vanilla et un ability.extra numérique, pas une table.
-- Le jeu ajoute et retire déjà ce crédit lors de l’ajout et du retrait de la carte.
-- Ne pas l’appliquer deux fois ; les contributions des différentes cartes s’additionnent.
-- Le palier reste dans ability, avec les données sauvegardées et copiées par le jeu.
M.centers.credit_card = assert(SMODS.Joker:take_ownership('credit_card', {
    rarity = 1, blueprint_compat = false,
    config = {extra = 20}, -- Conserver le prix, l’atlas et l’identité vanilla.
    loc_txt = {name = 'Credit Card', text = {
        'Go up to {C:money}-$#1#{} in debt',
        'On entering a new',
        'shop, each {C:money}$25{} held',
        'unlocks another',
        '{C:money}$10{} credit limit',
        '{C:inactive}(Per card, highest',
        '{C:inactive}shop tier kept: #2#)',
    }},
    loc_vars = function(self, queue, card)
        return {vars = {card.ability.extra, card.ability.vb_debt_tier or 0}}
    end,
    calculate = function(self, card, context)
        if context.starting_shop and main(context) and active(card) then
            local previous = card.ability.vb_debt_tier or 0
            local tier = math.max(previous, math.floor(math.max(0, G.GAME.dollars) / 25))
            if tier > previous then
                local increase = 10 * (tier - previous)
                card.ability.vb_debt_tier = tier
                card.ability.extra = card.ability.extra + increase
                G.GAME.bankrupt_at = G.GAME.bankrupt_at - increase
                return info('Credit increased!')
            end
        end
    end,
}, true), 'Could not take ownership of vanilla Credit Card')
-- Tables faibles : elles repèrent chaque carte sans l’empêcher d’être libérée de la mémoire une fois qu’elle n’est plus utilisée ailleurs.
-- Traiter les achats Pea un à un ; Lovely relie l’achat natif aux fonctions ci-dessous.
-- À l’injection du centre, conserver la chaîne d’achat des mods plutôt que fabriquer un faux achat.
local function shop_pea(card)
    return card and card.config and card.config.center == pea and live_run()
        and G.STATE == G.STATES.SHOP and G.shop_jokers and card.area == G.shop_jokers
        and not card.removed and not card.REMOVED and not card.ability.vb_debt_merged
end
local function merge_compatible(incoming, target)
    return not ((incoming.ability.eternal and target.ability.perishable)
        or (incoming.ability.perishable and target.ability.eternal))
end
local destroying_peas = setmetatable({}, {__mode='k'})
local function pea_target(incoming)
    local has_pile = false
    for _, card in ipairs(G.jokers.cards) do
        -- Parcourir les piles de gauche à droite ; exclure les cartes retirées, détruites ou factices.
        if card ~= incoming and card.config.center == pea and owned(card)
            and not destroying_peas[card] and not card.ability.mp_illusion_fake then
            has_pile = true
            if merge_compatible(incoming, card) then return card, true end
        end
    end
    return nil, has_pile
end
local function can_afford(card)
    local price = card.cost
    return type(price) == 'number' and price >= 0
        and (price == 0 or price <= G.GAME.dollars - G.GAME.bankrupt_at)
end
local B = {schema = 12, mod = mod}
_G.VB_DEBT_NATIVE_012 = B
local queue, pending = {}, setmetatable({}, {__mode = 'k'})
local active_tx, worker, manager
local gate, captured_buy, captured_space
local function card_ok(card)
    return card and not card.removed and not card.REMOVED and card.area
end
local function contains_event(em, ev)
    if not (em and em.queues and ev) then return false end
    for _, list in pairs(em.queues) do
        for _, candidate in ipairs(list) do if candidate == ev then return true end end
    end
    return false
end
local function other_blockers(em, own)
    for _, list in pairs(assert(em.queues, 'Debt pack requires standard EventManager queues')) do
        for _, ev in ipairs(list) do
            if ev ~= own and ev.blocking ~= false then return true end
        end
    end
    return false
end
local function release(tx)
    if not tx then return end
    if tx.merged and not tx.card.removed and not tx.card.REMOVED then tx.card:remove() end
    pending[tx.card] = nil
end
local function abort(tx)
    pending[tx.card] = nil
    if tx.event then tx.event.disable_button = nil end
end
local function cancel_orphan()
    if worker and (manager ~= G.E_MANAGER or not contains_event(manager, worker)) then
        -- Un achat déjà terminé a payé : il reste seulement à retirer l’entrante absorbée.
        if active_tx then
            assert(active_tx.done, 'Debt pack: native transaction interrupted inside its Lua body')
            release(active_tx)
        end
        for _, tx in ipairs(queue) do abort(tx) end
        active_tx, queue, worker, manager = nil, {}, nil, nil
    end
end
local function is_pea(card) return card and card.config and card.config.center == pea end
local function valid(tx)
    if tx.game ~= G.GAME or not live_run() or not card_ok(tx.card)
        or tx.card.area ~= tx.area or not can_afford(tx.card)
        or not (tx.event.config and tx.event.config.ref_table == tx.card) then return false end
    if tx.card.area ~= G.shop_jokers then return false end -- Cette file traite les cartes de la boutique principale.
    if is_pea(tx.card) then
        if G.STATE ~= G.STATES.SHOP or tx.card.ability.vb_debt_merged
            or tx.event.config.id == 'buy_and_use' then return false end
        local target, has_pile = pea_target(tx.card)
        if target then
            if not merge_compatible(tx.card, target) then return false end
            tx.target = target
        elseif #G.jokers.cards >= G.jokers.config.card_limit then return false end
    end
    return G.FUNCS.check_for_buy_space(tx.card)
end
local function merge(tx)
    local incoming, target = tx.card, tx.target
    assert(target and owned(target), 'Debt pack: merge target disappeared inside native purchase')
    local count = tx.fresh and 1 or ((incoming.ability.extra and incoming.ability.extra.peas) or 1)
    target.ability.extra.peas = target.ability.extra.peas + count
    target.ability.extra.mult = target.ability.extra.mult + 5 * count
    target.ability.extra_value = (target.ability.extra_value or 0) + count
    if incoming.ability.eternal then target:set_eternal(true) end
    if incoming.ability.rental then target:set_rental(true) end
    if incoming.ability.perishable then
        local old = target.ability.perish_tally
        local remain = incoming.ability.perish_tally or G.GAME.perishable_rounds
        target:set_perishable(true)
        target.ability.perish_tally = math.min(old or remain, remain)
    end
    target:set_cost()
    incoming.ability.vb_debt_merged = true
    tx.merged = true
    -- Retour visuel seulement, hors de la transaction (événement non bloquant).
    refresh_pea_sprite(target)
    local mult = target.ability.extra.mult
    local text = mult >= 30 and 'MORE PEA !' or mult >= 20 and 'mooore !' or mult >= 10 and 'mhhh' or nil
    if text then
        G.E_MANAGER:add_event(Event({blocking = false, blockable = false, func = function()
            if owned(target) then
                card_eval_status_text(target, 'extra', nil, nil, nil,
                    {message = text, colour = G.C.MULT, instant = true})
            end
            return true
        end}))
    end
end
function B.event(card, ev)
    local tx = active_tx
    if not (tx and tx.card == card and tx.phase == 'dispatch') then
        assert(not is_pea(card), 'Debt pack: Pea bypassed final purchase gate (late/foreign wrapper)')
        return G.E_MANAGER:add_event(ev)
    end
    assert(not tx.entered, 'Debt pack: native purchase body entered twice')
    tx.entered, tx.phase = true, 'body'
    -- Garder le corps d’achat natif, mais l’exécuter ici sans attendre son animation.
    -- Ainsi, l’achat enregistré et son paiement restent liés dans cette transaction vérifiée.
    assert(card.area == tx.area and card.cost == tx.price,
        'Debt pack: handler changed card/price between BUY and native commit')
    ev.func()
    assert(card.cost == tx.price, 'Debt pack: price changed inside native purchase; unsupported wrapper')
    if tx.price == 0 then tx.paid = true end
    assert(tx.paid, 'Debt pack: native payment seam was not executed')
    tx.done, tx.phase = true, 'settling'
    return true
end
function B.add(card)
    local tx = active_tx
    if tx and tx.card == card and tx.phase == 'body' and tx.target then return merge(tx) end
    return card:add_to_deck()
end
function B.emplace(card)
    local tx = active_tx
    if tx and tx.card == card and tx.merged then return end
    return G.jokers:emplace(card)
end
function B.pay(card)
    local tx = active_tx
    if tx and tx.card == card and tx.phase == 'body' then
        assert(not tx.paid and card.cost == tx.price, 'Debt pack: duplicate or changed native debit')
        tx.paid = true
        return ease_dollars(-card.cost, true)
    end
    return ease_dollars(-card.cost)
end
local function ensure_worker()
    if worker then return end
    manager = G.E_MANAGER
    worker = Event({blocking = false, blockable = false, func = function()
        if other_blockers(manager, worker) then return false end
        if active_tx then
            assert(active_tx.done, 'Debt pack: captured handler did not finish native purchase')
            release(active_tx)
            active_tx = nil
            save_run()
        end
        local tx = table.remove(queue, 1)
        if not tx then worker, manager = nil, nil; return true end
        if not valid(tx) then abort(tx); return false end
        tx.price, tx.phase = tx.card.cost, 'dispatch'
        active_tx = tx
        local ok, result = pcall(captured_buy, tx.event)
        if not ok then error(result, 0) end
        assert(tx.done, 'Debt pack: captured handler deferred/rejected native body; unsupported pipeline')
        -- Laisser passer les événements enfants de l’achat, dont buying_self et l’inflation,
        -- avant l’achat suivant ; attendre les événements réels plutôt qu’un délai arbitraire.
        return false
    end})
    manager:add_event(worker)
end
function M.install_purchase_gate()
    M.install_origin_gates()
    if gate then
        assert(G.FUNCS.buy_from_shop == gate, 'Debt pack: purchase handler changed after final injection')
        return
    end
    captured_buy, captured_space = G.FUNCS.buy_from_shop, G.FUNCS.check_for_buy_space
    G.FUNCS.check_for_buy_space = function(card, ...)
        if shop_pea(card) then
            local target, has_pile = pea_target(card)
            if target then return true end
            if #G.jokers.cards >= G.jokers.config.card_limit then return false end
        end
        return captured_space(card, ...)
    end
    gate = function(event, ...)
        assert(G.FUNCS.buy_from_shop == gate,
            'Debt pack: late wrapper installed after Center injection; unsupported load order')
        cancel_orphan()
        local card = event and event.config and event.config.ref_table
        local managed = is_pea(card)
        if managed and (not card_ok(card) or card.area == G.jokers
            or card.ability.vb_debt_merged or pending[card]) then return false end
        -- Les autres achats simultanés de cette boutique rejoignent la même file, dans l’ordre.
        -- Sinon, les cartes non-Pea suivent directement leur fonction d’achat habituelle.
        if not managed and not (worker and card and card.area == G.shop_jokers) then
            return captured_buy(event, ...)
        end
        if active_tx and active_tx.phase == 'body' then return false end -- Éviter un nouvel achat pendant l’exécution du corps de celui en cours.
        if not card_ok(card) or pending[card] then return false end
        local tx = {card = card, area = card.area, game = G.GAME, event = event}
        pending[card] = tx
        queue[#queue + 1] = tx
        ensure_worker()
        return true
    end
    G.FUNCS.buy_from_shop = gate
end
-- Origine des Peas : distinguer une création neuve, une copie et une carte déjà absorbée.
-- Repérer une Pea neuve créée pour G.jokers ; ne pas la confondre avec une copie.
-- Le retour de copy_card efface ce repère sans changer les données copiées.
local O = {schema = 13}
_G.VB_DEBT_ORIGIN_013 = O
function O.destroy_started(card)
    -- Marquer la destruction après l’éventuelle annulation no_destroy. Pas d’après dissolve : ce champ sert à l’animation, et 0 compte comme vrai en Lua.
    if is_pea(card) then destroying_peas[card] = true end
end
local pack_gate, captured_use, captured_select, captured_booster_select
local pack_tx
local fresh = setmetatable({}, {__mode='k'})
local cleanup = setmetatable({}, {__mode='k'})
local retired = setmetatable({}, {__mode='k'})
local function in_pack(card)
    if not (is_pea(card) and live_run() and G.pack_cards and card.area == G.pack_cards
        and not card.removed and not card.REMOVED and not card.ability.vb_debt_merged) then return false end
    for _, state in ipairs({'BUFFOON_PACK','TAROT_PACK','PLANET_PACK','SPECTRAL_PACK',
        'STANDARD_PACK','SMODS_BOOSTER_OPENED'}) do
        if G.STATES[state] and G.STATE == G.STATES[state] then return true end
    end
    return false
end
local function pack_allowed(card, modern)
    if not in_pack(card) or not G.booster_pack or (G.CONTROLLER.locks and G.CONTROLLER.locks.use)
        or not G.GAME.pack_choices or G.GAME.pack_choices < 1 then return false end
    -- Respecter aussi les exclusions du pack et la destination prévue, pas seulement la capacité.
    if booster_obj then
        for _, key in ipairs(booster_obj.select_exclusions or {}) do
            if key == card.config.center.key or key == card.config.center_key then return false end
        end
        local area = card:selectable_from_pack(booster_obj)
        if area and area ~= 'jokers' then return false end
        if modern and area ~= 'jokers' then return false end
    elseif modern then return false end
    local target, has_pile = pea_target(card)
    if target then return true, target end
    -- Sans cible compatible et à capacité pleine, refuser même une nouvelle Pea Negative.
    return #G.jokers.cards < G.jokers.config.card_limit
end
function O.pack_enter(card, select_to, original_area)
    local tx = pack_tx
    if tx and tx.card == card then
        assert(original_area == tx.area and select_to == 'jokers' and not tx.entered,
            'Debt pack: changed/repeated native pack insertion')
        tx.entered = true
        if tx.target then
            assert(owned(tx.target) and merge_compatible(card, tx.target),
                'Debt pack: pack target changed inside captured use handler')
            return merge(tx)
        end
    else
        assert(not (is_pea(card) and original_area == G.pack_cards),
            'Debt pack: Pea pack pick bypassed final use gate')
    end
    card:add_to_deck()
    return G[select_to]:emplace(card)
end
local function forget_fresh(card, token)
    fresh[card] = nil
    if token and card.add_to_deck == token.wrapper then card.add_to_deck = token.own_add end
end
function O.copied(card)
    -- Effacer seulement le repère de création : les copies restent physiques et gardent leurs données.
    forget_fresh(card, fresh[card])
    return card
end
local function finish_generated(card, item)
    if not card.removed and not card.REMOVED then release({card=card, merged=true}) end
    cleanup[card] = nil
end
function O.recover_generated()
    for card, item in pairs(cleanup) do
        if item.manager ~= G.E_MANAGER or not contains_event(item.manager, item.event) then
            finish_generated(card, item)
        end
    end
end
function O.created(card, intended_area)
    if not (is_pea(card) and live_run() and intended_area == G.jokers and not card.added_to_deck)
        or fresh[card] then return card end
    local token = {game=G.GAME, native_add=card.add_to_deck, own_add=rawget(card, 'add_to_deck')}
    assert(type(token.native_add)=='function', 'Debt pack: fresh Pea has no native add_to_deck')
    token.wrapper = function(self, from_debuff, ...)
        if retired[self] then return end
        if fresh[self] ~= token then return token.native_add(self, from_debuff, ...) end
        if self.removed or self.REMOVED or token.game ~= G.GAME then return end
        if not from_debuff and token.game == G.GAME and live_run()
            and not self.added_to_deck and (not self.area or self.area == G.jokers)
            and pea_target(self) then
            token.deferred = true -- Différer l’ajout : aucune capacité Negative ni autre effet d’ajout temporaire.
            return
        end
        return token.native_add(self, from_debuff, ...)
    end
    fresh[card], card.add_to_deck = token, token.wrapper
    return card
end
function O.generated_emplace(area, card)
    if retired[card] then return true end
    local token = fresh[card]
    if not token then return false end
    fresh[card] = nil -- Consommer le repère avant les callbacks ; restaurer la méthode si la carte reste physique.
    if card.removed or card.REMOVED then retired[card]=true; return true end
    if token.game ~= G.GAME then
        assert(not card.added_to_deck, 'Debt pack: stale generated card already added in another game')
        retired[card]=true
        card:remove()
        return true
    end
    local target = area == G.jokers and live_run() and pea_target(card)
    if target and token.deferred then
        retired[card] = true -- Protéger avant la fusion et set_cost, qui peuvent eux-mêmes provoquer des appels.
        local tx = {card=card, target=target, fresh=true}
        merge(tx)
        -- Le générateur peut encore demander l’animation de la carte absorbée.
        -- Neutraliser uniquement cette animation : la carte ne sera pas une acquisition physique.
        local materialize = card.start_materialize
        if materialize then card.start_materialize = function(self, ...)
            if not self.ability.vb_debt_merged then return materialize(self, ...) end
        end end
        local item = {target=target, manager=G.E_MANAGER}
        item.event = Event({blocking=false, blockable=false, func=function()
            if other_blockers(item.manager, item.event) then return false end
            finish_generated(card, item)
            -- Laisser le jeu sauvegarder à ses points habituels, jamais ici dans un pack encore ouvert.
            return true
        end})
        cleanup[card] = item
        item.manager:add_event(item.event)
        return true -- Fusion terminée : ne pas placer une deuxième carte ni ajouter un slot.
    end
    -- Si la cible disparaît entre les deux appels, conserver la nouvelle carte par le chemin natif.
    -- Vérifier la place disponible plutôt que perdre la carte ou dépasser silencieusement la capacité.
    forget_fresh(card, token)
    if token.deferred then
        assert(area ~= G.jokers or #G.jokers.cards < G.jokers.config.card_limit,
            'Debt pack: generated target disappeared and reserved native slot was occupied')
        token.native_add(card)
    end
    return false
end
function O.add_result(card)
    return cleanup[card] and cleanup[card].target or card
end
-- Installer les adaptations de pack en gardant les fonctions natives et celles des autres mods.
function M.install_origin_gates()
    if pack_gate then
        assert(G.FUNCS.use_card == pack_gate, 'Debt pack: use handler changed after final injection')
        return
    end
    local previous_update = pea.update
    pea.update = function(self, card, dt)
        O.recover_generated()
        if previous_update then return previous_update(self, card, dt) end
    end
    captured_use = assert(G.FUNCS.use_card, 'Debt pack: native use_card missing')
    captured_select = assert(G.FUNCS.can_select_card, 'Debt pack: native can_select_card missing')
    captured_booster_select = assert(G.FUNCS.can_select_from_booster,
        'Debt pack: Steamodded can_select_from_booster missing')
    local function selector(ref, modern)
        return function(e, ...)
            local card = e and e.config and e.config.ref_table
            if in_pack(card) and not card.ability.mp_illusion_fake then
                local allowed = pack_allowed(card, modern)
                e.config.colour = allowed and G.C.GREEN or G.C.UI.BACKGROUND_INACTIVE
                e.config.button = allowed and 'use_card' or nil
                return
            end
            return ref(e, ...)
        end
    end
    G.FUNCS.can_select_card = selector(captured_select, false)
    G.FUNCS.can_select_from_booster = selector(captured_booster_select, true)
    pack_gate = function(e, ...)
        O.recover_generated()
        assert(G.FUNCS.use_card == pack_gate,
            'Debt pack: late use wrapper installed after Center injection; unsupported order')
        local card = e and e.config and e.config.ref_table
        -- Les autres utilisations, dont Ankh, gardent toute la chaîne de fonctions capturée.
        if not is_pea(card) or card.ability.mp_illusion_fake then
            -- Programmed Illusion consomme volontairement un choix sans ajouter la fausse carte.
            -- Laisser agir sa fonction capturée et MPAPI, sans inventer une acquisition Pea.
            return captured_use(e, ...)
        end
        if not in_pack(card) or pack_tx then
            if e then e.disable_button = nil end
            return false
        end
        local allowed, target = pack_allowed(card, false)
        if not allowed then e.disable_button = nil; return false end
        local tx = {card=card, area=G.pack_cards, target=target, fresh=true}
        pack_tx = tx
        -- MPAPI doit voir la vraie position de la carte dans le pack avant son retrait.
        -- Garder le choix consommé, les callbacks, leurs frais éventuels et la fermeture natifs.
        local ok, result = pcall(captured_use, e, ...)
        pack_tx = nil
        if not ok then error(result, 0) end
        assert(tx.entered, 'Debt pack: captured use handler rejected/deferred native pack insertion')
        -- Le callback on_select a déjà eu lieu ; les événements de choix et de fermeture
        -- peuvent ensuite continuer sans conserver la carte entrante qui a fusionné.
        if tx.merged then release(tx) end
        return result
    end
    G.FUNCS.use_card = pack_gate
end
-- Rendre le résultat accessible au mod et au chargeur ; la garde du début pourra le retrouver.
mod.vb_debt_pack = M
return M
