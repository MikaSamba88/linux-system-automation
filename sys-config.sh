#!/usr/bin/env bash


############################################
# GLOBAL CONFIG
############################################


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

sudo apt install openssh-server

############################################
# 5.2.3 SSH configuration
############################################

# Ssh directories add & config

sudo mkdir /etc/ssh/sshd_config.d/
sudo chmod 775 /etc/ssh/sshd_config.d/

# Configuration file modification

sudo tee /etc/ssh/sshd_config.d/hardening.conf > /dev/null << 'EOF'

#Port Listens
Port 6622
#NoPassword Pubkey only
PasswordAuthentication no
#Permits
PermitRootLogin no
#Allow specific user
AllowUsers Victor Mika Fatimah Kabir Alex

EOF

sudo chown root:root /etc/ssh/sshd_config.d/hardening.conf
sudo chmod 644 /etc/sshd_config.d/hardening.conf

############################################
# 5.2.4 Firewall (firewalld)
############################################


############################################
# 5.2.5 Docker installation
############################################


############################################
# 5.2.6 Docker permissions
############################################
