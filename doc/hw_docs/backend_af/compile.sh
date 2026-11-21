#!/usr/bin/env bash

# Se passar o argumento 'clean', ele apaga o lixo e sai
if [ "$1" == "clean" ]; then
    echo "Limpando arquivos temporários..."
    rm -rf build/
    echo "Limpeza concluída."
    exit 0
fi

# Cria a pasta temporária se não existir
mkdir -p build

echo "Compilando documento (Passo 1/2)..."
pdflatex -interaction=nonstopmode -halt-on-error -output-directory=build af_backend.tex > /dev/null

if [ $? -ne 0 ]; then
    echo " Erro na compilação! Veja o log detalhado em build/af_backend.log"
    exit 1
fi

echo "Resolvendo referências e sumário (Passo 2/2)..."
pdflatex -interaction=nonstopmode -halt-on-error -output-directory=build af_backend.tex > /dev/null

echo "PDF gerado em: build/af_backend.pdf"
