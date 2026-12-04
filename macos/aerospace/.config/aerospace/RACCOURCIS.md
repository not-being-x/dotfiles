# Raccourcis AeroSpace

> La configuration vit dans `~/.aerospace.toml`. `alt+shift+c` la recharge.

## Le principe

Le **modificateur porte l'intention**, la direction est toujours `h j k l` — les
flèches doublent les combinaisons à deux modificateurs et plus.

| Modificateur | Intention |
|---|---|
| `alt` | focuser |
| `alt+shift` | déplacer la fenêtre |
| `alt+ctrl` | redimensionner |
| `alt+cmd` | changer d'écran |
| `alt+ctrl+shift` | regrouper (structurer le layout) |

---

## Focus

| Touches | Action |
|---|---|
| `alt` + `h j k l` | fenêtre voisine — **traverse les écrans** et boucle |
| `alt+tab` | fenêtre suivante dans le bureau |
| `alt+shift+tab` | fenêtre précédente |
| `alt+cmd+h` / `l` | focuser l'écran gauche / droit |
| `alt+b` | bureau précédent |

`alt` seul n'est bindé que sur `h j k l` : `alt+←/→` reste la navigation par mot
de macOS dans les champs de texte.

`alt+tab` reste dans le bureau courant : `dfs-next` n'accepte pas de franchir les écrans. Pour changer d'écran, utiliser le focus directionnel ou `alt+cmd`.

## Déplacer une fenêtre

| Touches | Action |
|---|---|
| `alt+shift` + `h j k l` / flèches | déplacer dans la grille |
| `alt+shift` + `1`…`7` | envoyer au bureau *n* |
| `alt+cmd+shift+h` / `l` | envoyer à l'écran gauche / droit, le focus suit |
| `alt+o` | envoyer à l'écran suivant |

## Redimensionner

| Touches | Action |
|---|---|
| `alt+ctrl+h` / `←` | rétrécir en largeur |
| `alt+ctrl+l` / `→` | élargir |
| `alt+ctrl+k` / `↑` | réduire en hauteur |
| `alt+ctrl+j` / `↓` | agrandir en hauteur |
| `alt+shift+=` | égaliser toutes les tailles |

La touche indique le **bord qu'on pousse** : `l` pousse le bord droit vers la droite, `j` pousse le bord bas vers le bas. Les fenêtres voisines compensent.

## Structurer le layout

| Touches | Action |
|---|---|
| `alt+ctrl+shift` + `h j k l` / flèches | regrouper avec la voisine (`join-with`) |
| `alt+/` | basculer ligne ↔ colonne |
| `alt+shift+/` | remettre le layout à plat |

### Obtenir une colonne pleine hauteur + deux fenêtres empilées

```
┌─────────┬─────────┐
│         │    B    │
│    A    ├─────────┤
│         │    C    │
└─────────┴─────────┘
```

1. Ouvrir les trois fenêtres — elles s'alignent en `A B C`.
2. Focuser `C` (`alt+l`).
3. `alt+ctrl+shift+h` — `B` et `C` passent sous un parent commun, qui prend
   automatiquement l'orientation verticale.

C'est la seule opération à connaître pour construire n'importe quel layout imbriqué : on regroupe, et l'orientation suit.

## Layout et fenêtre

| Touches | Action |
|---|---|
| `alt+f` | plein écran **collé aux bords** (recouvre la barre) |
| `alt+,` | accordion — fenêtres empilées, naviguer avec `alt+tab` |
| `alt+shift+f` | basculer flottant ↔ tuilé |
| `alt+shift+q` | fermer la fenêtre |

`alt+,` n'est **pas** le plein écran : c'est l'accordion, où les fenêtres se
superposent. Dans ce mode, le focus directionnel n'a plus de sens visuel —
utiliser `alt+tab`.

## Bureaux

| Touches | Action |
|---|---|
| `alt` + `1`…`7` | aller au bureau |
| `alt+shift` + `1`…`7` | y envoyer la fenêtre |
| `alt+b` | bureau précédent |

Chaque bureau est épinglé à un écran :

| Bureau | Écran | Usage |
|---|---|---|
| 1, 2 | gauche | dev · communication |
| 3, 4 | centre | web · outils |
| 5, 6, 7 | Mac | tâches · libre · notes |

Certaines applications sont routées automatiquement à l'ouverture
(`on-window-detected` dans `~/.aerospace.toml`). Les fenêtres déjà ouvertes
ne bougent pas lors d'un rechargement.
