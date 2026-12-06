#!/bin/sh
# ============================================
# Categoria: Proteção
# Subcategoria: Botão RESET
# Classificação: Indispensável
# FUNÇÃO: handler-botao-reset
# Arquivo: Protecao-BotaoRESET-handler-botao-reset.sh
# Descrição: Confirma RESET e passa o bastao pro proximo
# ============================================

# Cores estilo instalação antiga do Windows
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
echo "$AMARELO INSTALACAO - PROTECAO / BOTAO RESET $RESET_COR"
echo "=================================================="

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
if [ "$BUTTON" = "reset" ] && [ "$ACTION" = "pressed" ]; then
  if [ -f "$DIR/aguardando-reset" ]; then
    touch "$DIR/reset-confirmado"
    logger "RESET confirmado - Protecao / Botao RESET"
    echo "RESET confirmado."
  else
    echo "Botao RESET pressionado, mas sem aguardando-reset."
  fi
else
  echo "Handler do botao RESET instalado. Aguardando pressionar o botao."
fi

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$(dirname "$0")/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
