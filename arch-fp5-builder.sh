#!/bin/bash
set -e

# Configuration
TARGET_DIR="arch-rootfs"
ARCH="aarch64"
PACKAGES="base linux-aarch64 coreutils"
IMAGE_FILE="arch-fp5.img"
IMAGE_SIZE="4G"
PACMAN_CONF="pacman.conf"
MIRROR="http://mirror.archlinuxarm.org/\$arch/\$repo"

# --- Function Definitions ---

check_dependencies() {
    echo "Checking and installing dependencies..."
    sudo apt-get update
    sudo apt-get install -y qemu-user-static arch-install-scripts dosfstools parted pacman-package-manager
}

create_rootfs() {
    echo "Creating rootfs directory..."
    mkdir -p "$TARGET_DIR"

    echo "Creating pacman.conf..."
    cat > "$PACMAN_CONF" <<EOF
[options]
Architecture = $ARCH
CacheDir = /var/cache/pacman/pkg/
HookDir = /etc/pacman.d/hooks/
GPGCheck = Never
SigLevel = Never
ParallelDownloads = 5

[core]
Server = $MIRROR
[extra]
Server = $MIRROR
[community]
Server = $MIRROR
EOF

    echo "Bootstrapping base system with pacstrap..."
    sudo pacstrap -C "$PACMAN_CONF" -c -G -M "$TARGET_DIR" $PACKAGES
}

configure_chroot() {
    echo "Configuring chroot..."
    sudo cp /usr/bin/qemu-aarch64-static "$TARGET_DIR/usr/bin/"
    sudo cp /etc/resolv.conf "$TARGET_DIR/etc/"

    echo "Running commands inside chroot..."
    sudo arch-chroot "$TARGET_DIR" /bin/bash -c "
        echo 'Hello from chroot!'
        hostnamectl set-hostname fp5-arch
    "
}

cleanup() {
    echo "Cleaning up..."
    sudo rm "$TARGET_DIR/usr/bin/qemu-aarch64-static"
    sudo rm "$TARGET_DIR/etc/resolv.conf"
}

create_image() {
    echo "Creating image file..."
    # TODO: Create empty image file with dd
    # TODO: Create filesystem with mkfs.ext4
    # TODO: Mount image and copy rootfs
    # TODO: Unmount image
}


# --- Main script execution ---

check_dependencies
create_rootfs
configure_chroot
cleanup
#create_image # Temporarily disable image creation

echo "Done."
