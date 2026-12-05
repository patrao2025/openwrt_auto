#!/bin/sh
# ==============================================================================
# Autor: patrao2025 (GitHub)
# Contato / Suporte: https://t.me/patrao_2025
#
# Leiame:
# Este arquivo e de autoria de patrao2025.
# Voce pode envia-lo para /root/ no OpenWrt e executar diretamente com:
# chmod +x /root/instalar_openwrt_w6x_v27.sh && /root/instalar_openwrt_w6x_v27.sh
# ==============================================================================
#
# INSTALADOR HIBRIDO OPENWRT 25.12.6 — ACER PREDATOR W6X (v27)

echo "=================================================================="
echo "  INSTALADOR CONSOLIDADO OPENWRT - ACER PREDATOR W6X (v27)"
echo "=================================================================="

# 0. VERIFICACAO DE PRE-REQUISITOS OBRIGATORIOS (QOS-EX, QOSMATE E NTP <= 2s)
ERRO=0
if [ ! -x /etc/init.d/QoS-Ex ] && [ ! -f /etc/config/qos-ex ]; then
  echo "[ERRO] QoS-Ex nao encontrado no sistema."
  ERRO=1
fi
if [ ! -x /etc/init.d/qosmate ] && [ ! -f /etc/config/qosmate ]; then
  echo "[ERRO] QoSMate nao encontrado no sistema."
  ERRO=1
fi

if [ "$ERRO" -ne 0 ]; then
  echo "------------------------------------------------------------------"
  echo "Instalacao abortada! Instale o QoS-Ex e o QoSMate antes de rodar este script."
  exit 1
fi

# Verificacao de sincronismo NTP (diferenca maxima permitida: 2 segundos)
NTP_SRV=$(uci -q get system.ntp.server | awk '{print $1}')
[ -z "$NTP_SRV" ] && NTP_SRV="pool.ntp.org"
echo "[INFO] Verificando sincronismo de horario com servidor NTP ($NTP_SRV)..."

check_ntp_offset() {
  ntpd -q -n -d -p "$NTP_SRV" 2>&1 | awk '
    /offset/ {
      for (i=1; i<=NF; i++) {
        if ($i ~ /^offset/) {
          val = $(i+1)
          gsub(/[^0-9.+-]/, "", val)
          if (val != "") { print val; exit }
        }
      }
    }'
}

OFFSET=$(check_ntp_offset)
if [ -z "$OFFSET" ]; then
  echo "[ERRO] Nao foi possivel consultar o servidor NTP ($NTP_SRV). Verifique a conexao WAN/DNS."
  exit 1
fi

NTP_OK=$(awk -v off="$OFFSET" 'BEGIN { a = (off < 0 ? -off : off); print (a <= 2.0 ? "1" : "0") }')
if [ "$NTP_OK" != "1" ]; then
  echo "[AVISO] Diferenca NTP detectada: ${OFFSET}s (> 2s). Tentando sincronizar..."
  ntpd -q -n -p "$NTP_SRV" >/dev/null 2>&1
  sleep 3
  OFFSET=$(check_ntp_offset)
  NTP_OK=$(awk -v off="$OFFSET" 'BEGIN { a = (off < 0 ? -off : off); print (a <= 2.0 ? "1" : "0") }')
  if [ "$NTP_OK" != "1" ]; then
    echo "[ERRO] Relogio fora de sincronia (diferenca: ${OFFSET}s > 2s). Instalacao abortada!"
    exit 1
  fi
fi
echo "[OK] Relogio sincronizado via NTP (diferenca: ${OFFSET}s <= 2s)!"

# 0B. DETECCAO, VALIDACAO E FORMATACAO OPCIONAL DO PENDRIVE USB
configurar_fstab_usb() {
  DEV_PART="$1"
  UUID_USB=$(block info "$DEV_PART" 2>/dev/null | sed -n 's/.*UUID="\([^"]*\)".*/\1/p')
  if [ -n "$UUID_USB" ]; then
    uci -q delete fstab.extroot
    uci set fstab.extroot=mount
    uci set fstab.extroot.uuid="$UUID_USB"
    uci set fstab.extroot.target='/mnt/sda1'
    uci set fstab.extroot.enabled='1'
    uci commit fstab
  fi
}

USB_DISK=""
[ -b /dev/sda ] && USB_DISK="/dev/sda"
USB_PART=""
[ -b /dev/sda1 ] && USB_PART="/dev/sda1"

if [ -n "$USB_DISK" ] || [ -n "$USB_PART" ]; then
  TARGET_DEV="${USB_PART:-$USB_DISK}"
  FS_TYPE=$(block info "$TARGET_DEV" 2>/dev/null | sed -n 's/.*TYPE="\([^"]*\)".*/\1/p')

  if [ "$FS_TYPE" = "ext4" ]; then
    if ! grep -q "/mnt/sda1 " /proc/mounts; then
      mkdir -p /mnt/sda1
      mount -t ext4 "$TARGET_DEV" /mnt/sda1 2>/dev/null
    fi
    if grep -q "/mnt/sda1 " /proc/mounts; then
      configurar_fstab_usb "$TARGET_DEV"
      echo "[OK] Pendrive compativel (ext4) montado em /mnt/sda1."
    else
      echo "[AVISO] Falha ao montar $TARGET_DEV. Usando Flash Interna."
    fi
  else
    echo "[AVISO] Pendrive detectado ($TARGET_DEV), mas o formato e '${FS_TYPE:-desconhecido}' (incompativel; requer ext4)."
    printf "Deseja FORMATAR o pendrive (%s) em ext4 agora? TODOS os dados serao apagados! [s/N]: " "$TARGET_DEV"
    read -r RESP_FMT
    case "$RESP_FMT" in
      s|S|sim|SIM)
        echo "[INFO] Preparando ferramentas de disco e formatando $TARGET_DEV em ext4..."
        apk update >/dev/null 2>&1
        apk add e2fsprogs block-mount kmod-usb-storage kmod-fs-ext4 fdisk >/dev/null 2>&1
        umount -f /dev/sda* /mnt/sda1 2>/dev/null
        if [ -z "$USB_PART" ] && [ -b /dev/sda ]; then
          printf "o\nn\np\n1\n\n\nw\n" | fdisk /dev/sda >/dev/null 2>&1
          sleep 2
          TARGET_DEV="/dev/sda1"
        fi
        if mkfs.ext4 -F -L usb_storage "$TARGET_DEV" >/dev/null 2>&1; then
          mkdir -p /mnt/sda1
          mount -t ext4 "$TARGET_DEV" /mnt/sda1
          configurar_fstab_usb "$TARGET_DEV"
          echo "[OK] Pendrive formatado em ext4 e montado em /mnt/sda1!"
        else
          echo "[ERRO] Falha ao formatar $TARGET_DEV. A instalacao seguira na Flash Interna."
        fi
        ;;
      *)
        echo "[INFO] Formatacao recusada. Preservando pendrive e usando Flash Interna."
        ;;
    esac
  fi
