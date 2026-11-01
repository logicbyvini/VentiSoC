#!/bin/bash

echo "========================================="
echo " Limpando arquivos gerados pela Cadence"
echo "========================================="

# Garante que o script rode a partir da pasta onde ele está (frontend)
cd "$(dirname "$0")" || exit

# 1. Limpeza do Frontend (Simulação e Cobertura)
echo "[1/2] Limpando ambiente de Simulação (Xcelium/IMC)..."
rm -rf xcelium.d cov_work *.shm simvision*.diag *.vcd *.history *.log *.key
rm -f mdv.log imc.log refine*.vRefine
rm -f ref_model/*.so

# 2. Limpeza do Backend (Síntese)
echo "[2/2] Limpando ambiente de Síntese (Genus)..."
if [ -d "../backend" ]; then
    rm -rf ../backend/synthesis/work/*
    rm -rf ../backend/synthesis/deliverables/*
    rm -rf ../backend/synthesis/reports/*
    find ../backend -type f -name "*.log" -delete
    find ../backend -type f -name "*.history" -delete
fi

echo " Limpeza concluída com sucesso! Repositório pronto para o Git."
