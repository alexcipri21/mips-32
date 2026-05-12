----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03/01/2025 02:49:53 PM
-- Design Name: 
-- Module Name: test_env - Behavioral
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
use IEEE.std_logic_unsigned.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity test_env is
    Port ( clk : in STD_LOGIC;
           btn : in STD_LOGIC_VECTOR (4 downto 0);
           sw : in STD_LOGIC_VECTOR (15 downto 0);
           led : out STD_LOGIC_VECTOR (15 downto 0);
           an : out STD_LOGIC_VECTOR (7 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0));
end test_env;

architecture Behavioral of test_env is
signal RegDst, ExtOp, ALUSrc, Branch, BrNotEqual, Jump, MemWrite, MemtoReg, RegWrite : std_logic;
signal ALUOp : std_logic_vector(2 downto 0);

signal en_signal: std_logic;
signal data, Instruction, PCplus4, RD1, RD2, Ext_Imm, WD, BranchAddress, ALUResOut, MemData, JumpAddress: std_logic_vector(31 downto 0);
signal func: std_logic_vector(5 downto 0);
signal sa: std_logic_vector(4 downto 0);
signal Zero, PCSrc: std_logic;
signal rst: std_logic;
signal rd: std_logic_vector(4 downto 0);
signal rt: std_logic_vector(4 downto 0);
signal ALURes :std_logic_vector(31 downto 0);
signal rWA: std_logic_vector(4 downto 0);

-- IF_ID
signal PCplus4_IF_ID: std_logic_vector(31 downto 0);
signal Instruction_IF_ID: std_logic_vector(31 downto 0);

-- ID_EX
signal RegDst_ID_EX: std_logic;
signal ALUSrc_ID_EX: std_logic;
signal Branch_ID_EX: std_logic;
signal BrNotEqual_ID_EX: std_logic;
signal ALUOp_ID_EX: std_logic_vector(2 downto 0);
signal MemWrite_ID_EX: std_logic;
signal MemtoReg_ID_EX: std_logic;
signal RegWrite_ID_EX: std_logic;
signal RD1_ID_EX: std_logic_vector(31 downto 0);
signal RD2_ID_EX: std_logic_vector(31 downto 0);
signal Ext_Imm_ID_EX: std_logic_vector(31 downto 0);
signal func_ID_EX: std_logic_vector(5 downto 0);
signal sa_ID_EX: std_logic_vector(4 downto 0);
signal rd_ID_EX: std_logic_vector(4 downto 0);
signal rt_ID_EX: std_logic_vector(4 downto 0);
signal PCplus4_ID_EX: std_logic_vector(31 downto 0);

-- EX_MEM
signal Branch_EX_MEM: std_logic;
signal BrNotEqual_EX_MEM: std_logic;
signal MemWrite_EX_MEM: std_logic;
signal MemtoReg_EX_MEM: std_logic;
signal RegWrite_EX_MEM: std_logic;
signal Zero_EX_MEM: std_logic;
signal BranchAddress_EX_MEM: std_logic_vector(31 downto 0);
signal ALURes_EX_MEM: std_logic_vector(31 downto 0);
signal WA_EX_MEM: std_logic_vector(4 downto 0);
signal RD2_EX_MEM: std_logic_vector(31 downto 0);

-- MEM_WB
signal RegWrite_MEM_WB: std_logic;
signal MemtoReg_MEM_WB: std_logic;
signal ALURes_MEM_WB: std_logic_vector(31 downto 0);
signal MemData_MEM_WB: std_logic_vector(31 downto 0);
signal WA_MEM_WB: std_logic_vector(4 downto 0);

component MPG
    Port ( en : out STD_LOGIC;
           btn : in STD_LOGIC;
           clk : in STD_LOGIC);
end component;

component SSD is
    Port ( clk : in STD_LOGIC;
           digits : in STD_LOGIC_VECTOR (31 downto 0);
           cat : out STD_LOGIC_VECTOR (6 downto 0);
           an : out STD_LOGIC_VECTOR (7 downto 0));
end component;

component IFetch is
    Port ( CLK : in STD_LOGIC;
           RST : in STD_LOGIC;
           EN : in STD_LOGIC;
           Jump : in STD_LOGIC;
           JumpAddress : in STD_LOGIC_VECTOR (31 downto 0);
           PCSrc : in STD_LOGIC;
           BranchAddress : in STD_LOGIC_VECTOR (31 downto 0);
           Instruction : out STD_LOGIC_VECTOR (31 downto 0);
           PCplus4 : out STD_LOGIC_VECTOR(31 downto 0));
end component;

