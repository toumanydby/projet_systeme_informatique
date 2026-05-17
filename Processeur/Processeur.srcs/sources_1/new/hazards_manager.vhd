----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/17/2026 05:25:56 PM
-- Design Name: 
-- Module Name: hazards_manager - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity hazards_manager is
    Port (
        op_li_di : in STD_LOGIC_VECTOR (7 downto 0);
        b_li_di  : in STD_LOGIC_VECTOR (3 downto 0);
        c_li_di  : in STD_LOGIC_VECTOR (3 downto 0);

        op_di_ex : in STD_LOGIC_VECTOR (7 downto 0);
        a_di_ex  : in STD_LOGIC_VECTOR (3 downto 0);

        hazard : out STD_LOGIC
    );
end hazards_manager;

architecture Behavioral of hazards_manager is
    begin

 hazard <= '1' when (
    -- instruction LI/DI qui lit un registre
    (op_li_di = x"01" or op_li_di = x"02" or op_li_di = x"03" or op_li_di = x"04" or op_li_di = x"05" or op_li_di = x"08")
    and
    (b_li_di = a_di_ex or c_li_di = a_di_ex)
    and
    -- instruction précédente qui écrit dasn un registre
    (op_di_ex >= x"01" and op_di_ex <= x"07"))
    else '0';
    
end Behavioral;