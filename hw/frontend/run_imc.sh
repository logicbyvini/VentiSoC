export XCELIUMHOME=/tools/cadence/XCELIUM2309
export VMGRHOME=/tools/cadence/VMANAGER2409
export PATH=${XCELIUMHOME}/tools/bin/64bit:${VMGRHOME}/bin:${PATH}

imc -64bit -load cov_work/scope/cnn_test_run &
