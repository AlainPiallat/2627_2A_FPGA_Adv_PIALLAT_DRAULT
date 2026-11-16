library ieee;
use ieee.std_logic_1164.all;

entity chenillard is
    generic (
        N : positive := 8
    );
    port (
        i_clk : in std_logic;
        i_rst_n : in std_logic;
        o_led : out std_logic_vector(N downto 0)
    );
end entity chenillard;

architecture rtl of chenillard is
    signal r_led_enable : std_logic := '0';
    signal r_led : std_logic_vector(N downto 0) := (others => '0');
begin
    process(i_clk, i_rst_n)
        variable counter : natural range 0 to 5000000 := 0;
    begin
        if (i_rst_n = '0') then
            counter := 0;
            r_led_enable <= '0';
        elsif (rising_edge(i_clk)) then
            if (counter = 5000000) then
                counter := 0;
                r_led_enable <= '1';
            else
                counter := counter + 1;
                r_led_enable <= '0';
            end if;
        end if;
    end process;
	 
    process(i_clk, i_rst_n)
        variable counter : natural range 0 to N := 0;
    begin
        if (i_rst_n = '0') then
			counter := 0;
            r_led <= (others => '0');
        elsif (rising_edge(i_clk)) then
            if (r_led_enable = '1') then
                r_led(counter) <= not r_led(counter);

                if counter = N then
                    counter := 0;
                else
                    counter := counter + 1;
                end if;
            end if;
        end if;
    end process;
	 
    o_led <= r_led;
end architecture rtl;