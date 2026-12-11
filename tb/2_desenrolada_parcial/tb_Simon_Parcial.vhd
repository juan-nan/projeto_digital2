-- Testbench funcional do SIMON-64/128 (arquitetura parcialmente desenrolada)
-- Fluxo: modelo C (golden/simon_golden.c) -> golden_vectors.txt -> este testbench -> DUT
-- Para cada vetor: grava chave e plaintext em 6 palavras de 32 bits
-- (escreve/endereco/dado), pulsa start, espera 12 ciclos,
-- confere done e compara ciphertext com o valor de referencia (APROVADO / REPROVADO).
-- Vetores: 0 vetor oficial (Beaulieu et al., 2013); 1 plaintext zero; 2 chave zero; 3 chave e plaintext zero; 4 tudo em um; 5 alternado AAAA/5555; 6 alternado 5555/AAAA; 7 aleatorio 1; 8 aleatorio 2; 9 aleatorio 3; 10 chave zero e plaintext em um; 11 chave em um e plaintext zero

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_Simon_Parcial is
end entity;

architecture sim of tb_Simon_Parcial is

constant CLK_PERIOD : time := 10 ns;
constant NUM_VEC    : natural := 12;

type key_array  is array (0 to NUM_VEC-1) of std_logic_vector(127 downto 0);
type data_array is array (0 to NUM_VEC-1) of std_logic_vector(63 downto 0);

constant KEYS : key_array :=
	(
		0 => x"1B1A1918131211100B0A090803020100",
		1 => x"1B1A1918131211100B0A090803020100",
		2 => x"00000000000000000000000000000000",
		3 => x"00000000000000000000000000000000",
		4 => x"FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF",
		5 => x"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA",
		6 => x"55555555555555555555555555555555",
		7 => x"75432777CD305E6A25DBFAC14B5C952C",
		8 => x"EA0F8185F2D08520A63075FF81CF8B52",
		9 => x"436C41A334003AA6B20611CD6EDA88C8",
		10 => x"00000000000000000000000000000000",
		11 => x"FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF"
	);

constant PLAINTEXTS : data_array :=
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

constant CIPHERTEXTS : data_array :=
	(
		0 => x"44C8FC20B9DFA07A",
		1 => x"97EEB55290AABC32",
		2 => x"2ADD22B74AAEDAC1",
		3 => x"EDF1BE0A54D9BF51",
		4 => x"DB15E84A8DAFF32A",
		5 => x"40D7402F479FB6FD",
		6 => x"D070CA5ACC69BB04",
		7 => x"647033A4BF8A14EB",
		8 => x"5699A73B69BAF25E",
		9 => x"5EC2DD80B37B30AC",
		10 => x"CCC468FD2553CACB",
		11 => x"86274BB182BC77E6"
	);

signal clk			: std_logic := '0';
signal reset		: std_logic := '1';
signal start		: std_logic := '0';
signal escreve		: std_logic := '0';
signal endereco		: std_logic_vector(2 downto 0)  := (others => '0');
signal dado			: std_logic_vector(31 downto 0) := (others => '0');
signal ciphertext	: std_logic_vector(63 downto 0);
signal done			: std_logic;


component Simon_Parcial is

	port
	(
		clk			: in std_logic;
		reset		: in std_logic;
		start		: in std_logic;
		escreve		: in std_logic;
		endereco	: in std_logic_vector(2 downto 0);
		dado		: in std_logic_vector(31 downto 0);
		ciphertext	: out std_logic_vector(63 downto 0);
		done		: out std_logic
	);

end component;


begin

DUT:	Simon_Parcial
			port map (clk => clk, reset => reset, start => start,
					  escreve => escreve, endereco => endereco, dado => dado, ciphertext => ciphertext, done => done);

	-- gerador de clock (periodo de 10 ns)
	clk_process : process
	begin
		clk <= '0'; wait for CLK_PERIOD/2;
		clk <= '1'; wait for CLK_PERIOD/2;
	end process;

	-- estimulos e verificacao
	stim_proc: process
		variable aprovados : natural := 0;
	begin
		report "--- INICIANDO TESTE DO SIMON-64/128 ---" severity note;

		reset <= '1';
		wait for 2*CLK_PERIOD;
		reset <= '0';
		wait until rising_edge(clk);

		for i in 0 to NUM_VEC-1 loop
			-- grava a chave: k0, k1, k2, k3 (enderecos 000 a 011)
			escreve <= '1';
			for w in 0 to 3 loop
				endereco <= std_logic_vector(to_unsigned(w, 3));
				dado     <= KEYS(i)(32*w+31 downto 32*w);
				wait until rising_edge(clk);
			end loop;

			-- grava o plaintext: y (endereco 100) e x (endereco 101)
			endereco <= "100";
			dado     <= PLAINTEXTS(i)(31 downto 0);
			wait until rising_edge(clk);
			endereco <= "101";
			dado     <= PLAINTEXTS(i)(63 downto 32);
			wait until rising_edge(clk);
			escreve <= '0';

			-- pulsa start por 1 ciclo
			start     <= '1';
			wait until rising_edge(clk);
			start     <= '0';

			-- S_LOAD (1 ciclo) + 11 ciclos de 4 rodadas: done deve estar em 1
			for c in 1 to 12 loop
				wait until rising_edge(clk);
			end loop;
			wait for 2 ns;

			assert (done = '1')
				report "ERRO: done nao foi para '1' no ciclo esperado (vetor " & integer'image(i) & ")"
				severity error;

			assert (ciphertext = CIPHERTEXTS(i))
				report "Vetor " & integer'image(i) & ": REPROVADO"
				severity error;

			if (ciphertext = CIPHERTEXTS(i)) then
				aprovados := aprovados + 1;
				report "Vetor " & integer'image(i) & ": APROVADO" severity note;
			end if;

			wait until rising_edge(clk);
		end loop;

		report "Resultado final: " & integer'image(aprovados) & " de " & integer'image(NUM_VEC) & " vetores aprovados"
			severity note;
		wait;
	end process;

end sim;
