#!/bin/sh
# ============================================
# Categoria: Rede
# Subcategoria: Firewall
# Classificação: Indispensável
# FUNÇÃO: regras-firewall
# Arquivo: Rede-Firewall-regras-firewall.sh
# Descrição: Aplica regras do firewall e passa o bastao pro proximo
# ============================================

# --- ID FISICO: É O ARQUIVO QUE ELE CRIA DE VERDADE ---
ID_VERIFICAR="/etc/firewall.user"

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
echo "$AMARELO INSTALACAO - REDE / FIREWALL $RESET_COR"
echo "=================================================="
echo "Aplicando regras do firewall..."
printf "%b" "$RESET_COR"

# --- MEU TRABALHO DE VERDADE: SO ISSO ---
# Cria o arquivo de regras de verdade que o sistema usa
cat > "$ID_VERIFICAR" <<'EOF'
#!/bin/sh
# Regras do firewall aplicadas pelo instalador
iptables -A INPUT -p tcp --dport 22 -j DROP
iptables -A INPUT -p tcp --dport 23 -j DROP
iptables -A INPUT -p tcp --dport 80 -j DROP
EOF
chmod +x "$ID_VERIFICAR"
# Recarrega o firewall pra valer
/etc/init.d/firewall restart
echo "[OK] Regras criadas em: $ID_VERIFICAR"

echo ""
echo "$VERDE [EU TERMINEI] Meu trabalho acabou! $RESET_COR"

# --- TERMINEI, PASSA O BASTAO PRO PROXIMO ---
echo "[EU TERMINEI] Agora voce assume: proximo da fila!"
sh "$DIR/instalar-tudo.sh" --proximo

printf "%b" "$RESET_COR"
exit 0
