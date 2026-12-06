#!/bin/sh
# ============================================
# Categoria: Sistema
# Subcategoria: Atualizacao
# Classificação: Indispensável
# FUNÇÃO: atualizar-sistema
# Arquivo: Sistema-Atualizacao-atualizar-sistema.sh
# Descrição: Atualiza sistema e passa o bastao pro proximo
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
echo "$AMARELO INSTALACAO - SISTEMA / ATUALIZACAO $RESET_COR"
echo "=================================================="
echo "Atualizando sistema..."

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Coloque suas regras aqui. Exemplos:
# opkg update && opkg upgrade
touch "$DIR/sistema-atualizado"
echo "[OK] Sistema atualizado."
echo "[OK] Marcado em: $DIR/sistema-atualizado"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$(dirname "$0")/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
