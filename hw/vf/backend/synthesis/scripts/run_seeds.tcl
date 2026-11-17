#!/bin/bash

# --- DEFINICAO DO XCELIUM E VMANAGER (IMC) ---
export XCELIUMHOME=/tools/cadence/XCELIUM2309
export VMGRHOME=/tools/cadence/VMANAGER2409
export PATH=${XCELIUMHOME}/tools/bin/64bit:${VMGRHOME}/bin:${PATH}

# --- DEFINICAO DE PROJETO E CAMINHOS ABSOLUTOS ---
export DESIGNS="top_level_directory_name"
export USER="user_name"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export PROJECT_DIR="$(cd "${SCRIPT_DIR}/../../.." && pwd)"

export FRONTEND_DIR=${PROJECT_DIR}/frontend
export BACKEND_DIR=${PROJECT_DIR}/backend
export TECH_DIR=/pdk/gpdk045
export HDL_NAME=${DESIGNS}

# --- CONFIGURACOES DO C++ E LIBTORCH ---
export LIBTORCH_PATH=${FRONTEND_DIR}/ref_model/libtorch
export LD_LIBRARY_PATH=${LIBTORCH_PATH}/lib:${LD_LIBRARY_PATH}

cd ${FRONTEND_DIR} || exit 1

# Cria pasta para os logs da regressão
mkdir -p logs
rm -f logs/*.log

# 0. COMPILACAO EXTERNA DO WRAPPER DPI-C + LIBTORCH
echo "Compilando o wrapper DPI-C com LibTorch via g++ externo..."

g++ -shared -fPIC -std=c++17 -D_GLIBCXX_USE_CXX11_ABI=1 \
    -I${LIBTORCH_PATH}/include \
    -I${LIBTORCH_PATH}/include/torch/csrc/api/include \
    -I${XCELIUMHOME}/tools/include \
    ref_model/dpi_c_wrapper.cpp \
    -o ref_model/libdpi_wrapper.so \
    -L${LIBTORCH_PATH}/lib -ltorch -ltorch_cpu -lc10

if [ $? -ne 0 ]; then
    echo "ERRO: Falha na compilacao C++ do LibTorch!"
    exit 1
fi
echo "Biblioteca compartilhada gerada com sucesso: ref_model/libdpi_wrapper.so"

# 1. REGRESSÃO UVM MULTI-SEED (MODO ALTA PERFORMANCE - SEM ONDAS)
NUM_RUNS=20 # <-- Altere aqui quantas seeds voce quer testar (ex: 50, 100)

echo ""
echo "?? INICIANDO REGRESSÃO UVM: $NUM_RUNS SEEDS ALEATÓRIAS ??"
echo ""

for i in $(seq 1 $NUM_RUNS); do
    echo "? Rodando Teste $i de $NUM_RUNS (Coverage Test: cnn_test_$i)..."

    xrun -64bit -uvm -sv \
        +incdir+uvm_tb \
        +incdir+rtl/ \
        rtl/weights_pkg.sv \
        rtl/conv1d_fsm.v \
        rtl/processing_element.v \
        rtl/sliding_window_buffer.v \
        rtl/average_pooling_1d.sv \
        rtl/max_pooling_1d.sv \
        rtl/folded_batchnorm_relu.sv \
        rtl/conv_layer.sv \
        rtl/conv1d_top.sv \
        rtl/axis_parallel_to_serial.sv \
        rtl/fully_connected_layer.sv \
        rtl/cnn_top.sv \
        uvm_tb/axis_if.sv \
        uvm_tb/fc_transaction.sv \
        uvm_tb/fc_sequence.sv \
        uvm_tb/fc_slave_seq.sv \
        uvm_tb/fc_monitor.sv \
        uvm_tb/fc_driver.sv \
        uvm_tb/fc_slave_driver.sv \
        uvm_tb/fc_scoreboard.sv \
        uvm_tb/fc_coverage_collector.sv \
        uvm_tb/fc_agent_config.sv \
        uvm_tb/fc_agent.sv \
        uvm_tb/fc_slave_agent.sv \
        uvm_tb/fc_env.sv \
        uvm_tb/fc_test.sv \
        uvm_tb/tb_top.sv \
        -top tb_top \
        -sv_lib ref_model/libdpi_wrapper \
        -seed random \
        +UVM_VERBOSITY=UVM_LOW \
        -assert \
        -covfile cov.ccf \
        -coverage all \
        -covtest cnn_test_$i \
        -covworkdir ./cov_work \
        -l logs/run_$i.log -unbuffered

    # Checa se o simulador abortou com erro fatal
    if [ $? -ne 0 ]; then
        echo "? FALHA CRÍTICA no Teste $i! Verifique o arquivo logs/run_$i.log"
        # exit 1 # Remova o comentario se quiser que a regressão pare no 1º erro
    fi
done

echo ""
echo "? REGRESSÃO FINALIZADA! $NUM_RUNS testes concluidos."
echo "Para ver a cobertura total acumulada, abra o IMC rodando: imc -load ./cov_work"
echo ""

# 2. OUTRAS OPCOES DE EXECUCAO (MANTIDAS COMENTADAS PARA O BACKEND)
## run netlist
#xrun -64bit -v200x -v93 ${TECH_DIR}/gsclib045_all_v4.7/gsclib045/verilog/slow_vdd1v0_basicCells.v \
#    ${PROJECT_DIR}/backend/synthesis/deliverables/${DESIGNS}.v ${DESIGNS}_tb.vhd \
#    -top ${DESIGNS}_tb -access +rwc -gui

## Para executar o GENUS
#cd ${PROJECT_DIR}/backend/synthesis/work
#genus -abort_on_error -lic_startup Genus_Synthesis -lic_startup_options Genus_Physical_Opt -log genus -overwrite
#genus -abort_on_error -lic_startup Genus_Synthesis -lic_startup_options Genus_Physical_Opt -log genus -overwrite -files ${PROJECT_DIR}/backend/synthesis/scripts/${DESIGNS}.tcl
