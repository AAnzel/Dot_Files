#!/bin/bash

# The master bash script for setting up a freshly installed system



# 0.0: installing package manager
# To execute: save and `chmod +x ./brew-install-script.sh` then `./brew-install-script.sh`
/usr/bin/ruby -e "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/master/install)"

# 0.1: updating system
echo
echo "================= Updating system ================="
brew tap homebrew/cask
brew tap homebrew/bundle
brew update -v


# 1.0: installing all of the programs
echo
echo "================= Installing programs ================="
brew bundle

# 2.0: copying configuration files
echo
echo "================= Copying configuration files ================="
cp to_do_list.txt ~/Documents/
cp -r zed/  alacritty/ ~/.config/

# Installing oh-my-zsh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"


# Adding .bashrc entry
if ! grep -qF '# >>> Custom PS1 >>>' ~/.zshrc; then
    cat >> ~/.zshrc <<'EOF'

# >>> Custom PS1 >>>
export PS1="\[$(tput bold)\]\[\033[38;5;39m\]\u\[$(tput sgr0)\]@\h | \[$(tput bold)\]\d\[$(tput sgr0)\] | \[$(tput bold)\]\t\[$(tput sgr0)\] \$(git branch 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/(\1)/')
[\w] \$ \[$(tput sgr0)\]"
# <<< Custom PS1 <<<
EOF
fi


# 3.0: installing Miniconda and packages
echo
echo "================= Installing Miniconda ================="
mkdir -p ~/miniconda3
curl https://repo.anaconda.com/miniconda/Miniconda3-latest-MacOSX-arm64.sh -o ~/miniconda3/miniconda.sh
bash ~/miniconda3/miniconda.sh -b -u -p ~/miniconda3
rm -rf ~/miniconda3/miniconda.sh

echo
echo "================= Installing Miniconda and pip packages ================="
conda update --all -y
conda clean --all -y
#pip install streamlit

# 4.0: Git config
echo
echo "================= Git config =============="
git config --global user.name "AAnzel"
git config --global user.email "44969003+AAnzel@users.noreply.github.com"
git config --global core.editor "nano"

# 5.0: manual work
echo
echo "================= To do ================="
cd ~/
echo "1. Create and add new SSH key to GitHub, Azure, etc."
