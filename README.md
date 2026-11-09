# Hand Size Jokers 0.2.1 — Bundle Update

Première ébauche du groupe Hand Size. Huit Jokers autour du deck, de la taille de main et des cartes gardées. Les Debt Jokers restent ceux de la 0.1.4, **aucun token debt touché**. RNA et Big Hand existaient déjà depuis la 0.0.1 ; ils sont déplacés dans `hand_size_jokers.lua` et corrigés (détail plus bas). Descriptions en anglais. Aucun raccourci/debug gameplay ajouté.

## Installation dans le mod existant

Conserver l'ID/préfixe ; remplacer `assets/1x/AtlasVB.png` par la nouvelle version avec les sprites Hand Size :

1. Ajouter `hand_size_jokers.lua` à la racine du mod.
2. Remplacer `mod.lua`, `lovely.toml` et `manifest.json` (version **0.2.1**). `debt_jokers.lua` reste celui de la 0.1.4 ; ne pas charger deux packs debt.
3. Dans l'entrée principale, le chargement devient :

   ```lua
   SMODS.current_mod.vb_debt_options = {
       overdue_rent_cost = 8,
   }
   assert(SMODS.load_file('debt_jokers.lua'))()
   assert(SMODS.load_file('hand_size_jokers.lua'))()
   ```

4. Un seul `lovely.toml` : racine du mod **ou** `lovely/`, jamais les deux. Lovely 0.10.0 charge les deux emplacements. Fermer et relancer complètement le jeu.

Trois raccords Lovely s'ajoutent aux 11 debt déjà présents :

- **Turtle Bean vanilla** (`card.lua`) : pose `G.GAME.pool_flags.vb_turtle_expired` uniquement sur l'expiration naturelle, juste avant la destruction. Vente / destruction autre chemin = pas de flag.
- **Turtle Bean MultiplayerPvP** (si le mod est chargé) : même flag sur sa variante.
- **Loose Thread** (`functions/state_events.lua`) : après le calcul natif de `hand_space` / `cards_to_draw` (Serpent compris), avant le `delay(0.3)` et les événements SMODS. On ne remplace ni les déplacements de cartes ni l'EventManager.

Sans doute pas très optimal mais en partie solo ça tient. Si quelqu'un a plus propre pour dépasser le hand size sans casser la pioche native, je suis preneur.

## Huit Jokers

| Joker | Clé/type/coût | Effet |
|---|---|---|
| RNA | `rna`, Common, 3$ | `+2 Mult for each card in your deck above its starting size` + compteur `Currently +#1#`. Recalcul live via `#G.playing_cards - starting_deck_size`, aussi quand des cartes partent |
| Big Hand | `hand_size_chips`, Common, 4$ | `Each card held in hand gives its Chip value`. Passe par `get_chip_bonus` (Stone, Bonus, Hiker, `perma_bonus`…) ; Foil ajouté à part comme avant |
| Magical Bean | `magical_bean`, Rare, 9$ | Après pioche initiale / refill : détruit 1 carte aléatoire tenue. `+1` hand size toutes les 6 destructions **de ce** Joker. Pool seulement si Turtle Bean a expiré naturellement (`yes_pool_flag = vb_turtle_expired`) |
| Paper Kingdom | `paper_kingdom`, Uncommon, 7$ | `Stone Cards held in hand at end of round permanently gain X1.5 their Chip value`, arrondi à l'entier le plus proche. Timing Or / Sceau bleu ; Mime retrigger |
| Waiting Room | `waiting_room`, Uncommon, 6$ | Si hand size max ≤ 6 : cache une carte sans Sceau en début de Blinde. Toujours tenue à la victoire → révélée + Sceau aléatoire (Purple / Gold / Blue / Red, comme Certificate) |
| Packed Lunch | `packed_lunch`, Common, 5$ | `If no cards are held during scoring, fills empty consumable slots with random Tarot cards`. Après The Hook, avant refill |
| Loose Thread | `loose_thread`, Common, 4$ | Défausse d'exactement 1 carte → pioche **au moins** 2 (4 avec The Serpent), même au-delà du hand size. Garde le max entre la pioche native et ce minimum |
| Kamikaze | `kamikaze`, Uncommon, 7$ | Après 2 rounds (compteur façon Invisible Joker), le vendre : `-1` slot Joker et `+4` hand size **permanents**. Vente trop tôt = rien |

RNA / Big Hand / Paper Kingdom / Packed Lunch : Blueprint ok. Magical Bean / Waiting Room / Loose Thread / Kamikaze : non. Kamikaze n'est pas Eternal-compatible (logique, l'effet passe par la vente).

## Correctifs RNA et Big Hand (depuis 0.0.1)

- **RNA** : avant, cost 5$, texte « for each card add to the deck », maj seulement sur `playing_card_added` → le Mult restait trop haut après un retrait. Maintenant cost **3$**, recalcul à chaque scoring / tooltip. Une seule définition, plus dans `mod.lua`.
- **Big Hand** : avant, Uncommon 6$, valeurs en dur (Stone 50, Bonus +30…). Maintenant Common **4$**, `get_chip_bonus()` + Foil séparé. Debuff = 0 chip.

