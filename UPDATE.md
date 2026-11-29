# VagaBean — Journal des mises à jour

Ici je note tout ce qui a changé dans VagaBean, version par version, de la toute première jusqu'à la 1.1. Les textes des cartes sont recopiés en anglais, tels qu'ils sont en jeu. Les petites versions (0.1.3, 0.1.4…) sont regroupées sous leur grande version (V0.1, V0.2…).

Le mod tourne avec Steamodded et Lovely. Tout ce qui touche au multijoueur passe par le mod Balatro Multiplayer et MultiplayerAPI.

---

## V0.1 — Les débuts et les Debt Jokers

### 0.1.0 — Premier essai

Le tout premier jet du mod. Cinq Jokers :

- **RNA** (Common, 5$) : `+2 Mult for each card add to the deck`, avec le compteur `(Currently +X Mult)`. Un peu le cousin raté de DNA, l'inverse d'Erosion.
- **Big Hand** (Uncommon, 6$) : `Each card held in hand gives its Chip value`. Récompense les grosses tailles de main.
- **The Bailiff** (Rare, 8$) : `X0.25 Mult for each $ in debt`. Comme Bootstraps ou Bull, mais à l'envers : il faut rester pauvre.
- **Jesus** (Legendary, 20$) : `Earn $3 per consumable used`. Le Joker qui me représente.
- **VAGABEAN** (Legendary, 20$) : `After each Ante passed, gain +2 Hand Size and +1 consumable slots`, avec sa petite phrase `(Now that's, the true power of friendship)`. Premier sprite custom du mod (fond + tête flottante dans `AtlasVB.png`).

### 0.1.3 — Debt Jokers

Premier gros pack : cinq Jokers autour de la dette, plus une retouche de la Credit Card vanilla. Les descriptions passent en anglais. À partir de là, le mod a besoin d'un `lovely.toml` en plus du Lua.

| Joker | Rareté / prix | Effet |
|---|---|---|
| Bailiff | Uncommon, 6$ | Remplace The Bailiff. `Gives X1 Mult, plus X0.2 per $1 of debt` |
| Greenish Pea | Common, 2$ | `+5 Mult` au départ. Acheter une autre Greenish Pea la fusionne dans la pile : `+5 Mult and +$1 sell value per added Pea`, sans avoir besoin d'un slot en plus |
| WhiteMonster | Uncommon, 5$ | `+3` mains pour la Blinde, puis `+2`, puis `+1`, et il disparaît à 0 |
| LoanShark | Uncommon, 0$ | `Lose $20 when a Blind starts`, `Earn $25 in the cash out`. Les pertes peuvent dépasser la limite de crédit |
| Overdue Rent | Rare, 8$ | Avant le cash out, prélève tout l'argent disponible, **crédit compris**. `Gain X0.1 Mult per full $3 paid`, le reste est perdu |
| Credit Card | vanilla | Crédit de 20$ au départ. À chaque nouvelle boutique, chaque palier de 25$ en poche (25, 50, 75…) débloque 10$ de crédit en plus |

- Le gros morceau, c'est la fusion de Greenish Pea. L'idée : pouvoir acheter une Pea même avec les slots pleins, sans passer par un Joker Negative, et que deux achats rapides fusionnent proprement. Pour ça, quatre patchs Lovely s'accrochent à l'achat en boutique, mais en gardant le vrai achat du jeu : comme ça, le mod multi, qui enregistre les achats, voit toujours un achat normal.
- Le prix d'Overdue Rent (8$) est provisoire et réglable dans `mod.lua` (`overdue_rent_cost`). J'hésitais encore dessus.
- Sprites : des Jokers vanilla en placeholder (Credit Card, Gros Michel, Turtle Bean, Cloud 9, Egg) en attendant les vrais dessins.

### 0.1.4 — Correctif Greenish Pea

Le bug de la 0.1.3 : avec 5/5 slots de Jokers et une pile de Pea déjà posée, le bouton SELECT d'un Buffoon Pack restait grisé. Le jeu regarde juste s'il reste de la place, il ne sait pas que la Pea peut fusionner. Cette version ne touche qu'à Greenish Pea et aux façons de l'obtenir. Les autres Jokers ne changent pas.

