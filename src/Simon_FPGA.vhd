-- Top-level para sintese no FPGA (EP3C25F324C6)
--
-- O nucleo Simon tem 260 portas e o dispositivo tem 215 pinos de I/O de usuario.
-- Este top carrega key e plaintext em palavras de 32 bits e le o
-- ciphertext em duas metades, ficando com 73 pinos.
--
-- Carga (we = '1' na borda de subida do clk):
--   addr = 000 -> k0  (key 31..0)      addr = 100 -> y (plaintext 31..0)
--   addr = 001 -> k1  (key 63..32)     addr = 101 -> x (plaintext 63..32)
--   addr = 010 -> k2  (key 95..64)
--   addr = 011 -> k3  (key 127..96)
-- Leitura: out_sel = '0' -> ciphertext(31..0) ; out_sel = '1' -> ciphertext(63..32)

library ieee;
use ieee.std_logic_1164.all;

entity Simon_FPGA is

	port
	(
		clk			: in std_logic;
		reset		: in std_logic;
		start		: in std_logic;
		we			: in std_logic;
		addr		: in std_logic_vector(2 downto 0);
		data_in		: in std_logic_vector(31 downto 0);
		out_sel		: in std_logic;
		data_out	: out std_logic_vector(31 downto 0);
		done		: out std_logic
	);

end entity;

architecture rtl of Simon_FPGA is

signal en_k0, en_k1, en_k2, en_k3, en_y, en_x : std_logic;
signal outRegK0, outRegK1, outRegK2, outRegK3, outRegY, outRegX : std_logic_vector(31 downto 0);
signal key        : std_logic_vector(127 downto 0);
signal plaintext  : std_logic_vector(63 downto 0);
signal ciphertext : std_logic_vector(63 downto 0);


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


component Simon is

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

end component;


begin

-- decodificador de endereco (enables dos registradores de entrada)
en_k0 <= '1' when (we = '1' and addr = "000") else '0';
en_k1 <= '1' when (we = '1' and addr = "001") else '0';
en_k2 <= '1' when (we = '1' and addr = "010") else '0';
en_k3 <= '1' when (we = '1' and addr = "011") else '0';
en_y  <= '1' when (we = '1' and addr = "100") else '0';
en_x  <= '1' when (we = '1' and addr = "101") else '0';

RegInK0:	Reg
				generic map (DATA_WIDTH => 32)
				port map (clk => clk, enable => en_k0, input => data_in, output => outRegK0);

RegInK1:	Reg
				generic map (DATA_WIDTH => 32)
				port map (clk => clk, enable => en_k1, input => data_in, output => outRegK1);

RegInK2:	Reg
				generic map (DATA_WIDTH => 32)
				port map (clk => clk, enable => en_k2, input => data_in, output => outRegK2);

RegInK3:	Reg
				generic map (DATA_WIDTH => 32)
				port map (clk => clk, enable => en_k3, input => data_in, output => outRegK3);

RegInY:		Reg
				generic map (DATA_WIDTH => 32)
				port map (clk => clk, enable => en_y, input => data_in, output => outRegY);

RegInX:		Reg
				generic map (DATA_WIDTH => 32)
				port map (clk => clk, enable => en_x, input => data_in, output => outRegX);

key       <= outRegK3 & outRegK2 & outRegK1 & outRegK0;
plaintext <= outRegX & outRegY;

Core:		Simon
				port map (clk => clk, reset => reset, start => start, plaintext => plaintext,
						  key => key, ciphertext => ciphertext, done => done);

MuxOut:		Mux2p1
				generic map (DATA_WIDTH => 32)
				port map (a => ciphertext(31 downto 0), b => ciphertext(63 downto 32), sel => out_sel, result => data_out);

end rtl;
