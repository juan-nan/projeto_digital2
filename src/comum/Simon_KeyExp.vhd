-- Expansao de chave do SIMON-64/128 (bloco combinacional)
--   tmp   = k3 >>> 3
--   new_k = k0 xor tmp xor k1 xor ((tmp xor k1) >>> 1) xor C xor z3(round)

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Simon_KeyExp is

	port
	(
		k0		: in std_logic_vector(31 downto 0);
		k1		: in std_logic_vector(31 downto 0);
		k3		: in std_logic_vector(31 downto 0);
		round	: in std_logic_vector(5 downto 0);
		new_k	: out std_logic_vector(31 downto 0)
	);

end entity;

architecture rtl of Simon_KeyExp is

constant SIMON_C  : std_logic_vector(31 downto 0) := x"FFFFFFFC";
constant SIMON_Z3 : std_logic_vector(63 downto 0) := x"FC2CE51207A635DB";

signal tmp, tmpXk1, rotr1, z : std_logic_vector(31 downto 0);

begin

	-- rotacoes a direita (apenas fios)
	tmp    <= k3(2 downto 0) & k3(31 downto 3);
	tmpXk1 <= tmp xor k1;
	rotr1  <= tmpXk1(0) & tmpXk1(31 downto 1);

	-- bit da sequencia z3 escolhido pelo numero da rodada (mux 64:1)
	z(31 downto 1) <= (others => '0');
	z(0)           <= SIMON_Z3(to_integer(unsigned(round)));

	new_k <= k0 xor tmp xor k1 xor rotr1 xor SIMON_C xor z;

end rtl;
