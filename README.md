# Dotfiles

Mes fichiers de configuration, sauvegardés dans un **dépôt Git bare**.

Le dépôt se trouve dans `~/.dotfiles` et l'arbre de travail est directement
`$HOME`. Les fichiers restent à leur place, sans liens symboliques ni outil
supplémentaire.

---

## Mise en place initiale

```bash
git init --bare $HOME/.dotfiles
alias dotfiles='git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
dotfiles config --local status.showUntrackedFiles no
echo "alias dotfiles='git --git-dir=\$HOME/.dotfiles/ --work-tree=\$HOME'" >> ~/.bashrc
```

> Sous zsh, ajoutez l'alias à `~/.zshrc` à la place.

L'option `status.showUntrackedFiles no` évite que tout le contenu de `$HOME`
apparaisse dans `dotfiles status`.

---

## Utilisation au quotidien

L'alias `dotfiles` s'utilise exactement comme `git` :

```bash
dotfiles status
dotfiles add ~/.bashrc ~/.vimrc ~/.gitconfig
dotfiles add ~/.config/nvim
dotfiles commit -m "Mise à jour de la config"
dotfiles push
```

Premier envoi vers un dépôt distant :

```bash
dotfiles remote add origin git@github.com:pierrepageault/dotfiles.git
dotfiles push -u origin main
```

---

## Restauration sur une nouvelle machine

```bash
echo ".dotfiles" >> $HOME/.gitignore
git clone --bare git@github.com:pierrepageault/dotfiles.git $HOME/.dotfiles
alias dotfiles='git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
dotfiles checkout
dotfiles config --local status.showUntrackedFiles no
```

### Si `checkout` échoue à cause de fichiers existants

Déplacez les fichiers en conflit dans un dossier de sauvegarde, puis relancez la commande :

```bash
mkdir -p ~/.dotfiles-backup
dotfiles checkout 2>&1 | grep -E "^\s+" | awk '{print $1}' | \
  xargs -I{} sh -c 'mkdir -p ~/.dotfiles-backup/$(dirname {}) && mv ~/{} ~/.dotfiles-backup/{}'
dotfiles checkout
```

---

## Paquets à installer

Après une installation d'**EndeavourOS (édition i3)**, la plupart des outils utilisés par la config sont déjà présents (i3blocks, rofi, dunst, feh, scrot, thunar, brightnessctl…). Voici les paquets à ajouter :

```bash
sudo pacman -S \
  alacritty ttf-jetbrains-mono-nerd picom keyd xorg-xset imagemagick \
  zsh git github-cli uv xclip \
  neovim tree-sitter-cli zathura zathura-pdf-poppler pandoc-cli
yay -S quarto-cli-bin
```

Sans eux, les parties de la config concernées échouent **sans message d'erreur** (i3 n'affiche pas les erreurs des `exec`).

### Bureau i3

| Paquet | Rôle |
|---|---|
| `alacritty` | Terminal (`$mod+Entrée`) |
| `ttf-jetbrains-mono-nerd` | Police d'Alacritty (`JetBrainsMono Nerd Font`) |
| `picom` | Compositeur (transparence, ombres), lancé au démarrage d'i3 |
| `keyd` | Remappage de Caps Lock (voir ci-dessous) |
| `xorg-xset` | Fournit `xset` : répétition des touches (`xset r rate 200 50`) et mise en veille de l'écran (`xset s 480 dpms 600 600 600`) |
| `imagemagick` | Fournit `magick`, qui floute la capture de l'écran de verrouillage (`$mod+x`, `scripts/blur-lock`) |

> **Plusieurs écrans** : pour régler la disposition des écrans au démarrage, créez le script
> `~/.screenlayout/monitor.sh` avec `arandr`, puis décommentez la ligne qui le lance dans `~/.config/i3/config`.

### Terminal et outils

| Paquet | Rôle |
|---|---|
| `zsh` | Shell (avec Oh My Zsh, voir ci-dessous) |
| `git` | Gestion de versions, nécessaire pour ce dépôt |
| `github-cli` | Commande `gh` : gestion des dépôts GitHub (création, renommage, visibilité…) depuis le terminal (voir ci-dessous) |
| `uv` | Gestionnaire de paquets et d'environnements Python |
| `xclip` | Presse-papiers X11, utilisé par Neovim (`clipboard = "unnamedplus"`) |

### Neovim, rédaction et documents

| Paquet | Rôle |
|---|---|
| `neovim` | Éditeur ; les serveurs LSP (**panache** pour Markdown / Quarto, **texlab** pour LaTeX, **lua-language-server**) et le formateur **stylua** sont installés automatiquement par Mason au premier lancement (`mason-tool-installer`) |
| `tree-sitter-cli` | Compilation des analyseurs treesitter (`nvim-treesitter`) |
| `zathura`, `zathura-pdf-poppler` | Lecteur PDF (le second paquet ajoute la prise en charge des PDF) |
| `pandoc-cli` | Conversion de documents (Markdown, LaTeX, Word…) |
| `quarto-cli-bin` *(AUR)* | Publication de documents Quarto (`.qmd`) |

### Oh My Zsh

