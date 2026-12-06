# OpenWrt Auto

Instalador automatico para OpenWrt. Simples, dinamico e universal.

Total de modulos: 11

## Estrutura por Categoria

### Final

#### Verificacao

- **Final-Verificacao-check-final.sh** - Funcao: `check-final` - Verifica se todos os blocos foram instalados

### Logs

#### Acesso

- **Logs-Acesso-registro-acessos.sh** - Funcao: `registro-acessos` - Registra quem acessou o roteador

#### Erro

- **Logs-Erro-registro-erros.sh** - Funcao: `registro-erros` - Cria log de erros e passa o bastao pro proximo

#### Rotacao

- **Logs-Rotacao-limpeza-logs.sh** - Funcao: `limpeza-logs` - Limpa e rotaciona logs antigos

### Protecao

#### BotaoRESET

- **Protecao-BotaoRESET-handler-botao-reset.sh** - Funcao: `handler-botao-reset` - Protege o botao RESET contra reset acidental

#### Senha

- **Protecao-Senha-bloqueio-senha.sh** - Funcao: `bloqueio-senha` - Bloqueia senha fraca ou padrao

### Rede

#### Firewall

- **Rede-Firewall-regras-firewall.sh** - Funcao: `regras-firewall` - Aplica regras de firewall

#### LAN

- **Rede-LAN-config-lan.sh** - Funcao: `config-lan` - Configura LAN e passa o bastao pro proximo

#### WiFi

- **Rede-WiFi-config-wifi.sh** - Funcao: `config-wifi` - Configura WiFi e passa o bastao pro proximo

### Sistema

#### Atualizacao

- **Sistema-Atualizacao-atualizar-sistema.sh** - Funcao: `atualizar-sistema` - Atualiza sistema e passa o bastao pro proximo

#### Backup

- **Sistema-Backup-backup-config.sh** - Funcao: `backup-config` - Cria backup automatico da configuracao

## Instalacao em 1 linha

cd /tmp; rm -rf openwrt_auto-main instalador.zip; wget -O instalador.zip https://codeload.github.com/patrao2025/openwrt_auto/zip/refs/heads/main; if command -v opkg >/dev/null 2>&1; then opkg update && opkg install unzip; elif command -v apk >/dev/null 2>&1; then apk update && apk add unzip; fi; unzip -o instalador.zip; cd openwrt_auto-main/instalador-novo; chmod +x *.sh; sh instalar-tudo.sh
