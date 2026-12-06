#!/bin/sh
# gerar-readme.sh - leve, 1 passada so, sem acento
OUT="README.md"
TMP="/tmp/readme_tmp.txt"
> "$TMP"

for F in instalador-novo/*.sh; do
  B=$(basename "$F")
  case "$B" in instalar-tudo.sh|gerar-readme.sh) continue;; esac
  C=$(grep -i -m1 '^# *Categor' "$F" | cut -d: -f2- | sed 's/^ *//;s/ *$//')
  S=$(grep -i -m1 '^# *Subcategor' "$F" | cut -d: -f2- | sed 's/^ *//;s/ *$//')
  FN=$(grep -i -m1 '^# *Func' "$F" | cut -d: -f2- | sed 's/^ *//;s/ *$//')
  [ -z "$FN" ] && FN=$(echo "$B" | cut -d- -f3- | sed 's/\.sh$//')
  D=$(grep -i -m1 '^# *Descri' "$F" | cut -d: -f2- | sed 's/^ *//;s/ *$//')
  [ -z "$C" ] && C="Outros"
  [ -z "$S" ] && S="Geral"
  [ -z "$FN" ] && FN="-"
  echo "$C|$S|$B|$FN|$D" >> "$TMP"
done

{
echo "# OpenWrt Auto"
echo ""
echo "Instalador automatico para OpenWrt. Simples, dinamico e universal."
echo ""
echo "Total de modulos: $(wc -l < "$TMP" | tr -d ' ')"
echo ""
echo "## Estrutura por Categoria"
echo ""
PC=""
PS=""
sort "$TMP" | while IFS='|' read -r C S B FN D; do
  if [ "$C" != "$PC" ]; then echo "### $C"; echo ""; PC="$C"; PS=""; fi
  if [ "$S" != "$PS" ]; then echo "#### $S"; echo ""; PS="$S"; fi
  echo "- **$B** - Funcao: \`$FN\` - $D"
  echo ""
done
echo "## Instalacao em 1 linha"
echo ""
echo "cd /tmp; rm -rf openwrt_auto-main instalador.zip; wget -O instalador.zip https://codeload.github.com/patrao2025/openwrt_auto/zip/refs/heads/main; if command -v opkg >/dev/null 2>&1; then opkg update && opkg install unzip; elif command -v apk >/dev/null 2>&1; then apk update && apk add unzip; fi; unzip -o instalador.zip; cd openwrt_auto-main/instalador-novo; chmod +x *.sh; sh instalar-tudo.sh"
} > "$OUT"
echo "README gerado!"