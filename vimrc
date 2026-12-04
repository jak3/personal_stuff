"-------------------------------------------------------------------------------
" .vimrc made from Derek Wyatt's template. Visit him site derekwyatt.org if you
" love vim. Have a look at github.com/tpope too
"
" (jake)
" License       : GPLv3
"-------------------------------------------------------------------------------

" Self-locate this repo instead of relying on $STUFF being set by the shell
" (e.g. `vim` run headless/non-interactively, as the install script does
" for :PlugInstall, never sources zshrc/bashrc, so $STUFF would be unset).
if empty($STUFF)
  let $STUFF = fnamemodify(resolve(expand('<sfile>:p')), ':h')
endif

" (No `if &compatible` guard: having a vimrc already implies nocompatible,
" so anything inside it never ran.)
if !has('nvim')
  set encoding=utf-8               " nvim is always utf-8 and refuses changes
endif
scriptencoding utf-8
runtime! ftplugin/man.vim          " :Man, man pages in a Vim window

" Section: vim-plug {{{

call plug#begin('~/.vim/plugged')
" === Theme ===
Plug 'bling/vim-airline'                        " Lightweight status/tabline
Plug 'chriskempson/base16-vim'                  " Base16 colorscheme support
Plug 'crusoexia/vim-dracula'                    " Dracula theme for Vim
Plug 'mhartington/oceanic-next'                 " Oceanic Next theme
Plug 'nanotech/jellybeans.vim'                  " Jellybeans theme
Plug 'altercation/vim-colors-solarized'         " Solarized color scheme
Plug 'vim-airline/vim-airline-themes'           " Extra themes for vim-airline

" === Generic Tools ===
Plug 'junegunn/vim-easy-align'                  " Interactive text alignment
" Fuzzy finder backend: reuse the shell's checkout if present (one fzf only)
if isdirectory(expand('~/repos/fzf'))
  Plug '~/repos/fzf'
else
  Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
endif
Plug 'junegunn/fzf.vim'                         " FZF integration with Vim
Plug 'preservim/tagbar'                         " Code structure sidebar (tags, functions, etc.)
Plug 'tenfyzhong/tagbar-ext.vim'                " Extensions for tagbar
Plug 'tpope/vim-fugitive'                       " Git integration for Vim
Plug 'tpope/vim-unimpaired'                     " Useful bracket mappings
Plug 'tpope/vim-surround'                       " Surround words easily
Plug 'tpope/vim-git'                            " Git-related syntax and filetype helpers
Plug 'tpope/vim-abolish'                        " Smart substitution and word casing tools
Plug 'vim-scripts/VisIncr'                      " Visual increment (numbers, letters, dates)
Plug 'mileszs/ack.vim'                          " Search with ack/rg inside Vim
Plug 'junegunn/vim-peekaboo'                    " Show register contents during usage
Plug 'ludovicchabant/vim-gutentags'             " Auto-updating tags generator

" === IDE / Completion ===
Plug 'neoclide/coc.nvim', {'branch': 'release'} " Intellisense engine (LSP, completion, linting)
"Plug 'SirVer/ultisnips'                         " Snippet engine (can conflict with Coc mappings)
"Plug 'honza/vim-snippets'                       " Snippet definitions for UltiSnips

" === Language Support ===
Plug 'eagletmt/neco-ghc'                       " Haskell completion support (legacy)
Plug 'lukerandall/haskellmode-vim'             " Syntax/indent support for Haskell
Plug 'tpope/vim-markdown'                      " Lightweight Markdown support
Plug 'suan/vim-instant-markdown', {'for': 'markdown'} " Live Markdown preview in browser
Plug 'xolox/vim-lua-ftplugin'                  " Enhanced Lua support
Plug 'xolox/vim-misc'                          " Dependency for xolox plugins
Plug 'Rykka/riv.vim'                           " reStructuredText support
Plug 'maxmellon/vim-jsx-pretty'                " React syntax highlighting and indenting
Plug 'mustache/vim-mustache-handlebars'        " Handlebars/Mustache templating support
Plug '2072/PHP-Indenting-for-VIm'              " Improved PHP indentation
Plug 'mattn/emmet-vim'                         " HTML/CSS abbreviation expansion
Plug 'mzlogin/vim-smali'                       " Smali (Android) syntax support
Plug 'masukomi/vim-markdown-folding'           " Markdown folding based on structure
Plug 'dart-lang/dart-vim-plugin'               " Dart language support
Plug 'leafgarland/typescript-vim'              " Basic TypeScript syntax support
Plug 'HerringtonDarkholme/yats.vim'            " Advanced TypeScript syntax highlighting

if has('nvim')
  Plug 'mason-org/mason.nvim'                   " LSP/DAP/linter installer (nvim only)
endif

call plug#end()

if has('nvim')
  lua pcall(function() require("mason").setup() end)
endif

" }}}

source $STUFF/vim/vimrc/glob.vim
source $STUFF/vim/vimrc/plugins.vim

"EOF vim: set ts=4 sw=4 tw=80 :
