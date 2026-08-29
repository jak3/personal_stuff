# personal_stuff

Configurazioni per Linux (shell, vim/nvim, X/awesome, ecc). Pensata per essere
clonata **sempre come `~/personal_stuff`**: molti file assumono questo path
tramite la variabile `$STUFF`.

## Installazione

```
git clone --recursive <url-di-questa-repo> ~/personal_stuff
cd ~/personal_stuff
./install
```

Rilanciabile in sicurezza: `./install` non sovrascrive file non gestiti da
questa repo (fallisce e lo segnala invece di sovrascrivere), e ripulisce i
symlink diventati orfani (es. dopo che un file è stato spostato in
`archive/`).

### Prerequisiti

- `git`, `zsh`, `vim`/`neovim`, `python3` + `pyyaml` (per dotbot: `pip
  install --user pyyaml` o pacchetto di sistema tipo `python3-yaml`)
- `xorg`, `awesome`, `kitty`, `redshift`, `xscreensaver`/screen locker,
  `unclutter`, `syndaemon` — per l'ambiente grafico (`X/xinitrc`)
- Vim plugin manager: dopo l'install, apri vim/nvim e lancia `:PlugInstall`
  (i plugin vivono in `~/.vim/plugged`, non tracciati in questa repo)
- Plugin zsh esterni, non gestiti da questa repo (opzionali, con guardia
  automatica se assenti):
  - [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting)
    atteso in `~/.zsh/plugins/repos/zsh-users/zsh-syntax-highlighting-master/`
  - [zsh-git-prompt](https://github.com/olivierverdier/zsh-git-prompt)
    atteso in `~/repos/zsh-git-prompt/`
- Identità git per-macchina: dopo l'install imposta
  `git config -f ~/.gitconfig.local user.name "..."` e
  `... user.email "..."` (non tracciata in questa repo)

## Struttura

- `shell/` — zsh (`shell/zsh`), alias/funzioni/env condivisi tra bash e zsh
  (`shell/glob`), kitty, urxvt, fontconfig
- `vim/`, `nvim/`, `ideavimrc` — editor
- `X/` — X11, awesome4 (WM attivo), redshift
- `scripts/` — utility varie, richiamate via `$STUFF/scripts/...`
- `archive/` — configurazioni non più in uso (WM precedenti, estensioni
  Firefox dismesse, ecc), non installate da dotbot ma tenute per riferimento

## Aggiornare i link

`install.conf.yaml` descrive tutti i symlink creati in `$HOME`. Per
aggiungere una nuova configurazione, aggiungi una riga a `link:` e rilancia
`./install`.
