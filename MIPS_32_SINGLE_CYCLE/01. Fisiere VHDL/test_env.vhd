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
signal data, Instruction, PCplus4, RD1, RD2, Ext_Imm, WD, BranchAddress, ALUResIn, ALUResOut, MemData, JumpAddress: std_logic_vector(31 downto 0);
signal func: std_logic_vector(5 downto 0);
signal sa: std_logic_vector(4 downto 0);
signal Zero, PCSrc: std_logic;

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
           RegDst : in STD_LOGIC;
           EN : in STD_LOGIC;
           ExtOp : in STD_LOGIC;
           func : out std_logic_vector (5 downto 0);
           WD: in std_logic_vector(31 downto 0);
           Ext_Imm: out std_logic_vector(31 downto 0);
           RD1: out std_logic_vector(31 downto 0);
           RD2: out std_logic_vector(31 downto 0);
           sa : out std_logic_vector (4 downto 0));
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
    BranchAddress => BranchAddress,
    Instruction => Instruction,
    PCplus4 => PCplus4
);

UC0: UC port map(
    Instr => Instruction(31 downto 26),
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
    RegWrite => RegWrite,
    Instr => Instruction(25 downto 0),
    RegDst => RegDst,
    EN => en_signal,
    ExtOp => ExtOp,
    func => func,
    WD => WD,
    Ext_Imm => Ext_Imm,
    RD1 => RD1,
    RD2 => RD2,
    sa => sa
);

EX0: EX port map(
    RD1 => RD1,
    ALUSrc => ALUSrc,
    RD2 => RD2,
    Ext_Imm => Ext_Imm,
    sa => sa,
    func => func,
    ALUOp => ALUOp,
    PCplus4 => PCplus4,
    Zero => Zero,
    BranchAddress => BranchAddress,
    ALURes => ALUResIn
);

MEM0: MEM port map(
    clk => clk,
    en => en_signal,
    ALUResIn => ALUResIn,
    RD2 => RD2,
    MemWrite => MemWrite,
    MemData => MemData,
    ALUResOut => ALUResOut
);

-- Write Back
WD <= ALUResOut when MemtoReg = '0' else MemData;

-- PCSrc
PCSrc <= (Zero and Branch) or ((not Zero) and BrNotEqual);

-- Jump address
JumpAddress <= PCplus4(31 downto 28) & Instruction(25 downto 0) & "00";

-- Selectia semnalelor afisate pe SSD
SW_PROC: process(sw, Instruction, PCplus4, RD1, RD2, Ext_Imm, ALUResIn, MemData, WD)
begin
    case sw(7 downto 5) is
        when "000" => data <= Instruction;
        when "001" => data <= PCplus4;
        when "010" => data <= RD1;
        when "011" => data <= RD2;
        when "100" => data <= Ext_Imm;
        when "101" => data <= ALUResIn;
        when "110" => data <= MemData;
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
