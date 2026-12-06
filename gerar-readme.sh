#!/bin/sh
# gerar-readme.sh - Monta README com parentesco: Categoria > Subcategoria > Funcao
# Le o cabecalho de cada .sh, sem lista fixa

echo "# OpenWrt Auto" > README.md
echo "" >> README.md
echo "Instalador automatico para OpenWrt. Simples, dinamico e universal." >> README.md
echo "" >> README.md
echo "Sem lista fixa, sem complicacao. Ele detecta sozinho todos os scripts .sh da pasta e instala um por um." >> README.md
echo "" >> README.md
echo "Total de modulos: $(ls instalador-novo/*.sh | grep -v instalar-tudo.sh | grep -v gerar-readme.sh | wc -l)" >> README.md
echo "" >> README.md
echo "## Como funciona" >> README.md
echo "" >> README.md
echo "1. **Inicial-Verificacao-check-inicial.sh** da o start - check obrigatorio" >> README.md
echo "2. Cada script instala, cria seu ID em /etc/... e passa o bastao pro proximo" >> README.md
echo "3. **Final-Verificacao-check-final.sh** so e chamado no fim ou se abortar - pergunta se quer reinstalar algum ja concluido" >> README.md
echo "" >> README.md
echo "## Estrutura por Categoria" >> README.md
echo "" >> README.md

