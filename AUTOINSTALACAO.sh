#!/bin/bash
set -e
trap 'echo "FALHOU no comando: $BASH_COMMAND"' ERR
clear && \
export HISTSIZE=0 && \
export HISTFILESIZE=0 && \
unset HISTFILE && \
export MAKEFLAGS="-j$(nproc)" && \
export CFLAGS="-O2 -g0 -pipe" && \
export CXXFLAGS="$CFLAGS" && \
export KCFLAGS="$CFLAGS";


BAIXAR() {
PACOTE=$(basename "$1" | sed -E 's/-[0-9].*$//');

echo "desmontando diretorio /C" && \
umount -R /C || true && \
echo "adicionando diretorio /C na RAM" && \
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C && \
echo "baixando pacote $PACOTE" && \
wget -P /C "$1" && \
echo "extraindo pacote $PACOTE" && \
tar -xf /C/"${1##*/}" -C /C > /dev/null 2>&1 && \
echo "removendo pacote $PACOTE" && \
rm -f /C/"${1##*/}"
}


echo "formatando 1 disco rigido valido";
if wipefs -a /dev/nvme0n1 > /dev/null 2>&1; then
DISC="/dev/nvme0n1";
BOOT="/dev/nvme0n1p1";
ROOT="/dev/nvme0n1p2";
else
wipefs -a /dev/sda > /dev/null 2>&1;
DISC="/dev/sda";
BOOT="/dev/sda1";
ROOT="/dev/sda2";
fi && \
parted -s "$DISC" mklabel gpt > /dev/null 2>&1 && \
parted -s "$DISC" mkpart ESP fat32 1MiB 41MiB > /dev/null 2>&1 && \
parted -s "$DISC" set 1 esp on > /dev/null 2>&1 && \
parted -s "$DISC" mkpart primary ext4 41MiB 100% > /dev/null 2>&1 && \
partprobe > /dev/null 2>&1 && \
mkfs.fat -F32 "$BOOT" > /dev/null 2>&1 && \
mkfs.ext4 -F "$ROOT" > /dev/null 2>&1 && \
mount --mkdir -o defaults,rw,noatime "$ROOT" /mnt > /dev/null 2>&1 && \
mount --mkdir -t tmpfs -o rw,nosuid,nodev,noatime,size=100%,nr_inodes=819200,mode=755,inode64,huge=never tmpfs /mnt/run && \
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /mnt/tmp && \
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,size=100% tmpfs /mnt/var/cache && \
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /mnt/var/tmp && \
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,size=100% tmpfs /mnt/var/log && \
mount --mkdir "$BOOT" /mnt/boot > /dev/null 2>&1 && \
mkdir -pv /mnt/{etc,proc,sys,dev} && \
echo "PARTUUID=$(blkid -s PARTUUID -o value "$BOOT") /boot vfat rw,noatime,iocharset=ascii 0 2
PARTUUID=$(blkid -s PARTUUID -o value "$ROOT") / ext4 defaults,rw,noatime 0 1
tmpfs /run tmpfs rw,nosuid,nodev,noatime,size=100%,nr_inodes=819200,mode=755,inode64,huge=never 0 0
proc /proc proc nosuid,noexec,nodev,noatime 0 0
sysfs /sys sysfs nosuid,noexec,nodev,noatime 0 0
devtmpfs /dev devtmpfs mode=0755,nosuid,noatime 0 0
devpts /dev/pts devpts gid=5,mode=0620,noatime 0 0
tmpfs /dev/shm tmpfs nosuid,nodev,noatime 0 0
tmpfs /tmp tmpfs defaults,nosuid,nodev,noatime,mode=1777,size=100% 0 0
tmpfs /var/cache tmpfs defaults,nosuid,nodev,noatime,size=100% 0 0
tmpfs /var/tmp tmpfs defaults,nosuid,nodev,noatime,mode=1777,size=100% 0 0
tmpfs /var/log tmpfs defaults,nosuid,nodev,noatime,size=100% 0 0
tmpfs /home/bux/.cache tmpfs defaults,nosuid,nodev,noatime,uid=1000,gid=1000,mode=700,size=100% 0 0" > /mnt/etc/fstab && \
mount -a -v;

mkdir -p /mnt/etc/init.d;

echo "#!/bin/sh
mount -t proc proc /proc
mount -t sysfs sysfs /sys
mount -t devtmpfs devtmpfs /dev" > /mnt/etc/init.d/rcS;