Oh My Zsh n'est pas un paquet : il s'installe dans `~/.oh-my-zsh` avec le script officiel (voir https://ohmyz.sh). `~/.zshrc` s'attend à le trouver là.

Deux des plugins activés dans `~/.zshrc` ne sont pas fournis avec Oh My Zsh : il faut les cloner (sinon zsh affiche une erreur au démarrage) :

```bash
git clone https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
```

### keyd : Caps Lock → Échap / Ctrl

La configuration de keyd est dans `/etc`, hors de `$HOME` : elle n'est donc **pas** suivie par ce dépôt et doit être recréée à la main.

```bash
sudo mkdir -p /etc/keyd
sudo tee /etc/keyd/default.conf > /dev/null << 'EOF'
[ids]
*

[main]
# Caps Lock : Échap si appui bref, Ctrl si maintenu
capslock = overload(control, esc)
EOF
sudo systemctl enable --now keyd
```

Après une modification du fichier : `sudo keyd reload`.

---

## Problèmes connus

### libinput 1.33.0 fait planter Xorg

Avec libinput 1.33.0, Xorg plante (assertion dans `libinput_dispatch`) : la session se ferme d'un coup et l'écran de connexion réapparaît, comme une déconnexion. La version 1.32.0 fonctionne. Après l'installation, revenir à la 1.32.0 si besoin (`sudo pacman -U` avec le paquet du cache `/var/cache/pacman/pkg/`, ou depuis l'Arch Linux Archive), puis bloquer sa mise à jour dans `/etc/pacman.conf`, section `[options]` :

```
IgnorePkg = libinput
```

Retirer cette ligne quand une version corrigée (1.33.1 ou plus) est disponible.

---

## GitHub CLI (`gh`)

`gh` (paquet `github-cli`, dans la liste ci-dessus) permet de gérer les dépôts GitHub depuis le terminal. Après l'installation, connectez-le au compte GitHub :

```bash
gh auth login
```

Choisir **GitHub.com**, puis **SSH** (les dépôts utilisent des adresses `git@github.com:…`), puis **Login with a web browser**, et valider le code dans le navigateur. Vérifier ensuite avec `gh auth status`.

Commandes utiles :

```bash
gh repo list                                   # dépôts et visibilité (public / privé)
gh repo create NOM --private --source . --push # publier un dépôt local en privé
gh repo rename NOUVEAU_NOM -R pierrepageault/ANCIEN_NOM
```

---

## Dépôts de travail (`~/Travail`)

`~/Travail` et ses sous-dossiers `tsi2/` et `overleaf/` sont de simples dossiers ; chaque dossier « feuille » est un dépôt Git indépendant :

```
~/Travail/
├── tsi2/
│   ├── book/       dépôt tsi2     cours de TSI2 (livre Quarto, publié sur GitHub Pages)
│   └── gestion/    dépôt gestion
├── overleaf/
│   └── devoirs/    dépôt devoirs
├── colles/         dépôt colles
├── cv/             dépôt cv
└── lettres/        dépôt lettres
```

> Le dépôt GitHub du cours garde le nom `tsi2` (et non `book`) :
> le renommer changerait l'adresse du site publié avec GitHub Pages.

### Raccourcis dans zsh

Grâce à `cdpath=(~/Travail ~/Travail/tsi2 ~/Travail/overleaf)` dans `~/.zshrc` (et à l'option `auto_cd` d'Oh My Zsh), il suffit de taper le nom d'un dossier de travail (`book`, `gestion`, `devoirs`, `colles`, `cv`, `lettres`) pour y aller, depuis n'importe quel dossier.

> Un nom de dossier identique à une commande lance la commande au lieu d'ouvrir le dossier :
> c'est pourquoi le dossier des ressources LaTeX s'appelle `overleaf` et non `latex`.

### Clonage sur une nouvelle machine

Après `gh auth login` (ou avec une clé SSH déclarée sur GitHub) :

```bash
mkdir -p ~/Travail/tsi2 ~/Travail/overleaf && cd ~/Travail
git clone git@github.com:pierrepageault/tsi2.git    tsi2/book
git clone git@github.com:pierrepageault/gestion.git tsi2/gestion
git clone git@github.com:pierrepageault/devoirs.git overleaf/devoirs
for r in colles cv lettres; do
  git clone git@github.com:pierrepageault/$r.git
done
```

Puis recréer les environnements Python (ils ne sont pas versionnés) :

```bash
# Cours : Python utilisé par Quarto (voir _environment)
cd ~/Travail/tsi2/book
uv venv --python 3.14 .venv
uv pip install --python .venv/bin/python -r requirements.txt

# Gestion : scripts d'analyse des DS
cd ~/Travail/tsi2/gestion/promo/ds
uv sync
```

---

## ⚠️ Règles importantes

- **Jamais de secrets** : pas de clés SSH privées (`~/.ssh/id_*`), de jetons d'API ni de fichiers `.env`.
- **Jamais `dotfiles add .`** : cette commande ajouterait tout le dossier personnel. Ajoutez toujours les fichiers un par un.
- **Réglages propres à une machine** : gardez-les dans un fichier local non suivi, chargé depuis la config principale :
  ```bash
  [ -f ~/.zshrc.local ] && . ~/.zshrc.local
  ```
  Une autre solution est d'utiliser une branche par machine.
