# Script ModelSim: no ModelSim, File > Change Directory -> pasta sim, depois
#   do run_tb_Simon_Round.do
vlib work
vcom -93 ../src/comum/Simon_Round.vhd
vcom -93 ../tb/tb_Simon_Round.vhd
vsim work.tb_Simon_Round
add wave -radix hexadecimal /tb_Simon_Round/*
run -all
