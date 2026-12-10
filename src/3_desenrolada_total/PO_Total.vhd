-- Parte Operativa (PO) do SIMON-64/128 - arquitetura totalmente desenrolada
-- As 44 rodadas sao instanciadas lado a lado (44 Simon_Etapa ligadas em
-- sequencia), sem registradores entre elas. Ha registradores so na entrada
-- (x, y, k0..k3, gravados pelo barramento) e na saida (RegC).
--
-- Carga (antes do start): escreve = '1' grava a palavra de 32 bits de dado
--   no registrador indicado por endereco:
--   000 -> K0, 001 -> K1, 010 -> K2, 011 -> K3, 100 -> Y, 101 -> X
-- En_out : RegC guarda o resultado da cadeia de 44 rodadas

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity PO_Total is

	port
	(
		clk			: in std_logic;
		escreve		: in std_logic;
		endereco	: in std_logic_vector(2 downto 0);
		dado		: in std_logic_vector(31 downto 0);
		En_out		: in std_logic;
		ciphertext	: out std_logic_vector(63 downto 0)
	);

end entity;

architecture rtl of PO_Total is

-- posicao i da cadeia = entrada da etapa i (posicao 44 = saida da ultima)
type vetor32 is array (0 to 44) of std_logic_vector(31 downto 0);
type vetor6  is array (0 to 43) of std_logic_vector(5 downto 0);

signal x, y, k0, k1, k2, k3 : vetor32;
signal rod : vetor6;
signal saida, outRegC : std_logic_vector(63 downto 0);
signal ld_k0, ld_k1, ld_k2, ld_k3, ld_x, ld_y : std_logic;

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

-- ===================== registradores de entrada =====================

RegX:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => ld_x,  input => dado, output => x(0));
RegY:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => ld_y,  input => dado, output => y(0));
RegK0:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => ld_k0, input => dado, output => k0(0));
RegK1:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => ld_k1, input => dado, output => k1(0));
RegK2:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => ld_k2, input => dado, output => k2(0));
RegK3:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => ld_k3, input => dado, output => k3(0));

-- ===================== 44 etapas em sequencia (sem registradores) =====================

Rodadas: for i in 0 to 43 generate

	rod(i) <= std_logic_vector(to_unsigned(i, 6));

	Etapa:	Simon_Etapa
				port map (x_in => x(i), y_in => y(i), k0_in => k0(i), k1_in => k1(i), k2_in => k2(i), k3_in => k3(i),
						  rodada => rod(i),
						  x_out => x(i+1), y_out => y(i+1), k0_out => k0(i+1), k1_out => k1(i+1), k2_out => k2(i+1), k3_out => k3(i+1));

end generate;

-- ===================== registrador de saida =====================

saida <= x(44) & y(44);

RegC:	Reg generic map (DATA_WIDTH => 64) port map (clk => clk, enable => En_out, input => saida, output => outRegC);

ciphertext <= outRegC;

end rtl;
