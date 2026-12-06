#!/bin/sh

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
. "$SCRIPT_DIR/../lib/check-compatibilidade.sh" || . "$SCRIPT_DIR/lib/check-compatibilidade.sh" || . ./lib/check-compatibilidade.sh

# TRAVA OBRIGATÓRIA: sem passar no checklist, não instala nada
check_obrigatorio || exit 1

# ============================================
# NOME: Protecao - Botao RESET
# CATEGORIA: Protecao
# SUBCATEGORIA: BotaoRESET
# DESCRICAO: Protege o botao RESET contra reset acidental
# FUNÇÃO: handler-botao-reset
# Classificação: Indispensável
# Arquivo: Protecao-BotaoRESET-handler-botao-reset.sh
# ============================================

# --- ID FISICO CORRIGIDO: É A PASTA, NÃO É ARQUIVO SOLTO ---
ID_VERIFICAR="/etc/protecao-botao-reset"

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
echo "$AMARELO INSTALACAO - PROTECAO / BOTAO RESET $RESET_COR"
echo "=================================================="
echo "Protegendo botao RESET..."
printf "%b" "$RESET_COR"

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# 1. Cria a pasta que é o meu ID
mkdir -p "$ID_VERIFICAR"
# 2. Cria o handler de verdade dentro dela e no lugar do sistema
cat > "$ID_VERIFICAR/reset" <<'EOF'
#!/bin/sh
# Botao RESET protegido: nao reseta mais sozinho
logger "Botao RESET pressionado - protegido"
exit 0
EOF
chmod +x "$ID_VERIFICAR/reset"
cp "$ID_VERIFICAR/reset" "/etc/rc.button/reset"
chmod +x "/etc/rc.button/reset"
echo "[OK] Pasta criada em: $ID_VERIFICAR"
echo "[OK] Handler instalado em: /etc/rc.button/reset"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