fi

# Define destino final da telemetria
if grep -q "/mnt/sda1 " /proc/mounts; then
  MODO_STORAGE="PENDRIVE (/mnt/sda1/telemetria)"
  BASE_DIR="/mnt/sda1/telemetria"
else
  MODO_STORAGE="FLASH INTERNA (/root/telemetria)"
  BASE_DIR="/root/telemetria"
fi
echo "[OK] QoS-Ex e QoSMate detectados!"
echo "[INFO] Modo de armazenamento selecionado: $MODO_STORAGE"
# 1. SOLICITACAO INTERATIVA DA SENHA DO USUARIO 'ti'
while true; do
  printf "Digite a nova senha para o usuario 'ti' (LuCI/Sistema): "
  stty -echo 2>/dev/null
  read -r TI_PASS
  stty echo 2>/dev/null
  printf "\n"
  [ -z "$TI_PASS" ] && echo "A senha nao pode ficar em branco." && continue

  printf "Confirme a senha do usuario 'ti': "
  stty -echo 2>/dev/null
  read -r TI_PASS_CONFIRM
  stty echo 2>/dev/null
  printf "\n"

  if [ "$TI_PASS" = "$TI_PASS_CONFIRM" ]; then
    break
  else
    echo "As senhas nao coincidem. Tente novamente."
  fi
done

echo "[1/6] Instalando pacotes e dependencias via APK..."
apk update
apk add luci-app-statistics luci-app-ddns luci-app-upnp luci-app-ttyd luci-app-attendedsysupgrade \
  collectd collectd-mod-conntrack collectd-mod-cpu collectd-mod-exec collectd-mod-interface \
  collectd-mod-iwinfo collectd-mod-load collectd-mod-memory collectd-mod-network \
  collectd-mod-ping collectd-mod-rrdtool collectd-mod-tcpconns rrdtool1 \
  kmod-zram e2fsprogs block-mount kmod-usb-storage kmod-fs-ext4 fdisk \
  coreutils coreutils-sleep coreutils-timeout procps-ng procps-ng-pkill procps-ng-watch \
  tc-full kmod-sched-cake kmod-sched-ctinfo kmod-sched-red kmod-netem kmod-ifb kmod-veth \
  kmod-nf-conncount kmod-nft-offload nftables-json miniupnpd-nftables conntrack \
  iputils-ping tcpdump-mini jq htop diffutils shadow-useradd shadow-usermod owut

echo "[2/6] Configurando telemetria ZRAM duplo e contadores nftables..."
mkdir -p "$BASE_DIR/auditoria_backups" /root/backups /root/telemetria/auditoria_backups \
  /usr/share/nftables.d/chain-pre/mangle_prerouting /usr/share/nftables.d/chain-post/output
grep -q "/mnt/sda1 " /proc/mounts && rm -f /mnt/sda1/rrd_live.tar

uci set luci_statistics.collectd.Interval='2'
uci set luci_statistics.collectd.ReadThreads='2'
uci set luci_statistics.rrdtool.default_timespan='2hour'
uci set luci_statistics.collectd_rrdtool.enable='1'
uci set luci_statistics.collectd_rrdtool.DataDir='/mnt/zram_rrd'
uci set luci_statistics.collectd_rrdtool.RRARows='288'
uci set luci_statistics.collectd_rrdtool.RRASingle='1'
uci set luci_statistics.collectd_rrdtool.StepSize='2'
uci set luci_statistics.collectd_rrdtool.CacheTimeout='0'
uci set luci_statistics.collectd_rrdtool.RRATimespans='1min 10min 2hour 1day 1month 1week 1year'

uci set luci_statistics.collectd_conntrack.enable='1'
uci set luci_statistics.collectd_cpu.enable='1'
uci set luci_statistics.collectd_exec.enable='1'
uci set luci_statistics.collectd_interface.enable='1'
uci set luci_statistics.collectd_interface.Interfaces='pppoe-wan'
uci set luci_statistics.collectd_iwinfo.enable='1'
uci set luci_statistics.collectd_load.enable='1'
uci set luci_statistics.collectd_memory.enable='1'
uci set luci_statistics.collectd_ping.enable='1'
uci set luci_statistics.collectd_ping.Interval='2'
uci set luci_statistics.collectd_ping.Hosts='1.1.1.1 google.com'
uci set luci_statistics.collectd_tcpconns.enable='1'
uci set luci_statistics.collectd_tcpconns.ListeningPorts='0'
uci set luci_statistics.collectd_tcpconns.AllPortsSummary='1'
uci -q delete luci_statistics.collectd_tcpconns.LocalPorts
uci add_list luci_statistics.collectd_tcpconns.LocalPorts='22'
uci add_list luci_statistics.collectd_tcpconns.LocalPorts='80'

cat << 'EOF' > /usr/share/nftables.d/chain-pre/mangle_prerouting/90-ti-mark.nft
tcp dport 8080 ct mark set 0x8080
EOF
cat << 'EOF' > /usr/share/nftables.d/chain-post/output/90-ti-mark.nft
tcp sport 8080 ct mark set 0x8080
EOF
cat << 'EOF' > /etc/nftables.d/98-ti-mark.nft
chain ti_traffic_in {
    type filter hook input priority 0; policy accept;
    ct mark 0x8080 counter comment "ti_in"
}
chain ti_traffic_out {
    type filter hook output priority 0; policy accept;
    ct mark 0x8080 counter comment "ti_out"
}
EOF
cat << 'EOF' > /usr/share/nftables.d/chain-pre/mangle_prerouting/91-game-ports-mark.nft
meta l4proto { tcp, udp } th sport { 3074, 9308, 35430 } ct mark set th sport
meta l4proto { tcp, udp } th dport { 3074, 9308, 35430 } ct mark set th dport
EOF
cat << 'EOF' > /etc/nftables.d/97-game-ports.nft
chain game_ports_in {
    type filter hook postrouting priority 0; policy accept;
    oifname "br-lan" ct mark 3074 counter comment "port_3074_in"
    oifname "br-lan" ct mark 9308 counter comment "port_9308_in"
    oifname "br-lan" ct mark 35430 counter comment "port_35430_in"
}
chain game_ports_out {
    type filter hook postrouting priority -200; policy accept;
    oifname "pppoe-wan" meta l4proto { tcp, udp } th sport 3074 counter comment "port_3074_out"
    oifname "pppoe-wan" meta l4proto { tcp, udp } th dport 3074 counter comment "port_3074_out"
    oifname "pppoe-wan" meta l4proto { tcp, udp } th sport 9308 counter comment "port_9308_out"
    oifname "pppoe-wan" meta l4proto { tcp, udp } th dport 9308 counter comment "port_9308_out"
    oifname "pppoe-wan" meta l4proto { tcp, udp } th sport 35430 counter comment "port_35430_out"
    oifname "pppoe-wan" meta l4proto { tcp, udp } th dport 35430 counter comment "port_35430_out"
}
EOF
fw4 restart

