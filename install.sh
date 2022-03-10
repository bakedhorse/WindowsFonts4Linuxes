#!/bin/bash

apt install wget p7zip-full

clear

if [ "$EUID" -ne 0 ]
then
	echo "No root/sudo detected"
else
	echo "YOU NEED TO RUN AS A USER, ROOT/SUDO SHOULD NOT BE USED AT ALL!!!"
	echo "THIS COULD CAUSE ISSUE, OR EVEN DAMAGE IMPORTANT FILES!"
	echo
	echo "ONLY CONTINUE IF YOU KNOW WHAT YOU'RE DOING!"
	echo "TYPE 'YES, I UNDERSTAND' to CONTINUE"
	echo
	read -p "| " confirming

	if [ "$confirming" != "YES, I UNDERSTAND" ] 
	then
		exit 1
	fi
fi

echo "Due to how Microsoft has setup their ISO download of Windows 10, you are required to paste a generated link from them"
echo
echo "Head to 'https://www.microsoft.com/en-gb/software-download/windows10ISO', and follow." 

echo "Once you get the '64-Bit' and '32-Bit' downloads, right click on '64-bit' and hit 'Copy Link'"
echo "Paste the copied link into this prompt of the script."
echo
echo "Type 'noneed' and press enter to skip download, only for self-provided or existing iso"
echo

read -p "Enter Download URL: " downlink

if [ "$downlink" != "noneed" ] 
then
	# Create Dump Directory, if not already made
	mkdir -p ./dump/

	# Download ISO
	echo "=========================================="
	echo "Downloading ISO"
	echo 
	wget -O dump/windows.iso $downlink
fi

echo 
echo "=========================="
echo 
echo "Starting process, this may have some prompts during install"
echo "Be aware, if any show up, that you can replace files"
echo 
echo "=========================="

# Go to proper directory
cd ./dump/

# Extract install.wim from ISO
7z e windows.iso sources/install.wim
# Extract Fonts from install.wim
7z e install.wim 1/Windows/{Fonts/"*".{ttf,ttc},System32/Licenses/neutral/"*"/"*"/license.rtf} -ofonts/

# Move font to User dir (this is why you cant use root/sudo, cause it places it to /root otherwise)
mv fonts ~/.fonts

# Update font cache
fc-cache -f

# Remove all junk
rm install.wim
rm fonts/ -r

echo
echo "====================================="
echo
echo "Windows 10 fonts were successfully extracted and installed"
echo " Installed fonts are within '$HOME/.fonts'"
echo
echo "Please note that the ISO is kept, you may manually delete it."
echo "However, any extracted files have been deleted"
echo
echo "====================================="

read -p "FINISHED!"

