library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity test_encodeur is
    generic (
        -- Nombre de valeurs du compteur, 1024 au maximum pour tenir sur les 10 LEDs
        N : positive range 1 to 1024 := 720
    );
    port (
        i_left_ch_a  : in std_logic;
        i_left_ch_b  : in std_logic;

        i_clk_50   : in std_logic;
        i_rst_n : in std_logic;

        o_leds   : out std_logic_vector(9 downto 0)
    );
end entity test_encodeur;

architecture rtl of test_encodeur is
    signal r_int : natural range 0 to N - 1;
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
    
    o_leds <= std_logic_vector(to_unsigned(r_int, o_leds'length));
end architecture rtl;