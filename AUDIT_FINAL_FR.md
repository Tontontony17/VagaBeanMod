# Debt Jokers 0.1.4 — Vérifications

Les changements depuis la 0.1.3 ont été vérifiés automatiquement sur les sources, avec des parties simulées, sur Steamodded stable 26.1002.0 et dev `6916f1e`.

## Résultats observés

- **Booster plein, pile admissible présente** : SELECT permet de choisir la Pea, qui fusionne sans prendre de place. Un seul PACK_PICK est enregistré, aucun BUY, et le choix est consommé. Sans pile admissible, la sélection reste refusée.
- **Générations** : les nouvelles Peas de Riff-raff, Top-up Tag et Judgement rejoignent la pile admissible. Les limites natives de création restent en place : Riff-raff et Top-up ne créent rien à inventaire plein. Les callbacks de Judgement sont conservés.
- **Copies** : Ankh sur une pile de quatre donne toujours deux piles physiques de quatre. Elles ne sont pas regroupées automatiquement.
- **Stickers incompatibles** : sans cible compatible, une Pea Eternal ou Perishable arrive comme carte physique s'il reste une place. À inventaire plein, elle est refusée sans paiement.
- **Apparition et destruction** : une pile qui vient d'apparaître reste une cible, même avec `dissolve` à zéro. Une pile en cours de destruction est exclue ; si `no_destroy` annule cette destruction, elle reste admissible.
- **Programmed Illusion** : la fausse Pea et le faux autre Joker sont laissés au piège natif, sans crash. Le choix est enregistré et consommé, sans fusion, gain d'argent ni changement de places.
- **Garde de chargement** : un ancien module déjà chargé, une structure incompatible ou le nouveau Lua associé seulement à l'ancien Lovely sont refusés avec un message explicite. Recharger le même nouveau module renvoie le module existant.

## Portée et limites

Ces vérifications n'ont lancé ni le jeu, ni le binaire Lovely, ni une connexion réseau. La compatibilité BMP, le lobby et la reconnexion ne sont pas certifiés.

Le code exécutable est resté inchangé pendant la préparation officielle de v0.1.4. Le retour en jeu disponible, antérieur à cette préparation, ne signalait pas de bug, mais il n'était pas exhaustif et le mode n'était pas précisé. Aucun nouveau test en jeu n'a été effectué depuis.

La coexistence de l'ancien et du nouveau TOML n'a pas été testée : garder une seule copie du TOML du pack.
