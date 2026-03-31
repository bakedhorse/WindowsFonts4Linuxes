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

echo "Due to how Microsoft has setup their ISO download of Windows 10/11, you are required to paste a generated link from them"
echo
echo "Head to 'https://www.microsoft.com/en-gb/software-download/windows10ISO' or 'https://www.microsoft.com/en-gb/software-download/windows11'"
echo "Select the edition you want, and then select the language you want" 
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
echo "Choose font installation scope:"
echo "  1) User only ($HOME/.fonts/windows-fonts)"
echo "  2) System-wide (/usr/local/share/fonts/windows-fonts, requires sudo)"
read -p "Install scope [1/2]: " install_scope

if [ "$install_scope" = "2" ]
then
	font_target="/usr/local/share/fonts/windows-fonts"
	use_sudo="yes"
else
	font_target="$HOME/.fonts/windows-fonts"
	use_sudo="no"
fi

user_font_target="$HOME/.fonts/windows-fonts"
system_font_target="/usr/local/share/fonts/windows-fonts"

if [ -d "$user_font_target" ] && [ -n "$(find "$user_font_target" -type f 2>/dev/null | head -n 1)" ]
then
	user_fonts_exist="yes"
else
	user_fonts_exist="no"
fi

if [ -d "$system_font_target" ] && [ -n "$(find "$system_font_target" -type f 2>/dev/null | head -n 1)" ]
then
	system_fonts_exist="yes"
else
	system_fonts_exist="no"
fi

echo
echo "Existing install check:"
if [ "$user_fonts_exist" = "yes" ]
then
	echo " - User folder already has installed fonts: $user_font_target"
else
	echo " - User folder has no detected install: $user_font_target"
fi

if [ "$system_fonts_exist" = "yes" ]
then
	echo " - System folder already has installed fonts: $system_font_target"
else
	echo " - System folder has no detected install: $system_font_target"
fi

if [ "$user_fonts_exist" = "yes" ] || [ "$system_fonts_exist" = "yes" ]
then
	echo
	read -p "Existing install detected. Continue installation? [y/N]: " continue_install
	if [ "$continue_install" != "y" ] && [ "$continue_install" != "Y" ]
	then
		echo "Installation cancelled by user."
		exit 0
	fi
fi

echo
read -p "Overwrite files that already exist in target folder? [y/N]: " overwrite_existing
if [ "$overwrite_existing" = "y" ] || [ "$overwrite_existing" = "Y" ]
then
	overwrite_mode="overwrite"
	sevenzip_overwrite_flag="-aoa"
else
	overwrite_mode="skip"
	sevenzip_overwrite_flag="-aos"
fi

echo 
echo "=========================="
echo 
echo "Starting process, this may have some prompts during install"
echo "Be aware, if any show up, that you can replace files"
echo 
echo "=========================="

# Go to proper directory
mkdir -p ./dump/

if [ ! -f ./dump/windows.iso ]
then
	echo "windows.iso was not found in ./dump/."
	echo "Download it with this script, or place your ISO at ./dump/windows.iso"
	exit 1
fi

cd ./dump/

# Extract Windows image file (Windows 10/11 can use install.wim or install.esd)
if 7z l windows.iso | grep -qi "sources/install.wim"
then
	7z e windows.iso sources/install.wim "$sevenzip_overwrite_flag"
	image_file="install.wim"
elif 7z l windows.iso | grep -qi "sources/install.esd"
then
	7z e windows.iso sources/install.esd "$sevenzip_overwrite_flag"
	image_file="install.esd"
else
	echo "Could not find sources/install.wim or sources/install.esd in the ISO."
	exit 1
fi

# Extract Fonts from the Windows image file
work_font_dir="fonts_extract_tmp"
staged_font_dir="$work_font_dir/staged_fonts"
rm -rf "$work_font_dir"
mkdir -p "$staged_font_dir"

# Use path-preserving extraction for WIM/ESD to avoid hard-link errors with flat extraction.
7z x "$image_file" "*/Windows/Fonts/*" -o"$work_font_dir"/ "$sevenzip_overwrite_flag"

# Flatten extracted fonts into a single staging directory with selected conflict behavior.
if [ "$overwrite_mode" = "overwrite" ]
then
	find "$work_font_dir" -type f -path "*/Windows/Fonts/*" -exec cp -pf {} "$staged_font_dir"/ \;
else
	find "$work_font_dir" -type f -path "*/Windows/Fonts/*" -exec cp -pn {} "$staged_font_dir"/ \;
fi

if [ -z "$(find "$staged_font_dir" -type f | head -n 1)" ]
then
	echo "No font files were extracted from the Windows image."
	exit 1
fi

# Install fonts to selected target
if [ "$use_sudo" = "yes" ]
then
	sudo mkdir -p "$font_target"
	if [ "$overwrite_mode" = "overwrite" ]
	then
		sudo cp -a "$staged_font_dir"/. "$font_target"/
	else
		sudo cp -an "$staged_font_dir"/. "$font_target"/
	fi
	sudo fc-cache -f
else
	mkdir -p "$font_target"
	if [ "$overwrite_mode" = "overwrite" ]
	then
		cp -a "$staged_font_dir"/. "$font_target"/
	else
		cp -an "$staged_font_dir"/. "$font_target"/
	fi
	fc-cache -f
fi

# Remove all junk
rm -f install.wim install.esd
rm -rf "$work_font_dir"

echo
echo "====================================="
echo
echo "Windows fonts were successfully extracted and installed"
echo " Installed fonts are within '$font_target'"
echo
echo "Please note that the ISO is kept, you may manually delete it."
echo "However, any extracted files have been deleted"
echo
echo "====================================="

read -p "FINISHED!"