cat << 'EOF' > /usr/bin/game-ports-watch.sh
#!/bin/sh
while true; do
  DATA_IN=$(nft list chain inet fw4 game_ports_in 2>/dev/null)
  DATA_OUT=$(nft list chain inet fw4 game_ports_out 2>/dev/null)
  OUT=""
  for P in 3074 9308 35430; do
    RX=$(echo "$DATA_IN" | awk -v c="port_${P}_in" '$0 ~ c {for(i=1;i<=NF;i++){if($i=="packets")p+=$(i+1); if($i=="bytes")b+=$(i+1)}} END{print p+0, b+0}')
    TX=$(echo "$DATA_OUT" | awk -v c="port_${P}_out" '$0 ~ c {for(i=1;i<=NF;i++){if($i=="packets")p+=$(i+1); if($i=="bytes")b+=$(i+1)}} END{print p+0, b+0}')
    OUT="${OUT}${P} ${RX} ${TX}\n"
  done
  printf "%b" "$OUT" > /tmp/game_ports.stats.tmp && mv -f /tmp/game_ports.stats.tmp /tmp/game_ports.stats

  TI_RX=$(nft list chain inet fw4 ti_traffic_in 2>/dev/null | awk '/ti_in/{for(i=1;i<=NF;i++){if($i=="packets")p+=$(i+1); if($i=="bytes")b+=$(i+1)}} END{print p+0, b+0}')
  TI_TX=$(nft list chain inet fw4 ti_traffic_out 2>/dev/null | awk '/ti_out/{for(i=1;i<=NF;i++){if($i=="packets")p+=$(i+1); if($i=="bytes")b+=$(i+1)}} END{print p+0, b+0}')
  echo "${TI_RX} ${TI_TX}" > /tmp/ti_traffic.stats.tmp && mv -f /tmp/ti_traffic.stats.tmp /tmp/ti_traffic.stats
  sleep 2
done
EOF
chmod +x /usr/bin/game-ports-watch.sh

cat << 'EOF' > /etc/init.d/game-ports-watch
#!/bin/sh /etc/rc.common
START=97
STOP=10
USE_PROCD=1
start_service() {
  procd_open_instance
  procd_set_param command /usr/bin/game-ports-watch.sh
  procd_set_param respawn
  procd_close_instance
}
EOF
chmod +x /etc/init.d/game-ports-watch
/etc/init.d/game-ports-watch enable && /etc/init.d/game-ports-watch start
cat << 'EOF' > /usr/bin/collectd-ti-traffic.sh
#!/bin/sh
HOST="${COLLECTD_HOSTNAME:-OpenWrt}"
INT="${COLLECTD_INTERVAL:-2}"
while sleep "$INT"; do
  if [ -r /tmp/ti_traffic.stats ]; then
    read -r RX_P RX_B TX_P TX_B < /tmp/ti_traffic.stats
    echo "PUTVAL \"$HOST/exec-Forward/if_octets\" interval=$INT N:${TX_B:-0}:${RX_B:-0}"
    echo "PUTVAL \"$HOST/exec-Forward/if_packets\" interval=$INT N:${TX_P:-0}:${RX_P:-0}"
  fi
done
EOF
chmod +x /usr/bin/collectd-ti-traffic.sh

cat << 'EOF' > /usr/bin/collectd-game-ports.sh
#!/bin/sh
HOST="${COLLECTD_HOSTNAME:-OpenWrt}"
INT="${COLLECTD_INTERVAL:-2}"
while sleep "$INT"; do
  if [ -r /tmp/game_ports.stats ]; then
    while read -r P RX_P RX_B TX_P TX_B; do
      [ -z "$P" ] && continue
      echo "PUTVAL \"$HOST/exec-Porta_$P/if_octets\" interval=$INT N:${TX_B:-0}:${RX_B:-0}"
      echo "PUTVAL \"$HOST/exec-Porta_$P/if_packets\" interval=$INT N:${TX_P:-0}:${RX_P:-0}"
    done < /tmp/game_ports.stats
  fi
done
EOF
chmod +x /usr/bin/collectd-game-ports.sh

while uci -q delete luci_statistics.@collectd_exec_input[0]; do :; done
uci add luci_statistics collectd_exec_input
uci set luci_statistics.@collectd_exec_input[-1].cmdline='/usr/bin/collectd-ti-traffic.sh'
uci set luci_statistics.@collectd_exec_input[-1].user='nobody'
uci set luci_statistics.@collectd_exec_input[-1].group='nogroup'
uci add luci_statistics collectd_exec_input
uci set luci_statistics.@collectd_exec_input[-1].cmdline='/usr/bin/collectd-game-ports.sh'
uci set luci_statistics.@collectd_exec_input[-1].user='nobody'
uci set luci_statistics.@collectd_exec_input[-1].group='nogroup'
uci commit luci_statistics

cat << 'EOF' > /www/luci-static/resources/statistics/rrdtool/definitions/exec.js
'use strict';
'require baseclass';
return baseclass.extend({
	title: _('Forward'),
	rrdargs: function(graph, host, plugin, plugin_instance, dtype) {
		return [
			{ title: "%H: Trafego - %pi (Bytes/s)", vlabel: "Bytes/s", number_format: "%5.1lf%sB/s",
			  data: { types: [ "if_octets" ], sources: { if_octets: [ "tx", "rx" ] },
			  options: { if_octets__tx: { title: "Upload (Saida)", color: "00cc00", flip: true }, if_octets__rx: { title: "Download (Entrada)", color: "0000ff" } } } },
			{ title: "%H: Pacotes - %pi (Pacotes/s)", vlabel: "Pacotes/s", number_format: "%5.1lf%sp/s",
			  data: { types: [ "if_packets" ], sources: { if_packets: [ "tx", "rx" ] },
			  options: { if_packets__tx: { title: "Enviados", color: "ffaa00", flip: true }, if_packets__rx: { title: "Recebidos", color: "ff0000" } } } }
		];
	}
});
EOF
rm -rf /tmp/luci-*