echo "::sysinit:/etc/init.d/rcS
::askfirst:/bin/sh
::ctrlaltdel:/bin/umount -a -r
::shutdown:/bin/umount -a -r" > /mnt/etc/inittab;


mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;


echo "baixando informacoes do repositorio codigo fonte do linux";
git clone --filter=blob:none --no-checkout --depth=1 https://github.com/torvalds/linux /C;


echo "configurando diretorios do kernel linux";
git -C /C sparse-checkout set --no-cone '/*' \
'!/Documentation/*/' \
'!/arch/*/' '/arch/x86/' '/arch/**/Kconfig*' \
'!/tools/testing/**/*.[ch]' \
'!/fs/exfat/**/*.[ch]' \
'!/fs/ntfs3/**/*.[ch]' \
'!/fs/ntfs/**/*.[ch]' \
'!/fs/btrfs/**/*.[ch]' \
'!/fs/xfs/**/*.[ch]' \
'!/fs/f2fs/**/*.[ch]' \
'!/fs/nfs/**/*.[ch]' \
'!/fs/ocfs2/**/*.[ch]' \
'!/fs/smb/**/*.[ch]' \
'!/fs/nfsd/**/*.[ch]' \
'!/drivers/infiniband/**/*.[ch]' \
'!/drivers/watchdog/**/*.[ch]' \
'!/drivers/xen/**/*.[ch]' \
'!/drivers/virt/**/*.[ch]' \
'!/drivers/virtio/**/*.[ch]' \
'!/drivers/vhost/**/*.[ch]' \
'!/drivers/pinctrl/**/*.[ch]' \
'!/drivers/leds/**/*.[ch]' \
'!/drivers/clk/**/*.[ch]' \
'!/drivers/spi/**/*.[ch]' \
'!/drivers/gpio/**/*.[ch]' \
'!/drivers/regulator/**/*.[ch]' \
'!/drivers/net/wireless/**/*.[ch]' \
'!/net/wireless/**/*.[ch]' \
'!/net/bluetooth/**/*.[ch]';


echo "baixando codigo fonte do linux";
git -C /C checkout;


echo "adicionando diretorio /mnt/COMPILACAO/arch/um/scripts";
mkdir -p /C/arch/um/scripts;


echo "criando arquivo Makefile.rules vazio";
touch /C/arch/um/scripts/Makefile.rules;


echo "alterando limite de TTYs abertos para 6";
sed -i "/#define MAX_NR_CONSOLES/s/\(MAX_NR_CONSOLES[[:space:]]\+\)[0-9]\+/\16/" /C/include/uapi/linux/vt.h;


echo "aplicando configuracao minima de kernel";
make -C /C tinyconfig > /dev/null 2>&1;


