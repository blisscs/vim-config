" Enable mouse support
set mouse=a
" Show absolute line numbers
set number
" Disable relative line numbers (show actual line numbers only)
set norelativenumber
" Disable text wrapping
set nowrap
" Enable sign column for marks
set signcolumn=yes

" Use spaces instead of tabs
set expandtab
set tabstop=2
set shiftwidth=2
set softtabstop=2

" Set Leader key to match neovim configuration
let mapleader = ","

" Clear this file's autocmds on re-source so they do not pile up
augroup vimrc
  autocmd!
augroup END

" vim-plug plugin manager
call plug#begin()
" Add plugins here
" File explorer plugin - fern for file navigation
Plug 'lambdalisue/vim-fern'
" Wayland clipboard support
Plug 'jasonccox/vim-wayland-clipboard'

" Elixir language support - syntax highlighting, filetype detection
Plug 'elixir-editors/vim-elixir'
" Elixir mix format integration
Plug 'mhinz/vim-mix-format'
" Rust language support - enhanced syntax highlighting, rustfmt integration, and Rust-specific commands
Plug 'rust-lang/rust.vim'
" Markdown language support - syntax highlighting, folding, and markdown-specific commands
Plug 'preservim/vim-markdown'
" Git gutter - shows git changes in the sign column
Plug 'airblade/vim-gitgutter'
" Git integration - fugitive for git commands inside vim
Plug 'tpope/vim-fugitive'
" Git integration - gitv for git log viewer
Plug 'gregsexton/gitv'
" Comment plugin - toggle comments with gcc/gc
Plug 'tpope/vim-commentary'
" Fuzzy finder with ripgrep integration
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
" Gruvbox theme - retro groove color scheme (tracks latest master)
Plug 'morhetz/gruvbox'
 " Coc autocompletion plugin
Plug 'neoclide/coc.nvim', {'branch': 'release'}
" Snippet collection - expanded and navigated via coc-snippets
Plug 'honza/vim-snippets'
" Airline status line - enhanced status bar with many features
Plug 'vim-airline/vim-airline'
" Show marks in sign column
Plug 'kshenoy/vim-signature'
call plug#end()

" Markdown configuration
let g:vim_markdown_folding_disabled = 1

" Coc global extensions
let g:coc_global_extensions = [
  \ 'coc-rust-analyzer',
  \ 'coc-tsserver',
  \ 'coc-eslint',
  \ 'coc-prettier',
  \ 'coc-json',
  \ 'coc-html',
  \ 'coc-css',
  \ 'coc-yaml',
  \ 'coc-terraform',
  \ 'coc-snippets'
  \ ]

" Snippet placeholder navigation: <Tab> next, <S-Tab> previous
let g:coc_snippet_next = '<Tab>'
let g:coc_snippet_prev = '<S-Tab>'

