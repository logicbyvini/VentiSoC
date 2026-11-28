read_verilog top.v
read_xdc basys3.xdc
synth_design -top top -part xc7a35tcpg236-1
opt_design
place_design
route_design
report_timing_summary -file timing.rpt
write_bitstream -force top.bit
