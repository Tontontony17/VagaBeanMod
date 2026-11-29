-- Cartes Neon White : consommables à usages multiples, avec un bouton Discard à la place de Vendre.
-- Ce fichier pose le cadre commun (bandes blanches comprises) et toutes les cartes : Elevate, Purify, Godspeed, Stomp, Dominion, Fireball, plus la Spectrale Jesus's Asteroid.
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
    -- Retirer du shop : seulement par paquets, sauf avec le Voucher NW Merchant.
    shop_rate = 0,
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

-- NW Tycoon : double une seule fois, le flag vb_tycoon empêche tout second doublage.
function M.tycoon_double(card)
    local extra = is_neon(card) and card.ability and card.ability.extra
    if type(extra) ~= 'table' or extra.vb_tycoon or type(extra.uses) ~= 'number' then return end
    local max = extra.max_uses or card.config.center.config.extra.uses
    extra.uses = extra.uses * 2
    extra.max_uses = max * 2
    extra.vb_tycoon = true
end

-- Clé du taux de boutique que SMODS crée pour ce type (G.GAME.vbneonwhite_rate).
M.rate_key = SET:lower() .. '_rate'

-- Part de la carte déjà blanchie : 0 neuve, 1 quand tout est consommé.
-- Vieilles sauvegardes sans max_uses : on reprend les usages de départ de la carte.
function M.band_fraction(card)
    local extra = is_neon(card) and card.ability and card.ability.extra
    if type(extra) ~= 'table' or type(extra.uses) ~= 'number' then return 0 end
    local max = extra.max_uses or card.config.center.config.extra.uses
    if not max or max <= 0 then return 0 end
    return math.min(1, math.max(0, 1 - extra.uses / max))
end

-- Clé sans préfixe : selon la version de SMODS, l'uniform envoyé porte le nom de la clé, avec ou sans préfixe.
-- Avec une clé brute, les deux noms sont identiques à l'extern du .fs.
SMODS.Shader {
    key = 'vb_nw_bands',
    prefix_config = {key = false},
    path = 'nw_bands.fs',
}

-- Dessinée juste après l'art de la carte, avant éditions et sceaux : main, boutique, paquets, collection.
SMODS.DrawStep {
    key = 'nw_bands',
    order = -5,
    func = function(card, layer)
        local f = M.band_fraction(card)
        if f <= 0 or not card.children.center then return end
        if not card.config.center.discovered and not card.bypass_discovery_center then return end
        card.children.center:draw_shader('vb_nw_bands', nil, {f, 0})
    end,
    conditions = {vortex = false, facing = 'front'},
}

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

-- Affichage seulement : jamais plus que la certitude (pas de « 2 in 1 » avec Oops!), le jet reste inchangé.
function M.chance_vars(card, seed, numerator, denominator)
    local num, den = SMODS.get_probability_vars(card, numerator, denominator, seed)
    if type(num) == 'number' and type(den) == 'number' then num = math.min(num, den) end
    return num, den
end

-- Usages déjà faits par cette carte. Règle commune : chaque Use ajoute 1 au dénominateur des chances de Discard (sauf le -$5 de Stomp, qui se rapproche).
-- Vieille sauvegarde sans max_uses : on reprend les usages de départ de la carte.
function M.used(card)
    local extra = card.ability.extra
    local max = extra.max_uses or card.config.center.config.extra.uses
    return math.max(0, max - extra.uses)
end

-- État de la Blinde PvP en cours, gardé dans G.GAME : 'set' au choix de la Blinde, 'drawn' à la première pioche,
-- effacé au décompte de fin de manche. facing_blind reste vrai pendant ce décompte, d'où ce marqueur à part.
local ENDED = {NEW_ROUND = true, ROUND_EVAL = true, GAME_OVER = true, SHOP = true, BLIND_SELECT = true}
function M.pvp_blind_state()
    local state = G.GAME.vb_pvp_blind
    if not state then return nil end
    for name in pairs(ENDED) do
        if G.STATE == G.STATES[name] then return nil end
    end
    return state
end

-- Reçu pendant une Blinde PvP active : il la touche (tout de suite si la main est déjà piochée).
-- Sinon (décompte de fin, boutique, autre Blinde) : en file dans G.GAME jusqu'à la première pioche de la prochaine Blinde PvP.
function M.receive_jesus_asteroid()
    G.GAME.vb_jesus_pending = (G.GAME.vb_jesus_pending or 0) + 1
    if M.pvp_blind_state() == 'drawn' then M.apply_jesus_debuffs() end
end

