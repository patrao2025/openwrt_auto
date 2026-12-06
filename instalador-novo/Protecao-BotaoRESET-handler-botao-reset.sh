#!/bin/sh
# ============================================
# Categoria: Proteção
# Subcategoria: Botão RESET
# Classificação: Indispensável
# FUNÇÃO: handler-botao-reset
# Arquivo: Protecao-BotaoRESET-handler-botao-reset.sh
# Descrição: Confirma RESET, lista vizinhos colorido e escolhe instalação
# ============================================

# Cores estilo instalação antiga do Windows
AZUL="\033[44m\033[37m"
AMARELO="\033[1;33m"
VERDE="\033[1;32m"
CIANO="\033[1;36m"
BRANCO="\033[0;37m"
RESET_COR="\033[0m"

DIR=$(dirname "$0")
ARQUIVO_ATUAL=$(basename "$0")
LOG_EXECUTADOS="$DIR/executados.log"

printf "%b" "$AZUL"
clear
echo "=================================================="
echo "$AMARELO INSTALACAO - PROTECAO / BOTAO RESET $RESET_COR"
echo "=================================================="

if [ "$BUTTON" = "reset" ] && [ "$ACTION" = "pressed" ]; then
  if [ -f "$DIR/aguardando-reset" ]; then
    touch "$DIR/reset-confirmado"
    logger "RESET confirmado - Protecao / Botao RESET"
    echo "RESET confirmado."
  fi
fi

touch "$LOG_EXECUTADOS"
grep -qx "$ARQUIVO_ATUAL" "$LOG_EXECUTADOS" || echo "$ARQUIVO_ATUAL" >> "$LOG_EXECUTADOS"

echo ""
echo "$AMARELO PENDENTES                      | JA EXECUTADOS $RESET_COR"
echo "-------------------------------|-------------------------------"
for VIZINHO in "$DIR"/*.sh; do
  NOME_VIZINHO=$(basename "$VIZINHO")
  if grep -qx "$NOME_VIZINHO" "$LOG_EXECUTADOS"; then
    printf "%b                               | [X] %s\n" "$VERDE" "$NOME_VIZINHO"
  else
    printf "%b[ ] %s |\n" "$BRANCO" "$NOME_VIZINHO"
  fi
done

echo ""
echo "$CIANO Quer instalar os pendentes da esquerda? $RESET_COR"
echo "[T] Todos  [P] Pontual com [*] em lote  [N] Nenhum agora"
printf "Escolha: "
read ESCOLHA

case "$ESCOLHA" in
  T|t)
    echo "Instalando todos os pendentes..."
    for VIZINHO in "$DIR"/*.sh; do
      NOME_VIZINHO=$(basename "$VIZINHO")
      grep -qx "$NOME_VIZINHO" "$LOG_EXECUTADOS" || sh "$VIZINHO"
    done
    ;;
  P|p)
    echo "Digite com [*] na frente, um por linha. Linha vazia termina."
    echo "Exemplo: [*]Protecao-Senha-bloqueio-senha.sh"
    while true; do
      printf "Marcar: "
      read MARCADO
      [ -z "$MARCADO" ] && break
      NOME_LIMPO=$(echo "$MARCADO" | sed 's/^\[\*\]//; s/^\*//')
      [ -f "$DIR/$NOME_LIMPO" ] && sh "$DIR/$NOME_LIMPO"
    done
    ;;
  *)
    echo "Nenhuma instalacao agora. Registro salvo em $LOG_EXECUTADOS"
    ;;
esac

printf "%b" "$RESET_COR"
exit 0