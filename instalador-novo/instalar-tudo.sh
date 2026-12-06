# Lista DINAMICA - pega tudo que for .sh na pasta
for CAMINHO in "$DIR"/*.sh; do
  VIZINHO=$(basename "$CAMINHO")

  # Pula o proprio instalador
  [ "$VIZINHO" = "$ARQUIVO_ATUAL" ] && continue

  if grep -qx "$VIZINHO" "$LOG_EXECUTADOS"; then
    echo "[X] Ja executado, pulando: $VIZINHO"
  else
    echo "[ ] Instalando: $VIZINHO"
    sh "$DIR/$VIZINHO"
  fi
done
