library ieee;
use IEEE.std_logic_1164.all;

entity bascule_d is
    port (
        i_clk : in std_logic;
        i_en : in std_logic;
        i_d : in std_logic;
        i_rst : in std_logic;

        o_q : out std_logic
    );
end entity bascule_d;

architecture rtl of bascule_d is
    signal r_q : std_logic := '0';
begin
    process(i_clk, i_rst)
    begin
        if i_rst = '1' then
            r_q <= '0';
        else 
            if (rising_edge(i_clk)) then
                if i_en = '1' then
                    r_q <= i_d;
                end if;
            end if;
        end if;
    end process;

    o_q <= r_q;  
end architecture rtl;