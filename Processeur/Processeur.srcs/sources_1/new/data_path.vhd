----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/12/2026 01:10:24 PM
-- Design Name: 
-- Module Name: data_path - Behavioral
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

entity data_path is
    Port ( RST : in std_logic;
           CLK : in std_logic;
           QA : out std_logic_vector(7 downto 0);
           QB : out std_logic_vector(7 downto 0);
           R1 : out std_logic_vector(7 downto 0));
end data_path;

architecture Behavioral of data_path is
    -- Instruction AFC
    signal addr : std_logic_vector(7 downto 0) := x"00";
    signal output: std_logic_vector (31 downto 0); 
    signal a, b : std_logic_vector(7 downto 0) := x"00";
    signal a_li_di , op_li_di , b_li_di , c_li_di : std_logic_vector(7 downto 0); --signaux etage LI/DI
    signal a_di_ex , op_di_ex , b_di_ex , c_di_ex : std_logic_vector(7 downto 0); --signaux etage DI/EX
    signal a_ex_mem , op_ex_mem , b_ex_mem : std_logic_vector(7 downto 0); --signaux etage EX/Mem
    signal a_mem_re , op_mem_re , b_mem_re : std_logic_vector(7 downto 0); --signaux etage Mem/RE
    signal lc_mem_re : std_logic;
    
    --Signaux sorties des composants 
    signal QA_out, QB_out : std_logic_vector(7 downto 0); --register bench
    signal S_out : std_logic_vector(7 downto 0);
    signal Ctrl_Alu_aux : std_logic_vector(2 downto 0);
    signal Data_out : std_logic_vector(7 downto 0);
    signal RW_aux : std_logic;
    
    --Signaux sorties MUX
    signal mux_bench_di, mux_alu_ex, mux_mem_data, mux_data_re: std_logic_vector(7 downto 0);
    signal mux_c_di : std_logic_vector(7 downto 0);

    signal hazard_detected : std_logic;
    
    component instruction_memory
        PORT (
         ADDR : in STD_LOGIC_VECTOR (7 downto 0);
         CLK : in STD_LOGIC;
         OUTPUT: out STD_LOGIC_VECTOR (31 downto 0)
        );
    end component;
    
    component hazards_manager
        Port (
            op_li_di : in STD_LOGIC_VECTOR (7 downto 0);
            b_li_di  : in STD_LOGIC_VECTOR (3 downto 0);
            c_li_di  : in STD_LOGIC_VECTOR (3 downto 0);
    
            op_di_ex : in STD_LOGIC_VECTOR (7 downto 0);
            a_di_ex  : in STD_LOGIC_VECTOR (3 downto 0);
            
            op_ex_mem : in STD_LOGIC_VECTOR (7 downto 0);
            a_ex_mem : in STD_LOGIC_VECTOR (3 downto 0);
    
            hazard : out STD_LOGIC
        );
    end component ;

    component alu
        port(
         A : IN STD_LOGIC_VECTOR (7 downto 0);
         B : IN STD_LOGIC_VECTOR (7 downto 0);
         ctrl_alu : IN STD_LOGIC_VECTOR (2 downto 0);
         result : out STD_LOGIC_VECTOR(7 downto 0);
         -- N: Négative, O: Overflow, Z: Nul, C: Addition Carry
         flags: out STD_LOGIC_VECTOR(3 downto 0)
    );
    end component;
    
    component register_bench is
        Port ( 
           A : in STD_LOGIC_VECTOR (3 downto 0);
           B : in STD_LOGIC_VECTOR (3 downto 0);
           W : in STD_LOGIC_VECTOR (3 downto 0);
           w_in : in STD_LOGIC;
           DATA : in STD_LOGIC_VECTOR (7 downto 0);
           RST : in STD_LOGIC;
           CLK : in STD_LOGIC;
           QA : out STD_LOGIC_VECTOR (7 downto 0);
           QB : out STD_LOGIC_VECTOR (7 downto 0);
           R1_out : out STD_LOGIC_VECTOR (7 downto 0)
        );
     end component;   
     
    component data_memory
        Port ( 
            ADDR : in STD_LOGIC_VECTOR (7 downto 0);
            INPUT : in STD_LOGIC_VECTOR (7 downto 0);
            RW : in STD_LOGIC;
            RST : in STD_LOGIC;
            CLK : in STD_LOGIC;
            OUTPUT : out STD_LOGIC_VECTOR (7 downto 0)
    );
    end component; 
    
    