# --- NIVEL 1: GRUPO = CATEGORIA ---
# Ordem: Inicial primeiro, Final por ultimo, resto alfabetico
LISTA_CAT=$(grep -h -i '^# CATEGORIA:' instalador-novo/*.sh | cut -d: -f2 | sed 's/^[ ]*//;s/[ ]*$//' | sort -u)
for CAT in Inicial $(echo "$LISTA_CAT" | grep -v -i '^Inicial$' | grep -v -i '^Final$') Final; do
  echo "### $CAT" >> README.md
  echo "" >> README.md

  # --- NIVEL 2: SUB-GRUPO = SUBCATEGORIA dentro dessa CATEGORIA ---
  for SUB in $(for F in instalador-novo/*.sh; do
    [ "$(basename $F)" = "instalar-tudo.sh" ] && continue
    [ "$(basename $F)" = "gerar-readme.sh" ] && continue
    C=$(grep -i '^# CATEGORIA:' "$F" | cut -d: -f2 | sed 's/^[ ]*//;s/[ ]*$//')
    S=$(grep -i '^# SUBCATEGORIA:' "$F" | cut -d: -f2 | sed 's/^[ ]*//;s/[ ]*$//')
    [ "$(echo "$C" | tr 'a-z' 'A-Z')" = "$(echo "$CAT" | tr 'a-z' 'A-Z')" ] && echo "$S"
  done | sort -u); do
    echo "#### $SUB" >> README.md
    echo "" >> README.md

    # --- NIVEL 3: FUNCAO INDIVIDUAL = cada script dessa Subcategoria ---
    for F in instalador-novo/*.sh; do
      [ "$(basename $F)" = "instalar-tudo.sh" ] && continue
      [ "$(basename $F)" = "gerar-readme.sh" ] && continue
      C=$(grep -i '^# CATEGORIA:' "$F" | cut -d: -f2 | sed 's/^[ ]*//;s/[ ]*$//')
      S=$(grep -i '^# SUBCATEGORIA:' "$F" | cut -d: -f2 | sed 's/^[ ]*//;s/[ ]*$//')
      if [ "$(echo "$C" | tr 'a-z' 'A-Z')" = "$(echo "$CAT" | tr 'a-z' 'A-Z')" ] && [ "$(echo "$S" | tr 'a-z' 'A-Z')" = "$(echo "$SUB" | tr 'a-z' 'A-Z')" ]; then
        DESC=$(grep -i '^# DESCRICAO:' "$F" | cut -d: -f2- | sed 's/^[ ]*//')
        FUNC=$(grep -i '^# FUNCAO:' "$F" | cut -d: -f2- | sed 's/^[ ]*//')
        CLASS=$(grep -i '^# CLASSIFICACAO:' "$F" | cut -d: -f2- | sed 's/^[ ]*//')
        echo "- **$(basename $F)** - Funcao: \`$FUNC\` - $DESC" >> README.md
        [ -n "$CLASS" ] && echo "  - Classificacao: $CLASS" >> README.md
      fi
    done
    echo "" >> README.md
  done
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
echo "# Categoria: SuaCategoria" >> README.md
echo "# Subcategoria: SuaSub" >> README.md
echo "# Classificacao: Indispensavel" >> README.md
echo "# Funcao: sua-funcao" >> README.md
echo "# Arquivo: SuaCategoria-SuaSub-sua-funcao.sh" >> README.md
echo "# Descricao: O que ele faz" >> README.md
echo "ID_VERIFICAR=\"/caminho/do/arquivo/que/ele/cria\"" >> README.md
echo "\`\`\`" >> README.md
echo "" >> README.md
echo "3. No final coloque: sh \"\$DIR/instalar-tudo.sh\" --proximo" >> README.md
echo "4. Rode sh gerar-readme.sh" >> README.md
echo "5. Pronto, ele aparece sozinho no grupo certo, sem mexer no instalar-tudo.sh" >> README.md
echo "" >> README.md
echo "## Requisitos" >> README.md
echo "" >> README.md
echo "- OpenWrt com acesso a internet" >> README.md
echo "- opkg ou apk" >> README.md
echo "- Ping em google.com OK" >> README.md
echo "- NTP sincronizado e fuso America/Sao_Paulo" >> README.md
echo "README gerado!"#!/bin/sh
# gerar-readme.sh - Le o cabecalho de cada .sh e monta o README agrupado por CATEGORIA
# Compativel com: # Categoria: / # CATEGORIA: / # Categoria / # CATEGORIA

echo "# OpenWrt Auto" > README.md
echo "" >> README.md
echo "Instalador automatico para OpenWrt. Simples, dinamico e universal." >> README.md
echo "" >> README.md
echo "Sem lista fixa, sem complicacao. Ele detecta sozinho todos os scripts .sh da pasta e instala um por um." >> README.md
echo "" >> README.md
echo "Total de modulos: $(ls instalador-novo/*.sh | grep -v instalar-tudo.sh | grep -v gerar-readme.sh | wc -l)" >> README.md
echo "" >> README.md
echo "## Estrutura por Categoria" >> README.md
echo "" >> README.md

# --- Pega categorias sem diferenciar maiuscula/minuscula ---
# Ordem fixa: Inicial primeiro, Final por ultimo, resto no meio
for CAT in Inicial $(grep -h -i '^# CATEGORIA:' instalador-novo/*.sh | cut -d: -f2 | tr -d ' ' | sort -u | grep -v -i '^Inicial$' | grep -v -i '^Final$') Final; do
  echo "### $CAT" >> README.md
  echo "" >> README.md
  for F in instalador-novo/*.sh; do
    [ "$(basename $F)" = "instalar-tudo.sh" ] && continue
    [ "$(basename $F)" = "gerar-readme.sh" ] && continue
    C=$(grep -i '^# CATEGORIA:' "$F" | cut -d: -f2 | tr -d ' ')
    # Compara sem diferenciar maiuscula/minuscula
    if [ "$(echo "$C" | tr 'a-z' 'A-Z')" = "$(echo "$CAT" | tr 'a-z' 'A-Z')" ]; then
      DESC=$(grep -i '^# DESCRICAO:' "$F" | cut -d: -f2-)
      FUNCAO=$(grep -i '^# FUNCAO:' "$F" | cut -d: -f2-)
      echo "- **$(basename $F)** -$DESC" >> README.md
    fi
  done
  echo "" >> README.md
done

echo "## Como funciona" >> README.md
echo "" >> README.md
echo "1. **Inicial-Verificacao-check-inicial.sh** da o start - check de compatibilidade obrigatorio (opkg/apk, ping google.com, NTP, America/Sao_Paulo)" >> README.md
echo "2. Cada script instala, cria seu ID em /etc/... e passa o bastao pro proximo" >> README.md
echo "3. **Final-Verificacao-check-final.sh** so e chamado no fim ou se abortar - pergunta se quer reinstalar algum ja concluido" >> README.md
echo "" >> README.md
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
echo "# Categoria: SuaCategoria" >> README.md
echo "# Subcategoria: SuaSub" >> README.md
echo "# Classificacao: Indispensavel" >> README.md
echo "# Funcao: sua-funcao" >> README.md
echo "# Arquivo: SuaCategoria-SuaSub-sua-funcao.sh" >> README.md
echo "# Descricao: O que ele faz" >> README.md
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
echo "- Ping em google.com OK" >> README.md
echo "- NTP sincronizado e fuso America/Sao_Paulo" >> README.md
echo "README gerado!"
