# Configure keyboard layout
[group('linux')]
[linux]
config-keyboard:
    #!/bin/bash
    set -euo pipefail

    # Set the keyboard layout to US international with AltGr.
    setxkbmap us altgr-intl

    # Swap the Caps Lock and Escape keys globally.
    setxkbmap -option caps:swapescape

    # Kingston HyperX Alloy Origins 60: reset the swap for this specific keyboard.
    keyboardIds=$(xinput list | awk '/HyperX Alloy Origins 60\s+id=.*keyboard/ {match($0, /id=([0-9]+)/, arr); print arr[1]}')

    for id in $keyboardIds; do
      setxkbmap -device $id -option ""
    done

# Synchronize system time with internet time server and update hardware clock
[group('linux')]
[linux]
fix-hour:
    sudo ntpd -qg
    sudo hwclock --systohc

# Update Arch Linux mirrorlist
[group('linux')]
[linux]
update-mirrorlist:
    sudo reflector --country 'United States' --verbose --latest 5 --sort rate --save /etc/pacman.d/mirrorlist

# Monitor real-time GPU usage
[group('linux')]
[linux]
nvidia-gpu-consumption:
    watch -n 1 nvidia-smi
