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
    signal ADDR, INPUT, OUTPUT : std_logic_vector (7 downto 0) := "00000000";
    signal RW, RST, CLK : STD_LOGIC := '0';
    constant clk_period: time := 10ns;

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
    CLK <= not(CLK);
    wait for clk_period / 2;     
end process;

stim_process : process
begin    

    RST <= '1';
    RW <= '0';
    INPUT <= "00111001";
    ADDR <= "00000100";
    wait for clk_period;
    RW <= '1';
    wait for clk_period;


    RST <= '0';
    wait for clk_period;
    RW <= '1';
    RST <= '1';
    wait;

end process;

end Behavioral;
