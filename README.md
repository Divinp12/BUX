____________________________________________________________________________________________________

---------------------------------AVISO LEIA COM ATENÇÃO--------------------------------

OI, SEJA BEM VINDO AO MEU PROJETO QUE SE CHAMA "BUX LINUX", É UM PROJETO QUE AUTOMATIZA A INSTALAÇÃO DO ARCH LINUX PARA QUE NÃO PERCA TEMPO DIGITANDO COMANDOS E TAMBÉM FACILITAR O USO TANTO PARA INICIANTES QUANTO PRA PROFISSIONAIS, O PROCESSO APAGARÁ UM DOS DISPOSITIVOS DE ARMAZENAMENTO QUE ESTÃO CONECTADOS A MAQUINA PARA QUE A INSTALAÇÃO/FORMATAÇÃO SEJA BEM-SUCEDIDA, PARA MAIS INFORMAÇÕES LEIA OS TÓPICOS ABAIXO.

-----------------------------REQUISITOS MINIMOS PARA INSTALAÇÃO--------------------------

BOOT: UEFI ou GPT.

CPU: qualquer um que seja x86_64 ou AMD64.

RAM: 4 GB.

ARMAZENAMENTO: 4 GB.

-----------------------------REQUISITOS MINIMOS PARA USAR--------------------------

BOOT: UEFI ou GPT.

CPU: qualquer um que seja x86_64 ou AMD64.

RAM: 512 MB.

ARMAZENAMENTO: 2 GB.

-----------------------------INSTALAÇÃO-----------------------------------

TENHA UM PENDRIVE VAZIO FAT32 DE 2 GB.

BAIXE A ISO: https://archlinux.c3sl.ufpr.br/iso/2026.12.01/archlinux-x86_64.iso

EXTRAIA OS ARQUIVOS DA ISO NO PENDRIVE.

REINICIE O PC E INICIE O PENDRIVE COMO UEFI OU GPT (BIOS MBR / LEGACY NÃO FUNCIONA).

CONECTE A INTERNET. CASO ESTEJA USANDO CABO CAT OU USB, PROSSIGA A INSTALAÇÃO, MAS SEM FIO USE O COMANDO: iwctl

APÓS APARECER O "Root@Archiso" TIRE O PENDRIVE DO PC E DIGITE: pacman -Sy --noconfirm git; git clone https://github.com/Divinp12/BUX; mv B*/A* ~; chmod 777 A*; ./A*

ESPERE E DIVIRTA-SE ;)

-----------------------INFORMAÇÕES BASICAS DO DESKTOP----------------------------------------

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
NO DIRETÓRIO /home/bux/.config/sway/config

EXEMPLO DE ATALHO PARA ABRIR FIREFOX:
bindsym \$mod+f firefox

AO RECARREGAR COM SUPER + X E EXECUTAR SUPER + F,
IRÁ ABRIR O FIREFOX CASO ESTEJA INSTADO NO SISTEMA.

-----------------------INFORMAÇÕES BASICAS DO TERMINAL---------------------------------------

NOME DO USUARIO ROOT: bux

SENHA DO USUARIO ROOT: bux

NOME DO USUARIO NORMAL: bux

SENHA DO USUARIO NORMAL: bux

INSTALAR PACOTES: i nome-do-pacote

DESISTALAR PACOTES: d nome-do-pacote

ATUALIZAR PACOTES: a nome-do-pacote ou apenas "a" para todos

MOSTRA PACOTES INSTALADOS: m nome-do-pacote ou apenas "m" para todos

----------------------COISAS SUPORTADAS E ADICIONADAS--------------------------------------------

WIFI COM FIO (ETHERNET).

WIFI COM FIO USB.

FONES DE OUVIDO USB DE TODOS OS TIPOS.

TECLADO USB.

MOUSE USB.

ENTRADAS E MONITORES VGA, HDMI, DISPLAYPORT, ETC.

DRM DE VIDEOS INTEL, AMD, NVIDIA E FRAMEBUFFER.

APENAS SISTEMAS DE ARQUIVOS BTRFS E FAT32.

TRANSFERENCIA DE ARQUIVOS APENAS EM DISPOSITIVOS USB OU SATA.
APENAS EM DISPOSITIVOS QUE POSSUEM SISTEMAS DE ARQUIVOS COMO BTRFS E FAT32.

