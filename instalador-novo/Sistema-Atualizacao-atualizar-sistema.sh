#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/../lib/check-compatibilidade.sh" || . "$SCRIPT_DIR/lib/check-compatibilidade.sh" || . ./lib/check-compatibilidade.sh

# TRAVA OBRIGATÓRIA: sem passar no checklist, não instala nada
check_obrigatorio || exit 1

# ============================================
# Categoria: Sistema
# Subcategoria: Atualizacao
# Classificação: Indispensável
# FUNÇÃO: atualizar-sistema
# Arquivo: Sistema-Atualizacao-atualizar-sistema.sh
# Descrição: Atualiza sistema e passa o bastao pro proximo
# ============================================

# --- ID FISICO: É O ARQUIVO QUE ELE CRIA DE VERDADE ---
ID_VERIFICAR="/etc/sistema-atualizado"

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
echo "$AMARELO INSTALACAO - SISTEMA / ATUALIZACAO $RESET_COR"
echo "=================================================="
echo "Verificando atualizacoes..."
printf "%b" "$RESET_COR"

# --- PASSO 1: LISTA O QUE SERA ATUALIZADO ---
opkg update
echo ""
echo "$CIANO Pacotes com atualizacao disponivel: $RESET_COR"
echo "--------------------------------------------------"
opkg list-upgradable > /tmp/lista-atualizar.txt
cat /tmp/lista-atualizar.txt
echo "--------------------------------------------------"

if [ ! -s /tmp/lista-atualizar.txt ]; then
  echo "[OK] Nenhuma atualizacao pendente."
  touch "$ID_VERIFICAR"
  echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
  sh "$DIR/instalar-tudo.sh" --proximo
  printf "%b" "$RESET_COR"
  exit 0
fi

# --- PASSO 2: USUARIO SELECIONA O QUE QUER ---
echo ""
echo "O que voce quer atualizar?"
echo "[tudo] = Atualizar tudo da lista"
echo "[numeros] = Ex: 1 3 5 (separado por espaco)"
echo "[nenhum] = Nao atualizar nada e pular"
echo ""
printf "Digite sua escolha [padrao: tudo]: "
read ESCOLHA
if [ -z "$ESCOLHA" ]; then
  ESCOLHA="tudo"
fi

if [ "$ESCOLHA" = "nenhum" ]; then
  echo "[PULAR] Usuario escolheu nao atualizar."
  echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
  sh "$DIR/instalar-tudo.sh" --proximo
  printf "%b" "$RESET_COR"
  exit 0
fi

# --- PASSO 3: BACKUP GERAL OBRIGATORIO ---
echo ""
echo "$AMARELO === BACKUP GERAL OBRIGATORIO === $RESET_COR"
echo "Antes de atualizar, sera feito um backup geral do sistema."
echo "Sem backup, a atualizacao NAO sera executada."
echo ""
printf "Concorda em executar o backup geral agora? [s/n]: "
read ACEITA_BACKUP
if [ "$ACEITA_BACKUP" != "s" ] && [ "$ACEITA_BACKUP" != "S" ]; then
  echo "[PULAR] Backup nao aceito. Pulando atualizacao por seguranca."
  echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
  sh "$DIR/instalar-tudo.sh" --proximo
  printf "%b" "$RESET_COR"
  exit 0
fi

echo "Fazendo backup geral..."
sysupgrade -b /tmp/backup-antes-atualizar.tar.gz
echo "[OK] Backup salvo em: /tmp/backup-antes-atualizar.tar.gz"

# --- PASSO 4: TERMO DE RESPONSABILIDADE OBRIGATORIO ---
echo ""
echo "$AMARELO === TERMO DE RESPONSABILIDADE === $RESET_COR"
echo "Eu entendo que atualizar o sistema pode causar"
echo "instabilidade, perda de configuracao ou necessidade"
echo "de restaurar o backup."
echo "Eu assumo a responsabilidade por continuar."
echo ""
printf "Digite EU ACEITO para continuar: "
read ACEITA_TERMO
if [ "$ACEITA_TERMO" != "EU ACEITO" ]; then
  echo "[PULAR] Termo nao aceito. Pulando atualizacao."
  echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
  sh "$DIR/instalar-tudo.sh" --proximo
  printf "%b" "$RESET_COR"
  exit 0
fi

# --- PASSO 5: MEU TRABALHO DE VERDADE: SO AGORA ATUALIZA ---
echo ""
echo "Atualizando com sua escolha: $ESCOLHA"
if [ "$ESCOLHA" = "tudo" ]; then
  opkg upgrade
else
  # Atualiza so os numeros escolhidos
  for NUM in $ESCOLHA; do
    PACOTE=$(sed -n "${NUM}p" /tmp/lista-atualizar.txt | cut -d' ' -f1)
    if [ -n "$PACOTE" ]; then
      echo "Atualizando: $PACOTE"
      opkg upgrade "$PACOTE"
    fi
  done
fi

touch "$ID_VERIFICAR"
echo "[OK] Sistema atualizado, arquivo criado em: $ID_VERIFICAR"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
