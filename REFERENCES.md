# VagaBean — Références

Les docs, le code et les liens que j'ai consultés pour le mod, rangés par version : chaque lien est classé à la version où il a servi pour la première fois. Les liens vers le code pointent vers des commits précis plutôt que vers `main`, parce que le code bouge et qu'un numéro de ligne sur une branche vivante ne veut plus rien dire au bout de quelques jours.

Pour le code de Balatro, j'ai lu [balatro-src-reverse-engineering](https://github.com/balatro-src/balatro-src-reverse-engineering/commit/3a42f6133a0efd0d41483d000d25dc96c77d53c9). C'est une source reconstruite publique, **pas officielle** : pratique pour lire le code, mais ça ne remplace pas le vrai jeu.

## V0.1.3 — Debt Jokers

### Versions de référence

- **Steamodded** [26.1002.0](https://github.com/Steamodded/smods/releases/tag/26.1002.0), commit `af0fdb1` : version utilisée comme référence
- **Lovely** [v0.10.0](https://github.com/ethangreen-dev/lovely-injector/releases/tag/v0.10.0), commit `073060e` : version utilisée comme référence (les liens vers le code de Lovely plus bas pointent vers `85d4f04`, la branche `v0.10.0` du dépôt, pas le tag)
- **BalatroMultiplayerPvP** [v1.0.5](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/releases/tag/v1.0.5), commit `a5aac88` : version utilisée comme référence
- **BalatroMultiplayerAPI** [v1.0.5](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/releases/tag/v1.0.5), commit `958607d` : version utilisée comme référence


### Documentation Steamodded

- [SMODS.Joker](https://docs.smods.dev/Game%20Objects/SMODS.Center/SMODS.Joker/) : `calc_dollar_bonus`, lifecycle `from_debuff`, `in_pool` et `allow_duplicates`
- [Calculate Functions / contexts](https://docs.smods.dev/API%20Documentation/Calculate-Functions/#contexts) : `main_eval`
- [round_eval](https://docs.smods.dev/API%20Documentation/Calculate-Functions/#context-round-eval) : moment juste avant le calcul du cash de fin de round
- [end_of_round](https://docs.smods.dev/API%20Documentation/Calculate-Functions/#context-end-of-round) : différence main / individual / repetition
- [Retriggers](https://docs.smods.dev/API%20Documentation/Calculate-Functions/#retriggers) : `context.retrigger_joker` et `no_retrigger`
- [Taking ownership](https://docs.smods.dev/Game%20Objects/API-Documentation/#taking-ownership) : modifier Credit Card sans remplacer l'objet vanilla

### Code Steamodded (26.1002.0)

- [game_object.lua L228–275](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/game_object.lua#L228-L275) : take_ownership, seuls les champs fournis sont remplacés
- [game_object.lua L1457–1470](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/game_object.lua#L1457-L1470) : inject de base des Jokers, utilisé par Pea avant de capturer le handler d'achat
- [utils.lua L2192–2207](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L2192-L2207) : `SMODS.calculate_context` pose et retire `context.main_eval`
- [loader.lua L814–821](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/preflight/loader.lua#L814-L821) et [L911–923](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/preflight/loader.lua#L911-L923) : `load_mods()` passe avant `injectItems()`
- [better_calc.toml L811–854](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L811-L854) : `calc_dollar_bonus` ajouté au total de fin de round
- [better_calc.toml L889–900](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L889-L900) : position de `round_eval`
- [better_calc.toml L936–975](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L936-L975) : ordre de `end_of_round` (food et stickers avant les effets tenus)
- [better_calc.toml L990–1005](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L990-L1005) : moment où le round est incrémenté
- [better_calc.toml L1273–1316](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L1273-L1316) : `buying_self`, `buying_card` et la garde `nosave_shop` au reload
- [center.toml L489–513](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/center.toml#L489-L513) : lifecycle des cartes
- [center.toml L577–588](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/center.toml#L577-L588) : hook load avant la restauration de `ability`
- [center.toml L675–714](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/center.toml#L675-L714) : séparation prix d'achat / prix de vente, utilisée par Loan

### Code vanilla (source reconstruite)

- [button_callbacks.lua L2404–2477](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2404-L2477) : `buy_from_shop`
- [button_callbacks.lua L2530–2553](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2530-L2553) : `select_blind`
- [button_callbacks.lua L2912–2944](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2912-L2944) : cashout
- [common_events.lua L68–109](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L68-L109) : `ease_dollars` et `instant=true`
- [common_events.lua L152–177](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L152-L177) : `ease_hands_played`
- [common_events.lua L224–256](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L224-L256) : `ease_round`
- [state_events.lua L87–285](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/state_events.lua#L87-L285) : fin de round jusqu'à ROUND_EVAL
- [state_events.lua L290–337](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/state_events.lua#L290-L337) : `new_round`
- [state_events.lua L1135–1207](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/state_events.lua#L1135-L1207) : `evaluate_round` (total, bonus, intérêts)
- [card.lua L526–537](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L526-L537) : `set_debuff`
- [card.lua L564–657](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L564-L657) : `add_to_deck` / `remove_from_deck`, utilisés par Credit Card
- [card.lua L4625–4717](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L4625-L4717) : `Card.save` / `Card.load`

### Balatro Multiplayer (v1.0.5)

- [MPAPI generic_codes.lua L207–230](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/api/replay/generic_codes.lua#L207-L230) : format du BUY et replay
- [MPAPI generic_codes.lua L552–573](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/api/replay/generic_codes.lua#L552-L573) : le wrapper qui écrit le BUY avant d'appeler le handler précédent
- [MultiplayerAPI.json L8–16](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/MultiplayerAPI.json#L8-L16) : priorité de chargement −1000000
- [PvP replay_log.lua L1–18](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/lib/replay_log.lua#L1-L18) : alias vers `MPAPI.replay`
- [PvP replay_log_actions.lua L64–76](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/pvp_api/replay_log_actions.lua#L64-L76) : transport des opérations

### Lovely (v0.10.0)

- [README](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/README.md) : format du manifeste, `dump_lua`, `priority`, patches regex
- [loader.rs L30–48](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/loader.rs#L30-L48) : chargement de `lovely.toml` et de `lovely/*.toml`
- [regex.rs L87–112](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/regex.rs#L87-L112) : un match absent donne juste un warning
- [regex.rs L175–195](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/regex.rs#L175-L195) : interpolation des captures (`$prefix`)

### Lu aussi pendant la 0.1.3

- [API GitHub, dernière release Steamodded](https://api.github.com/repos/Steamodded/smods/releases/latest) : vérifier quelle était la dernière release publiée (26.1002.0)
- [API GitHub, dernière release Balatro Multiplayer](https://api.github.com/repos/Balatro-Multiplayer/BalatroMultiplayer/releases/latest) : redirige vers BalatroMultiplayerPvP v1.0.5
- [commit BalatroMultiplayerPvP a5aac88](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/commit/a5aac88ed508848f061a3d3e552b6f8920fb0a33) : commit de la release v1.0.5
- [Doc SMODS, starting_shop](https://docs.smods.dev/API%20Documentation/Calculate-Functions/#context-starting-shop) : contexte d'entrée en boutique, utilisé par la Credit Card
- [Doc SMODS, config](https://docs.smods.dev/Game%20Objects/API-Documentation/#config) : données propres à chaque carte dans `ability`, via `config.extra`
- [Steamodded dev, game_object.lua L53–79](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/src/game_object.lua#L53-L79) : préfixe des clés et refus des doublons
- [Steamodded dev, game_object.lua L228–275](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/src/game_object.lua#L228-L275) : `take_ownership` sur la branche dev
- [Steamodded dev, center.toml L489–513](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/lovely/center.toml#L489-L513) : hooks de cycle de vie, les branches natives de la Credit Card restent
- [Steamodded dev, better_calc.toml L1326–1336](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/lovely/better_calc.toml#L1326-L1336) : signal `starting_shop`, pas envoyé au rechargement d'une boutique
- [Steamodded dev, better_calc.toml L958–997](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/lovely/better_calc.toml#L958-L997) : évaluation `end_of_round` puis effets des cartes tenues
- [Steamodded dev, utils.lua L2324–2378](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/src/utils.lua#L2324-L2378) : cartes de fin de round, répétitions et évaluations individuelles
- [Steamodded dev, utils.lua L1309–1332](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/src/utils.lua#L1309-L1332) : `h_dollars` passe par `ease_dollars`
- [Vanilla, event.lua L122–195](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/engine/event.lua#L122-L195) : événements bloquants et file d'attente du jeu
- [Steamodded dev, better_calc.toml L911–922](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/lovely/better_calc.toml#L911-L922) : `round_eval` envoyé juste avant le calcul de fin de manche
- [Steamodded dev, better_calc.toml L846–909](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/lovely/better_calc.toml#L846-L909) : `calc_dollar_bonus` ajouté au total du cash out (les 25$ de LoanShark ne financent pas Overdue Rent le même round)
- [Steamodded dev, utils.lua L2192–2207](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/src/utils.lua#L2192-L2207) : `main_eval` pendant l'évaluation des Jokers, sur la branche dev
- [Steamodded dev, game_object.lua L3427–3431](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/src/game_object.lua#L3427-L3431) : sticker Rental en fin de round
- [Vanilla, card.lua L2271–2286](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2271-L2286) : perte du Rental et du Perishable
- [Vanilla, game.lua L652](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L652) : Steel (`h_x_mult = 1.5`), effet tenu pendant le scoring
- [Steamodded dev, better_calc.toml L145–178](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/lovely/better_calc.toml#L145-L178) : `get_chip_h_x_mult()` dans les effets des cartes tenues
- [Vanilla, button_callbacks.lua L55–65](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L55-L65) : argent disponible calculé avec `dollars - bankrupt_at`
- [Vanilla, button_callbacks.lua L2392–2479](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2392-L2479) : achat en boutique : la place est vérifiée avant l'emplacement
- [Steamodded dev, better_calc.toml L1265–1324](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/lovely/better_calc.toml#L1265-L1324) : `from_area`, `buying_self` puis `buying_card`
- [Steamodded dev, better_calc.toml L1295–1324](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/lovely/better_calc.toml#L1295-L1324) : flux d'ajout de la carte achetée
- [Vanilla, card.lua L369–384](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L369-L384) : prix de vente avec `extra_value`, prix d'achat minimum 1$ (cas de LoanShark à 0$)
- [Steamodded dev, center.toml L667–714](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/lovely/center.toml#L667-L714) : `set_cost_value` / `set_sell_value`
- [Steamodded dev, center.toml L577–588](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/lovely/center.toml#L577-L588) : hook `load` sur la branche dev
- [Vanilla, card.lua L506–518](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L506-L518) : Eternal et Perishable s'excluent
- [Vanilla, card.lua L4727–4770](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L4727-L4770) : `Card:remove`, retrait de la Pea absorbée
- [Steamodded dev, utils.lua L3079–3157](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/src/utils.lua#L3079-L3157) : destruction façon nourriture (`SMODS.destroy_cards`, `pinch_anim`)
- [Vanilla, game.lua L388–452](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L388-L452) : positions des sprites vanilla repris en placeholder (Credit Card, Gros Michel, Egg, Cloud 9, Turtle Bean)
- [PvP, MultiplayerPvP.json L15–20](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/MultiplayerPvP.json#L15-L20) : version 1.0.5 et dépendances du mod multi (MultiplayerAPI 1.0.2 minimum)
- [PvP, end_round.toml L7–35](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/lovely/end_round.toml#L7-L35) : fin de manche en multi : `game_over = false` en partie en ligne et en practice
- [PvP, end_round.toml L65–79](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/lovely/end_round.toml#L65-L79) : passage vers `ROUND_EVAL` en multi
- [PvP, rework-center.toml](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/lovely/rework-center.toml) : hooks `add_to_deck` / `remove_from_deck` côté mod multi
- [MPAPI main, MultiplayerAPI.json L8–16](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/1996fc56217bf0d9bc3da9642dcf792de46d8c79/MultiplayerAPI.json#L8-L16) : priorité de chargement (−1000000) et version 1.0.5
- [MPAPI main, generic_codes.lua L552–573](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/1996fc56217bf0d9bc3da9642dcf792de46d8c79/api/replay/generic_codes.lua#L552-L573) : le wrapper qui écrit le BUY avant d'appeler l'achat
- [MPAPI main, generic_codes.lua L207–230](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/1996fc56217bf0d9bc3da9642dcf792de46d8c79/api/replay/generic_codes.lua#L207-L230) : format du BUY et replay
- [MPAPI main, shop.lua L6–21](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/1996fc56217bf0d9bc3da9642dcf792de46d8c79/api/playback/shop.lua#L6-L21) : identifiant `buy_and_use` au replay
- [MPAPI main, driver.lua L61–85](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/1996fc56217bf0d9bc3da9642dcf792de46d8c79/api/playback/driver.lua#L61-L85) : le replay attend les événements bloquants avant l'action suivante
- [MPAPI main, driver.lua L362–389](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/1996fc56217bf0d9bc3da9642dcf792de46d8c79/api/playback/driver.lua#L362-L389) : même attente, suite
- [MPAPI main, recorder.lua L114–120](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/1996fc56217bf0d9bc3da9642dcf792de46d8c79/api/replay/recorder.lua#L114-L120) : l'enregistrement ne tourne qu'en lobby

## V0.1.4 — Correctif Greenish Pea

### Branche dev de Steamodded, regardée pour comparer

- Steamodded `main` 26.1104.0~dev-c, commit [`6916f1e5cebcd39c2bf7689c765026ae88753594`](https://github.com/Steamodded/smods/commit/6916f1e5cebcd39c2bf7689c765026ae88753594) ([version.lua L1](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/version.lua#L1) : `return "26.1104.0~dev-c"`)

### Code Steamodded (26.1002.0)

- [better_calc.toml L1923–1937](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L1923-L1937) : l'annulation `no_destroy`
- [booster.toml L389–456](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/booster.toml#L389-L456) : patch booster, dont [L389–412](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/booster.toml#L389-L412) (sélection moderne, `on_select`, `dont_dissolve`) et [L446–456](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/booster.toml#L446-L456) (vérification de place au SELECT)
- [center.toml L515–547](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/center.toml#L515-L547) : `select_to` et `from_area`
- [utils.lua L2639–2668](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L2639-L2668) : deuxième sélecteur, `can_select_from_booster`
- [utils.lua L375–454](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L375-L454) : `SMODS.create_card` et `SMODS.add_card`, ordre création, ajout, emplacement
- [utils.lua L4509–4542](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L4509-L4542) : `SMODS.copy_card` et `SMODS.add_to_deck`
- [core.lua L1–12](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/core.lua#L1-L12) : nom du chunk `=[SMODS _ "src/utils.lua"]`, nécessaire pour cibler ce fichier dans Lovely

### Code vanilla (source reconstruite)

- [button_callbacks.lua L2112–2119](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2112-L2119) : le sélecteur du pack, qui ne regarde que la place et l'édition
- [button_callbacks.lua L2155–2316](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2155-L2316) : `use_card`, la sélection complète (retrait du pack, ajout du Joker, choix restants)
- [common_events.lua L2082–2153](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L2082-L2153) : `create_card`, destination par défaut `G.jokers`
- [common_events.lua L2156–2180](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L2156-L2180) : `copy_card`, qui copie l'ability entière après `set_ability`
- [card.lua L2183–2240](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2183-L2240) : `Card:start_materialize`, qui laisse `dissolve` à 0 sur une carte bien vivante
- [card.lua L2130–2181](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2130-L2181) : `Card:start_dissolve`, qui pose aussi `dissolve=0` avant d'animer et de retirer la carte
- [cardarea.lua L32–64](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/cardarea.lua#L32-L64) : `CardArea:emplace`, le moment où la carte arrive dans la zone
- [card.lua L1415–1424](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1415-L1424) : Judgement
- [card.lua L2529–2543](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2529-L2543) : Riff-raff
- [tag.lua L131–147](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/tag.lua#L131-L147) : Top-up Tag
- [card.lua L1426–1452](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1426-L1452) : Ankh (tirage, deux événements, destructions, `copy_card`, retrait du Negative)
- [misc_functions.lua L1452–1485](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/misc_functions.lua#L1452-L1485) : `save_run`

### Balatro Multiplayer (v1.0.5)

- [MPAPI generic_codes.lua L576–605](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/api/replay/generic_codes.lua#L576-L605) : PACK_PICK, écrit avant la sélection avec la vraie position dans le pack
- [MPAPI generic_codes.lua L244–276](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/api/replay/generic_codes.lua#L244-L276) : écriture et replay du choix en pack, dont [L263–276](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/api/replay/generic_codes.lua#L263-L276) pour le replay
- [PvP trap_utils_programmed_illusion.lua L68–88](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/lib/trap_utils_programmed_illusion.lua#L68-L88) : le piège Programmed Illusion
- [PvP card_utils.lua L129–137](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/lib/card_utils.lua#L129-L137) : `PVP.is_phantom(card)`, garde facultative pour ne pas compter ces cartes non physiques

### Lu aussi pendant la 0.1.4

- [Vanilla, card.lua L1523–1588](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1523-L1588) : `can_use` / `check_use`, restrictions d'Ankh
- [Vanilla, card.lua L1523–1543](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1523-L1543) : vérifications générales et de place d'Ankh
- [Vanilla, card.lua L1581–1588](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1581-L1588) : `check_use` d'Ankh à slots pleins
- [Vanilla, card.lua L2371–2394](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2371-L2394) : Invisible Joker
- [Vanilla, button_callbacks.lua L2565–2629](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2565-L2629) : `end_consumeable`, fermeture d'un paquet
- [Steamodded, utils.lua L3874–3895](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L3874-L3895) : où va une carte selon son type et le paquet
- [Steamodded, edition.toml L210–220](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/edition.toml#L210-L220) : éditions appliquées dans `create_card`
- [Steamodded, booster.toml L413–432](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/booster.toml#L413-L432) : nettoyage à la fermeture d'un booster
- [Steamodded, better_calc.toml L1646–1665](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L1646-L1665) : nettoyage à la fermeture d'un booster, suite
- [Steamodded, better_calc.toml L2020–2031](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L2020-L2031) : patch Ankh, Eternal via `SMODS.is_eternal`
- [Steamodded, better_calc.toml L2020–2042](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L2020-L2042) : Ankh et Hex côte à côte, la différence sur `getting_sliced`
- [PvP, game.lua L10–16](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/overrides/game.lua#L10-L16) : le mod multi respecte `F_NO_SAVING`

## V0.2.1 — Hand Size Jokers

### Code vanilla (source reconstruite)

- [card.lua L2903–2932](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2903-L2932) : expiration naturelle de Turtle Bean (`h_size - h_mod <= 0`)
- [card.lua L3019–3037](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L3019-L3037) : Gros Michel → `pool_flags.gros_michel_extinct` / Cavendish
- [card.lua L976–981](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L976-L981) : `Card:get_chip_bonus` (nominal + bonus + `perma_bonus` ; Stone via `ability.bonus`)
- [card.lua L3068–3069](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L3068-L3069) : Hiker écrit `perma_bonus`
- [card.lua L2934–2943](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2934-L2943) et [L2371+](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2371) : Invisible Joker, compteur de rounds puis effet à la vente
- [card.lua L1599](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1599) : `selling_self` au moment de la vente
- [state_events.lua L355–377](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/state_events.lua#L355-L377) : `draw_from_deck_to_hand`, dont The Serpent (`hand_space = 3`) et le `delay(0.3)` juste après
- [state_events.lua L180–202](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/state_events.lua#L180-L202) : effets individuels held en `end_of_round` (Or / Sceau bleu / Mime)
- [common_events.lua L2027–2028](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L2027-L2028) : `yes_pool_flag` / `no_pool_flag` dans le pool
- [game.lua L452](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L452) : Turtle Bean vanilla `pos = {x=4,y=13}` (ancien placeholder Magical Bean, remplacé par AtlasVB)
- [game.lua L486](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L486) : Certificate `pos = {x=8,y=8}` (ancien placeholder Waiting Room, remplacé par AtlasVB)

### Steamodded (26.1002.0)

- [card_limit.toml L283–309](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/card_limit.toml#L283-L309) : rewrite de `draw_from_deck_to_hand` avec `cards_to_draw` / `hand_space`
- [card_limit.toml L312–335](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/card_limit.toml#L312-L335) : Serpent limité au refill (`DRAW_TO_HAND`)
- [better_calc.toml L1689–1721](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L1689-L1721) : Certificate / répartition des Sceaux (Purple, Gold, Blue, Red)
- [better_calc.toml L57+](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L57) : scoring via `get_chip_bonus` (aligné Big Hand)

### Balatro Multiplayer (v1.0.5)

- [turtle_bean.lua](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/objects/jokers/standard/turtle_bean.lua) : variante PvP de Turtle Bean

## V0.2.2 — Bundle Update

### Code vanilla (source reconstruite)

- [functions/common_events.lua](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua) : `create_card('Tarot_Planet', ...)` pour le pool natif Tarot + Planète, sans Spectrales (Packed Lunch) ; `unlock_card` pour la collection ; commentaire `--if pool is empty`, point d'insertion du poids ×1,5 de Greenish Pea, uniquement quand `_append == 'sho'`

### Outil pour les dessins

- **Aseprite** 1.2.21-dev (David & Gaspar Capello, Igara Studio) : logiciel de pixel art, pas de lien noté.

## V0.3.1 — Neon White

### Code vanilla (source reconstruite)

- [game.lua L681–684](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L681-L684) : paquets Spectraux (`cost` 4/4/6/8, `weight` 0.3/0.3/0.3/0.07, `extra` 2/2/4/4, `choose` 1/1/1/2)
- [UI_definitions.lua L239–297](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/UI_definitions.lua#L239-L297) : `G.UIDEF.use_and_sell_buttons`
- [card.lua L1640–1653](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1640-L1653) : `Card:can_sell_card`, mêmes verrous pour Discard
- [card.lua L369–385](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L369-L385) : `Card:set_cost`, valeur de vente forcée à 0 pour les Neon White
- [button_callbacks.lua L2218–2220](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2218-L2220) : `G.FUNCS.use_card` appelle `use_consumeable` puis envoie `using_consumeable` aux Jokers
- [card.lua L2413–2425](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2413-L2425) : Perkeo, qui passe par [copy_card, common_events.lua L2156–2167](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L2156-L2167)

### Steamodded (26.1002.0)

- [game_object.lua L1226–1274](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/game_object.lua#L1226-L1274) : `SMODS.ConsumableType`, nouvelle famille Neon White (`select_card = 'consumeables'` pour garder la carte prise dans un paquet)
- [game_object.lua L1618–1760](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/game_object.lua#L1618-L1760) : `SMODS.Booster`, les trois tailles de Neon White Pack
- [utils.lua L3232–3247](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L3232-L3247) : `SMODS.get_probability_vars` / `SMODS.pseudorandom_probability` ; les jets passent par là, donc Oops! All 6s s'applique : [L3235](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L3235) lance `mod_probability` et [listed_probabilities.toml L158–161](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/listed_probabilities.toml#L158-L161) fait le doublement
- [better_calc.toml L16](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L16) : contexte `initial_scoring_step`, tout début du scoring, avant cartes et Jokers

## V0.3.2 — Godspeed et Stomp

### Code vanilla (source reconstruite)

- [game.lua L419](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L419), [L488](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L488), [L512](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L512), [L505](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L505) : Runner, Throwback, Stuntman et Hit the Road, les quatre Jokers possibles du Discard de Godspeed
- [game.lua L547](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L547) : Temperance, créée par le Discard de Stomp
- [card.lua L2993–3005](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2993-L3005) : Gift Card, `extra_value` + `set_cost`
- [card.lua L1101–1104](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1101-L1104) : retour d'usage d'un Tarot vanilla, `tarot1` puis `juice_up(0.3, 0.5)` après 0,4 s

### Steamodded (26.1002.0)

- [utils.lua L451](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L451) : `SMODS.add_card`, pour les Jokers de Godspeed et la Temperance de Stomp

## V0.3.3 — Dominion, Fireball et Jesus's Asteroid

### Code vanilla (source reconstruite)

- [game.lua L588](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L588) : Black Hole, case `(9,3)` de l'atlas Tarot, reprise en placeholder pour Jesus's Asteroid
- [card.lua L1153–1176](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1153-L1176) : mise en scène de Black Hole (« All Hands », +1 niveau partout)
- [game.lua L580](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L580) : Immolate, créée par le Discard de Fireball, déjà dans les paquets Spectraux

### Steamodded (26.1002.0)

- Contextes de refill pour Dominion : [overrides.lua L2574](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/overrides.lua#L2574) (`press_play`), [better_calc.toml L1019](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L1019) (`pre_discard`), [better_calc.toml L1002](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L1002) (`setting_blind`)
- [card_limit.toml L91](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/card_limit.toml#L91) : patch SMODS de `CardArea:change_size`, pour le +1 taille de main du Discard de Dominion
- [utils.lua L4016](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L4016) : `SMODS.upgrade_poker_hands` (`level_up = -1`), pour le -1 niveau de Jesus's Asteroid (fonctionnement de la 0.3.3 ; en 0.4.2 elle bloque une main à la place)

### Balatro Multiplayer (v1.0.5)

- [core.lua L22–26](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/core.lua#L22-L26) : `PVP.LOBBY` et son `code`
- [asteroid.lua L42–65](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/objects/consumables/asteroid.lua#L42-L65) : Use de la Planète Asteroid, +1 dans `PVP.GAME.asteroids`
- [game_state.lua L4–57](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/ui/game/game_state.lua#L4-L57) : `Game:update_draw_to_hand`, envoi de la file à la première pioche d'une Blinde PvP (0 main jouée, 0 défausse)
- [nemesis.lua L124–127](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/objects/blinds/nemesis.lua#L124-L127) : `PVP.is_pvp_boss`, condition de la Blinde PvP
- [asteroid.lua L13–16](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/objects/consumables/asteroid.lua#L13-L16) et [L32–41](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/objects/consumables/asteroid.lua#L32-L41) : `PVP.broadcast_asteroid`, qui appelle `c_mp_asteroid:sync({})`, puis `receive` de `c_mp_asteroid` ; `sync` vient de `MPAPI.Consumable`. Mêmes filtres à la réception : [lobby_bridge.lua L59](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/pvp_api/lobby_bridge.lua#L59) et [L138](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/pvp_api/lobby_bridge.lua#L138)
- [core.lua L249](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/core.lua#L249) : `PVP.reset_game_states`
- [en-us.lua L789–797](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/localization/en-us.lua#L789-L797) : texte de l'Asteroid (« at start of PvP Blind »), même moment que Jesus's Asteroid

## V0.4.1 à V1.1.0

Pas de nouveau lien noté pour ces versions. Les versions de référence restent celles du haut (Steamodded 26.1002.0, Lovely v0.10.0, Balatro Multiplayer v1.0.5).