cat << 'EOF' > /usr/bin/rrd-sync.sh
#!/bin/sh
get_dest_dir() {
  if grep -q "/mnt/sda1 " /proc/mounts; then echo "/mnt/sda1/telemetria"; else echo "/root/telemetria"; fi
}
export_xport_data() {
  TEMP_DIR="/mnt/zram_rrd_temp"
  XML_OUT="$TEMP_DIR/telemetria_xport.xml"
  CSV_OUT="$TEMP_DIR/telemetria_planilha.csv"
  ARGS=""; IDX=0
  for f in $(find "$TEMP_DIR" -name '*.rrd' | sort); do
    REL=$(echo "$f" | sed "s|^$TEMP_DIR/||; s|\.rrd$||; s|/|_|g")
    DS_LIST=$(rrdtool info "$f" 2>/dev/null | awk -F'[][]' '/^ds\[.*\]\.type/ {print $2}')
    for ds in $DS_LIST; do
      IDX=$((IDX + 1))
      ARGS="$ARGS DEF:v${IDX}=${f}:${ds}:AVERAGE XPORT:v${IDX}:${REL}_${ds}"
    done
  done
  if [ -n "$ARGS" ]; then
    rrdtool xport --start -24h --end now $ARGS > "$XML_OUT" 2>/dev/null
    if [ -s "$XML_OUT" ]; then
      awk '
        /<entry>/ { gsub(/.*<entry>|<\/entry>.*/, ""); hdr = (hdr == "" ? "timestamp" : hdr) "," $0 }
        /<\/legend>/ { if (hdr != "") print hdr }
        /<row>/ { line = $0; gsub(/.*<row><t>|<\/v><\/row>.*/, "", line); gsub(/<\/t><v>|<\/v><v>/, ",", line); print line }
      ' "$XML_OUT" > "$CSV_OUT"
    fi
  fi
}
run_cycle() {
  [ -x /usr/bin/qos-mode.sh ] && /usr/bin/qos-mode.sh sync >/dev/null 2>&1
  if grep -q "/mnt/zram_rrd " /proc/mounts && grep -q "/mnt/zram_rrd_temp " /proc/mounts; then
    TEMP_DIR="/mnt/zram_rrd_temp"
    DEST_DIR=$(get_dest_dir)
    mkdir -p "$DEST_DIR"
    rm -rf "$TEMP_DIR"/* "$TEMP_DIR"/.[!.]* 2>/dev/null
    cp -af /mnt/zram_rrd/* "$TEMP_DIR/" 2>/dev/null
    export_xport_data
    if tar -czf "$DEST_DIR/rrd_live.tar.gz.tmp" -C "$TEMP_DIR" . 2>/dev/null; then
      sync
      mv -f "$DEST_DIR/rrd_live.tar.gz.tmp" "$DEST_DIR/rrd_live.tar.gz"
    else
      rm -f "$DEST_DIR/rrd_live.tar.gz.tmp"
    fi
    rm -rf "$TEMP_DIR"/* "$TEMP_DIR"/.[!.]* 2>/dev/null
  fi
}
[ "$1" = "--once" ] && run_cycle && exit 0
while true; do sleep 300; run_cycle; done
EOF
chmod +x /usr/bin/rrd-sync.sh

cat << 'EOF' > /etc/rc.local
[ -x /usr/bin/ping ] && [ ! -L /bin/ping ] && rm -f /bin/ping && ln -s /usr/bin/ping /bin/ping
(
  modprobe zram 2>/dev/null
  [ ! -b /dev/zram1 ] && cat /sys/class/zram-control/hot_add >/dev/null 2>&1
  if ! grep -q "/mnt/zram_rrd " /proc/mounts; then
    echo 64M > /sys/block/zram0/disksize && mkfs.ext4 -q -m 0 /dev/zram0
    mkdir -p /mnt/zram_rrd && mount -o noatime /dev/zram0 /mnt/zram_rrd
  fi
  if ! grep -q "/mnt/zram_rrd_temp " /proc/mounts; then
    echo 64M > /sys/block/zram1/disksize && mkfs.ext4 -q -m 0 /dev/zram1
    mkdir -p /mnt/zram_rrd_temp && mount -o noatime /dev/zram1 /mnt/zram_rrd_temp
  fi

  SRC_DIR="/root/telemetria"
  for i in $(seq 1 10); do
    if grep -q "/mnt/sda1 " /proc/mounts; then
      SRC_DIR="/mnt/sda1/telemetria"
      break
    fi
    sleep 2
  done

  /etc/init.d/collectd stop
  rm -f "$SRC_DIR/rrd_live.tar.gz.tmp"
  if [ -f "$SRC_DIR/rrd_live.tar.gz" ]; then
    tar -xzf "$SRC_DIR/rrd_live.tar.gz" -C /mnt/zram_rrd/ 2>/dev/null
  elif [ -f /root/backups/rrd_backup.tar.gz ]; then
    tar -xzf /root/backups/rrd_backup.tar.gz -C /mnt/zram_rrd/ 2>/dev/null
  fi
  rm -f /mnt/zram_rrd/telemetria_xport.xml /mnt/zram_rrd/telemetria_planilha.csv
  chmod -R 755 /mnt/zram_rrd
  sleep 5
  /etc/init.d/collectd start

  start-stop-daemon -b -S -x /usr/bin/rrd-sync.sh
) &

# Executa auditoria geral consolidada (com logs de invasao e logins) 60s apos o boot
(
  sleep 60
  [ -x /usr/bin/backup-auditoria.sh ] && /usr/bin/backup-auditoria.sh >/dev/null 2>&1
) &
exit 0
EOF
chmod +x /etc/rc.local
echo "[3/6] Configurando parametros do QoS-Ex, QoSMate e alternador sincronizado..."
uci set qos-ex.settings.enabled='1'
uci set qos-ex.settings.wan='pppoe-wan'
uci set qos-ex.settings.qdisc='cake'
uci set qos-ex.settings.nft_mode='adaptive'
uci set qos-ex.settings.download_kbps='500000'
uci set qos-ex.settings.upload_kbps='250000'
uci set qos-ex.settings.overhead='50'
uci set qos-ex.settings.linklayer='ethernet'
uci set qos-ex.settings.bw_headroom='90'
uci -q delete qos-ex.ips.gaming_mac
for m in '78:9a:18:3a:33:07' 'd8:f8:83:9d:bd:09' 'e4:a8:df:f2:d7:67' 'b0:a4:60:5c:19:e9'; do
  uci add_list qos-ex.ips.gaming_mac="$m"
done
uci set qos-ex.pingfilter.enabled='1'
uci -q delete qos-ex.pingfilter.pf_devices
for m in '78:9a:18:3a:33:07' 'd8:f8:83:9d:bd:09' 'e4:a8:df:f2:d7:67' 'b0:a4:60:5c:19:e9'; do
  uci add_list qos-ex.pingfilter.pf_devices="$m"
done
uci set qos-ex.pingfilter.home_lat='-7.183353'
uci set qos-ex.pingfilter.home_lon='-34.834648'
uci commit qos-ex

uci set qosmate.global.enabled='0'
uci set qosmate.settings.WAN='pppoe-wan'
uci set qosmate.settings.DOWNRATE='500000'
uci set qosmate.settings.UPRATE='250000'
uci commit qosmate
/etc/init.d/qosmate stop 2>/dev/null; /etc/init.d/qosmate disable 2>/dev/null

cat << 'EOF' > /usr/bin/qos-mode.sh
#!/bin/sh
QOSEX_INIT="/etc/init.d/QoS-Ex"
sync_rates() {
  if [ "/etc/config/qosmate" -nt "/etc/config/qos-ex" ]; then
    DW=$(uci -q get qosmate.settings.DOWNRATE); UP=$(uci -q get qosmate.settings.UPRATE)
    [ -n "$DW" ] && uci set qos-ex.settings.download_kbps="$DW"
    [ -n "$UP" ] && uci set qos-ex.settings.upload_kbps="$UP"
    uci commit qos-ex
  elif [ "/etc/config/qos-ex" -nt "/etc/config/qosmate" ]; then
    DW=$(uci -q get qos-ex.settings.download_kbps); UP=$(uci -q get qos-ex.settings.upload_kbps)
    [ -n "$DW" ] && uci set qosmate.settings.DOWNRATE="$DW"
    [ -n "$UP" ] && uci set qosmate.settings.UPRATE="$UP"
    uci commit qosmate
  fi
}
case "$1" in
  qosex)
    sync_rates
    uci set qosmate.global.enabled='0' && uci commit qosmate
    /etc/init.d/qosmate stop 2>/dev/null; /etc/init.d/qosmate disable 2>/dev/null
    /etc/init.d/qosmate-autorate stop 2>/dev/null; /etc/init.d/qosmate-autorate disable 2>/dev/null
    uci set qos-ex.settings.enabled='1' && uci commit qos-ex
    "$QOSEX_INIT" enable && "$QOSEX_INIT" restart
    echo "Principal: QoS-Ex ($(uci -q get qos-ex.settings.download_kbps)/$(uci -q get qos-ex.settings.upload_kbps) kbps)"
    ;;
  qosmate)
    sync_rates
    uci set qos-ex.settings.enabled='0' && uci commit qos-ex
    "$QOSEX_INIT" stop; "$QOSEX_INIT" disable
    uci set qosmate.global.enabled='1' && uci commit qosmate
    /etc/init.d/qosmate restart
    echo "Teste: QoSMate ($(uci -q get qosmate.settings.DOWNRATE)/$(uci -q get qosmate.settings.UPRATE) kbps)"
    ;;
  sync) sync_rates ;;
  *) echo "Uso: qos-mode.sh {qosex|qosmate|sync}" ;;
esac
EOF
chmod +x /usr/bin/qos-mode.sh
/usr/bin/qos-mode.sh qosex

echo "[4/6] Configurando seguranca WAN em 3 camadas (wan-ban) e auditoria de acessos..."
cat << 'EOF' > /etc/nftables.d/99-wan-blacklist.nft
set wan_blacklist { type ipv4_addr; flags dynamic,timeout; timeout 10m; }
set atacante_acessa_via_porta_65000 { type ipv4_addr; flags dynamic; }
set wan_permaban { type ipv4_addr; flags dynamic; }
chain wan_blacklist_nat {
    type nat hook prerouting priority dstnat; policy accept;
    iifname { "eth1", "pppoe-wan" } ip saddr @atacante_acessa_via_porta_65000 tcp dport 65000 counter redirect to :80
}
chain wan_blacklist_filter {
    type filter hook input priority filter - 10; policy accept;
    iifname { "eth1", "pppoe-wan" } ip saddr @wan_permaban counter drop
    iifname { "eth1", "pppoe-wan" } ip saddr @wan_blacklist counter drop
    iifname { "eth1", "pppoe-wan" } ip saddr @atacante_acessa_via_porta_65000 ct status dnat tcp dport 80 counter accept
    iifname { "eth1", "pppoe-wan" } ip saddr @atacante_acessa_via_porta_65000 counter drop
}
EOF
fw4 restart

cat << 'EOF' > /usr/bin/wan-ban.sh
#!/bin/sh
mkdir -p /tmp/wan-ban
logread -f | while read -r line; do
  case "$line" in
    *"Bad password attempt"*|*"Login attempt for nonexistent user"*|*"Exit before auth"*|*"luci: failed login"*)
      IP=$(echo "$line" | sed -n 's/.*from \([0-9.]*\).*/\1/p')
      [ -z "$IP" ] && IP=$(echo "$line" | sed -n 's/.*<\([0-9.]*\):[0-9]*>.*/\1/p')
      [ -z "$IP" ] && continue
      case "$IP" in 192.168.*|10.*|127.*) continue ;; esac
      CNT_FILE="/tmp/wan-ban/$IP"
      CNT=$(cat "$CNT_FILE" 2>/dev/null || echo 0)
      CNT=$((CNT + 1))
      echo "$CNT" > "$CNT_FILE"
      if [ "$CNT" -eq 1 ]; then
        nft add element inet fw4 wan_blacklist "{ $IP }" 2>/dev/null
        logger -t wan-ban "IP $IP banido por 10m (1a punicao)"
      elif [ "$CNT" -eq 2 ]; then
        nft delete element inet fw4 wan_blacklist "{ $IP }" 2>/dev/null
        nft add element inet fw4 atacante_acessa_via_porta_65000 "{ $IP }" 2>/dev/null
        logger -t wan-ban "IP $IP reincidente (2 banimentos) movido para atacante_acessa_via_porta_65000"
      elif [ "$CNT" -ge 7 ]; then
        nft delete element inet fw4 atacante_acessa_via_porta_65000 "{ $IP }" 2>/dev/null
        nft add element inet fw4 wan_permaban "{ $IP }" 2>/dev/null
        logger -t wan-ban "IP $IP movido para wan_permaban"
      fi
      ;;
  esac
