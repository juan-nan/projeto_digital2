-- SIMON-64/128 - arquitetura pipeline
-- As 44 rodadas sao instanciadas lado a lado (44 Simon_Etapa) com registradores
-- entre elas: cada estagio guarda x, y e a janela da chave (k0..k3) da sua
-- rodada, mais um bit de "dado valido". Um bloco novo pode entrar a cada ciclo.
--
-- Chave: gravada antes pelo barramento (escreve = '1', palavra em dado,
--   endereco 000 -> k0, 001 -> k1, 010 -> k2, 011 -> k3). A chave entra no
--   pipeline junto com cada bloco, entao ela pode ser trocada entre blocos.
-- Plaintext: entra inteiro (64 bits) junto com entrada_valida = '1'.
-- Resultado: sai 44 ciclos depois, com saida_valida = '1'.
-- Nao tem parte de controle (FSM): o bit de valido anda junto com o dado.
-- Pinos: 168 (o dispositivo EP3C25F324C6 tem 215 pinos de I/O de usuario).

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Simon_Pipeline is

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

end entity;

architecture rtl of Simon_Pipeline is

-- posicao i = registradores na entrada da etapa i (posicao 44 = saida)
type vetor32 is array (0 to 44) of std_logic_vector(31 downto 0);
type vetor6  is array (0 to 43) of std_logic_vector(5 downto 0);

-- saidas dos registradores de cada estagio
signal x, y, k0, k1, k2, k3 : vetor32;
-- saidas combinacionais de cada etapa (entrada do proximo registrador)
signal xc, yc, k0c, k1c, k2c, k3c : vetor32;
signal valido : std_logic_vector(44 downto 0);
signal rod : vetor6;
signal ld_k0, ld_k1, ld_k2, ld_k3 : std_logic;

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


component RegBit is

	port
	(
		clk		: in std_logic;
		reset	: in std_logic;
		input	: in std_logic;
		output	: out std_logic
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

-- ===================== decodificador da carga da chave =====================

ld_k0 <= '1' when (escreve = '1' and endereco = "000") else '0';
ld_k1 <= '1' when (escreve = '1' and endereco = "001") else '0';
ld_k2 <= '1' when (escreve = '1' and endereco = "010") else '0';
ld_k3 <= '1' when (escreve = '1' and endereco = "011") else '0';

RegK0:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => ld_k0, input => dado, output => k0(0));
RegK1:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => ld_k1, input => dado, output => k1(0));
RegK2:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => ld_k2, input => dado, output => k2(0));
RegK3:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => ld_k3, input => dado, output => k3(0));

-- o plaintext e o bit de valido entram direto na primeira etapa
x(0)      <= plaintext(63 downto 32);
y(0)      <= plaintext(31 downto 0);
valido(0) <= entrada_valida;

-- ===================== 44 estagios: etapa + registradores =====================
-- RegEX, RegEY, RegEK0..RegEK3 e RegEV = registradores do estagio

Estagios: for i in 0 to 43 generate

	rod(i) <= std_logic_vector(to_unsigned(i, 6));

	Etapa:	Simon_Etapa
				port map (x_in => x(i), y_in => y(i), k0_in => k0(i), k1_in => k1(i), k2_in => k2(i), k3_in => k3(i),
						  rodada => rod(i),
						  x_out => xc(i+1), y_out => yc(i+1), k0_out => k0c(i+1), k1_out => k1c(i+1), k2_out => k2c(i+1), k3_out => k3c(i+1));

	RegEX:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => '1', input => xc(i+1),  output => x(i+1));
	RegEY:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => '1', input => yc(i+1),  output => y(i+1));
	RegEK0:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => '1', input => k0c(i+1), output => k0(i+1));
	RegEK1:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => '1', input => k1c(i+1), output => k1(i+1));
	RegEK2:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => '1', input => k2c(i+1), output => k2(i+1));
	RegEK3:	Reg generic map (DATA_WIDTH => 32) port map (clk => clk, enable => '1', input => k3c(i+1), output => k3(i+1));

	RegEV:	RegBit port map (clk => clk, reset => reset, input => valido(i), output => valido(i+1));

end generate;

ciphertext   <= x(44) & y(44);
saida_valida <= valido(44);

end rtl;
