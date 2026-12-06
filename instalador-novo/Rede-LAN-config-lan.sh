#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/../lib/check-compatibilidade.sh" || . "$SCRIPT_DIR/lib/check-compatibilidade.sh" || . ./lib/check-compatibilidade.sh

# TRAVA OBRIGATÓRIA: sem passar no checklist, não instala nada
check_obrigatorio || exit 1

# ============================================
# Categoria: Rede
# Subcategoria: LAN
# Classificação: Indispensável
# FUNÇÃO: config-lan
# Arquivo: Rede-LAN-config-lan.sh
# Descrição: Configura LAN e passa o bastao pro proximo
# ============================================

# --- ID FISICO: É O ARQUIVO QUE ELE CONFIGURA DE VERDADE ---
ID_VERIFICAR="/etc/config/network"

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
echo "$AMARELO INSTALACAO - REDE / LAN $RESET_COR"
echo "=================================================="
echo "Configurando LAN..."
printf "%b" "$RESET_COR"

# --- PERGUNTA PRO USUARIO QUAL É A REDE PREFERIDA DELE ---
echo ""
echo "$CIANO Qual vai ser a rede preferida? $RESET_COR"
echo ""
echo "Exemplo: 192.168.1.1 / 192.168.0.1 / 10.0.0.1"
echo ""
printf "Digite o IP da LAN [padrao: 192.168.1.1]: "
read IP_LAN
# Se apertar Enter, usa o padrao
if [ -z "$IP_LAN" ]; then
  IP_LAN="192.168.1.1"
fi

printf "Digite a mascara [padrao: 255.255.255.0]: "
read MASCARA_LAN
if [ -z "$MASCARA_LAN" ]; then
  MASCARA_LAN="255.255.255.0"
fi

echo ""
echo "Voce escolheu: IP=$IP_LAN / Mascara=$MASCARA_LAN"
echo "Confirmar? [s/n, padrao: s]: "
read CONFIRMA
if [ "$CONFIRMA" = "n" ] || [ "$CONFIRMA" = "N" ]; then
  echo "Cancelado pelo usuario. Mantendo configuracao atual."
  exit 0
fi

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Configura a LAN de verdade com a escolha do usuario
uci set network.lan.ipaddr="$IP_LAN"
uci set network.lan.netmask="$MASCARA_LAN"
uci commit network
/etc/init.d/network restart
echo "[OK] LAN configurada em: $ID_VERIFICAR"
echo "[OK] IP escolhido pelo usuario: $IP_LAN"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