component ID is
    Port ( clk: in std_logic;   
           RegWrite : in STD_LOGIC;
           Instr : in STD_LOGIC_VECTOR (25 downto 0);
           EN : in STD_LOGIC;
           ExtOp : in STD_LOGIC;
           WD: in std_logic_vector(31 downto 0);
           WA: in std_logic_vector(4 downto 0);
           
           func : out std_logic_vector (5 downto 0);
           Ext_Imm: out std_logic_vector(31 downto 0);
           RD1: out std_logic_vector(31 downto 0);
           RD2: out std_logic_vector(31 downto 0);
           sa : out std_logic_vector (4 downto 0);
           rt : out std_logic_vector(4 downto 0);
           rd : out std_logic_vector(4 downto 0));
end component;

component UC is
    Port ( Instr : in STD_LOGIC_VECTOR (5 downto 0);
           RegDst : out STD_LOGIC;
           ExtOp : out STD_LOGIC;
           ALUSrc : out STD_LOGIC;
           Branch : out STD_LOGIC;
           BrNotEqual : out STD_LOGIC;
           Jump : out STD_LOGIC;
           ALUOp : out std_logic_vector (2 downto 0);
           MemWrite : out STD_LOGIC;
           MemtoReg : out STD_LOGIC;
           RegWrite : out STD_LOGIC);
end component;

component EX is
    Port ( RD1 : in STD_LOGIC_VECTOR (31 downto 0);
           ALUSrc : in STD_LOGIC;
           RD2 : in STD_LOGIC_VECTOR (31 downto 0);
           Ext_Imm : in STD_LOGIC_VECTOR (31 downto 0);
           sa : in STD_LOGIC_VECTOR (4 downto 0);
           func : in STD_LOGIC_VECTOR (5 downto 0);
           ALUOp : in STD_LOGIC_VECTOR (2 downto 0);
           PCplus4 : in STD_LOGIC_VECTOR (31 downto 0);
           rt: in std_logic_vector(4 downto 0);
           rd: in std_logic_vector(4 downto 0);
           RegDst : in STD_LOGIC;
        
           rWA: out std_logic_vector(4 downto 0);
           Zero : out STD_LOGIC;
           BranchAddress : out STD_LOGIC_VECTOR (31 downto 0);
           ALURes : out STD_LOGIC_VECTOR (31 downto 0));
end component;

component MEM is
    port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           ALUResIn : in STD_LOGIC_VECTOR(31 downto 0);
           RD2 : in STD_LOGIC_VECTOR(31 downto 0);
           MemWrite : in STD_LOGIC;			
           MemData : out STD_LOGIC_VECTOR(31 downto 0);
           ALUResOut : out STD_LOGIC_VECTOR(31 downto 0));
end component;

begin

MPG0: MPG port map(
    btn => btn(0),
    en => en_signal,
    clk => clk
);

SSD0: SSD port map(
    clk => clk,
    digits => data,
    cat => cat,
    an => an
);

IFetch0: IFetch port map(
    CLK => clk,
    RST => btn(1),
    EN => en_signal,
    Jump => Jump,
    JumpAddress => JumpAddress,
    PCSrc => PCSrc,
    BranchAddress => BranchAddress_EX_MEM,
    Instruction => Instruction,
    PCplus4 => PCplus4
);

UC0: UC port map(
    Instr => Instruction_IF_ID(31 downto 26),
    RegDst => RegDst,
    ExtOp => ExtOp,
    ALUSrc => ALUSrc,
    Branch => Branch,
    BrNotEqual => BrNotEqual,
    Jump => Jump,
    ALUOp => ALUOp,
    MemWrite => MemWrite,
    MemtoReg => MemtoReg,
    RegWrite => RegWrite
);

ID0: ID port map(
    clk => clk,
    RegWrite => RegWrite_MEM_WB,
    Instr => Instruction_IF_ID(25 downto 0),
    EN => en_signal,
    WA => WA_MEM_WB,
    ExtOp => ExtOp,
    func => func,
    WD => WD,
    Ext_Imm => Ext_Imm,
    RD1 => RD1,
    RD2 => RD2,
    sa => sa,
    rt => rt,
    rd => rd
);

EX0: EX port map(
    RD1 => RD1_ID_EX,
    RD2 => RD2_ID_EX,
    ALUSrc => ALUSrc_ID_EX,
    Ext_Imm => Ext_Imm_ID_EX,
    sa => sa_ID_EX,
    func => func_ID_EX,
    ALUOp => ALUOp_ID_EX,
    PCplus4 => PCplus4_ID_EX,
    RegDst =>RegDst_ID_EX,
    rt => rt_ID_EX,
    rd => rd_ID_EX,
    
    rWA => rWA,
    Zero => Zero,
    BranchAddress => BranchAddress,
    ALURes => ALURes

);

