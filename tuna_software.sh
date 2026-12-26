#!/bin/bash
#
# Tune software after a fresh installation of GNU/Linux.
#

set -e # exit with error if any command in this script fails
# set -v # print commands being executed

fatal() {
	echo "${0##*/}: error: $@"
	exit 1
}

if [ `id -u` -eq 0 ]; then
	fatal this script must be run as the target user, not root
fi

if ! sudo true; then
	exit $?
fi

#
# Tune desktop environment
# 

for x in \
	'org.gnome.settings-daemon.plugins.power idle-dim false' \
	'org.gnome.desktop.session idle-delay 600' \
	'org.gnome.desktop.interface clock-show-weekday true' \
	'org.gnome.settings-daemon.plugins.color night-light-enabled true' \
	'org.gnome.desktop.wm.preferences focus-mode mouse' \
	'org.gnome.desktop.interface font-antialiasing rgba' \
	"org.gnome.desktop.peripherals.touchpad tap-to-click true" \
	"org.gnome.desktop.input-sources mru-sources \"[('xkb', 'us')]\"" \
	"org.gnome.desktop.input-sources sources \"[('xkb', 'us'), ('xkb', 'lv'), ('xkb', 'ru')]\"" \
	"org.gnome.desktop.wm.keybindings toggle-fullscreen \"['<Super>F11']\"" \
	"org.gtk.gtk4.Settings.FileChooser sort-directories-first true" \
	"org.gnome.desktop.interface clock-format '24h'" \
	"org.gtk.Settings.FileChooser clock-format '24h'"
do
		eval gsettings set $x
done

#
# Tune software
#

{
	code --install-extension golang.go ;
	code --install-extension ms-python.python ;
	code --install-extension redhat.vscode-yaml ;
	code --install-extension ms-vscode.cpptools ;
	code --install-extension 42crunch.vscode-openapi ;
	code --install-extension stkb.rewrap # rewrap text to 80 columns with Alt+q ;
	code --install-extension ms-vscode-remote.remote-ssh ;
} || true

cat > ~/.tmux.conf << EOF
set -g mouse on
set -g extended-keys on
set -g extended-keys-format csi-u
EOF

cat > ~/.vimrc <<"EOF"
set noswapfile
filetype plugin on
set bg=dark
set hlsearch
set incsearch
set ai
set ic

if filereadable("cscope.out")
	cscope add cscope.out
endif

nnoremap <C-\>a :cscope find a <cword><CR>
nnoremap <C-\>c :cscope find c <cword><CR>
nnoremap <C-\>d :cscope find d <cword><CR>
nnoremap <C-\>e :cscope find e <cword><CR>
nnoremap <C-\>f :cscope find f <cword><CR>
nnoremap <C-\>g :cscope find g <cword><CR>
nnoremap <C-\>i :cscope find i <cword><CR>
nnoremap <C-\>s :cscope find s <cword><CR>
nnoremap <C-\>t :cscope find t <cword><CR>

" Switch splits directly with Ctrl + h/j/k/l
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" Jump directly to NERDTree from anywhere (opens it if closed)
nnoremap <leader>n :NERDTreeFocus<CR>

" Delete buffer without closing the window
nnoremap <leader>bd :bp<bar>sp<bar>bn<bar>bd<CR>
EOF

if ! [ -d ~/.vim/pack/vendor/start/nerdtree ]; then
	git clone https://github.com/preservim/nerdtree.git ~/.vim/pack/vendor/start/nerdtree
	vim -u NONE -c "helptags ~/.vim/pack/vendor/start/nerdtree/doc" -c q
fi

git clone https://github.com/preservim/vim-indent-guides.git /tmp/vim-indent-guides
cp -r /tmp/vim-indent-guides/{autoload,plugin,doc} ~/.vim/
rm -rf /tmp/vim-indent-guides

mkdir -p ~/.vim/ftdetect
mkdir -p ~/.vim/ftplugin

cat > ~/.vim/ftdetect/cpp.vim << EOF
autocmd BufRead,BufNewFile *.hpp setfiletype cpp
autocmd BufRead,BufNewFile *.cpp setfiletype cpp
autocmd BufRead,BufNewFile *.cc setfiletype cpp
autocmd BufRead,BufNewFile *.slang setfiletype cpp
autocmd BufRead,BufNewFile *.cu setfiletype cpp
EOF

cat > ~/.vim/ftdetect/html.vim << EOF
autocmd BufRead,BufNewFile *.html setfiletype html
autocmd BufRead,BufNewFile *.css setfiletype html
EOF

cat > ~/.vim/ftdetect/go.vim << EOF
autocmd BufRead,BufNewFile *.go setfiletype go
EOF

cat > ~/.vim/ftplugin/cpp.vim << EOF
setlocal autoindent
setlocal expandtab
setlocal shiftwidth=2
setlocal softtabstop=2
setlocal tabstop=2
EOF

cat > ~/.vim/ftplugin/html.vim << EOF
setlocal autoindent
setlocal expandtab
setlocal shiftwidth=2
setlocal softtabstop=2
setlocal tabstop=2
EOF

cat > ~/.vim/ftplugin/go.vim << EOF
setlocal autoindent
setlocal tabstop=8
setlocal shiftwidth=8
setlocal softtabstop=8
setlocal noexpandtab
EOF

sudo cp ~/.vimrc /root/
sudo chown root:root /root/.vimrc

terminus_font=$(fc-list | grep Terminus | cut -f 2 -d : | sed 's/^[ ]*//g;s/[ ]*$//g' | sed 's/[ ]/\\ /g')

cat > ~/.gvimrc << EOF
set belloff=all
set nowrap

colorscheme industry

set guifont=${terminus_font}\ 9
set guioptions=aegit

set cursorline
set colorcolumn=80
highlight CursorLine guibg=grey10
highlight ColorColumn guibg=grey10

let g:indent_guides_auto_colors = 0
autocmd VimEnter,Colorscheme * :hi IndentGuidesOdd  guibg=grey5 ctermbg=3
autocmd VimEnter,Colorscheme * :hi IndentGuidesEven guibg=grey8 ctermbg=4

let g:indent_guides_start_level=2
let g:indent_guides_guide_size=1

autocmd BufEnter * :IndentGuidesDisable
autocmd BufEnter *.py :IndentGuidesEnable
EOF

git config --global user.email 'sviatoslav.chagaev@gmail.com'
git config --global user.name 'Sviatoslav Chagaev'
git config --global core.editor vim

if ! [ -f ~/.ssh/id_rsa ]; then
	ssh-keygen -q -f ~/.ssh/id_rsa -C 'sviatoslav.chagaev@gmail.com'
fi

cat > ~/.my_bashrc << EOF
unset HISTFILE

export EDITOR=$(which vim)
export LESS=RSi

# Make it so Bash performs filename completion on gv (gvim client), op
# (open file in appropriate app).
complete -F _longopt gv
complete -F _longopt op

alias csc='cscope -Rq'
alias gv='gvim --clientserver socket --remote-silent 2>/dev/null'
alias op='xdg-open'
alias myip='dig +short myip.opendns.com @resolver1.opendns.com -4
	dig +short AAAA myip.opendns.com @resolver1.opendns.com'

colordiff() {
	diff --color=always -u "$@" | less -R
}

source ~/src/vulkan_sdk/default/setup-env.sh >/dev/null 2>&1 || true
EOF

if ! grep 'my_bashrc' ~/.bashrc >/dev/null 2>&1; then
	echo 'source ~/.my_bashrc' >> ~/.bashrc
fi
