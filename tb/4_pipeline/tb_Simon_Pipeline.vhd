-- Testbench funcional do SIMON-64/128 (arquitetura pipeline)
-- Fluxo: modelo C (golden/simon_golden.c) -> golden_vectors.txt -> este testbench -> DUT
-- Parte 1: os 12 vetores entram um atras do outro; para cada um a chave e gravada
--   (4 palavras de 32 bits) e o plaintext entra com entrada_valida = '1'.
--   Um bloco novo entra a cada 5 ciclos, enquanto os anteriores ainda estao no pipeline.
-- Parte 2: com a chave zero ja gravada, os vetores 2, 3 e 10 (todos com chave zero)
--   entram em 3 ciclos seguidos e devem sair em 3 ciclos seguidos (1 bloco por ciclo).
-- O verificador compara cada saida com saida_valida = '1' na ordem esperada
-- (APROVADO / REPROVADO).
-- Vetores: 0 vetor oficial (Beaulieu et al., 2013); 1 plaintext zero; 2 chave zero; 3 chave e plaintext zero; 4 tudo em um; 5 alternado AAAA/5555; 6 alternado 5555/AAAA; 7 aleatorio 1; 8 aleatorio 2; 9 aleatorio 3; 10 chave zero e plaintext em um; 11 chave em um e plaintext zero

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_Simon_Pipeline is
end entity;

architecture sim of tb_Simon_Pipeline is

constant CLK_PERIOD : time := 10 ns;
constant NUM_VEC    : natural := 12;
constant NUM_SAIDAS : natural := 15;		-- 12 da parte 1 + 3 da parte 2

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


-- ordem em que os resultados devem sair do pipeline
type ordem_array is array (0 to NUM_SAIDAS-1) of natural;
constant ORDEM : ordem_array := (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 2, 3, 10);

signal clk				: std_logic := '0';
signal reset			: std_logic := '1';
signal escreve			: std_logic := '0';
signal endereco			: std_logic_vector(2 downto 0)  := (others => '0');
signal dado				: std_logic_vector(31 downto 0) := (others => '0');
signal plaintext		: std_logic_vector(63 downto 0) := (others => '0');
signal entrada_valida	: std_logic := '0';
signal ciphertext		: std_logic_vector(63 downto 0);
signal saida_valida		: std_logic;


component Simon_Pipeline is

	port
	(
		clk				: in std_logic;
		reset			: in std_logic;
		escreve			: in std_logic;
		endereco		: in std_logic_vector(2 downto 0);
		dado			: in std_logic_vector(31 downto 0);
		plaintext		: in std_logic_vector(63 downto 0);
		entrada_valida	: in std_logic;
		ciphertext		: out std_logic_vector(63 downto 0);
		saida_valida	: out std_logic
	);

end component;


begin

DUT:	Simon_Pipeline
			port map (clk => clk, reset => reset, escreve => escreve, endereco => endereco, dado => dado,
					  plaintext => plaintext, entrada_valida => entrada_valida,
					  ciphertext => ciphertext, saida_valida => saida_valida);

	-- gerador de clock (periodo de 10 ns)
	clk_process : process
	begin
		clk <= '0'; wait for CLK_PERIOD/2;
		clk <= '1'; wait for CLK_PERIOD/2;
	end process;

	-- estimulos: coloca os blocos na entrada do pipeline
	stim_proc: process
	begin
		report "--- INICIANDO TESTE DO SIMON-64/128 (PIPELINE) ---" severity note;

		reset <= '1';
		wait for 2*CLK_PERIOD;
		reset <= '0';
		wait until rising_edge(clk);

		-- parte 1: os 12 vetores, cada um com a sua chave
		for i in 0 to NUM_VEC-1 loop
			escreve <= '1';
			for w in 0 to 3 loop
				endereco <= std_logic_vector(to_unsigned(w, 3));
				dado     <= KEYS(i)(32*w+31 downto 32*w);
				wait until rising_edge(clk);
			end loop;
			escreve <= '0';

			plaintext      <= PLAINTEXTS(i);
			entrada_valida <= '1';
			wait until rising_edge(clk);
			entrada_valida <= '0';
		end loop;

		-- parte 2: chave zero e tres blocos em ciclos seguidos
		escreve <= '1';
		for w in 0 to 3 loop
			endereco <= std_logic_vector(to_unsigned(w, 3));
			dado     <= KEYS(2)(32*w+31 downto 32*w);
			wait until rising_edge(clk);
		end loop;
		escreve <= '0';

		entrada_valida <= '1';
		plaintext <= PLAINTEXTS(2);
		wait until rising_edge(clk);
		plaintext <= PLAINTEXTS(3);
		wait until rising_edge(clk);
		plaintext <= PLAINTEXTS(10);
		wait until rising_edge(clk);
		entrada_valida <= '0';

		wait;
	end process;

	-- verificador: confere cada saida valida na ordem esperada
	check_proc: process
		variable n         : natural := 0;
		variable aprovados : natural := 0;
		variable ciclo     : natural := 0;
		variable ciclo_ant : natural := 0;
		variable seguidas  : boolean := true;
	begin
		while n < NUM_SAIDAS loop
			wait until rising_edge(clk);
			wait for 2 ns;
			ciclo := ciclo + 1;
			if (saida_valida = '1') then
				assert (ciphertext = CIPHERTEXTS(ORDEM(n)))
					report "Saida " & integer'image(n) & " (vetor " & integer'image(ORDEM(n)) & "): REPROVADO"
					severity error;
				if (ciphertext = CIPHERTEXTS(ORDEM(n))) then
					aprovados := aprovados + 1;
					report "Saida " & integer'image(n) & " (vetor " & integer'image(ORDEM(n)) & "): APROVADO" severity note;
				end if;
				-- parte 2: as 3 ultimas saidas devem vir em ciclos seguidos
				if (n > 12 and ciclo /= ciclo_ant + 1) then
					seguidas := false;
				end if;
				ciclo_ant := ciclo;
				n := n + 1;
			end if;
		end loop;

		assert seguidas
			report "ERRO: os 3 blocos da parte 2 nao sairam em ciclos seguidos"
			severity error;
		if seguidas then
			report "Parte 2: 3 blocos sairam em 3 ciclos seguidos (1 bloco por ciclo)" severity note;
		end if;

		report "Resultado final: " & integer'image(aprovados) & " de " & integer'image(NUM_SAIDAS) & " saidas aprovadas"
			severity note;
		wait;
	end process;

end sim;
