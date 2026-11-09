# Hand Size Jokers 0.2.1 — Références du patch

Seulement les sources qui ont servi au groupe Hand Size (RNA / Big Hand déplacés + 6 nouveaux Jokers, 3 raccords Lovely). Liens épinglés sur des commits précis, pas sur `main`. Les références Debt 0.1.4 restent valables pour le pack debt inchangé ; elles ne sont pas recopiées ici.

Dernière mise à jour : 9 novembre 2026.

## Versions ciblées

| Composant | Release | Commit |
|---|---|---|
| Steamodded | [26.1002.0](https://github.com/Steamodded/smods/releases/tag/26.1002.0) | `af0fdb1eb2c9e191262c128bc88bbc4da991e12d` |
| Lovely | [v0.10.0](https://github.com/ethangreen-dev/lovely-injector/releases/tag/v0.10.0) | `85d4f0426021aea6ceaaa1d6503ba775e9ef54b3` |
| BalatroMultiplayerPvP | [v1.0.5](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/releases/tag/v1.0.5) | `a5aac88ed508848f061a3d3e552b6f8920fb0a33` |

Branche dev regardée pour comparer :
- Steamodded `main` 26.1104.0~dev-c, commit [`6916f1e5cebcd39c2bf7689c765026ae88753594`](https://github.com/Steamodded/smods/commit/6916f1e5cebcd39c2bf7689c765026ae88753594).

Code vanilla : [balatro-src-reverse-engineering](https://github.com/balatro-src/balatro-src-reverse-engineering/commit/3a42f6133a0efd0d41483d000d25dc96c77d53c9), commit `3a42f6133a0efd0d41483d000d25dc96c77d53c9`. Source reconstruite publique, **pas officielle**. Pratique pour lire, ça ne remplace pas le vrai binaire.

## Code vanilla (source reconstruite)

- [card.lua L2903–2932](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2903-L2932) : expiration naturelle de Turtle Bean (`h_size - h_mod <= 0`). C'est le seul endroit où le pack pose `vb_turtle_expired`.
- [card.lua L3019–3037](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L3019-L3037) : Gros Michel → `pool_flags.gros_michel_extinct` / Cavendish. Modèle du flag Magical Bean.
- [card.lua L976–981](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L976-L981) : `Card:get_chip_bonus` (nominal + bonus + `perma_bonus` ; Stone via `ability.bonus`). Base de Big Hand et du gain Paper Kingdom.
- [card.lua L3068–3069](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L3068-L3069) : Hiker écrit `perma_bonus`. Même champ que Paper Kingdom (on y ajoute l'écart entre l'ancien total et le nouveau total arrondi).
- [card.lua L2934–2943](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2934-L2943) et [L2371+](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2371) : Invisible Joker, compteur de rounds puis effet à la vente. Schéma Kamikaze.
- [card.lua L1599](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1599) : `selling_self` au moment de la vente.
- [state_events.lua L355–377](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/state_events.lua#L355-L377) : `draw_from_deck_to_hand`, dont The Serpent (`hand_space = 3`) et le `delay(0.3)` juste après. Point d'insertion de `VB_HAND_SIZE_021.adjust_draw`.
- [state_events.lua L180–202](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/state_events.lua#L180-L202) : effets individuels held en `end_of_round` (Or / Sceau bleu / Mime). Timing Paper Kingdom.
- [common_events.lua L2027–2028](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L2027-L2028) : `yes_pool_flag` / `no_pool_flag` dans le pool.
- [game.lua L452](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L452) : Turtle Bean vanilla `pos = {x=4,y=13}` (ancien placeholder Magical Bean, remplacé par AtlasVB).
- [game.lua L486](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/game.lua#L486) : Certificate `pos = {x=8,y=8}` (ancien placeholder Waiting Room, remplacé par AtlasVB).

## Steamodded (26.1002.0)

- [card_limit.toml L283–309](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/card_limit.toml#L283-L309) : rewrite de `draw_from_deck_to_hand` avec `cards_to_draw` / `hand_space`. Loose Thread s'accroche **après** ce calcul, avant `delay(0.3)`.
- [card_limit.toml L312–335](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/card_limit.toml#L312-L335) : Serpent limité au refill (`DRAW_TO_HAND`).
- [better_calc.toml L1689–1721](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L1689-L1721) : Certificate / répartition des Sceaux (Purple, Gold, Blue, Red). Waiting Room tire dans la même liste.
- [better_calc.toml L57+](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L57) : scoring via `get_chip_bonus` (aligné Big Hand).

## Balatro Multiplayer (v1.0.5)

- [turtle_bean.lua](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/objects/jokers/standard/turtle_bean.lua) : variante PvP de Turtle Bean. Même condition `h_size - h_mod <= 0` ; le patch Lovely `pattern` y pose aussi `vb_turtle_expired` si MultiplayerPvP est chargé. Chunk Lovely : `=[SMODS MultiplayerPvP "objects/jokers/standard/turtle_bean.lua"]`.

## Lovely (v0.10.0)

- [loader.rs L30–48](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/loader.rs#L30-L48) : charge `lovely.toml` **et** `lovely/*.toml` → un seul emplacement pour le fichier du pack.
- [regex.rs L87–112](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/regex.rs#L87-L112) : match absent = warning seulement. Les seams debt gardent leur garde Lua ; les 3 seams Hand Size sont ajoutées dans le même `lovely.toml`.

## Design software for pixel art

- **Asprite** : 1.2.21-dev by David & Gaspar Capello -- Igara Studio --
