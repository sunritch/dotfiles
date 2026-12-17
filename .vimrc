source $VIMRUNTIME/defaults.vim
set t_Co=256
set hidden
set autoindent
set smarttab
set autoread
set hlsearch
set ignorecase
set smartcase
set expandtab
set shiftround
set nomodeline
set encoding=utf-8
set wildmode=longest:full,full
set completeopt=menuone,noinsert,noselect
set clipboard^=unnamed,unnamedplus

let mapleader = " "
nnoremap <silent> <leader>le :Lexplore<CR>

runtime! macros/matchit.vim
