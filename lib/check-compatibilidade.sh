#!/bin/sh
# lib/check-compatibilidade.sh
# CHECKLIST OBRIGATÓRIO - Todos os scripts DEVEM chamar antes de instalar qualquer coisa
# Uso: . ./lib/check-compatibilidade.sh && check_obrigatorio || exit 1

CHECK_OK=1
PKG_MGR=""
PKG_CMD=""

log_ok()   { echo "[OK] $1"; }
log_fail() { echo "[FALHOU] $1"; CHECK_OK=0; }
log_info() { echo "[INFO] $1"; }

# 1. Tem que ser root
check_root() {
  if [ "$(id -u)" -ne 0 ]; then
    log_fail "Precisa rodar como root"
  else
    log_ok "Rodando como root"
  fi
}

# 2. Detecta OpenWrt + gerenciador: apk ou opkg
check_pkg_mgr() {
  if [ -f /etc/openwrt_release ]; then
    . /etc/openwrt_release
    log_ok "OpenWrt detectado: $DISTRIB_DESCRIPTION"
  else
    log_fail "Não é OpenWrt (/etc/openwrt_release não encontrado)"
    return
  fi

  if command -v apk >/dev/null 2>&1; then
    PKG_MGR="apk"
    PKG_CMD="apk add"
    log_ok "Gerenciador detectado: apk (OpenWrt novo)"
  elif command -v opkg >/dev/null 2>&1; then
    PKG_MGR="opkg"
    PKG_CMD="opkg install"
    log_ok "Gerenciador detectado: opkg (OpenWrt clássico)"
  else
    log_fail "Nenhum gerenciador encontrado (nem apk, nem opkg)"
  fi
}

# 3. Internet: só aceita instalar se pingar google.com
check_internet() {
  if ping -c 1 -W 3 google.com >/dev/null 2>&1; then
    log_ok "Internet OK - ping google.com respondeu"
  else
    log_fail "Sem internet - ping google.com falhou. Instalação bloqueada."
  fi

  # DNS também tem que resolver
  if nslookup google.com >/dev/null 2>&1 || nslookup google.com 8.8.8.8 >/dev/null 2>&1; then
    log_ok "DNS OK - google.com resolveu"
  else
    log_fail "DNS falhou - não resolve google.com"
  fi
}

# 4. Relógio NTP + Timezone America/Sao_Paulo
check_ntp_timezone() {
  TZ_ATUAL="$(cat /etc/TZ 2>/dev/null || uci get system.@system[0].timezone 2>/dev/null || date +%Z)"
  log_info "Timezone atual: $TZ_ATUAL"

  if grep -q "America/Sao_Paulo" /etc/TZ 2>/dev/null || \
     uci get system.@system[0].timezone 2>/dev/null | grep -q "America/Sao_Paulo" || \
     [ "$(readlink /etc/localtime 2>/dev/null)" = "/usr/share/zoneinfo/America/Sao_Paulo" ]; then
    log_ok "Timezone: America/Sao_Paulo"
  else
    log_fail "Timezone NÃO é America/Sao_Paulo (atual: $TZ_ATUAL). Rode: uci set system.@system[0].timezone='America/Sao_Paulo'"
  fi

  # NTP sincronizado?
  if command -v ntpd >/dev/null 2>&1; then
    # OpenWrt usa busybox ntpd, checa se o processo está rodando e se a data é plausível
    if pgrep ntpd >/dev/null 2>&1 || pgrep -f "ntpd" >/dev/null 2>&1; then
      log_ok "NTP: ntpd rodando"
    else
      log_fail "NTP: ntpd NÃO está rodando"
    fi
  elif command -v timedatectl >/dev/null 2>&1; then
    if timedatectl | grep -q "System clock synchronized: yes"; then
      log_ok "NTP: relógio sincronizado (timedatectl)"
    else
      log_fail "NTP: relógio NÃO sincronizado"
    fi
  else
    log_info "NTP: sem timedatectl/ntpd para checar, validando data..."
  fi

  # Data não pode estar em 1970 / ano errado
  ANO_ATUAL="$(date +%Y)"
  if [ "$ANO_ATUAL" -lt 2024 ]; then
    log_fail "Data do sistema errada: $(date). Relógio não sincronizou."
  else
    log_ok "Data do sistema: $(date '+%d/%m/%Y %H:%M:%S')"
  fi
}

# 5. Espaço livre mínimo
check_espaco() {
  LIVRE_KB="$(df /overlay 2>/dev/null | awk 'NR==2 {print $4}')"
  [ -z "$LIVRE_KB" ] && LIVRE_KB="$(df / 2>/dev/null | awk 'NR==2 {print $4}')"
  if [ "$LIVRE_KB" -lt 2048 ]; then
    log_fail "Pouco espaço livre: ${LIVRE_KB}KB (mínimo 2MB)"
  else
    log_ok "Espaço livre: ${LIVRE_KB}KB"
  fi
}

# Função principal - TRAVA TUDO se falhar
check_obrigatorio() {
  echo "=== CHECKLIST DE COMPATIBILIDADE ==="
  CHECK_OK=1
  check_root
  check_pkg_mgr
  check_internet
  check_ntp_timezone
  check_espaco
  echo "===================================="
  if [ "$CHECK_OK" -ne 1 ]; then
    echo "[BLOQUEADO] Um ou mais checks falharam. Corrija antes de instalar."
    return 1
  fi
  echo "[LIBERADO] Todos os checks passaram. Pode instalar."
  return 0
}

# Helper que os outros scripts usam no lugar de apk/opkg direto
# Uso: instalar_pacote curl nano
instalar_pacote() {
  check_obrigatorio || return 1
  echo "[INSTALANDO] $* via $PKG_MGR..."
  if [ "$PKG_MGR" = "apk" ]; then
    apk update && apk add "$@"
  elif [ "$PKG_MGR" = "opkg" ]; then
    opkg update && opkg install "$@"
  else
    echo "[ERRO] Gerenciador não detectado"
    return 1
  fi
}
