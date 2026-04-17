----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/17/2026 01:13:56 PM
-- Design Name: 
-- Module Name: test_alu - Behavioral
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

-- Uncomment the following library declarati-- T1 < T2 et T3 < T4on if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity test_alu is
end test_alu;

architecture Behavioral of test_alu is

COMPONENT alu
PORT(
     A : IN STD_LOGIC_VECTOR (7 downto 0);
     B : IN STD_LOGIC_VECTOR (7 downto 0);
     Ctrl_Alu : IN STD_LOGIC_VECTOR (2 downto 0);
     N : OUT STD_LOGIC;
     O : OUT STD_LOGIC;
     Z : OUT STD_LOGIC;
     C : OUT STD_LOGIC;
     S : OUT STD_LOGIC_VECTOR (7 downto 0)
);
END COMPONENT;

-- Inputs

signal sig_A : std_logic_vector (7 downto 0) := "00000011";
signal sig_B : std_logic_vector (7 downto 0) := "00000100";
signal sig_Ctrl : std_logic_vector (2 downto 0) := "000";

-- Outputs

signal sig_N : std_logic;
signal sig_O : std_logic;
signal sig_Z : std_logic;
signal sig_C : std_logic;
signal sig_S : std_logic_vector (7 downto 0);


begin

alu_uut : alu PORT MAP(
    A => sig_A,
    B => sig_B,
    Ctrl_Alu => sig_Ctrl,
    N => sig_N,
    O => sig_O,
    Z => sig_Z,
    C => sig_C,
    S => sig_S
);

Clock_process : process
begin

    sig_Ctrl <= "001";
    sig_A <= "11111011";
    sig_B <= "00010011";
    
    wait for 100ns;
    sig_Ctrl <= "011";
    sig_A <= "00010011";
    sig_B <= "11111011";
    
    wait for 100ns;
    sig_Ctrl <= "010";
    sig_A <= "00000100";
    sig_B <= "00000011";
    
    wait for 100ns;
    sig_Ctrl <= "100";
    sig_A <= "00000101";
    sig_B <= "00100011";
    
    wait for 100ns;
    sig_Ctrl <= "101";
    sig_A <= "00000101";
    sig_B <= "00100011";
    
    wait for 100ns;
    sig_Ctrl <= "110";
    sig_A <= "00000101";
    sig_B <= "00100011";
    
    wait for 100ns;
    sig_Ctrl <= "111";
    sig_A <= "00000101";
    
    wait;
    end process;
     
end Behavioral;
