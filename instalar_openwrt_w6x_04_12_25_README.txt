# 🚀 Instalador Híbrido & Auditoria Consolidada — OpenWrt 25.12.6 (Acer Predator Connect W6x)

> **Autor:** [@patrao2025](https://github.com)  
> **Contato / Suporte:** [Telegram (@patrao_2025)](https://t.me)

Script automatizado e autoadaptativo (`v27`) desenvolvido para provisionar telemetria de alta resolução em RAM/ZRAM, gerenciamento avançado de QoS, defesa ativa contra força bruta na WAN e auditoria completa de acessos no **OpenWrt 25.12.6** (testado no hardware **Acer Predator Connect W6x**).

---

## ✨ Principais Recursos

* **🛡️ Travas Inteligentes de Pré-Requisitos**:
  * Valida a presença prévia do **QoS-Ex** e do **QoSMate** antes de aplicar qualquer alteração.
  * Verifica o sincronismo do relógio via **NTP** (exigindo diferença máxima de `<= 2.0s` para garantir precisão nos gráficos RRD e certificados TLS).
* **💾 Armazenamento Híbrido (Pendrive `ext4` ou Flash Interna)**:
  * Detecta automaticamente unidades USB (`/dev/sda` / `/dev/sda1`). Se o formato for incompatível (`FAT32`, `NTFS`, `exFAT`), oferece formatação interativa para `ext4` e registra o `UUID` no `/etc/config/fstab`.
  * Caso não haja pendrive conectado, adapta a instalação para a memória flash interna (`/root/telemetria`) com retenção reduzida para preservar a vida útil da NAND.
* **⚡ Telemetria em ZRAM Duplo + Exportação Automática**:
  * Cria dois dispositivos ZRAM (`zram0` e `zram1` de 64 MB) para gravação do `collectd` em intervalo de **2 segundos** sem desgaste de escrita.
  * Sincroniza snapshots a cada 5 minutos (`rrd-sync.sh`) e exporta métricas consolidadas das últimas 24h em **`.xml`** e **`.csv`**.
  * Monitora tráfego dedicado da porta **8080** e portas de jogos (**3074**, **9308** e **35430**) diretamente na aba **Forward** do LuCI.
* **🚦 QoS-Ex + QoSMate Sincronizados (`qos-mode.sh`)**:
  * Configura `CAKE` (`500/250 Mbps`, `bw_headroom 90%`) e `PingFilter` com detecção de distância geográfica e lista de MACs prioritários.
  * Permite alternar entre **QoS-Ex** e **QoSMate** mantendo as taxas de download/upload sincronizadas.
* **🧱 Defesa WAN em 3 Camadas (`wan-ban`)**:
  * **1ª Infração**: Bloqueio temporário por 10 minutos (`wan_blacklist`).
  * **2ª Infração (Reincidência)**: Redireciona o IP para uma porta de desafio (`65000` -> `80`), permitindo recuperação caso o administrador erre a senha remotamente.
  * **7+ Infrações**: Banimento definitivo na camada de filtro (`wan_permaban`).
* **🔍 Auditoria de Sessões e Invasões (`access-watch` & `ti-watch`)**:
  * Registra início, término e volume de bytes de conexões TCP nas portas **22 (SSH)**, **80 (LuCI)** e **8080**, diferenciando origem **`[LAN]`** e **`[WAN]`**.
  * Separa automaticamente logins validados de tentativas de invasão/senhas incorretas.
  * Executa uma **auditoria consolidada automática 60 segundos após cada boot** e diariamente via `cron`.
* **🔄 Persistência no Attended Sysupgrade (`owut`)**:
  * Configura `/etc/sysupgrade.conf` para preservar todos os scripts, daemons, usuário `ti`, senhas e configurações durante atualizações de firmware.

---

## 📋 Pré-Requisitos

1. **OpenWrt 25.12.6** (ou compatível com `apk` e `firewall4`/`nftables`).
2. Acesso à internet ativo e relógio sincronizado via NTP.
3. **QoS-Ex** e **QoSMate** já instalados no roteador.

---

## 🚀 Como Instalar

1. Envie o arquivo `instalar_openwrt_w6x_v27.sh` para o diretório `/root/` do roteador (via SCP, WinSCP ou MobaXterm).
2. Conecte-se via SSH como `root` e execute:

```sh
chmod +x /root/instalar_openwrt_w6x_v27.sh && /root/instalar_openwrt_w6x_v27.sh
```

3. Siga as instruções interativas no terminal (formatação do pendrive, caso necessário, e definição da senha do usuário administrativo `ti`).

---

## ⌨️ Atalhos Rápidos (Aliases no Terminal)

Após a instalação, os seguintes comandos ficam disponíveis diretamente no shell SSH:

| Comando | Função |
| :--- | :--- |
| `auditoria` | Gera imediatamente um relatório completo do sistema e salva em `/www/` e no backup |
| `rrdsave` | Força o backup imediato dos gráficos ZRAM e atualiza a planilha `.csv` |
| `portas` | Exibe os contadores em tempo real das portas de jogos (`3074`, `9308`, `35430`) |
| `qosex` | Ativa o **QoS-Ex** como gerenciador principal e desativa o QoSMate |
| `qosmate` | Ativa o **QoSMate** para testes e desativa o QoS-Ex |
| `acessosglobais` | Mostra os últimos 5 acessos nas portas `22`, `80` e `8080` |
| `acessosok` | Lista todas as autenticações bem-sucedidas (SSH e LuCI) |
| `acessosfalhos` | Lista todas as tentativas mal-sucedidas e bloqueios |
| `acessosssh` | Exibe o histórico completo de conexões na porta `22` |
| `acessosluci` | Exibe o histórico completo de conexões na porta `80` |
| `acessos8080` | Exibe o histórico completo de conexões na porta `8080` |

---

## 👤 Autor

Desenvolvido por **patrao2025**  
📬 Dúvidas ou sugestões: [https://t.me](https://t.me)