echo "configurando modulos do kernel";
/C/scripts/config --file /C/.config \
-e EXPERT -e 64BIT -e SMP -e SCHED_SMT -e SCHED_MC -e X86_X2APIC -e MTRR -e X86_PAT \
-e HIGH_RES_TIMERS -e NO_HZ_IDLE -e HZ_250 -e CC_OPTIMIZE_FOR_PERFORMANCE \
-d MODULES -d SLUB_TINY -d BLK_DEV_INITRD --set-val NR_CPUS 32 \
-e PRINTK -e CMDLINE_BOOL -e CMDLINE_OVERRIDE --set-str CMDLINE "root=PARTUUID=$(blkid -s PARTUUID -o value "$ROOT") rootwait rw console=tty1 init=/bin/sh" \
-e BUG -e BLOCK -e TTY -e VT -e VT_CONSOLE -e UNIX98_PTYS -d LEGACY_PTYS -e MAGIC_SYSRQ \
-e DEVTMPFS -d DEVTMPFS_MOUNT -e BINFMT_ELF -e BINFMT_SCRIPT -e MULTIUSER \
-e PROC_FS -e PROC_SYSCTL -e SYSFS -e TMPFS -e TMPFS_POSIX_ACL -e TMPFS_XATTR -e SHMEM -e SYSVIPC \
-e FUTEX -e EPOLL -e SIGNALFD -e TIMERFD -e EVENTFD -e AIO -e FILE_LOCKING -e ADVISE_SYSCALLS \
-e POSIX_TIMERS -e INOTIFY_USER -e FHANDLE -e AUTOFS_FS \
-e CGROUPS -e MEMCG -e CGROUP_SCHED -e FAIR_GROUP_SCHED -e CGROUP_PIDS \
-e NAMESPACES -e UTS_NS -e TIME_NS -e IPC_NS -e USER_NS -e PID_NS -e NET_NS \
-e SECCOMP -e SECCOMP_FILTER -e IA32_EMULATION -e COMPAT_32BIT_TIME -e IKCONFIG -e IKCONFIG_PROC -e NTSYNC \
-d CRYPTO -d CRYPTO_HMAC -d CRYPTO_SHA256 -d CRYPTO_USER_API_HASH \
-e FW_LOADER -e RTC_CLASS -e RTC_DRV_CMOS -e RTC_HCTOSYS -e RTC_SYSTOHC \
-e ACPI -e ACPI_PROCESSOR -e ACPI_BUTTON -e PCI -e PCI_MSI -e DMI -e DMIID \
-e CPU_FREQ -e X86_INTEL_PSTATE -e X86_AMD_PSTATE -e CPU_IDLE -e INTEL_IDLE \
-e HWMON -e SENSORS_CORETEMP -e SENSORS_K10TEMP \
-e BLK_DEV_NVME -e ATA -e SATA_AHCI -e SCSI -e BLK_DEV_SD \
-e PARTITION_ADVANCED -e EFI_PARTITION \
-e USB_SUPPORT -e USB -e USB_PCI -e USB_XHCI_HCD -e USB_XHCI_PCI -e USB_EHCI_HCD -e USB_EHCI_PCI \
-e USB_STORAGE -e USB_UAS \
-e EXT4_FS -d BTRFS_FS -d BTRFS_FS_POSIX_ACL -e FAT_FS -d VFAT_FS -e NLS -e NLS_CODEPAGE_437 -e NLS_ASCII -e NLS_UTF8 \
--set-str FAT_DEFAULT_IOCHARSET ascii \
-e EFI -e EFI_STUB -e EFIVAR_FS -e FB -e FB_EFI -e FB_DEVICE -e FRAMEBUFFER_CONSOLE \
-e DRM -e DRM_KMS_HELPER -e DRM_FBDEV_EMULATION -e DRM_CLIENT_DEFAULT_FBDEV \
-e DRM_I915 -e DRM_XE -e DRM_AMDGPU -e DRM_AMD_DC -e DRM_NOUVEAU -e EXTRA_FIRMWARE --set-str EXTRA_FIRMWARE_DIR "/FIRMWARE" \
-e INPUT -e INPUT_EVDEV -e INPUT_KEYBOARD -e KEYBOARD_ATKBD -e INPUT_MOUSE -e MOUSE_PS2 \
-e SERIO -e SERIO_I8042 -e INPUT_MISC -e INPUT_UINPUT \
-e HID_SUPPORT -e HID -e HID_GENERIC -e USB_HID -e HIDRAW \
-e SOUND -e SND -e SND_PCI -e SND_HDA_INTEL -d SND_HDA_CODEC_REALTEK \
-d SND_HDA_GENERIC -e SND_HDA_CODEC_HDMI -e SND_USB_AUDIO \
-e NET -e INET -e IPV6 -e UNIX -e PACKET -e NETDEVICES -e NET_CORE -e IP_MULTIPLE_TABLES -e RFKILL \
-e ETHERNET -e NET_VENDOR_REALTEK -e R8169 -e REALTEK_PHY \
-d WIRELESS -d CFG80211 -d MAC80211 -d WLAN -d WLAN_VENDOR_INTEL -d IWLWIFI -d IWLMVM \
-e USB_NET_DRIVERS -e USB_USBNET -e USB_NET_CDCETHER -e USB_NET_CDC_NCM -e USB_NET_RNDIS_HOST \
-d NEW_LEDS -d LEDS_CLASS -d LEDS_TRIGGERS -d RFKILL_LEDS -d SND_HDA_GENERIC_LEDS -d SND_CTL_LED -d INPUT_LEDS \
-d ZSTD_COMPRESS -d ZSTD_DECOMPRESS \
-d DEBUG -d DEBUG_KERNEL -d DEBUG_INFO -d DEBUG_INFO_DWARF_TOOLCHAIN_DEFAULT -d DEBUG_INFO_DWARF4 \
-d DEBUG_INFO_DWARF5 -d DEBUG_MUTEXES -d DEBUG_SPINLOCK -d DEBUG_ATOMIC_SLEEP -d DEBUG_PREEMPT;



