#!/bin/bash

# Script de Monitoring RAM/Swap pour Kali Linux
# Créé pour surveiller les optimisations mémoire

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Fonction pour afficher un séparateur
print_separator() {
    echo -e "${CYAN}════════════════════════════════════════════════════════${NC}"
}

# Fonction pour obtenir l'utilisation en pourcentage
get_percentage() {
    local used=$1
    local total=$2
    echo "scale=1; ($used / $total) * 100" | bc
}

# Fonction principale de monitoring
monitor_memory() {
    clear
    print_separator
    echo -e "${BLUE}🖥️  MONITORING MÉMOIRE - KALI LINUX${NC}"
    echo -e "${CYAN}Mise à jour toutes les 20 secondes (Ctrl+C pour quitter)${NC}"
    print_separator
    echo ""

    # Informations RAM
    mem_total=$(free -m | awk 'NR==2{print $2}')
    mem_used=$(free -m | awk 'NR==2{print $3}')
    mem_free=$(free -m | awk 'NR==2{print $4}')
    mem_available=$(free -m | awk 'NR==2{print $7}')
    mem_percent=$(get_percentage $mem_used $mem_total)

    echo -e "${GREEN}📊 RAM PHYSIQUE${NC}"
    echo -e "  Total       : ${mem_total} Mo"
    echo -e "  Utilisé     : ${mem_used} Mo (${mem_percent}%)"
    echo -e "  Libre       : ${mem_free} Mo"
    echo -e "  Disponible  : ${mem_available} Mo"
    
    # Barre de progression RAM
    ram_bar_length=50
    ram_filled=$((mem_used * ram_bar_length / mem_total))
    printf "  ["
    for ((i=0; i<ram_bar_length; i++)); do
        if [ $i -lt $ram_filled ]; then
            if [ $(echo "$mem_percent > 80" | bc) -eq 1 ]; then
                printf "${RED}█${NC}"
            elif [ $(echo "$mem_percent > 60" | bc) -eq 1 ]; then
                printf "${YELLOW}█${NC}"
            else
                printf "${GREEN}█${NC}"
            fi
        else
            printf "░"
        fi
    done
    printf "]\n"
    echo ""

    # Informations SWAP
    swap_total=$(free -m | awk 'NR==3{print $2}')
    swap_used=$(free -m | awk 'NR==3{print $3}')
    swap_free=$(free -m | awk 'NR==3{print $4}')
    
    if [ $swap_total -gt 0 ]; then
        swap_percent=$(get_percentage $swap_used $swap_total)
    else
        swap_percent=0
    fi

    echo -e "${YELLOW}💾 SWAP TOTAL${NC}"
    echo -e "  Total       : ${swap_total} Mo"
    echo -e "  Utilisé     : ${swap_used} Mo (${swap_percent}%)"
    echo -e "  Libre       : ${swap_free} Mo"
    
    # Barre de progression SWAP
    if [ $swap_total -gt 0 ]; then
        swap_bar_length=50
        swap_filled=$((swap_used * swap_bar_length / swap_total))
        printf "  ["
        for ((i=0; i<swap_bar_length; i++)); do
            if [ $i -lt $swap_filled ]; then
                if [ $(echo "$swap_percent > 50" | bc) -eq 1 ]; then
                    printf "${RED}█${NC}"
                elif [ $(echo "$swap_percent > 25" | bc) -eq 1 ]; then
                    printf "${YELLOW}█${NC}"
                else
                    printf "${GREEN}█${NC}"
                fi
            else
                printf "░"
            fi
        done
        printf "]\n"
    fi
    echo ""

    # Détails des dispositifs SWAP
    echo -e "${CYAN}🔧 DÉTAILS SWAP${NC}"
    swapon --show --noheadings | while read -r line; do
        name=$(echo $line | awk '{print $1}')
        type=$(echo $line | awk '{print $2}')
        size=$(echo $line | awk '{print $3}')
        used=$(echo $line | awk '{print $4}')
        prio=$(echo $line | awk '{print $5}')
        
        if [[ $name == *"zram"* ]]; then
            echo -e "  ${GREEN}⚡ ZRAM${NC}     : $size (utilisé: $used) [Priorité: $prio]"
        elif [[ $name == *"dm"* ]]; then
            echo -e "  ${BLUE}💿 Partition${NC}: $size (utilisé: $used) [Priorité: $prio]"
        else
            echo -e "  ${YELLOW}📄 Fichier${NC}  : $size (utilisé: $used) [Priorité: $prio]"
        fi
    done
    echo ""

    # Paramètres système
    swappiness=$(cat /proc/sys/vm/swappiness)
    cache_pressure=$(cat /proc/sys/vm/vfs_cache_pressure)
    
    echo -e "${BLUE}⚙️  PARAMÈTRES SYSTÈME${NC}"
    echo -e "  Swappiness        : $swappiness (optimal: 10)"
    echo -e "  Cache Pressure    : $cache_pressure (optimal: 50)"
    echo ""

    # Top 5 processus consommant le plus de RAM
    echo -e "${RED}🔝 TOP 5 PROCESSUS (RAM)${NC}"
    ps aux --sort=-%mem | awk 'NR<=6{printf "  %-20s %6s MB  %5s%%\n", $11, int($6/1024), $4}'
    echo ""

    print_separator
    echo -e "${CYAN}Dernière mise à jour : $(date '+%H:%M:%S')${NC}"
}

# Boucle principale
while true; do
    monitor_memory
    sleep 20
done
