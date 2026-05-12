----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/11/2025 10:36:36 AM
-- Design Name: 
-- Module Name: EX - Behavioral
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

entity EX is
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
end EX;

architecture Behavioral of EX is
signal ALUCtrl:std_logic_Vector(2 downto 0);
signal A:std_logic_Vector(31 downto 0);
signal B:std_logic_Vector(31 downto 0);
signal C:std_logic_Vector(31 downto 0);

begin
ALUControl: process (ALUOp,func)
begin
    case ALUOp is
    when "000" =>
        case func is
        when "100100" => ALUCtrl<="000"; -- AND
        when "100101" => ALUCtrl<="001"; -- OR
        when "100000" => ALUCtrl<="010"; -- ADD
        when "100110" => ALUCtrl<="011"; -- XOR
        when "000000" => ALUCtrl<="100"; -- SLL
        when "000010" => ALUCtrl<="101"; -- SRL
        when "100010" => ALUCtrl<="110"; -- SUB
        when others=> ALUCtrl <= "111";
        end case;
    when "001" => ALUCtrl <= "010"; -- + ADDI LW SW
    when "010" => ALUCtrl <= "001"; -- | ORI
    when "011" => ALUCtrl <= "110"; -- - BNE BEQ
    when "101" => ALUCtrl <= "000"; -- & ANDI
    when others => ALUCtrl <= "111";
    end case;
end process;

A <= RD1;
B <= RD2 when ALUSrc ='0' else Ext_Imm; 

ALU: process(ALUCtrl, A, B, sa)
begin
    case ALUCtrl is
        when "010" => C <= A+B;     -- ADD ADDI LW SW
        when "110" => C <= A-B;     -- SUB BNE BEQ
        when "000" => C <= A and B; -- AND ANDI
        when "001" => C <= A or B;  -- OR ORI
        when "011" => C <= A xor B; -- XOR
        when "100" => C <= to_stdlogicvector(to_bitvector(B) sll conv_integer(sa)); -- SLL
        when "101" => C <= to_stdlogicvector(to_bitvector(B) srl conv_integer(sa)); -- SRL
        when others => C <= (others=>'X');
    end case;
end process;

-- zero detector
Zero <= '1' when C = 0 else '0'; 

-- ALU result
ALURes <= C;

-- Branch Address
BranchAddress <= PCplus4 + (Ext_Imm(29 downto 0) & "00");

-- rWA
rWA<= rt when RegDst ='0' else rd;

end Behavioral;