echo "configurando dependencias linux";
make -C /C olddefconfig > /dev/null 2>&1;


echo "compilando linux";
make -C /C;


echo "criando diretorio /mnt/boot/EFI/BOOT";
mkdir -p /mnt/boot/EFI/BOOT;


echo "movendo linux pro diretorio /boot/EFI/BOOT";
mv /C/arch/x86/boot/bzImage /mnt/boot/EFI/BOOT/BOOTX64.EFI;


echo "criando diretorio /usr/lib/firmware";
mkdir -p /mnt/FIRMWARE;


echo "baixando informacoes do repositorio de firmware";
git clone --filter=blob:none --no-checkout --depth=1 https://gitlab.com/kernel-firmware/linux-firmware.git /mnt/FIRMWARE;


echo "configurando diretorios de firmware";
git -C /mnt/FIRMWARE sparse-checkout set --no-cone '/*' \
'!/ath*k*' '!/mediatek' \
'!/rtw8*' '!/bnx2x' \
'!/cxgb*' '!/wil6210.*' \
'!/ti-connectivity' '!/dvb-*' \
'!/dvb_*' '!/tigon' \
'!/dpaa2' '!/nxp' \
'!/dabusb' '!/3com' \
'!/go7007' '!/keyspan*' \
'!/mellanox' '!/qcom' \
'!/netronome' '!/brcm' \
'!/qed' '!/mrvl' \
'!/intel/iwlwifi' '!/radeon' \
'!/agere_*' '!/ar5523.bin' \
'!/ar7010*.fw' '!/ar9170-*.fw' \
'!/ar9271.fw' '!/htc_*.fw' \
'!/carl9170*' '!/atmel' \
'!/cypress' '!/lbtf_usb.bin' \
'!/libertas' '!/morsemicro' \
'!/mwl8k' '!/mwlwifi' \
'!/rsi' '!/rsi_91x.fw' \
'!/rt[0-9]*.bin' '!/rtlwifi' \
'!/sdd_sagrad_*.bin' '!/vntwusb.fw' \
'!/wfx' '!/rtl_bt' \
'!/amd-ucode' '!/hfi1_*' \
'!/LICENSE*' '!/sms1xxx-*' \
'!/isdbt_*' '!/myri10ge_*' \
'!/s5p-*' '!/ql2*.bin' \
'!/r8a779x_*' '!/README*' \
'!/wsm_22.bin';


echo "baixando firmware";
git -C /mnt/FIRMWARE checkout;


BAIXAR https://ftp.gnu.org/gnu/binutils/binutils-2.45.tar.xz
env -C /C/binutils-2.45 ./configure \
--prefix=/usr \
--enable-gold \
--enable-ld=default \
--enable-plugins \
--disable-nls \
--disable-werror;
make -C /C/binutils-2.45;
make -C /C/binutils-2.45 install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-GLSLANG,BUILD-GLSLANG};
git clone --depth=1 https://github.com/KhronosGroup/glslang.git /C/CODIGOFONTE-GLSLANG;
cmake -S /C/CODIGOFONTE-GLSLANG -B /C/BUILD-GLSLANG \
-G "Unix Makefiles" \
-DCMAKE_BUILD_TYPE=Release \
-DCMAKE_INSTALL_PREFIX=/usr \
-DENABLE_OPT=OFF \
-DBUILD_TESTING=OFF;
make -C /C/BUILD-GLSLANG;
make -C /C/BUILD-GLSLANG install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-WAYLANDPROTOCOLS,BUILD-WAYLANDPROTOCOLS};
git clone --depth=1 https://gitlab.freedesktop.org/wayland/wayland-protocols.git /C/CODIGOFONTE-WAYLANDPROTOCOLS;
meson setup /C/BUILD-WAYLANDPROTOCOLS /C/CODIGOFONTE-WAYLANDPROTOCOLS \
--prefix=/WAYLANDPROTOCOLS \
--buildtype=release \
-Dtests=false
ninja -C /C/BUILD-WAYLANDPROTOCOLS;
DESTDIR=/ ninja -C /C/BUILD-WAYLANDPROTOCOLS install;


