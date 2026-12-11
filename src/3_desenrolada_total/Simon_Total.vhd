-- Top-level do SIMON-64/128 - arquitetura totalmente desenrolada (PC + PO)
--
-- key       = k3 & k2 & k1 & k0   (master_key[127:0])
-- plaintext = x & y               (x = bits 63..32, y = bits 31..0)
-- Uso: 1) gravar chave e plaintext em 6 palavras de 32 bits, uma por ciclo
--         (escreve = '1', palavra em dado, registrador em endereco):
--         000 -> k0, 001 -> k1, 010 -> k2, 011 -> k3, 100 -> y, 101 -> x;
--      2) pulsar start por 1 ciclo;
--      3) esperar done = '1' (1 ciclo depois do start ser lido); ciphertext valido.
-- Mesma interface da iterativa: 104 pinos.

library ieee;
use ieee.std_logic_1164.all;

entity Simon_Total is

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

end entity;

architecture rtl of Simon_Total is

signal en_out : std_logic;


component PC_Total is

	port
	(
		clk			: in std_logic;
		reset		: in std_logic;
		start		: in std_logic;
		En_out		: out std_logic;
		done		: out std_logic
	);

end component;


component PO_Total is

	port
	(
		clk			: in std_logic;
		escreve		: in std_logic;
		endereco	: in std_logic_vector(2 downto 0);
		dado		: in std_logic_vector(31 downto 0);
		En_out		: in std_logic;
		ciphertext	: out std_logic_vector(63 downto 0)
	);

end component;


begin

PC:		PC_Total
			port map (clk => clk, reset => reset, start => start, En_out => en_out, done => done);

PO:		PO_Total
			port map (clk => clk, escreve => escreve, endereco => endereco, dado => dado,
					  En_out => en_out, ciphertext => ciphertext);

end rtl;
