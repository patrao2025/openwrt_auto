#!/bin/sh
# ============================================
# Categoria: Logs
# Subcategoria: Acesso
# Classificação: Indispensável
# FUNÇÃO: registro-acessos
# Arquivo: Logs-Acesso-registro-acessos.sh
# Descrição: Cria log de acessos e passa o bastao pro proximo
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
echo "$AMARELO INSTALACAO - LOGS / ACESSO $RESET_COR"
echo "=================================================="
echo "Criando arquivo de registro de acessos..."

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
touch "$DIR/acessos.log"
echo "[OK] Criado: $DIR/acessos.log"
# Aqui voce pode colocar sua regra de log depois
# Exemplo: echo "$(date) - Acesso registrado" >> "$DIR/acessos.log"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$(dirname "$0")/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
