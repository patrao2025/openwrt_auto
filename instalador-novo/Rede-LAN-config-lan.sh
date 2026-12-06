#!/bin/sh
# ============================================
# Categoria: Rede
# Subcategoria: LAN
# Classificação: Indispensável
# FUNÇÃO: config-lan
# Arquivo: Rede-LAN-config-lan.sh
# Descrição: Configura LAN e passa o bastao pro proximo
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
echo "$AMARELO INSTALACAO - REDE / LAN $RESET_COR"
echo "=================================================="
echo "Configurando LAN..."

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Coloque suas regras aqui. Exemplos:
# uci set network.lan.ipaddr='192.168.1.1'
# uci commit network
# /etc/init.d/network reload
touch "$DIR/lan-configurada"
echo "[OK] LAN configurada."
echo "[OK] Marcado em: $DIR/lan-configurada"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$(dirname "$0")/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