done
EOF
chmod +x /usr/bin/wan-ban.sh

cat << 'EOF' > /etc/init.d/wan-ban
#!/bin/sh /etc/rc.common
START=95
STOP=10
USE_PROCD=1
start_service() {
  procd_open_instance
  procd_set_param command /usr/bin/wan-ban.sh
  procd_set_param respawn
  procd_close_instance
}
EOF
chmod +x /etc/init.d/wan-ban
/etc/init.d/wan-ban enable && /etc/init.d/wan-ban start

cat << 'EOF' > /usr/bin/ti-watch.sh
#!/bin/sh
logread -f | while read -r line; do
  case "$line" in
    *"ti-audit"*|*"access-audit"*|*"wan-ban"*) continue ;;
    *"accepted login on"*"for ti from"*)
      IP=$(echo "$line" | awk '{print $NF}')
      logger -t ti-audit "LOGIN SUCESSO (LuCI): usuario 'ti' acessou via IP $IP" ;;
    *"session expired"*|*"logout"*)
      logger -t ti-audit "SESSAO ENCERRADA (LuCI): $line" ;;
  esac
done
EOF
chmod +x /usr/bin/ti-watch.sh

cat << 'EOF' > /etc/init.d/ti-watch
#!/bin/sh /etc/rc.common
START=97
STOP=10
USE_PROCD=1
start_service() {
  procd_open_instance
  procd_set_param command /usr/bin/ti-watch.sh
  procd_set_param respawn
  procd_close_instance
}
EOF
chmod +x /etc/init.d/ti-watch
/etc/init.d/ti-watch enable && /etc/init.d/ti-watch start
cat << 'EOF' > /usr/bin/access-watch.sh
#!/bin/sh
get_log_dir() {
  if grep -q "/mnt/sda1 " /proc/mounts; then echo "/mnt/sda1/telemetria"; else echo "/root/telemetria"; fi
}
conntrack -E -p tcp -e NEW,DESTROY 2>/dev/null | while read -r line; do
  DPORT=$(echo "$line" | sed -n 's/.*dport=\([0-9]*\).*/\1/p')
  LOG_DIR=$(get_log_dir); mkdir -p "$LOG_DIR"
  case "$DPORT" in
    22)   SVC="SSH";  LOG_FILE="$LOG_DIR/acessos_ssh_22.log" ;;
    80)   SVC="LuCI"; LOG_FILE="$LOG_DIR/acessos_luci_80.log" ;;
    8080) SVC="8080"; LOG_FILE="$LOG_DIR/acessos_8080.log" ;;
    *)    continue ;;
  esac
  IP=$(echo "$line" | sed -n 's/.*src=\([0-9.]*\).*/\1/p')
  SPORT=$(echo "$line" | sed -n 's/.*sport=\([0-9]*\).*/\1/p')
  [ -z "$IP" ] && continue
  case "$IP" in
    127.*) continue ;;
    10.*|192.168.*|172.1[6-9].*|172.2[0-9].*|172.3[0-1].*) ORIGEM="LAN" ;;
    *) ORIGEM="WAN" ;;
  esac
  DATA=$(date "+%Y-%m-%d %H:%M:%S")
  case "$line" in
    *"[NEW]"*) echo "$DATA | INICIO | [$ORIGEM] [$SVC] IP: $IP (Porta Origem: $SPORT)" >> "$LOG_FILE" ;;
    *"[DESTROY]"*)
      BYTES=$(echo "$line" | awk '{for(i=1;i<=NF;i++) if($i ~ /^bytes=/) {sub("bytes=","",$i); sum+=$i}} END{print sum+0}')
      echo "$DATA | FIM    | [$ORIGEM] [$SVC] IP: $IP (Porta Origem: $SPORT) | Trafego Total: ${BYTES} bytes" >> "$LOG_FILE" ;;
  esac
