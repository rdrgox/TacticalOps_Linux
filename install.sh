#!/bin/bash
# created by Rodrigo (BlackLung)

#Colours
greenColour="\e[0;32m\033[1m"
endColour="\033[0m\e[0m"
redColour="\e[0;31m\033[1m"
blueColour="\e[0;34m\033[1m"
yellowColour="\e[0;33m\033[1m"
purpleColour="\e[0;35m\033[1m"
turquoiseColour="\e[0;36m\033[1m"
grayColour="\e[0;37m\033[1m"

game_dir="$HOME"
work_dir="$HOME/TO_Installer_Temp"

fixed_dir="$work_dir/fixedpack"
linux_dir="$work_dir/linuxpatch"

tov469_zip="TO-Fixed-Pack-v469e.zip"

url_tov469="https://mirror.tactical-ops.eu/client-patches/custom-clients/TO-Fixed-Pack-v469e.zip"

url_to_linux_x64="https://mirror.tactical-ops.eu/client-patches/custom-clients/fixed-pack-addons/TOFP469e-Linux-amd64.zip"
url_to_linux_x86="https://mirror.tactical-ops.eu/client-patches/custom-clients/fixed-pack-addons/TOFP469e-Linux-x86.zip"

function ctrl_c(){
    echo -e "\n\n${redColour}[!] Exiting...${endColour}\n"
    exit 1
}

# ctrl+c
trap ctrl_c SIGINT



echo -e "\n${yellowColour}Select the architecture to install:${endColour}"
echo -e "${blueColour}[1] x64${endColour}"
echo -e "${blueColour}[2] x86${endColour}"

read -p "Option: " arch_option

case "$arch_option" in
    1)
        url_to_linux="$url_to_linux_x64"
        to_linux_zip="TOFP469e-Linux-amd64.zip"
        echo -e "${greenColour}[+] x64 selected${endColour}"
        ;;
    2)
        url_to_linux="$url_to_linux_x86"
        to_linux_zip="TOFP469e-Linux-x86.zip"
        echo -e "${greenColour}[+] x86 selected${endColour}"
        ;;
    *)
        echo -e "${redColour}[!]  Invalid option. Exiting...${endColour}"
        exit 1
        ;;
esac

install_pkg() {
    pkg="$1"

    if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update
        sudo apt-get install -y "$pkg"

    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -Sy --noconfirm "$pkg"

    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y "$pkg"

    elif command -v zypper >/dev/null 2>&1; then
        sudo zypper install -y "$pkg"

    else
        echo -e "${redColour}[!] No se pudo detectar un gestor de paquetes compatible${endColour}"
        exit 1
    fi
}

echo -e "\n\n${blueColour}[!] Checking dependencies...${endColour}\n"

# wget
if ! command -v wget >/dev/null; then
    echo -e "\n\n${greenColour}[+] Installing wget...${endColour}\n"
    install_pkg wget
fi

# unzip
if ! which unzip >/dev/null; then
    echo -e  "\n\n${greenColour}[+] Installing unzip...${endColour}\n"
   install_pkg unzip
fi

echo -e "\n\n${greenColour}[+] Dependencies installed...${endColour}\n"


# Crear carpeta de trabajo
rm -rf "$work_dir"
mkdir -p "$fixed_dir"
mkdir -p "$linux_dir"

cd "$work_dir" || exit 1

# Descargando archivos
echo -e "\n\n${greenColour}[+] Download Tactical Ops Fixed Pack v469e...${endColour}\n"
wget -c --no-check-certificate "$url_tov469" -O "$work_dir/$tov469_zip"

echo -e "\n\n${greenColour}[+] Downloading LinuxFiles Patch...${endColour}\n"
wget -c --no-check-certificate "$url_to_linux" -O "$work_dir/$to_linux_zip"

# extraer carpetas
echo -e "\n\n${greenColour}[+] Extracting Fixed Pack...${endColour}\n"
unzip -o "$work_dir/$tov469_zip" -d "$fixed_dir"

echo -e "\n\n${greenColour}[+] Extracting LinuxFiles Patch...${endColour}\n"
unzip -o "$work_dir/$to_linux_zip" -d "$linux_dir"

# Validar extracción
if [ ! -d "$fixed_dir/TacticalOps" ]; then
    echo -e "\n\n${redColour}[!] ERROR: TacticalOps folder not found inside Fixed Pack.${endColour}\n"
    exit 1
fi

# Instalar el juego completo (Fixed Pack)
echo -e "\n\n${blueColour}[!] Installing Tactical Ops Fixed Pack into $game_dir/TacticalOps ...${endColour}\n"
mkdir -p "$game_dir/TacticalOps"
cp -r "$fixed_dir/TacticalOps/"* "$game_dir/TacticalOps/"

# Aplicar parche Linux solo a System
echo -e "\n\n${blueColour}[!] Applying LinuxFiles Patch${endColour}\n"

# Buscar carpeta System dentro del parche
linux_system_dir=$(find "$linux_dir" -type d -name "System" | head -n 1)

if [ -z "$linux_system_dir" ]; then
    echo -e "\n\n${redColour}[!] ERROR: System folder not found inside LinuxFiles Patch${endColour}\n"
    echo -e "${yellowColour}[!] Extracted patch content:${endColour}\n"
    find "$linux_dir" -maxdepth 3 -type d
    exit 1
fi

echo -e "\n${greenColour}[+] System folder found at:: $linux_system_dir${endColour}"

# Aplicar a TO340
mkdir -p "$game_dir/TacticalOps/TO340/System"
cp -r "$linux_system_dir/"* "$game_dir/TacticalOps/TO340/System/"
echo -e "\n${greenColour}[+] Patch applied to TO340/System${endColour}"

# Aplicar a TO350
mkdir -p "$game_dir/TacticalOps/TO350/System"
cp -r "$linux_system_dir/"* "$game_dir/TacticalOps/TO350/System/"
echo -e "\n${greenColour}[+] Patch applied to TO350/System${endColour}"

rm -rf "$work_dir"

echo -e "\n\n${greenColour}[+] Installation completed successfully.${endColour}\n"