----------------------COISAS REMOVIDAS E NÃO ADICIONADAS--------------------------------------------
ATENÇÃO TODA ESSA LISTA ABAIXO ILUSTRANDO REMOÇÕES NÃO IMPEDE DO USUARIO INSTALA-LO E
CONFIGURA-LO MANUALMENTE. ESSES SUPORTES REMOVIDOS E INUTILIZAVEIS PODEM TER SIDO
NÃO ADICIONADOS DEVIDO AO SCRIPT NÃO COMPILA-LOS COMO MODULOS, FIRMWARES OU INSTALAR PROGRAMAS TERCEIROS...

WIFI SEM FIO (WIRELESS), PLACAS DE REDES SEM FIO TANTO INTERNAS SOLDADA EM PLACAS MÃE QUANTO EXTERNAS COMO EM USB.

BLUETOOTH, PLACAS DE BLUETOOTH DE TANTO INTERNAS SOLDADA EM PLACAS MÃE QUANTO EXTERNAS COMO EM USB.

FONE DE OUVIDO DO TIPO P2.

SISTEMAS DE ARQUIVOS EXT4, EXT3, EXT2, EXFAT, NFS, XFS, NTFS, ETC.

DRM DE VIDEOS ARM, ARM64, RISC-V, MEDIATEK, SNAPDRAGON, EXYNOS, POWERPC, ETC.

CONEXÃO PATA.

BIOS LEGACY/MBR.

----------------------PACOTES POPULARES (OPCIONAL)--------------------------------

google chrome (PACOTE QUEBRADO) = i google-chrome

firefox = i firefox

VLC (visualizador de audio e video) = i vlc

onlyoffice (visualizador/modificador gratis de pdf, word, etc) = i onlyoffice

visualizador de fotos = i ristretto

(des)compactador de arquivos = i xarchiver tar xz unzip unrar

obs studio = i obs-studio

wine (versão estável) = i wine wine-mono wine-gecko

telegram = i telegram-desktop

discord = i discord

steam = i steam

java (console) = i jdk

minecraft java (pirata) = i sklauncher-bin

minecraft java (original) = i minecraft-launcher

minecraft bedrock (original não oficial, precisa ter comprado pela play store) = i mcpelauncher-linux

mupen64 (emulador de nintendo 64) = i mupen64plus-qt

ppsspp (emulador de playstation portable) = i ppsspp

pcsx2 (emulador de playstation 2) = i pcsx2-git

rpcs3 (emulador de playstation 3) = i rpcs3-git

sober (roblox player {funcionando}) = i flatpak && flatpak install flathub org.vinegarhq.Sober -y

vinegar (roblox player {quebrado} e roblox studio {funcionando}) = i flatpak && flatpak install flathub org.vinegarhq.Vinegar -y

parsec = i parsec-bin

heroic games launcher (launcher nao oficial de epic games, GOG e amazon prime) = i heroic-games-launcher-bin

lutris = i lutris

____________________________________________________________________________________________________
MANGOHUD (OPCIONAL)

Uma ferramenta de monitoramento de desempenho para jogos no Linux...

Instalar: i mangohud

Use na steam na “opções de inicialização” = mangohud %command%

Use em jogos “executáveis” = mangohud COMANDO_DE_EXECUÇÃO

PARA MAIS INFORMAÇÕES ACESSE: https://github.com/flightlessmango/MangoHud

____________________________________________________________________________________________________
BLUETOOTH (OPCIONAL)

Para usar o Bluetooth é preciso ter o chip Bluetooth no seu hardware ou ter um dispositivo externo como USB Bluetooth. Porém pode haver uma imcompatibilidade dependendo da versão do Bluetooth.

instalar: i bluez bluez-tools bluez-utils blueman && sudo systemctl start bluetooth && sudo systemctl enable bluetooth && echo "[Policy]" > /etc/bluetooth/main.conf && echo "AutoEnable=true" >> /etc/bluetooth/main.conf

_________________________________________________________________________________________________________________________

CASO NÃO TENHA O PACOTE QUE QUEIRA POR AQUI NESTA PÁGINA, PROCURE PELO SITE OFICIAL DO ARCH LINUX:

https://aur.archlinux.org/packages

____________________________________________________________________________________________________

VEJA SE OS JOGOS SÃO COMPATIVEIS NAS DISTROS LINUX NO SITE PROTONDB

https://www.protondb.com/explore
____________________________________________________________________________________________________
