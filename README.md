<div align="center">

### 🌲🌸 dotfiles

*Cosy dev setups — Everforest on macOS, Rosé Pine on Windows/WSL.*

</div>

---

## 🌲 macOS — Everforest

![macOS setup](screenshot-macos.png)

| | Tool | Role |
|---|---|---|
| 🪟 | [AeroSpace](https://github.com/nikitabobko/AeroSpace) | i3-like tiling window manager ([shortcuts](macos/aerospace/.config/aerospace/RACCOURCIS.md), in French) |
| 📊 | [SketchyBar](https://github.com/FelixKratz/SketchyBar) | Floating status bar, workspaces synced with AeroSpace |
| 🔲 | [JankyBorders](https://github.com/FelixKratz/JankyBorders) | Rounded borders around the focused window |
| 👻 | [Ghostty](https://ghostty.org) | Terminal, with a quick terminal on <code>cmd+`</code> |
| 🚀 | [Starship](https://starship.rs) | Prompt, custom Everforest palette |
| 🐚 | Zsh + [Oh My Zsh](https://ohmyz.sh) | Shell, autosuggestions & syntax highlighting |
| ⚡ | [Zed](https://zed.dev) | Editor, Everforest Dark Hard |

<details>
<summary>Install</summary>

```bash
git clone https://github.com/not-being-x/dotfiles.git ~/dotfiles
cd ~/dotfiles/macos

brew bundle --file=Brewfile

git clone https://github.com/zsh-users/zsh-autosuggestions ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting ${ZSH_CUSTOM:-~/.oh-my-zsh/custom}/plugins/zsh-syntax-highlighting

stow -t ~ aerospace sketchybar borders ghostty starship zed zsh

# SketchyBar power menu (needs Xcode Command Line Tools)
~/.config/sketchybar/bin/build.sh
```

Ghostty shaders come from [0xhckr/ghostty-shaders](https://github.com/0xhckr/ghostty-shaders).

</details>

## 🌸 Windows + WSL — Rosé Pine (Main)

<!-- ![Windows setup](screenshot-windows.png) -->

| | Tool | Role |
|---|---|---|
| 🪟 | [GlazeWM](https://github.com/glzr-io/glazewm) | Tiling window manager, `alt + h j k l` like on macOS |
| 📊 | [YASB](https://github.com/amnweb/yasb) | Status bar, GlazeWM workspaces |
| 💻 | [Windows Terminal](https://github.com/microsoft/terminal) | Terminal, Ubuntu (WSL) by default |
| 🐚 | Zsh (WSL) | Shell with fzf, zoxide, eza, bat & Symfony aliases |
| 🚀 | [Starship](https://starship.rs) | Prompt, Rosé Pine palette |
| ⚡ | [Zed](https://zed.dev) | Editor, Rosé Pine |
| 🔍 | [Flow Launcher](https://www.flowlauncher.com) | App launcher on `alt + space` |
| 🦅 | [Windhawk](https://windhawk.net) | Explorer & Start menu styling ([mods](windows/windhawk/README.md)) |

<details>
<summary>Install</summary>

**Windows** (PowerShell):

```powershell
winget import -i windows\winget.json
.\windows\install.ps1     # copies the configs, keeps a .bak of existing ones
```

**WSL** (Ubuntu):

```bash
sudo apt install zsh stow fzf zoxide bat fd-find zsh-autosuggestions zsh-syntax-highlighting
curl -sS https://starship.rs/install.sh | sh   # + eza from its official repo

cd ~/dev/dotfiles/wsl
stow -t ~ zsh starship
```

Windows apps don't play well with symlinks, so their configs are plain copies: `windows/sync.sh` (from WSL) copies the current ones back into the repo.

</details>

---

Font everywhere: **JetBrainsMono Nerd Font**.
Themes: **[Everforest](https://github.com/sainnhe/everforest)** · **[Rosé Pine](https://rosepinetheme.com)**

<details>
<summary>🇫🇷 Version française</summary>

<br>

*Des setups de dev cosy — Everforest sur macOS, Rosé Pine sur Windows/WSL.*

**macOS** : AeroSpace (fenêtres en tuiles), SketchyBar (barre flottante), JankyBorders, Ghostty, Starship, Zsh + Oh My Zsh et Zed, le tout en Everforest.

**Windows + WSL** : GlazeWM (fenêtres en tuiles, mêmes raccourcis `alt + h j k l` que sur Mac), YASB (barre), Windows Terminal, zsh sous WSL, Starship, Zed, Flow Launcher et Windhawk, le tout en Rosé Pine Main.

**Organisation** :
- `macos/` et `wsl/` : un paquet [GNU Stow](https://www.gnu.org/software/stow/) par outil, chacun reproduit l'arborescence de `~` ;
- `windows/` : des copies simples, car les apps Windows gèrent mal les liens symboliques. `install.ps1` les met en place, `sync.sh` les recopie dans le dépôt.

Les commandes d'installation sont dans les sections « Install » ci-dessus.

</details>
