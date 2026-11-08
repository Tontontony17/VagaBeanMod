# **Debt Jokers : Liste complète des maj de versions :**

# 0.1.3 — Manque de test multiplayer.

Préparation locale , **Lua + quatre seams Lovely sont désormais nécessaires.** 
Traduction des descriptions de joker en anglais.
Aucun raccourci/debug gameplay ajouté. La 0.1.2 est perdue car j'ai pas pensé à la sauveguarder vu le nombre de bugs ; la 0.0.1 tho est toujours sauveguardée en local et via les instances dans l'historique git hub.

## Installation dans le mod existant

Dans le **mod existant**, conserver son ID/préfixe et son entrée principale :

1. Remplacement de l'ancienne déclaration `debt_xmult` et l'ancien chargement du pack par `debt_jokers.lua` , une version un peu plus adéquate et sans bug (soloplayer) ; ne pas charger deux versions. VAGABEAN/RNA/Big Hand/Jesus restent inchangés.
2. Ajout d'un `lovely.toml` à la racine sous `lovely/vagabean_debt_013.toml`. Lovely 0.10.0 charge à la fois le fichier racine et les `.toml` du sous-dossier.
3. Dans l'entrée principale du même mod :

   ```lua
   SMODS.current_mod.vb_debt_options = {
       overdue_rent_cost = 8, -- à balance, i'm indecicive about it
   }
   assert(SMODS.load_file('debt_jokers.lua'))()
   ```

4. Une seam absente provoque une erreur explicite au chargement avant les nouvelles déclarations. J'vais probablement devoir utilisé l'ia pour le debugging des logs in game et le dump Lovely que j'ai toujours du mal à lire...

Le module installe son gate pendant l'**injection Steamodded du Center Pea**, après le chargement des fichiers de tous les mods, et non immédiatement à son `load_file` pour cause de crash spontanée (logique mais il m'a fallu 3h pour comprendre ça). Ne pas appeler manuellement une deuxième installation après avoir changé la chaîne de chargement. Un wrapper ajouté après cette injection est un ordre non supporté.

## Pourquoi les quatre seams sont nécessaires

La 0.1.2 reconstruisait les achats Pea et sautait le wrapper MultiplayerAPI qui écrit BUY. La 0.1.3 conserve **le handler final capturé** et l'appelle **une fois pour chaque achat validé**, carte encore à sa vraie position de shop. MultiplayerAPI observe donc le vrai véridique véritable index, la référence et le coût avant retrait ; toutes ses opérations de recording/broadcast normales restent dans la chaîne. J'en profite pour ajouter que le système de reccord du est illisible et une vraie plaie à comprendre sa logique pour un débutant ; j'ai du faire appel à l'ia pour avoir des explications et pistes de solutions pour intégrer mon idée de greenish pea à ce système.

Le corps natif d'achat reste en place : prix, compteurs `cards_purchased/jokers_purchased`, career stats, inflation, `buying_card`, `buying_self`, focus, wrappers capturés. Quatre branches ciblées dans `functions/button_callbacks.lua` :

- **event** : pour une demande sérialisée validée seulement, exécute le corps natif dans la même pile Lua que le handler capturé, sans son délai visuel 0.1 s ; les achats non concernés gardent le scheduling natif.
- **add** : une entrante fusionnée augmente la pile au lieu d'appeler son `add_to_deck`. Première Pea et autres cartes : lifecycle natif normal.
- **emplace** : n'emplace pas l'entrante fusionnée ; aucun slot temporaire, aucune édition Negative/capacité inventée.
- **pay** : le débit de cette transaction est synchrone, avec le vrai coût natif ; pas de fenêtre où `clear_queue` pourrait annuler seulement le paiement après une fusion. Hors transaction : débit natif différé inchangé.

Sans doute pas très optimal mais les testes semblent concluant. Si les 3 personnes qui lisent ce compte rendu ont une meilleure solution à me proposer, faites le ! Ce mode est avant tout fait pour l'amour porté envers ces 2 streamers mais aussi pour m'aider à apprendre à coder plus efficacement de mes propres mains.

