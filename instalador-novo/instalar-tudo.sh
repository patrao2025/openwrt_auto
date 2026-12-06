#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/../lib/check-compatibilidade.sh" || . "$SCRIPT_DIR/lib/check-compatibilidade.sh" || . ./lib/check-compatibilidade.sh

# TRAVA OBRIGATÓRIA: sem passar no checklist, não instala nada
check_obrigatorio || exit 1

# ============================================
# NOME: Orquestrador - Instalar Tudo
# CATEGORIA: Sistema
# SUBCATEGORIA: Orquestrador
# DESCRICAO: Lista e instala os blocos
# FUNÇÃO: instalar-tudo
# Classificação: Indispensável
# Arquivo: instalar-tudo.sh
# ============================================

# --- ID FISICO: É A PASTA, NÃO É ARQUIVO SOLTO ---
ID_VERIFICAR="/etc/instalar-tudo"

# --- CORES PADRAO ---
AZUL="\033[104m\033[97m"
AMARELO="\033[1;33m"
VERDE="\033[1;32m"
CIANO="\033[1;36m"
BRANCO="\033[0;37m"
RESET_COR="\033[0m"

DIR=$(dirname "$0")
cd "$DIR" || exit 1

# --- MODO BASTAO: --proximo ---
if [ "$1" = "--proximo" ]; then
  for F in *.sh; do
    [ "$F" = "instalar-tudo.sh" ] && continue
    ID=$(grep '^ID_VERIFICAR=' "$F" | head -n1 | cut -d'"' -f2)
    if [ -n "$ID" ] && [ ! -e "$ID" ]; then
      echo ""
      echo "$VERDE >>> Proximo: $F $RESET_COR"
      sh "$F"
      exit 0
    fi
  done
  echo ""
  echo "$VERDE === Todos instalados! === $RESET_COR"
  exit 0
fi

if [ "$1" = "--fim" ]; then
  echo "$VERDE === Instalacao finalizada === $RESET_COR"
  exit 0
fi

# --- MODO MENU ---
printf "%b" "$AZUL"
clear
echo "=================================================="
echo "$AMARELO INSTALACAO - SISTEMA / ORQUESTRADOR $RESET_COR"
echo "=================================================="
printf "%b" "$RESET_COR"
echo ""

TOTAL=0
for F in *.sh; do
  [ "$F" = "instalar-tudo.sh" ] && continue
  TOTAL=$((TOTAL+1))
  ID=$(grep '^ID_VERIFICAR=' "$F" | head -n1 | cut -d'"' -f2)
  DESC=$(grep '^# DESCRICAO:' "$F" | cut -d: -f2-)
  if [ -n "$ID" ] && [ -e "$ID" ]; then
    echo "$VERDE [JA INSTALADO] $F -$DESC $RESET_COR"
  else
    echo "$AMARELO [PENDENTE] $F -$DESC $RESET_COR"
  fi
  # --- PAGINACAO: pausa a cada 10 ---
  if [ $((TOTAL % 10)) -eq 0 ]; then
    echo ""
    echo "$CIANO --- Mostrando $TOTAL blocos. Aperte ENTER para ver mais 10, ou digite 0 para instalar todos --- $RESET_COR"
    echo -n "Escolha (ENTER = continuar / 0 = instalar todos / nome do arquivo): "
    read PAUSA
    if [ "$PAUSA" = "0" ]; then
      ESCOLHA="0"
      break
    fi
    if [ -n "$PAUSA" ] && [ -f "$PAUSA" ]; then
      sh "$PAUSA"
      exit 0
    fi
  fi
done

echo ""
echo "$BRANCO Total: $TOTAL blocos $RESET_COR"
echo ""
echo "Digite 0 para instalar TODOS os pendentes"
echo "Ou digite o nome do arquivo para instalar um só"
echo -n "Escolha: "
read ESCOLHA

if [ -z "$ESCOLHA" ]; then
  echo "Nenhuma escolha, saindo."
  exit 0
fi

if [ "$ESCOLHA" = "0" ]; then
  for F in *.sh; do
    [ "$F" = "instalar-tudo.sh" ] && continue
    ID=$(grep '^ID_VERIFICAR=' "$F" | head -n1 | cut -d'"' -f2)
    if [ -n "$ID" ] && [ ! -e "$ID" ]; then
      sh "$F"
      exit 0
    fi
  done
  echo "$VERDE Nada pendente! $RESET_COR"
else
  if [ -f "$ESCOLHA" ]; then
    sh "$ESCOLHA"
  else
    echo "Arquivo nao encontrado: $ESCOLHA"
  fi
fi

printf "%b" "$RESET_COR"
exit 0
