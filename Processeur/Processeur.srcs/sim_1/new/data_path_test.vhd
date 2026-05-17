----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/11/2026 02:26:18 PM
-- Design Name: 
-- Module Name: instruction_memory_test - Behavioral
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

entity data_path_test is

end data_path_test;

architecture Behavioral of data_path_test is
 component data_path
    PORT (
        RST : in std_logic;
        CLK : in std_logic;
        QA : out std_logic_vector(7 downto 0);
        QB : out std_logic_vector(7 downto 0)
    );
 end component;
 
 -- Inputs
 signal RST : STD_LOGIC := '0';
 signal CLK : STD_LOGIC := '1';
 signal QA, QB : std_logic_vector(7 downto 0) := x"00";
 constant clk_period: time := 10ns;

begin
    
    RST <= '1' after 10ns;
    
    data_path_uut : data_path PORT MAP(
        RST => RST,
        CLK => CLK,
        QA => QA,
        QB => QB
    );
    
    Clock_process : process
    begin
        CLK <= not(CLK);
        wait for clk_period / 2;     
    end process;
    
end Behavioral;


