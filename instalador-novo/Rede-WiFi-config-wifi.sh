#!/bin/sh
# ============================================
# Categoria: Rede
# Subcategoria: WiFi
# Classificação: Indispensável
# FUNÇÃO: config-wifi
# Arquivo: Rede-WiFi-config-wifi.sh
# Descrição: Configura WiFi e passa o bastao pro proximo
# ============================================

# --- ID FISICO: É O ARQUIVO QUE ELE CONFIGURA DE VERDADE ---
ID_VERIFICAR="/etc/config/wireless"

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
echo "$AMARELO INSTALACAO - REDE / WIFI $RESET_COR"
echo "=================================================="
echo "Configurando WiFi..."
printf "%b" "$RESET_COR"

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Configura o WiFi de verdade no arquivo do sistema
uci set wireless.radio0.disabled='0'
uci set wireless.default_radio0.disabled='0'
uci set wireless.default_radio0.ssid='MinhaRede'
uci set wireless.default_radio0.encryption='psk2'
uci set wireless.default_radio0.key='senha12345'
uci commit wireless
wifi reload
echo "[OK] WiFi configurado em: $ID_VERIFICAR"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
