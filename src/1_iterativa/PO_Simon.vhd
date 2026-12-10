-- Parte Operativa (PO) do SIMON-64/128 - arquitetura iterativa
-- Uma rodada por ciclo, reutilizando Simon_Round e Simon_KeyExp.
--
-- Carga (antes do start): escreve = '1' grava a palavra de 32 bits de dado
--   no registrador indicado por endereco:
--   000 -> K0, 001 -> K1, 010 -> K2, 011 -> K3, 100 -> Y, 101 -> X
-- En_regs         : nas rodadas, RegX/RegY recebem o resultado da rodada e
--                   a chave anda uma posicao (K0 <- K1 <- K2 <- K3 <- new_k)
-- Clr_cnt/En_cnt  : zera/incrementa o contador de rodadas
-- last            : '1' quando o contador esta na ultima rodada (43)

library ieee;
use ieee.std_logic_1164.all;

entity PO_Simon is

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

end entity;

architecture rtl of PO_Simon is

signal outMuxX, outMuxY, outRegX, outRegY, outRoundX, outRoundY : std_logic_vector(31 downto 0);
signal outMuxK0, outMuxK1, outMuxK2, outMuxK3 : std_logic_vector(31 downto 0);
signal outRegK0, outRegK1, outRegK2, outRegK3, outKeyExp : std_logic_vector(31 downto 0);
signal outCnt : std_logic_vector(5 downto 0);
signal ld_k0, ld_k1, ld_k2, ld_k3, ld_x, ld_y : std_logic;
signal en_k0, en_k1, en_k2, en_k3, en_x, en_y : std_logic;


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

-- ===================== decodificador da carga =====================

ld_k0 <= '1' when (escreve = '1' and endereco = "000") else '0';
ld_k1 <= '1' when (escreve = '1' and endereco = "001") else '0';
ld_k2 <= '1' when (escreve = '1' and endereco = "010") else '0';
ld_k3 <= '1' when (escreve = '1' and endereco = "011") else '0';
ld_y  <= '1' when (escreve = '1' and endereco = "100") else '0';
ld_x  <= '1' when (escreve = '1' and endereco = "101") else '0';

-- cada registrador escreve na carga (ld) ou nas rodadas (En_regs)
en_x  <= ld_x  or En_regs;
en_y  <= ld_y  or En_regs;
en_k0 <= ld_k0 or En_regs;
en_k1 <= ld_k1 or En_regs;
en_k2 <= ld_k2 or En_regs;
en_k3 <= ld_k3 or En_regs;

-- ===================== caminho dos dados (x, y) =====================

MuxX:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outRoundX, b => dado, sel => escreve, result => outMuxX);

MuxY:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outRoundY, b => dado, sel => escreve, result => outMuxY);

RegX:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => en_x, input => outMuxX, output => outRegX);

RegY:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => en_y, input => outMuxY, output => outRegY);

Round:	Simon_Round
			port map (x_in => outRegX, y_in => outRegY, k_in => outRegK0, x_out => outRoundX, y_out => outRoundY);

-- ===================== caminho da chave (k0..k3) =====================

MuxK0:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outRegK1, b => dado, sel => escreve, result => outMuxK0);

MuxK1:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outRegK2, b => dado, sel => escreve, result => outMuxK1);

MuxK2:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outRegK3, b => dado, sel => escreve, result => outMuxK2);

MuxK3:	Mux2p1
			generic map (DATA_WIDTH => 32)
			port map (a => outKeyExp, b => dado, sel => escreve, result => outMuxK3);

RegK0:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => en_k0, input => outMuxK0, output => outRegK0);

RegK1:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => en_k1, input => outMuxK1, output => outRegK1);

RegK2:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => en_k2, input => outMuxK2, output => outRegK2);

RegK3:	Reg
			generic map (DATA_WIDTH => 32)
			port map (clk => clk, enable => en_k3, input => outMuxK3, output => outRegK3);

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