BAIXAR https://gcc.gnu.org/pub/gcc/releases/gcc-16.2.0/gcc-16.2.0.tar.xz;
env -C /C/gcc-16.2.0 ./contrib/download_prerequisites;
env -C /C/gcc-16.2.0 ./configure \
--prefix=/GCC \
--enable-languages=c,c++ \
--disable-multilib \
--disable-nls \
--disable-bootstrap \
--disable-libsanitizer \
--disable-libssp \
--disable-libquadmath \
--disable-libgomp \
--disable-libvtv \
--disable-libatomic \
--disable-lto \
--disable-libstdcxx-pch \
--disable-libitm \
--disable-libmudflap \
--disable-checking \
--without-isl \
--disable-graphite \
--disable-libada \
--disable-libgdiagnostics \
--disable-gcov \
--disable-libgm2 \
--disable-vtable-verify \
--disable-liboffloadmic \
--disable-libcc1;
make -C /C/gcc-16.2.0;
make -C /C/gcc-16.2.0 install;
make -C /C/gcc-16.2.0 DESTDIR=/mnt install;


BAIXAR https://ftp.gnu.org/gnu/glibc/glibc-2.44.tar.xz;
mkdir -p /C/glibc-2.44/build;
env -C /C/glibc-2.44/build ../configure \
--prefix=/GLIBC \
--disable-werror \
--disable-profile \
--disable-nscd;
make -C /C/glibc-2.44/build;
make -C /C/glibc-2.44/build DESTDIR=/mnt install;


