" My vimrc for writing C in Linux kernel style
" Copyright (c) 2026 Dax Patel
" SPDX-License-Identifier: MIT
" Source: https://github.com/dax-builds/linux-kernel-coding-style-vim
"
" Install:  cp ~/.vimrc ~/.vimrc.bak   (if you have one)
"           cp vimrc ~/.vimrc
" Use full vim, not vim-tiny (Ubuntu: sudo apt install vim)

set nocompatible
filetype plugin indent on
syntax on

" basics
set encoding=utf-8
set number ruler showcmd showmatch laststatus=2
set hlsearch incsearch ignorecase smartcase
set wildmenu scrolloff=4 hidden
set backspace=indent,eol,start
set autoindent
set nomodeline                  " ignore modelines in files
let mapleader = '\'
let g:c_syntax_for_h = 1        " .h is C for me

" show tabs and trailing spaces (:set nolist to hide)
set list listchars=tab:»\ ,trail:·,nbsp:␣

" pick up .editorconfig if this vim has it
silent! packadd! editorconfig

" kernel style
function! s:KernelTabs() abort
  setlocal tabstop=8 shiftwidth=8 softtabstop=8 noexpandtab
endfunction

function! s:KernelC() abort
  call s:KernelTabs()
  setlocal textwidth=80 colorcolumn=81
  setlocal cindent
  " :0  case lines up with switch      l1  align with the case label
  " t0  return type at the margin      g0  C++ scope labels at margin
  " (0  line up with an open paren
  setlocal cinoptions=:0,l1,t0,g0,(0
  " wrap comments but not code, keep the leading *
  setlocal formatoptions-=t formatoptions+=croql
  setlocal comments=sO:*\ -,mO:*\ \ ,exO:*/,s1:/*,mb:*,ex:*/,://
  syntax keyword cStatement fallthrough
  syntax keyword cType u8 u16 u32 u64 s8 s16 s32 s64 __u8 __u16 __u32 __u64
endfunction

augroup kernel_style
  autocmd!
  autocmd FileType c,cpp call s:KernelC()
  autocmd FileType asm,make,dts,kconfig call s:KernelTabs()
  " git commit body wraps at 75
  autocmd FileType gitcommit setlocal textwidth=75 colorcolumn=76 spell
augroup END

" point out style mistakes
function! s:SetColours() abort
  highlight KernelBad  ctermbg=red    guibg=#aa0000
  highlight KernelWarn ctermbg=yellow ctermfg=black guibg=#ccaa00 guifg=black
endfunction

function! s:Mark(group, pattern) abort
  call add(w:kernel_matches, matchadd(a:group, a:pattern))
endfunction

function! s:KernelMatches() abort
  for id in get(w:, 'kernel_matches', [])
    silent! call matchdelete(id)
  endfor
  let w:kernel_matches = []
  if &buftype !=# '' || index(['c', 'cpp'], &filetype) < 0
    return
  endif

  " red = bad whitespace
  call s:Mark('KernelBad', '\s\+$')
  call s:Mark('KernelBad', ' \+\ze\t')
  call s:Mark('KernelBad', '^\t*\zs \{8,}')

  " yellow = have a second look
  call s:Mark('KernelWarn', '\%>100v.\+')
  call s:Mark('KernelWarn', '\<\%(if\|for\|while\|switch\)\ze(')
  call s:Mark('KernelWarn', '\<sizeof(\zs\s\+')
  call s:Mark('KernelWarn', '\<\%(VM_\)\?BUG\%(_ON\)\?\ze(')
  call s:Mark('KernelWarn', '\<k[mz]alloc\ze(\s*sizeof')
endfunction

augroup kernel_marks
  autocmd!
  autocmd ColorScheme * call s:SetColours()
  autocmd BufWinEnter,WinEnter,FileType * call s:KernelMatches()
augroup END
call s:SetColours()

" my keys
" :StripWS cleans trailing spaces. Not on save, it makes messy diffs.
function! s:StripWS(first, last) abort
  let view = winsaveview()
  execute 'keeppatterns ' . a:first . ',' . a:last . 's/\s\+$//e'
  call winrestview(view)
endfunction
command! -range=% StripWS call s:StripWS(<line1>, <line2>)

" \c runs checkpatch (inside a kernel tree)
function! s:Checkpatch() abort
  let script = findfile('scripts/checkpatch.pl', expand('%:p:h') . ';')
  if empty(script)
    echo 'checkpatch.pl not found: open a file inside a kernel tree'
    return
  endif
  update
  execute '!perl ' . shellescape(fnamemodify(script, ':p'), 1)
        \ . ' --no-tree --strict --file ' . shellescape(expand('%:p'), 1)
endfunction
nnoremap <silent> <leader>c :call <SID>Checkpatch()<CR>

" select lines, then \f for clang-format
function! s:ClangFormat() range abort
  if !executable('clang-format')
        \ || empty(findfile('.clang-format', expand('%:p:h') . ';'))
    echo 'Need clang-format and a .clang-format file in the source tree'
    return
  endif
  execute a:firstline . ',' . a:lastline
        \ . '!clang-format --style=file --assume-filename='
        \ . shellescape(expand('%:p'), 1)
endfunction
xnoremap <silent> <leader>f :call <SID>ClangFormat()<CR>

" auto close brackets, F2 to toggle
let g:autopairs = 1
nnoremap <F2> :let g:autopairs = !g:autopairs <Bar> echo 'autopairs: ' . g:autopairs<CR>

function! s:Next() abort
  return strpart(getline('.'), col('.') - 1, 1)
endfunction

function! s:IsPair() abort
  let prev = col('.') > 1 ? strpart(getline('.'), col('.') - 2, 1) : ''
  return g:autopairs && index(['()', '[]', '{}'], prev . s:Next()) >= 0
endfunction

function! s:Open(open, close) abort
  " no pair if a word follows
  if g:autopairs && strpart(getline('.'), col('.') - 1) =~# '^\($\|[])};, \t]\)'
    return a:open . a:close . "\<C-g>U\<Left>"
  endif
  return a:open
endfunction

function! s:Close(close) abort
  return g:autopairs && s:Next() ==# a:close ? "\<C-g>U\<Right>" : a:close
endfunction

function! s:Enter() abort
  if s:IsPair() && s:Next() ==# '}'
    return "\<CR>\<Esc>O"
  endif
  return "\<CR>"
endfunction

function! s:BracketMaps() abort
  inoremap <buffer> <expr> ( <SID>Open('(', ')')
  inoremap <buffer> <expr> [ <SID>Open('[', ']')
  inoremap <buffer> <expr> { <SID>Open('{', '}')
  inoremap <buffer> <expr> ) <SID>Close(')')
  inoremap <buffer> <expr> ] <SID>Close(']')
  inoremap <buffer> <expr> } <SID>Close('}')
  inoremap <buffer> <expr> <CR> <SID>Enter()
  inoremap <buffer> <expr> <BS> <SID>IsPair() ? "\<BS>\<Del>" : "\<BS>"
endfunction

augroup bracket_pairs
  autocmd!
  autocmd FileType c,cpp call s:BracketMaps()
augroup END
