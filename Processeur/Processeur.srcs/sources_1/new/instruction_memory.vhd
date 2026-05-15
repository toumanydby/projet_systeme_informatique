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
    signal cells : memory_cell := (x"06010A00",x"06022A00",x"05050100", x"01030201",x"02020105", x"08010300", x"07040100", others => x"00000000");   
    
    -- AFC R1 10 ----> ADDR 0       R1 = 10
    -- AFC R2 42 ----> ADDR 1       R1 = 10, R2 = 42
    -- COP R5 R1 ----> ADDR 2       R1 = 10, R2 = 42, R5 = 10 
    -- ADD R3 R2 R1 -> ADDR 3       R1 = 10, R2 = 42, R3 = 52, R5 = 10
    -- MUL R2 R1 R5 -> ADDR 4       R1 = 10, R2 = 100, R3 = 52, R5 = 10
    -- STORE @1 R3 --> ADDR 5       R1 = 10, R2 = 100, R3 = 52, R5 = 10
    -- LOAD R4 @1 ---> ADDR 6       R1 = 10, R2 = 100, R3 = 52, R4 = 52, R5 = 10

begin
    process 
        begin
            wait until CLK'event and CLK = '1'; 
                OUTPUT <= cells(to_integer(unsigned(ADDR)));       
    end process;
end Behavioral;