Le worker non bloquant attend les autres événements bloquants avant la demande suivante, sans délai arbitraire. Les notifications natives et le recalcul d'inflation ont ainsi le temps de s'appliquer. L'entrante absorbée est nettoyée après ces notifications. **Aucune méthode partagée CardArea ni EventManager n'est remplacée temporairement.**

Pendant une Pea en attente, les autres demandes de la shop principale rejoignent une FIFO conditionnelle. Elles sont revérifiées avant délégation : capacité 1, Pea puis Bailiff → Pea achetée, Bailiff reste en shop, aucun débit/BUY Bailiff. Bailiff natif déjà lancé puis Pea → attente de son insertion et de son paiement, puis Pea refusée sans débit/BUY. Hors concurrence Pea, les achats d'autres cartes délèguent immédiatement et normalement. ça parait too much mais l'idée d'avoir un joker qui se stack, donc de pouvoir l'acheter même si le nombre de slot est plein, sans passer par la solution des jokers négatifs, le problème majeur constaté c'était que si on achète rapidement 2 jokers ici du mode depuis le shop, greenish pea ne se stackait pas. Et pour solutionner ce problème, ça demande au moins ça de boulot.

Réservations : identité du véritable objet Event, EventManager et partie d'origine. Après `clear_queue`, la tentative suivante reconnaît l'Event disparu et libère les réservations ; aucun timeout. Une transaction déjà exécutée a déjà été payée et ne se répète pas (idem logique mais fallait le définir). Les demandes annulées non exécutées restent en shop, réessayables, sans débit ni BUY ; le bouton natif est réactivé.

## Six Jokers

| Joker | Clé/type/coût | Effet |
|---|---|---|
| Bailiff | `debt_xmult`, Uncommon, 6$ | XMult = `1 + 0.2 × max(0, −dollars)` |
| Greenish Pea | `greenish_pea`, Common, 2$ | +5 Mult initial ; achat supplémentaire fusionné : +5 Mult et +1 `extra_value` par Pea |
| WhiteMonster | `white_monster`, Uncommon, 5$ | +3, puis +2, puis +1 mains **jouables de manche**, disparition à 0 après Blinds jouées ; pas de hand size ni modification permanente des mains de base |
| LoanShark | `loan_shark`, Uncommon, 0$ de base | −20$ à `setting_blind`, même sous la limite et sans crédit ; +25$ uniquement en ligne `calc_dollar_bonus` du cashout |
| Overdue Rent | `overdue_rent`, Rare, **8$ ?** | À `round_eval`, prend `max(0,dollars−bankrupt_at)` crédit inclus ; X1 initial, +0.1 cumulatif par tranche entière de 3$ effectivement retirés ; reste perdu à chaque prélèvement |
| Credit Card vanilla | vraie appropriation `j_credit_card`, Common, **prix vanilla conservé** | Crédit 20$ initial ; seulement entrée réelle `starting_shop`, richesse ≥25/50/75/... : +10$ par nouveau palier, singulier et sans plafond ajouté |

Rent intervient après Gold tenues/répétitions et avant versement cashout. Le principal `end_of_round/main_eval` serait trop tôt. Loan +25$, récompenses de Blind et intérêts ultérieurs ne financent pas Rent ce même round. Sous la limite, Rent ne remonte jamais l'argent. Plusieurs Rent sont sérialisées par le solde immédiatement débité et leurs gardes de manche.

Credit Card utilise le `ability.extra` numérique et le nom exact `Credit Card` requis par les branches natives add/remove/debuff ; sa contribution est additive **A potentiellement changer**. Un autre rework/propriétaire déjà détecté provoque un arrêt pour revue. Les seuils ne sont pas observés à l'achat dans le shop ni hors shop ou avant acquisition ; le signal natif exclut une shop reconstruite `nosave_shop`.

