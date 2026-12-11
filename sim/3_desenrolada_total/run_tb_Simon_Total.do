# Script ModelSim: no ModelSim, File > Change Directory -> pasta sim/3_desenrolada_total, depois
#   do run_tb_Simon_Total.do
vlib work
vcom -93 ../../src/comum/Reg.vhd
vcom -93 ../../src/comum/Simon_Round.vhd
vcom -93 ../../src/comum/Simon_KeyExp.vhd
vcom -93 ../../src/comum/Simon_Etapa.vhd
vcom -93 ../../src/3_desenrolada_total/PO_Total.vhd
vcom -93 ../../src/3_desenrolada_total/PC_Total.vhd
vcom -93 ../../src/3_desenrolada_total/Simon_Total.vhd
vcom -93 ../../tb/3_desenrolada_total/tb_Simon_Total.vhd
vsim work.tb_Simon_Total
add wave -radix hexadecimal /tb_Simon_Total/*
add wave -radix hexadecimal /tb_Simon_Total/DUT/PC/state
run 2 us