- **Booster et générations** : une Pea neuve venue d'un booster ou d'une génération (Riff-raff, Judgement, Top-up Tag…) fusionne maintenant dans la première pile possible en partant de la gauche. Pour les générations, seulement si le jeu aurait de toute façon créé la carte. Les copies (Ankh par exemple) restent des cartes séparées.
- **SELECT à slots pleins** : s'il y a une pile où fusionner, la Pea peut être choisie dans le booster.
- **Pile en train d'être détruite** : une Pea ne fusionne plus dans une pile qui est en train de partir.
- **Stickers incompatibles** : une Pea qui ne peut fusionner nulle part à cause d'Eternal ou Perishable arrive comme carte normale s'il reste une place, au lieu d'être refusée.
- **Programmed Illusion** (piège PvP de Balatro Multiplayer) : sa fausse carte est laissée tranquille, pas de fusion.
- Nouveau texte : `Fresh Peas merge into an eligible pile: +5 Mult and +$1 sell value per added Pea (Direct copies stay separate)`.
- `lovely.toml` passe de 4 à 11 patchs. Si un patch manque, le mod refuse de se charger avec un message clair au lieu de planter plus tard. Un ancien module debt déjà chargé est aussi refusé, avec un message qui demande de relancer le jeu.
- Les commentaires du code passent en français.

Limites connues : une Pea Negative à slots pleins sans pile où fusionner est toujours refusée, et Overdue Rent reste à 8$ pour l'instant.

---

## V0.2 — Hand Size Jokers

### 0.2.1 — Hand Size Jokers

Huit Jokers autour du deck, de la taille de main et des cartes gardées en main. RNA et Big Hand passent dans `hand_size_jokers.lua` et sont corrigés. Les Debt Jokers ne bougent pas.

| Joker | Rareté / prix | Effet |
|---|---|---|
| RNA | Common, 3$ | `+2 Mult for each card in your deck above its starting size`. Recalculé en direct, donc le Mult redescend aussi quand des cartes partent |
| Big Hand | Common, 4$ | `Each card held in hand gives its Chip value`. Compte maintenant toutes les vraies valeurs de Chips (Stone, Bonus, Hiker…), plus la Foil. Une carte debuff ne donne rien |
| Magical Bean | Rare, 9$ | Après la pioche de départ et chaque repioche, détruit 1 carte au hasard tenue en main. `+1` taille de main toutes les 6 cartes détruites. N'apparaît que si un Turtle Bean a expiré tout seul dans la run |
| Paper Kingdom | Uncommon, 7$ | `Stone Cards held in hand at end of round permanently gain X1.5 their Chip value` (arrondi) |
| Waiting Room | Uncommon, 6$ | Avec 6 cartes ou moins de taille de main max, cache une carte sans Sceau au début du round. Si elle est encore en main quand la Blinde est battue, elle est révélée et gagne un Sceau au hasard |
| Packed Lunch | Common, 5$ | Si aucune carte n'est tenue pendant le scoring, remplit les slots consommables vides avec des Tarots |
| Loose Thread | Common, 4$ | En défaussant exactement 1 carte, pioche 1 carte en plus, même au-dessus de la taille de main (2 en tout, 4 avec The Serpent) |
| Kamikaze | Uncommon, 7$ | Après 2 rounds, le vendre fait perdre 1 slot de Joker et donne `+4` taille de main, pour toujours. Le vendre trop tôt ne fait rien |

- Corrections : RNA ne reste plus bloqué trop haut quand on retire des cartes. Big Hand n'utilise plus de valeurs écrites en dur.
- Trois nouveaux patchs Lovely : l'expiration naturelle de Turtle Bean (vanilla et version Balatro Multiplayer), et la pioche de Loose Thread.
- Sprites : les huit Jokers Hand Size ont leur dessin dans `AtlasVB.png`.

### 0.2.2 — Bundle Update

Petit patch d'équilibrage et de « juice ».

- **RNA** (Common, 5$) : nouveau fonctionnement. `+3 Mult for each copy above 4 of the most common rank in your deck`. Exemple : 8 Rois et 7 Dames → les Rois, `+12 Mult`. Les Pierres ne comptent pas. À égalité, la cible est tirée au hasard et ne bouge pas tant qu'elle reste dans les premiers.
- **Paper Kingdom** : le Joker gigote à chaque déclenchement.
- **Packed Lunch** : remplit avec des Tarots **ou des Planètes** (jamais de Spectrales).
- **Magical Bean** : la taille de main gagnée devient permanente, même après vente ou destruction. Il est maintenant verrouillé dans la collection (`Eat a Bean to Unlock this Joker`) et se débloque quand un Turtle Bean expire tout seul.
- **Kamikaze** : plus besoin de le vendre. Après 2 rounds, il s'autodétruit tout seul en fin de manche avec un gros `KABOOM` rouge, puis `-1` slot de Joker et `+4` taille de main pour toujours.
- **Greenish Pea** : quand elle absorbe une autre Pea, elle gigote et affiche un message selon son Mult : 10 à 19 `mhhh`, 20 à 29 `mooore !`, 30 et plus `MORE PEA !`. Une fois qu'on en a eu une dans la run, elle sort 1,5 fois plus souvent en boutique.

