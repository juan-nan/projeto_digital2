-- Parte de Controle (PC) do SIMON-64/128 - FSM de Moore
--
-- S_IDLE  : espera start = '1'
-- S_LOAD  : carrega plaintext e key nos registradores e zera o contador
-- S_ROUND : executa uma rodada por ciclo (44 ciclos); sai quando last = '1'
-- S_DONE  : done = '1' por um ciclo (ciphertext valido) e volta para S_IDLE

library ieee;
use ieee.std_logic_1164.all;

entity PC_Simon is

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

end entity;

architecture BEHAVIOR of PC_Simon is

	type type_state is (S_IDLE, S_LOAD, S_ROUND, S_DONE);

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
						state <= S_LOAD;
					else
						state <= S_IDLE;
					end if;
				when S_LOAD =>
					state <= S_ROUND;
				when S_ROUND =>
					if (last = '1') then
						state <= S_DONE;
					else
						state <= S_ROUND;
					end if;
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
				Ctrl_load <= '0';
				En_regs   <= '0';
				Clr_cnt   <= '0';
				En_cnt    <= '0';
				done      <= '0';
			when S_LOAD =>
				Ctrl_load <= '1';
				En_regs   <= '1';
				Clr_cnt   <= '1';
				En_cnt    <= '0';
				done      <= '0';
			when S_ROUND =>
				Ctrl_load <= '0';
				En_regs   <= '1';
				Clr_cnt   <= '0';
				En_cnt    <= '1';
				done      <= '0';
			when S_DONE =>
				Ctrl_load <= '0';
				En_regs   <= '0';
				Clr_cnt   <= '0';
				En_cnt    <= '0';
				done      <= '1';
		end case;
	end process;

end BEHAVIOR;
