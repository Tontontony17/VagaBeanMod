# VagaBean

C'est mon premier mod Balatro, et je débute encore en Lua. Moi c'est Jesus sur Discord. Je l'ai fait pour le subathon de Vagabond et Bean, un grand merci à eux.

Si tu veux me payer un café, c'est par là : [Ko-fi](https://ko-fi.com/jesusart).

Le mod tourne autour de trois familles : **Debt**, **Hand Size** et **Neon White**, plus un peu de contenu pour le multijoueur.

Version actuelle : **1.1.0**.

## Ce qu'il y a dedans

- **Debt** : 5 Jokers, plus une retouche de la Credit Card vanilla.
- **Hand Size** : 8 Jokers.
- **Neon White** : un nouveau type de consommables (6 cartes) et leurs booster packs (4 packs).
- **Multijoueur** : le Joker légendaire TurtleBond et la Spectral Jesus's Asteroid (ils n'apparaissent qu'en partie en ligne).
- Et en bonus : 4 vouchers, le Subathon Deck, et le Joker légendaire VAGABEAN.

Ça tourne avec [Steamodded](https://github.com/Steamodded/smods) et [Lovely](https://github.com/ethangreen-dev/lovely-injector).

## Installation (Windows)

Tout ça est écrit pour Windows, avec le Balatro de Steam. Ferme le jeu avant de commencer, et relance-le complètement une fois que tout est en place.

### 1. Lovely (0.10 recommandé)

Lovely, c'est l'injecteur : sans lui, aucun mod ne se charge.

1. Télécharge la dernière version Windows depuis la [page des releases](https://github.com/ethangreen-dev/lovely-injector/releases) : le fichier s'appelle `lovely-x86_64-pc-windows-msvc.zip`.
2. Dans Steam, clic droit sur Balatro → Gérer → Parcourir les fichiers locaux. Tu arrives dans le dossier de `Balatro.exe`.
3. Extrais `winmm.dll` dans ce dossier, juste à côté de `Balatro.exe`.

### 2. Steamodded

Il te faut une version récente de [Steamodded](https://github.com/Steamodded/smods) :

- minimum : `1.0.0~BETA-1814a`
- recommandé : `26.1002.0`

Avec une `1620a`, le jeu plantait, donc évite les builds trop anciennes.

Place Steamodded dans `%AppData%\Balatro\Mods\` (ce n'est pas le même dossier que `Balatro.exe`). Comme pour VagaBean, attention au sous-dossier en double. Le [guide officiel Windows](https://docs.smods.dev/Installation/Installing%20Steamodded%20windows/) détaille toute l'installation.

### 3. VagaBean

Le zip contient un dossier `VagaBeanMod`. Il doit arriver ici :

```
%AppData%\Balatro\Mods\VagaBeanMod\mod.lua
%AppData%\Balatro\Mods\VagaBeanMod\manifest.json
%AppData%\Balatro\Mods\VagaBeanMod\lovely.toml
```

Ces trois fichiers doivent être directement dans `VagaBeanMod`, pas un étage plus bas.

Après décompression, vérifie bien le chemin. Windows adore créer un dossier au nom du zip, et on se retrouve vite avec un truc comme :

- `Mods\VagaBean-v1.1.0\VagaBeanMod\`
- ou `Mods\VagaBeanMod\VagaBeanMod\`

Dans les deux cas, remonte le bon dossier d'un cran pour que `mod.lua` soit bien dans `Mods\VagaBeanMod\`.

### 4. Multijoueur

Pour jouer en PvP, il te faut en plus [Balatro Multiplayer](https://github.com/Balatro-Multiplayer/BalatroMultiplayer) et MultiplayerAPI. Pour les installer, suis les explications de leur repo et de [balatromp.com](https://balatromp.com).

Les deux joueurs doivent avoir VagaBean, dans la même version.

### 5. Redémarrage

Relance complètement Balatro (un retour au menu ne suffit pas). Au lancement, une petite fenêtre Lovely doit s'ouvrir à côté du jeu, c'est bon signe.

## Si ça ne marche pas

- **Le mod n'apparaît pas** : vérifie que tu n'as pas un dossier en trop (`Mods\VagaBeanMod\VagaBeanMod\`). `mod.lua`, `manifest.json` et `lovely.toml` doivent être directement dans `Mods\VagaBeanMod\`.
- **Le jeu plante au lancement** : vérifie ta version de Steamodded. Il te faut au moins `1.0.0~BETA-1814a` ; une vieille `1620a` faisait planter le jeu. `26.1002.0` est celle que je recommande.
- **Lovely ne se lance pas** : `winmm.dll` doit être à côté de `Balatro.exe`.
- **Le contenu multi n'apparaît pas, ou ça coince en PvP** : les deux joueurs doivent avoir VagaBean, la même version, en plus de Balatro Multiplayer et MultiplayerAPI.
- Et après n'importe quel changement, redémarre complètement le jeu.

## Licence

Le code est sous licence MIT, voir [LICENSE](LICENSE). Les arts crédités restent à leurs auteurs, dont Inokori.
