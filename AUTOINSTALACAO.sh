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
-e PRINTK --set-str cmdline 'root=PARTUUID=$(blkid -s PARTUUID -o value "$ROOT") rootwait rw console=tty1 init=/bin/sh' -e BUG -e BLOCK -e TTY -e VT -e VT_CONSOLE -e UNIX98_PTYS -d LEGACY_PTYS -e MAGIC_SYSRQ \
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


echo "copiando linux pro diretorio /boot";
cp /C/arch/x86/boot/bzImage /mnt/boot/bux;


LIMPAR


echo "criando diretorio /usr/lib/firmware";
mkdir -p /mnt/FIRMWARE;


echo "baixando informacoes do repositorio de firmware";
git clone --filter=blob:none --no-checkout --depth=1 https://gitlab.com/kernel-firmware/linux-firmware.git /mnt/FIRMWARE;


echo "configurando diretorios de firmware";
git -C /mnt/FIRMWARE sparse-checkout set --no-cone '/*' \
'!/ath3k-1.fw' \
'!/ath6k' \
'!/ath9k_htc' \
'!/ath10k' \
'!/ath11k' \
'!/ath12k' \
'!/mediatek' \
'!/rtw88' \
'!/rtw89' \
'!/bnx2x' \
'!/cxgb3' \
'!/cxgb4' \
'!/wil6210.*' \
'!/ti-connectivity' \
'!/dvb-*' \
'!/dvb_*' \
'!/tigon' \
'!/dpaa2' \
'!/nxp' \
'!/dabusb' \
'!/3com' \
'!/go7007' \
'!/keyspan' \
'!/keyspan_pda' \
'!/mellanox' \
'!/qcom' \
'!/netronome' \
'!/brcm' \
'!/qed' \
'!/mrvl' \
'!/intel/iwlwifi' \
'!/radeon' \
'!/agere_*' \
'!/ar5523.bin' \
'!/ar7010*.fw' \
'!/ar9170-*.fw' \
'!/ar9271.fw' \
'!/htc_*.fw' \
'!/carl9170*' \
'!/atmel' \
'!/cypress' \
'!/lbtf_usb.bin' \
'!/libertas' \
'!/morsemicro' \
'!/mwl8k' \
'!/mwlwifi' \
'!/rsi' \
'!/rsi_91x.fw' \
'!/rt[0-9]*.bin' \
'!/rtlwifi' \
'!/sdd_sagrad_*.bin' \
'!/vntwusb.fw' \
'!/wfx' \
'!/wsm_22.bin';


echo "baixando firmware";
git -C /mnt/FIRMWARE checkout;


BAIXAR https://gcc.gnu.org/pub/gcc/releases/gcc-16.2.0/gcc-16.2.0.tar.xz;
env -C /C/gcc-16.2.0 ./contrib/download_prerequisites;
env -C /C/gcc-16.2.0 ./configure \
--prefix=/usr \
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
--enable-lto \
--with-system-zlib;
make -C /C/gcc-16.2.0;
make -C /C/gcc-16.2.0 DESTDIR=/mnt install;


BAIXAR https://ftp.gnu.org/gnu/glibc/glibc-2.44.tar.xz;
env -C /C/glibc-2.44 ./configure \
--prefix=/usr \
--disable-werror \
--disable-nscd \
--disable-build-nscd \
--disable-profile \
--disable-mathvec;
make -C /C/glibc-2.44;
make -C /C/glibc-2.44 DESTDIR=/mnt install;


BAIXAR https://busybox.net/downloads/busybox-1.38.0.tar.bz2;
make -C /C defconfig;
make -C /C oldconfig;
make -C /C;
make HOSTCC=cc LDFLAGS="-static" CONFIG_PREFIX=/mnt install;


