# trashcan
rmtc command in terminal. which deletes files recoverable

## You need to install fish:

Debian:
```bash
sudo apt install fish
```

Fedora:
```bash
sudo dnf install fish
```

Arch:
```bash
sudo pacman -S fish
```

## Usage:

Make it executable:
```bash
chmod +x rmtc.fish
```

Install it:
```bash
fish rmtc.fish -i
```

Execute:
```bash
rmtc
```

## Deleting a file/folder:

```bash
rmtc [file/folder]
```

(Trashcan folder: ~/.trashcan/)

## Options: Usage: rmtc [option]

## --help, -h

Shows a help message

```bash
rmtc --help
```

```bash
rmtc -h
```

## --install, -i: Install the script to /usr/local/bin

```bash
fish rmtc.fish --install
```

## --uninstall, -u: Uninstall the script from /usr/local/bin

```bash
rmtc --uninstall
```

## --list, -l: List all files and folders in the trashcan

```bash
rmtc --list
```

## --empty, -e: Empty the trashcan

```bash
rmtc --empty
```

## --restore, -r: Restore a file or folder from the trashcan. Usage: rmtc --restore [file/folder]

If you do not specify the file or folder it will asks for it.

```bash
rmtc --restore [file/folder]
```

This will restore the file to the HOME folder.

## --delete, -d: Delete a file or folder from the trashcan. Usage: rmtc --delete [file/folder]

If you do not specify the file or folder it will asks for it.

```bash
rmtc --delete [file/folder]
```

## --automate, -a: Automatically delete files and folders older than a certain number of days Usage: rmtc --automate [days]

You need crontab to use this:

Debian:
```bash
sudo apt install cron
```

Fedora:
```bash
sudo dnf install cron
```

Arch:
```bash
sudo pacman -S cron
```

You will need to enter how many days older files and folders should be deleted. The deletion process runs automatically every 20 minutes via cron. If checks for any files of folders older than the entered number of days. If there are, it will delete them.

```bash
rmtc --automate
```

## --automateoff, -ao: Turn off automatic deletion

```bash
rmtc --automateoff
```

## ABOUT
This script is written by Zoárd Gódor