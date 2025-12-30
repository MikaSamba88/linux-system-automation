# Grupp5-LinuxProjekt

# Instruction manual for automated system set up

- Firstly, see to that your Ubuntu system is version 24.04 before using/running.

* Running the Script:

- When you have cloned the repository to your system, use the sys-config.sh file either by making it executable with "chmod + x" or running it with "bash ./sys-config.sh".

- At script run, you will at initiation be asked to set a password, this will be used for first time log in for all users that will be created. You will also need to enter your sudo password before the script can commence.

- Note that this script will take some time to run it's course, please let it run without interupption.

* Script finish:

- When the script has finished, admin has to ask for and then set each members ssh ".pub" key into the config system so each member can connect through ssh.
- Note: To be able to run Docker without the use of "sudo", log in and out of your system OR run the command "newgrp Docker".