" Fern configuration
" Show hidden files by default in fern
let g:fern#default_hidden=1

 " Key bindings for fern
 " Toggle fern file explorer drawer with leader+t
 nnoremap <leader>t :Fern . -drawer -toggle<cr>

 " Coc key mappings
 " <Tab>: next completion item, else expand snippet / jump to next placeholder
 inoremap <silent><expr> <TAB>
       \ coc#pum#visible() ? coc#pum#next(1) :
       \ coc#expandableOrJumpable() ? "\<C-r>=coc#rpc#request('doKeymap', ['snippets-expand-jump',''])\<CR>" :
       \ <SID>check_back_space() ? "\<TAB>" : coc#refresh()
 " <S-Tab>: previous completion item, else jump to previous placeholder
 inoremap <silent><expr> <S-TAB>
       \ coc#pum#visible() ? coc#pum#prev(1) :
       \ coc#jumpable() ? "\<C-r>=coc#rpc#request('snippetPrev', [])\<CR>" : "\<C-h>"

 function! s:check_back_space() abort
   let col = col('.') - 1
   return !col || getline('.')[col - 1]  =~# '\s'
 endfunction

 inoremap <silent><expr> <c-space> coc#refresh()

  inoremap <silent><expr> <cr> coc#pum#visible() ? coc#pum#confirm() : "\<C-g>u\<CR>\<c-r>=coc#on_enter()\<CR>"

 nmap <silent> [g <Plug>(coc-diagnostic-prev)
 nmap <silent> ]g <Plug>(coc-diagnostic-next)

 nmap <silent> <leader>gd <Plug>(coc-definition)
 nmap <silent> <leader>gy <Plug>(coc-type-definition)
 nmap <silent> <leader>gi <Plug>(coc-implementation)
 nmap <silent> <leader>gr :call CocReferencesQuickfix()<CR>
 nmap <leader>rn <Plug>(coc-rename)

 xmap <leader>a  <Plug>(coc-codeaction-selected)
 nmap <leader>a  <Plug>(coc-codeaction)

 nmap <silent> <leader>K :call <SID>show_documentation()<CR>

 function! s:show_documentation()
   if (index(['vim','help'], &filetype) >= 0)
     execute 'h '.expand('<cword>')
   elseif (coc#rpc#ready())
     call CocActionAsync('doHover')
   else
     execute '!' . &keywordprg . " " . expand('<cword>')
   endif
 endfunction

 function! CocReferencesQuickfix()
   let refs = CocAction('references')
   if !empty(refs)
     let qf = []
     for ref in refs
       let filename = substitute(ref.uri, '^file://', '', '')
       let lnum = ref.range.start.line + 1
       let col = ref.range.start.character + 1
       let text = ''
       if filereadable(filename)
         let lines = readfile(filename, '', lnum)
         if len(lines) >= lnum
           let text = lines[lnum - 1]
         endif
       endif
       call add(qf, {'filename': filename, 'lnum': lnum, 'col': col, 'text': text})
     endfor
     call setqflist(qf)
     copen
   endif
 endfunction

" Faster CursorHold (default 4s) for coc symbol highlighting
set updatetime=300
 autocmd vimrc CursorHold * silent call CocActionAsync('highlight')



















" Elixir LS configuration - uses ELS_VERSION env var set by direnv
" Full language server config set at runtime so each Vim instance is isolated
let s:els_version = $ELS_VERSION
if s:els_version != ''
  call coc#config('languageserver.elixirLS', {
    \ 'command': expand('~') . '/.local/lib/elixir-ls/' . s:els_version . '/language_server.sh',
    \ 'filetypes': ['elixir', 'eelixir'],
    \ 'rootPatterns': ['mix.exs'],
    \ 'settings': { 'elixirLS': { 'dialyzerEnabled': v:true, 'fetchDeps': v:false } }
    \ })
endif

" Auto-formatting configuration for Elixir
" Enable automatic mix format on save for Elixir files
let g:mix_format_on_save = 1

" Auto-formatting configuration for Rust
" Enable automatic rustfmt on save for Rust files
let g:rustfmt_autosave = 1

" TypeScript/JavaScript specific configurations
" Enable auto-formatting for TypeScript/JavaScript files
autocmd vimrc FileType javascript,javascriptreact,typescript,typescriptreact setlocal formatexpr=CocAction('formatSelected')

" TypeScript/JavaScript key mappings
" Format current file with prettier
nnoremap <leader>pf :CocCommand prettier.formatFile<CR>
" Format selected range with prettier
xmap <leader>pf <Plug>(coc-format-selected)
nmap <leader>pf <Plug>(coc-format-selected)
" Organize imports in TypeScript/JavaScript
nnoremap <leader>oi :CocCommand tsserver.organizeImports<CR>
" Restart TypeScript server
nnoremap <leader>trs :CocCommand tsserver.restart<CR>
" Toggle ESLint auto-fix
nnoremap <leader>ef :CocCommand eslint.toggleAutoFixOnSave<CR>



" Completion settings
set completeopt=menuone,noinsert,noselect
set shortmess+=c

" File type specific settings
" JavaScript/TypeScript settings
autocmd vimrc FileType javascript,javascriptreact,typescript,typescriptreact 
  \ setlocal expandtab tabstop=2 shiftwidth=2 softtabstop=2
  \ | setlocal commentstring=//%s

" JSON settings
autocmd vimrc FileType json setlocal expandtab tabstop=2 shiftwidth=2 softtabstop=2

" HTML/CSS settings
autocmd vimrc FileType html,css,scss,less 
  \ setlocal expandtab tabstop=2 shiftwidth=2 softtabstop=2

