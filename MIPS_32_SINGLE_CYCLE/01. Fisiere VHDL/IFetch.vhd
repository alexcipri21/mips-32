----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03/28/2025 10:28:24 AM
-- Design Name: 
-- Module Name: IFetch - Behavioral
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

entity IFetch is
    Port ( CLK : in STD_LOGIC;
           RST : in STD_LOGIC;
           EN : in STD_LOGIC;
           
           Jump : in STD_LOGIC;
           JumpAddress : in STD_LOGIC_VECTOR (31 downto 0);
           PCSrc : in STD_LOGIC;
           BranchAddress : in STD_LOGIC_VECTOR (31 downto 0);
           
           Instruction : out STD_LOGIC_VECTOR (31 downto 0);
           PCplus4 : out STD_LOGIC_VECTOR(31 downto 0));
end IFetch;

architecture Behavioral of IFetch is
signal PC_Q : std_logic_vector(31 downto 0):= (others=>'0');
signal muxJump: std_logic_vector(31 downto 0):=(others=>'0');
signal muxBranch: std_logic_vector(31 downto 0):=(others=>'0');
signal sumPC: std_logic_Vector(31 downto 0):=(others=>'0');

type MEM_ROM is array(0 to 31) of std_logic_vector(31 downto 0);
signal sig_rom:MEM_ROM:=(
   -- Suma tuturor elementelor impare dintr-un sir de N elemente stocate consecutiv in memorie, 
   -- incepand de la adresa A >= 12.
   -- Adresa de inceput a sirului se afla la adresa 0.
   -- Numarul de elemente al sirului se afla la adresa 4.
   -- Rezultatul se va scrie in memorie la adresa 8.
   
   0 => B"100011_00000_01000_0000000000000000",   -- lw $8,  0($zero)     -- X"8C080000"   -- citirea adresei de inceput a sirului de la adresa 0 din memorie
   1 => B"100011_00000_01001_0000000000000100",   -- lw $9,  4($zero)     -- X"8C090004"   -- citirea numarului de elemente al sirului
   2 => B"001000_00000_01010_0000000000000000",   -- addi $10, $0, 0      -- X"200A0000"   -- in $10 salvam suma, deci initializam cu 0
   3 => B"001000_00000_01011_0000000000000000",   -- addi $11, $0, 0      -- X"200B0000"   -- in $11 salvam indexul sirului, deci initializam cu 0

   -- CHECK_ELEMENTS:
   4  => B"000100_01011_01001_0000000000001000",  -- beq $11, $9, 8       -- X"1169000A"   -- daca index==N e gata
   5  => B"100011_01000_01100_0000000000000000",  -- lw $12, 0($8)        -- X"8D0C0000"   -- in $12 salvam elementul curent
   6  => B"001100_01100_01110_0000000000000001",  -- andi $14, $12, 1     -- X"318E0001"   -- verificam paritatea 
   7  => B"000101_01110_00000_0000000000000001",  -- bne $14, $0, 1       -- X"15C00001"   -- daca $14!=0 atunci A[index] este impar
   8  => B"000010_00000000000000000000001010",    -- j 10 (next_element)  -- X"0800000A"   -- daca e par, trecem la urmatorul element
   
   -- ODD:
   9  => B"000000_01010_01100_01010_00000_100000",-- add $10, $10, $12    -- X"014C5020"   -- daca e impar, il adaugam la suma
    
   -- NEXT_ELEMENT:
   10 => B"001000_01000_01000_0000000000000100",  -- addi $8, $8, 4       -- X"21080004"   -- trecem la urmatoarea locatie de memorie(urmatorul element)
   11 => B"001000_01011_01011_0000000000000001",  -- addi $11, $11, 1     -- X"216B0001"   -- index <= index + 1
   12 => B"000010_00000000000000000000000100",    -- j 4 (check_elements) -- X"08000004"   -- continuam bucla

   -- END:
   13 => B"101011_00000_01010_0000000000001000",  -- sw $10, 8($zero)     -- X"AC0A0008"   -- scriem suma in memorie la adresa 8
   others=>X"00000000");
begin

PC_PROC: process(clk)
    begin
        if rising_edge(clk) then
            if rst='1' then PC_Q <=(others=>'0');
            elsif en='1' then PC_Q <= muxJump;
            end if;
        end if;
    end process;

-- Sumator PC -> Q + 4
sumPC <= PC_Q + 4;

-- MUX BranchAddress
muxBranch <= BranchAddress when PCSrc='1' else sumPC;

-- MUX JumpAddress
muxJump <= JumpAddress when Jump='1' else muxBranch;

-- PC + 4
PCplus4 <= sumPC;

-- ROM data
Instruction <=sig_rom(conv_integer(PC_Q(6 downto 2)));

end Behavioral;