done &

logread -f | while read -r line; do
  case "$line" in *"access-audit"*|*"ti-audit"*|*"wan-ban"*) continue ;; esac
  LOG_DIR=$(get_log_dir); mkdir -p "$LOG_DIR"
  DATA=$(date "+%Y-%m-%d %H:%M:%S")
  case "$line" in
    *"Password auth succeeded"*|*"luci: accepted login"*) echo "$DATA | SUCESSO | $line" >> "$LOG_DIR/acessos_bemsucedidos.log" ;;
    *"Bad password attempt"*|*"Login attempt for nonexistent user"*|*"Exit before auth"*|*"luci: failed login"*) echo "$DATA | FALHA   | $line" >> "$LOG_DIR/acessos_malsucedidos.log" ;;
  esac
done
EOF
chmod +x /usr/bin/access-watch.sh

cat << 'EOF' > /etc/init.d/access-watch
#!/bin/sh /etc/rc.common
START=97
STOP=10
USE_PROCD=1
start_service() {
  procd_open_instance
  procd_set_param command /usr/bin/access-watch.sh
  procd_set_param respawn
  procd_close_instance
}
EOF
chmod +x /etc/init.d/access-watch
/etc/init.d/access-watch enable && /etc/init.d/access-watch start

echo "[5/6] Configurando usuario 'ti' e regra de firewall na porta 8080..."
mkdir -p /home/ti
grep -q "^ti:" /etc/passwd || useradd -d /home/ti -s /bin/ash -U ti
chown -R ti:ti /home/ti
echo "ti:${TI_PASS}" | chpasswd
unset TI_PASS TI_PASS_CONFIRM

uci -q delete rpcd.ti_user
uci set rpcd.ti_user=login
uci set rpcd.ti_user.username='ti'
uci set rpcd.ti_user.password='$p$ti'
uci add_list rpcd.ti_user.read='*'
uci add_list rpcd.ti_user.write='*'
uci commit rpcd
/etc/init.d/rpcd restart

uci -q delete firewall.allow_ti_8080
uci set firewall.allow_ti_8080=rule
uci set firewall.allow_ti_8080.name='Allow-TI-8080'
uci set firewall.allow_ti_8080.src='wan'
uci set firewall.allow_ti_8080.proto='tcp'
uci set firewall.allow_ti_8080.dest_port='8080'
uci set firewall.allow_ti_8080.target='ACCEPT'
uci commit firewall
/etc/init.d/firewall restart

