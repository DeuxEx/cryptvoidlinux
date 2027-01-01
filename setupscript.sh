
#1. Prepare Your Build Environment

sudo xbps-install -Sy git bash xbps syslinux dosfstools xorriso squashfs-tools liblz4
git clone https://github.com/void-linux/void-mklive.git
cd void-mklive


#2. Set Up Your Custom Directory & Install Script

mkdir -p custom-overlay/usr/local/bin

#Place your installation script inside custom-overlay/usr/local/bin/ so it is immediately available in the live environment's $PATH:

#automated_install.sh

#cp /path/to/your/my-install.sh custom-overlay/usr/local/bin/my-install
#chmod +x custom-overlay/usr/local/bin/my-install

cp ../automated_install.sh custom-overlay/usr/local/bin/
chmod +x custom-overlay/usr/local/bin/automated_install.sh

#3. Build the Custom ISO
# -a x86_64: Sets the architecture (use x86_64-musl if you want musl libc).
# -b base: Includes the base system and Void's standard utilities.
# -p "...": Lists every package you want pre-installed on the live USB.
# -S "...": Enables runit services in the live environment (e.g., NetworkManager or dhcpcd).
# -I ./custom-overlay: Injects your executable script and custom files.

chmod +x mklive.sh

#sudo ./mkiso.sh \
#  -a x86_64 \
#  -b base \
#  -p "vim git neovim firefox sway vsv kitty NetworkManager grub-x86_64-efi" \
#  -S "NetworkManager" \
#  -I ./custom-overlay \
#  -o void-custom.iso


sudo ./mklive.sh \
-a x86_64 \
-b base \
-p "vim git neovim firefox sway vsv kitty NetworkManager grub-x86_64-efi" \
-S "NetworkManager" \
-I ./custom-overlay \
-o void-custom.iso

# -a <arch>          Set XBPS_ARCH in the ISO image
# -b <system-pkg>    Set an alternative base package (default: base-system)
# -p "<pkg> ..."     Install additional packages in the ISO image
# -S "<service> ..." Enable services in the ISO image
# -I <includedir>    Include directory structure under given path in the ROOTFS
# -o <file>          Output file name for the ISO image (default: automatic)
# -r <repo>               Use this XBPS repository. May be specified multiple times
# -c <cachedir>           Use this XBPS cache directory (default: ./xbps-cachedir-<arch>)
# -H <host_cachedir>      Use this Host XBPS cache directory (default: ./xbps-cachedir-<host_arch>)
# -k <keymap>             Default keymap to use (default: us)
# -l <locale>             Default locale to use (default: en_US.UTF-8)
# -i <lz4|gzip|bzip2|xz>  Compression type for the initramfs image (default: xz)
# -s <gzip|lzo|xz>        Compression type for the squashfs image (default: xz)
# -g "<pkg> ..."          Ignore packages when building the ISO image
# -e <shell>              Default shell of the root user (must be absolute path).
#                         Set the live.shell kernel argument to change the default shell of anon.
# -C "<arg> ..."          Add additional kernel command line arguments
# -P "<platform> ..."     Platforms to enable for aarch64 EFI ISO images (available: pinebookpro, x13s)
# -T <title>              Modify the bootloader title (default: Void Linux)
# -v linux<version>       Install a custom Linux version on ISO image (default: linux metapackage).
#                         Also accepts linux metapackages (linux-mainline, linux-lts).
# -x <script>             Path to a postsetup script to run before generating the initramfs
#                          (receives the path to the ROOTFS as an argument)
# -K                      Do not remove builddir
# -h                      Show this help and exit
# -V                      Show version and exit







#4. Write the ISO to a USB Drive

#Once void-custom.iso finishes building, flash it to your USB stick (replace /dev/sdX with your actual USB device—double-check with lsblk first):

sudo dd bs=4M if=void-custom.iso of=/dev/sdX status=progress oflag=sync





