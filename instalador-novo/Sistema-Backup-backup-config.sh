#!/bin/sh
# ============================================
# Categoria: Sistema
# Subcategoria: Backup
# Classificação: Indispensável
# FUNÇÃO: backup-config
# Arquivo: Sistema-Backup-backup-config.sh
# Descrição: Faz backup da config e termina a fila
# ============================================

# --- ID FISICO: É O ARQUIVO QUE ELE CRIA DE VERDADE ---
ID_VERIFICAR="/root/backup-config.tar.gz"

# --- AZUL VIVO NOVO ---
AZUL="\033[104m\033[97m"
AMARELO="\033[1;33m"
VERDE="\033[1;32m"
CIANO="\033[1;36m"
BRANCO="\033[0;37m"
RESET_COR="\033[0m"

DIR=$(dirname "$0")

printf "%b" "$AZUL"
clear
echo "=================================================="
echo "$AMARELO INSTALACAO - SISTEMA / BACKUP $RESET_COR"
echo "=================================================="
echo "Fazendo backup da config..."
printf "%b" "$RESET_COR"

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Faz o backup de verdade da config do sistema
sysupgrade -b "$ID_VERIFICAR"
echo "[OK] Backup criado em: $ID_VERIFICAR"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, ERA O ULTIMO DA FILA ---
echo "[EU TERMINEI] Todos os 8 instalados!"
sh "$DIR/instalar-tudo.sh" --fim

printf "%b" "$RESET_COR"
exit 0