-- Jesus's Asteroid reçu : une main au hasard parmi les visibles (comme To Do List) ne compte plus pendant la Blinde PvP.
-- Une main différente par Asteroid ; s'il n'en reste plus, l'Asteroid en trop est perdu sans rien afficher.
-- Blinde PvP d'une vraie partie en ligne (l'entraînement ne compte pas).
function M.is_pvp_blind()
    local pvp = M.mp()
    return M.is_multiplayer() and pvp.is_pvp_boss and pvp.is_pvp_boss() or false
end

function M.apply_jesus_debuffs()
    local count = G.GAME.vb_jesus_pending or 0
    if count <= 0 or not M.pvp_blind_state() then return end
    G.GAME.vb_jesus_pending = nil
    local debuffed = G.GAME.vb_jesus_debuffed or {}
    G.GAME.vb_jesus_debuffed = debuffed
    for _ = 1, count do
        -- 12 mains ou plus déjà bloquées : l'Asteroid ne fait rien, la copie en trop est perdue.
        local blocked = 0
        for _ in pairs(debuffed) do blocked = blocked + 1 end
        if blocked >= 12 then return end
        local pool = {}
        for _, name in ipairs(G.handlist) do
            if not debuffed[name] and SMODS.is_poker_hand_visible(name) then pool[#pool + 1] = name end
        end
        if not pool[1] then return end
        local name = pseudorandom_element(pool, pseudoseed('vb_jesus_debuff'))
        debuffed[name] = true
        M.jesus_debuff_feedback(name)
    end
end

-- Façon Boss : le Blind tremble, puis le nom de la main et la raison au centre.
function M.jesus_debuff_feedback(name)
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.4, func = function()
        play_sound('cancel', 0.8, 1)
        SMODS.juice_up_blind()
        attention_text({text = "Jesus's Asteroid", scale = 0.7, hold = 2, major = G.play, align = 'cm',
            offset = {x = 0, y = -1.2}, backdrop_colour = G.C.SECONDARY_SET.Spectral})
        attention_text({text = localize(name, 'poker_hands') .. ' ' .. localize('k_not_allowed_ex'), scale = 0.9,
            hold = 2, major = G.play, align = 'cm', backdrop_colour = G.C.RED})
        return true
    end}))
    delay(1.6)
end

function M.jesus_debuff_text(name)
    return "Jesus's Asteroid: no " .. localize(name, 'poker_hands') .. ' this Blind'
end

-- Liste des mains (Run Info) : une main bloquée par Jesus's Asteroid est teintée en rouge et marquée « Debuffed »,
-- tant qu'elle est dans G.GAME.vb_jesus_debuffed, la même table que le debuff réel. Hors multi, cette table reste vide.
function M.jesus_is_debuffed(name)
    local debuffed = G.GAME and G.GAME.vb_jesus_debuffed
    return type(debuffed) == 'table' and debuffed[name] and true or false
end

local function find_hand_name(node, label)
    if type(node) ~= 'table' then return end
    local config = node.config
    if node.n == G.UIT.T and config and (config.text == label or config.text == ' ' .. label) then return node end
    for _, child in ipairs(node.nodes or {}) do
        local found = find_hand_name(child, label)
        if found then return found end
    end
end

function M.mark_debuffed_row(row, name)
    if type(row) ~= 'table' or type(row.config) ~= 'table' then return row end
    row.config.colour = mix_colours(G.C.RED, row.config.colour or G.C.JOKER_GREY, 0.45)
    local text = find_hand_name(row, localize(name, 'poker_hands'))
    if text then text.config.text = text.config.text .. ' (Debuffed)' end
    return row
end

local hand_row_ref = create_UIBox_current_hand_row
function create_UIBox_current_hand_row(handname, simple, in_collection, ...)
    local row = hand_row_ref(handname, simple, in_collection, ...)
    if row and not in_collection and M.jesus_is_debuffed(handname) then M.mark_debuffed_row(row, handname) end
    return row
end

-- Canal réseau : on passe par la synchro de la Planète Asteroid du mod multi (1.x), seule voie que son lobby accepte.
-- Les marqueurs vb_jesus_asteroid et vb_turtlebond voyagent dans data ; les deux joueurs ont VagaBean.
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

-- TurtleBond : une carte NW compte quand elle se termine (dernier Use), le reste à chaque usage.
-- Appelé après use : le dernier Use d'une carte NW a déjà fait tomber ses usages à 0.
function M.counts_for_turtlebond(consumeable)
    if not is_neon(consumeable) then return true end
    local extra = consumeable.ability.extra
    return type(extra) == 'table' and (extra.uses or 0) <= 0
