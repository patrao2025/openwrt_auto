#!/bin/sh
# ============================================
# Categoria: Sistema
# Subcategoria: Atualizacao
# Classificação: Indispensável
# FUNÇÃO: atualizar-sistema
# Arquivo: Sistema-Atualizacao-atualizar-sistema.sh
# Descrição: Atualiza sistema e passa o bastao pro proximo
# ============================================

# --- ID FISICO: É O ARQUIVO QUE ELE CRIA DE VERDADE ---
ID_VERIFICAR="/etc/sistema-atualizado"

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
echo "$AMARELO INSTALACAO - SISTEMA / ATUALIZACAO $RESET_COR"
echo "=================================================="
echo "Atualizando sistema..."
printf "%b" "$RESET_COR"

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Atualiza o sistema de verdade
opkg update
opkg upgrade
touch "$ID_VERIFICAR"
echo "[OK] Sistema atualizado, arquivo criado em: $ID_VERIFICAR"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
