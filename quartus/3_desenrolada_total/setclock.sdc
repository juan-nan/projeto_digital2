# Restricoes de tempo (baseado no setclock.sdc da disciplina)
# Clock de 4 ns (250 MHz), duty 50%, aplicado na porta clk do projeto
create_clock -name {clock} -period 4.000 -waveform { 0.000 2.000 } [get_ports {clk}]

set_input_delay  -clock clock 0.1 [all_inputs]
set_output_delay -clock clock 0.1 [all_outputs]
