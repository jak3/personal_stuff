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

Per macchina/utente (root incluso, se serve: vedi sotto), ognuno con la
propria copia clonata in `~/personal_stuff`.

- `git`, `zsh`, `vim`/`neovim`, `python3` + `pyyaml` (per dotbot: `pip
  install --user pyyaml` o pacchetto di sistema tipo `python3-yaml`)
- `xorg`, `awesome`, `kitty`, `redshift`, `xscreensaver`/screen locker,
  `unclutter`, `syndaemon` — per l'ambiente grafico (`X/xinitrc`); non
  servono per un utente "di servizio" come root che non fa girare una
  sessione desktop

### Cosa fa `./install` in automatico

- crea tutti i symlink in `$HOME` (vedi `install.conf.yaml`)
- clona (se assenti) i plugin zsh esterni non vendorizzati in questa repo:
  [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting),
  [zsh-git-prompt](https://github.com/olivierverdier/zsh-git-prompt),
  [zsh-completions](https://github.com/zsh-users/zsh-completions)
- lancia `vim +PlugInstall` e `nvim --headless +PlugInstall` (richiede
  rete; se fallisce, i symlink restano comunque a posto e puoi rilanciare
  `:PlugInstall` a mano dentro vim/nvim)

### Cosa NON fa (passi manuali, una tantum per utente)

- **Shell di default**: `chsh -s "$(command -v zsh)"` (da root, per un
  altro utente: `chsh -s $(command -v zsh) nomeutente`)
- **Identità git**: `git config -f ~/.gitconfig.local user.name "..."` e
  `... user.email "..."` (non tracciata in questa repo, vedi `[include]`
  in `gitconfig`)
- **Prompt git veloce (opzionale)**: `shell/zsh/prompt.zsh` usa il
  backend Haskell di zsh-git-prompt solo se trova un binario `gitstatus`
  già compilato in `~/repos/zsh-git-prompt/src/.bin/gitstatus`; senza,
  usa in automatico il fallback in puro zsh (più lento ma zero
  dipendenze). Per compilarlo serve un toolchain GHC/stack, quindi non è
  parte dell'install automatico.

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
