-- Parte Operativa (PO) do SIMON-64/128 - arquitetura iterativa
-- Uma rodada por ciclo, reutilizando Simon_Round e Simon_KeyExp.
--
-- Ctrl_load = '1' : registradores recebem plaintext e key (carga inicial)
-- Ctrl_load = '0' : registradores recebem o resultado da rodada atual
-- En_regs         : habilita escrita em RegX, RegY e RegK0..RegK3
-- Clr_cnt/En_cnt  : zera/incrementa o contador de rodadas
-- last            : '1' quando o contador esta na ultima rodada (43)

library ieee;
use ieee.std_logic_1164.all;

entity PO_Simon is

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

end entity;

architecture rtl of PO_Simon is

signal outMuxX, outMuxY, outRegX, outRegY, outRoundX, outRoundY : std_logic_vector(31 downto 0);
signal outMuxK0, outMuxK1, outMuxK2, outMuxK3 : std_logic_vector(31 downto 0);
signal outRegK0, outRegK1, outRegK2, outRegK3, outKeyExp : std_logic_vector(31 downto 0);
signal outCnt : std_logic_vector(5 downto 0);


component Reg is

	generic
	(
		DATA_WIDTH : natural := 32
	);

	port
	(
		clk		: in std_logic;
		enable	: in std_logic;
		input	: in std_logic_vector((DATA_WIDTH-1) downto 0);
		output	: out std_logic_vector((DATA_WIDTH-1) downto 0)
	);

end component;


component Mux2p1 is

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

end component;


component Contador is

	generic
	(
		DATA_WIDTH : natural := 6
	);

	port
	(
		clk		: in std_logic;
		clr		: in std_logic;
		en		: in std_logic;
		output	: out std_logic_vector((DATA_WIDTH-1) downto 0)
	);

end component;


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

-- ===================== caminho dos dados (x, y) =====================

MuxX:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outRoundX, b => plaintext(63 downto 32), sel => Ctrl_load, result => outMuxX);

MuxY:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outRoundY, b => plaintext(31 downto 0), sel => Ctrl_load, result => outMuxY);

RegX:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => En_regs, input => outMuxX, output => outRegX);

RegY:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => En_regs, input => outMuxY, output => outRegY);

Round:	Simon_Round
			port map (x_in => outRegX, y_in => outRegY, k_in => outRegK0, x_out => outRoundX, y_out => outRoundY);

-- ===================== caminho da chave (k0..k3) =====================

MuxK0:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outRegK1, b => key(31 downto 0), sel => Ctrl_load, result => outMuxK0);

MuxK1:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outRegK2, b => key(63 downto 32), sel => Ctrl_load, result => outMuxK1);

MuxK2:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outRegK3, b => key(95 downto 64), sel => Ctrl_load, result => outMuxK2);

MuxK3:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outKeyExp, b => key(127 downto 96), sel => Ctrl_load, result => outMuxK3);

RegK0:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => En_regs, input => outMuxK0, output => outRegK0);

RegK1:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => En_regs, input => outMuxK1, output => outRegK1);

RegK2:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => En_regs, input => outMuxK2, output => outRegK2);

RegK3:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => En_regs, input => outMuxK3, output => outRegK3);

KeyExp:	Simon_KeyExp
			port map (k0 => outRegK0, k1 => outRegK1, k3 => outRegK3, round => outCnt, new_k => outKeyExp);

-- ===================== controle do numero de rodadas =====================

Cnt:	Contador
			generic map (DATA_WIDTH => 6)
			port map (clk => clk, clr => Clr_cnt, en => En_cnt, output => outCnt);

last <= '1' when outCnt = "101011" else		-- 43 = ultima rodada
		'0';

ciphertext <= outRegX & outRegY;

end rtl;
