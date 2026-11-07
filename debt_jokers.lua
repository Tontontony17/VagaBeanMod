-- VAGABEAN debt pack, review build 0.1.3. Load ONCE inside the owning mod.
-- Audited sources: Steamodded stable 26.1002.0 and main 6916f1e; NOT runtime-tested.
-- No debug bindings, no changes to VAGABEAN/RNA/Big Hand/Jesus.
local mod = assert(SMODS.current_mod, 'Load debt_jokers.lua from your mod')
if mod.vb_debt_pack then
    assert(mod.vb_debt_pack.version == '0.1.3', 'Remove the previous debt pack before loading 0.1.3')
    return mod.vb_debt_pack
end
local seams = rawget(_G, 'VB_DEBT_LP_013') or {}
for _, name in ipairs({'event', 'add', 'emplace', 'pay'}) do
    assert(seams[name] == 13, 'Debt pack 0.1.3: missing Lovely purchase seam '..name..
        '. Install lovely.toml in this mod and fully restart; inspect Lovely dump/log.')
end
assert(not rawget(_G, 'VB_DEBT_NATIVE_013'), 'Debt pack native bridge is already owned')
local options = mod.vb_debt_options or {}
local M = { version = '0.1.3', centers = {} }
local rent_cost = options.overdue_rent_cost
if rent_cost == nil then rent_cost = 8 end -- PROVISIONAL, NOT a user-selected price.
assert(type(rent_cost) == 'number' and rent_cost >= 0, 'Invalid Overdue Rent price')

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

-- Explicit temporary VANILLA sprites, verified in vanilla game.lua.
-- These are NOT positions in AtlasVB.png. Do not change the user's atlas.
local sprites = {
    debt_xmult = {atlas = 'Joker', pos = {x = 5, y = 1}}, -- Credit Card
    greenish_pea = {atlas = 'Joker', pos = {x = 9, y = 9}}, -- Blank
    white_monster = {atlas = 'Joker', pos = {x = 0, y = 2}}, -- Troubadour
    loan_shark = {atlas = 'Joker', pos = {x = 7, y = 12}}, -- Cloud 9
    overdue_rent = {atlas = 'Joker', pos = {x = 0, y = 10}}, -- Egg
}
local function register(def)
    local raw_key = def.key
    local sprite = (options.sprites or {})[def.key] or sprites[def.key]
    def.atlas, def.pos = sprite.atlas, {x = sprite.pos.x, y = sprite.pos.y}
    def.prefix_config = {atlas = false} -- atlas above is a fully qualified key
    def.unlocked = true
    local probe = {key = def.key}
    SMODS.add_prefixes(SMODS.Joker, probe)
    assert(not (SMODS.Centers[probe.key] or G.P_CENTERS[probe.key]),
        'Duplicate '..probe.key..': REMOVE the old declaration first (especially debt_xmult)')
    local center = assert(SMODS.Joker(def), 'Joker registration failed')
    M.centers[raw_key] = center
    return center
end

-- Preflight the Credit Card rework before registering anything.
local old_credit = assert(SMODS.Centers.j_credit_card or G.P_CENTERS.j_credit_card,
    'Vanilla Credit Card is missing')
assert(not old_credit.taken_ownership and not old_credit.mod,
    'Credit Card is already owned by another mod: manual ownership review required')
assert(old_credit.name == 'Credit Card' and old_credit.config and old_credit.config.extra == 20,
    'Credit Card identity/config was changed by another mod: manual review required')
assert(not old_credit.calculate and not old_credit.add_to_deck
    and not old_credit.remove_from_deck and not old_credit.set_ability,
    'Credit Card already has custom lifecycle/calculation hooks: manual ownership review required')

