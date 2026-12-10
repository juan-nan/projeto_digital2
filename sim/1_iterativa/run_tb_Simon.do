# Script ModelSim: no ModelSim, File > Change Directory -> pasta sim/1_iterativa, depois
#   do run_tb_Simon.do
vlib work
vcom -93 ../../src/comum/Reg.vhd
vcom -93 ../../src/comum/Mux2p1.vhd
vcom -93 ../../src/comum/Contador.vhd
vcom -93 ../../src/comum/Simon_Round.vhd
vcom -93 ../../src/comum/Simon_KeyExp.vhd
vcom -93 ../../src/1_iterativa/PO_Simon.vhd
vcom -93 ../../src/1_iterativa/PC_Simon.vhd
vcom -93 ../../src/1_iterativa/Simon.vhd
vcom -93 ../../tb/1_iterativa/tb_Simon.vhd
vsim work.tb_Simon
add wave -radix hexadecimal /tb_Simon/*
add wave -radix hexadecimal /tb_Simon/DUT/PC/state
add wave -radix unsigned    /tb_Simon/DUT/PO/outCnt
add wave -radix hexadecimal /tb_Simon/DUT/PO/outRegX /tb_Simon/DUT/PO/outRegY
add wave -radix hexadecimal /tb_Simon/DUT/PO/outRegK0 /tb_Simon/DUT/PO/outRegK1 /tb_Simon/DUT/PO/outRegK2 /tb_Simon/DUT/PO/outRegK3
run 8 us
