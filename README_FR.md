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
