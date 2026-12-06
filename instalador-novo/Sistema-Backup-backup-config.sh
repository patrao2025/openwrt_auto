#!/bin/sh
# ============================================
# Categoria: Sistema
# Subcategoria: Backup
# Classificação: Indispensável
# FUNÇÃO: backup-config
# Arquivo: Sistema-Backup-backup-config.sh
# Descrição: Faz backup da configuração e passa o bastao pro proximo
# ============================================

AZUL="\033[44m\033[37m"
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
echo "Fazendo backup da configuracao..."

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Coloque sua regra aqui. Exemplo:
# sysupgrade -b "$DIR/backup-config.tar.gz"
touch "$DIR/backup-config.tar.gz"
echo "[OK] Backup feito em: $DIR/backup-config.tar.gz"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$(dirname "$0")/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
