#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/../lib/check-compatibilidade.sh" || . "$SCRIPT_DIR/lib/check-compatibilidade.sh" || . ./lib/check-compatibilidade.sh

# TRAVA OBRIGATÓRIA: sem passar no checklist, não instala nada
check_obrigatorio || exit 1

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
echo "Verificando se tem WiFi..."
printf "%b" "$RESET_COR"

# --- DETECTA SE TEM SUPORTE A WIFI ---
# 1. Tem pasta de radio no sistema?
# 2. Tem arquivo wireless?
# 3. Tem radio configurado no uci?
TEM_WIFI=0

if [ -d "/sys/class/ieee80211" ]; then
  TEM_WIFI=1
fi

if [ -f "$ID_VERIFICAR" ]; then
  if uci show wireless 2>/dev/null | grep -q "radio"; then
    TEM_WIFI=1
  fi
fi

# Se nao tem WiFi, pula pro proximo sem perguntar nada
if [ "$TEM_WIFI" = "0" ]; then
  echo ""
  echo "$AMARELO [PULAR] Este aparelho nao tem WiFi. Pulando... $RESET_COR"
  echo "[OK] Sem WiFi, nada para configurar"
  echo ""
  echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"
  echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
  sh "$DIR/instalar-tudo.sh" --proximo
  printf "%b" "$RESET_COR"
  exit 0
fi

echo "[OK] WiFi detectado, continuando..."

# --- PERGUNTA PRO USUARIO QUAL É A REDE PREFERIDA DELE ---
echo ""
echo "$CIANO Qual vai ser sua rede WiFi? $RESET_COR"
echo ""
printf "Digite o nome da rede WiFi [padrao: MinhaRede]: "
read NOME_WIFI
if [ -z "$NOME_WIFI" ]; then
  NOME_WIFI="MinhaRede"
fi

printf "Digite a senha do WiFi [padrao: senha12345]: "
read SENHA_WIFI
if [ -z "$SENHA_WIFI" ]; then
  SENHA_WIFI="senha12345"
fi

echo ""
echo "Voce escolheu: Rede=$NOME_WIFI"
echo "Confirmar? [s/n, padrao: s]: "
read CONFIRMA
if [ "$CONFIRMA" = "n" ] || [ "$CONFIRMA" = "N" ]; then
  echo "Cancelado pelo usuario. Mantendo configuracao atual."
  exit 0
fi

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
uci set wireless.radio0.disabled='0'
uci set wireless.default_radio0.disabled='0'
uci set wireless.default_radio0.ssid="$NOME_WIFI"
uci set wireless.default_radio0.encryption='psk2'
uci set wireless.default_radio0.key="$SENHA_WIFI"
uci commit wireless
wifi reload
echo "[OK] WiFi configurado em: $ID_VERIFICAR"
echo "[OK] Rede escolhida pelo usuario: $NOME_WIFI"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
