#!/bin/bash

apt install wget p7zip-full

iso_path="./dump/windows.iso"
user_font_target="$HOME/.fonts/windows-fonts"
system_font_target="/usr/local/share/fonts/windows-fonts"

pause_return() {
	echo
	read -p "Press Enter to return" _
}

fonts_exist_in_dir() {
	local font_dir="$1"

	if [ -d "$font_dir" ] && [ -n "$(find "$font_dir" -type f 2>/dev/null | head -n 1)" ]
	then
		return 0
	fi

	return 1
}

show_download_instructions() {
	echo "Due to how Microsoft has setup their ISO download of Windows 10/11, you are required to paste a generated link from them"
	echo
	echo "Head to 'https://www.microsoft.com/en-gb/software-download/windows10ISO' or 'https://www.microsoft.com/en-gb/software-download/windows11'"
	echo "Select the edition you want, and then select the language you want"
	echo "Once you get the '64-Bit' and '32-Bit' downloads, right click on '64-bit' and hit 'Copy Link'"
	echo "Paste the copied link into this prompt of the script."
	echo "Then press Enter."
	echo
	echo "Alt. Leave empty and Press Enter to return to the menu."
	echo
}

download_windows_iso() {
	local downlink
	local downlink_trimmed

	clear
	show_download_instructions
	read -p "Enter Download URL: " downlink

	downlink_trimmed="${downlink//[[:space:]]/}"

	if [ -z "$downlink_trimmed" ]
	then
		return
	fi

	mkdir -p ./dump/

	echo "=========================================="
	echo "Downloading ISO"
	echo

	if wget -O "$iso_path" "$downlink"
	then
		echo
		echo "Download finished: $iso_path"
	else
		echo
		echo "Download failed."
	fi

	pause_return
}

install_fonts() {
	local install_scope
	local font_target
	local use_sudo
	local user_fonts_exist
	local system_fonts_exist
	local continue_install
	local overwrite_existing
	local overwrite_mode
	local sevenzip_overwrite_flag

	clear
	mkdir -p ./dump/

	if [ ! -f "$iso_path" ]
	then
		echo "windows.iso was not found in ./dump/."
		echo "Download it with this script, or place your ISO at ./dump/windows.iso"
		pause_return
		return
	fi

	echo "Choose font installation scope:"
	echo "  1) User only ($HOME/.fonts/windows-fonts)"
	echo "  2) System-wide (/usr/local/share/fonts/windows-fonts, requires sudo)"
	read -p "Install scope [1/2]: " install_scope

	if [ "$install_scope" = "2" ]
	then
		font_target="$system_font_target"
		use_sudo="yes"
	else
		font_target="$user_font_target"
		use_sudo="no"
	fi

	if fonts_exist_in_dir "$user_font_target"
	then
		user_fonts_exist="yes"
	else
		user_fonts_exist="no"
	fi

	if fonts_exist_in_dir "$system_font_target"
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
			pause_return
			return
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

	if ! (
		cd ./dump/ || exit 1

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

		work_font_dir="fonts_extract_tmp"
		staged_font_dir="$work_font_dir/staged_fonts"
		rm -rf "$work_font_dir"
		mkdir -p "$staged_font_dir"

		7z x "$image_file" "*/Windows/Fonts/*" -o"$work_font_dir"/ "$sevenzip_overwrite_flag"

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

		rm -f install.wim install.esd
		rm -rf "$work_font_dir"
	)
	then
		pause_return
		return
	fi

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

	pause_return
}

uninstall_fonts_menu() {
	local uninstall_choice
	local confirm_uninstall
	local selected_path
	local selected_use_sudo
	local option_number
	local array_index
	local uninstall_paths=()
	local uninstall_labels=()
	local uninstall_sudo_flags=()

	while true
	do
		clear
		uninstall_paths=()
		uninstall_labels=()
		uninstall_sudo_flags=()
		option_number=2

		echo "Uninstall Fonts"
		echo
		echo "  1) Back"

		if fonts_exist_in_dir "$user_font_target"
		then
			uninstall_paths+=("$user_font_target")
			uninstall_labels+=("User fonts ($user_font_target)")
			uninstall_sudo_flags+=("no")
			echo "  $option_number) Uninstall ${uninstall_labels[${#uninstall_labels[@]}-1]}"
			option_number=$((option_number + 1))
		fi

		if fonts_exist_in_dir "$system_font_target"
		then
			uninstall_paths+=("$system_font_target")
			uninstall_labels+=("System fonts ($system_font_target)")
			uninstall_sudo_flags+=("yes")
			echo "  $option_number) Uninstall ${uninstall_labels[${#uninstall_labels[@]}-1]}"
			option_number=$((option_number + 1))
		fi

		if [ "${#uninstall_paths[@]}" -eq 0 ]
		then
			echo
			echo "No installed Windows font folders were found."
			pause_return
			return
		fi

		echo
		read -p "Choose option: " uninstall_choice

		if [ "$uninstall_choice" = "1" ]
		then
			return
		fi

		case "$uninstall_choice" in
			''|*[!0-9]*)
				echo "Invalid option."
				pause_return
				continue
				;;
		esac

		array_index=$((uninstall_choice - 2))
		if [ "$array_index" -lt 0 ] || [ "$array_index" -ge "${#uninstall_paths[@]}" ]
		then
			echo "Invalid option."
			pause_return
			continue
		fi

		selected_path="${uninstall_paths[$array_index]}"
		selected_use_sudo="${uninstall_sudo_flags[$array_index]}"

		echo
		read -p "Are you sure you want to uninstall fonts from '$selected_path'? [y/N]: " confirm_uninstall
		if [ "$confirm_uninstall" != "y" ] && [ "$confirm_uninstall" != "Y" ]
		then
			echo "Uninstall cancelled."
			pause_return
			continue
		fi

		if [ "$selected_use_sudo" = "yes" ]
		then
			if sudo rm -rf "$selected_path"
			then
				sudo fc-cache -f
				echo "Fonts were removed from '$selected_path'."
			else
				echo "Failed to remove fonts from '$selected_path'."
			fi
		else
			if rm -rf "$selected_path"
			then
				fc-cache -f
				echo "Fonts were removed from '$selected_path'."
			else
				echo "Failed to remove fonts from '$selected_path'."
			fi
		fi

		pause_return
	done
}

main_menu() {
	local menu_choice

	while true
	do
		clear
		echo "Ubuntu Windows Font Installer"
		echo
		echo "  1) Download Windows ISO"
		echo "  2) Install Fonts using Windows ISO"
		echo "  3) Uninstall Fonts"
		echo "  4) Refresh Fonts Cache"
		echo "  5) Exit"
		echo
		read -p "Choose option [1/2/3/4/5]: " menu_choice

		case "$menu_choice" in
			1)
				download_windows_iso
				;;
			2)
				install_fonts
				;;
			3)
				uninstall_fonts_menu
				;;
			4)
				fc-cache -f
				echo "Font cache refreshed."
				pause_return
				;;
			5)
				exit 0
				;;
			*)
				echo "Invalid option."
				pause_return
				;;
		esac
	done
}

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
main_menu