uci -q del_list uhttpd.main.listen_http='0.0.0.0:8080'
uci add_list uhttpd.main.listen_http='0.0.0.0:8080'
uci commit uhttpd
/etc/init.d/uhttpd restart
echo "[6/6] Configurando auditoria v27, crontab, atalhos, ZRAM e persistencia sysupgrade..."
cat << 'EOF' > /usr/bin/backup-auditoria.sh
#!/bin/sh
DATA=$(date +"%Y-%m-%d_%H-%M")
if grep -q "/mnt/sda1 " /proc/mounts; then
  BASE_DIR="/mnt/sda1/telemetria"; MAX_BKP=31; MAX_LOG=2000; MODO="PENDRIVE (/mnt/sda1)"
else
  BASE_DIR="/root/telemetria"; MAX_BKP=6; MAX_LOG=500; MODO="FLASH INTERNA (/root)"
fi
BKP_DIR="$BASE_DIR/auditoria_backups"; mkdir -p "$BKP_DIR"
OUT="/www/auditoria_openwrt_${DATA}.txt"; rm -f /www/auditoria_openwrt_*.txt
{
  echo "=== RELATORIO AUDITORIA CONSOLIDADA (v27 - $MODO) - $DATA ==="
  echo ""; echo "=== 1. SISTEMA E UPTIME ==="; uptime; cat /etc/openwrt_release
  echo ""; echo "=== 2. PACOTES (APK) ==="; apk info | sort
  echo ""; echo "=== 3. DISCOS E FSTAB ==="; block info; mount | grep -E "ubi|overlay|zram|sda1"; uci show fstab
  echo ""; echo "=== 4. MEMORIA E COMPRESSAO ZRAM (MM_STAT) ==="; free; df -h
  for z in 0 1; do [ -r /sys/block/zram${z}/mm_stat ] && awk -v z="zram$z" '{orig=$1/1048576; ram=$3/1048576; econ=(orig>0)?(1-(ram/orig))*100:0; printf "%s  | Orig: %6.2f MB | RAM: %6.2f MB | Econ: %.1f%%\n", z, orig, ram, econ}' /sys/block/zram${z}/mm_stat; done
  echo ""; echo "=== 5. LUCI STATISTICS / COLLECTD / PING ==="; uci show luci_statistics
  echo ""; echo "=== 6. /etc/rc.local ==="; cat /etc/rc.local
  echo ""; echo "=== 7. RRD-SYNC E ARQUIVOS DE TELEMETRIA ==="; ls -lh /mnt/sda1/telemetria/rrd_live.tar.gz /root/telemetria/rrd_live.tar.gz /root/backups/rrd_backup.tar.gz 2>/dev/null; cat /usr/bin/rrd-sync.sh
  echo ""; echo "=== 8. QOS-MODE.SH ==="; cat /usr/bin/qos-mode.sh
  echo ""; echo "=== 9. SYSUPGRADE E CRONTAB ==="; cat /etc/sysupgrade.conf; crontab -l 2>/dev/null
  echo ""; echo "=== 10. QOS-EX E QOSMATE ==="; uci show qos-ex; uci show qosmate
  echo ""; echo "=== 11. SERVICOS E PROCESSOS ==="; ls -l /etc/rc.d/ | grep -E "QoS-Ex|collectd|ti-watch|wan-ban|game-ports|access-watch|cron|fstab"; ps w | grep -E "wan-ban|rrd-sync|qos-ex|ti-watch|collectd|game-ports|access-watch" | grep -v grep
  echo ""; echo "=== 12. TC QDISC ==="; tc qdisc show
  echo ""; echo "=== 13. SEGURANCA WAN (WAN-BAN) E CONTADORES FORWARD/JOGOS ==="
  nft list set inet fw4 wan_blacklist 2>/dev/null; nft list set inet fw4 atacante_acessa_via_porta_65000 2>/dev/null; nft list set inet fw4 wan_permaban 2>/dev/null
  nft list chain inet fw4 wan_blacklist_nat 2>/dev/null; nft list chain inet fw4 wan_blacklist_filter 2>/dev/null
  nft list chain inet fw4 ti_traffic_in 2>/dev/null; nft list chain inet fw4 ti_traffic_out 2>/dev/null; nft list chain inet fw4 game_ports_in 2>/dev/null; nft list chain inet fw4 game_ports_out 2>/dev/null
  echo "--- /tmp/game_ports.stats ---"; cat /tmp/game_ports.stats 2>/dev/null; echo "--- /tmp/ti_traffic.stats ---"; cat /tmp/ti_traffic.stats 2>/dev/null
  echo ""; echo "=== 13B. HISTORICO DE ACESSOS E INVASOES ($BASE_DIR) ==="
  echo "--- SSH (22) ---"; tail -n 30 "$BASE_DIR/acessos_ssh_22.log" 2>/dev/null || echo "Sem registros"
  echo "--- LuCI (80) ---"; tail -n 30 "$BASE_DIR/acessos_luci_80.log" 2>/dev/null || echo "Sem registros"
  echo "--- Porta 8080 ---"; tail -n 30 "$BASE_DIR/acessos_8080.log" 2>/dev/null || echo "Sem registros"
  echo "--- Autenticacoes Bem-Sucedidas (Ultimas 30) ---"; tail -n 30 "$BASE_DIR/acessos_bemsucedidos.log" 2>/dev/null || echo "Sem registros"
  echo "--- Autenticacoes Mal-Sucedidas / Invasoes (Ultimas 30) ---"; tail -n 30 "$BASE_DIR/acessos_malsucedidos.log" 2>/dev/null || echo "Sem registros"
  for f in "$BASE_DIR/acessos_ssh_22.log" "$BASE_DIR/acessos_luci_80.log" "$BASE_DIR/acessos_8080.log" "$BASE_DIR/acessos_bemsucedidos.log" "$BASE_DIR/acessos_malsucedidos.log"; do [ -f "$f" ] && tail -n "$MAX_LOG" "$f" > "${f}.tmp" && mv -f "${f}.tmp" "$f"; done
  echo ""; echo "=== 14. LOGREAD E DMESG ==="; logread; echo "--- DMESG ---"; dmesg
} > "$OUT"
cp -f "$OUT" "$BKP_DIR/"
ls -1t "$BKP_DIR"/auditoria_openwrt_*.txt 2>/dev/null | tail -n +${MAX_BKP} | xargs -r rm -f
echo "Auditoria salva em: $OUT e $BKP_DIR/"
EOF
chmod +x /usr/bin/backup-auditoria.sh

