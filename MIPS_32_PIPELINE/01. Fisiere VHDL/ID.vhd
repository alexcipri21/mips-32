----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/04/2025 10:40:56 AM
-- Design Name: 
-- Module Name: ID - Behavioral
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

entity ID is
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
end ID;

architecture Behavioral of ID is
type RegisterFile is array(0 to 31) of std_logic_vector(31 downto 0);
signal RF:RegisterFile:=(others=>X"00000000");
signal RA1: std_logic_vector(4 downto 0) := (others => '0');
signal RA2: std_logic_vector(4 downto 0) := (others => '0');
begin
    RegisterFilePROC: process(clk)
    begin
        if falling_edge(clk) then
            if EN='1' and RegWrite='1' then
                RF(conv_integer (WA))<=WD;
            end if;
        end if;
    end process;
    
    -- RD
    RD1 <= RF(conv_integer (Instr(25 downto 21)));
    RD2 <= RF(conv_integer (Instr(20 downto 16)));
    
    -- rt, rd
    rt <= Instr(20 downto 16);
    rd <= Instr(15 downto 11);
    
    -- EXT Unit
    Ext_Imm(15 downto 0) <= Instr(15 downto 0);
    Ext_Imm(31 downto 16) <= (others => Instr(15)) when ExtOp = '1' else  
    (others => '0'); 
    
    -- func
    func <= Instr(5 downto 0);
    
    -- sa
    sa <= Instr(10 downto 6);

end Behavioral;
