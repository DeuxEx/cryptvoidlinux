#!/bin/bash
# Avbryt skriptet direkt om något kommando misslyckas
set -e


# Sätt svensk tangentbordslayout direkt för installationsmiljön
loadkeys se-latin1 2>/dev/null || loadkeys sv-latin1 2>/dev/null || true


echo "=== Automatisk installation av Void Linux (NVMe + 1GB EFI + LUKS) ==="


# Hjälpfunktion för att hämta, visa och godkänna lösenord
ask_password() {
    local prompt_text="$1"
    local var_name="$2"
    local pass confirm

    while true; do
        read -s -p "$prompt_text: " pass
        echo ""
        if [[ -z "$pass" ]]; then
            echo "Error: The password cant be empty. Try again."
            continue
        fi

        echo "You entered: $pass"
        read -n 1 -p "Do you want to use this password? (y/n): " confirm
        echo ""

        if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
            printf -v "$var_name" "%s" "$pass"
            echo ""
            break
        else
            echo "Okay, try again."
            echo ""
        fi
    done
}



# 1. Samla in information från användaren
read -p "NVMe-disk [/dev/nvme0n1]: " DISK
DISK="${DISK:-/dev/nvme0n1}"

if [[ "$DISK" != /dev/nvme* ]]; then
    echo "Error: This script only supports NVMe-disks (for example /dev/nvme0n1). Canceling."
    exit 1
fi

read -p "Computername (hostname) [void-pc]: " HOSTNAME
HOSTNAME="${HOSTNAME:-void-pc}"

read -p "Username [void]: " USERNAME
USERNAME="${USERNAME:-void}"

echo ""
ask_password "The password for disc encryption (LUKS)" LUKS_PASS
ask_password "The password for root" ROOT_PASS
ask_password "The password for user ($USERNAME)" USER_PASS



# 2. Sätt partitionsnamn för NVMe
PART_EFI="${DISK}p1"
PART_ROOT="${DISK}p2"

echo "WARNING: All data on $DISK ($PART_EFI and $PART_ROOT) will be deleted!"
read -n 1 -p "Are you sure to proceed? (y/n): " CONFIRM
echo ""
if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
    echo "Canceling installations."
    exit 1
fi



# 3. Partitionera disken (1GB EFI, resten Root)
echo "--> Creating partition table on $DISK..."
wipefs -af "$DISK"
parted -s "$DISK" mklabel gpt
parted -s "$DISK" mkpart primary fat32 1MiB 1025MiB
parted -s "$DISK" set 1 esp on
parted -s "$DISK" mkpart primary 1025MiB 100%



# 4. Kryptera root-partitionen med LUKS2
echo "--> Crypting $PART_ROOT..."
printf "%s" "$LUKS_PASS" | cryptsetup luksFormat --type luks2 -q "$PART_ROOT" -
printf "%s" "$LUKS_PASS" | cryptsetup open "$PART_ROOT" cryptroot -



# 5. Formatera och montera filsystem
echo "--> Formats and mounts..."
mkfs.vfat -F32 "$PART_EFI"
mkfs.ext4 -F /dev/mapper/cryptroot

mount /dev/mapper/cryptroot /mnt
mkdir -p /mnt/boot/efi
mount "$PART_EFI" /mnt/boot/efi



# 6. Installera Void Linux bassystem (glibc)
echo "--> Installing base system..."
REPO="https://voidlinux.org"
ARCH="x86_64"

mkdir -p /mnt/var/db/xbps/keys
cp /var/db/xbps/keys/* /mnt/var/db/xbps/keys/

XBPS_ARCH=$ARCH xbps-install -Sy -r /mnt -R "$REPO" base-system cryptsetup grub-x86_64-efi



# 7. Förbered och kör konfiguration inuti chroot
echo "--> Configuring the system..."
UUID_ROOT=$(blkid -s UUID -o value "$PART_ROOT")
UUID_EFI=$(blkid -s UUID -o value "$PART_EFI")



# Skapa fstab
cat <<EOF > /mnt/etc/fstab
/dev/mapper/cryptroot / ext4 defaults 0 1
UUID=$UUID_EFI /boot/efi vfat defaults 0 2
tmpfs /tmp tmpfs defaults,nosuid,nodev 0 0
EOF



# Skapa ett internt skript som körs inuti det nya systemet
cat <<EOF > /mnt/setup-chroot.sh
#!/bin/bash
set -e

echo "$HOSTNAME" > /etc/hostname


# Sätt tidszon och språk (anpassat för Sverige)
ln -sf /usr/share/zoneinfo/Europe/Stockholm /etc/localtime
echo "KEYMAP=se-latin1" >> /etc/rc.conf
echo "sv_SE.UTF-8 UTF-8" >> /etc/default/libc-locales
xbps-reconfigure -f glibc-locales



# Sätt root-lösenord och skapa användare med respektive lösenord
printf "root:%s\n" "\$CHROOT_ROOT_PASS" | chpasswd
useradd -m -G wheel,storage,video,audio -s /bin/bash "$USERNAME"
printf "%s:%s\n" "$USERNAME" "\$CHROOT_USER_PASS" | chpasswd
sed -i 's/# %wheel ALL=(ALL:ALL) ALL/%wheel ALL=(ALL:ALL) ALL/' /etc/sudoers



# Konfigurera GRUB för att låsa upp krypteringen vid boot
echo "GRUB_ENABLE_CRYPTODISK=y" >> /etc/default/grub
sed -i "s|GRUB_CMDLINE_LINUX_DEFAULT=\"|GRUB_CMDLINE_LINUX_DEFAULT=\"rd.luks.uuid=$UUID_ROOT |" /etc/default/grub


grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id="Void"
xbps-reconfigure -fa



# Aktivera grundläggande tjänster (dhcpcd för nätverk)
ln -s /etc/sv/dhcpcd /etc/runit/runsvdir/default/
EOF


chmod +x /mnt/setup-chroot.sh



# Skicka med lösenorden som miljövariabler in i chroot
CHROOT_ROOT_PASS="$ROOT_PASS" CHROOT_USER_PASS="$USER_PASS" xchroot /mnt /setup-chroot.sh



# 8. Städa upp och rensa variabler
unset LUKS_PASS ROOT_PASS USER_PASS
rm /mnt/setup-chroot.sh
umount -R /mnt
cryptsetup close cryptroot

echo "=== Installation complete! You can now reboot. ==="