begin
    
    process_counter: process(CLK, RST)
    begin 
        if RST = '0' then
            addr <= (others => '0');
        elsif rising_edge(CLK) then
            if hazard_detected = '0' then
                addr <= std_logic_vector(unsigned(addr) + 1);
            end if;
        end if;
    end process;
    
    --Config signal auxiliaire ALU
    Ctrl_Alu_aux <= "001" when op_di_ex = x"01" else -- ADD
                "011" when op_di_ex = x"03" else -- SOU
                "010" when op_di_ex = x"02" else -- MUL
                "000" when op_di_ex = x"04" else -- DIV
                "111";
    
    process(CLK, RST)
    begin
    if RST='0' then
        op_li_di    <= (others => '0');
        a_li_di     <= (others => '0');
        b_li_di     <= (others => '0');
        c_li_di     <= (others => '0');
        op_di_ex    <= (others => '0');
        a_di_ex     <= (others => '0');
        b_di_ex     <= (others => '0');
        c_di_ex     <= (others => '0');
        op_ex_mem   <= (others => '0');
        a_ex_mem    <= (others => '0');
        b_ex_mem    <= (others => '0');
        op_mem_re   <= (others => '0');
        a_mem_re    <= (others => '0');
        b_mem_re    <= (others => '0');

    elsif rising_edge(CLK) then
    
        
        if hazard_detected = '0' then
            -- LI/DI
            op_li_di <= output(31 downto 24);
            a_li_di  <= output(23 downto 16);
            b_li_di  <= output(15 downto 8);
            c_li_di  <= output(7 downto 0);
            
            -- DI/EX
            op_di_ex <= op_li_di;
            a_di_ex  <= a_li_di;
            b_di_ex  <= mux_bench_di;
            c_di_ex  <= mux_c_di;
        
        else
            -- FREEZE LI/DI
            op_li_di <= op_li_di;
            a_li_di  <= a_li_di;
            b_li_di  <= b_li_di;
            c_li_di  <= c_li_di;
    
            -- INJECTION NOP dans DI/EX
            op_di_ex <= x"00";
            a_di_ex  <= x"00";
            b_di_ex  <= x"00";
            c_di_ex  <= x"00";
        end if;


        -- EX/MEM
        op_ex_mem <= op_di_ex;
        a_ex_mem <= a_di_ex;
        b_ex_mem <= mux_alu_ex;

        -- MEM/RE
        op_mem_re <= op_ex_mem;
        a_mem_re <= a_ex_mem;
        b_mem_re <= mux_data_re;

    end if;
end process;
        
    hazard_ctrl : hazards_manager
    port map(
        op_li_di  => op_li_di,
        b_li_di   => b_li_di(3 downto 0),
        c_li_di   => c_li_di(3 downto 0),
        op_di_ex  => op_di_ex,
        a_di_ex   => a_di_ex(3 downto 0),
        op_ex_mem => op_ex_mem,         
        a_ex_mem  => a_ex_mem(3 downto 0), 
        hazard    => hazard_detected
    );
    
    --port map de mémoire d'instructions
    memory_instruc : instruction_memory port map ( 
        ADDR => addr, 
        CLK => CLK , 
        OUTPUT => output);

    --port map banc de registres
    bench_register : register_bench port map (
        A => b_li_di(3 downto 0), 
        B => c_li_di(3 downto 0), 
        W => a_mem_re(3 downto 0), 
        w_in => lc_mem_re, 
        DATA => b_mem_re, 
        RST => RST, 
        CLK => CLK, 
        QA => QA_out, 
        QB => QB_out,
        R1_out => R1);

    -- Assignation des sorties de l'entité
    QA <= QA_out;
    QB <= QB_out;
    
    -- mux entre Banc de registres et DI/EX
    mux_bench_di <= b_li_di when (op_li_di = x"06" or op_li_di = x"07")
               else b_ex_mem when ((op_ex_mem >= x"01" and op_ex_mem <= x"06")
                                    and b_li_di(3 downto 0) = a_ex_mem(3 downto 0))
               else QA_out;
               
    mux_c_di <= b_ex_mem when ((op_ex_mem >= x"01" and op_ex_mem <= x"06")
                             and c_li_di(3 downto 0) = a_ex_mem(3 downto 0))
               else QB_out;   
               
    --port map alu
    UAL : alu port map (
        A => b_di_ex,    
        B => c_di_ex,    
        ctrl_alu => Ctrl_Alu_aux,
        result => S_out,
        flags => open); -- open sert à ignorer les signaux de sorties
        
    -- mux entre Alu et EX/Mem
    mux_alu_ex <= S_out when (op_di_ex >= x"01" and op_di_ex <= x"04") else b_di_ex;    
    
    -- port map mémoire de données
    memory_data : data_memory port map (
        ADDR => mux_mem_data,    
        INPUT => b_ex_mem,    
        RW => RW_aux,     
        RST => RST,
        CLK => CLK,
        OUTPUT => Data_out);
    
    --mux entre EX/Mem et mémoire de données 
    mux_mem_data <= a_ex_mem when op_ex_mem = x"08" else b_ex_mem;
    
    --mux entre mémoire de données et Mem/RE
    mux_data_re <= Data_out when op_ex_mem = x"07" else b_ex_mem;
    
    --LC qui controle l'entrée RW de la mémoire de données 
    RW_aux <= '0' when op_ex_mem = x"08" else '1';
    
    --LC qui controle la lecture/écriture du banc de registres
    lc_mem_re <= '1' when (op_mem_re >= x"01" and op_mem_re <= x"07") else '0';    
    
end Behavioral;