## Defaults techniques NON encore validés en design

- Pea seule possède `allow_duplicates`, pas un Showman global. Cible de fusion : première pile physique de gauche, même debuffée ; génération/copie/booster hors achat reste une carte physique normale. Copies de pile conservent leurs stats. Une pile vendue par une extension absorbe son nombre de Peas, pas tous les boosts arbitraires ajoutés par un plugin.
- Édition de la cible conservée, édition de l'entrante **perdue et non transférée**, vrai prix payé. Une première Pea Negative réelle n'est pas une exception au refus « plein sans pile ».
- Rental/Eternal entrants transmis ; Perishable garde la durée la plus courte ; contradiction Eternal/Perishable refusée sans débit/BUY comme un joker classique. Rental peut baisser le prix natif et donc la **valeur de vente nette** de la pile malgré +1 exact dans `extra_value`.
- White Monster : mains déjà accordées conservées pour cette manche après vente/debuff ; pas de redon à la restauration. Acquisition réelle en milieu de Blind (judgment shinanagens) : don différé après emplacement ; phase revérifiée. Debuff au moment de fin : usure suspendue. Needle : bonus ajouté à sa main locale unique, pas changement permanent. Copies héritent du garde du Blind courant.
- Credit card : paliers **par carte** ; copies physiques héritent du palier et contribuent séparément. Vente/debuff retire sa contribution, sans remonter le portefeuille ; rester sous la nouvelle limite est possible sans avoir la possibilité d'aller plus loin sous celle ci.
- Blueprint/Brainstorm peuvent copier le scoring Bailiff/Pea/Rent ; pas les mutations/transactions/crédit/mains/pertes. White/Loan/Credit non compatibles Blueprint. Les gardes par carte/manche survivent à save/load natif des `ability`.

## Sprites : temporaires vanilla, aucun atlas utilisateur touché

Atlas `Joker`, cellules vanilla 71×95, coordonnées vérifiées : Bailiff/Credit Card `(5,1)`, Pea/Gros Michel `(7,6)`, White/Turtle Bean `(4,13)`, Loan/Cloud 9 `(7,12)`, Rent/Egg `(0,10)`. Credit vanilla garde son sprite. **Ce sont des PLACE HOLDER, des sprites seront créent pour chaques jokers, pour éléments ajouter au jeu.** Les éléments modifié comme credit card sont encore incertain.

Mapping configurable dans `vb_debt_options.sprites[cle_courte] = {atlas = '<clé finale>', pos = {x=...,y=...}}`, uniquement quand les vrais emplacements seront terminer. Un seul sprite custom inventé pour l'instant pour le joker `VagaBean`. Le fichier existant utilisateur `assets/1x/AtlasVB.png` n'est pas chargé par ce pack tho ; VAGABEAN fond `(2,8)` / âme `(2,9)` reste inchangé. `2x` signifie cellules 142×190 à quadrillage identique, pas encore crée.


# Debt Jokers 0.1.4 — Update

Patch centré sur Greenish Pea : d'où vient une Pea, et dans quelle pile elle peut atterrir. Les effets des 6 Jokers restent les mêmes ; côté shop, seul le cas des stickers incompatibles change.

## Mise à jour

- Remplacer `debt_jokers.lua` et `lovely.toml` par ceux du pack.
- Un seul `lovely.toml` du pack debt : racine du mod **ou** `lovely/`, jamais les deux. Supprimer l'ancien, Lovely chargerait sinon les deux.
- Garder `AtlasVB.png` déjà installé, il n'est pas dans le pack.
- Fermer et relancer complètement le jeu.

## Nouveautés

**Changement de règle : booster et générations fusionnent.** En 0.1.3, une Pea venue d'un booster ou d'une génération (Riff-raff, Judgement, Top-up Tag...) arrivait comme carte physique normale. Maintenant, une Pea neuve de ces origines fusionne dans la première pile admissible en partant de la gauche. Pour les générations, seulement si le gate natif autorise déjà la création : slots pleins, Riff-raff ou Top-up ne créent rien, comme avant. Les copies (Ankh par exemple) restent physiques, ça ne bouge pas.

