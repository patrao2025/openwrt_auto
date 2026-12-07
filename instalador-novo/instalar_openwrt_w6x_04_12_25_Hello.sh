# 🚀 Instalador Híbrido & Auditoria Consolidada — OpenWrt 25.12.6 (Acer Predator Connect W6x)

> **Autor:** [@patrao2025](https://github.com)  
> **Contato / Suporte:** [Telegram (@patrao_2025)](https://t.me)  
> **Versão do Script:** `v27` (OpenWrt 25.12.6 / Kernel 6.12 / `apk` / `firewall4`)

Script automatizado, interativo e autoadaptativo desenvolvido para provisionar telemetria de alta resolução em memória comprimida (**ZRAM Duplo**), gerenciamento avançado de **QoS (`CAKE` + `PingFilter`)**, defesa ativa em 3 camadas contra força bruta na WAN e auditoria completa de sessões e invasões no **OpenWrt 25.12.6** (testado e validado no hardware **Acer Predator Connect W6x**).

---

## 📑 Índice

1. [Visão Geral e Arquitetura](#-visão-geral-e-arquitetura)
2. [Principais Recursos](#-principais-recursos)
3. [Pré-Requisitos](#-pré-requisitos)
4. [Como Instalar](#-como-instalar)
5. [Atalhos Rápidos (Aliases no Terminal)](#-atalhos-rápidos-aliases-no-terminal)
6. [Estrutura de Arquivos e Diretórios](#-estrutura-de-arquivos-e-diretórios)
7. [Persistência e Atualizações (Attended Sysupgrade)](#-persistência-e-atualizações-attended-sysupgrade)
8. [Solução de Problemas (Troubleshooting)](#-solução-de-problemas-troubleshooting)
9. [Autor e Contato](#-autor-e-contato)

---

## 🏗️ Visão Geral e Arquitetura

O objetivo deste projeto é transformar um roteador OpenWrt em uma estação de monitoramento de rede de alta precisão sem comprometer a vida útil da memória flash NAND interna:

```text
[Coleta 2s: collectd + nftables] 
        │
        ▼
[zram0 (/mnt/zram_rrd - 64MB RAM)] ──(a cada 5 min)──► [zram1 (/mnt/zram_rrd_temp - 64MB RAM)]
                                                                │
                                            ┌───────────────────┴───────────────────┐
                                            ▼                                       ▼
                                [Exportação XML & CSV 24h]              [Compactação Atômica .tar.gz]
                                            │                                       │
                                            └───────────────────┬───────────────────┘
                                                                ▼
                                     [Pendrive /mnt/sda1/telemetria] (ou Flash /root/telemetria)
```

---

## ✨ Principais Recursos

### 1. 🛡️ Travas Inteligentes de Pré-Requisitos
* **Validação de QoS**: Confirma a presença prévia do **QoS-Ex** e do **QoSMate** antes de iniciar qualquer modificação no roteador.
* **Verificação de Sincronismo NTP (`<= 2.0s`)**: Consulta o servidor NTP configurado no OpenWrt e exige que a diferença de relógio seja menor ou igual a **2 segundos** (tentando sincronizar automaticamente caso haja atraso). Isso evita corrupção temporal nos bancos RRD e falhas de certificados TLS.

### 2. 💾 Armazenamento Híbrido Autoadaptativo (`ext4` ou Flash Interna)
* **Com Pendrive USB (`/dev/sda` / `/dev/sda1`)**:
  * Detecta automaticamente o dispositivo USB e verifica se está formatado em **`ext4`**.
  * Se estiver em formato incompatível (`FAT32`, `NTFS`, `exFAT` ou sem partição), pergunta de forma interativa se você deseja formatá-lo em `ext4`, monta em `/mnt/sda1` e registra o `UUID` no `/etc/config/fstab`.
  * Retém os últimos **31 relatórios de auditoria** e até **2.000 linhas** por arquivo de log.
* **Sem Pendrive (Modo Flash Interna)**:
  * Adapta automaticamente todos os caminhos para `/root/telemetria/`.
  * Reduz a retenção para os últimos **6 relatórios** e **500 linhas** por log para proteger o espaço da flash interna.

### 3. ⚡ Telemetria em ZRAM Duplo + Exportação para Planilha
* Configura o `collectd` com intervalo de coleta de **2 segundos** (`RRASingle = 1`), gravando exclusivamente em RAM comprimida (`zram0` e `zram1`).
* A cada 5 minutos (`rrd-sync.sh`), cria um snapshot consistente no `zram1`, exporta os dados das últimas 24 horas para **`telemetria_xport.xml`** e **`telemetria_planilha.csv`** e grava o pacote atômico **`rrd_live.tar.gz`**.
* Adiciona a aba customizada **Forward** no **LuCI Statistics** com gráficos dedicados de bytes/s e pacotes/s para a porta **8080** e portas de jogos (**3074**, **9308** e **35430**).

### 4. 🚦 Gerenciamento de QoS Sincronizado (`QoS-Ex` + `QoSMate`)
* Configura o **QoS-Ex** com `CAKE` (`diffserv4`, `nat`, `wash`, `host_isolation`, `overhead 50`, `bw_headroom 90%`) para links de **500/250 Mbps** na interface `pppoe-wan`.
* Ativa o **PingFilter** com coordenadas geográficas e prioridade por endereço MAC.
* Inclui o utilitário **`qos-mode.sh`** que permite alternar entre **QoS-Ex** (principal) e **QoSMate** (testes) mantendo as taxas de download/upload sincronizadas entre ambos.

### 5. 🧱 Defesa WAN em 3 Camadas (`wan-ban`)
Monitora continuamente falhas de autenticação no SSH (`dropbear`) e na interface web (`LuCI`) vindas da internet (`eth1` / `pppoe-wan`):
* **1ª Infração**: Bloqueia o IP atacante por **10 minutos** no conjunto dinâmico `wan_blacklist`.
* **2ª Infração (Reincidência)**: Move o IP para o conjunto `atacante_acessa_via_porta_65000`, bloqueando todas as portas comuns e redirecionando apenas a porta **65000** para o LuCI (`80`). Isso serve como **porta de recuperação** caso você mesmo erre sua senha fora de casa.
* **7+ Infrações**: Após 5 falhas consecutivas no desafio da porta 65000, o IP é movido para **`wan_permaban`** (descarte total de pacotes até o próximo reboot).

### 6. 🔍 Auditoria de Sessões e Invasões (`access-watch` & `ti-watch`)
* **Rastreamento de Conexões (`conntrack`)**: Grava data/hora de início, data/hora de término, porta de origem, volume total de bytes e etiqueta **`[LAN]`** ou **`[WAN]`** para todas as conexões TCP nas portas **22 (SSH)**, **80 (LuCI)** e **8080**.
* **Separação de Autenticações**: Classifica logins validados (`acessos_bemsucedidos.log`) e tentativas recusadas/invasões (`acessos_malsucedidos.log`).
* **Auditoria Pós-Boot e Diária**: Executa automaticamente um relatório consolidado **60 segundos após cada reinicialização** e todos os dias às **03:05** via `cron`.

### 7. 👤 Usuário Administrativo Remoto (`ti` na Porta `8080`)
* Cria de forma interativa o usuário `ti` no sistema e no `rpcd` (LuCI), libera acesso externo na porta TCP **8080** e configura o `uhttpd` para responder nessa porta.
---

## 📋 Pré-Requisitos

1. Roteador rodando **OpenWrt 25.12.6** (ou versão compatível com gerenciador `apk` e `firewall4`/`nftables`).
2. Conexão WAN ativa (`pppoe-wan` ou `eth1`) com acesso à internet e servidor NTP alcançável.
3. **QoS-Ex** e **QoSMate** previamente instalados no sistema.
4. *(Opcional)* Pendrive USB (recomendado 4 GB ou superior) para armazenamento estendido de telemetria e auditorias.

---

## 🚀 Como Instalar

1. Baixe o arquivo **`instalar_openwrt_w6x_v27.sh`** deste repositório.
2. Envie o script para a pasta `/root/` do roteador utilizando **MobaXterm**, **WinSCP** ou `scp`:
   ```sh
   scp instalar_openwrt_w6x_v27.sh root@10.0.1.1:/root/
   ```
3. Acesse o roteador via SSH como `root` e execute:
   ```sh
   chmod +x /root/instalar_openwrt_w6x_v27.sh && /root/instalar_openwrt_w6x_v27.sh
   ```
4. Siga os prompts no terminal:
   * Caso um pendrive não-`ext4` seja detectado, escolha **`s`** se desejar formatá-lo automaticamente.
   * Digite e confirme a senha do usuário **`ti`**.
   * Ao final, escolha **`s`** para reiniciar o roteador e validar a rotina pós-boot.

---

## ⌨️ Atalhos Rápidos (Aliases no Terminal)

Após a instalação, os seguintes comandos ficam disponíveis diretamente no shell SSH do `root`:

| Comando | Descrição |
| :--- | :--- |
| `auditoria` | Gera imediatamente um relatório consolidado completo em `/www/` e no diretório de backup |
| `rrdsave` | Força o backup imediato dos gráficos RRD da RAM e atualiza a planilha `.csv` |
| `portas` | Mostra os contadores de pacotes e bytes das portas de jogos (`3074`, `9308`, `35430`) |
| `qosex` | Ativa o **QoS-Ex** como gerenciador principal e desativa o QoSMate |
| `qosmate` | Ativa o **QoSMate** para testes e desativa o QoS-Ex |
| `acessosglobais` | Exibe um resumo com os últimos 5 registros das portas `22`, `80` e `8080` |
| `acessosok` | Lista todo o histórico de autenticações bem-sucedidas (SSH e LuCI) |
| `acessosfalhos` | Lista todo o histórico de tentativas mal-sucedidas e bloqueios |
| `acessosssh` | Exibe o log detalhado de início/fim de conexões na porta `22` (SSH) |
| `acessosluci` | Exibe o log detalhado de início/fim de conexões na porta `80` (LuCI) |
| `acessos8080` | Exibe o log detalhado de início/fim de conexões na porta `8080` |

---

## 📂 Estrutura de Arquivos e Diretórios

```text
/usr/bin/
├── access-watch.sh          # Daemon de auditoria conntrack (22/80/8080) e autenticações
├── backup-auditoria.sh      # Gerador de relatório consolidado e rotação de logs
├── collectd-game-ports.sh   # Coletor collectd-exec para portas de jogos
├── collectd-ti-traffic.sh   # Coletor collectd-exec para porta 8080
├── game-ports-watch.sh      # Daemon root de leitura dos contadores nftables
├── qos-mode.sh              # Alternador sincronizado entre QoS-Ex e QoSMate
├── rrd-sync.sh              # Sincronizador ZRAM duplo + exportador XML/CSV
├── ti-watch.sh              # Auditoria de sessões do usuário 'ti' no syslog
└── wan-ban.sh               # Defesa ativa WAN em 3 camadas (nftables)

/etc/nftables.d/
├── 97-game-ports.nft        # Chains de contagem de tráfego das portas de jogos
├── 98-ti-mark.nft           # Chains de contagem de tráfego da porta 8080
└── 99-wan-blacklist.nft     # Sets dinâmicos e regras de bloqueio/desafio porta 65000

/mnt/sda1/telemetria/ (ou /root/telemetria/)
├── rrd_live.tar.gz          # Backup atômico dos gráficos RRD + XML + CSV 24h
├── acessos_ssh_22.log       # Histórico de sessões TCP na porta 22
├── acessos_luci_80.log      # Histórico de sessões TCP na porta 80
├── acessos_8080.log         # Histórico de sessões TCP na porta 8080
├── acessos_bemsucedidos.log # Histórico permanente de logins validados
├── acessos_malsucedidos.log # Histórico permanente de tentativas recusadas
└── auditoria_backups/       # Rotação automática dos relatórios de auditoria
```

---

## 🔄 Persistência e Atualizações (Attended Sysupgrade)

O instalador registra todos os scripts personalizados, regras `nftables`, tarefas `cron`, perfis e arquivos de usuários (`/etc/passwd`, `/etc/shadow`, `/etc/group`, `/etc/gshadow`) dentro de **`/etc/sysupgrade.conf`**.

Ao atualizar o firmware pelo LuCI (**System → Attended Sysupgrade**) ou via terminal com **`owut upgrade`**, todas as configurações e dados serão preservados automaticamente.

---

## 🛠️ Solução de Problemas (Troubleshooting)

* **Erro `-ash: ./instalar_openwrt_w6x_v27.sh: not found` ao rodar**:
  * O arquivo foi salvo no Windows com quebra de linha `CRLF`. Converta antes de executar:
    ```sh
    sed -i 's\(/\r\)\$//' /root/instalar_openwrt_w6x_v27.sh && /root/instalar_openwrt_w6x_v27.sh
    ```
* **Gráficos vazios na aba `Forward` logo após instalar**:
  * Os gráficos das portas `3074`, `9308`, `35430` e `8080` permanecem em `0.0 B/s` até que ocorra tráfego real nessas portas.
* **Desbloquear um IP manualmente do `wan_permaban` ou `wan_blacklist`**:
  ```sh
  nft delete element inet fw4 wan_permaban { IP_AQUI }
  nft delete element inet fw4 wan_blacklist { IP_AQUI }
  rm -f /tmp/wan-ban/IP_AQUI
  ```

---

## 👤 Autor e Contato

Desenvolvido e mantido por **patrao2025**.  
📬 Dúvidas, sugestões ou suporte: **[https://t.me](https://t.me)**

