#!/bin/sh
# ============================================
# Categoria: Logs
# Subcategoria: Acesso
# Classificação: Indispensável
# FUNÇÃO: registro-acessos
# Arquivo: Logs-Acesso-registro-acessos.sh
# Descrição: Cria pasta de logs de acesso e passa o bastao pro proximo
# ============================================

# --- ID FISICO: É A PASTA QUE ELE CRIA NA MEMORIA ---
ID_VERIFICAR="/var/log/acessos"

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
echo "$AMARELO INSTALACAO - LOGS / ACESSO $RESET_COR"
echo "=================================================="
echo "Criando pasta de logs de acesso..."
printf "%b" "$RESET_COR"

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Cria a pasta fisica na memoria que é o meu ID
mkdir -p "$ID_VERIFICAR"
touch "$ID_VERIFICAR/acessos.log"
echo "[OK] Pasta criada em: $ID_VERIFICAR"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