**SELECT en booster à slots pleins.** Il restait grisé parce que le sélecteur natif ne regarde que la place. S'il y a une pile admissible, la Pea peut maintenant être choisie et fusionne. Le choix passe toujours par le vrai `use_card`, donc MPAPI voit un vrai PACK_PICK.

**Origine de la cible, pile en train de mourir.** Il ne faut pas fusionner dans une pile qui se fait détruire. Le champ `dissolve` ne suffit pas pour le savoir : `start_materialize` finit à 0, `start_dissolve` commence à 0, et en Lua 0 compte comme vrai. Le pack pose donc son propre marqueur dans `start_dissolve`, juste après le check `no_destroy` de Steamodded : une destruction annulée ne marque rien.

**Stickers incompatibles.** Une Pea neuve qui ne peut fusionner dans aucune pile à cause d'Eternal/Perishable arrive comme carte physique s'il reste une place, au lieu d'être refusée.

**Programmed Illusion.** La fausse carte du piège PvP de BMP est laissée à son handler natif : pas de fusion, pas de gain.

**Garde contre un ancien module.** Si un module debt est déjà chargé, le Lua vérifie sa version et sa structure ; sinon il s'arrête avec un message qui demande un restart complet.

**Raccords Lovely : 11 patchs au lieu de 4.** Les 4 d'achat restent, renommés `012`. S'y ajoutent 6 raccords d'origine et 1 de destruction, nommés `013`. Les 6 d'origine (choix en booster, ancien et nouveau chemin, `create_card`, `copy_card`, `CardArea:emplace`, `SMODS.add_to_deck`) servent à distinguer une Pea neuve d'une copie sans remplacer `CardArea`. Le Lua refuse de charger s'il en manque un, vu que Lovely se contente d'un warning. J'aurai probablement encore besoin de l'IA pour lire les logs in game et le dump Lovely, que j'ai toujours du mal à lire...

Commentaires du Lua passés en français. `M.version = '0.1.3'` dans le Lua est un identifiant interne utilisé par la garde, pas la version du mod.

## Tests et limites

Tests automatisés sur les sources, avec des parties simulées, sur Steamodded stable 26.1002.0 et dev `main` 6916f1e :

- booster, slots pleins, pile admissible → fusion, un seul PACK_PICK, aucun BUY, un choix consommé ;
- Riff-raff et Top-up Tag avec une pile → les deux Peas créées fusionnent, une seule pile ;
- Riff-raff et Top-up à slots pleins → aucune création en plus ;
- Judgement → même chemin d'origine, callbacks natifs gardés ;
- Ankh sur une pile de 4 → toujours deux piles physiques de 4 ;
- Pea à stickers incompatibles avec une place libre → carte physique normale ;
- `no_destroy` qui annule une destruction → la pile reste une cible ;
- fausse Pea de Programmed Illusion → pas de crash, 1 PACK_PICK, pas de fusion ni de changement de slots ou d'argent ;
- garde : ancien module chargé en premier → refusé ; mauvaise version ou structure → refusé ; nouveau Lua avec seulement l'ancien Lovely → refusé ; nouveau module chargé deux fois → même module renvoyé.

Pas de vrai binaire Lovely, pas de jeu lancé par ces tests, rien en réseau. Mon dernier retour en jeu date d'avant cette préparation : testé un maximum sans bug, pas exhaustif, mode pas précisé. Pas de nouveau test en jeu depuis.

Limites :
- Pea Negative à slots pleins sans pile admissible : toujours refusée.
- Overdue Rent à 8$ : provisoire.
- BMP non certifié : rien de testé en réseau, lobby ou reconnexion.
- Ancien et nouveau TOML chargés ensemble : pas testé, d'où la consigne de supprimer l'ancien.

