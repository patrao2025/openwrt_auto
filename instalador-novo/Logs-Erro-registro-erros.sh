#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/../lib/check-compatibilidade.sh" || . "$SCRIPT_DIR/lib/check-compatibilidade.sh" || . ./lib/check-compatibilidade.sh

# TRAVA OBRIGATÓRIA: sem passar no checklist, não instala nada
check_obrigatorio || exit 1

# ============================================
# Categoria: Logs
# Subcategoria: Erro
# Classificação: Indispensável
# FUNÇÃO: registro-erros
# Arquivo: Logs-Erro-registro-erros.sh
# Descrição: Cria log de erros e passa o bastao pro proximo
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
echo "$AMARELO INSTALACAO - LOGS / ERRO $RESET_COR"
echo "=================================================="
echo "Criando arquivo de registro de erros..."

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
touch "$DIR/erros.log"
echo "[OK] Criado: $DIR/erros.log"
# Aqui voce pode colocar sua regra de log depois
# Exemplo: echo "$(date) - Erro registrado" >> "$DIR/erros.log"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$(dirname "$0")/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
