# Neon White 0.3.x — De la 0.3.1 à la 0.3.3

Tout ce qui a bougé depuis la 0.2.2 avec la série **Neon White** : un nouveau type de consommable à usages multiples, son cadre commun, puis les cartes ajoutées au fil des versions. Les descriptions des cartes restent en anglais. Les Jokers Debt et Hand Size ne bougent pas, et il n'y a ni raccourci ni debug gameplay.

- **0.3.1** : le cadre Neon White, les paquets, **Elevate** et **Purify**.
- **0.3.2** : **Godspeed** et **Stomp**, retour sonore et visuel à l'utilisation, place libérée par la carte défaussée.
- **0.3.3** : **Dominion**, **Fireball** et la Spectrale **Jesus's Asteroid**.

## Installation dans le mod existant

Même base que la 0.2.2. Ajouter `neon_white.lua` à la racine du mod, remplacer `mod.lua` (charge le nouveau fichier) et `manifest.json` (version **0.3.3**). `debt_jokers.lua`, `hand_size_jokers.lua`, `lovely.toml` et `AtlasVB.png` ne changent pas, pas de nouveau raccord Lovely. Sur toute la série, seuls `neon_white.lua`, `manifest.json` et l'atlas `NeonWhite.png` changent après la 0.3.1.

Atlas Neon White, à mettre **obligatoirement** aux deux endroits, nom et casse exacts :

- `assets/1x/NeonWhite.png`
- `assets/2x/NeonWhite.png`

Sans ces deux fichiers, le jeu crash au lancement (`Failed to collect file data for Atlas vb_neon_white_atlas`). Si tu viens de la 0.3.1, remplace bien les deux : l'atlas a gagné une deuxième ligne. Fermer et relancer complètement le jeu.

Fireball et Jesus's Asteroid ne servent qu'en partie en ligne, avec le mod Multiplayer 1.x. Sans lui, le reste du mod marche normalement.

## La famille Neon White (cadre commun, 0.3.1)

- Consommable à part, distinct des Tarots, Planètes et Spectrales. Prend un slot consommable comme les autres.
- **4$** en boutique. Pas d'unlock : elles sont juste non découvertes au début, comme toutes les cartes.
- **Neon White Pack / Jumbo / Mega** : mêmes prix, poids, tailles et nombre de choix que les paquets Spectraux vanilla. La carte choisie dans un paquet part dans les slots consommables pour être gardée, pas utilisée tout de suite.
- Deux boutons seulement : **Use** et **Discard**. Les cartes Neon White ne se vendent pas.
- **Use** : cliquable autant de fois que la carte a d'usages, seulement pendant une Blinde sauf exception indiquée sur la carte (Stomp). Chaque usage dépense une charge. À 0 usage, la carte disparaît, sans effet de défausse.
- **Discard** : prend la place de Vendre, ne rapporte **aucun argent**. Consomme toute la carte, même s'il restait des usages, et déclenche son effet de défausse, en général un jet de chance qui peut rater (`Nope!`). Possible aussi en boutique.
- Bonus « next hand » : ils se cumulent sur la même prochaine main et passent tout au début du scoring, **avant** les cartes jouées et les Jokers. Si aucune main n'est jouée après (victoire sur la main en cours), le bonus attend la Blinde suivante.

## Ajouté ou changé, version par version

### 0.3.1

- Le cadre ci-dessus, les trois tailles de Neon White Pack et le nouvel atlas.
- **Elevate** et **Purify**, utilisables seulement pendant une Blinde.

### 0.3.2

- **Godspeed** et **Stomp**.
- Bonus X dans le « next hand » : les bonus plats passent d'abord, le X ensuite. Godspeed + Elevate sur la même main : **(Mult + 2) × 1,25**. Deux Godspeed s'additionnent : **X1,5**.
- Retour sonore et visuel à chaque Use (son, petite secousse et texte sur la carte) pour Elevate, Purify et Godspeed, puis Dominion et Fireball en 0.3.3. Stomp, lui, affiche `Val Up` sur le Joker ciblé.
- Place libre pour un Discard qui crée un consommable (Stomp, puis Fireball en 0.3.3) : la carte défaussée libère sa propre place, sauf si elle est Negative. Godspeed demande toujours une place Joker.
- Stomp, corrections : Use à tout moment, en Blinde ou non ; Discard en un seul jet ; Oops! All 6s s'applique à ses deux chances.
- Atlas : deuxième ligne avec les vrais dessins de Godspeed et Stomp.

### 0.3.3

- **Dominion** (solo et multi).
- **Fireball**, seulement en multijoueur.
- **Jesus's Asteroid**, nouvelle Spectrale, seulement en multijoueur.
- Fireball profite aussi de la place libérée.
- Dominion : texte `Once per draw`.
- Atlas : vrais dessins de Dominion et Fireball sur la deuxième ligne.

## Les cartes

