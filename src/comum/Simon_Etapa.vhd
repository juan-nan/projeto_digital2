library ieee;
use ieee.std_logic_1164.all;

entity Simon_Etapa is
    port (
        x_in, y_in            : in std_logic_vector(31 downto 0);
        k0_in, k1_in, k2_in, k3_in : in std_logic_vector(31 downto 0);
        rodada                : in std_logic_vector(5 downto 0);
        x_out, y_out          : out std_logic_vector(31 downto 0);
        k0_out, k1_out, k2_out, k3_out : out std_logic_vector(31 downto 0)
    );
end entity;

architecture rtl of Simon_Etapa is
begin
    round_inst: entity work.Simon_Round
        port map (x_in => x_in, y_in => y_in, k_in => k0_in,
                  x_out => x_out, y_out => y_out);
    key_inst: entity work.Simon_KeyExp
        port map (k0 => k0_in, k1 => k1_in, k3 => k3_in,
                  round => rodada, new_k => k3_out);
    k0_out <= k1_in;
    k1_out <= k2_in;
    k2_out <= k3_in;
end rtl;