end

-- Au même moment que les Jesus's Asteroids : tous les compteurs, remis à 0, en un seul message.
function M.launch_turtlebond()
    if not mp_asteroid() then return end
    local total, holders = 0, {}
    for _, joker in ipairs(SMODS.find_card('j_vb_jesus', true)) do
        local extra = joker.ability.extra
        if type(extra) == 'table' and (extra.count or 0) > 0 then
            total = total + extra.count
            extra.count = 0
            holders[#holders + 1] = joker
        end
    end
    if total <= 0 then return end
    G.E_MANAGER:add_event(Event({func = function()
        mp_asteroid():sync({vb_turtlebond = total})
        return true
    end}))
    for _, joker in ipairs(holders) do
        card_eval_status_text(joker, 'extra', nil, nil, nil, {message = 'Sent!', colour = G.C.MONEY})
    end
end

-- Côté adversaire : la perte part tout de suite, sans plancher (le négatif est permis).
function M.turtlebond_hit(amount)
    if amount <= 0 then return end
    if G.play then
        attention_text({text = 'TurtleBond', scale = 1, hold = 1.2, major = G.play, align = 'cm',
            backdrop_colour = G.C.MONEY})
    end
    ease_dollars(-amount)
end

local draw_to_hand_ref = Game.update_draw_to_hand
function Game:update_draw_to_hand(dt)
    local pvp = M.mp()
    if not G.STATE_COMPLETE and G.GAME.facing_blind and M.is_multiplayer()
        and G.GAME.current_round.hands_played == 0 and G.GAME.current_round.discards_used == 0
        and pvp.is_pvp_boss and pvp.is_pvp_boss() then
        M.launch_jesus_asteroids()
        M.launch_turtlebond()
        G.GAME.vb_pvp_blind = 'drawn'
        M.apply_jesus_debuffs()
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
        if type(data) ~= 'table' or not (data.vb_jesus_asteroid or data.vb_turtlebond) then
            return receive_ref(self, context)
        end
        local pvp = M.mp()
        if pvp.is_byed and pvp.is_byed() then return end
        local target = pvp.current_target_id and pvp.current_target_id()
        if target and context.from ~= target then return end
        if data.vb_turtlebond then
            M.turtlebond_hit(tonumber(data.vb_turtlebond) or 0)
        else
            M.receive_jesus_asteroid()
        end
    end
end

-- Plancher de toutes les mains : Chips jamais sous 0, Mult jamais sous 1, quelle que soit la source.
-- SMODS ajoute des écarts à la valeur actuelle : on retire d'abord ce que le plancher avait ajouté,
-- puis on recalcule et on remet le plancher. Remonter de niveau redonne donc les vraies valeurs.
local FLOORS = {chips = 0, mult = 1}
local upgrade_hands_ref = SMODS.upgrade_poker_hands
function SMODS.upgrade_poker_hands(args)
    local func = args and args.func
    if type(func) == 'function' then
        args.func = function(base, hand, parameter, level_up)
            local floor = FLOORS[parameter]
            local data = G.GAME.hands[hand]
            if not floor or not data then return func(base, hand, parameter, level_up) end
            local key = 'vb_floor_' .. parameter
            local value = func(base - (data[key] or 0), hand, parameter, level_up)
            -- Grands nombres (Talisman) : pas de comparaison possible avec un nombre simple, on laisse passer.
            if type(value) ~= 'number' then data[key] = nil; return value end
            local lift = value < floor and floor - value or nil
            data[key] = lift
            return lift and floor or value
        end
    end
    return upgrade_hands_ref(args)
end

-- Asteroid du mod multi : il baisse la main visible la plus haute.
-- Si plus aucune main visible n'est au-dessus de 0, il ne fait rien : jamais de niveau négatif.
function M.hook_asteroid_floor()
    local pvp = M.mp()
    local ui = pvp and pvp.UI
    if type(ui) ~= 'table' or type(ui.show_asteroid_hand_level_up) ~= 'function' or ui.vb_floor then return end
    ui.vb_floor = true
    local level_down_ref = ui.show_asteroid_hand_level_up
    ui.show_asteroid_hand_level_up = function(...)
        local big = rawget(_G, 'to_big') or function(x) return x end
        for _, name in ipairs(G.handlist) do
            local hand = G.GAME.hands[name]
            if hand and SMODS.is_poker_hand_visible(name) and big(hand.level) > big(0) then
                return level_down_ref(...)
            end
        end
    end
end

local start_run_ref = Game.start_run
function Game:start_run(...)
    M.hook_mp_asteroid()
    M.hook_asteroid_floor()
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
    -- TurtleBond compte la carte ici, une seule fois.
    SMODS.calculate_context({vb_nw_spent = true, consumeable = card})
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
    def.config = {extra = {uses = uses, max_uses = uses}}
    -- NW Tycoon : usages doublés pour les cartes créées après l'achat. Une copie (Perkeo) reprend ensuite ceux de l'original.
    def.set_ability = function(self, card, initial, delay_sprites)
        if G.GAME and G.GAME.vb_nw_tycoon then M.tycoon_double(card) end
    end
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
    -- Mains bloquées par Jesus's Asteroid : seulement pour la Blinde PvP en cours.
    if context.setting_blind or (context.end_of_round and not context.individual and not context.repetition) then
        G.GAME.vb_jesus_debuffed = nil
        G.GAME.vb_pvp_blind = context.setting_blind and M.is_pvp_blind() and 'set' or nil
    end
    if context.debuff_hand and G.GAME.vb_jesus_debuffed and G.GAME.vb_jesus_debuffed[context.scoring_name] then
        return {debuff = true, debuff_text = M.jesus_debuff_text(context.scoring_name)}
    end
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

-- Tailles et prix des paquets Spectraux vanilla ; poids des Arcana : 6,5 au total (Normal 4, Jumbo 2, Mega 0,5).
local packs = {
    {key = 'neon_white_normal_1', name = 'Neon White Pack', x = 2, cost = 4, weight = 2, extra = 2, choose = 1},
    {key = 'neon_white_normal_2', name = 'Neon White Pack', x = 3, cost = 4, weight = 2, extra = 2, choose = 1},
    {key = 'neon_white_jumbo_1', name = 'Jumbo Neon White Pack', x = 4, cost = 6, weight = 2, extra = 4, choose = 1},
    {key = 'neon_white_mega_1', name = 'Mega Neon White Pack', x = 5, cost = 8, weight = 0.5, extra = 4, choose = 2},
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
        local num, den = M.chance_vars(card, 'vb_elevate', 1, 2 + M.used(card))
        return {vars = {card.ability.extra.uses, num, den}}
    end,
    on_use = function(card)
        M.add_next_hand(2, 0)
        M.use_feedback(card, '+2 Mult', G.C.MULT)
    end,
    on_discard = function(card)
        if M.roll(card, 'vb_elevate', 1, 2 + M.used(card)) then
            M.grant_hands(1)
            return {message = '+1 Hand', colour = G.C.BLUE}
        end
        return {message = localize('k_nope_ex'), colour = G.C.SET[SET]}
    end,
}

M.card {
    key = 'purify',
    pos = {x = 1, y = 0},
    uses = 5,
    loc_txt = {
        name = 'Purify',
        text = {
            {
                '{C:chips}+50{} Chips on your next hand',
                '{C:inactive}(#1# uses left)',
            },
            {
                'Discard: {C:green}#2# in #3#{} chance',
                'to gain {C:red}+1{} discard',
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        local num, den = M.chance_vars(card, 'vb_purify', 1, 2 + M.used(card))
        return {vars = {card.ability.extra.uses, num, den}}
    end,
    on_use = function(card)
        M.add_next_hand(0, 50)
        M.use_feedback(card, '+50 Chips', G.C.CHIPS)
    end,
    on_discard = function(card)
        if M.roll(card, 'vb_purify', 1, 2 + M.used(card)) then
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

-- Stomp : Temperance part de 1/2 et s'éloigne à chaque Use, le -$5 part de 1/6 et se rapproche (jamais sous 1/1).
function M.stomp_odds(card)
    local used = M.used(card)
    return 2 + used, math.max(1, 6 - used)
end

M.card {
    key = 'stomp',
    pos = {x = 1, y = 1},
    uses = 5,
    vb_nw_room = 'consumeable',
    loc_txt = {
        name = 'Stomp',
        text = {
            {
                'A random Joker gains',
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
        local bt, bc = M.stomp_odds(card)
        local nt, dt = M.chance_vars(card, 'vb_stomp_temp', 1, bt)
        local nc, dc = M.chance_vars(card, 'vb_stomp_cash', 1, bc)
        return {vars = {card.ability.extra.uses, nt, dt, nc, dc}}
    end,
    -- Hors cadre : à tout moment, Blinde ou boutique, dès qu'il y a un Joker.
    can_use = function(self, card)
        return card.ability.extra.uses > 0
            and G.jokers and #G.jokers.cards > 0
    end,
    on_use = function(card)
        local target = pseudorandom_element(G.jokers.cards, pseudoseed('vb_stomp_target'))
        if not target then return end
        -- Même mécanisme que Gift Card : extra_value s'ajoute au prix de vente, Eternal et Rental comprises.
        target.ability.extra_value = (target.ability.extra_value or 0) + 1
        target:set_cost()
        card_eval_status_text(target, 'extra', nil, nil, nil, {message = localize('k_val_up'), colour = G.C.MONEY})
    end,
    on_discard = function(card)
        -- Un seul jet, trois issues ; Oops! All 6s double les deux chances.
        -- Si leur somme dépasse 1, on les ramène à proportion : Nope disparaît.
        local bt, bc = M.stomp_odds(card)
        local nt, dt = SMODS.get_probability_vars(card, 1, bt, 'vb_stomp_temp', true)
        local nc, dc = SMODS.get_probability_vars(card, 1, bc, 'vb_stomp_cash', true)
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
        local num, den = M.chance_vars(card, 'vb_dominion', 1, 3 + M.used(card))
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
        if M.roll(card, 'vb_dominion', 1, 3 + M.used(card)) then
            M.grant_hand_size_ante(1)
            return {message = '+1 Hand Size', colour = G.C.FILTER}
        end
        return {message = localize('k_nope_ex'), colour = G.C.SET[SET]}
    end,
}

M.card {
    key = 'fireball',
    pos = {x = 3, y = 1},
    uses = 5,
    vb_nw_room = 'consumeable',
    vb_nw_multiplayer_only = true,
    loc_txt = {
        name = 'Fireball',
        text = {
            {
                '{C:green}#2# in #3#{} chance to send',
                "{C:spectral}Jesus's Asteroid{} to your opponent",
                'at the next {C:attention}PvP Blind{}',
                '{C:inactive}(#1# uses left)',
            },
            {
                'Discard: {C:green}#4# in #5#{} chance',
                'to create {C:spectral}Immolate{}',
                '{C:inactive}(Must have room if Negative)',
            },
        },
    },
    loc_vars = function(self, info_queue, card)
        if G.P_CENTERS.c_vb_jesus_asteroid then info_queue[#info_queue + 1] = G.P_CENTERS.c_vb_jesus_asteroid end
        if G.P_CENTERS.c_immolate then info_queue[#info_queue + 1] = G.P_CENTERS.c_immolate end
        local used = M.used(card)
        local ns, ds = M.chance_vars(card, 'vb_fireball_send', 1, used + 2)
        local ni, di = M.chance_vars(card, 'vb_fireball_immolate', 1, 4 + used)
        return {vars = {card.ability.extra.uses, ns, ds, ni, di}}
    end,
    -- Hors cadre : à tout moment (Blinde, boutique, entre deux Blindes), l'envoi attend de toute façon la prochaine Blinde PvP.
    can_use = function(self, card)
        return card.ability.extra.uses > 0 and M.can_send_jesus_asteroid()
    end,
    -- 1/2 au premier Use, puis 1/3, 1/4... : l'usage est déjà décompté ici, donc used = rang de ce Use.
    -- Même file que la Spectrale Jesus's Asteroid, envoi au début de la Blinde PvP.
    on_use = function(card)
        if not M.roll(card, 'vb_fireball_send', 1, M.used(card) + 1) then
            M.use_feedback(card, localize('k_nope_ex'), G.C.SET[SET])
            return
        end
        M.send_jesus_asteroid()
        M.use_feedback(card, 'Queued!', G.C.SECONDARY_SET.Spectral)
    end,
    on_discard = function(card)
        if M.roll(card, 'vb_fireball_immolate', 1, 4 + M.used(card)) then
            SMODS.add_card {key = 'c_immolate', key_append = 'vb_fireball'}
            return {message = localize('k_plus_spectral'), colour = G.C.SECONDARY_SET.Spectral}
        end
        return {message = localize('k_nope_ex'), colour = G.C.SET[SET]}
    end,
}

-- Spectrale PvP : paquets Spectraux en partie en ligne, et Use de Fireball ; bloque une main chez l'adversaire. Case Black Hole vanilla en placeholder.
SMODS.Consumable {
    key = 'jesus_asteroid',
    set = 'Spectral',
    pos = {x = 9, y = 3},
    cost = 4,
    unlocked = true,
    loc_txt = {
        name = "Jesus's Asteroid",
        text = {
            'Sent at the start of the next {C:attention}PvP Blind{}:',
            'a random {C:attention}poker hand{} of',
            'your opponent is {C:red}debuffed{}',
            'for that {C:attention}Blind{}',
            '{C:inactive}(Each copy picks a different hand)',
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
