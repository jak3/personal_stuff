# personal_stuff

Configurazioni per Linux (shell, vim/nvim, X/awesome, ecc). Pensata per essere
clonata **sempre come `~/personal_stuff`**: molti file assumono questo path
tramite la variabile `$STUFF`.

## Installazione

```
git clone --recursive <url-di-questa-repo> ~/personal_stuff
cd ~/personal_stuff
./install            # macchina desktop: shell + editor + X11/awesome/kitty/...
./install-server     # macchina headless/server, root: solo shell + editor + git + tmux
```

Entrambi rilanciabili in sicurezza: non sovrascrivono file non gestiti da
questa repo (falliscono e lo segnalano invece di sovrascrivere), e ripuliscono
i symlink diventati orfani (es. dopo che un file è stato spostato in
`archive/`). `./install` esegue `install.conf.base.yaml` +
`install.conf.desktop.yaml`; `./install-server` solo il primo.

### Prerequisiti

Per macchina/utente (root incluso, se serve: vedi sotto), ognuno con la
propria copia clonata in `~/personal_stuff`.

- `git`, `zsh`, `vim`/`neovim`, `python3` + `pyyaml` (per dotbot: `pip
  install --user pyyaml` o pacchetto di sistema tipo `python3-yaml`)
- Solo per `./install` (desktop): `xorg`, `awesome`, `kitty`, `redshift`,
  `xscreensaver`/screen locker, `unclutter`, `syndaemon` — per l'ambiente
  grafico (`X/xinitrc`). Non servono per `./install-server`.

### Cosa fanno `./install`/`./install-server` in automatico

- creano i symlink in `$HOME` (vedi `install.conf.base.yaml` +
  `install.conf.desktop.yaml`)
- clonano (se assenti) i plugin zsh esterni non vendorizzati in questa repo:
  [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting),
  [zsh-history-substring-search](https://github.com/zsh-users/zsh-history-substring-search),
  [zsh-completions](https://github.com/zsh-users/zsh-completions)
  e [tpm](https://github.com/tmux-plugins/tpm) per tmux (i plugin tmux veri
  e propri si installano poi dentro tmux con `prefix + I`)
- lanciano `vim +PlugInstall` e `nvim --headless +PlugInstall` (richiede
  rete; se fallisce, i symlink restano comunque a posto e puoi rilanciare
  `:PlugInstall` a mano dentro vim/nvim)

Alla fine entrambi lanciano `scripts/check-deps` (`--server` per
`./install-server`): elenca cosa manca tra strumenti e plugin che le config
usano se presenti (fzf, pipx/argcomplete, font, tridactyl native, ...), con il
comando per installarlo. Molte config senza quel pezzo funzionano lo stesso,
solo senza la funzione relativa: lancialo di nuovo dopo aggiornamenti di
sistema (es. un nuovo Python).

### Cosa NON fa (passi manuali, una tantum per utente)

- **Shell di default**: `chsh -s "$(command -v zsh)"` (da root, per un
  altro utente: `chsh -s $(command -v zsh) nomeutente`)
- **Identità git**: `git config -f ~/.gitconfig.local user.name "..."` e
  `... user.email "..."` (non tracciata in questa repo, vedi `[include]`
  in `gitconfig`). Lì vanno anche le altre impostazioni git solo di quella
  macchina (credential helper, `safe.directory`, ...)
- **Prompt git**: `shell/zsh/prompt.zsh` usa solo `vcs_info` (built-in di
  zsh), nessun plugin da installare. Se avevi la vecchia copia di
  zsh-git-prompt puoi cancellarla: `rm -rf ~/repos/zsh-git-prompt`.
- **fzf (opzionale, ≥0.48)**: `git clone --depth 1 https://github.com/junegunn/fzf ~/repos/fzf && ~/repos/fzf/install --bin`
  (per aggiornarlo: `git -C ~/repos/fzf pull && ~/repos/fzf/install --bin`).
  `shell/zsh/fzf.zsh` lo carica se c'è, altrimenti non fa nulla.

## Struttura

- `shell/` — zsh (`shell/zsh`), alias/funzioni/env condivisi tra bash e zsh
  (`shell/glob`), kitty, urxvt, fontconfig
- `vim/`, `nvim/`, `ideavimrc` — editor
- `X/` — X11, awesome4 (WM attivo), redshift
- `scripts/` — utility varie, richiamate via `$STUFF/scripts/...`
- `archive/` — configurazioni non più in uso (WM precedenti, estensioni
  Firefox dismesse, ecc), non installate da dotbot ma tenute per riferimento

## Aggiornare i link

`install.conf.base.yaml` (shell/editor/git/tmux, server-safe) e
`install.conf.desktop.yaml` (X11/WM/kitty/...) descrivono tutti i symlink
creati in `$HOME`. Per aggiungere una nuova configurazione, aggiungi una riga
al file giusto e rilancia `./install` (o `./install-server`).
