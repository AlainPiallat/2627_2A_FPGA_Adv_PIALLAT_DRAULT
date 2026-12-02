library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity encodeur is
    generic (
        -- N est le nombre de valeurs du compteur (de 0 à N - 1), et non plus le nombre de bits de sortie.
        N : positive := 1024
    );
    port (
        -- Signaux de l'encodeur
        i_ch_a  : in std_logic;
        i_ch_b  : in std_logic;

        -- Signal de la clock
        i_clk   : in std_logic;
        i_en    : in std_logic;
        i_rst   : in std_logic;

        -- Signal de sortie
        o_int   : out natural range 0 to N - 1
    );
end entity encodeur;

architecture rtl of encodeur is
    signal r_current_a : std_logic;
    signal r_past_a  : std_logic;
    
    signal r_current_b : std_logic;
    signal r_past_b  : std_logic;
    
    signal r_int     : natural range 0 to N - 1 := 0;
begin
    b1_a : entity work.bascule_d
        port map(
            i_clk => i_clk,
            i_en => i_en,
            i_d => i_ch_a,
            i_rst => i_rst,
            o_q => r_current_a
        );
    
    b2_a : entity work.bascule_d
        port map(
            i_clk => i_clk,
            i_en => i_en,
            i_d => r_current_a,
            i_rst => i_rst,
            o_q => r_past_a
        );
    
    b1_b : entity work.bascule_d
        port map(
            i_clk => i_clk,
            i_en => i_en,
            i_d => i_ch_b,
            i_rst => i_rst,
            o_q => r_current_b
        );
    
    b2_b : entity work.bascule_d
        port map(
            i_clk => i_clk,
            i_en => i_en,
            i_d => r_current_b,
            i_rst => i_rst,
            o_q => r_past_b
        );

    process(i_clk, i_rst)
    begin
        if (i_rst = '1') then
            r_int <= 0;
        elsif (rising_edge(i_clk)) then
            if i_en = '1' then
                if (((i_ch_b XOR r_current_a) AND (r_current_a XOR r_past_a)) = '1') then
                    -- Incrémentation, avec rebouclage de N - 1 vers 0
                    if r_int = N - 1 then
                        r_int <= 0;
                    else
                        r_int <= r_int + 1;
                    end if;
                elsif (((i_ch_a XOR r_current_b) AND (r_current_b XOR r_past_b)) = '1') then
                    -- Décrémentation, avec rebouclage de 0 vers N - 1
                    if r_int = 0 then
                        r_int <= N - 1;
                    else
                        r_int <= r_int - 1;
                    end if;
                end if;
            end if;
        end if;
    end process;
	 
    o_int <= r_int;
end architecture rtl;