#!/bin/sh
# ============================================
# Arquivo: instalar-tudo.sh
# Descrição: Controla os 9, escaneia ID físico e faz revezamento
# ============================================

# --- AZUL VIVO NOVO ---
AZUL="\033[104m\033[97m"
AMARELO="\033[1;33m"
VERDE="\033[1;32m"
CIANO="\033[1;36m"
BRANCO="\033[0;37m"
VERMELHO="\033[1;31m"
RESET_COR="\033[0m"

DIR=$(dirname "$0")
FILA="$DIR/fila.txt"

# --- FUNCAO: Descobre o ID de dentro do script ---
pegar_id() {
  # Pega o que está entre as aspas de ID_VERIFICAR="..."
  grep 'ID_VERIFICAR=' "$1" | head -n 1 | cut -d'"' -f2
}

# --- FUNCAO: Mostra as 2 colunas ---
mostrar_tela() {
  printf "%b" "$AZUL"
  clear
  echo "=================================================="
  echo "$AMARELO INSTALADOR - ESCANEANDO ID FISICO $RESET_COR"
  echo "=================================================="
  printf "%b" "$RESET_COR"
  echo ""
  echo "$AMARELO PENDENTES                      | JA INSTALADOS $RESET_COR"
  echo "-------------------------------|-------------------------------"

  for SCRIPT in "$DIR"/*.sh; do
    NOME=$(basename "$SCRIPT")
    [ "$NOME" = "instalar-tudo.sh" ] && continue
    ID=$(pegar_id "$SCRIPT")

    if [ -n "$ID" ] && [ -e "$ID" ]; then
      # Achou o arquivo fisico = instalado de verdade
      printf "%b                               | [X] %s\n" "$VERDE" "$NOME"
    else
      printf "%b[ ] %s |\n" "$BRANCO" "$NOME"
    fi
  done
  echo "-------------------------------|-------------------------------"
  echo ""
}

# --- MODO BASTAO: --proximo ---
if [ "$1" = "--proximo" ]; then
  # Pega o proximo pendente da fila
  PROXIMO=$(head -n 1 "$FILA" 2>/dev/null)
  # Tira ele da fila
  tail -n +2 "$FILA" 2>/dev/null > "$FILA.tmp" && mv "$FILA.tmp" "$FILA"

  if [ -z "$PROXIMO" ]; then
    echo ""
    echo "$VERDE TODOS INSTALADOS! FIM DA FILA! $RESET_COR"
    exit 0
  fi

  # Antes de instalar, confere o ID de novo, se já existir pula
  ID_PROX=$(pegar_id "$DIR/$PROXIMO")
  if [ -n "$ID_PROX" ] && [ -e "$ID_PROX" ]; then
    echo "[PULOU] $PROXIMO ja existe em $ID_PROX, indo pro proximo..."
    sh "$0" --proximo
    exit 0
  fi

  sh "$DIR/$PROXIMO"
  exit 0
fi

# --- MODO NORMAL: Primeira tela ---
mostrar_tela
echo "$CIANO Quer instalar os pendentes da esquerda? $RESET_COR"
echo "[T] Todos  [P] Pontual com [*] em lote  [N] Nenhum agora"
printf "Escolha: "
read ESCOLHA

# Monta a fila só com quem NÃO tem ID fisico
> "$FILA"
case "$ESCOLHA" in
  T|t)
    for SCRIPT in "$DIR"/*.sh; do
      NOME=$(basename "$SCRIPT")
      [ "$NOME" = "instalar-tudo.sh" ] && continue
      ID=$(pegar_id "$SCRIPT")
      # So entra na fila se o arquivo fisico NAO existir
      if [ -z "$ID" ] || [ ! -e "$ID" ]; then
        echo "$NOME" >> "$FILA"
      fi
    done
    ;;
  P|p)
    echo "Digite com [*] na frente, um por linha. Linha vazia termina."
    echo "Exemplo: [*]Rede-Firewall-regras-firewall.sh"
    while true; do
      printf "Marcar: "
      read MARCADO
      [ -z "$MARCADO" ] && break
      NOME_LIMPO=$(echo "$MARCADO" | sed 's/^\[\*\]//; s/^\*//')
      [ -f "$DIR/$NOME_LIMPO" ] && echo "$NOME_LIMPO" >> "$FILA"
    done
    ;;
  *)
    echo "Nenhuma instalacao agora."
    rm -f "$FILA"
    exit 0
    ;;
esac

# Começa o revezamento
sh "$0" --proximo
printf "%b" "$RESET_COR"
exit 0