---

## V0.3 — Neon White

### 0.3.1 — Le cadre Neon White

Nouveau type de consommable à usages multiples, inspiré de Neon White.

- Famille à part, distincte des Tarots, Planètes et Spectrales. Elles prennent un slot consommable comme les autres et coûtent 4$ en boutique.
- **Neon White Pack / Jumbo / Mega** : mêmes prix, tailles et nombre de choix que les paquets Spectraux vanilla. La carte choisie est gardée dans les slots consommables.
- Deux boutons : **Use** et **Discard**. Pas de vente.
- **Use** : seulement pendant une Blinde. Chaque Use dépense un usage, et la carte disparaît à 0.
- **Discard** : prend la place de Vendre et ne rapporte rien. Consomme toute la carte et déclenche son effet de défausse, souvent un jet de chance qui peut rater (`Nope!`). Possible aussi en boutique.
- Les bonus « next hand » s'additionnent et passent tout au début du scoring, avant les cartes jouées et les Jokers.
- Deux cartes pour commencer :
  - **Elevate** (5 usages) : `+2 Mult on your next hand`. Discard : `1 in 2 chance to gain +1 hand`.
  - **Purify** (10 usages) : `+20 Chips on your next hand`. Discard : `1 in 2 chance to gain +1 discard`.
- Oops! All 6s marche sur les jets de défausse. Jesus ne paie que sur Use, pas sur Discard.
- Nouvel atlas `NeonWhite.png`, à mettre dans `assets/1x` **et** `assets/2x`.

### 0.3.2 — Godspeed et Stomp

- **Godspeed** (4 usages) : `X1.25 Mult on your next hand, before played cards and Jokers`. Deux Godspeed font X1,5. Discard : crée un Joker parmi Runner, Throwback, Stuntman ou Hit the Road (`Must have room`).
- **Stomp** (6 usages) : `Selected Joker gains $1 of sell value`. Utilisable à tout moment, en Blinde ou non, avec exactement un Joker sélectionné (`Val Up` sur le Joker). Discard : 1 chance sur 4 de créer Temperance, ou 1 chance sur 4 de perdre 5$, sinon `Nope!`.
- Les bonus plats passent avant le X : Godspeed + Elevate sur la même main → (Mult + 2) × 1,25.
- Son, petite secousse et texte sur la carte à chaque Use.
- Une carte défaussée qui crée un consommable libère sa propre place (sauf si elle est Negative).
- L'atlas gagne une deuxième ligne avec les dessins de Godspeed et Stomp.

### 0.3.3 — Dominion, Fireball et Jesus's Asteroid

