#!/bin/sh
set -e
DIR="$(dirname "$0")"
cd "$DIR"
for f in Protecao-BotaoRESET*.sh Protecao-Senha*.sh Logs-Erro*.sh Logs-Acesso*.sh Rede-WiFi*.sh Rede-LAN*.sh Rede-Firewall*.sh Sistema-Backup*.sh Sistema-Atualizacao*.sh; do
  echo "=== Rodando $f ==="
  chmod +x "$f"
  sh "$f"
done
echo "TUDO INSTALADO!"