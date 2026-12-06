#!/bin/sh
# ============================================
# Categoria: Sistema
# Subcategoria: Instalador
# Classificação: Indispensável
# FUNÇÃO: instalar-tudo
# Arquivo: instalar-tudo.sh
# Descrição: Instala os 9 arquivos em ordem, lista vizinhos e escolhe instalação
# ============================================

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
echo "$AMARELO INSTALACAO - INSTALAR TUDO 1 A 9 $RESET_COR"
echo "=================================================="
echo "Instalando todos em ordem..."

touch "$LOG_EXECUTADOS"
grep -qx "$ARQUIVO_ATUAL" "$LOG_EXECUTADOS" || echo "$ARQUIVO_ATUAL" >> "$LOG_EXECUTADOS"

# Lista em ordem fixa, 1 a 9
for VIZINHO in \
  "Protecao-BotaoRESET-handler-botao-reset.sh" \
  "Protecao-Senha-bloqueio-senha.sh" \
  "Logs-Erro-registro-erros.sh" \
  "Logs-Acesso-registro-acessos.sh" \
  "Rede-WiFi-config-wifi.sh" \
  "Rede-LAN-config-lan.sh" \
  "Rede-Firewall-regras-firewall.sh" \
  "Sistema-Backup-backup-config.sh" \
  "Sistema-Atualizacao-atualizar-sistema.sh" \
  ; do
  if [ -f "$DIR/$VIZINHO" ]; then
    if grep -qx "$VIZINHO" "$LOG_EXECUTADOS"; then
      echo "[X] Ja executado, pulando: $VIZINHO"
    else
      echo "[ ] Instalando: $VIZINHO"
      sh "$DIR/$VIZINHO"
    fi
  else
    echo "[!] Nao encontrado: $VIZINHO"
  fi
done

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
    echo "Exemplo: [*]Rede-WiFi-config-wifi.sh"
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