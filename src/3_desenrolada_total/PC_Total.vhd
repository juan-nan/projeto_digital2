-- Parte de Controle (PC) do SIMON-64/128 - arquitetura totalmente desenrolada
-- FSM de Moore
--
-- S_IDLE : espera start = '1' (chave e plaintext ja foram gravados)
-- S_CALC : a cadeia de 44 rodadas calcula em um ciclo; RegC guarda o resultado
-- S_DONE : done = '1' por um ciclo (ciphertext valido) e volta para S_IDLE

library ieee;
use ieee.std_logic_1164.all;

entity PC_Total is

	port
	(
		clk			: in std_logic;
		reset		: in std_logic;
		start		: in std_logic;
		En_out		: out std_logic;
		done		: out std_logic
	);

end entity;

architecture BEHAVIOR of PC_Total is

	type type_state is (S_IDLE, S_CALC, S_DONE);

	signal state: type_state;

begin

	-- transicoes de estado
	process (clk, reset)
	begin
		if (reset = '1') then
			state <= S_IDLE;
		elsif (rising_edge(clk)) then
			case state is
				when S_IDLE =>
					if (start = '1') then
						state <= S_CALC;
					else
						state <= S_IDLE;
					end if;
				when S_CALC =>
					state <= S_DONE;
				when S_DONE =>
					state <= S_IDLE;
			end case;
		end if;
	end process;

	-- saidas da PC (dependem apenas do estado atual - Moore)
	process (state)
	begin
		case state is
			when S_IDLE =>
				En_out    <= '0';
				done      <= '0';
			when S_CALC =>
				En_out    <= '1';
				done      <= '0';
			when S_DONE =>
				En_out    <= '0';
				done      <= '1';
		end case;
	end process;

end BEHAVIOR;
