#!/usr/bin/env bash

set -e


############################################
# GLOBAL CONFIG
############################################

sudo apt update && sudo apt upgrade -y
# sudo apt install docker -y 

############################################
# USERS AND GROUPS
############################################
# 5.1.1 User creation
############################################

# Group and users configuration
GROUP_NAME="Linux-Group5"
USERS=("Fatima" "Axel" "Victor" "Mika" "Kabir") #Lowercase usernames for best practice?
SHARED_DIR="/opt/${GROUP_NAME}"

for user in "${USERS[@]}"; do
	if ! id "$user" &>/dev/null; then
		sudo useradd -m -s /bin/bash "$user"
	fi
done

############################################
# 5.1.2 Group creation
############################################
if ! getent group "$GROUP_NAME" > /dev/null; then
	sudo groupadd "$GROUP_NAME"
fi


for user in "${USERS[@]}"; do
	sudo usermod -aG "$GROUP_NAME" "$user"
done

############################################
# 5.1.3 Password configuration
############################################


# Interactive and will pause the script for each user
# Ask user in beginning of script which password to set for all?
for user in "${USERS[@]}"; do
	echo "Set password for $user"
	sudo passwd "$user"
	sudo passwd -e "$user"
done

############################################
# 5.1.4 Shared directory
############################################
sudo install -d -m 2775 -o root -g "$GROUP_NAME" "$SHARED_DIR"

############################################
# 5.1.5 Sudo configuration
############################################

SUDO_FILE="/etc/sudoers.d/&{GROUP_NAME}"
# Granting NOPASSWD:ALL gives full root access
# %Linux-Group5 ALL=(ALL) ALL (Users must type sudo but still authenticates user by SSH)
echo "%${GROUP_NAME} ALL=(ALL) NOPASSWD:ALL" | sudo tee "$SUDO_FILE" > /dev/null
sudo chmod 440 "$SUDO_FILE"


############################################
# SYSTEM SETUP
############################################
# 5.2.1 System update
############################################

# sudo apt update && sudo apt upgrade -y

############################################
# 5.2.2 SSH server
############################################

# Install ssh 

sudo apt install openssh-server -y
sudo systemctl enable --now ssh 

echo "openssh-server installed and enabled"

############################################
# 5.2.3 SSH configuration
############################################

# Ssh directories add & config

sudo mkdir -p /etc/ssh/sshd_config.d/
sudo chmod 755 /etc/ssh/sshd_config.d/

# Configuration file modification

sudo tee /etc/ssh/sshd_config.d/hardening.conf > /dev/null << 'EOF'

#Port Listens
Port 6622
#NoPassword Pubkey only
PasswordAuthentication no
PubkeyAuthentication yes
#Permits
PermitRootLogin no
#Allow specific user
AllowUsers Victor Mika Fatima Kabir Axel

EOF

sudo chown root:root /etc/ssh/sshd_config.d/hardening.conf
sudo chmod 644 /etc/ssh/sshd_config.d/hardening.conf
echo "ssh hardening.conf created"

sudo sshd -t

if sudo sshd -t; then
	echo -e "\nSSH configuration valid, reloading daemon"
	sudo systemctl reload sshd
else 
	echo "ERROR - Invalid Configuration, aborting process"
	exit 1
fi

# Keygen for each user created in group

for USER in ${USERS[@]}; do
	USER_HOME="/home/$USER"
	sudo chmod 700 "$USER_HOME/.ssh"
	
	sudo -u "$USER" mkdir -p "$USER_HOME/.ssh"
	sudo chmod 700 "$USER_HOME/.ssh"	

	if [ ! -f "$USER_HOME/.ssh/id_ed25519" ]; then
		sudo -u "$USER" ssh-keygen -t ed25519 -N "" -f "$USER_HOME/.ssh/id_ed25519" -q
		echo "Key Generated for: $USER"
	fi
	
	#ADD CODE TO ADD PUBKEYS INTO authorized_keys folder	

	# Ownership and permissions
	
	sudo chown -R "$USER:$USER" "$USER_HOME/.ssh"
	sudo chmod 600 "$USER_HOME/.ssh/id_ed25519"
	sudo chmod 644 "$USER_HOME/.ssh/id_ed25519.pub"
	sudo chmod 600 "$USER_HOME/.ssh/authorized_keys" 2>/dev/null || true

	echo "Key Generated & Permissions set for: $USER"
done 
	
	
############################################
# 5.2.4 Firewall (firewalld)
############################################

#Disable UFW firewall 
sudo systemctl stop ufw && sudo systemctl disable ufw
 
#Install and activate firewalld
sudo apt install -y firewalld
echo
echo "firewalld installed"
sudo systemctl enable --now firewalld
echo
echo "firewalld enabled on boot"
sudo systemctl status firewalld

#Open port for SSH & Docker
sudo firewall-cmd --permanent --add-port=6622/tcp
sudo firewall-cmd --permanent --add-port=8080/tcp
sudo firewall-cmd --reload
echo
echo "Port 6622 added for ssh & 8080 for Docker"
echo
sudo firewall-cmd --list-ports
echo
############################################
# 5.2.5 Docker installation
############################################
echo "Installing Docker from official repository..."

# Add Docker's official GPG key:
sudo apt update
sudo apt install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update

sudo mkdir -p /etc/docker
sudo chmod 755 /etc/docker
sudo tee /etc/docker/daemon.json > /dev/null <<EOF
{
  "ipv6": false,
  "ip6tables": false,
  "iptables": true
}
EOF

#Installera Docker-paketen
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

#Starta och aktivera Docker
sudo systemctl enable --now docker

sudo systemctl restart docker
############################################
# 5.2.6 Docker permissions
############################################

echo "Adding users to the docker group..."
for user in "${USERS[@]}"; do
	sudo usermod -aG docker "$user"
done
echo "Users added to docker group."

############################################
# 5.3 Docker Service
############################################

echo "Starting automation of Group 5 docker..."

# 1. Bygg Docker-image
sudo docker buildx build -t grupp5-image .

# 2. Skapa mappen för data (för root eller user)
sudo mkdir -p /var/log/grupp5_data
sudo chmod 777 /var/log/grupp5_data

# 3. Installera systemd-service-filen (kopierar den från projektmappen till /etc/systemd/system)
sudo cp my-listener.service /etc/systemd/system/

# 4. Aktivering av tjänsten
sudo systemctl daemon-reload
sudo systemctl enable --now my-listener.service

# 5. Öppna port i brandväggen
echo "open port 8080 for Docker listener..."
sudo firewall-cmd --permanent --add-port=8080/tcp
sudo firewall-cmd --reload

echo "=============================================="
echo "✅ SETUP FOR GRUPP 5 COMPLETE ✅"

