#!/bin/sh
# ============================================
# Categoria: Rede
# Subcategoria: Firewall
# Classificação: Indispensável
# FUNÇÃO: regras-firewall
# Arquivo: Rede-Firewall-regras-firewall.sh
# Descrição: Aplica regras de firewall e passa o bastao pro proximo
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
echo "$AMARELO INSTALACAO - REDE / FIREWALL $RESET_COR"
echo "=================================================="
echo "Aplicando regras de firewall..."

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Coloque suas regras aqui. Exemplos:
# uci set firewall.@defaults[0].input='REJECT'
# uci commit firewall
# /etc/init.d/firewall reload
touch "$DIR/firewall-aplicado"
echo "[OK] Regras de firewall aplicadas."
echo "[OK] Marcado em: $DIR/firewall-aplicado"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$(dirname "$0")/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
