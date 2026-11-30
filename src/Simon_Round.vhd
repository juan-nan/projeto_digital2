-- Uma rodada do SIMON-64/128 (bloco combinacional)
--   f(x)  = (x <<< 1 and x <<< 8) xor (x <<< 2)
--   x_out = y xor f(x) xor k
--   y_out = x

library ieee;
use ieee.std_logic_1164.all;

entity Simon_Round is

	port
	(
		x_in	: in std_logic_vector(31 downto 0);
		y_in	: in std_logic_vector(31 downto 0);
		k_in	: in std_logic_vector(31 downto 0);
		x_out	: out std_logic_vector(31 downto 0);
		y_out	: out std_logic_vector(31 downto 0)
	);

end entity;

architecture rtl of Simon_Round is

signal rotl1, rotl2, rotl8, outF : std_logic_vector(31 downto 0);

begin

	-- rotacoes a esquerda (apenas fios)
	rotl1 <= x_in(30 downto 0) & x_in(31);
	rotl2 <= x_in(29 downto 0) & x_in(31 downto 30);
	rotl8 <= x_in(23 downto 0) & x_in(31 downto 24);

	-- funcao F
	outF <= (rotl1 and rotl8) xor rotl2;

	x_out <= y_in xor outF xor k_in;
	y_out <= x_in;

end rtl;
