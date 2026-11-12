-- Cartes Neon White : consommables à usages multiples, avec un bouton Discard à la place de Vendre.
-- Ce fichier pose le cadre commun et toutes les cartes : Elevate, Purify, Godspeed, Stomp, Dominion, Fireball, plus la Spectrale Jesus's Asteroid.
local M = {}
VB_NEON_WHITE = M

local SET = 'VBNeonWhite'
local COLOUR = HEX('46D2FF')
M.set = SET

SMODS.Atlas {
    key = 'neon_white_atlas',
    path = 'NeonWhite.png',
    px = 71,
    py = 95,
}

SMODS.ConsumableType {
    key = SET,
    primary_colour = COLOUR,
    secondary_colour = HEX('1F82D7'),
    collection_rows = {4, 4},
    shop_rate = 2,
    default = 'c_vb_elevate',
    -- Dans un paquet, la carte va dans les emplacements au lieu d'être utilisée tout de suite.
    select_card = 'consumeables',
    loc_txt = {
        name = 'Neon White',
        collection = 'Neon White Cards',
        undiscovered = {
            name = 'Not Discovered',
            text = {
                'Purchase or use',
                'this card in an',
                'unseeded run to',
                'learn what it does',
            },
        },
    },
}

local function is_neon(card)
    local center = card and card.config and card.config.center
    return center and center.set == SET and center or nil
end
M.is_neon = is_neon

-- Table globale du mod multi : PVP depuis la 1.0, MP avant.
function M.mp()
    local mp = rawget(_G, 'PVP') or rawget(_G, 'MP')
    return type(mp) == 'table' and mp or nil
end

-- Partie en ligne BMP uniquement (le mode entraînement compte comme solo).
function M.is_multiplayer()
    local mp = M.mp()
    return mp and type(mp.LOBBY) == 'table' and mp.LOBBY.code ~= nil or false
end

-- Filtre de pool commun : une carte marquée multiplayer_only n'apparaît jamais en solo.
function M.in_pool(center)
    if center.vb_nw_multiplayer_only and not M.is_multiplayer() then return false end
    return true
end

-- Place libre pour un objet créé par une défausse ('joker' ou 'consumeable').
-- La carte défaussée libère sa place, sauf si elle est Negative : son emplacement part avec elle.
function M.has_room(kind, card)
    if kind == 'joker' then
        return #G.jokers.cards + (G.GAME.joker_buffer or 0) < G.jokers.config.card_limit
    end
    local freed = card and card.area == G.consumeables and not (card.edition and card.edition.negative) and 1 or 0
    return #G.consumeables.cards + (G.GAME.consumeable_buffer or 0) - freed < G.consumeables.config.card_limit
end

-- Discard suit les mêmes verrous que Vendre ; vb_nw_room exige en plus la place nécessaire.
function M.can_discard(card)
    local center = is_neon(card)
    if not center or card.vb_nw_discarded or not card:can_sell_card() then return false end
    return not center.vb_nw_room or M.has_room(center.vb_nw_room, card)
end

-- Pas de vente : valeur nulle même si un autre effet tentait de vendre la carte.
local set_cost_ref = Card.set_cost
function Card:set_cost(...)
    local ret = set_cost_ref(self, ...)
    if is_neon(self) then
        self.sell_cost = 0
        self.sell_cost_label = self.facing == 'back' and '?' or 0
    end
    return ret
end

-- Bonus de la prochaine main : cumulés, gardés jusqu'à la prochaine main réellement comptée.
-- Les X s'additionnent entre usages : deux Godspeed font X1.5, pas X1.5625.
function M.add_next_hand(mult, chips, xmult)
    local bonus = G.GAME.vb_nw_next or {mult = 0, chips = 0}
    bonus.mult = bonus.mult + (mult or 0)
    bonus.chips = bonus.chips + (chips or 0)
    bonus.xmult = (bonus.xmult or 1) + (xmult or 0)
    G.GAME.vb_nw_next = bonus
