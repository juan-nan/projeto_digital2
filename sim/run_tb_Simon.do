# Script ModelSim: no ModelSim, File > Change Directory -> pasta sim, depois
#   do run_tb_Simon.do
vlib work
vcom -93 ../src/Reg.vhd
vcom -93 ../src/Mux2p1.vhd
vcom -93 ../src/Contador.vhd
vcom -93 ../src/Simon_Round.vhd
vcom -93 ../src/Simon_KeyExp.vhd
vcom -93 ../src/PO_Simon.vhd
vcom -93 ../src/PC_Simon.vhd
vcom -93 ../src/Simon.vhd
vcom -93 ../tb/tb_Simon.vhd
vsim work.tb_Simon
add wave -radix hexadecimal /tb_Simon/*
add wave -radix hexadecimal /tb_Simon/DUT/PC/state
add wave -radix unsigned    /tb_Simon/DUT/PO/outCnt
add wave -radix hexadecimal /tb_Simon/DUT/PO/outRegX /tb_Simon/DUT/PO/outRegY
add wave -radix hexadecimal /tb_Simon/DUT/PO/outRegK0 /tb_Simon/DUT/PO/outRegK1 /tb_Simon/DUT/PO/outRegK2 /tb_Simon/DUT/PO/outRegK3
run 6 us
