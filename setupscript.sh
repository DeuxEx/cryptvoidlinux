
#1. Prepare Your Build Environment

sudo xbps-install -Sy git bash xbps syslinux dosfstools xorriso squashfs-tools liblz4
git clone https://github.com/void-linux/void-mklive.git
cd void-mklive


#2. Set Up Your Custom Directory & Install Script

mkdir -p custom-overlay/usr/local/bin

#Place your installation script inside custom-overlay/usr/local/bin/ so it is immediately available in the live environment's $PATH:

#automated_install.sh

cp /path/to/your/my-install.sh custom-overlay/usr/local/bin/my-install
chmod +x custom-overlay/usr/local/bin/my-install


#3. Build the Custom ISO
# -a x86_64: Sets the architecture (use x86_64-musl if you want musl libc).
# -b base: Includes the base system and Void's standard utilities.
# -p "...": Lists every package you want pre-installed on the live USB.
# -S "...": Enables runit services in the live environment (e.g., NetworkManager or dhcpcd).
# -I ./custom-overlay: Injects your executable script and custom files.


sudo ./mkiso.sh \
  -a x86_64 \
  -b base \
  -p "vim git neovim firefox sway vsv kitty NetworkManager grub-x86_64-efi" \
  -S "NetworkManager" \
  -I ./custom-overlay \
  -o void-custom.iso


#4. Write the ISO to a USB Drive

#Once void-custom.iso finishes building, flash it to your USB stick (replace /dev/sdX with your actual USB device—double-check with lsblk first):

sudo dd bs=4M if=void-custom.iso of=/dev/sdX status=progress oflag=sync





