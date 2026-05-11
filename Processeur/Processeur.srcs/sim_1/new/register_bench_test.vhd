----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/11/2026 10:11:21 PM
-- Design Name: 
-- Module Name: register_bench_test - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity register_bench_test is
--  Port ( );
end register_bench_test;

architecture Behavioral of register_bench_test is

    signal A, B, W: std_logic_vector(3 downto 0) := "0000";
    signal QA, QB, DATA : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal w_in, RST: std_logic := '0';
    signal CLK : std_logic := '1';

    constant clk_period : time := 10ns;
    
    component register_bench is
        Port ( A : in STD_LOGIC_VECTOR (3 downto 0);
           B : in STD_LOGIC_VECTOR (3 downto 0);
           W : in STD_LOGIC_VECTOR (3 downto 0);
           w_in : in STD_LOGIC;
           DATA : in STD_LOGIC_VECTOR (7 downto 0);
           RST : in STD_LOGIC;
           CLK : in STD_LOGIC;
           QA : out STD_LOGIC_VECTOR (7 downto 0);
           QB : out STD_LOGIC_VECTOR (7 downto 0)
        );
     end component;
           
begin
    register_bench_uut: register_bench port map (A => A, B=> B, W=> W, w_in => w_in, DATA => DATA, RST => RST, CLK => CLK, QA => QA, QB => QB);

    clock_sti : process
    begin
        CLK <= not(CLK);
        wait for clk_period / 2;
    end process;
    
    write_simu : process
    begin
        RST <= '1';
        W <= "0001";
        DATA <= "00000001";
        w_in <= '1';
        wait for clk_period;
        w_in <= '0';
        A <= "0000";
        B <= "0000";
        wait;
    end process;

end Behavioral;
