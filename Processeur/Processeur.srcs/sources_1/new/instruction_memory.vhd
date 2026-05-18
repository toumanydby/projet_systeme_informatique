----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/17/2026 01:05:51 PM
-- Design Name: 
-- Module Name: instruction_memory - Behavioral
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
use IEEE.NUMERIC_STD.ALL;


-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity instruction_memory is
    Port ( ADDR : in STD_LOGIC_VECTOR (7 downto 0);
           CLK : in STD_LOGIC;
           OUTPUT : out STD_LOGIC_VECTOR (31 downto 0));
end instruction_memory;

architecture Behavioral of instruction_memory is

    type memory_cell is array (0 to 255) of std_logic_vector (31 downto 0);
    signal cells : memory_cell := (
        x"06010A00", -- ADDR 0 : AFC R1, 10     -> R1 = 10 (LEDs : 10)
        x"06020500", -- ADDR 1 : AFC R2, 5      -> R2 = 5  (LEDs : 10)
        x"01010102", -- ADDR 2 : ADD R1, R1, R2 -> R1 = 15 (LEDs : 15) -> Changement !
        x"08500100", -- ADDR 3 : STORE @80, R1  -> Écrit 15 en mémoire (LEDs : 15)
        x"06010200", -- ADDR 4 : AFC R1, 2      -> R1 = 2  (LEDs : 2)  -> Changement !
        x"07015000", -- ADDR 5 : LOAD R1, @80    -> R1 = 15 (Lit la mémoire)
        x"01010102", -- ADDR 6 : ADD R1, R1, R2 -> R1 = 20 (LEDs : 20) -> Double gel + Changement !
        others => x"00000000");


begin

    OUTPUT <= cells(to_integer(unsigned(ADDR)));       

end Behavioral;
