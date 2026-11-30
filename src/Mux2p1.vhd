-- Multiplexador 2:1 generico (mesmo modelo do Mux2p1.vhd da aula)
-- sel = '0' -> a ; sel = '1' -> b

library ieee;
use ieee.std_logic_1164.all;

entity Mux2p1 is

	generic
	(
		DATA_WIDTH : natural := 32
	);

	port
	(
		a	   : in std_logic_vector  ((DATA_WIDTH-1) downto 0);
		b	   : in std_logic_vector  ((DATA_WIDTH-1) downto 0);
		sel    : in std_logic;
		result : out std_logic_vector ((DATA_WIDTH-1) downto 0)
	);

end entity;

architecture rtl of Mux2p1 is
begin

	result <= a when sel = '0' else
				 b;

end rtl;