end

-- Retour d'usage façon Tarot vanilla : son, secousse et texte sur la carte.
function M.use_feedback(card, text, colour)
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.4, func = function()
        play_sound('tarot1')
        card:juice_up(0.3, 0.5)
        attention_text({text = text, scale = 1, hold = 0.75, backdrop_colour = colour,
            align = 'bm', major = card, offset = {x = 0, y = 0.05 * card.T.h}})
        return true
    end}))
end

-- Vrai entre le choix de la Blinde et le décompte de fin de manche.
function M.in_blind()
    return G.GAME.facing_blind and G.STATE ~= G.STATES.SHOP and true or false
end

-- +1 main / +1 défausse : tout de suite pendant une Blinde, sinon à la Blinde suivante.
function M.grant_hands(amount)
    if M.in_blind() then
        ease_hands_played(amount)
    else
        G.GAME.round_bonus.next_hands = (G.GAME.round_bonus.next_hands or 0) + amount
    end
end

function M.grant_discards(amount)
    if M.in_blind() then
        ease_discard(amount)
    else
        G.GAME.round_bonus.discards = (G.GAME.round_bonus.discards or 0) + amount
    end
end

-- Jet de défausse par l'API de chances, pour que Oops! All 6s s'applique.
function M.roll(card, seed, numerator, denominator)
    return SMODS.pseudorandom_probability(card, seed, numerator, denominator, seed)
end

function M.chance_vars(card, seed, numerator, denominator)
    return SMODS.get_probability_vars(card, numerator, denominator, seed)
end

-- Jesus's Asteroid reçu : -1 niveau à toutes les mains, un niveau 1 tombe à 0, jamais en dessous.
-- Mise en scène de Black Hole, à l'envers.
function M.jesus_asteroid_hit()
    local big = rawget(_G, 'to_big') or function(x) return x end
    local hands = {}
    for _, name in ipairs(G.handlist) do
        local hand = G.GAME.hands[name]
        if hand and big(hand.level) > big(0) then hands[#hands + 1] = name end
    end
    if not hands[1] then return end
    update_hand_text({sound = 'button', volume = 0.7, pitch = 0.8, delay = 0.3},
        {handname = localize('k_all_hands'), chips = '...', mult = '...', level = ''})
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.2, func = function()
        play_sound('tarot1')
        return true
    end}))
    update_hand_text({delay = 0}, {mult = '-', StatusText = true})
    update_hand_text({delay = 0}, {chips = '-', StatusText = true})
    update_hand_text({sound = 'button', volume = 0.7, pitch = 0.9, delay = 0}, {level = '-1'})
    SMODS.upgrade_poker_hands({hands = hands, level_up = -1, instant = true})
    delay(1.3)
    update_hand_text({sound = 'button', volume = 0.7, pitch = 1.1, delay = 0}, {mult = 0, chips = 0, handname = '', level = ''})
end

-- Canal réseau : on passe par la synchro de la Planète Asteroid du mod multi (1.x), seule voie que son lobby accepte.
-- Le marqueur vb_jesus_asteroid voyage dans data ; sans VagaBean en face, l'adversaire prend un Asteroid normal.
local function mp_asteroid()
    local center = G.P_CENTERS and G.P_CENTERS.c_mp_asteroid
    return center and type(center.sync) == 'function' and type(center.receive) == 'function' and center or nil
end

function M.can_send_jesus_asteroid()
    return M.is_multiplayer() and mp_asteroid() ~= nil
end

-- Comme les Asteroids du mod multi : on met en file, l'envoi part au début de la prochaine Blinde PvP.
function M.send_jesus_asteroid()
    local pvp = M.mp()
    pvp.GAME.vb_jesus_asteroids = (pvp.GAME.vb_jesus_asteroids or 0) + 1
end

