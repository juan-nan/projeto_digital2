-- Contador de rodadas: zera com clr = '1' e incrementa com en = '1'
-- (baseado no contador_4bits dos exemplos de testbench)

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Contador is

	generic
	(
		DATA_WIDTH : natural := 6
	);

	port
	(
		clk		: in std_logic;
		clr		: in std_logic;
		en		: in std_logic;
		output	: out std_logic_vector((DATA_WIDTH-1) downto 0)
	);

end entity;

architecture rtl of Contador is

signal count : unsigned((DATA_WIDTH-1) downto 0) := (others => '0');

begin

	process (clk)
	begin
		if (rising_edge(clk)) then
			if (clr = '1') then
				count <= (others => '0');
			elsif (en = '1') then
				count <= count + 1;
			end if;
		end if;
	end process;

	output <= std_logic_vector(count);

end rtl;
