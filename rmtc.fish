#!/usr/bin/env fish

set td "$HOME/.trashcan"
if not test -d "$td"
    set empty 1
end

if test -e "$argv[1]"
    if not mkdir -p "$td"
    echo "Could not create trashcan directory: $td"
    exit
    end
    set name (basename -- "$argv[1]")
    set dest "$td/$name"
    if test -e "$dest"
        set dest "$td/$name."(date +%s)
    end
    if mv "$argv[1]" "$dest"
    touch -- "$dest"
    echo "Moved $argv[1] to trashcan."
    exit
    else
    echo "Failed to move $argv[1] to the trashcan."
    exit
    end
end


switch "$argv[1]"
    case "--help" "-h"
        echo "Usage: rmtc [option]"
        echo "Deleting: rmtc [file/folder]"
        echo "Options:"
        echo ""
        echo "--help, -h: Show this message"
        echo "--install, -i: Install the script to /usr/local/bin"
        echo "--uninstall, -u: Uninstall the script from /usr/local/bin"
        echo "--list, -l: List all files and folders in the trashcan"
        echo "--empty, -e: Empty the trashcan"
        echo "--restore, -r: Restore a file or folder from the trashcan. Usage: rmtc --restore [file/folder]"
        echo "--delete, -d: Delete a file or folder from the trashcan. Usage: rmtc --delete [file/folder]"
        echo "--automate, -a: Automatically delete files and folders older than a certain number of days Usage: rmtc --automate [days]"
        echo "--automateoff, -ao: Turn off automatic deletion"
        exit
    case "--install" "-i"
        sudo cp (status --current-filename) /usr/local/bin/rmtc
        sudo chmod +x /usr/local/bin/rmtc
        echo "Installed. You can now run 'rmtc' from anywhere."
        exit
    case "--uninstall" "-u"
        sudo rm /usr/local/bin/rmtc
        echo "Uninstalled."
        exit
    case "--list" "-l"
        if not test -d "$td"
            echo "Trashcan is empty."
            exit
        end
        # if test -z "$empty"
        ls "$td"
        exit
    case "--empty" "-e"
        if not test -d "$td"
            echo "Trashcan is already empty."
            exit
            end
            read -P "Are you sure you want to continue? This will permanently delete all files and folders from the trashcan. (y/n) " asd
            if test "$asd" != "y"
                echo "Deletion cancelled."
                exit
            end
            rm -rf "$td"
            echo "Trashcan emptied."
            exit
    case "--restore" "-r"
        if not test -d "$td"
            echo "Trashcan is empty."
            exit
        end
        if test -z "$argv[2]"
            read -P "Enter the filename or folder to restore: " file
        else
            set file "$argv[2]"
        end
        set file (string trim -- "$file")
        if test -z "$file"; or string match -q '*/*' -- "$file"; or test "$file" = "."; or test "$file" = ".."
            echo "Invalid name."
            exit
        end
        if not test -e "$td/$file"
            echo "File or folder does not exist in the trashcan."
            exit
        else
            if test -e "$HOME/$file"
                echo "$HOME/$file already exists. Please rename it"
                exit
            end
            if mv "$td/$file" "$HOME"
            echo "Restored $file to $HOME."
            else
            echo "Failed to restore $file."
            end
            exit
        end
    case "--delete" "-d"
        if not test -d "$td"
            echo "Trashcan is empty."
            exit
        end
        if test -z "$argv[2]"
            read -P "Enter the filename or folder name to delete permanently from the trashcan: " file
        else
            set file "$argv[2]"
        end
        set file (string trim -- "$file")
        if test -z "$file"; or string match -q '*/*' -- "$file"; or test "$file" = "."; or test "$file" = ".."
            echo "Invalid name."
            exit
        end
        if not test -e "$td/$file"
            echo "File or folder does not exist in the trashcan."
            exit
        end
        read -P "Are you sure you want to permanently delete $file from the trashcan? (y/n) " asdf
        if test "$asdf" != "y"
            echo "Deletion cancelled"
            exit
        end
        rm -rf "$td/$file"
        echo "$file has been deleted from the trashcan"
        exit
    case "--automate" "-a"
        if not type -q crontab
            read -P "crontab is not installed. Do you want to install it now? (Only on Debian-based systems) (y/n) " cronyn
            if test "$cronyn" = "y"
                if type -q apt
                    sudo apt update && sudo apt install cron && sudo systemctl enable --now cron
                    echo "crontab installed"
                else
                    echo "No apt available. Please install it manually"
                    exit
                end
            else
                echo "Please install crontab manually."
                exit
            end
        end
        read -P "Files older than how many days should be deleted? " days
        if test -z "$days"
            echo "No days specified"
            exit
        end
        if not string match -rq '^[0-9]+$' -- "$days"
            echo "Invalid input"
            exit
        end
        if test "$days" -lt 1
            echo "Invalid input"
            exit
        end
        echo "You need to install rmtc to /usr/local/bin for the cron job to work. If you have not done this yet, please run 'rmtc.fish --install' later."
        read -P "Press enter to continue."
        set cronjob "*/20 * * * * rmtc -cron- $days # rmtc"
        if crontab -l 2>/dev/null | string match -q '*# rmtc*'
            echo "rmtc cron job is already installed."
            exit
        end
        begin
        crontab -l 2>/dev/null
        echo "$cronjob"
        end | crontab -
        echo "Cron job installed"
        if sudo systemctl enable --now cron
            echo "Cron service started."
        else
            echo "Failed to start cron service. Please start it if not already running."
            exit
        end
    case "-cron-"
        set days "$argv[2]"
        if not test -d "$td"
            exit
        end
        set days2 (math "$days - 1")
        find "$td" -mindepth 1 -maxdepth 1 -mtime +"$days2" -print0 | while read -z path
            rm -rf -- "$path"
            echo "Deleted $path from trashcan."
        end
        case "--automateoff" "-ao"
            if crontab -l 2>/dev/null | string match -q '*# rmtc*'
                set aa (crontab -l 2>/dev/null | string match -v '*# rmtc*')
                printf '%s\n' $aa | crontab -
                echo "rmtc cron job removed."
            else
                echo "No rmtc cron job found."
            end
end