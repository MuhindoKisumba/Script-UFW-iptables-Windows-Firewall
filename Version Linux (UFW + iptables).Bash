#!/bin/bash

# ==========================================
#  Firewall Audit Pro
#  Compatible : UFW / iptables
# ==========================================

TARGET=$1
DATE=$(date +"%Y-%m-%d_%H-%M")
REPORT="firewall_audit_$DATE.txt"

if [ -z "$TARGET" ]; then
    echo "Usage: $0 <IP ou Domaine>"
    exit 1
fi

echo "===================================" | tee $REPORT
echo " FIREWALL AUDIT PRO " | tee -a $REPORT
echo " Cible : $TARGET" | tee -a $REPORT
echo " Date   : $DATE" | tee -a $REPORT
echo "===================================" | tee -a $REPORT

# ==========================================
# Détection Firewall
# ==========================================

echo -e "\n[+] Détection du firewall..." | tee -a $REPORT

if command -v ufw >/dev/null 2>&1; then
    echo "[OK] UFW détecté" | tee -a $REPORT
    sudo ufw status verbose | tee -a $REPORT
else
    echo "[INFO] UFW absent" | tee -a $REPORT
fi

if command -v iptables >/dev/null 2>&1; then
    echo -e "\n[OK] iptables détecté" | tee -a $REPORT
    sudo iptables -L -n -v | tee -a $REPORT
else
    echo "[INFO] iptables absent" | tee -a $REPORT
fi

# ==========================================
# Vérification Nmap
# ==========================================

if ! command -v nmap >/dev/null 2>&1; then
    echo "[ERREUR] Nmap non installé."
    exit 1
fi

# ==========================================
# Scan TCP
# ==========================================

echo -e "\n[1] Scan TCP SYN" | tee -a $REPORT
sudo nmap -sS -Pn -p 1-1000 $TARGET | tee -a $REPORT

# ==========================================
# Détection filtrage firewall
# ==========================================

echo -e "\n[2] Détection des ports filtrés" | tee -a $REPORT
sudo nmap -sA -Pn $TARGET | tee -a $REPORT

# ==========================================
# Scan UDP
# ==========================================

echo -e "\n[3] Scan UDP" | tee -a $REPORT
sudo nmap -sU --top-ports 50 $TARGET | tee -a $REPORT

# ==========================================
# Détection IDS / Firewall
# ==========================================

echo -e "\n[4] Détection Firewall/IDS" | tee -a $REPORT
sudo nmap -sV --script firewall-bypass,firewall-detect $TARGET | tee -a $REPORT

echo -e "\n===================================" | tee -a $REPORT
echo " Audit terminé : $REPORT"
echo "==================================="