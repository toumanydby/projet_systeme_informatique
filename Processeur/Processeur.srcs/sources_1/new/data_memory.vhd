----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/17/2026 12:54:02 PM
-- Design Name: 
-- Module Name: data_memory - Behavioral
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

entity data_memory is
    Port ( ADDR : in STD_LOGIC_VECTOR (7 downto 0);
           INPUT : in STD_LOGIC_VECTOR (7 downto 0);
           RW : in STD_LOGIC;
           RST : in STD_LOGIC;
           CLK : in STD_LOGIC;
           OUTPUT : out STD_LOGIC_VECTOR (7 downto 0));
end data_memory;

architecture Behavioral of data_memory is

    type memory_cell is array (0 to 255) of std_logic_vector (7 downto 0);
    signal cells : memory_cell := (
        0  => "00000001",
        1  => "00000010",
        2  => "00000100",
        3  => "00001000",
        4  => "00010000",
        others => (others => '0')
    );   
    signal out_reg : std_logic_vector(7 downto 0) := (others => '0');
    
begin    

    process 
        begin
            wait until CLK'event and CLK = '1';
                if RST = '1' then 
                    cells <= (others => (others => '0'));
                    out_reg <= (others => '0');
                elsif RW = '0' then -- ecriture
                    cells(to_integer(unsigned(ADDR))) <= INPUT;
                else -- ecriture
                    out_reg <= cells(to_integer(unsigned(ADDR)));
                end if;
        end process;
        
        OUTPUT <= out_reg;
end Behavioral;
