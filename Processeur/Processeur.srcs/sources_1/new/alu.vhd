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
use IEEE.std_logic_arith.ALL;



-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity alu is
    Port ( A : in STD_LOGIC_VECTOR (7 downto 0);
           B : in STD_LOGIC_VECTOR (7 downto 0);
           Ctrl_Alu : in STD_LOGIC_VECTOR (2 downto 0);
           N : out STD_LOGIC;
           O : out STD_LOGIC;
           Z : out STD_LOGIC;
           C : out STD_LOGIC;
           S : out STD_LOGIC_VECTOR (7 downto 0));
end alu;

 architecture Behavioral of alu is
    signal tmp_a : std_logic_vector (15 downto 0) := (others => '0');
    signal tmp_b : std_logic_vector (15 downto 0) := (others => '0');
    signal tmp_res : std_logic_vector (15 downto 0) := (others => '0');


begin
    tmp_a( 7 downto 0 ) <= A;
    tmp_b( 7 downto 0 ) <= B;
    
    
    with Ctrl_Alu select
        tmp_res <=  std_logic_vector((unsigned(tmp_a) + (unsigned(tmp_b)))) when "001",
                    std_logic_vector((unsigned(tmp_a)) - (unsigned(tmp_b))) when "011", 
                    std_logic_vector((unsigned(A)) * (unsigned(B)) when "010",
                    A or B when "100",
                    A and B when "101",
                    A xor B when "110",
                    not A when "111",
                    (others <= '0') when others;
    
    S <= tmp_res(7 downto 0);
    
    N <= '1' when tmp_res(7) = '1' 
        else '0';
    
    O <= '0' when (tmp_res(15 downto 8) = "00000000"  and Ctrl_Alu = "010") 
        else '1';

    Z <= '1' when tmp_res(7 downto 0) = "00000000" 
        else '0';

    C <= '1' when tmp_res(8) = '1' 
        else '0';
        
end Behavioral;
