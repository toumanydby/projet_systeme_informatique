----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/17/2026 02:22:02 PM
-- Design Name: 
-- Module Name: data_memory_test - Behavioral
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

entity data_memory_test is
--  Port ( );
end data_memory_test;

architecture Behavioral of data_memory_test is

COMPONENT data_memory
Port ( ADDR : in STD_LOGIC_VECTOR (7 downto 0);
           INPUT : in STD_LOGIC_VECTOR (7 downto 0);
           RW : in STD_LOGIC;
           RST : in STD_LOGIC;
           CLK : in STD_LOGIC;
           OUTPUT : out STD_LOGIC_VECTOR (7 downto 0)
);
END COMPONENT;

-- Inputs
signal ADDR : std_logic_vector (7 downto 0);
signal INPUT: std_logic_vector (7 downto 0);
signal RW : STD_LOGIC;
signal RST: STD_LOGIC;
signal CLK: STD_LOGIC;

-- Outputs
signal OUTPUT : std_logic_vector (7 downto 0);


begin

data_memory_uut : data_memory PORT MAP(
    ADDR => ADDR,
    INPUT => INPUT,
    RW => RW,
    RST => RST,
    CLK => CLK,
    OUTPUT => OUTPUT
);

Clock_process : process
begin
    while now < 200ns loop 
        CLK <= '0';
        wait for 5ns;
        CLK <= '1';
        wait for 5ns;
    end loop;
    wait;
    
end process;

stim_process : process
begin    

    RST <= '1';
    wait for 10ns;
    RST <= '0';
    wait for 10ns;

    --lecture 
    RW <= '1';
    ADDR <= "00000011"; -- 3 
    
    wait for 10ns;
    
    wait;

end process;

end Behavioral;
