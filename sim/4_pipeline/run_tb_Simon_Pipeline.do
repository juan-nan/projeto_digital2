# Script ModelSim: no ModelSim, File > Change Directory -> pasta sim/4_pipeline, depois
#   do run_tb_Simon_Pipeline.do
vlib work
vcom -93 ../../src/comum/Reg.vhd
vcom -93 ../../src/comum/RegBit.vhd
vcom -93 ../../src/comum/Simon_Round.vhd
vcom -93 ../../src/comum/Simon_KeyExp.vhd
vcom -93 ../../src/comum/Simon_Etapa.vhd
vcom -93 ../../src/4_pipeline/Simon_Pipeline.vhd
vcom -93 ../../tb/4_pipeline/tb_Simon_Pipeline.vhd
vsim work.tb_Simon_Pipeline
add wave -radix hexadecimal /tb_Simon_Pipeline/*
run 3 us
