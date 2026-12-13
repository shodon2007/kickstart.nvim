let SessionLoad = 1
let s:so_save = &g:so | let s:siso_save = &g:siso | setg so=0 siso=0 | setl so=-1 siso=-1
let v:this_session=expand("<sfile>:p")
silent only
silent tabonly
cd ~/.config/nvim
if expand('%') == '' && !&modified && line('$') <= 1 && getline(1) == ''
  let s:wipebuf = bufnr('%')
endif
let s:shortmess_save = &shortmess
if &shortmess =~ 'A'
  set shortmess=aoOA
else
  set shortmess=aoO
endif
badd +2 man://nvim(1)
badd +11 term://~/.config/nvim//34204:/bin/zsh
badd +8 term://~/.config/nvim//34417:/bin/zsh
badd +38 lua/mainConfig/packer.lua
badd +3 lua/mainConfig/keys.lua
badd +15 after/plugin/lsp.lua
badd +43 after/plugin/luasnip.lua
badd +62 after/plugin/mason.lua
badd +6 lua/mainConfig/set.lua
badd +1 lua/mainConfig/remap.lua
badd +3 after/plugin/harpoon.lua
badd +6 after/plugin/telescope.lua
badd +2 lua/mainConfig/neovide.lua
badd +10 after/plugin/bufferline
badd +8 after/plugin/bufferline.lua
badd +5 after/plugin/incline.lua
badd +8 after/plugin/lualine.lua
badd +20 after/plugin/cyberdream.lua
badd +1 lua/mainConfig/init.lua
badd +1 lua/mainConfig/snippets.lua
badd +3 after/plugin/colors.lua
badd +12 term://~/.config/nvim//21860:/bin/zsh
badd +1 after/plugin/fugitive.lua
badd +3 ~/code/tst.js
badd +10 term://~/.config/nvim//3873:/bin/zsh
badd +62 term://~/.config/nvim//11162:/bin/zsh
badd +32 term://~/.config/nvim//11412:/bin/zsh
badd +3 ~/.config/nvim-primeagen/init.lua
badd +48 ~/.config/nvim-primeagen/lua/theprimeagen/init.lua
badd +4 ~/.config/nvim-primeagen/lazy-lock.json
badd +3 ~/.config/nvim-primeagen/test.lua
badd +1 ~/.config/nvim-primeagen/lua/theprimeagen/lazy_init.lua
badd +236 plugin/packer_compiled.lua
badd +10 ~/code/USER/resources/js/app.jsx
badd +56 ~/code/USER/resources/js/Pages/User/Catalog/Index.jsx
badd +1 term://~/.config/nvim//33298:/bin/zsh
badd +1 after/plugin/conform.nvi
badd +1 after/plugin/conform.nvim
badd +6 after/plugin/conform.lua
badd +4 after/plugin/toggleterm.lua
badd +1 term://~/.config/nvim//53138:/bin/zsh
badd +8 term://~/.config/nvim//53345:/bin/zsh
badd +44 term://~/.config/nvim//15607:/bin/zsh
badd +3 init.lua
badd +26 Dockerfile
badd +4 init.vim
badd +1 lua/core/options.php
badd +7 plug.vim
badd +48 lua/plugins/vim-startify.lua
badd +6 lua/core/options.lua
badd +1 lua/plugins/init.lua
badd +1 ~/.config/nvim-old/after/plugin/vim-startify.lua
badd +12 ~/.config/nvim-old/after/plugin/colors.lua
badd +4 ~/.config/nvim-old/lua/mainConfig/keys.lua
badd +3 ~/.config/nvim-old/lua/mainConfig/neovide.lua
badd +3 ~/.config/nvim-old/lua/mainConfig/packer.lua
badd +53 ~/.config/nvim-old/lua/mainConfig/remap.lua
badd +4 ~/.config/nvim-old/lua/mainConfig/set.lua
badd +2 lua/helpers/center-ascii.lua
badd +16 lua/utils/center-ascii.lua
badd +93 term://~/.config/nvim//742:/bin/zsh
badd +1 lua/plugins/rose-pine.lua
badd +1 ~/.config/nvim-old/after/plugin/cyberdream.lua
badd +3 ~/.config/nvim-old/lua/mainConfig/init.lua
badd +1 ~/.config/nvim-old/lua/mainConfig/snippets.lua
badd +1 lua/core/remap.lua
badd +3 ~/.local/share/nvim/distant.nvim/bin/distant
badd +44 term://~/.config/nvim-new//14552:/bin/zsh
badd +5 health://
badd +44 term://~/.config/nvim//15129:/bin/zsh
badd +1 ~/.config/nvim-tpa/lua/theprimeagen/remap.lua
badd +44 term://~/.config/nvim//29225:/bin/zsh
badd +4 lua/custom/plugins/init.lua
badd +1 lua/kickstart/plugins/autopairs.lua
badd +43 term://~/.config/nvim//5590:/bin/zsh
badd +42 lua/kickstart/plugins/gitsigns.lua
badd +10 lua/kickstart/plugins/lint.lua
badd +6 lua/kickstart/plugins/indent_line.lua
badd +3 lua/kickstart/plugins/neo-tree.lua
badd +21 doc/kickstart.txt
badd +3 doc/tags
badd +20 lua/custom/plugins/startify.lua
argglobal
%argdel
set stal=2
tabnew +setlocal\ bufhidden=wipe
tabnew +setlocal\ bufhidden=wipe
tabrewind
argglobal
if bufexists(fnamemodify("term://~/.config/nvim//33298:/bin/zsh", ":p")) | buffer term://~/.config/nvim//33298:/bin/zsh | else | edit term://~/.config/nvim//33298:/bin/zsh | endif
if &buftype ==# 'terminal'
  silent file term://~/.config/nvim//33298:/bin/zsh
