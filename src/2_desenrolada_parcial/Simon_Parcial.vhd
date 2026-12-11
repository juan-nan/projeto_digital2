-- Top-level do SIMON-64/128 - arquitetura parcialmente desenrolada (PC + PO)
-- Quatro rodadas por ciclo: 1 ciclo de S_LOAD + 11 ciclos de calculo.
--
-- key       = k3 & k2 & k1 & k0   (master_key[127:0])
-- plaintext = x & y               (x = bits 63..32, y = bits 31..0)
-- Uso: 1) gravar chave e plaintext em 6 palavras de 32 bits, uma por ciclo
--         (escreve = '1', palavra em dado, registrador em endereco):
--         000 -> k0, 001 -> k1, 010 -> k2, 011 -> k3, 100 -> y, 101 -> x;
--      2) pulsar start por 1 ciclo;
--      3) esperar done = '1' (12 ciclos depois do start); ciphertext valido.
-- A chave e o texto mudam durante as rodadas: gravar de novo antes de cada bloco.
-- Com a entrada por um barramento de 32 bits o top fica com 104 pinos
-- (o dispositivo EP3C25F324C6 tem 215 pinos de I/O de usuario).

library ieee;
use ieee.std_logic_1164.all;

entity Simon_Parcial is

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

architecture rtl of Simon_Parcial is

signal en_regs, clr_cnt, en_cnt, last : std_logic;


component PC_Parcial is

	port
	(
		clk			: in std_logic;
		reset		: in std_logic;
		start		: in std_logic;
		last		: in std_logic;
		En_regs		: out std_logic;
		Clr_cnt		: out std_logic;
		En_cnt		: out std_logic;
		done		: out std_logic
	);

end component;


component PO_Parcial is

	port
	(
		clk			: in std_logic;
		escreve		: in std_logic;
		endereco	: in std_logic_vector(2 downto 0);
		dado		: in std_logic_vector(31 downto 0);
		En_regs		: in std_logic;
		Clr_cnt		: in std_logic;
		En_cnt		: in std_logic;
		last		: out std_logic;
		ciphertext	: out std_logic_vector(63 downto 0)
	);

end component;


begin

PC:		PC_Parcial
			port map (clk => clk, reset => reset, start => start, last => last,
					  En_regs => en_regs, Clr_cnt => clr_cnt,
					  En_cnt => en_cnt, done => done);

PO:		PO_Parcial
			port map (clk => clk, escreve => escreve, endereco => endereco, dado => dado,
					  En_regs => en_regs, Clr_cnt => clr_cnt,
					  En_cnt => en_cnt, last => last, ciphertext => ciphertext);

end rtl;
