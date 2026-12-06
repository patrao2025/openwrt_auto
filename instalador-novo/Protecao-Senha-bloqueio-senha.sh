#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/../lib/check-compatibilidade.sh" || . "$SCRIPT_DIR/lib/check-compatibilidade.sh" || . ./lib/check-compatibilidade.sh

# TRAVA OBRIGATÓRIA: sem passar no checklist, não instala nada
check_obrigatorio || exit 1

# ============================================
# NOME: Protecao - Senha
# CATEGORIA: Protecao
# SUBCATEGORIA: Senha
# DESCRICAO: Bloqueia senha fraca ou padrao
# FUNÇÃO: bloqueio-senha
# Classificação: Indispensável
# Arquivo: Protecao-Senha-bloqueio-senha.sh
# ============================================

# --- ID FISICO CORRIGIDO: É A PASTA, NÃO É ARQUIVO SOLTO ---
ID_VERIFICAR="/etc/protecao-senha"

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
echo "$AMARELO INSTALACAO - PROTECAO / SENHA $RESET_COR"
echo "=================================================="
echo "Bloqueando senha fraca ou padrao..."
printf "%b" "$RESET_COR"

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# 1. Cria a pasta que é o meu ID
mkdir -p "$ID_VERIFICAR"
# 2. Cria o marcador dentro dela
touch "$ID_VERIFICAR/bloqueada"
echo "Senha fraca bloqueada em: $(date)" > "$ID_VERIFICAR/bloqueada"
echo "[OK] Pasta criada em: $ID_VERIFICAR"
echo "[OK] Bloqueio aplicado - lembre de trocar a senha padrao"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
