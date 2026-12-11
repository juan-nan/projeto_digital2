-- Registrador de 1 bit com reset assincrono (usado no bit de "dado valido"
-- do pipeline, que precisa comecar em '0')

library ieee;
use ieee.std_logic_1164.all;

entity RegBit is

	port
	(
		clk		: in std_logic;
		reset	: in std_logic;
		input	: in std_logic;
		output	: out std_logic
	);

end entity;

architecture rtl of RegBit is

begin

	process (clk, reset)
	begin
		if (reset = '1') then
			output <= '0';
		elsif (rising_edge(clk)) then
			output <= input;
		end if;
	end process;

end rtl;
