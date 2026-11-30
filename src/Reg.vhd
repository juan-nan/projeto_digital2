-- Registrador generico com enable (mesmo modelo do Reg.vhd da aula)

library ieee;
use ieee.std_logic_1164.all;

entity Reg is

	generic
	(
		DATA_WIDTH : natural := 32
	);

	port
	(
		clk		: in std_logic;
		enable	: in std_logic;
		input	: in std_logic_vector((DATA_WIDTH-1) downto 0);
		output	: out std_logic_vector((DATA_WIDTH-1) downto 0)
	);

end entity;

architecture rtl of Reg is

begin

	process (clk)
	begin
		if (rising_edge(clk)) then
			if (enable = '1') then
				output <= input;
			end if;
		end if;
	end process;

end rtl;
