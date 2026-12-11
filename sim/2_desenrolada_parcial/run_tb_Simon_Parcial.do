# Script ModelSim: no ModelSim, File > Change Directory -> pasta sim/2_desenrolada_parcial, depois
#   do run_tb_Simon_Parcial.do
vlib work
vcom -93 ../../src/comum/Reg.vhd
vcom -93 ../../src/comum/Mux2p1.vhd
vcom -93 ../../src/comum/Contador.vhd
vcom -93 ../../src/comum/Simon_Round.vhd
vcom -93 ../../src/comum/Simon_KeyExp.vhd
vcom -93 ../../src/comum/Simon_Etapa.vhd
vcom -93 ../../src/2_desenrolada_parcial/PO_Parcial.vhd
vcom -93 ../../src/2_desenrolada_parcial/PC_Parcial.vhd
vcom -93 ../../src/2_desenrolada_parcial/Simon_Parcial.vhd
vcom -93 ../../tb/2_desenrolada_parcial/tb_Simon_Parcial.vhd
vsim work.tb_Simon_Parcial
add wave -radix hexadecimal /tb_Simon_Parcial/*
add wave -radix hexadecimal /tb_Simon_Parcial/DUT/PC/state
add wave -radix unsigned    /tb_Simon_Parcial/DUT/PO/outCnt
add wave -radix hexadecimal /tb_Simon_Parcial/DUT/PO/outRegX /tb_Simon_Parcial/DUT/PO/outRegY
run 3 us
