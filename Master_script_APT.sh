#!/bin/bash

# The master bash script for setting up a freshly installed system


# 0.0: updating system
echo
echo "================= Updating system ================="
sudo apt update
sudo apt full-upgrade -y


# 1.0: installing all of the programs
echo
echo "================= Installing programs ================="
sudo apt install -y fastfetch conky-all rclone ruby-full ruby-devel libyaml-devel imagemagick optipng sassc curl ca-certificates
sudo gem install bundler
flatpak install --noninteractive -y flathub com.belmoussaoui.Authenticator com.github.nwxnw.cosmic-ext-whether com.github.tchx84.Flatseal com.heroicgameslauncher.hgl com.microsoft.Edge com.viber.Viber de.bund.ausweisapp.ausweisapp2 dev.cappsy.CosmicExtAppletDrives org.bunkus.mkvtoolnix-gui org.keepassxc.KeePassXC org.libreoffice.LibreOffice org.qbittorrent.qBittorrent org.signal.Signal org.videolan.VLC org.zotero.Zotero

# 1.1: installing Docker
sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-compose-v2 docker-doc docker-buildx podman-docker containerd runc | cut -f1)
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 1.2: Installing Mullvad
sudo curl -fsSLo /usr/share/keyrings/mullvad-keyring.asc https://repository.mullvad.net/deb/mullvad-keyring.asc
echo "deb [signed-by=/usr/share/keyrings/mullvad-keyring.asc arch=$( dpkg --print-architecture )] https://repository.mullvad.net/deb/stable stable main" | sudo tee /etc/apt/sources.list.d/mullvad.list
sudo apt update
sudo apt install mullvad-vpn

# 1.3: Installing Zed
sudo curl -f https://zed.dev/install.sh | sh


# 2.0: copying configuration files
echo
echo "================= Copying configuration files ================="
cp to_do_list.txt ~/Documents/
cp -r conky_configs/ ~/.config/
cp conky.desktop ~/.config/autostart/

cp -r zed/ ~/.config/

# Adding .bashrc entry
echo -e '\n############# Added by Aleksandar ##############\nexport PS1="\[$(tput bold)\]\[\033[38;5;39m\]\u\[$(tput sgr0)\]@\h | \[$(tput bold)\]\d\[$(tput sgr0)\] | \[$(tput bold)\]\t\[$(tput sgr0)\] \$(git branch 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/(\1)/')\n[\w] \\$ \[$(tput sgr0)\]"\n###################################################\n' >> ~/.bashrc


# 3.0: installing Miniconda and packages
echo
echo "================= Installing Miniconda ================="
mkdir -p ~/miniconda3
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O ~/miniconda3/miniconda.sh
bash ~/miniconda3/miniconda.sh -b -u -p ~/miniconda3
source ~/miniconda3/bin/activate
conda init --all
rm -rf ~/miniconda3/miniconda.sh

echo
echo "================= Installing Miniconda and pip packages ================="
conda update --all -y
conda install -y numpy pandas scikit-learn
conda install -y -c conda-forge jupyterlab plotly
conda update --all -y
conda clean --all -y
conda update --all -y
conda clean --all -y

# 4.0: Git config
echo
echo "================= Git config =============="
git config --global user.name "AAnzel"
git config --global user.email "44969003+AAnzel@users.noreply.github.com"

# 5.0: manual work
echo
echo "================= To do ================="
cd ~/
echo "1. Configure rclone."
echo "2. Create and add new SSH key to GitHub, Azure, etc."
