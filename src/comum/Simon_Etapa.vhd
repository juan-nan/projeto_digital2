-- Uma etapa (rodada completa) do SIMON-64/128, bloco combinacional:
-- a rodada usa k0 e a janela da chave anda uma posicao
--   (k0 <- k1, k1 <- k2, k2 <- k3, k3 <- new_k).
-- Junta Simon_Round e Simon_KeyExp para ser repetida nas arquiteturas
-- desenroladas e no pipeline. "rodada" e o numero da rodada (0 a 43).

library ieee;
use ieee.std_logic_1164.all;

entity Simon_Etapa is

	port
	(
		x_in	: in std_logic_vector(31 downto 0);
		y_in	: in std_logic_vector(31 downto 0);
		k0_in	: in std_logic_vector(31 downto 0);
		k1_in	: in std_logic_vector(31 downto 0);
		k2_in	: in std_logic_vector(31 downto 0);
		k3_in	: in std_logic_vector(31 downto 0);
		rodada	: in std_logic_vector(5 downto 0);
		x_out	: out std_logic_vector(31 downto 0);
		y_out	: out std_logic_vector(31 downto 0);
		k0_out	: out std_logic_vector(31 downto 0);
		k1_out	: out std_logic_vector(31 downto 0);
		k2_out	: out std_logic_vector(31 downto 0);
		k3_out	: out std_logic_vector(31 downto 0)
	);

end entity;

architecture rtl of Simon_Etapa is


component Simon_Round is

	port
	(
		x_in	: in std_logic_vector(31 downto 0);
		y_in	: in std_logic_vector(31 downto 0);
		k_in	: in std_logic_vector(31 downto 0);
		x_out	: out std_logic_vector(31 downto 0);
		y_out	: out std_logic_vector(31 downto 0)
	);

end component;


component Simon_KeyExp is

	port
	(
		k0		: in std_logic_vector(31 downto 0);
		k1		: in std_logic_vector(31 downto 0);
		k3		: in std_logic_vector(31 downto 0);
		round	: in std_logic_vector(5 downto 0);
		new_k	: out std_logic_vector(31 downto 0)
	);

end component;


begin

Round:	Simon_Round
			port map (x_in => x_in, y_in => y_in, k_in => k0_in, x_out => x_out, y_out => y_out);

KeyExp:	Simon_KeyExp
			port map (k0 => k0_in, k1 => k1_in, k3 => k3_in, round => rodada, new_k => k3_out);

k0_out <= k1_in;
k1_out <= k2_in;
k2_out <= k3_in;

end rtl;
