#!/bin/sh
# gerar-readme.sh - Le o cabecalho de cada .sh e monta o README agrupado por CATEGORIA

echo "# OpenWrt Auto" > README.md
echo "" >> README.md
echo "Instalador automatico para OpenWrt. Simples, dinamico e universal." >> README.md
echo "" >> README.md
echo "Sem lista fixa, sem complicacao. Ele detecta sozinho todos os scripts .sh da pasta e instala um por um." >> README.md
echo "" >> README.md
echo "Total de modulos: $(ls instalador-novo/*.sh | grep -v instalar-tudo.sh | wc -l)" >> README.md
echo "" >> README.md
echo "## Estrutura por Categoria" >> README.md
echo "" >> README.md

for CAT in $(grep -h '^# CATEGORIA:' instalador-novo/*.sh | cut -d: -f2 | tr -d ' ' | sort -u); do
  echo "### $CAT" >> README.md
  echo "" >> README.md
  for F in instalador-novo/*.sh; do
    [ "$(basename $F)" = "instalar-tudo.sh" ] && continue
    C=$(grep '^# CATEGORIA:' "$F" | cut -d: -f2 | tr -d ' ')
    if [ "$C" = "$CAT" ]; then
      DESC=$(grep '^# DESCRICAO:' "$F" | cut -d: -f2-)
      echo "- **$(basename $F)** -$DESC" >> README.md
    fi
  done
  echo "" >> README.md
done

echo "## Instalacao em 1 linha" >> README.md
echo "" >> README.md
echo "Cole no terminal do seu OpenWrt:" >> README.md
echo "" >> README.md
echo "cd /tmp; rm -rf openwrt_auto-main instalador.zip; wget -O instalador.zip https://codeload.github.com/patrao2025/openwrt_auto/zip/refs/heads/main; if command -v opkg >/dev/null 2>&1; then opkg update && opkg install unzip; elif command -v apk >/dev/null 2>&1; then apk update && apk add unzip; fi; unzip -o instalador.zip; cd openwrt_auto-main/instalador-novo; chmod +x *.sh; sh instalar-tudo.sh" >> README.md
echo "" >> README.md
echo "## Como usar" >> README.md
echo "" >> README.md
echo "1. Rode o comando de instalacao acima" >> README.md
echo "2. Digite 0 para instalar todos, ou digite o nome do arquivo para instalar um só" >> README.md
echo "3. Pronto! Cada script passa o bastao pro proximo sozinho" >> README.md
echo "" >> README.md
echo "## Como criar um bloco novo" >> README.md
echo "" >> README.md
echo "1. Crie um .sh novo na pasta instalador-novo/" >> README.md
echo "2. Coloque no topo dele:" >> README.md
echo "" >> README.md
echo "\`\`\`sh" >> README.md
echo "# NOME: Sua Categoria - Seu Nome" >> README.md
echo "# CATEGORIA: SuaCategoria" >> README.md
echo "# SUBCATEGORIA: SuaSub" >> README.md
echo "# DESCRICAO: O que ele faz" >> README.md
echo "ID_VERIFICAR=\"/caminho/do/arquivo/que/ele/cria\"" >> README.md
echo "\`\`\`" >> README.md
echo "" >> README.md
echo "3. No final coloque: sh \"\$DIR/instalar-tudo.sh\" --proximo" >> README.md
echo "4. Rode sh gerar-readme.sh" >> README.md
echo "5. Pronto, ele aparece sozinho na lista e no README, sem mexer no instalar-tudo.sh" >> README.md
echo "" >> README.md
echo "## Requisitos" >> README.md
echo "" >> README.md
echo "- OpenWrt com acesso a internet" >> README.md
echo "- opkg ou apk" >> README.md
echo "README gerado!"
