library ieee;
use ieee.std_logic_1164.all;

entity tuto_fpga is
    generic (
        N : positive := 7
    );
    port (
        pushl : in std_logic;
        led0 : out std_logic;
		  
        i_clk : in std_logic;
        i_rst_n : in std_logic;
        o_led : out std_logic_vector(N downto 0)
    );
end entity tuto_fpga;

architecture rtl of tuto_fpga is
begin
    led0 <= not pushl;
	 
	 
	led : entity work.chenillard
		generic map (
			N => N
		)
		port map(
			  i_clk => i_clk,
			  i_rst_n => i_rst_n,
			  o_led => o_led
			 );
end architecture rtl;
