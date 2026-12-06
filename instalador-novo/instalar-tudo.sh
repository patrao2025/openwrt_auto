#!/bin/sh
# ============================================
# Categoria: Sistema
# Subcategoria: Instalador
# Classificacao: Indispensavel
# FUNCAO: instalar-tudo
# Arquivo: instalar-tudo.sh
# Descricao: Instalador DINAMICO + UNIVERSAL
# - Instala todos os .sh da pasta sem lista fixa
# - Detecta opkg ou apk automaticamente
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
echo "$AMARELO INSTALACAO - INSTALAR TUDO DINAMICO $RESET_COR"
echo "=================================================="

# --------------------------------------------
# 1. DETECTA GERENCIADOR - opkg ou apk
# --------------------------------------------
if command -v opkg >/dev/null 2>&1; then
  PKG="opkg"
elif command -v apk >/dev/null 2>&1; then
  PKG="apk"
else
  PKG=""
fi

if [ -n "$PKG" ]; then
  echo "[+] Gerenciador detectado: $PKG"
else
  echo "[!] Nenhum gerenciador encontrado, pulando instalacao de pacotes"
fi

# --------------------------------------------
# 2. INSTALA DEPENDENCIAS
# --------------------------------------------
instalar_pacote() {
  case "$PKG" in
    opkg) opkg update >/dev/null 2>&1; opkg install "$1" ;;
    apk) apk update >/dev/null 2>&1; apk add "$1" ;;
  esac
}

# Descomente se precisar
# instalar_pacote curl
# instalar_pacote unzip

# --------------------------------------------
# 3. INSTALA TODOS OS .sh - DINAMICO
# --------------------------------------------
echo "Instalando todos em ordem alfabetica..."

touch "$LOG_EXECUTADOS"
grep -qx "$ARQUIVO_ATUAL" "$LOG_EXECUTADOS" || echo "$ARQUIVO_ATUAL" >> "$LOG_EXECUTADOS"

for CAMINHO in "$DIR"/*.sh; do
  VIZINHO=$(basename "$CAMINHO")
  [ "$VIZINHO" = "$ARQUIVO_ATUAL" ] && continue
  if grep -qx "$VIZINHO" "$LOG_EXECUTADOS"; then
    echo "[X] Ja executado, pulando: $VIZINHO"
  else
    echo "[ ] Instalando: $VIZINHO"
    sh "$DIR/$VIZINHO"
    echo "$VIZINHO" >> "$LOG_EXECUTADOS"
  fi
done

# --------------------------------------------
# 4. MOSTRA PENDENTES | JA EXECUTADOS
# --------------------------------------------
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

# --------------------------------------------
# 5. PERGUNTA O QUE FAZER COM PENDENTES
# --------------------------------------------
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
