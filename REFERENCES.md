# Hand Size Jokers 0.2.2 — Références du patch

Seulement les sources ajoutées pour ce patch (rework RNA, juice, autodestuction de Kamikaze, déblocage Magical Bean, poids shop de la Pea, pool Tarot + Planète). Les références 0.2.1 restent valables pour le reste ; elles ne sont pas recopiées ici.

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

- [card.lua L2903–2932](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2903-L2932) : expiration naturelle de Turtle Bean. Le déblocage de Magical Bean (`unlock_card`) est appelé au même endroit que `vb_turtle_expired`.
- L'autodestruction de Kamikaze reprend le pincement de Gros Michel via `SMODS.pinch_and_remove`, avec le message `KABOOM` en `G.C.RED` à la place de `EATEN`.
- [functions/common_events.lua](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua) : `create_card('Tarot_Planet', ...)` pour le pool natif Tarot + Planète, sans Spectrales (Packed Lunch) ; `unlock_card` pour la collection ; commentaire `--if pool is empty`, point d'insertion du poids ×1,5 de Greenish Pea, uniquement quand `_append == 'sho'`.
- [state_events.lua L180–202](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/state_events.lua#L180-L202) : effets individuels held en `end_of_round` (Or / Sceau bleu / Mime). Timing inchangé de Paper Kingdom, qui y ajoute seulement son juice.

## Steamodded (26.1002.0)

- `SMODS.has_no_rank` : RNA ignore les cartes sans rang, dont les Pierres.
- `SMODS.destroy_cards` / `SMODS.pinch_and_remove` : destruction de Kamikaze sur le même pincement que Gros Michel.
- `create_card('Tarot_Planet', ...)` : inchangé côté SMODS, toujours sans Spectrales.

## Balatro Multiplayer (v1.0.5)

- [turtle_bean.lua](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/objects/jokers/standard/turtle_bean.lua) : même condition `h_size - h_mod <= 0` ; le raccord pose `vb_turtle_expired` et appelle aussi le déblocage de Magical Bean si MultiplayerPvP est chargé.

## Lovely (v0.10.0)

- [loader.rs L30–48](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/loader.rs#L30-L48) : charge `lovely.toml` **et** `lovely/*.toml` → un seul emplacement pour le fichier du pack.
- [regex.rs L87–112](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/regex.rs#L87-L112) : match absent = warning seulement. Les seams Debt restent, les raccords Turtle Bean gagnent l'appel au déblocage, et un raccord shop s'ajoute pour le poids de la Pea.

## Design software for pixel art

- **Aseprite** : 1.2.21-dev by David & Gaspar Capello -- Igara Studio --
