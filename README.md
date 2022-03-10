#  Ubuntu-Full-Microsoft-Fonts
Debian/Ubuntu based Linux distros only. This manually downloads Windows 10 from a user provided link or file, then extracts all the fonts and installs them.

# Installation / How-to Use
In order to use, you need to make sure the script has proper permissions
```
chmod +x install.sh
```
Then run the script. 
MAKE SURE YOU DON'T RUN IT AS ROOT/SUDO, YOU WILL BE WARNED AND PROMPTED
```
./install.sh
```
Follow the directions given within the script.\
\
If you have any prompts after being asked for a URL, they are from commands used. You may skip them, however it's recommended to follow their directions

# Self-providing an already existing ISO
Normally, it's recommended to get the latest copy of Windows. However, you may provide a file.
  1. You need to create a folder named "dump".
  2. Drag and drop/Copy the ISO you have into the "dump" folder
  3. Rename the ISO within the "dump" folder to "windows.iso"
  4. Start the script like normal, but instead of putting a URL, put 'noneed'
  5. Script *should* continue like normal