BAIXAR https://busybox.net/downloads/busybox-1.38.0.tar.bz2;
make -C /C/busybox-1.38.0 defconfig;
make -C /C/busybox-1.38.0 oldconfig;
make -C /C/busybox-1.38.0;
make -C /C/busybox-1.38.0 HOSTCC=cc LDFLAGS="-static" CONFIG_PREFIX=/mnt/BUSYBOX install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-WAYLAND,BUILD-WAYLAND};
git clone --depth=1 https://gitlab.freedesktop.org/wayland/wayland.git /C/CODIGOFONTE-WAYLAND;
meson setup /C/BUILD-WAYLAND /C/CODIGOFONTE-WAYLAND \
--prefix=/WAYLAND \
--buildtype=release \
-Ddocumentation=false \
-Ddtd_validation=false \
-Dtests=false;
ninja -C /C/BUILD-WAYLAND;
DESTDIR=/mnt ninja -C /C/BUILD-WAYLAND install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-MESA,BUILD-MESA};
git clone --depth=1 https://gitlab.freedesktop.org/mesa/mesa.git /C/CODIGOFONTE-MESA;
meson setup /C/BUILD-MESA /C/CODIGOFONTE-MESA \
--prefix=/MESA \
--buildtype=release \
-Dplatforms=wayland \
-Dglx=disabled \
-Dbuild-tests=false \
-Dzlib=disabled \
-Dshader-cache=disabled \
-Dgbm=enabled \
-Denable-glcpp-tests=false;
ninja -C /C/BUILD-MESA;
DESTDIR=/mnt ninja -C /C/BUILD-MESA install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-VULKANHEADERS,BUILD-VULKANHEADERS};
git clone --depth=1 https://github.com/KhronosGroup/Vulkan-Headers.git /C/CODIGOFONTE-VULKANHEADERS;
cmake S /C/CODIGOFONTE-VULKANHEADERS -B /C/BUILD-VULKANHEADERS \
-DCMAKE_BUILD_TYPE=Release \
-DCMAKE_INSTALL_PREFIX=/VULKANHEADERS;
make -C /C/BUILD-VULKANHEADERS;
make -C /C/BUILD-VULKANHEADERS DESTDIR=/mnt install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-VULKANLOADER,BUILD-VULKANLOADER};
git clone --depth=1 https://github.com/KhronosGroup/Vulkan-Loader.git /C/CODIGOFONTE-VULKANLOADER;
cmake S /C/CODIGOFONTE-VULKANLOADER -B /C/BUILD-VULKANLOADER \
-DCMAKE_BUILD_TYPE=Release \
-DCMAKE_INSTALL_PREFIX=/VULKANLOADER \
-DCMAKE_INSTALL_LIBDIR=lib/x86_64-linux-gnu \
-DVULKAN_HEADERS_INSTALL_DIR=/VULKANHEADERS \
-DBUILD_TESTS=OFF \
-DBUILD_WSI_XCB_SUPPORT=OFF \
-DBUILD_WSI_XLIB_SUPPORT=OFF \
-DBUILD_WSI_WAYLAND_SUPPORT=ON;
make -C /C/BUILD-VULKANLOADER;
make -C /C/BUILD-VULKANLOADER DESTDIR=/mnt install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-LIBDRM,BUILD-LIBDRM};
git clone --depth=1 https://gitlab.freedesktop.org/mesa/drm.git /C/CODIGOFONTE-LIBDRM;
meson setup /C/BUILD-LIBDRM /C/CODIGOFONTE-LIBDRM \
--prefix=/LIBDRM \
--buildtype=release \
-Dtests=false \
-Dudev=true \
-Dvalgrind=disabled;
ninja -C /C/BUILD-LIBDRM;
DESTDIR=/mnt ninja -C /C/BUILD-LIBDRM install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-LIBXKBCOMMON,BUILD-LIBXKBCOMMON};
git clone --depth=1 https://github.com/xkbcommon/libxkbcommon.git /C/CODIGOFONTE-LIBXKBCOMMON;
meson setup /C/BUILD-LIBXKBCOMMON /C/CODIGOFONTE-LIBXKBCOMMON \
--prefix=/LIBXKBCOMMON \
--buildtype=release \
-Denable-tools=false \
-Denable-x11=false \
-Denable-docs=false \
-Denable-wayland=false;
ninja -C /C/BUILD-LIBXKBCOMMON;
DESTDIR=/mnt ninja -C /C/BUILD-LIBXKBCOMMON install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-PIXMAN,BUILD-PIXMAN};
git clone --depth=1 https://gitlab.freedesktop.org/pixman/pixman.git /C/CODIGOFONTE-PIXMAN;
meson setup /C/BUILD-PIXMAN /C/CODIGOFONTE-PIXMAN \
--prefix=/PIXMAN \
--buildtype=release \
-Dlibpng=disabled \
-Dtests=disabled \
-Ddemos=disabled;
ninja -C /C/BUILD-PIXMAN;
DESTDIR=/mnt ninja -C /C/BUILD-PIXMAN install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-SEATD,BUILD-SEATD};
git clone --depth=1 https://github.com/kennylevinsen/seatd.git /C/CODIGOFONTE-SEATD;
meson setup /C/BUILD-SEATD /C/CODIGOFONTE-SEATD \
--prefix=/SEATD \
--buildtype=release \
-Dlibseat-seatd=enabled \
-Dlibseat-builtin=disabled \
-Dlibseat-logind=disabled \
-Dserver=enabled \
-Dman-pages=disabled \
-Dexamples=disabled;
ninja -C /C/BUILD-SEATD;
DESTDIR=/mnt ninja -C /C/BUILD-SEATD install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/EUDEV;
git clone --depth=1 https://github.com/eudev-project/eudev.git /C/EUDEV;
env -C /C/EUDEV ./autogen.sh;
env -C /C/EUDEV ./configure \
--prefix=/EUDEV \
--disable-manpages \
--disable-introspection \
--disable-gtk-doc \
--disable-programs \
--disable-hwdb \
--disable-blkid \
--disable-selinux \
--disable-kmod \
--disable-mtd_probe;
make -C /C/EUDEV;
make -C /C/EUDEV DESTDIR=/mnt install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-EVDEV,BUILD-EVDEV};
git clone --depth=1 https://gitlab.freedesktop.org/libevdev/libevdev.git /C/CODIGOFONTE-EVDEV;
meson setup /C/BUILD-EVDEV /C/CODIGOFONTE-EVDEV \
--prefix=/EVDEV \
--buildtype=release \
-Dtests=disabled \
-Ddocumentation=disabled;
ninja -C /C/BUILD-EVDEV;
DESTDIR=/mnt ninja -C /C/BUILD-EVDEV install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-LIBINPUT,BUILD-LIBINPUT};
git clone --depth=1 https://gitlab.freedesktop.org/libinput/libinput.git /C/CODIGOFONTE-LIBINPUT;
meson setup /C/BUILD-LIBINPUT /C/CODIGOFONTE-LIBINPUT \
--prefix=/LIBINPUT \
--buildtype=release \
-Ddocumentation=false \
-Dtests=false \
-Ddebug-gui=false \
-Dmtdev=false \
-Dlibwacom=false;
ninja -C /C/BUILD-LIBINPUT;
DESTDIR=/mnt ninja -C /C/BUILD-LIBINPUT install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/HWDATA;
git clone --depth=1 https://github.com/vcrhonek/hwdata.git /C/HWDATA;
env -C /C/HWDATA ./configure \
--prefix=/HWDATA \
--datadir=/HWDATA/share \
--disable-blacklist;
make -C /C/HWDATA;
make -C /C/HWDATA DESTDIR=/mnt install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-DISPLAYINFO,BUILD-DISPLAYINFO};
git clone --depth=1 https://gitlab.freedesktop.org/emersion/libdisplay-info.git /C/CODIGOFONTE-DISPLAYINFO;
meson setup /C/BUILD-DISPLAYINFO /C/CODIGOFONTE-DISPLAYINFO \
--prefix=/DISPLAYINFO \
--buildtype=release \
-Dtests=false \
-Dpnp-ids=enabled;
ninja -C /C/BUILD-DISPLAYINFO;
DESTDIR=/mnt ninja -C /C/BUILD-DISPLAYINFO install;


