#!/bin/bash

URL=$1             # URL do site
EXTENSAO=$2        # extensão do arquivo (.php, .py, .js, etc)
MAX_JOBS=20        # número máximo de requisições simultâneas
JOB_COUNT=0        # contador

testar_diretorio() {
    local dir=$1
    local resposta=$(curl -s \
        -H "User-Agent: GBRoO" \
        --connect-timeout 5 \
        --max-time 10 \
        -o /dev/null \
        -w "%{http_code}" \
        "$URL/$dir/")

    if [ "$resposta" == "200" ]; then
        echo "[DIR]  Encontrado: $URL/$dir/"
    fi
}

testar_arquivo() {
    local arq=$1
    local resposta=$(curl -s \
        -H "User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64)" \
        --connect-timeout 5 \
        --max-time 10 \
        -o /dev/null \
        -w "%{http_code}" \
        "$URL/$arq.$EXTENSAO")

    if [ "$resposta" == "200" ]; then
        echo "[ARQ]  Encontrado: $URL/$arq.$EXTENSAO"
    fi
}

export -f testar_diretorio 
export -f testar_arquivo
export URL EXTENSAO

# O script vai buscar por diretórios
echo "==> Procurando diretórios, aguarde..."

while IFS= read -r dir; do
    testar_diretorio "$dir" &     # dispara em background
    JOB_COUNT=$((JOB_COUNT + 1))

    # quando atingir o limite, espera todos terminarem antes de continuar
    if [ "$JOB_COUNT" -ge "$MAX_JOBS" ]; then
        wait
        JOB_COUNT=0
    fi
done < lista.txt

wait   # espera pelos últimos processos que ficaram abaixo do limite

echo "==> Procurando arquivos, aguarde..."
JOB_COUNT=0

while IFS= read -r arq; do
    testar_arquivo "$arq" &
    JOB_COUNT=$((JOB_COUNT + 1))

    if [ "$JOB_COUNT" -ge "$MAX_JOBS" ]; then
        wait
        JOB_COUNT=0
    fi
done < lista-arq.txt

wait
echo "==> Busca concluída."
