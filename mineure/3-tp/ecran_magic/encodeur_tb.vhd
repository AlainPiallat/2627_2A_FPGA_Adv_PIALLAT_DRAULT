library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity encodeur_tb is
end entity encodeur_tb;

architecture rtl of encodeur_tb is

    -- Valeur qui n'est pas une puissance de 2, pour tester les deux rebouclages
    constant N : positive := 7;

    signal tb_i_ch_a : std_logic;
    signal tb_i_ch_b : std_logic;

    signal tb_i_clk  : std_logic;
    signal tb_i_en   : std_logic;
    signal tb_i_rst  : std_logic;

    signal tb_o_int  : natural range 0 to N - 1;
    signal tb_o_int_expected : natural range 0 to N - 1;

    signal tb_fin : std_logic := '0';
begin
    
    clk_gen : process
    begin
        tb_i_clk <= '0';
        wait for 2 ns;
        tb_i_clk <= '1';
        wait for 2 ns;

        if (tb_fin = '1') then
            wait;
        end if;
    end process;
    
    uut: entity work.encodeur
        generic map (
            N => N
        )
        port map (
            i_ch_a => tb_i_ch_a,
            i_ch_b => tb_i_ch_b,
            i_clk  => tb_i_clk,
            i_en   => tb_i_en,
            i_rst  => tb_i_rst,
            o_int  => tb_o_int
        );

    process
    begin   
        tb_i_en <= '0';
        tb_i_rst <= '1';
        tb_i_ch_a <= '0';
        tb_i_ch_b <= '0';
        wait for 15 ns;
        tb_i_rst <= '0';
        tb_i_en <= '1';
        wait for 10 ns;

        -- Test de l'incrémentation
        for i in 0 to 3 loop
            tb_i_ch_a <= '1';
            wait for 10 ns;
            tb_i_ch_b <= '1';
            wait for 10 ns;
            tb_i_ch_a <= '0';
            wait for 10 ns;
            tb_i_ch_b <= '0';
            wait for 10 ns;
        end loop;

        -- Test de la décrémentation
        tb_i_ch_b <= '1';
        wait for 10 ns;
        tb_i_ch_a <= '1';
        wait for 10 ns;
        tb_i_ch_b <= '0';
        wait for 10 ns;
        tb_i_ch_a <= '0';
        wait for 10 ns;

        -- Test de l'enable
        tb_i_en <= '0';

        -- incrémentation
        tb_i_ch_a <= '1';
        wait for 10 ns;
        tb_i_ch_b <= '1';
        wait for 10 ns;
        -- décrémentation
        tb_i_ch_b <= '0';
        wait for 10 ns;
        tb_i_ch_a <= '0';
        wait for 10 ns;

        -- Test du reset
        tb_i_rst <= '1';
        wait for 10 ns;

        tb_fin <= '1';
        wait;
    end process;

    -- expected output generation
    process
    begin
        tb_o_int_expected <= 0;
        wait for 30 ns;
        for i in 0 to 3 loop
            tb_o_int_expected <= (2*i+1) mod N;
            wait for 20 ns;
            tb_o_int_expected <= (2*(i+1)) mod N;
            wait for 20 ns;
        end loop;

        tb_o_int_expected <= 0;
        wait for 20 ns;
        tb_o_int_expected <= N - 1; -- rebouclage de 0 vers N - 1
        wait for 20 ns;

        wait for 20 ns;
        wait for 15 ns;

        tb_o_int_expected <= 0;
        wait for 10 ns;

        wait;
    end process;
end architecture rtl;