# Hand Size Jokers 0.2.2 — Bundle Update

Petit patch d'équilibrage et de juice, depuis la 0.2.1. Descriptions toujours en anglais. Aucun raccourci/debug gameplay ajouté.

## Installation dans le mod existant

Même base que la 0.2.1. Remplacer `hand_size_jokers.lua`, `debt_jokers.lua`, `lovely.toml` et `manifest.json` (version **0.2.2**). `mod.lua` et `AtlasVB.png` ne changent pas. Un seul `lovely.toml` : racine du mod **ou** `lovely/`, jamais les deux. Fermer et relancer complètement le jeu.

Deux ajouts Lovely :

- Les raccords **Turtle Bean** (vanilla et MultiplayerPvP) appellent aussi le déblocage de Magical Bean, toujours seulement sur l'expiration naturelle.
- **Greenish Pea** (`functions/common_events.lua`) : une fois le Joker possédé dans la run, son poids dans le pool Commun de la boutique passe à ×1,5. Le raccord ne touche que le pool shop.

## Ce qui change

| Joker | Clé/type/coût | Changement |
|---|---|---|
| RNA | `rna`, Common, **5$** | Cible le rang le plus présent dans le deck (sans seals, éditions, enchantements ni couleur ; les Pierres ne comptent pas). `+3 Mult` par exemplaire au-delà de 4. Ex. 8 Rois et 7 Dames → les Rois, **+12 Mult**. Aucun rang au-dessus de 4 (deck de base compris) → **+0**. À égalité, tirage au hasard parmi les ex aequo ; la cible reste tant qu'elle fait partie des maximums. Compteur `Rank: #1#, currently +#2# Mult` |
| Paper Kingdom | `paper_kingdom`, Uncommon, 7$ | Gigote à chaque déclenchement. Pas de texte en plus, le message reste sur la Pierre |
| Packed Lunch | `packed_lunch`, Common, 5$ | Mêmes conditions, mais remplit les slots vides avec des consommables tirés au hasard parmi les **Tarots et les Planètes** (pas de Spectrales). Message `+N` en violet |
| Magical Bean | `magical_bean`, Rare, 9$ | La hand size gagnée est **permanente** : elle reste après vente ou destruction. Verrouillé dans la collection, condition `Eat a Bean to Unlock this Joker`. Se débloque quand Turtle Bean expire naturellement. La règle de pool ne change pas |
| Kamikaze | `kamikaze`, Uncommon, 7$ | On ne le vend plus pour l'effet. Après 2 rounds, il s'autodétruit tout seul en fin de manche : message **KABOOM** sur fond rouge, même pincement que Gros Michel, puis `-1` slot Joker et `+4` hand size permanents. Le vendre ne fait rien de spécial |
| Greenish Pea | `greenish_pea`, Common, 2$ | Quand une Pea possédée en absorbe une autre, elle gigote et affiche un texte selon son Mult : 10–19 `mhhh`, 20–29 `mooore !`, 30 et plus `MORE PEA !` (rien en dessous de 10). Ça marche aussi pour une fusion venant d'un booster. Une fois possédée au moins une fois dans la run, elle apparaît **1,5×** plus souvent en boutique qu'un Commun normal |

Les autres Jokers ne bougent pas. Blueprint inchangé : RNA / Big Hand / Paper Kingdom / Packed Lunch / Greenish Pea ok. Magical Bean / Waiting Room / Loose Thread / Kamikaze non. Kamikaze toujours pas Eternal-compatible.

## Technicités à valider en design

- RNA : le rang est lu via `base.value` ; les cartes sans rang (`has_no_rank`, dont les Pierres) sont ignorées. Recalcul à l'ajout, à la sélection du Blind, en fin de manche et au scoring, jamais dans le tooltip. Un Blueprint copie le Mult depuis les comptes, sans choisir la cible. Hors partie, la description affiche `None / +0`.
- Magical Bean : plus de retrait de hand size à la vente. Les copies (Ankh, Invisible) ne redonnent pas la taille déjà gagnée. Comme en vanilla, le déblocage ne se fait pas en run seedée ni en défi : le Bean n'y apparaît que s'il est déjà débloqué sur le profil.
- Kamikaze : explose à la fin de sa 2e manche. Une seule fois, ignore Blueprint / retrigger / game over. L'effet s'applique seulement si la destruction a bien lieu.
- Greenish Pea : les messages passent par la fusion, donc tous les stacks. Le flag `vb_pea_owned` est posé à l'ajout et à la fusion. Le poids ×1,5 réordonne le pool shop : une fois la Pea possédée, les boutiques d'une même seed peuvent différer, y compris entre les deux joueurs en multi. La transaction d'achat et le BUY multi ne changent pas.

## Sprites : AtlasVB

Inchangés depuis la 0.2.1. InokoriS reste en charge de la majorité des artworks.

## Ce que j'ai testé en partie (solo)

- RNA : 8 Rois et 7 Dames → cible les Rois, +12 Mult. Deck de base → reste à 0. Un rang qui dépasse prend la cible ; à égalité, ça ne saute pas tout seul à chaque scoring.
- Paper Kingdom : la Pierre s'upgrade toujours, et le Joker gigote.
- Packed Lunch : main vide au scoring → les slots libres se remplissent de Tarots ou de Planètes, jamais de Spectrales.
- Magical Bean : je vends le Joker, la hand size reste. Après une expiration naturelle de Turtle Bean, il se débloque dans la collection.
- Kamikaze : à la fin du 2e round, KABOOM, −1 slot, +4 hand size pour la suite de la run. Le vendre avant ne fait rien de spécial.
- Greenish Pea : une fusion à 15 Mult affiche `mhhh`, à 25 `mooore !`, à 30 `MORE PEA !`. Après en avoir eu une, je la recroise un peu plus souvent en shop.

Pas encore de vraie session multiplayer dédiée à ce patch.