BAIXAR https://w1.fi/releases/wpa_supplicant-2.12.2.tar.gz;
echo "CONFIG_BACKEND=file
CONFIG_CTRL_IFACE=y
# Wi-Fi
CONFIG_DRIVER_NL80211=y
CONFIG_LIBNL32=y
# Ethernet com autenticação IEEE 802.1X
CONFIG_DRIVER_WIRED=y
CONFIG_IEEE8021X_EAPOL=y
# WPA/WPA2
CONFIG_EAP_TLS=y
CONFIG_EAP_PEAP=y
CONFIG_EAP_TTLS=y" > /C/wpa_supplicant-2.12.2/.config
make -C /C/wpa_supplicant-2.12.2 LDFLAGS="-static";
make -C /C/wpa_supplicant-2.12.2 BINDIR=/usr/bin LIBDIR=/usr/lib DESTDIR=/mnt install;


#echo "adicionando pasta COMPILACAO no diretorio /mnt";
#mkdir -p /mnt/COMPILACAO/{CODIGOFONTE-WLROOTS,BUILD-WLROOTS};


#echo "baixando repositorio do wlroots";
#git clone https://gitlab.freedesktop.org/wlroots/wlroots.git /mnt/COMPILACAO/CODIGOFONTE-WLROOTS;


#echo "adicionando configuracao do wlroots";
#meson setup /COMPILACAO/BUILD-WLROOTS /COMPILACAO/CODIGOFONTE-WLROOTS \
#--prefix=/usr/local \
#--buildtype=release \
#-Dexamples=false \
#-Dxwayland=disabled \
#-Dxcb-errors=disabled \
#-Drenderers=gles2 \
#-Dbackends=drm,libinput \
#-Dallocators=gbm \
#-Dsession=enabled \
#-Dlibliftoff=enabled;


#echo "compilando wlroots";
#ninja -C /COMPILACAO/BUILD-WLROOTS;


#echo "instalando wlroots";
#ninja -C /COMPILACAO/BUILD-WLROOTS install;


#echo "excluindo diretorio /COMPILACAO";
#rm -rf /mnt/COMPILACAO;


#echo "adicionando pasta COMPILACAO no diretorio /mnt";
#mkdir -p /mnt/COMPILACAO/{CODIGOFONTE-SWAY,BUILD-SWAY};


#echo "baixando repositorio do sway";
#git clone https://github.com/swaywm/sway.git /mnt/COMPILACAO/CODIGOFONTE-SWAY;


#echo "adicionando configuracao do sway";
#PKG_CONFIG_PATH=/usr/local/lib/pkgconfig \
#meson setup /COMPILACAO/BUILD-SWAY /COMPILACAO/CODIGOFONTE-SWAY \
#--prefix=/usr/local \
#--buildtype=release \
#-Dswaybar=false \
#-Dswaynag=false \
#-Dtray=disabled \
#-Dgdk-pixbuf=disabled \
#-Dman-pages=disabled \
#-Dbash-completions=false \
#-Dzsh-completions=false \
#-Dfish-completions=false;


#echo "compilando wlroots";
#ninja -C /COMPILACAO/BUILD-SWAY;


#echo "instalando wlroots";
#ninja -C /COMPILACAO/BUILD-SWAY install;


#echo "excluindo diretorio /COMPILACAO";
#rm -rf /mnt/COMPILACAO;


echo "sobrescrevendo arquivo vconsole.conf no diretorio /etc";
echo "KEYMAP=us
FONT=lat9w-16" > /mnt/etc/vconsole.conf;


#echo "adicionando caracteres portugues brasileiro";
#echo "pt_BR.UTF-8 UTF-8" > /mnt/etc/locale.gen;


#echo "adicionando idioma portugues brasileiro";
#echo "LANG=pt_BR.UTF-8" > /mnt/etc/locale.conf;


echo "adicionando nome bux ao usuario root no arquivo hostname";
echo bux > /mnt/etc/hostname;


echo "adicionando senha bux ao usuario root";
echo -e "bux\nbux" | passwd root > /dev/null 2>&1;


#echo "adicionando usuario normal com nome bux";
#useradd -m -g users -G wheel bux;


#echo "adicionando senha bux ao usuario normal";
#echo -e "bux\nbux" | passwd bux > /dev/null 2>&1;


#echo "aplicando caracteres portugues brasileiro";
#locale-gen > /dev/null 2>&1;


#echo "sincronizando relogio";
#hwclock --systohc > /dev/null 2>&1;