" Theme configuration
" Enable true color support
if has('termguicolors')
    set termguicolors
endif

" Apply gruvbox in light mode
set background=light
let g:gruvbox_contrast_light = 'medium'
colorscheme gruvbox

" Fix black blank lines - match EndOfBuffer to gruvbox light bg0
highlight EndOfBuffer guifg=#fbf1c7 guibg=#fbf1c7
highlight NonText guifg=#d5c4a1 guibg=#fbf1c7

" Git gutter configuration
" Enable git gutter by default
let g:gitgutter_enabled = 1
" Show signs in the sign column
let g:gitgutter_signs = 1
" Enable line highlights
let g:gitgutter_highlight_lines = 1
" Set up signs for better visibility
let g:gitgutter_sign_added = '▎'
let g:gitgutter_sign_modified = '▎'
let g:gitgutter_sign_removed = '▎'
let g:gitgutter_sign_removed_first_line = '▎'
let g:gitgutter_sign_modified_removed = '▎'

" Ensure git gutter starts immediately
autocmd vimrc VimEnter * GitGutterAll
autocmd vimrc BufEnter * GitGutter

" Git integration configuration
" Enable fugitive commands
let g:fugitive_git_executable = 'git'
" Open git status in vertical split
command! Gstatus vertical Git status
" Show git commit in vertical split
command! Gcommit vertical Git commit

" FZF fuzzy finder key mappings
nnoremap <leader>f :Files<CR>
nnoremap <leader>b :Buffers<CR>
nnoremap <leader>r :Rg<CR>
nnoremap <leader>rg :Rg<Space>
nnoremap <leader>l :Lines<CR>
nnoremap <leader>c :Commands<CR>
nnoremap <leader>h :History<CR>

" Comment key mappings
" Toggle comment for current line
nnoremap <leader>cc :Commentary<CR>
" Toggle comment for visual selection
xnoremap <leader>cc :Commentary<CR>
" Git integration key mappings
" Open git status
nnoremap <leader>gs :Git<CR>
" Git commit
nnoremap <leader>gc :Git commit<CR>
" Git commit amend
nnoremap <leader>gca :Git commit --amend<CR>
" Git push
nnoremap <leader>gp :Git push<CR>
" Git pull
nnoremap <leader>gpl :Git pull<CR>
" Git add current file
nnoremap <leader>ga :Git add %<CR>
" Git add all files
nnoremap <leader>gaa :Git add .<CR>
" Git diff
nnoremap <leader>gdf :Git diff<CR>
" Git diff staged
nnoremap <leader>gds :Git diff --staged<CR>
" Git blame
nnoremap <leader>gb :Git blame<CR>
" Git log
nnoremap <leader>gl :Git log<CR>
" Git log viewer
nnoremap <leader>gv :Gitv<CR>
" Git stash
nnoremap <leader>gsh :Git stash<CR>
" Git stash pop
nnoremap <leader>gsp :Git stash pop<CR>
" Git remove current file
nnoremap <leader>grm :GRemove<CR>

" FZF configuration
" Use ripgrep for file searching if available
if executable('rg')
    let $FZF_DEFAULT_COMMAND = 'rg --files --hidden --follow --glob "!.git/*"'
    let $FZF_DEFAULT_OPTS = '--layout=reverse --inline-info --prompt=""'
    command! -bang -nargs=* Rg
      \ call fzf#vim#grep(
      \   'rg --column --line-number --no-heading --color=always --smart-case '.shellescape(<q-args>), 1,
      \   <bang>0 ? fzf#vim#with_preview('up:60%')
      \           : fzf#vim#with_preview('right:50%:hidden', '?'),
      \   <bang>0)
endif



 " Airline configuration
 " Enable airline status line
 let g:airline_powerline_fonts = 1
 " Gruvbox ships its own airline theme, so vim-airline-themes is not needed
 let g:airline_theme = 'gruvbox'
 " Show airline in all windows
 let g:airline_statusline_ontop = 0
 " Enable gitgutter integration with airline
 let g:airline#extensions#gitgutter#enabled = 1
  " Enable coc integration with airline
  let g:airline#extensions#coc#enabled = 1