VAGABEAN et Jesus restent dans `mod.lua`, inchangés.

## Technicités à validés en design

- Magical Bean : destruction après `hand_drawn` en `DRAW_TO_HAND`, appliquée une fois en `SELECTING_HAND` → pas de boucle de refill. La hausse de hand size passe par un gain « silencieux » (`quiet_hand_gain`) pour ne pas piocher tout de suite. Compteur `eaten` / `hand_size` lié à la carte ; perdu à la vente. Plusieurs exemplaires = chacun son compteur.
- Paper Kingdom : nouveau total = `math.floor(get_chip_bonus() * 1.5 + 0.5)`, seule la différence va dans `perma_bonus` (×1.5 cumulatif entre Blindes, arrondi à chaque gain : 50 → 75 → 113 → 170). Mime / Sceau rouge rejouent l'individuel held `end_of_round`.
- Waiting Room : cible suivie par `sort_id` (survit mieux qu'un `playing_card` qui change). Quitter la main (défausse / jeu) annule sans retourner les face-down d'un Boss. Échec de Blinde : nettoyage sans Sceau. Plusieurs Waiting Room ne se disputent pas la même carte (`waiting_reserved`).
- Packed Lunch : réserve via `consumeable_buffer` le temps de créer les Tarots ; ne dépasse pas la limite. The Hook a déjà vidé la main avant `joker_main`.
- Loose Thread : flag `vb_loose_thread_draw` posé en `pre_discard` si exactement 1 carte et **pas** `context.hook` (donc pas sur la défausse forcée du Boss). `adjust_draw` prend `max(hand_space native, (Serpent ? 3 : 1) + count)`, borné au deck restant. Si la native est déjà plus large, on ne la réduit pas.
- Kamikaze : flag `spent` anti double-vente. Les ± slots / hand size restent après la vente, pour le reste de la run.
- Flag `vb_turtle_expired` : persistant pour la run, schéma Gros Michel → Cavendish. Inchangé si on vend Turtle Bean avant la fin.

## Sprites : AtlasVB

InokoriS sera en charge de la réalisation de la majorité des artworks à partir de maintenant. En attendant ces premiers progrès, des placeholders
ont été réalisé dans le but d'avoir plus facile à tester les différents jokers précités.
Les huit Hand Size passent maintenant par `atlas = 'vagabean_atlas'` (`AtlasVB.png`, cellules 71×95), fini les placeholders vanilla : Paper Kingdom `(0,0)`, Waiting Room `(1,0)`, Kamikaze `(2,0)`, Loose Thread `(3,0)`, Big Hand `(4,0)`, Packed Lunch `(5,0)`, RNA `(6,0)`, Magical Bean `(7,0)`. VAGABEAN fond `(2,8)` / âme `(2,9)` inchangé. Pour mettre à jour, remplacer l'ancien `AtlasVB.png` par le nouveau et relancer complètement le jeu. `2x` = cellules 142×190, même grille, pas encore créé.

## Ce que j'ai testé en partie (solo)

- RNA : j'ajoute des cartes au deck → le Mult monte ; j'en retire → il redescend. Plus le bug « reste bloqué haut » de la 0.0.1.
- Big Hand : Stone / Bonus / Foil / carte avec `perma_bonus` donnent bien leur valeur Chips réelle en main ; carte debuff = rien.
- Magical Bean : après expiration naturelle de Turtle Bean, il apparaît en pool Rare. Détruit 1 carte après pioche / refill, pas de repioche immédiate quand le hand size monte. Vente Turtle Bean avant la fin → Bean pas en pool.
- Paper Kingdom : Stone tenue en fin de Blinde gagne bien du permanent, valeur arrondie ; avec Mime, l'upgrade rejoue.
- Waiting Room : hand size max ≤ 6 → une carte se retourne ; toujours là à la victoire → Sceau. Je la défausse avant → pas de Sceau, et les face-down Boss restent tranquilles.
- Packed Lunch : main vide pendant le scoring (The Hook) → les slots libres se remplissent de Tarots. S'il reste des cartes en main → rien.
- Loose Thread : défausse d'1 carte → 2 piochées (4 avec The Serpent), même au-dessus du max. Une grosse pioche native n'est pas ramenée à 2.
- Kamikaze : vente avant 2/2 → rien ; après 2/2 → −1 slot Joker, +4 hand size pour la suite de la run.

Pas encore de vraie session multiplayer dédiée à ce groupe. Debt 0.1.4 inchangé.

## Pistes d'équilibrage pour la suite

Pas appliquées en 0.2.1, juste notées après retours de Nightmare qui a regardé les effets :

- **RNA** : peut-être passer Uncommon. Soit un truc façon Blue Joker (cartes **restantes** dans le deck), soit façon Idol : une carte random du deck qui change en fin de manche, `+5 Mult` par exemplaire dans le deck, mieux avec DNA.
- **Packed Lunch** : le Common se tient, mais un nerf possible serait 1 chance sur 2, et des consommables aléatoires **hors Spectrales** (Tarots + Planètes) au lieu de seulement Tarots.
- Le reste : faut vraiment les jouer en run avant de toucher aux chiffres.

Si ces pistes tiennent après de vraies parties, elles iront dans un patch suivant — pas ici.
