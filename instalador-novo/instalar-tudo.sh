#!/bin/sh
# Arquivo: instalar-tudo.sh - AUTO-DETECTA + PAGINAÇÃO

AZUL="\033[104m\033[97m"
AMARELO="\033[1;33m"
VERDE="\033[1;32m"
RESET_COR="\033[0m"

DIR=$(dirname "$0")
cd "$DIR" || exit 1

pegar_id() {
  grep '^ID_VERIFICAR=' "$1" | head -n 1 | cut -d'"' -f2
}

# Conta quantos blocos tem
TOTAL=0
for F in *.sh; do
  [ "$F" = "instalar-tudo.sh" ] && continue
  ID=$(pegar_id "$F")
  [ -z "$ID" ] && continue
  TOTAL=$((TOTAL + 1))
done

# Se passou de 10, pergunta como listar
PAGINA=1000
if [ "$TOTAL" -gt 10 ] && [ "$1" != "--proximo" ] && [ "$1" != "--fim" ]; then
  printf "%b" "$AZUL"
  clear
  echo "=================================================="
  echo "Tem $TOTAL itens. Como quer listar?"
  echo "1 - de 10 em 10"
  echo "2 - de 50 em 50"
  echo "3 - de 100 em 100"
  echo "4 - todos de uma vez"
  echo "=================================================="
  printf "%b" "$RESET_COR"
  read ESCOLHA
  case "$ESCOLHA" in
    1) PAGINA=10 ;;
    2) PAGINA=50 ;;
    3) PAGINA=100 ;;
    *) PAGINA=1000 ;;
  esac
  echo "$PAGINA" > /tmp/pagina_instalador.txt
else
  if [ -f /tmp/pagina_instalador.txt ]; then
    PAGINA=$(cat /tmp/pagina_instalador.txt)
  fi
fi

mostrar() {
  printf "%b" "$AZUL"
  clear
  echo "=================================================="
  echo "$AMARELO INSTALADOR - $TOTAL ITENS $RESET_COR"
  echo "=================================================="
  echo "PENDENTE                          | JÁ INSTALADO"
  echo "----------------------------------|------------------"
  CONT=0
  PAG=1
  for F in *.sh; do
    [ "$F" = "instalar-tudo.sh" ] && continue
    ID=$(pegar_id "$F")
    [ -z "$ID" ] && continue
    CONT=$((CONT + 1))
    if [ -e "$ID" ]; then
      printf "%-33s | %s INSTALADO\n" "" "$F"
    else
      printf "%-33s | \n" "$F"
    fi
    # Quebra de pagina
    if [ $((CONT % PAGINA)) -eq 0 ] && [ "$CONT" -lt "$TOTAL" ]; then
      echo "---- Pagina $PAG de $TOTAL - Aperte ENTER pra continuar ----"
      read PAUSA
      PAG=$((PAG + 1))
      clear
      echo "=================================================="
      echo "PENDENTE                          | JÁ INSTALADO"
      echo "----------------------------------|------------------"
    fi
  done
  echo "=================================================="
  printf "%b" "$RESET_COR"
}

if [ "$1" = "--proximo" ]; then
  for F in *.sh; do
    [ "$F" = "instalar-tudo.sh" ] && continue
    ID=$(pegar_id "$F")
    [ -z "$ID" ] && continue
    if [ ! -e "$ID" ]; then
      mostrar
      echo "Rodando proximo: $F"
      sleep 1
      sh "$DIR/$F"
      exit 0
    fi
  done
  mostrar
  echo "$VERDE Todos instalados! $RESET_COR"
  exit 0
fi

if [ "$1" = "--fim" ]; then
  mostrar
  echo "$VERDE Todos instalados! Fim da fila. $RESET_COR"
  exit 0
fi

mostrar
echo "Digite o nome do arquivo para instalar, ou 0 para instalar todos:"
read NUM
if [ "$NUM" = "0" ]; then
  sh "$DIR/instalar-tudo.sh" --proximo
else
  sh "$DIR/$NUM"
fi
exit 0