MEM0: MEM port map(
    clk => clk,
    en => en_signal,
    ALUResIn => ALURes_EX_MEM,
    RD2 => RD2_EX_MEM,
    MemWrite => MemWrite_EX_MEM,
    
    MemData => MemData,
    ALUResOut => ALUResOut
);


REG_IF_ID_PROC: process(clk)
begin
    if rising_edge(clk) then
        if en_signal = '1' then
            Instruction_IF_ID <= Instruction;
            PCplus4_IF_ID<= PCplus4;
        end if;
    end if;
end process;

REG_ID_EX_PROC: process(clk)
begin
    if rising_edge(clk) then
        if en_signal = '1' then
            RegDst_ID_EX      <= RegDst;
            ALUSrc_ID_EX      <= ALUSrc;
            Branch_ID_EX      <= Branch;
            BrNotEqual_ID_EX  <= BrNotEqual;
            ALUOp_ID_EX       <= ALUOp;
            MemWrite_ID_EX    <= MemWrite;
            MemtoReg_ID_EX    <= MemtoReg;
            RegWrite_ID_EX    <= RegWrite;
            RD1_ID_EX         <= RD1;
            RD2_ID_EX         <= RD2;
            Ext_Imm_ID_EX     <= Ext_Imm;
            func_ID_EX        <= func;
            sa_ID_EX          <= sa;
            rd_ID_EX          <= rd;
            rt_ID_EX          <= rt;
            PCplus4_ID_EX     <= PCplus4_IF_ID;
        end if;
    end if;
end process;

REG_EX_MEM_PROC: process(clk)
begin
    if rising_edge(clk) then
        if en_signal = '1' then
            Branch_EX_MEM       <= Branch_ID_EX;
            BrNotEqual_EX_MEM   <= BrNotEqual_ID_EX;
            MemWrite_EX_MEM     <= MemWrite_ID_EX;
            MemtoReg_EX_MEM     <= MemtoReg_ID_EX;
            RegWrite_EX_MEM     <= RegWrite_ID_EX;
            Zero_EX_MEM         <= Zero;
            BranchAddress_EX_MEM <= BranchAddress;
            ALURes_EX_MEM       <= ALURes;
            WA_EX_MEM           <= rWA;
            RD2_EX_MEM          <= RD2_ID_EX;
        end if;
    end if;
end process;

REG_MEM_WB_PROC: process(clk)
begin
    if rising_edge(clk) then
        if en_signal = '1' then
            RegWrite_MEM_WB <= RegWrite_EX_MEM;
            MemtoReg_MEM_WB <= MemtoReg_EX_MEM;
            ALURes_MEM_WB   <= ALUResOut;
            MemData_MEM_WB  <= MemData;
            WA_MEM_WB       <= WA_EX_MEM;
        end if;
    end if;
end process;

-- Write Back
WD <= ALURes_MEM_WB when MemtoReg_MEM_WB = '0' else MemData_MEM_WB;

-- PCSrc
PCSrc <= (Zero_EX_MEM and Branch_EX_MEM) or ((not Zero_EX_MEM) and BrNotEqual_EX_MEM);

-- Jump address
JumpAddress <= PCplus4_IF_ID(31 downto 28) & Instruction_IF_ID(25 downto 0) & "00";

-- Selectia semnalelor afisate pe SSD
SW_PROC: process(sw, Instruction_IF_ID, PCplus4_IF_ID, RD1_ID_EX, RD2_ID_EX, Ext_Imm_ID_EX, ALURes_EX_MEM, MemData_MEM_WB, WD)
begin
    case sw(7 downto 5) is
        when "000" => data <= Instruction_IF_ID;
        when "001" => data <= PCplus4_IF_ID;
        when "010" => data <= RD1_ID_EX;
        when "011" => data <= RD2_ID_EX;
        when "100" => data <= Ext_Imm_ID_EX;
        when "101" => data <= ALURes_EX_MEM;
        when "110" => data <= MemData_MEM_WB;
        when "111" => data <= WD;
        when others => data <= (others => '0');
    end case;
end process;

-- Afisarea pe LED-uri
led(15 downto 12) <= (others => '0');
led(11 downto 9) <= ALUOp;
led(8) <= RegDst;
led(7) <= ExtOp;
led(6) <= ALUSrc;
led(5) <= Branch;
led(4) <= BrNotEqual;
led(3) <= Jump;
led(2) <= MemWrite;
led(1) <= MemtoReg;
led(0) <= RegWrite;

end Behavioral;
