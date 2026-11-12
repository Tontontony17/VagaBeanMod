# Neon White 0.3.x — Références de la série

Les sources utilisées pour toute la série Neon White, de la 0.3.1 à la 0.3.3 : le cadre commun (famille, paquets, boutons Use / Discard, bonus next hand, chances), puis ce que chaque version a ajouté. Les références 0.2.1 et 0.2.2 restent valables pour le reste ; elles ne sont pas recopiées ici.

Dernière mise à jour : 12 novembre 2026.

## Versions ciblées

| Composant | Release | Commit |
|---|---|---|
| Steamodded | [26.1002.0](https://github.com/Steamodded/smods/releases/tag/26.1002.0) | `af0fdb1eb2c9e191262c128bc88bbc4da991e12d` |
| Lovely | [v0.10.0](https://github.com/ethangreen-dev/lovely-injector/releases/tag/v0.10.0) | `85d4f0426021aea6ceaaa1d6503ba775e9ef54b3` |
| BalatroMultiplayerPvP | [v1.0.5](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/releases/tag/v1.0.5) | `a5aac88ed508848f061a3d3e552b6f8920fb0a33` |

Code vanilla : [balatro-src-reverse-engineering](https://github.com/balatro-src/balatro-src-reverse-engineering/commit/3a42f6133a0efd0d41483d000d25dc96c77d53c9), commit `3a42f6133a0efd0d41483d000d25dc96c77d53c9`. Source reconstruite publique, **pas officielle**. Pratique pour lire, ça ne remplace pas le vrai binaire.

## 0.3.1 — Cadre Neon White, Elevate, Purify

### Code vanilla (source reconstruite)

- [game.lua L681–684](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L681-L684) : paquets Spectraux (`cost` 4/4/6/8, `weight` 0.3/0.3/0.3/0.07, `extra` 2/2/4/4, `choose` 1/1/1/2). Valeurs recopiées telles quelles pour les Neon White Pack / Jumbo / Mega.
- [UI_definitions.lua L239–297](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/UI_definitions.lua#L239-L297) : `G.UIDEF.use_and_sell_buttons`. Le bouton `sell_card` y est remplacé par Discard, même place.
- [card.lua L1640–1653](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1640-L1653) : `Card:can_sell_card`, mêmes verrous pour Discard.
- [card.lua L369–385](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L369-L385) : `Card:set_cost`, valeur de vente forcée à 0 pour les Neon White.
- [button_callbacks.lua L2218–2220](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2218-L2220) : `G.FUNCS.use_card` appelle `use_consumeable` puis envoie `using_consumeable` aux Jokers. Seul Use passe par là, donc Jesus ne paie pas sur Discard.
- [card.lua L2413–2425](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2413-L2425) : Perkeo, qui passe par [copy_card, common_events.lua L2156–2167](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L2156-L2167). `copy_card` reprend l'`ability` de l'original, donc les usages restants.

### Steamodded (26.1002.0)

- [game_object.lua L1226–1274](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/game_object.lua#L1226-L1274) : `SMODS.ConsumableType`, nouvelle famille Neon White (`select_card = 'consumeables'` pour garder la carte prise dans un paquet).
- [game_object.lua L1618–1760](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/game_object.lua#L1618-L1760) : `SMODS.Booster`, les trois tailles de Neon White Pack.
- `SMODS.Consumable` : `can_use` (Use seulement en Blinde, sauf exceptions : Stomp à tout moment avec un Joker sélectionné ; Jesus's Asteroid : à tout moment ; Fireball : seulement en multi), `keep_on_use` (la carte reste tant qu'il reste des usages).
- [utils.lua L3232–3247](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L3232-L3247) : `SMODS.get_probability_vars` / `SMODS.pseudorandom_probability`. Les jets de défausse passent par là, donc Oops! All 6s s'applique : [L3235](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L3235) lance le contexte `mod_probability`, et c'est [listed_probabilities.toml L158–161](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/listed_probabilities.toml#L158-L161) qui fait le doublement pour Oops! (`numerator = context.numerator * 2`).
- [better_calc.toml L16](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L16) : contexte `initial_scoring_step`, tout début du scoring, avant cartes et Jokers. Point d'application du bonus next hand.
- `SMODS.Atlas` : atlas `neon_white_atlas`, cherché dans `assets/1x` **et** `assets/2x`.

## 0.3.2 — Godspeed, Stomp, retour d'usage

### Code vanilla (source reconstruite)

- [game.lua L419](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L419), [L488](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L488), [L512](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L512), [L505](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L505) : Runner, Throwback, Stuntman et Hit the Road, les quatre Jokers possibles du Discard de Godspeed.
- [game.lua L547](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L547) : Temperance, créée par le Discard de Stomp.
- [card.lua L2993–3005](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2993-L3005) : Gift Card, `extra_value` + `set_cost`. Même mécanisme pour le Use de Stomp.
- [card.lua L1101–1104](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1101-L1104) : retour d'usage d'un Tarot vanilla, `tarot1` puis `juice_up(0.3, 0.5)` après 0,4 s. Même retour, avec un `attention_text` sur la carte (Elevate, Purify, Godspeed, Dominion, Fireball ; pas Stomp).

### Steamodded (26.1002.0)

- Retour de calcul `{chips, mult, extra = {xmult}}` sur `initial_scoring_step` : les bonus plats passent avant le X, d'où (Mult + 2) × 1,25 avec Godspeed + Elevate.
- [utils.lua L451](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L451) : `SMODS.add_card`, pour les Jokers de Godspeed et la Temperance de Stomp.

## 0.3.3 — Dominion, Fireball, Jesus's Asteroid

### Code vanilla (source reconstruite)

- [game.lua L588](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L588) : Black Hole, case `(9,3)` de l'atlas Tarot, reprise en placeholder pour Jesus's Asteroid.
- [card.lua L1153–1176](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1153-L1176) : mise en scène de Black Hole (« All Hands », +1 niveau partout). Jesus's Asteroid s'en inspire, à l'envers (un seul son, pas de secousse, −1 via `SMODS.upgrade_poker_hands`).
- [game.lua L580](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L580) : Immolate, créée par le Discard de Fireball, déjà dans les paquets Spectraux.

### Steamodded (26.1002.0)

- Contextes de refill pour Dominion : [overrides.lua L2574](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/overrides.lua#L2574) (`press_play`), [better_calc.toml L1019](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L1019) (`pre_discard`), [better_calc.toml L1002](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L1002) (`setting_blind`).
- [card_limit.toml L91](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/card_limit.toml#L91) : patch SMODS de `CardArea:change_size`, pour le +1 taille de main du Discard de Dominion.
- [utils.lua L4016](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L4016) : `SMODS.upgrade_poker_hands` (`level_up = -1`), pour le -1 niveau de Jesus's Asteroid.
- Dans VagaBean : le gain de taille de main reprend le gain discret de Magical Bean (`hand_size_jokers.lua`), sans pioche immédiate.

### BalatroMultiplayerPvP (v1.0.5)

- [core.lua L22–26](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/core.lua#L22-L26) : `PVP.LOBBY` et son `code`. Fireball et Jesus's Asteroid ne sont dans le pool que si un lobby est ouvert, donc rien en practice.
- [asteroid.lua L42–65](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/objects/consumables/asteroid.lua#L42-L65) : Use de la Planète Asteroid, +1 dans `PVP.GAME.asteroids`. Le Use de Fireball ajoute à la même file.
- [game_state.lua L4–57](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/ui/game/game_state.lua#L4-L57) : `Game:update_draw_to_hand`, envoi de la file à la première pioche d'une Blinde PvP (0 main jouée, 0 défausse). Jesus's Asteroid part au même moment, avec sa propre file.
- [nemesis.lua L124–127](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/objects/blinds/nemesis.lua#L124-L127) : `PVP.is_pvp_boss`, condition de la Blinde PvP.
- [asteroid.lua L13–16](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/objects/consumables/asteroid.lua#L13-L16) et [L32–41](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/objects/consumables/asteroid.lua#L32-L41) : `PVP.broadcast_asteroid`, qui appelle `c_mp_asteroid:sync({})`, puis `receive` de `c_mp_asteroid` ; `sync` vient de `MPAPI.Consumable`. Jesus's Asteroid passe par la même synchro avec un marqueur ; sans VagaBean en face, l'adversaire prend un Asteroid normal. Mêmes filtres à la réception (`PVP.is_byed`, `PVP.current_target_id`, [lobby_bridge.lua L59](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/pvp_api/lobby_bridge.lua#L59) et [L138](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/pvp_api/lobby_bridge.lua#L138)).
- [core.lua L249](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/core.lua#L249) : `PVP.reset_game_states`. La file de Jesus's Asteroid vit dans `PVP.GAME` et se vide avec elle.
- [en-us.lua L789–797](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/localization/en-us.lua#L789-L797) : texte de l'Asteroid (« at start of PvP Blind »), même moment que Jesus's Asteroid.

## Lovely (v0.10.0)

Rien de nouveau sur toute la série : `lovely.toml` inchangé depuis la 0.2.2, aucun raccord ajouté pour Neon White.
