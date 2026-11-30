# Script ModelSim: no ModelSim, File > Change Directory -> pasta sim, depois
#   do run_tb_Simon_FPGA.do
vlib work
vcom -93 ../src/Reg.vhd
vcom -93 ../src/Mux2p1.vhd
vcom -93 ../src/Contador.vhd
vcom -93 ../src/Simon_Round.vhd
vcom -93 ../src/Simon_KeyExp.vhd
vcom -93 ../src/PO_Simon.vhd
vcom -93 ../src/PC_Simon.vhd
vcom -93 ../src/Simon.vhd
vcom -93 ../src/Simon_FPGA.vhd
vcom -93 ../tb/tb_Simon_FPGA.vhd
vsim work.tb_Simon_FPGA
add wave -radix hexadecimal /tb_Simon_FPGA/*
run 8 us