| Carte | Clé/usages | Use | Discard |
|---|---|---|---|
| Elevate | `c_vb_elevate`, **5** usages | `+2 Mult on your next hand` | `1 in 2 chance to gain +1 hand`. Pendant une Blinde : tout de suite. Possible en boutique : l'effet est reporté à la Blinde suivante |
| Purify | `c_vb_purify`, **10** usages | `+20 Chips on your next hand` | `1 in 2 chance to gain +1 discard`. Pendant une Blinde : tout de suite, même à 0 défausse (ça en redonne une). Possible en boutique : l'effet est reporté à la Blinde suivante |
| Godspeed | `c_vb_godspeed`, **4** usages | `X1.25 Mult on your next hand, before played cards and Jokers` | `create one of Runner, Throwback, Stuntman or Hit the Road` (`Must have room`, place Joker). Pas de jet, toujours un Joker |
| Stomp | `c_vb_stomp`, **6** usages | `Selected Joker gains $1 of sell value`. À tout moment, en Blinde ou non, avec exactement un Joker sélectionné (`Val Up`) | `1 in 4 chance to create Temperance, or 1 in 4 chance to lose $5`. Sinon `Nope!` (`Must have room if Negative`) |
| Dominion | `c_vb_dominion`, **4** usages | `Reveal the next 3 cards you will draw, until you play or discard` (`Once per draw`) | `1 in 3 chance for +1 hand size until the end of the Ante` |
| Fireball | `c_vb_fireball`, **3** usages, multi seulement | `Send 1 Asteroid to your opponent` | `1 in 4 chance to create Jesus's Asteroid, or 1 in 8 chance to create Immolate`. Sinon `Nope!` (`Must have room if Negative`) |