cat << 'EOF' > /etc/crontabs/root
0 3 * * * if [ -f /mnt/sda1/telemetria/rrd_live.tar.gz ]; then cp -f /mnt/sda1/telemetria/rrd_live.tar.gz /root/backups/rrd_backup.tar.gz; elif [ -f /root/telemetria/rrd_live.tar.gz ]; then cp -f /root/telemetria/rrd_live.tar.gz /root/backups/rrd_backup.tar.gz; fi
5 3 * * * /usr/bin/backup-auditoria.sh
EOF
/etc/init.d/cron enable && /etc/init.d/cron restart

cat << 'EOF' > /root/.profile
_tdir() { [ -d /mnt/sda1/telemetria ] && grep -q "/mnt/sda1 " /proc/mounts && echo "/mnt/sda1/telemetria" || echo "/root/telemetria"; }
alias auditoria='/usr/bin/backup-auditoria.sh && ls -lh /www/auditoria_openwrt_*.txt $(_tdir)/auditoria_backups/auditoria_openwrt_*.txt 2>/dev/null'
alias portas='cat /tmp/game_ports.stats'
alias rrdsave='/usr/bin/rrd-sync.sh --once && ls -lh $(_tdir)/rrd_live.tar.gz'
alias qosex='/usr/bin/qos-mode.sh qosex'
alias qosmate='/usr/bin/qos-mode.sh qosmate'
alias acessos8080='cat $(_tdir)/acessos_8080.log 2>/dev/null || echo "Nenhum acesso 8080 registrado."'
alias acessosssh='cat $(_tdir)/acessos_ssh_22.log 2>/dev/null || echo "Nenhum acesso SSH registrado."'
alias acessosluci='cat $(_tdir)/acessos_luci_80.log 2>/dev/null || echo "Nenhum acesso LuCI registrado."'
alias acessosglobais='D=$(_tdir); echo "=== ULTIMOS 5 ACESSOS SSH (22) ==="; tail -n 5 "$D/acessos_ssh_22.log" 2>/dev/null || echo "Sem registros"; echo ""; echo "=== ULTIMOS 5 ACESSOS LuCI (80) ==="; tail -n 5 "$D/acessos_luci_80.log" 2>/dev/null || echo "Sem registros"; echo ""; echo "=== ULTIMOS 5 ACESSOS PORTA 8080 ==="; tail -n 5 "$D/acessos_8080.log" 2>/dev/null || echo "Sem registros"'
alias acessosok='cat $(_tdir)/acessos_bemsucedidos.log 2>/dev/null || echo "Nenhum acesso bem-sucedido registrado."'
alias acessosfalhos='cat $(_tdir)/acessos_malsucedidos.log 2>/dev/null || echo "Nenhum acesso mal-sucedido registrado."'
EOF
. /root/.profile

cat << 'EOF' > /etc/sysupgrade.conf
## Arquivos preservados durante sysupgrade / owut
/bin/ping
/usr/bin/rrd-sync.sh
/root/backups/
/root/telemetria/
/usr/bin/qos-mode.sh
/usr/bin/backup-auditoria.sh
/etc/qos-ex/
/root/QoS-Ex.sh
/root/lib/install.sh
/root/QoS-Ex-PF.sh
/root/QoS-Ex-luci-app.sh
/root/qos-ex-luci.tar.gz
/root/QoS-Ex-install.sh
/root/qos-ex-check.sh
/etc/uci-defaults/99-qos-ex-reinstall
/etc/qosmate.sh
/etc/init.d/qosmate
/etc/hotplug.d/iface/13-qosmateHotplug
/etc/qosmate.d
/etc/nftables.d/99-wan-blacklist.nft
/usr/bin/wan-ban.sh
/etc/init.d/wan-ban
/root/.profile
/home/ti/
/usr/bin/ti-watch.sh
/etc/init.d/ti-watch
/usr/bin/collectd-ti-traffic.sh
/www/luci-static/resources/statistics/rrdtool/definitions/exec.js
/usr/share/nftables.d/chain-pre/mangle_prerouting/90-ti-mark.nft
/usr/share/nftables.d/chain-post/output/90-ti-mark.nft
/etc/nftables.d/98-ti-mark.nft
/etc/nftables.d/97-game-ports.nft
/usr/bin/collectd-game-ports.sh
/usr/share/nftables.d/chain-pre/mangle_prerouting/91-game-ports-mark.nft
/usr/bin/game-ports-watch.sh
/etc/init.d/game-ports-watch
/usr/bin/access-watch.sh
/etc/init.d/access-watch
/etc/passwd
/etc/shadow
/etc/group
/etc/gshadow
EOF

modprobe zram 2>/dev/null
[ ! -b /dev/zram1 ] && cat /sys/class/zram-control/hot_add >/dev/null 2>&1
if ! grep -q "/mnt/zram_rrd " /proc/mounts; then
  echo 64M > /sys/block/zram0/disksize && mkfs.ext4 -q -m 0 /dev/zram0
  mkdir -p /mnt/zram_rrd && mount -o noatime /dev/zram0 /mnt/zram_rrd
fi
if ! grep -q "/mnt/zram_rrd_temp " /proc/mounts; then
  echo 64M > /sys/block/zram1/disksize && mkfs.ext4 -q -m 0 /dev/zram1
  mkdir -p /mnt/zram_rrd_temp && mount -o noatime /dev/zram1 /mnt/zram_rrd_temp
fi

/etc/init.d/luci_statistics restart && /etc/init.d/collectd restart
start-stop-daemon -b -S -x /usr/bin/rrd-sync.sh
/usr/bin/rrd-sync.sh --once

echo "=================================================================="
echo "  INSTALACAO CONCLUIDA COM SUCESSO! ($MODO_STORAGE)"
echo "  Auditoria automatica configurada para rodar 60s apos o boot."
echo "=================================================================="
printf "Deseja REINICIAR o OpenWrt agora para validar o boot completo? [s/N]: "
read -r RESP_REBOOT
case "$RESP_REBOOT" in
  s|S|sim|SIM)
    echo "[INFO] Reiniciando o roteador agora..."
    reboot
    ;;
  *)
    echo "[INFO] Reinicializacao adiada. Voce pode rodar 'auditoria' ou 'reboot' quando quiser."
    ;;
esac
