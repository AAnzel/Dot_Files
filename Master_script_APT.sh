#!/bin/bash

# The master bash script for setting up a freshly installed system
set -Eeuo pipefail

# 0.0: updating system
echo
echo "================= Updating system ================="
sudo apt update
sudo apt full-upgrade -y


# 1.0: installing all of the programs
echo
echo "================= Installing programs ================="
sudo apt install -y fastfetch conky-all rclone ruby-full ruby-dev libyaml-dev build-essential libssl-dev pkg-config imagemagick optipng sassc curl ca-certificates
sudo gem install bundler
flatpak remote-add --if-not-exists --user flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak remote-add --if-not-exists --user cosmic https://apt.pop-os.org/cosmic/cosmic.flatpakrepo
flatpak install --noninteractive --user -y flathub com.belmoussaoui.Authenticator com.heroicgameslauncher.hgl com.microsoft.Edge com.viber.Viber de.bund.ausweisapp.ausweisapp2 org.bunkus.mkvtoolnix-gui org.keepassxc.KeePassXC org.libreoffice.LibreOffice org.qbittorrent.qBittorrent org.signal.Signal org.videolan.VLC org.zotero.Zotero
flatpak install --noninteractive --user -y cosmic com.github.nwxnw.cosmic-ext-whether dev.cappsy.CosmicExtAppletDrives

flatpak override --user \
  --filesystem=~/Games \
  --filesystem=~/Downloads \
  com.heroicgameslauncher.hgl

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
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 1.2: Installing Mullvad
sudo curl -fsSLo /usr/share/keyrings/mullvad-keyring.asc https://repository.mullvad.net/deb/mullvad-keyring.asc
echo "deb [signed-by=/usr/share/keyrings/mullvad-keyring.asc arch=$( dpkg --print-architecture )] https://repository.mullvad.net/deb/stable stable main" | sudo tee /etc/apt/sources.list.d/mullvad.list
sudo apt update
sudo apt install -y mullvad-vpn

# 1.3: Installing Zed
curl -f https://zed.dev/install.sh | sh

# 1.4: Installing Ollama
curl -fsSL https://ollama.com/install.sh | sh
sudo systemctl stop ollama
sudo systemctl disable ollama

# 2.0: copying configuration files
echo
echo "================= Copying configuration files ================="
cp to_do_list.txt ~/Documents/
cp -r conky_configs/ ~/.config/
mkdir -p ~/.config/autostart/
cp autostart/* ~/.config/autostart/


echo "================= Keyboard Light Activation ================="
cp legion_kb_light/* ~/Documents/
echo 'SUBSYSTEM=="usb", ATTR{idVendor}=="048d", ATTR{idProduct}=="c965", MODE="0666"' | sudo tee /etc/udev/rules.d/99-kblight.rules > /dev/null && sudo udevadm control --reload-rules && sudo udevadm trigger --subsystem-match=usb

cp -r zed/ ~/.config/

# Adding .bashrc entry
if ! grep -qF '# >>> Custom PS1 >>>' ~/.bashrc; then
    cat >> ~/.bashrc <<'EOF'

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
wget https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O ~/miniconda3/miniconda.sh
bash ~/miniconda3/miniconda.sh -b -u -p ~/miniconda3
source ~/miniconda3/bin/activate
conda init --all
rm -rf ~/miniconda3/miniconda.sh

echo
echo "================= Installing Miniconda and pip packages ================="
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
