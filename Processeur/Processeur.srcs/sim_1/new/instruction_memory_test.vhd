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

entity instruction_memory_test is

end instruction_memory_test;

architecture Behavioral of instruction_memory_test is
 component instruction_memory
 PORT (
     ADDR : in STD_LOGIC_VECTOR (7 downto 0);
     CLK : in STD_LOGIC;
     OUTPUT: out STD_LOGIC_VECTOR (31 downto 0)
 );
 end component;
 
 -- Inputs
 signal ADDR : std_logic_vector (7 downto 0) := "00000000";
 signal OUTPUT : STD_LOGIC_VECTOR (31 downto 0) := (others => '0');
 signal CLK : STD_LOGIC := '0';
 constant clk_period: time := 10ns;

begin


instruction_memory_uut : instruction_memory PORT MAP(
    ADDR => ADDR,
    CLK => CLK,
    OUTPUT => OUTPUT
);

Clock_process : process
begin
    CLK <= not(CLK);
    wait for clk_period / 2;     
end process;

stim_process : process
begin    

    ADDR <= "00000011";
    wait for clk_period;


end process;


end Behavioral;
