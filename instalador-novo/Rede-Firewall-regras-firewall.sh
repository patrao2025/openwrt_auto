#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/../lib/check-compatibilidade.sh" || . "$SCRIPT_DIR/lib/check-compatibilidade.sh" || . ./lib/check-compatibilidade.sh

# TRAVA OBRIGATÓRIA: sem passar no checklist, não instala nada
check_obrigatorio || exit 1

# ============================================
# NOME: Rede - Firewall
# CATEGORIA: Rede
# SUBCATEGORIA: Firewall
# DESCRICAO: Aplica regras de firewall
# FUNÇÃO: regras-firewall
# Classificação: Indispensável
# Arquivo: Rede-Firewall-regras-firewall.sh
# ============================================

# --- ID FISICO CORRIGIDO: É A PASTA, NÃO É ARQUIVO SOLTO ---
ID_VERIFICAR="/etc/rede-firewall"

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
echo "$AMARELO INSTALACAO - REDE / FIREWALL $RESET_COR"
echo "=================================================="
echo "Aplicando regras de firewall..."
printf "%b" "$RESET_COR"

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# 1. Cria a pasta que é o meu ID
mkdir -p "$ID_VERIFICAR"
# 2. Cria as regras dentro dela e no lugar do sistema
cat > "$ID_VERIFICAR/regras" <<'EOF'
# Regras customizadas
EOF
cp "$ID_VERIFICAR/regras" "/etc/firewall.user"
touch /etc/firewall.user
/etc/init.d/firewall restart 2>/dev/null
echo "[OK] Pasta criada em: $ID_VERIFICAR"
echo "[OK] Regras aplicadas em: /etc/firewall.user"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