endif
setlocal foldmethod=manual
setlocal foldexpr=0
setlocal foldmarker={{{,}}}
setlocal foldignore=#
setlocal foldlevel=0
setlocal foldminlines=1
setlocal foldnestmax=20
setlocal foldenable
let s:l = 4 - ((3 * winheight(0) + 35) / 71)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 4
normal! 0
lcd ~/.config/nvim
tabnext
edit ~/.config/nvim/lua/custom/plugins/startify.lua
let s:save_splitbelow = &splitbelow
let s:save_splitright = &splitright
set splitbelow splitright
wincmd _ | wincmd |
vsplit
wincmd _ | wincmd |
vsplit
2wincmd h
wincmd w
wincmd w
let &splitbelow = s:save_splitbelow
let &splitright = s:save_splitright
wincmd t
let s:save_winminheight = &winminheight
let s:save_winminwidth = &winminwidth
set winminheight=0
set winheight=1
set winminwidth=0
set winwidth=1
exe 'vert 1resize ' . ((&columns * 40 + 128) / 256)
exe 'vert 2resize ' . ((&columns * 107 + 128) / 256)
exe 'vert 3resize ' . ((&columns * 107 + 128) / 256)
tcd ~/.config/nvim/lua/custom/plugins
argglobal
enew
file ~/.config/nvim/neo-tree\ filesystem\ \[2]
balt ~/.config/nvim/lua/custom/plugins/startify.lua
setlocal foldmethod=manual
setlocal foldexpr=0
setlocal foldmarker={{{,}}}
setlocal foldignore=#
setlocal foldlevel=0
setlocal foldminlines=1
setlocal foldnestmax=20
setlocal foldenable
wincmd w
argglobal
setlocal foldmethod=manual
setlocal foldexpr=v:lua.vim.treesitter.foldexpr()
setlocal foldmarker={{{,}}}
setlocal foldignore=#
setlocal foldlevel=0
setlocal foldminlines=1
setlocal foldnestmax=20
setlocal foldenable
silent! normal! zE
let &fdl = &fdl
let s:l = 11 - ((10 * winheight(0) + 35) / 71)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 11
normal! 017|
wincmd w
argglobal
if bufexists(fnamemodify("term://~/.config/nvim//5590:/bin/zsh", ":p")) | buffer term://~/.config/nvim//5590:/bin/zsh | else | edit term://~/.config/nvim//5590:/bin/zsh | endif
if &buftype ==# 'terminal'
  silent file term://~/.config/nvim//5590:/bin/zsh
endif
setlocal foldmethod=manual
setlocal foldexpr=0
setlocal foldmarker={{{,}}}
setlocal foldignore=#
setlocal foldlevel=0
setlocal foldminlines=1
setlocal foldnestmax=20
setlocal foldenable
let s:l = 45 - ((44 * winheight(0) + 35) / 71)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 45
normal! 0
lcd ~/.config/nvim
wincmd w
2wincmd w
exe 'vert 1resize ' . ((&columns * 40 + 128) / 256)
exe 'vert 2resize ' . ((&columns * 107 + 128) / 256)
exe 'vert 3resize ' . ((&columns * 107 + 128) / 256)
tabnext
argglobal
if bufexists(fnamemodify("term://~/.config/nvim//4259:/bin/zsh", ":p")) | buffer term://~/.config/nvim//4259:/bin/zsh | else | edit term://~/.config/nvim//4259:/bin/zsh | endif
if &buftype ==# 'terminal'
  silent file term://~/.config/nvim//4259:/bin/zsh
endif
setlocal foldmethod=manual
setlocal foldexpr=0
setlocal foldmarker={{{,}}}
setlocal foldignore=#
setlocal foldlevel=0
setlocal foldminlines=1
setlocal foldnestmax=20
setlocal foldenable
let s:l = 1 - ((0 * winheight(0) + 35) / 71)
if s:l < 1 | let s:l = 1 | endif
keepjumps exe s:l
normal! zt
keepjumps 1
normal! 0
lcd ~/.config/nvim
tabnext 2
set stal=1
if exists('s:wipebuf') && len(win_findbuf(s:wipebuf)) == 0 && getbufvar(s:wipebuf, '&buftype') isnot# 'terminal'
  silent exe 'bwipe ' . s:wipebuf
endif
unlet! s:wipebuf
set winheight=1 winwidth=20
let &shortmess = s:shortmess_save
let s:sx = expand("<sfile>:p:r")."x.vim"
if filereadable(s:sx)
  exe "source " . fnameescape(s:sx)
endif
let &g:so = s:so_save | let &g:siso = s:siso_save
set hlsearch
nohlsearch
doautoall SessionLoadPost
unlet SessionLoad
" vim: set ft=vim :
