# Dotfiles

Mes fichiers de configuration, sauvegardés dans un **dépôt Git bare**.

Le dépôt se trouve dans `~/.dotfiles` et l'arbre de travail est directement `$HOME`. Les fichiers restent à leur place, sans liens symboliques ni outil supplémentaire.

---

## Mise en place initiale

```bash
git init --bare $HOME/.dotfiles
alias dotfiles='git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
dotfiles config --local status.showUntrackedFiles no
echo "alias dotfiles='git --git-dir=\$HOME/.dotfiles/ --work-tree=\$HOME'" >> ~/.bashrc
```

> Sous zsh, ajoutez l'alias à `~/.zshrc` à la place.

L'option `status.showUntrackedFiles no` évite que tout le contenu de `$HOME` apparaisse dans `dotfiles status`.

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
dotfiles remote add origin git@github.com:VOTRE_USER/dotfiles.git
dotfiles push -u origin main
```

---

## Restauration sur une nouvelle machine

```bash
echo ".dotfiles" >> $HOME/.gitignore
git clone --bare git@github.com:VOTRE_USER/dotfiles.git $HOME/.dotfiles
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

## ⚠️ Règles importantes

- **Jamais de secrets** : pas de clés SSH privées (`~/.ssh/id_*`), de jetons d'API ni de fichiers `.env`.
- **Jamais `dotfiles add .`** : cette commande ajouterait tout le dossier personnel. Ajoutez toujours les fichiers un par un.
- **Réglages propres à une machine** : gardez-les dans un fichier local non suivi, chargé depuis la config principale :
  ```bash
  [ -f ~/.bashrc.local ] && . ~/.bashrc.local
  ```
  Une autre solution est d'utiliser une branche par machine.
