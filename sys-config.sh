#!/usr/bin/env -e bash


############################################
# GLOBAL CONFIG
############################################

# sudo apt install && sudo apt upgrade -y
# sudo apt install docker -y 

############################################
# USERS AND GROUPS
############################################
# 5.1.1 User creation
############################################


############################################
# 5.1.2 Group creation
############################################


############################################
# 5.1.3 Password configuration
############################################


############################################
# 5.1.4 Shared directory
############################################


############################################
# 5.1.5 Sudo configuration
############################################


############################################
# SYSTEM SETUP
############################################
# 5.2.1 System update
############################################

sudo apt update && sudo apt upgrade -y

############################################
# 5.2.2 SSH server
############################################

# Install ssh 

sudo apt install openssh-server -y
sudo systemctl enable --now ssh 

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
AllowUsers Victor Mika Fatimah Kabir Axel

EOF

sudo chown root:root /etc/ssh/sshd_config.d/hardening.conf
sudo chmod 644 /etc/sshd_config.d/hardening.conf

sudo systemctl reload sshd

if sudo sshd -t; then
	echo -e "\nSSH configuration valid, reloading daemon"
	sudo systemctl reload sshd
else 
	echo "ERROR - Invalid Configuration, aborting process"
	exit 1
fi

############################################
# 5.2.4 Firewall (firewalld)
############################################


# sudo ufw disable && sudo systemctl stop ufw
 
sudo apt install -y firewalld
sudo apt enable --now firewalld 

############################################
# 5.2.5 Docker installation
############################################


############################################
# 5.2.6 Docker permissions
############################################
