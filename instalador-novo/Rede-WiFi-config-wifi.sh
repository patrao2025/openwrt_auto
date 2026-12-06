#!/bin/sh
# ============================================
# Categoria: Rede
# Subcategoria: WiFi
# Classificação: Indispensável
# FUNÇÃO: config-wifi
# Arquivo: Rede-WiFi-config-wifi.sh
# Descrição: Configura WiFi e passa o bastao pro proximo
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
echo "$AMARELO INSTALACAO - REDE / WIFI $RESET_COR"
echo "=================================================="
echo "Configurando WiFi..."

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Coloque suas regras aqui. Exemplos:
# uci set wireless.@wifi-iface[0].ssid='MinhaRede'
# uci commit wireless
# wifi reload
touch "$DIR/wifi-configurado"
echo "[OK] WiFi configurado."
echo "[OK] Marcado em: $DIR/wifi-configurado"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$(dirname "$0")/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
