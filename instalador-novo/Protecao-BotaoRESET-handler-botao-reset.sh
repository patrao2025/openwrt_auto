#!/bin/sh
# ============================================
# Categoria: Proteção
# Subcategoria: Botao RESET
# Classificação: Indispensável
# FUNÇÃO: handler-botao-reset
# Arquivo: Protecao-BotaoRESET-handler-botao-reset.sh
# Descrição: Protege botao RESET e passa o bastao pro proximo
# ============================================

# --- ID FISICO: É AQUI QUE O instalar-tudo.sh VAI OLHAR ---
ID_VERIFICAR="/etc/rc.button/reset"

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
# Cria o handler fisico que é o meu ID
cat > "$ID_VERIFICAR" <<'EOF'
#!/bin/sh
# Botao RESET protegido: nao reseta mais sozinho
# Coloque aqui sua regra, ex: logger "Botao RESET pressionado - ignorado"
logger "Botao RESET pressionado - protegido"
exit 0
EOF
chmod +x "$ID_VERIFICAR"
echo "[OK] Handler criado em: $ID_VERIFICAR"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
