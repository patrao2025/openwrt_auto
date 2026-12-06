#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/../lib/check-compatibilidade.sh" || . "$SCRIPT_DIR/lib/check-compatibilidade.sh" || . ./lib/check-compatibilidade.sh

# TRAVA OBRIGATÓRIA: sem passar no checklist, não instala nada
check_obrigatorio || exit 1

# ============================================
# NOME: Logs - Acesso
# CATEGORIA: Logs
# SUBCATEGORIA: Acesso
# DESCRICAO: Registra quem acessou o roteador
# FUNÇÃO: registro-acessos
# Classificação: Indispensável
# Arquivo: Logs-Acesso-registro-acessos.sh
# ============================================

# --- ID FISICO CORRIGIDO: É A PASTA, NÃO É ARQUIVO SOLTO ---
ID_VERIFICAR="/etc/logs-acesso"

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
echo "Registrando acessos..."
printf "%b" "$RESET_COR"

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# 1. Cria a pasta que é o meu ID
mkdir -p "$ID_VERIFICAR"
# 2. Cria o arquivo de log dentro dela
touch "$ID_VERIFICAR/acesso.log"
echo "$(date) - Log de acesso criado" >> "$ID_VERIFICAR/acesso.log"
# 3. Mantem compatibilidade com o caminho antigo
mkdir -p /var/log
touch /var/log/acesso
echo "$(date) - Log de acesso criado" >> /var/log/acesso
echo "[OK] Pasta criada em: $ID_VERIFICAR"
echo "[OK] Log criado em: $ID_VERIFICAR/acesso.log"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
