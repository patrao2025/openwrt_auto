#!/bin/sh
# INSTALADOR REVEZAMENTO - Um passa o bastao pro outro
DIR=$(dirname "$0")
ARQUIVO_ATUAL=$(basename "$0")
LOG_EXECUTADOS="$DIR/executados.log"
FILA="$DIR/fila.txt"
touch "$LOG_EXECUTADOS"

# --- MODO 2: ALGUEM ME CHAMOU PRA PASSAR O BASTAO ---
if [ "$1" = "--proximo" ]; then
  if [ ! -s "$FILA" ]; then
    echo "[FIM] Todos os vizinhos ja se apresentaram!"
    rm -f "$FILA"
    exit 0
  fi
  PROXIMO=$(head -n 1 "$FILA")
  # Tira o primeiro da fila
  tail -n +2 "$FILA" > "$FILA.tmp" && mv "$FILA.tmp" "$FILA"
  echo "[PASSANDO BASTAO] Agora e sua vez: $PROXIMO"
  echo "$PROXIMO" >> "$LOG_EXECUTADOS"
  # AQUI E A MAGICA: exec = eu saio e voce assume no meu lugar
  exec sh "$DIR/$PROXIMO"
fi

# --- MODO 1: INICIO - MONTA A FILA ---
clear
echo "=== INSTALACAO EM REVEZAMENTO ==="
echo "PENDENTES | JA EXECUTADOS"
for VIZINHO in "$DIR"/*.sh; do
  NOME=$(basename "$VIZINHO")
  [ "$NOME" = "$ARQUIVO_ATUAL" ] && continue
  if grep -qx "$NOME" "$LOG_EXECUTADOS"; then
    echo "        | [X] $NOME"
  else
    echo "[ ] $NOME |"
  fi
done

echo ""
echo "[T] Todos  [P] Pontual com [*]  [N] Nenhum"
printf "Escolha: "
read ESCOLHA

> "$FILA"
case "$ESCOLHA" in
  T|t)
    for VIZINHO in "$DIR"/*.sh; do
      NOME=$(basename "$VIZINHO")
      [ "$NOME" = "$ARQUIVO_ATUAL" ] && continue
      grep -qx "$NOME" "$LOG_EXECUTADOS" || echo "$NOME" >> "$FILA"
    done
    ;;
  P|p)
    echo "Digite [*]Nome.sh, um por linha. Vazio termina."
    while true; do
      printf "Marcar: "
      read MARCADO
      [ -z "$MARCADO" ] && break
      NOME_LIMPO=$(echo "$MARCADO" | sed 's/^\[\*\]//; s/^\*//; s/^ *//; s/ *$//')
      [ -f "$DIR/$NOME_LIMPO" ] && echo "$NOME_LIMPO" >> "$FILA"
    done
    ;;
  *) echo "Nenhum agora."; exit 0 ;;
esac

# Entrega o bastao pro primeiro da fila
sh "$0" --proximo
