# OpenWrt Auto

Instalador automatico para OpenWrt. Simples, dinamico e universal.

Sem lista fixa, sem complicacao. Ele detecta sozinho todos os scripts .sh da pasta e instala um por um.

## O que ele faz

- Detecta automaticamente se o sistema usa opkg ou apk
- Instala o unzip sozinho se nao tiver
- Instala todos os scripts da pasta instalador-novo em ordem alfabetica
- Nao repete o que ja foi instalado (salva em executados.log)
- Mostra o que esta pendente e o que ja foi executado

## Instalacao em 1 linha

Cole no terminal do seu OpenWrt:

cd /tmp; rm -rf openwrt_auto-main instalador.zip; wget -O instalador.zip https://codeload.github.com/patrao2025/openwrt_auto/zip/refs/heads/main; if command -v opkg >/dev/null 2>&1; then opkg update && opkg install unzip; elif command -v apk >/dev/null 2>&1; then apk update && apk add unzip; fi; unzip -o instalador.zip; cd openwrt_auto-main/instalador-novo; chmod +x *.sh; sh instalar-tudo.sh

## Estrutura

instalador-novo/
- instalar-tudo.sh
- Logs-Acesso-registro-acessos.sh
- Logs-Erro-registro-erros.sh
- Protecao-BotaoRESET-handler-botao-reset.sh
- Protecao-Senha-bloqueio-senha.sh
- Rede-Firewall-regras-firewall.sh
- Rede-LAN-config-lan.sh
- Rede-WiFi-config-wifi.sh
- Sistema-Atualizacao-atualizar-sistema.sh
- Sistema-Backup-backup-config.sh

## Como usar

1. Rode o comando de instalacao acima
2. Escolha: [T] Todos / [P] Pontual com [*] / [N] Nenhum agora
3. Pronto!

## Requisitos

- OpenWrt com acesso a internet
- opkg ou apk
