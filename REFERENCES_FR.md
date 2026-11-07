# Debt Jokers 0.1.3 — Références

Toutes les sources utilisées pour ce patch, au même endroit. Les liens pointent vers des commits précis plutôt que vers `main`, parce que le code bouge et qu'un numéro de ligne sur une branche vivante ne veut plus rien dire au bout de deux jours.

Dernière mise à jour : 7 novembre 2026.

## Versions ciblées

| Composant | Release | Commit |
|---|---|---|
| Steamodded | [26.1002.0](https://github.com/Steamodded/smods/releases/tag/26.1002.0) | `af0fdb1eb2c9e191262c128bc88bbc4da991e12d` |
| Lovely | [v0.10.0](https://github.com/ethangreen-dev/lovely-injector/releases/tag/v0.10.0) | `85d4f0426021aea6ceaaa1d6503ba775e9ef54b3` |
| BalatroMultiplayerPvP | [v1.0.5](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/releases/tag/v1.0.5) | `a5aac88ed508848f061a3d3e552b6f8920fb0a33` |
| BalatroMultiplayerAPI | [v1.0.5](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/releases/tag/v1.0.5) | `958607d55c93375f859f2993423950af42ec85d3` |

Branches dev aussi regardées pour comparer :
- Steamodded `main` 26.1104.0~dev-c, commit `6916f1e5cebcd39c2bf7689c765026ae88753594`.
- MPAPI `main`, commit `1996fc56217bf0d9bc3da9642dcf792de46d8c79`. Il affiche lui aussi 1.0.5 mais ce n'est pas le commit de la release, donc le numéro de version seul ne suffit pas à savoir ce qui est installé.

Pour le code vanilla : [balatro-src-reverse-engineering](https://github.com/balatro-src/balatro-src-reverse-engineering/commit/3a42f6133a0efd0d41483d000d25dc96c77d53c9), commit `3a42f6133a0efd0d41483d000d25dc96c77d53c9`. C'est une source reconstruite publique, **pas officielle**. Pratique pour lire le code, mais ça ne remplace pas le vrai binaire.

## Documentation Steamodded

- [SMODS.Joker](https://docs.smods.dev/Game%20Objects/SMODS.Center/SMODS.Joker/) : `calc_dollar_bonus`, lifecycle `from_debuff`, `in_pool` et `allow_duplicates`.
- [Calculate Functions / contexts](https://docs.smods.dev/API%20Documentation/Calculate-Functions/#contexts) : `main_eval`.
- [round_eval](https://docs.smods.dev/API%20Documentation/Calculate-Functions/#contextround_eval) : moment juste avant le calcul du cash de fin de round.
- [end_of_round](https://docs.smods.dev/API%20Documentation/Calculate-Functions/#contextend_of_round) : différence main / individual / repetition.
- [Retriggers](https://docs.smods.dev/API%20Documentation/Calculate-Functions/#retriggers) : `context.retrigger_joker` et `no_retrigger`.
- [Taking ownership](https://docs.smods.dev/Game%20Objects/API-Documentation/#taking-ownership) : modifier Credit Card sans remplacer l'objet vanilla.

## Code Steamodded (26.1002.0)

- [game_object.lua L228–275](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/game_object.lua#L228-L275) : take_ownership, seuls les champs fournis sont remplacés.
- [game_object.lua L1457–1470](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/game_object.lua#L1457-L1470) : inject de base des Jokers, utilisé par Pea avant de capturer le handler d'achat.
- [utils.lua L2192–2207](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L2192-L2207) : `SMODS.calculate_context` pose et retire `context.main_eval`.
- [loader.lua L814–821](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/preflight/loader.lua#L814-L821) et [L911–923](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/preflight/loader.lua#L911-L923) : `load_mods()` passe avant `injectItems()`. C'est ce qui permet de capturer le handler final après les autres mods.
- [better_calc.toml L811–854](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L811-L854) : `calc_dollar_bonus` ajouté au total de fin de round.
- [better_calc.toml L889–900](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L889-L900) : position de `round_eval`.
- [better_calc.toml L936–975](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L936-L975) : ordre de `end_of_round` (food et stickers avant les effets tenus).
- [better_calc.toml L990–1005](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L990-L1005) : moment où le round est incrémenté.
- [better_calc.toml L1273–1316](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L1273-L1316) : `buying_self`, `buying_card` et la garde `nosave_shop` au reload.
- [center.toml L489–513](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/center.toml#L489-L513) : lifecycle des cartes.
- [center.toml L577–588](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/center.toml#L577-L588) : hook load avant la restauration de `ability`.
- [center.toml L675–714](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/center.toml#L675-L714) : séparation prix d'achat / prix de vente, utilisée par Loan.

## Code vanilla (source reconstruite)

- [button_callbacks.lua L2404–2477](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2404-L2477) : `buy_from_shop`. Le check de place se fait avant un Event différé et l'emplacement (L2435) ne revérifie pas les slots, d'où le cas Pea/Pea.
- [button_callbacks.lua L2530–2553](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2530-L2553) : `select_blind`.
- [button_callbacks.lua L2912–2944](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2912-L2944) : cashout.
- [common_events.lua L68–109](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L68-L109) : `ease_dollars` et `instant=true`.
- [common_events.lua L152–177](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L152-L177) : `ease_hands_played`.
- [common_events.lua L224–256](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L224-L256) : `ease_round`.
- [state_events.lua L87–285](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/state_events.lua#L87-L285) : fin de round jusqu'à ROUND_EVAL.
- [state_events.lua L290–337](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/state_events.lua#L290-L337) : `new_round`.
- [state_events.lua L1135–1207](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/state_events.lua#L1135-L1207) : `evaluate_round` (total, bonus, intérêts).
- [card.lua L526–537](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L526-L537) : `set_debuff`.
- [card.lua L564–657](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L564-L657) : `add_to_deck` / `remove_from_deck`, utilisés par Credit Card.
- [card.lua L4625–4717](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L4625-L4717) : `Card.save` / `Card.load`.

## Balatro Multiplayer (v1.0.5)

- [MPAPI generic_codes.lua L207–230](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/api/replay/generic_codes.lua#L207-L230) : format du BUY et replay. Le replay ne réimpose pas le prix enregistré, il est recalculé.
- [MPAPI generic_codes.lua L552–573](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/api/replay/generic_codes.lua#L552-L573) : le wrapper qui écrit le BUY avant d'appeler le handler précédent. C'est pour ça que Pea ne doit pas remplacer le handler.
- [MultiplayerAPI.json L8–16](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/MultiplayerAPI.json#L8-L16) : priorité de chargement −1000000.
- [PvP replay_log.lua L1–18](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/lib/replay_log.lua#L1-L18) : alias vers `MPAPI.replay`.
- [PvP replay_log_actions.lua L64–76](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/pvp_api/replay_log_actions.lua#L64-L76) : transport des opérations.

## Lovely (v0.10.0)

- [README](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/README.md) : format du manifeste, `dump_lua`, `priority`, patches regex. Le `version="1.0.0"` du manifeste est la version du schéma, pas celle de l'injecteur.
- [loader.rs L30–48](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/loader.rs#L30-L48) : chargement de `lovely.toml` et de `lovely/*.toml`.
- [regex.rs L87–112](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/regex.rs#L87-L112) : un match absent donne juste un warning. C'est pour ça que le Lua vérifie lui-même les quatre marqueurs et refuse de charger s'il en manque un.
- [regex.rs L175–195](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/regex.rs#L175-L195) : interpolation des captures (`$prefix`).