Raté = `Nope!`. Plusieurs Discard = plusieurs jets séparés. Oops! All 6s double les chances des Discard à chance (pas Godspeed, qui n'a pas de jet), dont Temperance et la perte de 5$ de Stomp, et les deux chances de Fireball.

### Précisions par carte

- **Godspeed** : chaque Use ajoute X1,25 à la prochaine main ; deux Godspeed donnent X1,5, pas X1,5625.
- **Stomp** : le Discard est un seul jet à trois issues (Temperance, -5$ ou rien), jamais deux à la fois. Le -5$ n'a pas de garde-fou contre la dette.
- **Dominion** : Use seulement en Blinde, une fois par pioche. Les 3 prochaines cartes du paquet s'affichent sur la zone de jeu, en copies qu'on ne peut ni cliquer ni déplacer. L'aperçu disparaît dès qu'on joue ou défausse. Plusieurs Dominion partagent le même aperçu.
- **Dominion, Discard** : en cas de réussite, +1 taille de main jusqu'au Boss de l'Ante en cours. Réussi en boutique après un Boss : jusqu'au Boss de l'Ante suivante. La carte en plus arrive à la prochaine pioche, pas tout de suite.
- **Fireball** : n'apparaît qu'en partie en ligne, jamais en solo ni en practice. Use seulement en Blinde. Chaque Use met un Asteroid dans la même file que la Planète Asteroid du mod Multiplayer (`+1 Asteroid`) ; ils partent au début de la prochaine Blinde PvP. Immolate est la Spectrale vanilla, déjà présente dans les paquets Spectraux.

## Jesus's Asteroid (Spectrale, 0.3.3)

| Carte | Clé | Prix | Use |
|---|---|---|---|
| Jesus's Asteroid | `c_vb_jesus_asteroid` | **4$** | `Remove 1 level from all of your opponent's poker hands at the start of the next PvP Blind` |

- Seulement en multijoueur. Elle sort partout comme une Spectrale normale (paquets Spectraux, Sixth Sense, Séance, Ghost Deck, Spectral Tag…), et aussi du Discard de Fireball.
- S'utilise à tout moment, même hors Blinde.
- Au Use, elle affiche `Queued!` et se met en file. Au début de la prochaine Blinde PvP, l'adversaire perd 1 niveau sur toutes ses mains au-dessus de 0, même celles pas encore découvertes. Une main de niveau 1 descend à 0, jamais en dessous.
- Les deux joueurs doivent avoir VagaBean. Sinon, l'adversaire prend un Asteroid normal à la place.

## Détails techniques

- Bonus next hand stocké dans `G.GAME.vb_nw_next`, appliqué sur `context.initial_scoring_step` puis remis à zéro. Les X s'additionnent (`xmult + 0.25`), puis passent dans `extra` après les bonus plats.
- Jets par `SMODS.pseudorandom_probability` / `SMODS.get_probability_vars`, d'où l'effet de Oops! All 6s. Stomp et Fireball : un seul `pseudorandom` pour toutes les issues ; si Oops! fait dépasser 1 à la somme des chances, elles sont ramenées à proportion et `Nope!` disparaît.
- Discard suit les mêmes verrous que Vendre (`can_sell_card`). Une destruction ou une disparition sans passer par Discard ne déclenche rien. La valeur de vente est forcée à 0.
- Place libre : Godspeed demande une place Joker ; Stomp et Fireball une place consommable, où la carte défaussée compte comme libérée sauf si elle est Negative.
- +1 main / +1 défausse hors Blinde : via `round_bonus.next_hands` / `round_bonus.discards`, comme les bonus vanilla de la Blinde suivante.
- Stomp : même mécanisme que Gift Card, `extra_value` +1 puis `set_cost`.
- Dominion : refill = main jouée, défausse ou nouvelle Blinde (`press_play`, `pre_discard`, `setting_blind`). Le dessus du paquet est la fin de `G.deck.cards`. Le +1 taille de main passe par `G.hand:change_size`, avec le même gain discret que Magical Bean (pas de pioche immédiate), et se retire quand le Boss de l'Ante tombe.
- Multijoueur : table `PVP` (ou `MP` pour les anciennes versions). Fireball est dans le pool seulement si un lobby est ouvert (`LOBBY.code`), donc rien en practice.
- Jesus's Asteroid : file `PVP.GAME.vb_jesus_asteroids`, envoyée à la première pioche d'une Blinde PvP (0 main jouée, 0 défausse), au même moment que la file des Asteroids. L'envoi passe par la synchro de `c_mp_asteroid` avec un marqueur ; côté réception, mêmes filtres que l'Asteroid d'origine (bye, cible), puis -1 niveau via `SMODS.upgrade_poker_hands`. La file vit dans `PVP.GAME`, donc elle se vide avec le reset de partie du mod Multiplayer.
- Jesus (le Joker `j_vb_jesus`) : toujours `+$3` sur Use seulement. Discard n'est pas un usage, donc pas d'argent.
- Perkeo : la copie garde les usages **restants** de l'original, pas le max.
- Packed Lunch reste sur Tarots + Planètes, il ne crée pas de Neon White.

## Sprites : NeonWhite

Atlas `neon_white_atlas` (`NeonWhite.png`, cellules 71×95, 142×190 en 2x). `AtlasVB.png` inchangé.

- Ligne 0 : Elevate `(0,0)`, Purify `(1,0)`, Neon White Pack `(2,0)` et `(3,0)`, Jumbo `(4,0)`, Mega `(5,0)`.
- Ligne 1 : Godspeed `(0,1)`, Stomp `(1,1)`, Dominion `(2,1)`, Fireball `(3,1)`.

Placeholders restants :

- **Jumbo et Mega Neon White Pack** : dessin marqué PLACE HOLD. Les paquets normaux ont leur dessin.
- **Jesus's Asteroid** : sprite vanilla de Black Hole (atlas Tarot, case `(9,3)`) en attendant son propre dessin.

## Ce que j'ai testé en partie (solo)

### 0.3.1

- Boutique : Elevate et Purify à 4$. Neon White Pack → la carte choisie va dans mes slots consommables.
- Use grisé en boutique, cliquable pendant la Blinde.
- Elevate : Use → +2 Mult au tout début du scoring, avant cartes et Jokers. Purify : Use → +20 Chips pareil.
- Le compteur `uses left` descend à chaque Use, la carte disparaît à 0.
- Le bouton Discard remplace Vendre, ne donne pas d'argent. Réussite → +1 main (Elevate) / +1 défausse (Purify), sinon `Nope!`.

### 0.3.2

- Godspeed : Use → X1,25 sur la prochaine main. Avec Elevate sur la même main → (Mult + 2) × 1,25. Deux Godspeed → X1,5.
- Godspeed : Discard → un des quatre Jokers apparaît.
- Stomp : Use avec un seul Joker sélectionné → `Val Up`, +1$ de valeur de vente sur ce Joker, en Blinde comme hors Blinde.
- Stomp : Discard → Temperance, -5$ ou `Nope!`, une seule issue à la fois.
- Discard de Stomp avec les slots consommables pleins : la carte défaussée libère sa place, le Discard reste possible.
- Son, secousse et texte à chaque Use d'Elevate, Purify et Godspeed ; `Val Up` sur le Joker ciblé par Stomp.

## À vérifier en partie (0.3.3)

- Dominion : aperçu des 3 prochaines cartes, une fois par pioche, puis disparition après une main jouée ou une défausse.
- Dominion : Discard réussi → +1 taille de main jusqu'au Boss de l'Ante, carte en plus à la prochaine pioche, retrait après le Boss.
- Fireball : présent en partie en ligne, absent en solo et en practice ; les Asteroids partent bien au début de la Blinde PvP.
- Fireball : Discard → Jesus's Asteroid, Immolate ou `Nope!`.
- Jesus's Asteroid : file au Use, puis -1 niveau sur toutes les mains adverses au début de la Blinde PvP, au même moment que les Asteroids.
- Jesus's Asteroid : adversaire sans VagaBean → Asteroid normal.

Pour Fireball et Jesus's Asteroid, il faut une partie multi entre deux joueurs qui ont VagaBean ; les points de Dominion se vérifient en solo.
