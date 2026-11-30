-- Top-level do SIMON-64/128 - arquitetura iterativa (PC + PO)
--
-- key       = k3 & k2 & k1 & k0   (master_key[127:0])
-- plaintext = x & y               (x = bits 63..32, y = bits 31..0)
-- Uso: aplicar plaintext e key, pulsar start por 1 ciclo,
--      esperar done = '1'; nesse ciclo ciphertext e valido (e permanece).

library ieee;
use ieee.std_logic_1164.all;

entity Simon is

	port
	(
		clk			: in std_logic;
		reset		: in std_logic;
		start		: in std_logic;
		plaintext	: in std_logic_vector(63 downto 0);
		key			: in std_logic_vector(127 downto 0);
		ciphertext	: out std_logic_vector(63 downto 0);
		done		: out std_logic
	);

end entity;

architecture rtl of Simon is

signal ctrl_load, en_regs, clr_cnt, en_cnt, last : std_logic;


component PC_Simon is

	port
	(
		clk			: in std_logic;
		reset		: in std_logic;
		start		: in std_logic;
		last		: in std_logic;
		Ctrl_load	: out std_logic;
		En_regs		: out std_logic;
		Clr_cnt		: out std_logic;
		En_cnt		: out std_logic;
		done		: out std_logic
	);

end component;


component PO_Simon is

	port
	(
		clk			: in std_logic;
		plaintext	: in std_logic_vector(63 downto 0);
		key			: in std_logic_vector(127 downto 0);
		Ctrl_load	: in std_logic;
		En_regs		: in std_logic;
		Clr_cnt		: in std_logic;
		En_cnt		: in std_logic;
		last		: out std_logic;
		ciphertext	: out std_logic_vector(63 downto 0)
	);

end component;


begin

PC:		PC_Simon
			port map (clk => clk, reset => reset, start => start, last => last,
					  Ctrl_load => ctrl_load, En_regs => en_regs, Clr_cnt => clr_cnt,
					  En_cnt => en_cnt, done => done);

PO:		PO_Simon
			port map (clk => clk, plaintext => plaintext, key => key,
					  Ctrl_load => ctrl_load, En_regs => en_regs, Clr_cnt => clr_cnt,
					  En_cnt => en_cnt, last => last, ciphertext => ciphertext);

end rtl;