-- Même moment que la file PVP.GAME.asteroids : première pioche d'une Blinde PvP.
function M.launch_jesus_asteroids()
    local pvp = M.mp()
    local count = pvp and type(pvp.GAME) == 'table' and pvp.GAME.vb_jesus_asteroids or 0
    if count <= 0 or not mp_asteroid() then return end
    pvp.GAME.vb_jesus_asteroids = 0
    G.E_MANAGER:add_event(Event({func = function()
        play_sound('tarot1', 0.8, 1)
        for _ = 1, count do mp_asteroid():sync({vb_jesus_asteroid = true}) end
        return true
    end}))
end

local draw_to_hand_ref = Game.update_draw_to_hand
function Game:update_draw_to_hand(dt)
    local pvp = M.mp()
    if not G.STATE_COMPLETE and G.GAME.facing_blind and M.is_multiplayer()
        and G.GAME.current_round.hands_played == 0 and G.GAME.current_round.discards_used == 0
        and pvp.is_pvp_boss and pvp.is_pvp_boss() then
        M.launch_jesus_asteroids()
    end
    return draw_to_hand_ref(self, dt)
end

-- Côté réception : mêmes filtres que l'Asteroid d'origine (bye, cible), puis l'effet complet.
function M.hook_mp_asteroid()
    local center = mp_asteroid()
    if not center or center.vb_hooked then return end
    center.vb_hooked = true
    local receive_ref = center.receive
    center.receive = function(self, context)
        local data = context and context.data
        if type(data) ~= 'table' or not data.vb_jesus_asteroid then return receive_ref(self, context) end
        local pvp = M.mp()
        if pvp.is_byed and pvp.is_byed() then return end
        local target = pvp.current_target_id and pvp.current_target_id()
        if target and context.from ~= target then return end
        M.jesus_asteroid_hit()
    end
end

local start_run_ref = Game.start_run
function Game:start_run(...)
    M.hook_mp_asteroid()
    return start_run_ref(self, ...)
end

-- Refill : chaque main jouée, défausse ou nouvelle Blinde ouvre un nouveau tour pour Dominion.
function M.refill()
    G.GAME.vb_nw_refill = (G.GAME.vb_nw_refill or 0) + 1
    G.GAME.vb_dominion_reveal = nil
end

