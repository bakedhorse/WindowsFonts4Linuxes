# WindowsFonts4Linuxes

Extract's Fonts from a provided Windows 11 (or 10) ISO and installs it for your Linux setup.<br>
Will give a choice to be user-only or system-wide installed.

> [!IMPORTANT]
> **No Microsoft materials, such as Fonts or ISOs, are hosted or provided directly by this repository.** <br>
> You must obtain your own ISO from Microsoft's website. The script will provide you instructions.


## Usage

Make the script executable and run it as a normal user:

```bash
chmod +x install.sh
./install.sh
```

Do not run it as root or with sudo. The script warns you if you do.

## Menu Options

When the script starts, it shows these options:

1. Download Windows ISO
2. Install Fonts using Windows ISO
3. Uninstall Fonts

### Download Windows ISO

Paste a Microsoft-generated Windows 10 or Windows 11 ISO link when prompted.

If you press Enter on an empty prompt, it returns to the menu without downloading.

### Install Fonts using Windows ISO

This installs fonts from `dump/windows.iso`.

If the ISO does not exist, the script tells you and returns to the menu.

You will be asked:

1. Whether to install for your user only or system-wide
2. Whether to overwrite existing font files in the target folder

### Uninstall Fonts

This shows a submenu with any detected font install locations and lets you remove them individually.

## Using Your Own ISO

If you already have a Windows ISO:

1. Create the `dump` folder if it does not already exist.
2. Place the ISO inside it.
3. Rename the ISO to `windows.iso`.
4. Use the Install Fonts option from the menu.

