<div align="center">

### 🌲 dotfiles

*A cosy forest-themed macOS setup — Everforest everywhere.*

![Setup](screenshot.png)

</div>

---

#### 🍃 What's inside

| | Tool | Role |
|---|---|---|
| 🪟 | [AeroSpace](https://github.com/nikitabobko/AeroSpace) | i3-like tiling window manager ([shortcuts](macos/aerospace/.config/aerospace/RACCOURCIS.md), in French) |
| 📊 | [SketchyBar](https://github.com/FelixKratz/SketchyBar) | Floating status bar, workspaces synced with AeroSpace |
| 🔲 | [JankyBorders](https://github.com/FelixKratz/JankyBorders) | Rounded borders around the focused window |
| 👻 | [Ghostty](https://ghostty.org) | Terminal, with a quick terminal on <code>cmd+`</code> |
| 🚀 | [Starship](https://starship.rs) | Prompt, custom Everforest palette |
| 🐚 | Zsh + [Oh My Zsh](https://ohmyz.sh) | Shell, autosuggestions & syntax highlighting |
| ⚡ | [Zed](https://zed.dev) | Editor, Everforest Dark Hard |

Font: **JetBrainsMono Nerd Font** · Theme: **[Everforest](https://github.com/sainnhe/everforest)**

#### 📁 Layout

```
macos/
├── Brewfile        # Homebrew apps and tools
├── aerospace/      # one Stow package per tool
├── sketchybar/
├── borders/
├── ghostty/
├── starship/
├── zed/
└── zsh/
windows/            # coming soon
```

Each folder inside `macos/` mirrors `~`, so [GNU Stow](https://www.gnu.org/software/stow/) can symlink it in place.

#### ☕ Install

```bash
git clone https://github.com/not-being-x/dotfiles.git ~/dotfiles
cd ~/dotfiles/macos

# Apps and tools
brew bundle --file=Brewfile

# Oh My Zsh plugins
git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting

# Symlink the configs
stow -t ~ aerospace sketchybar borders ghostty starship zed zsh

# Build the SketchyBar power menu (needs Xcode Command Line Tools)
~/.config/sketchybar/bin/build.sh
```

> ⚠️ Existing files block Stow. Back them up first, or use `stow --adopt` then check `git diff`.

#### 🎨 Ghostty shaders

Not included here — they come from [0xhckr/ghostty-shaders](https://github.com/0xhckr/ghostty-shaders).

<details>
<summary>🇫🇷 Version française</summary>

<br>

*Un setup macOS ambiance forêt cosy — de l'Everforest partout.*

#### 🍃 Au programme

- **AeroSpace** : gestionnaire de fenêtres en tuiles, façon i3 ([raccourcis](macos/aerospace/.config/aerospace/RACCOURCIS.md))
- **SketchyBar** : barre flottante, bureaux synchronisés avec AeroSpace
- **JankyBorders** : bordures arrondies autour de la fenêtre active
- **Ghostty** : terminal, avec un terminal rapide sur <code>cmd+`</code>
- **Starship** : prompt, palette Everforest
- **Zsh + Oh My Zsh** : shell, autosuggestions et coloration syntaxique
- **Zed** : éditeur, Everforest Dark Hard

#### ☕ Installation

Les commandes sont les mêmes que ci-dessus. Chaque dossier de `macos/` reproduit l'arborescence de `~`, et [GNU Stow](https://www.gnu.org/software/stow/) crée les liens symboliques.

> ⚠️ Stow refuse d'écraser les fichiers existants : sauvegarde-les d'abord, ou utilise `stow --adopt` puis vérifie avec `git diff`.

</details>
