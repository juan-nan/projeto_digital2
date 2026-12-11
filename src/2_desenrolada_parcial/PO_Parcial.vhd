-- Parte Operativa (PO) do SIMON-64/128 - arquitetura parcialmente desenrolada
-- Quatro rodadas por ciclo: quatro Simon_Etapa ligadas em sequencia.
-- 44 rodadas / 4 = 11 ciclos de calculo.
--
-- Carga (antes do start): escreve = '1' grava a palavra de 32 bits de dado
--   no registrador indicado por endereco:
--   000 -> K0, 001 -> K1, 010 -> K2, 011 -> K3, 100 -> Y, 101 -> X
-- En_regs         : a cada ciclo de calculo os registradores recebem a saida
--                   da quarta etapa
-- Clr_cnt/En_cnt  : zera/incrementa o contador de ciclos (0 a 10)
-- last            : '1' no ultimo ciclo de calculo (contador = 10)
-- Rodada de cada etapa = 4 x contador + numero da etapa (0 a 3), ou seja,
-- o contador concatenado com o numero da etapa.

library ieee;
use ieee.std_logic_1164.all;

entity PO_Parcial is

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

architecture rtl of PO_Parcial is

-- saidas dos registradores (entrada da etapa 0)
signal outRegX, outRegY, outRegK0, outRegK1, outRegK2, outRegK3 : std_logic_vector(31 downto 0);
-- saidas das etapas 0, 1, 2 e 3
signal x1, y1, k01, k11, k21, k31 : std_logic_vector(31 downto 0);
signal x2, y2, k02, k12, k22, k32 : std_logic_vector(31 downto 0);
signal x3, y3, k03, k13, k23, k33 : std_logic_vector(31 downto 0);
signal x4, y4, k04, k14, k24, k34 : std_logic_vector(31 downto 0);
-- saidas dos muxes de carga
signal outMuxX, outMuxY, outMuxK0, outMuxK1, outMuxK2, outMuxK3 : std_logic_vector(31 downto 0);
signal outCnt : std_logic_vector(3 downto 0);
signal rod0, rod1, rod2, rod3 : std_logic_vector(5 downto 0);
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

component Simon_Etapa is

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

end component;


begin

-- ===================== decodificador da carga =====================

ld_k0 <= '1' when (escreve = '1' and endereco = "000") else '0';
ld_k1 <= '1' when (escreve = '1' and endereco = "001") else '0';
ld_k2 <= '1' when (escreve = '1' and endereco = "010") else '0';
ld_k3 <= '1' when (escreve = '1' and endereco = "011") else '0';
ld_y  <= '1' when (escreve = '1' and endereco = "100") else '0';
ld_x  <= '1' when (escreve = '1' and endereco = "101") else '0';

-- cada registrador escreve na carga (ld) ou nos ciclos de calculo (En_regs)
en_x  <= ld_x  or En_regs;
en_y  <= ld_y  or En_regs;
en_k0 <= ld_k0 or En_regs;
en_k1 <= ld_k1 or En_regs;
en_k2 <= ld_k2 or En_regs;
en_k3 <= ld_k3 or En_regs;

-- ===================== muxes de carga e registradores =====================

MuxX:	Mux2p1 generic map (DATA_WIDTH => 32) port map (a => x4,  b => dado, sel => escreve, result => outMuxX);
MuxY:	Mux2p1 generic map (DATA_WIDTH => 32) port map (a => y4,  b => dado, sel => escreve, result => outMuxY);
MuxK0:	Mux2p1 generic map (DATA_WIDTH => 32) port map (a => k04, b => dado, sel => escreve, result => outMuxK0);
MuxK1:	Mux2p1 generic map (DATA_WIDTH => 32) port map (a => k14, b => dado, sel => escreve, result => outMuxK1);
MuxK2:	Mux2p1 generic map (DATA_WIDTH => 32) port map (a => k24, b => dado, sel => escreve, result => outMuxK2);
MuxK3:	Mux2p1 generic map (DATA_WIDTH => 32) port map (a => k34, b => dado, sel => escreve, result => outMuxK3);

RegX:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => en_x,  input => outMuxX,  output => outRegX);
RegY:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => en_y,  input => outMuxY,  output => outRegY);
RegK0:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => en_k0, input => outMuxK0, output => outRegK0);
RegK1:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => en_k1, input => outMuxK1, output => outRegK1);
RegK2:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => en_k2, input => outMuxK2, output => outRegK2);
RegK3:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => en_k3, input => outMuxK3, output => outRegK3);

-- ===================== quatro etapas em sequencia =====================

rod0 <= outCnt & "00";
rod1 <= outCnt & "01";
rod2 <= outCnt & "10";
rod3 <= outCnt & "11";

Etapa0:	Simon_Etapa
			port map (x_in => outRegX, y_in => outRegY, k0_in => outRegK0, k1_in => outRegK1, k2_in => outRegK2, k3_in => outRegK3,
					  rodada => rod0, x_out => x1, y_out => y1, k0_out => k01, k1_out => k11, k2_out => k21, k3_out => k31);

Etapa1:	Simon_Etapa
			port map (x_in => x1, y_in => y1, k0_in => k01, k1_in => k11, k2_in => k21, k3_in => k31,
					  rodada => rod1, x_out => x2, y_out => y2, k0_out => k02, k1_out => k12, k2_out => k22, k3_out => k32);

Etapa2:	Simon_Etapa
			port map (x_in => x2, y_in => y2, k0_in => k02, k1_in => k12, k2_in => k22, k3_in => k32,
					  rodada => rod2, x_out => x3, y_out => y3, k0_out => k03, k1_out => k13, k2_out => k23, k3_out => k33);

Etapa3:	Simon_Etapa
			port map (x_in => x3, y_in => y3, k0_in => k03, k1_in => k13, k2_in => k23, k3_in => k33,
					  rodada => rod3, x_out => x4, y_out => y4, k0_out => k04, k1_out => k14, k2_out => k24, k3_out => k34);

-- ===================== controle do numero de ciclos =====================

Cnt:	Contador
			generic map (DATA_WIDTH => 4)
			port map (clk => clk, clr => Clr_cnt, en => En_cnt, output => outCnt);

last <= '1' when outCnt = "1010" else		-- 10 = ultimo ciclo (rodadas 40 a 43)
		'0';

ciphertext <= outRegX & outRegY;

end rtl;