- **Dominion** (4 usages) : `Reveal the next 3 cards you will draw, until you play or discard` (`Once per draw`). Les 3 prochaines cartes s'affichent en copies qu'on ne peut pas toucher. Discard : `1 in 3 chance for +1 hand size until the end of the Ante`.
- **Fireball** (3 usages, multijoueur seulement) : `Send 1 Asteroid to your opponent`, dans la même file que la Planète Asteroid du mod multi. Discard : 1 chance sur 4 de créer Jesus's Asteroid, ou 1 chance sur 8 de créer Immolate.
- **Jesus's Asteroid** (Spectrale, 4$, multijoueur seulement) : `Remove 1 level from all of your opponent's poker hands at the start of the next PvP Blind`. Elle sort comme une Spectrale normale en partie en ligne, et aussi du Discard de Fireball. Si l'adversaire n'a pas VagaBean, il prend un Asteroid normal à la place.
- Dessins de Dominion et Fireball sur l'atlas. Jesus's Asteroid emprunte le sprite de Black Hole en attendant le sien.

---

## V0.4 — Multijoueur, vouchers et Subathon Deck

### 0.4.1

- **Bandes blanches** sur les cartes Neon White : plus on a dépensé d'usages, plus la carte est blanchie (nouveau shader `nw_bands.fs`).
- Les cartes Neon White **ne sortent plus en boutique**, seulement dans les paquets (sauf avec le voucher NW Merchant).
- **Poids des paquets Neon White** calqués sur les Arcana : 6,5 au total (Normal 4, Jumbo 2, Mega 0,5).
- **TurtleBond** remplace Jesus (même Joker, même sprite), Legendary, 20$, seulement en partie en ligne : `At the start of the next PvP Blind, your opponent loses $1 per consumable you used`. Une carte Neon White compte une seule fois, quand elle est finie (dernier Use ou Discard). L'adversaire peut tomber dans le négatif. Une copie Blueprint ajoute au compteur du TurtleBond copié.
- **Quatre vouchers** (10$ chacun, en deux paires) :
  - **Gift Sub** : `+1 Booster Pack available in shop`, puis **Ko-fi Supply** : `Choose +1 card from every Booster Pack`.
  - **NW Merchant** : `Neon White cards may appear in the shop` (même taux que les Spectrales avec le Ghost Deck), puis **NW Tycoon** : `Neon White cards created from now on have double uses`.
- **Subathon Deck** : on commence avec un VAGABEAN **Eternal Negative** et un Elevate, mais avec −4 en taille de main et −1 slot consommable. Le Joker VAGABEAN en redonne à chaque Ante.
- Les vouchers et le deck sont encore en placeholder.

### 0.4.2

- **Jesus's Asteroid, nouveau fonctionnement** : avant, elle retirait 1 niveau à toutes les mains de l'adversaire (`level_up = -1`). Maintenant elle bloque une seule main, prise parmi celles qui ne le sont pas déjà : `Sent at the start of the next PvP Blind: a random poker hand of your opponent is debuffed for that Blind (Each copy picks a different hand)`. La main est choisie parmi celles visibles et pas encore bloquées. Si elle arrive pendant une Blinde PvP déjà en cours, elle touche cette Blinde-là : tout de suite si la main est déjà piochée, sinon dès la première pioche. Pendant le décompte de fin de manche, en boutique ou pendant une autre Blinde, elle attend la prochaine Blinde PvP. L'adversaire voit le nom de la main bloquée, façon Boss. Une copie en trop, quand il ne reste plus de main à bloquer, est perdue.
- **Fireball** : 6 usages. Chaque Use a `1 in 2` chance d'envoyer un Asteroid à la prochaine Blinde PvP, sinon `Nope!`. Oops! All 6s double aussi cette chance.
- **Plancher sur les mains** : les Chips ne descendent jamais sous 0 et le Mult jamais sous 1. L'Asteroid du mod multi ne fait plus rien s'il ne reste aucune main visible au-dessus du niveau 0.

---

## V0.5 — Grosse passe d'équilibrage

### 0.5.1

Neon White :

- **Règle générale** : chaque Use rend le Discard un peu moins probable, le dénominateur prend +1 par usage déjà fait (Stomp a une exception, voir plus bas). Godspeed n'est pas concerné, son Discard n'a pas de jet.
- **Elevate** : Discard `1 in 2`, puis `1 in 3`, etc.
- **Purify** : 5 usages, `+50 Chips on your next hand`. Discard sur la même règle.
- **Dominion** : Discard `1 in 3`, puis `1 in 4`, etc.
- **Stomp** : 5 usages. `A random Joker gains $1 of sell value` : n'importe quel Joker, il suffit d'en avoir un. Discard : Temperance part de 1 sur 2 et s'éloigne à chaque Use, la perte de 5$ part de 1 sur 6 et se rapproche (jamais mieux que 1 sur 1).
- **Fireball** : 5 usages. Le Use envoie maintenant un **Jesus's Asteroid** à la prochaine Blinde PvP : sûr au premier Use, puis `1 in 2`, `1 in 3`… Discard : `1 in 4` de créer Immolate, puis de moins en moins.
- Avec Oops! All 6s, l'affichage ne montre plus de chances au-dessus de 100 % (pas de « 2 in 1 »). Le jet lui-même ne change pas.

Jokers :

- **White Jokester** (ex-WhiteMonster) : passe Common, 5$. `+5 Hands`, puis une main de moins à chaque fin de manche, une Blinde perdue en multi comprise. Il disparaît à 0.
- **Big Hand** : `Each card held in hand gives +Chips equal to twice its Chip value`.
- **Magical Bean** : texte mis à jour, `After each draw to hand`.
- **Kamikaze** : après 2 rounds, il se détruit avec les Jokers à sa gauche et à sa droite (les Eternal sont épargnés), puis `-1` taille de main et `+1` slot de Joker pour toujours. Un Kamikaze voisin donne aussi son propre effet. Le message devient `KABOOM!`.
- Les Debt Jokers et TurtleBond ont maintenant leurs propres dessins dans `AtlasVB.png`, et l'atlas Neon White a ses nouveaux dessins.
- Description du mod : `Subathon mod for VagaBean`.

---

## V1.0 — Première version complète

### 1.0.0

- **Greenish Pea change d'apparence** avec son Mult, aux mêmes paliers que ses messages : sprite 2 à partir de 20 Mult (`mooore !`), sprite 3 à partir de 30 (`MORE PEA !`). Ça ne change rien aux règles.
- **Icône du mod** dans le menu Mods : la tête flottante de VAGABEAN.
- **Onglet Credits** dans le menu du mod : merci à Inokori pour les dessins de Greenish Pea, White Jokester, Big Hand, Waiting Room, Packed Lunch et Loose Thread.
- **Nouveaux dessins** : `AtlasVB.png` redessiné, et les quatre vouchers ont enfin leurs vrais dessins (fini les placeholders).
- Nouvelle description : `First Balatro mod by Jesus made for the subathon of two handsome guys : Vagabond & Bean. Thank you for bringing love and content in the best videogame community <3.`
- **Steamodded minimum** : chez Vagabond, avec une vieille version de Steamodded (`1.0.0~BETA-1620a`), le mod plantait au lancement. Le manifest demande maintenant `Steamodded (>=1.0.0~BETA-1814a)`. Une version trop vieille refuse simplement de charger le mod (« Missing Dependencies ») au lieu de planter.

---

## V1.1

### 1.1.0

- **Kamikaze, nouveau fonctionnement** : après 2 rounds, tous tes Jokers sont retournés et mélangés comme avec The Amber Acorn, puis il explose depuis sa nouvelle place : il se détruit avec ses deux voisins (Eternal épargnés) et donne `+1` slot de Joker. Il ne retire plus de taille de main. Et si tu le sélectionnes une fois possédé, il s'autodétruit (`KABOOM!`) et tu perds un slot de Joker, d'où qu'il vienne. Exception : un Kamikaze débuffé ne saute pas, tu peux le sélectionner et le vendre normalement. Nouveau texte : `After 2 rounds, shuffle all your Jokers, then explode: destroys itself and adjacent Jokers, and gives +1 Joker slot. If selected, self-destructs and loses a Joker slot (Eternals are spared)`.
- **Overdue Rent** : le prélèvement ne se fait plus tout seul avant le cash out. Il y a maintenant un bouton **Pay** sous Vendre, qui affiche le montant. Il paie tout l'argent disponible, crédit compris, avec les mêmes verrous que Vendre. Texte : `When activated, pay all available money, including credit`.
- **Waiting Room** : s'active maintenant avec 7 cartes ou moins de taille de main max (au lieu de 6).
- **Fireball** : chances de Use `1 in 2`, puis `1 in 3`, `1 in 4`, `1 in 5`, `1 in 6`, et ainsi de suite, sans plafond. Il s'utilise partout, en Blinde, en boutique ou entre deux Blindes : l'envoi attend de toute façon la prochaine Blinde PvP.
- **Jesus's Asteroid** : dans le Run Info, une main bloquée est teintée en rouge et marquée `(Debuffed)`. Le message pendant la Blinde est gardé. Si 12 mains ou plus sont déjà bloquées, la carte ne fait plus rien et la copie en trop est perdue.
- **Greenish Pea** : tant que tu en possèdes au moins une, elle sort 2 fois plus souvent en boutique (avant : 1,5 fois, dès qu'on en avait eu une dans la run). Seule ta propre rangée de Jokers compte (une Pea débuffée aussi), pas les Jokers fantômes du mode multi.
- **Onglet Tuto NW** dans le menu du mod, sur 2 pages, avec les vraies cartes (Elevate, Fireball, Jesus's Asteroid). L'onglet Credits passe juste après : VagaBean Mod, Additions, Tuto NW, Credits.
- **Textes des Jokers** coupés à 22 caractères par ligne max, pour qu'ils rentrent mieux dans les infobulles.
- L'auteur s'écrit maintenant `Jesus`, sans accent (avant : `Jésus`).
