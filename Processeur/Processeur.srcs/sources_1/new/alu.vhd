----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/10/2026 02:21:50 PM
-- Design Name: 
-- Module Name: alu - Behavioral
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
use IEEE.STD_LOGIC_UNSIGNED.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity alu is
    Port ( ctrl_alu : in STD_LOGIC_VECTOR(2 downto 0);
           a : in STD_LOGIC_VECTOR(7 downto 0);
           b : in STD_LOGIC_VECTOR(7 downto 0);
           result : out STD_LOGIC_VECTOR(7 downto 0);
           -- N: Négative, O: Overflow, Z: Nulle, C: Addition Carry
           flags: out STD_LOGIC_VECTOR(3 downto 0));
end alu;

architecture behavioral of alu is
    signal tmp_a: STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    signal tmp_b: STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    
    signal tmp_result: STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
begin
    tmp_a(7 downto 0) <= a;
    tmp_b(7 downto 0) <= b;
    
    with ctrl_alu select
        tmp_result <= STD_LOGIC_VECTOR(UNSIGNED(tmp_a) + UNSIGNED(tmp_b)) when "001",
                  STD_LOGIC_VECTOR(UNSIGNED(tmp_a) - UNSIGNED(tmp_b)) when "011",
                  STD_LOGIC_VECTOR(UNSIGNED(a) * UNSIGNED(b)) when "010",
                  --STD_LOGIC_VECTOR(SIGNED(tmp_a) / SIGNED(tmp_b)) when "000",
                  tmp_a and tmp_b when "101",
                  tmp_a or tmp_b when "100",
                  tmp_a xor tmp_b when "110",
                  not tmp_a when "111",
                  (others => 'X') when others;
                  
    result <= tmp_result(7 downto 0);
    
    -- N
    with tmp_result(7) select
        flags(3) <= '1' when '1',
                    '0' when others;
           
    -- O
    flags(2) <= '1' when ctrl_alu = "010" and tmp_result(15 downto 8) /= "00000000"
                else '0';
    
    -- Z
    with tmp_result(7 downto 0) select
        flags(1) <= '1' when "00000000",
                    '0' when others;
                    
    -- C
    flags(0) <= '1' when ctrl_alu = "001" and tmp_result(8) = '1'
                else '0';
    
end behavioral;