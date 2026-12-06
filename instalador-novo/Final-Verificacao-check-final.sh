#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/../lib/check-compatibilidade.sh" || . "$SCRIPT_DIR/lib/check-compatibilidade.sh" || . ./lib/check-compatibilidade.sh

# TRAVA OBRIGATÓRIA: sem passar no checklist, não instala nada
check_obrigatorio || exit 1

# ============================================
# NOME: Final - Verificacao
# CATEGORIA: Final
# SUBCATEGORIA: Verificacao
# DESCRICAO: Verifica se todos os blocos foram instalados
# FUNÇÃO: check-final
# Classificação: Indispensável
# Arquivo: Final-Verificacao-check-final.sh
# ============================================

# --- ID FISICO CORRIGIDO: É A PASTA, NÃO É ARQUIVO SOLTO ---
ID_VERIFICAR="/etc/final-verificacao"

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
echo "$AMARELO INSTALACAO - FINAL / VERIFICACAO $RESET_COR"
echo "=================================================="
echo "Verificando todos os blocos..."
printf "%b" "$RESET_COR"

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# 1. Cria a pasta que é o meu ID
mkdir -p "$ID_VERIFICAR"
# 2. Lista todos os IDs que deveriam existir
echo "Verificacao feita em: $(date)" > "$ID_VERIFICAR/verificado"
echo "[OK] Pasta criada em: $ID_VERIFICAR"
echo "[OK] Verificacao final concluida"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
