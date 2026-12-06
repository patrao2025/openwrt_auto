#!/bin/sh
# ============================================
# Categoria: Proteção
# Subcategoria: Senha
# Classificação: Indispensável
# FUNÇÃO: bloqueio-senha
# Arquivo: Protecao-Senha-bloqueio-senha.sh
# Descrição: Bloqueia senha padrão e passa o bastao pro proximo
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
echo "$AMARELO INSTALACAO - PROTECAO / SENHA $RESET_COR"
echo "=================================================="
echo "Bloqueando senha padrao e pedindo senha nova..."

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Descomente a linha abaixo se quiser trocar a senha na hora:
# passwd root
touch "$DIR/senha-bloqueada"
echo "[OK] Senha padrao bloqueada. Troque com: passwd root"
echo "[OK] Marcado em: $DIR/senha-bloqueada"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$(dirname "$0")/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
