library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity enabler is
    port (
        i_clk : in std_logic;
        i_rst_n : in std_logic;

        o_en  : out std_logic
    );
end entity enabler;

architecture rtl of enabler is
    signal r_en : std_logic := '0';
begin
    
    process(i_clk, i_rst_n)
        variable counter : natural range 0 to 50000 := 0;
    begin
        if (i_rst_n = '0') then
            counter := 0;
            r_en <= '0';
        elsif (rising_edge(i_clk)) then
            if (counter = 50000) then
                counter := 0;
                r_en <= '1';
            else
                if (counter = 0) then
                    r_en <= '0';
                end if;
                counter := counter + 1;
            end if;
        end if;
    end process;

    o_en <= r_en;
end architecture rtl;