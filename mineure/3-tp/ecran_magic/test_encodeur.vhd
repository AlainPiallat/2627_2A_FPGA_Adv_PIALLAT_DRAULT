library IEEE;
use IEEE.std_logic_1164.all;

entity test_encodeur is
    generic (
        N : positive := 10
    );
    port (
        i_left_ch_a  : in std_logic;
        i_left_ch_b  : in std_logic;

        i_clk_50   : in std_logic;
        i_rst_n : in std_logic;

        o_leds   : out std_logic_vector(N-1 downto 0)
    );
end entity test_encodeur;

architecture rtl of test_encodeur is
    signal r_int : std_logic_vector(N-1 downto 0);
    signal r_en  : std_logic;
begin
    encodeur_gauche : entity work.encodeur
        generic map(
            N => N
        )
        port map(
            i_ch_a => i_left_ch_a,
            i_ch_b => i_left_ch_b,

            i_clk => i_clk_50,
            i_en => r_en,
            i_rst => not i_rst_n,

            o_int => r_int
        );
    
    enabler : entity work.enabler
        port map(
            i_clk => i_clk_50,
            i_rst_n => i_rst_n,
            
			o_en => r_en
        );
    
    o_leds <= r_int;
end architecture rtl;