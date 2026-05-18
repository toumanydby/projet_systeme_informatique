----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/10/2026 01:10:49 PM
-- Design Name: 
-- Module Name: register_bench - Behavioral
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

entity register_bench is
    Port ( A : in STD_LOGIC_VECTOR (3 downto 0);
           B : in STD_LOGIC_VECTOR (3 downto 0);
           W : in STD_LOGIC_VECTOR (3 downto 0);
           w_in : in STD_LOGIC;
           DATA : in STD_LOGIC_VECTOR (7 downto 0);
           RST : in STD_LOGIC;
           CLK : in STD_LOGIC;
           QA : out STD_LOGIC_VECTOR (7 downto 0);
           QB : out STD_LOGIC_VECTOR (7 downto 0);
           R1_out : out STD_LOGIC_VECTOR (7 downto 0));
           
end register_bench;


architecture Behavioral of register_bench is

    type register_array is array (0 to 15) of std_logic_vector (7 downto 0);
    signal registers : register_array := (others => (others => '0'));
    
begin
    
    QA <= DATA when (W = A and w_in = '1')
        else registers(to_integer(unsigned(A)));
        
    QB <= DATA when (W = B and w_in = '1')
        else registers(to_integer(unsigned(B)));
    
    R1_out <= DATA when (W = x"1" and w_in = '1') else registers(1);
    
    process 
        begin
            wait until CLK'event and CLK = '1';
                if RST = '0' then 
                    registers <= (others => (others => '0'));
                elsif w_in = '1' then 
                    registers(to_integer(unsigned(W))) <= DATA;
                end if;
        end process;
end Behavioral;
