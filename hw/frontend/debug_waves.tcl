# debug_waves.tcl
database -open waves -shm -default
# Grava todos os sinais, memórias internas e structs do tb_top
probe -create -shm tb_top -all -depth all -memories
# Habilita gravação de transações UVM para o SimVision
probe -create -shm -uvm
# Roda a simulação até o drop_objection
run
# Fecha o simulador graciosamente para não corromper as waves
exit
