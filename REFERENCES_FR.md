# Debt Jokers 0.1.4 — Références du patch

Seulement les sources qui ont servi aux changements de la 0.1.4 (origine des Peas, booster, destruction, Programmed Illusion, raccords Lovely). Liens épinglés sur des commits précis, pas sur `main`.

Dernière mise à jour : 8 novembre 2026.

## Versions ciblées

| Composant | Release | Commit |
|---|---|---|
| Steamodded | [26.1002.0](https://github.com/Steamodded/smods/releases/tag/26.1002.0) | `af0fdb1eb2c9e191262c128bc88bbc4da991e12d` |
| Lovely | [v0.10.0](https://github.com/ethangreen-dev/lovely-injector/releases/tag/v0.10.0) | `85d4f0426021aea6ceaaa1d6503ba775e9ef54b3` |
| BalatroMultiplayerPvP | [v1.0.5](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/releases/tag/v1.0.5) | `a5aac88ed508848f061a3d3e552b6f8920fb0a33` |
| BalatroMultiplayerAPI | [v1.0.5](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/releases/tag/v1.0.5) | `958607d55c93375f859f2993423950af42ec85d3` |

Branche dev regardée pour comparer :
- Steamodded `main` 26.1104.0~dev-c, commit [`6916f1e5cebcd39c2bf7689c765026ae88753594`](https://github.com/Steamodded/smods/commit/6916f1e5cebcd39c2bf7689c765026ae88753594) ([version.lua L1](https://github.com/Steamodded/smods/blob/6916f1e5cebcd39c2bf7689c765026ae88753594/version.lua#L1) : `return "26.1104.0~dev-c"`).

Pour le code vanilla : [balatro-src-reverse-engineering](https://github.com/balatro-src/balatro-src-reverse-engineering/commit/3a42f6133a0efd0d41483d000d25dc96c77d53c9), commit `3a42f6133a0efd0d41483d000d25dc96c77d53c9`. C'est une source reconstruite publique, **pas officielle**. Pratique pour lire le code, mais ça ne remplace pas le vrai binaire.

## Code vanilla (source reconstruite)

- [button_callbacks.lua L2112–2119](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2112-L2119) : le sélecteur du pack, qui ne regarde que la place et l'édition. C'est l'origine du SELECT grisé.
- [button_callbacks.lua L2155–2316](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/button_callbacks.lua#L2155-L2316) : `use_card`, la sélection complète (retrait du pack, ajout du Joker, choix restants).
- [common_events.lua L2082–2153](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L2082-L2153) : `create_card`, destination par défaut `G.jokers`.
- [common_events.lua L2156–2180](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/functions/common_events.lua#L2156-L2180) : `copy_card`, qui copie l'ability entière après `set_ability`.
- [card.lua L2183–2240](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2183-L2240) : `Card:start_materialize`, qui laisse `dissolve` à 0 sur une carte bien vivante.
- [card.lua L2130–2181](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2130-L2181) : `Card:start_dissolve`, qui pose aussi `dissolve=0` avant d'animer et de retirer la carte. 0 ne distingue donc pas une carte vivante d'une carte qui meurt.
- [cardarea.lua L32–64](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/cardarea.lua#L32-L64) : `CardArea:emplace`, le moment où la carte arrive dans la zone.
- [card.lua L1415–1424](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1415-L1424) : Judgement.
- [card.lua L2529–2543](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L2529-L2543) : Riff-raff.
- [tag.lua L131–147](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/tag.lua#L131-L147) : Top-up Tag.
- [card.lua L1426–1452](https://github.com/balatro-src/balatro-src-reverse-engineering/blob/3a42f6133a0efd0d41483d000d25dc96c77d53c9/card.lua#L1426-L1452) : Ankh (tirage, deux événements, destructions, `copy_card`, retrait du Negative).

## Steamodded (26.1002.0)

- [better_calc.toml L1923–1937](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/better_calc.toml#L1923-L1937) : l'annulation `no_destroy`. Le marqueur de destruction de Pea est posé juste après, donc une destruction annulée ne marque rien.
- [booster.toml L389–456](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/booster.toml#L389-L456) : patch booster, dont [L389–412](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/booster.toml#L389-L412) (sélection moderne, `on_select`, `dont_dissolve`) et [L446–456](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/booster.toml#L446-L456) (vérification de place au SELECT).
- [center.toml L515–547](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/lovely/center.toml#L515-L547) : `select_to` et `from_area`.
- [utils.lua L2639–2668](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L2639-L2668) : deuxième sélecteur, `can_select_from_booster`.
- [utils.lua L375–454](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L375-L454) : `SMODS.create_card` et `SMODS.add_card`, ordre création, ajout, emplacement.
- [utils.lua L4509–4542](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/utils.lua#L4509-L4542) : `SMODS.copy_card` et `SMODS.add_to_deck`.
- [core.lua L1–12](https://github.com/Steamodded/smods/blob/af0fdb1eb2c9e191262c128bc88bbc4da991e12d/src/core.lua#L1-L12) : nom du chunk `=[SMODS _ "src/utils.lua"]`, nécessaire pour cibler ce fichier dans Lovely.

## Balatro Multiplayer (v1.0.5)

- [MPAPI generic_codes.lua L576–605](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/api/replay/generic_codes.lua#L576-L605) : PACK_PICK, écrit avant la sélection avec la vraie position dans le pack.
- [MPAPI generic_codes.lua L244–276](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/api/replay/generic_codes.lua#L244-L276) : écriture et replay du choix en pack, dont [L263–276](https://github.com/Balatro-Multiplayer/BalatroMultiplayerAPI/blob/958607d55c93375f859f2993423950af42ec85d3/api/replay/generic_codes.lua#L263-L276) pour le replay.
- [PvP trap_utils_programmed_illusion.lua L68–88](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/lib/trap_utils_programmed_illusion.lua#L68-L88) : le piège Programmed Illusion. Sa fausse carte n'est jamais ajoutée aux Jokers, et c'est voulu, donc le pack la laisse à ce code sans tenter de fusion.
- [PvP card_utils.lua L129–137](https://github.com/Balatro-Multiplayer/BalatroMultiplayerPvP/blob/a5aac88ed508848f061a3d3e552b6f8920fb0a33/lib/card_utils.lua#L129-L137) : `PVP.is_phantom(card)`, garde facultative pour ne pas compter ces cartes non physiques.

## Lovely (v0.10.0)

- [loader.rs L30–48](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/loader.rs#L30-L48) : chargement de `lovely.toml` et de `lovely/*.toml`.
- [regex.rs L87–112](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/regex.rs#L87-L112) : un match absent donne juste un warning. C'est pour ça que le Lua vérifie lui-même les 11 marqueurs (4 achat, 6 origine, 1 destruction) et refuse de charger s'il en manque un.
- [regex.rs L175–195](https://github.com/ethangreen-dev/lovely-injector/blob/85d4f0426021aea6ceaaa1d6503ba775e9ef54b3/crates/lovely-core/src/patch/regex.rs#L175-L195) : interpolation des captures (`$prefix`).
