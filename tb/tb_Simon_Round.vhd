-- Testbench da rodada isolada do SIMON-64/128 (Fase 2)
-- Compara a saida de Simon_Round com a 1a rodada calculada pelo modelo C
-- (golden/round1_vectors.txt: entrada x&y, round key, saida x&y).

library ieee;
use ieee.std_logic_1164.all;

entity tb_Simon_Round is
end entity;

architecture sim of tb_Simon_Round is

constant NUM_VEC : natural := 12;

type data_array is array (0 to NUM_VEC-1) of std_logic_vector(63 downto 0);
type word_array is array (0 to NUM_VEC-1) of std_logic_vector(31 downto 0);

constant ENTRADAS : data_array :=
	(
		0 => x"656B696C20646E75",
		1 => x"0000000000000000",
		2 => x"656B696C20646E75",
		3 => x"0000000000000000",
		4 => x"FFFFFFFFFFFFFFFF",
		5 => x"5555555555555555",
		6 => x"AAAAAAAAAAAAAAAA",
		7 => x"84DE0E9BE2AA733E",
		8 => x"207DB28967549A54",
		9 => x"4B8F9587E27C553A",
		10 => x"FFFFFFFFFFFFFFFF",
		11 => x"0000000000000000"
	);

constant ROUND_KEYS : word_array :=
	(
		0 => x"03020100",
		1 => x"03020100",
		2 => x"00000000",
		3 => x"00000000",
		4 => x"FFFFFFFF",
		5 => x"AAAAAAAA",
		6 => x"55555555",
		7 => x"4B5C952C",
		8 => x"81CF8B52",
		9 => x"6EDA88C8",
		10 => x"00000000",
		11 => x"FFFFFFFF"
	);

constant SAIDAS : data_array :=
	(
		0 => x"FC8B8A84656B696C",
		1 => x"0302010000000000",
		2 => x"FF898B84656B696C",
		3 => x"0000000000000000",
		4 => x"00000000FFFFFFFF",
		5 => x"AAAAAAAA55555555",
		6 => x"55555555AAAAAAAA",
		7 => x"B282C57884DE0E9B",
		8 => x"27DFDA22207DB289",
		9 => x"258D88E54B8F9587",
		10 => x"FFFFFFFFFFFFFFFF",
		11 => x"FFFFFFFF00000000"
	);

signal x_in, y_in, k_in, x_out, y_out : std_logic_vector(31 downto 0) := (others => '0');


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


begin

DUT:	Simon_Round
			port map (x_in => x_in, y_in => y_in, k_in => k_in, x_out => x_out, y_out => y_out);

	stim_proc: process
		variable aprovados : natural := 0;
	begin
		for i in 0 to NUM_VEC-1 loop
			x_in <= ENTRADAS(i)(63 downto 32);
			y_in <= ENTRADAS(i)(31 downto 0);
			k_in <= ROUND_KEYS(i);
			wait for 10 ns;

			assert ((x_out & y_out) = SAIDAS(i))
				report "Vetor " & integer'image(i) & ": REPROVADO"
				severity error;

			if ((x_out & y_out) = SAIDAS(i)) then
				aprovados := aprovados + 1;
				report "Vetor " & integer'image(i) & ": APROVADO" severity note;
			end if;
		end loop;

		report "Resultado final: " & integer'image(aprovados) & " de " & integer'image(NUM_VEC) & " vetores aprovados"
			severity note;
		wait;
	end process;

end sim;