echo "adicionando conexão ipv6 no sistema";
echo "127.0.0.1 localhost.localdomain localhost
::1 localhost.localdomain localhost
127.0.0.1 bux.localdomain bux" > /mnt/etc/hosts;


echo "criando autostartx do sway";
echo "export HISTSIZE=0;
export HISTFILESIZE=0;
unset HISTFILE;
if [ \"\$(tty)\" = \"/dev/tty1\" ]; then
LD_LIBRARY_PATH=/usr/local/lib exec sway > /dev/null 2>&1
fi;
sudo rm -rf /home/bux/.bash_history;
clear;
echo \"
INFORMAÇÕES DO SWAY (INTERFACE GRAFICA):
ABRIR/TROCAR TERMINAIS (TTY1, TTY2, TTY3, ...): CTRL + ALT + F1 ATÉ F12, POR PADRÃO O SWAY É EXECUTADO EM TTY1
FECHAR PROGRAMA: SUPER + Z "CURSOR PRECISA ESTA NO ESPAÇO DA JANELA"
REINICIAR CONFIGURAÇÕES DO SWAY: SUPER + X
ENTRA OU SAIR NO MODO TELA CHEIA: SUPER + C "CURSOR PRECISA ESTA NO ESPAÇO DA JANELA"
AUMENTAR VOLUME DO SOM: SUPER + V
DIMINUIR VOLUME DO SOM: SUPER + B
MUTAR MICROFONE: SUPER + N
DESLIGAR MAQUINA: SUPER + 1
REINICIAR MAQUINA: SUPER + 2

ADICIONE ATALHOS DO SWAY NO ARQUIVO DE CONFIGURAÇÃO
NO DIRETÓRIO /home/bux/.config/sway/config,
EXEMPLO DE ATALHO PARA ABRIR FIREFOX:
bindsym \$mod+f firefox
AO RECARREGAR COM SUPER + X E EXECUTAR SUPER + F,
IRÁ ABRIR O FIREFOX CASO ESTEJA INSTADO NO SISTEMA.
\"" > /mnt/home/bux/.bash_profile;


echo "criando diretorio /home/bux/.config";
mkdir -p /mnt/home/bux/.config;


echo "adicionando permissões de usuario normal no diretorio /home/bux/.config";
chown -R 1000:1000 /mnt/home/bux/.config;


echo "alterando permissões de leitura e escrita no diretorio /home/bux/.config";
chmod -R u+rwX /mnt/home/bux/.config;


#echo "criando diretorio /home/bux/.config/sway";
#mkdir -p /mnt/home/bux/.config/sway;


#echo "adicionando diretorio de configuração extra do sway";
#mkdir -p /mnt/etc/sway;


#echo "criando arquivo de configuração do sway nos diretorios /mnt/home/bux/.config/sway/config e /mnt/etc/sway/config";
#echo "set \$mod Mod4
#default_border pixel 1
#default_floating_border none
#input * { pointer_accel 0 }
#output * bg #000000 solid_color
#output * { compositor none }
#bindsym \$mod+z kill
#bindsym \$mod+x reload
#bindsym \$mod+c fullscreen toggle
#bindsym \$mod+v exec pactl set-sink-volume @DEFAULT_SINK@ +1%
#bindsym \$mod+b exec pactl set-sink-volume @DEFAULT_SINK@ -1%
#bindsym \$mod+n exec pactl set-source-mute @DEFAULT_SOURCE@ toggle
#bindsym \$mod+1 poweroff
#bindsym \$mod+2 reboot
#include /etc/sway/config.d/*" | tee \
#/mnt/home/bux/.config/sway/config \
#/mnt/etc/sway/config > /dev/null 2>&1;


echo "removendo linhas que começam com jogo da velha e espaços vazios";
sed -i "/^\s*#/d; /^\s*$/d" \
/mnt/home/bux/.bash_logout \
/mnt/etc/{sudoers,\
sudo.conf,\
environment,\
gai.conf,\
host.conf,\
healthd.conf,\
mkinitcpio.conf,\
libva.conf,\
vconsole.conf,\
fuse.conf,\
ts.conf,\
fstab} || true;


echo "desmontando diretorio /mnt";
umount -R /mnt || true;


echo "reiniciando";
#reboot;