umount -R /C || true;
mount --mkdir -t tmpfs -o defaults,nosuid,nodev,noatime,mode=1777,size=100% tmpfs /C;
mkdir -p /C/{CODIGOFONTE-WLROOTS,BUILD-WLROOTS};
git clone --depth=1 https://gitlab.freedesktop.org/wlroots/wlroots.git /C/CODIGOFONTE-WLROOTS;
meson setup /C/BUILD-WLROOTS /C/CODIGOFONTE-WLROOTS \
--prefix=/WLROOTS \
--buildtype=release \
-Dexamples=false \
-Dxwayland=disabled \
-Dxcb-errors=disabled \
-Drenderers=vulkan \
-Dbackends=drm,libinput \
-Dallocators=gbm \
-Dsession=enabled \
-Dlibliftoff=disabled;
ninja -C /C/BUILD-WLROOTS;
DESTDIR=/mnt ninja -C /C/BUILD-WLROOTS install;


gcc /C/CODIGOFONTE-WLROOTS/tinywl/tinywl.c -o /mnt/usr/bin/tinywl;


#echo "sobrescrevendo arquivo vconsole.conf no diretorio /etc";
#echo "KEYMAP=us
#FONT=lat9w-16" > /mnt/etc/vconsole.conf;


#echo "adicionando caracteres portugues brasileiro";
#echo "pt_BR.UTF-8 UTF-8" > /mnt/etc/locale.gen;


#echo "adicionando idioma portugues brasileiro";
#echo "LANG=pt_BR.UTF-8" > /mnt/etc/locale.conf;


#echo "adicionando nome bux ao usuario root no arquivo hostname";
#echo bux > /mnt/etc/hostname;


#echo "adicionando senha bux ao usuario root";
#echo -e "bux\nbux" | passwd root > /dev/null 2>&1;


#echo "adicionando usuario normal com nome bux";
#useradd -m -g users -G wheel bux;


#echo "adicionando senha bux ao usuario normal";
#echo -e "bux\nbux" | passwd bux > /dev/null 2>&1;


#echo "aplicando caracteres portugues brasileiro";
#locale-gen > /dev/null 2>&1;


echo "adicionando conexão ipv6 no sistema";
echo "127.0.0.1 localhost.localdomain localhost
::1 localhost.localdomain localhost
127.0.0.1 bux.localdomain bux" > /mnt/etc/hosts;


#echo "criando arquivo .bash_profile";
#echo "export HISTSIZE=0;
#export HISTFILESIZE=0;
#unset HISTFILE;" > /mnt/home/bux/.bash_profile;


#echo "criando diretorio /home/bux/.config";
#mkdir -p /mnt/home/bux/.config;


#echo "adicionando permissões de usuario normal no diretorio /home/bux/.config";
#chown -R 1000:1000 /mnt/home/bux/.config;


#echo "alterando permissões de leitura e escrita no diretorio /home/bux/.config";
#chmod -R u+rwX /mnt/home/bux/.config;


#echo "removendo linhas que começam com jogo da velha e espaços vazios";
#sed -i "/^\s*#/d; /^\s*$/d" \
#/mnt/home/bux/.bash_logout \
#/mnt/etc/{sudoers,\
#sudo.conf,\
#environment,\
#gai.conf,\
#host.conf,\
#healthd.conf,\
#mkinitcpio.conf,\
#libva.conf,\
#vconsole.conf,\
#fuse.conf,\
#ts.conf,\
#fstab} || true;


echo "desmontando diretorio /mnt";
umount -R /mnt || true;


echo "reiniciando";
#reboot;
