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
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity test_alu is
--  Port ( );
end test_alu;

architecture Behavioral of test_alu is
    constant tests: integer := 3;
    constant opcodes: integer := 7; 

    type std_logic_input_array is array (0 to (tests - 1)) of STD_LOGIC_VECTOR(7 downto 0);
    type std_logic_output_array is array (0 to (tests - 1), 0 to (opcodes - 1)) of STD_LOGIC_VECTOR(7 downto 0);
    type std_logic_flag_array is array (0 to (tests - 1), 0 to (opcodes - 1)) of STD_LOGIC_VECTOR(3 downto 0);
    
    constant a_operandes: std_logic_input_array := ("00000100", "00000110", "00001100");
    constant b_operandes: std_logic_input_array := ("00000010", "00000011", "11111110");
    constant result_operandes: std_logic_output_array := (
       ("00000110", "00000010", "00000000", "00000110", "00000110", "11111011", "00001000"),
       ("00001001", "00000011", "00000010", "00000111", "00000101", "11111001", "00010010"),
       ("00001010", "00001110", "00001100", "11111110", "11110010", "11110011", "11101000")
    );
    constant flag_operandes: std_logic_flag_array := (
        ("0000", "0000", "0010", "0000", "0000", "1000", "0000"),
        ("0000", "0000", "0000", "0000", "0000", "1000", "0000"),
        ("0001", "0000", "0000", "1000", "1000", "1000", "1100")
    );

    signal ctrl_alu: STD_LOGIC_VECTOR (2 downto 0);
    signal flags: STD_LOGIC_VECTOR (3 downto 0);
    signal a, b, result: STD_LOGIC_VECTOR (7 downto 0);
    
    component alu is 
        port(ctrl_alu : in STD_LOGIC_VECTOR (2 downto 0);
           a : in STD_LOGIC_VECTOR (7 downto 0);
           b : in STD_LOGIC_VECTOR (7 downto 0);
           result : out STD_LOGIC_VECTOR (7 downto 0);
           flags: out STD_LOGIC_VECTOR(3 downto 0));
    end component;

begin
    uut: alu port map(ctrl_alu => ctrl_alu, a => a, b => b, result => result, flags => flags);
    
    ctrl_alu_sti : process
        variable N: STD_LOGIC := '1';
    begin
        
        for test in 0 to (tests - 1) loop
            ctrl_alu <= "001"; wait for 10ns; -- add
            ctrl_alu <= "011"; wait for 10ns; -- sub
            ctrl_alu <= "010"; wait for 10ns; -- mul
            --ctrl_alu <= "000"; wait for 10ns; -- div
            ctrl_alu <= "101"; wait for 10ns; -- and
            ctrl_alu <= "100"; wait for 10ns; -- or
            ctrl_alu <= "110"; wait for 10ns; -- xor
            ctrl_alu <= "111"; wait for 10ns; -- not
            
        end loop;
        
        wait;
    end process ctrl_alu_sti;
    
    a_sti : process
    begin
        for test in 0 to (tests - 1) loop
            a <= a_operandes(test); wait for 70ns;
        end loop;
            
        wait;
    end process a_sti;
    
    
    b_sti : process
    begin
        for test in 0 to (tests - 1) loop
            b <= b_operandes(test); wait for 70ns;
        end loop;
        
        wait;
    end process b_sti;
    
    checking_sti : process
    begin
        wait for 5ns;
        
        for test in 0 to (tests - 1) loop
            for opcode in 0 to (opcodes - 1) loop
                assert result = result_operandes(test,opcode) report "[ALU] TEST FAILED, TEST = " 
                    & integer'image(test) 
                    & ", OPCODE = " & integer'image(opcode)
                    & ", A = " & integer'image(to_integer(unsigned(a_operandes(test)))) 
                    & ", B = " & integer'image(to_integer(unsigned(b_operandes(test)))) 
                    & ", EXPECTED = " & integer'image(to_integer(unsigned(result_operandes(test, opcode)))) 
                    & ", GOT = " & integer'image(to_integer(unsigned(result))) 
                    severity error;
                assert flags = flag_operandes(test,opcode) report "[ALU] TEST FAILED FLAGS, TEST = " 
                    & integer'image(test) 
                    & ", OPCODE = " & integer'image(opcode)
                    & ", A = " & integer'image(to_integer(unsigned(a_operandes(test)))) 
                    & ", B = " & integer'image(to_integer(unsigned(b_operandes(test)))) 
                    & ", EXPECTED = " & integer'image(to_integer(unsigned(flag_operandes(test, opcode)))) 
                    & ", GOT = " & integer'image(to_integer(unsigned(flags))) 
                    severity error; wait for 10ns;
            end loop;
        end loop;
        
        wait;
    end process checking_sti;

end Behavioral;