-- +taille de main jusqu'à la fin de l'Ante affichée (en boutique après un Boss, c'est déjà la suivante).
-- Même gain discret que Magical Bean : SMODS ne pioche pas tout de suite, la carte arrive au prochain refill.
function M.grant_hand_size_ante(amount)
    local list = G.GAME.vb_nw_hand_size or {}
    list[#list + 1] = {ante = G.GAME.round_resets.ante, amount = amount}
    G.GAME.vb_nw_hand_size = list
    local limits = G.hand.config.card_limits
    if limits then
        limits.old_slots = math.min(limits.old_slots or limits.total_slots or 0, limits.total_slots or 0)
    end
    G.hand:change_size(amount)
    if limits then
        limits.old_slots = (limits.base or 0) + (limits.mod or 0) + (limits.extra_slots or 0)
    end
end

-- Appelé quand un Boss tombe : on rend ce qui était dû pour cette Ante.
function M.expire_hand_size()
    local list = G.GAME.vb_nw_hand_size
    if not list then return end
    local keep = {}
    for _, bonus in ipairs(list) do
        if bonus.ante <= G.GAME.round_resets.ante then
            G.hand:change_size(-bonus.amount)
        else
            keep[#keep + 1] = bonus
        end
    end
    G.GAME.vb_nw_hand_size = next(keep) and keep or nil
end

-- Révélation Dominion : copies des 3 prochaines cartes posées sur la zone de jeu vide, sans clic ni glisser.
-- Le dessus du paquet est la fin de G.deck.cards (c'est là que la pioche prend).
-- Revérifiée à chaque frame : une destruction ou une pioche en plus met l'aperçu à jour tout seul.
local function top_cards()
    local list = {}
    for i = #G.deck.cards, math.max(1, #G.deck.cards - 2), -1 do list[#list + 1] = G.deck.cards[i] end
    return list
end

local function same_cards(a, b)
    if #a ~= #b then return false end
    for i = 1, #a do
        if a[i] ~= b[i] then return false end
    end
    return true
end

function M.update_reveal()
    local area = M.reveal_area
    if area and area.REMOVED then area, M.reveal_area = nil, nil end
    local active = G.GAME and G.GAME.vb_dominion_reveal and G.deck and G.play and M.in_blind()
    if G.GAME and G.GAME.vb_dominion_reveal and not active then G.GAME.vb_dominion_reveal = nil end
    local top = active and top_cards()
    if area and top and same_cards(top, area.vb_src) then return end
    if area then area:remove(); M.reveal_area = nil end
    if not top then return end
    local w = 3 * G.CARD_W
    area = CardArea(G.play.T.x + (G.play.T.w - w) / 2, G.play.T.y, w, G.CARD_H,
        {card_limit = 3, type = 'title', highlight_limit = 0})
    area.vb_src = top
    for _, src in ipairs(top) do
        local copy = Card(area.T.x, area.T.y, G.CARD_W, G.CARD_H, src.config.card, src.config.center)
        if src.edition then copy:set_edition(src.edition, true, true) end
        if src.seal then copy:set_seal(src.seal, true, true) end
        copy.states.drag.can = false
        area:emplace(copy)
    end
    M.reveal_area = area
end

local game_update_ref = Game.update
function Game:update(dt)
    game_update_ref(self, dt)
    M.update_reveal()
end

-- Bouton Discard : effet de défausse puis disparition de toute la carte, sans argent.
-- Chemin propre, hors vente : ni selling_card, ni Campfire, ni popup d'argent.
G.FUNCS.vb_nw_can_discard = function(e)
    if M.can_discard(e.config.ref_table) then
        e.config.colour = G.C.GREEN
        e.config.button = 'vb_nw_discard'
    else
        e.config.colour = G.C.UI.BACKGROUND_INACTIVE
        e.config.button = nil
    end
end

G.FUNCS.vb_nw_discard = function(e)
    local card = e.config.ref_table
    if not M.can_discard(card) then return end
    card.vb_nw_discarded = true
    G.CONTROLLER.locks.vb_nw_discard = true
    stop_use()
    if card.children.use_button then card.children.use_button:remove(); card.children.use_button = nil end
    local ret = card.config.center.vb_nw_on_discard(card)
    if ret and ret.message then
        card_eval_status_text(card, 'extra', nil, nil, nil, {message = ret.message, colour = ret.colour})
    end
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.2, func = function()
        card:start_dissolve()
        G.CONTROLLER.locks.vb_nw_discard = nil
        return true
    end}))
end

-- Le bouton Vendre natif devient Discard : même place, libellé et action remplacés, sans prix.
local function find_sell_button(node)
    if type(node) ~= 'table' then return end
    if node.config and node.config.button == 'sell_card' then return node end
    for _, child in ipairs(node.nodes or {}) do
        local found = find_sell_button(child)
        if found then return found end
    end
end

function M.discard_button(definition)
    local node = find_sell_button(definition)
    if not node then return definition end
    node.config.button = 'vb_nw_discard'
    node.config.func = 'vb_nw_can_discard'
    node.nodes = {
        {n = G.UIT.B, config = {w = 0.1, h = 0.6}},
        {n = G.UIT.C, config = {align = 'cm'}, nodes = {
            {n = G.UIT.T, config = {text = 'Discard', colour = G.C.UI.TEXT_LIGHT, scale = 0.4, shadow = true}},
        }},
    }
    return definition
end

local buttons_ref = G.UIDEF.use_and_sell_buttons
function G.UIDEF.use_and_sell_buttons(card)
    local definition = buttons_ref(card)
    if is_neon(card) and card.area ~= G.pack_cards then M.discard_button(definition) end
    return definition
end

-- Déclaration commune : prix, usages, conservation entre deux usages, bouton Discard.
-- def.on_use(card) applique l'usage ; def.on_discard(card) renvoie le retour visuel de la défausse.
function M.card(def)
    local on_use, on_discard, uses = def.on_use, def.on_discard, def.uses
    def.on_use, def.on_discard, def.uses = nil, nil, nil
    def.set = SET
    def.atlas = 'neon_white_atlas'
    def.cost = 4
    def.unlocked = true
    def.config = {extra = {uses = uses}}
    def.in_pool = def.in_pool or function(self, args) return M.in_pool(self) end
    -- Use seulement pendant une Blinde, tant qu'il reste des usages.
    def.can_use = def.can_use or function(self, card)
        return M.in_blind() and card.ability.extra.uses > 0
    end
    -- Évalué avant use : la carte reste tant qu'il lui reste plus d'un usage.
    def.keep_on_use = function(self, card) return card.ability.extra.uses > 1 end
    def.use = function(self, card, area, copier)
        card.ability.extra.uses = math.max(0, card.ability.extra.uses - 1)
        on_use(card)
    end
    -- Seul le bouton Discard appelle cet effet : destruction ou vol ne déclenchent rien.
    def.vb_nw_on_discard = on_discard
    return SMODS.Consumable(def)
end

-- Les bonus prochaine main passent au tout début du comptage, avant cartes jouées et Jokers.
local mod = SMODS.current_mod
local mod_calculate_ref = mod.calculate
mod.calculate = function(self, context)
    if mod_calculate_ref then
        local ret = mod_calculate_ref(self, context)
        if ret then return ret end
    end
    if context.press_play or context.pre_discard or context.setting_blind then M.refill() end
    if context.end_of_round and context.beat_boss and not context.individual and not context.repetition then
        M.expire_hand_size()
    end
    if context.initial_scoring_step then
        local bonus = G.GAME.vb_nw_next
        local x = bonus and bonus.xmult or 1
        if bonus and (bonus.mult ~= 0 or bonus.chips ~= 0 or x ~= 1) then
            G.GAME.vb_nw_next = nil
            local flat = (bonus.mult ~= 0 or bonus.chips ~= 0) and {
                chips = bonus.chips ~= 0 and bonus.chips or nil,
                mult = bonus.mult ~= 0 and bonus.mult or nil,
            } or nil
            -- Bonus plats d'abord, puis le X par-dessus (extra) : (Mult + 2) × 1.25.
            if x == 1 then return flat end
            if not flat then return {xmult = x} end
            flat.extra = {xmult = x}
            return flat
        end
    end
end

-- Paquets calqués sur les paquets Spectraux vanilla (taille, choix, prix, poids).
local packs = {
    {key = 'neon_white_normal_1', name = 'Neon White Pack', x = 2, cost = 4, weight = 0.3, extra = 2, choose = 1},
    {key = 'neon_white_normal_2', name = 'Neon White Pack', x = 3, cost = 4, weight = 0.3, extra = 2, choose = 1},
    {key = 'neon_white_jumbo_1', name = 'Jumbo Neon White Pack', x = 4, cost = 6, weight = 0.3, extra = 4, choose = 1},
    {key = 'neon_white_mega_1', name = 'Mega Neon White Pack', x = 5, cost = 8, weight = 0.07, extra = 4, choose = 2},
}
for _, p in ipairs(packs) do
    SMODS.Booster {
        key = p.key,
        kind = SET,
        atlas = 'neon_white_atlas',
        pos = {x = p.x, y = 0},
        cost = p.cost,
        weight = p.weight,
        config = {extra = p.extra, choose = p.choose},
        draw_hand = false,
        loc_txt = {
            name = p.name,
            group_name = 'Neon White Pack',
            text = {
                'Choose {C:attention}#1#{} of up to',
                '{C:attention}#2#{} Neon White cards',
                'to keep',
            },
        },
        create_card = function(self, card, i)
            return {set = SET, area = G.pack_cards, skip_materialize = true, soulable = false, key_append = 'vb_nw_pack'}
        end,
        ease_background_colour = function(self)
            ease_colour(G.C.DYN_UI.MAIN, COLOUR)
            ease_background_colour {new_colour = COLOUR, special_colour = G.C.BLACK, contrast = 2}
        end,
    }
end

M.card {
    key = 'elevate',
    pos = {x = 0, y = 0},
    uses = 5,
    loc_txt = {
        name = 'Elevate',
        text = {
            {
                '{C:mult}+2{} Mult on your next hand',
                '{C:inactive}(#1# uses left)',
            },
            {
                'Discard: {C:green}#2# in #3#{} chance',
                'to gain {C:blue}+1{} hand',
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        local num, den = M.chance_vars(card, 'vb_elevate', 1, 2)
        return {vars = {card.ability.extra.uses, num, den}}
    end,
    on_use = function(card)
        M.add_next_hand(2, 0)
        M.use_feedback(card, '+2 Mult', G.C.MULT)
    end,
    on_discard = function(card)
        if M.roll(card, 'vb_elevate', 1, 2) then
            M.grant_hands(1)
            return {message = '+1 Hand', colour = G.C.BLUE}
        end
        return {message = localize('k_nope_ex'), colour = G.C.SET[SET]}
    end,
}

M.card {
    key = 'purify',
    pos = {x = 1, y = 0},
    uses = 10,
    loc_txt = {
        name = 'Purify',
        text = {
            {
                '{C:chips}+20{} Chips on your next hand',
                '{C:inactive}(#1# uses left)',
            },
            {
                'Discard: {C:green}#2# in #3#{} chance',
                'to gain {C:red}+1{} discard',
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        local num, den = M.chance_vars(card, 'vb_purify', 1, 2)
        return {vars = {card.ability.extra.uses, num, den}}
    end,
    on_use = function(card)
        M.add_next_hand(0, 20)
        M.use_feedback(card, '+20 Chips', G.C.CHIPS)
    end,
    on_discard = function(card)
        if M.roll(card, 'vb_purify', 1, 2) then
            M.grant_discards(1)
            return {message = '+1 Discard', colour = G.C.RED}
        end
        return {message = localize('k_nope_ex'), colour = G.C.SET[SET]}
    end,
}

local godspeed_jokers = {'j_runner', 'j_throwback', 'j_stuntman', 'j_hit_the_road'}

M.card {
    key = 'godspeed',
    pos = {x = 0, y = 1},
    uses = 4,
    vb_nw_room = 'joker',
    loc_txt = {
        name = 'Godspeed',
        text = {
            {
                '{X:mult,C:white}X1.25{} Mult on your next hand,',
                'before played cards and Jokers',
                '{C:inactive}(#1# uses left)',
            },
            {
                'Discard: create one of {C:attention}Runner{},',
                '{C:attention}Throwback{}, {C:attention}Stuntman{} or {C:attention}Hit the Road{}',
                '{C:inactive}(Must have room)',
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        for _, key in ipairs(godspeed_jokers) do
            if G.P_CENTERS[key] then info_queue[#info_queue + 1] = G.P_CENTERS[key] end
        end
        return {vars = {card.ability.extra.uses}}
    end,
    on_use = function(card)
        M.add_next_hand(0, 0, 0.25)
        M.use_feedback(card, 'X1.25', G.C.XMULT)
    end,
    on_discard = function(card)
        -- Tirage équiprobable sans échec : Oops! All 6s n'a rien à modifier ici.
        local key = pseudorandom_element(godspeed_jokers, pseudoseed('vb_godspeed'))
        SMODS.add_card {key = key, key_append = 'vb_godspeed'}
        return {message = localize('k_plus_joker'), colour = G.C.BLUE}
    end,
}

M.card {
    key = 'stomp',
    pos = {x = 1, y = 1},
    uses = 6,
    vb_nw_room = 'consumeable',
    loc_txt = {
        name = 'Stomp',
        text = {
            {
                'Selected Joker gains',
                '{C:money}$1{} of sell value',
                '{C:inactive}(#1# uses left)',
            },
            {
                'Discard: {C:green}#2# in #3#{} chance to create',
                '{C:tarot}Temperance{}, or {C:green}#4# in #5#{} chance',
                'to lose {C:money}$5{}',
                '{C:inactive}(Must have room if Negative)',
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        if G.P_CENTERS.c_temperance then info_queue[#info_queue + 1] = G.P_CENTERS.c_temperance end
        local nt, dt = M.chance_vars(card, 'vb_stomp_temp', 1, 4)
        local nc, dc = M.chance_vars(card, 'vb_stomp_cash', 1, 4)
        return {vars = {card.ability.extra.uses, nt, dt, nc, dc}}
    end,
    -- Hors cadre : à tout moment, Blinde ou boutique, dès qu'un seul Joker est sélectionné.
    can_use = function(self, card)
        return card.ability.extra.uses > 0
            and G.jokers and #G.jokers.highlighted == 1
    end,
    on_use = function(card)
        local target = G.jokers.highlighted[1]
        if not target then return end
        -- Même mécanisme que Gift Card : extra_value s'ajoute au prix de vente, Eternal et Rental comprises.
        target.ability.extra_value = (target.ability.extra_value or 0) + 1
        target:set_cost()
        card_eval_status_text(target, 'extra', nil, nil, nil, {message = localize('k_val_up'), colour = G.C.MONEY})
    end,
    on_discard = function(card)
        -- Un seul jet, trois issues ; Oops! All 6s double les deux chances.
        -- Si leur somme dépasse 1, on les ramène à proportion : Nope disparaît.
        local nt, dt = SMODS.get_probability_vars(card, 1, 4, 'vb_stomp_temp', true)
        local nc, dc = SMODS.get_probability_vars(card, 1, 4, 'vb_stomp_cash', true)
        local pt, pc = nt / dt, nc / dc
        local roll = pseudorandom('vb_stomp') * math.max(1, pt + pc)
        if roll < pt then
            SMODS.add_card {key = 'c_temperance', key_append = 'vb_stomp'}
            return {message = localize('k_plus_tarot'), colour = G.C.PURPLE}
        elseif roll < pt + pc then
            -- Pas de garde-fou : le -$5 peut faire passer sous la limite de dette.
            ease_dollars(-5)
            return {message = '-' .. localize('$') .. '5', colour = G.C.RED}
        end
        return {message = localize('k_nope_ex'), colour = G.C.SET[SET]}
    end,
}

M.card {
    key = 'dominion',
    pos = {x = 2, y = 1},
    uses = 4,
    loc_txt = {
        name = 'Dominion',
        text = {
            {
                'Reveal the next {C:attention}3{} cards',
                'you will draw, until you',
                'play or discard',
                '{C:inactive}(Once per draw, #1# uses left)',
            },
            {
                'Discard: {C:green}#2# in #3#{} chance for',
                '{C:attention}+1{} hand size until',
                'the end of the Ante',
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        local num, den = M.chance_vars(card, 'vb_dominion', 1, 3)
        return {vars = {card.ability.extra.uses, num, den}}
    end,
    -- Une fois par refill et par carte ; plusieurs Dominion partagent la même révélation.
    can_use = function(self, card)
        return M.in_blind() and card.ability.extra.uses > 0
            and card.ability.extra.refill ~= (G.GAME.vb_nw_refill or 0)
    end,
    on_use = function(card)
        card.ability.extra.refill = G.GAME.vb_nw_refill or 0
        G.GAME.vb_dominion_reveal = true
        M.use_feedback(card, 'Revealed!', COLOUR)
    end,
    on_discard = function(card)
        if M.roll(card, 'vb_dominion', 1, 3) then
            M.grant_hand_size_ante(1)
            return {message = '+1 Hand Size', colour = G.C.FILTER}
        end
        return {message = localize('k_nope_ex'), colour = G.C.SET[SET]}
    end,
}

M.card {
    key = 'fireball',
    pos = {x = 3, y = 1},
    uses = 3,
    vb_nw_room = 'consumeable',
    vb_nw_multiplayer_only = true,
    loc_txt = {
        name = 'Fireball',
        text = {
            {
                'Send {C:attention}1{} {C:planet}Asteroid{} to',
                'your opponent',
                '{C:inactive}(#1# uses left)',
            },
            {
                'Discard: {C:green}#2# in #3#{} chance to create',
                "{C:spectral}Jesus's Asteroid{}, or {C:green}#4# in #5#{}",
                'chance to create {C:spectral}Immolate{}',
                '{C:inactive}(Must have room if Negative)',
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        if G.P_CENTERS.c_mp_asteroid then info_queue[#info_queue + 1] = G.P_CENTERS.c_mp_asteroid end
        if G.P_CENTERS.c_vb_jesus_asteroid then info_queue[#info_queue + 1] = G.P_CENTERS.c_vb_jesus_asteroid end
        if G.P_CENTERS.c_immolate then info_queue[#info_queue + 1] = G.P_CENTERS.c_immolate end
        local na, da = M.chance_vars(card, 'vb_fireball_asteroid', 1, 4)
        local ni, di = M.chance_vars(card, 'vb_fireball_immolate', 1, 8)
        return {vars = {card.ability.extra.uses, na, da, ni, di}}
    end,
    can_use = function(self, card)
        return M.in_blind() and card.ability.extra.uses > 0 and M.is_multiplayer()
    end,
    -- Même file d'attente que la Planète Asteroid du mod multi : partent au début de la Blinde PvP.
    on_use = function(card)
        local mp = M.mp()
        mp.GAME.asteroids = (mp.GAME.asteroids or 0) + 1
        M.use_feedback(card, '+1 Asteroid', G.C.SECONDARY_SET.Planet)
    end,
    on_discard = function(card)
        -- Un seul jet, jamais les deux ; même mise à l'échelle que Stomp si Oops! All 6s dépasse 1.
        local na, da = SMODS.get_probability_vars(card, 1, 4, 'vb_fireball_asteroid', true)
        local ni, di = SMODS.get_probability_vars(card, 1, 8, 'vb_fireball_immolate', true)
        local pa, pi = na / da, ni / di
        local roll = pseudorandom('vb_fireball') * math.max(1, pa + pi)
        if roll < pa then
            SMODS.add_card {key = 'c_vb_jesus_asteroid', key_append = 'vb_fireball'}
            return {message = localize('k_plus_spectral'), colour = G.C.SECONDARY_SET.Spectral}
        elseif roll < pa + pi then
            SMODS.add_card {key = 'c_immolate', key_append = 'vb_fireball'}
            return {message = localize('k_plus_spectral'), colour = G.C.SECONDARY_SET.Spectral}
        end
        return {message = localize('k_nope_ex'), colour = G.C.SET[SET]}
    end,
}

-- Spectrale PvP : paquets Spectraux en partie en ligne, et défausse de Fireball. Case Black Hole vanilla en placeholder.
SMODS.Consumable {
    key = 'jesus_asteroid',
    set = 'Spectral',
    pos = {x = 9, y = 3},
    cost = 4,
    unlocked = true,
    loc_txt = {
        name = "Jesus's Asteroid",
        text = {
            'Remove {C:attention}1{} level from',
            "{C:attention}all{} of your opponent's",
            'poker hands at the start',
            'of the next {C:attention}PvP Blind{}',
        },
    },
    in_pool = function(self, args) return M.is_multiplayer() end,
    can_use = function(self, card) return M.can_send_jesus_asteroid() end,
    use = function(self, card, area, copier)
        M.send_jesus_asteroid()
        M.use_feedback(card, 'Queued!', G.C.SECONDARY_SET.Spectral)
    end,
}

return M
