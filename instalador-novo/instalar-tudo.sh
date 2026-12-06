#!/bin/sh
# instalar-tudo.sh - Orquestrador dinamico
# NOME: Orquestrador - Instalar Tudo
# CATEGORIA: Sistema
# SUBCATEGORIA: Orquestrador
# DESCRICAO: Lista e instala os blocos

DIR=$(dirname "$0")
cd "$DIR" || exit 1

# --- MODO BASTAO ---
if [ "$1" = "--proximo" ]; then
  for F in *.sh; do
    [ "$F" = "instalar-tudo.sh" ] && continue
    ID=$(grep '^ID_VERIFICAR=' "$F" | head -n1 | cut -d'"' -f2)
    if [ -n "$ID" ] && [ ! -e "$ID" ]; then
      echo ""
      echo ">>> Proximo: $F"
      sh "$F"
      exit 0
    fi
  done
  echo ""
  echo "=== Todos instalados! ==="
  exit 0
fi

if [ "$1" = "--fim" ]; then
  echo "=== Instalacao finalizada ==="
  exit 0
fi

# --- MODO MENU ---
echo "=== OpenWrt Auto ==="
echo ""

TOTAL=0
for F in *.sh; do
  [ "$F" = "instalar-tudo.sh" ] && continue
  TOTAL=$((TOTAL+1))
  ID=$(grep '^ID_VERIFICAR=' "$F" | head -n1 | cut -d'"' -f2)
  DESC=$(grep '^# DESCRICAO:' "$F" | cut -d: -f2-)
  if [ -n "$ID" ] && [ -e "$ID" ]; then
    echo "[JA INSTALADO] $F -$DESC"
  else
    echo "[PENDENTE] $F -$DESC"
  fi
done

echo ""
echo "Total: $TOTAL blocos"
echo ""
echo "Digite 0 para instalar TODOS os pendentes"
echo "Ou digite o nome do arquivo para instalar um só"
echo -n "Escolha: "
read ESCOLHA

if [ "$ESCOLHA" = "0" ]; then
  for F in *.sh; do
    [ "$F" = "instalar-tudo.sh" ] && continue
    ID=$(grep '^ID_VERIFICAR=' "$F" | head -n1 | cut -d'"' -f2)
    if [ -n "$ID" ] && [ ! -e "$ID" ]; then
      sh "$F"
      exit 0
    fi
  done
  echo "Nada pendente!"
else
  if [ -f "$ESCOLHA" ]; then
    sh "$ESCOLHA"
  else
    echo "Arquivo nao encontrado: $ESCOLHA"
  fi
fi