register {
    key = 'debt_xmult', rarity = 2, cost = 6, blueprint_compat = true,
    loc_txt = {name = 'Bailiff', text = {
        'Gives {X:mult,C:white}X1{} Mult, plus {X:mult,C:white}X#1#{} per {C:money}$1{} of debt',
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

local pea = register {
    key = 'greenish_pea', rarity = 1, cost = 2, blueprint_compat = true,
    eternal_compat = true, perishable_compat = true,
    inject = function(self)
        SMODS.Joker.inject(self)
        assert(M.install_purchase_gate, 'Debt pack purchase gate missing')()
    end,
    loc_txt = {name = 'Greenish Pea', text = {
        '{C:mult}+#1#{} Mult',
        'Buying another {C:attention}Greenish Pea{} merges it into this pile:',
        '{C:mult}+5{} Mult and {C:money}+$1{} sell value per added Pea',
        '{C:inactive}(One pile; no extra slot needed to merge)',
    }},
    config = {extra = {mult = 5, peas = 1}},
    in_pool = function(self, args) return true, {allow_duplicates = true} end,
    loc_vars = function(self, queue, card) return {vars = {card.ability.extra.mult}} end,
    calculate = function(self, card, context)
        if context.joker_main then return {mult = card.ability.extra.mult} end
    end,
}

-- Round-local hands only: NEVER alter round_resets.hands, hand size or play limit.
local function grant_white(card)
    if not active(card) then return end
    local e = card.ability.extra
    if e.remaining <= 0 or e.grant_round == round_id() then return end
    e.grant_round = round_id() -- before any callback: no re-entry or debuff refund
    ease_hands_played(e.remaining, true)
end
register {
    key = 'white_monster', rarity = 2, cost = 5, blueprint_compat = false,
    eternal_compat = false, perishable_compat = false,
    loc_txt = {name = 'WhiteMonster', text = {
        '{C:blue}+#1#{} hands for each Blind played',
        'Loses {C:blue}1{} bonus hand after each played Blind',
        '{C:inactive}(Expires at 0; granted hands last this round)',
    }},
    config = {extra = {remaining = 3}},
    loc_vars = function(self, queue, card) return {vars = {card.ability.extra.remaining}} end,
    add_to_deck = function(self, card, from_debuff)
        -- Native add_to_deck sets added_to_deck before this hook. In a shop,
        -- no hands are granted until setting_blind. Copies keep grant_round.
        if not from_debuff and G.GAME.facing_blind and
            (G.STATE == G.STATES.SELECTING_HAND or G.STATE == G.STATES.DRAW_TO_HAND
             or G.STATE == G.STATES.HAND_PLAYED) then
            -- Freshly acquired cards are not emplaced yet; defer only acquisition.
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

-- Vanilla clamps every shop price to >= $1, even with center.cost = 0.
-- A per-CARD delegated method removes only that floor for LoanShark. This is
-- installed on creation/load; no global Card method is replaced.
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
            self.cost = 0 -- remove only the vanilla floor, not arbitrary mod prices
        end
    end
end
loan = register {
    key = 'loan_shark', rarity = 2, cost = 0, blueprint_compat = false,
    loc_txt = {name = 'LoanShark', text = {
        'Lose {C:money}$20{} when a Blind starts',
        'Earn {C:money}$25{} in the cash out',
        '{C:inactive}(Losses may exceed your credit limit)',
    }},
    config = {extra = {}},
    set_ability = function(self, card) install_loan_price(card) end,
    load = function(self, card) install_loan_price(card) end,
    calculate = function(self, card, context)
        if context.setting_blind and main(context) and active(card) then
            local e = card.ability.extra
            if e.debit_round == round_id() then return end
            e.debit_round = round_id()
            ease_dollars(-20, true) -- forced loss, deliberately not credit-clamped
            return info('-$20')
        end
    end,
    calc_dollar_bonus = function(self, card)
        if active(card) then return 25 end -- cashout TOTAL, never an immediate credit
    end,
}

register {
    key = 'overdue_rent', rarity = 3, cost = rent_cost, blueprint_compat = true,
    loc_txt = {name = 'Overdue Rent', text = {
        'Before cash out, pay all available money, {C:attention}including credit{}',
        'Gain {X:mult,C:white}X0.1{} Mult per full {C:money}$3{} paid',
        '{C:inactive}(Remainder lost after each payment)',
        '{C:inactive}(Currently {X:mult,C:white}X#1#{C:inactive} Mult)',
    }},
    config = {extra = {xmult = 1}},
    loc_vars = function(self, queue, card) return {vars = {card.ability.extra.xmult}} end,
    calculate = function(self, card, context)
        if context.joker_main then return {xmult = card.ability.extra.xmult} end
        if context.round_eval and main(context) and not context.game_over and active(card) then
            local e = card.ability.extra
            if e.rent_round == round_id() then return end
            e.rent_round = round_id() -- BEFORE ease_dollars/money_altered re-entry
            local before = G.GAME.dollars
            local amount = math.max(0, before - G.GAME.bankrupt_at)
            if amount <= 0 then return end
            -- Atomic on the native engine: next Rent observes the updated wallet.
            ease_dollars(-amount, true)
            local paid = math.max(0, math.min(amount, before - G.GAME.dollars))
            e.xmult = e.xmult + math.floor(paid / 3) * 0.1
            return info('Paid $'..tostring(paid))
        end
    end,
}

-- Keep numeric ability.extra and the exact vanilla name intentionally:
-- native Credit Card add/remove branches apply +/- ability.extra themselves.
-- This avoids double application and composes additively with other credit.
-- All ability fields (including this tier scalar) are serialized/copied natively.
M.centers.credit_card = assert(SMODS.Joker:take_ownership('credit_card', {
    rarity = 1, blueprint_compat = false,
    config = {extra = 20}, -- keep vanilla price, atlas and identity
    loc_txt = {name = 'Credit Card', text = {
        'Go up to {C:money}-$#1#{} in debt',
        'On entering a new shop, each {C:money}$25{} held',
        'unlocks another {C:money}$10{} credit limit',
        '{C:inactive}(Highest shop tier retained: #2#; per card)',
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

-- Lovely inserts four narrow seams in the native purchase body. The final
-- handler chain is captured only during Center injection, AFTER mods load.
local function shop_pea(card)
    return card and card.config and card.config.center == pea and live_run()
        and G.STATE == G.STATES.SHOP and G.shop_jokers and card.area == G.shop_jokers
        and not card.removed and not card.REMOVED and not card.ability.vb_debt_merged
end
local function pea_target(incoming)
    for _, card in ipairs(G.jokers.cards) do
        -- Merging is a purchase operation: even a debuffed pile may receive Peas.
        if card ~= incoming and card.config.center == pea and owned(card) then return card end
    end
end
local function merge_compatible(incoming, target)
    -- Native Eternal and Perishable cannot coexist. Refuse rather than cleanse
    -- either restriction, destroy value, or manufacture an impossible sticker state.
    return not ((incoming.ability.eternal and target.ability.perishable)
        or (incoming.ability.perishable and target.ability.eternal))
end
local function can_afford(card)
    local price = card.cost
    return type(price) == 'number' and price >= 0
        and (price == 0 or price <= G.GAME.dollars - G.GAME.bankrupt_at)
end
local B = {schema = 13, mod = mod}
_G.VB_DEBT_NATIVE_013 = B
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
        -- A completed native body already paid synchronously; only cleanup is left.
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
    if tx.card.area ~= G.shop_jokers then return false end -- queued main-shop cards only
    if is_pea(tx.card) then
        if G.STATE ~= G.STATES.SHOP or tx.card.ability.vb_debt_merged
            or tx.event.config.id == 'buy_and_use' then return false end
        local target = pea_target(tx.card)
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
    local count = (incoming.ability.extra and incoming.ability.extra.peas) or 1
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
end
function B.event(card, ev)
    local tx = active_tx
    if not (tx and tx.card == card and tx.phase == 'dispatch') then
        assert(not is_pea(card), 'Debt pack: Pea bypassed final purchase gate (late/foreign wrapper)')
        return G.E_MANAGER:add_event(ev)
    end
    assert(not tx.entered, 'Debt pack: native purchase body entered twice')
    tx.entered, tx.phase = true, 'body'
    -- The native body is intact. Only its animation scheduling becomes synchronous
    -- for this validated serialized request, closing the recorder-to-commit gap.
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
        -- Native buying_self, inflation and money-related child events run before
        -- the worker continues. No arbitrary delay, no shared CardArea override.
        return false
    end})
    manager:add_event(worker)
end
function M.install_purchase_gate()
    if gate then
        assert(G.FUNCS.buy_from_shop == gate, 'Debt pack: purchase handler changed after final injection')
        return
    end
    captured_buy, captured_space = G.FUNCS.buy_from_shop, G.FUNCS.check_for_buy_space
    G.FUNCS.check_for_buy_space = function(card, ...)
        if shop_pea(card) then
            local target = pea_target(card)
            if target then return merge_compatible(card, target) end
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
        -- Concurrent main-shop cards join the same FIFO, not an arbitrary refusal.
        -- Otherwise every non-Pea delegates immediately and unchanged.
        if not managed and not (worker and card and card.area == G.shop_jokers) then
            return captured_buy(event, ...)
        end
        if active_tx and active_tx.phase == 'body' then return false end -- re-entry
        if not card_ok(card) or pending[card] then return false end
        local tx = {card = card, area = card.area, game = G.GAME, event = event}
        pending[card] = tx
        queue[#queue + 1] = tx
        ensure_worker()
        return true
    end
    G.FUNCS.buy_from_shop = gate
end

mod.vb_debt_pack = M
return M
