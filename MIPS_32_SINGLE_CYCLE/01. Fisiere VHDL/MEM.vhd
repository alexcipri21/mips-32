----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 04/30/2025 02:22:48 PM
-- Design Name: 
-- Module Name: MEM - Behavioral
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

entity MEM is
    port ( clk : in STD_LOGIC;
           en : in STD_LOGIC;
           ALUResIn : in STD_LOGIC_VECTOR(31 downto 0);
           RD2 : in STD_LOGIC_VECTOR(31 downto 0);
           MemWrite : in STD_LOGIC;			
           MemData : out STD_LOGIC_VECTOR(31 downto 0);
           ALUResOut : out STD_LOGIC_VECTOR(31 downto 0));
end MEM;

architecture Behavioral of MEM is

type mem_type is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
signal MEM : mem_type := (
    -- Date de control
    0 => X"00000010", -- adresa de start a vectorului (16 in hexa)
    1 => X"00000004", -- numarul de elemente (4)
    2 => X"00000000", -- aici va fi scrisa suma numerelor impare

    -- Datele vectorului (incepand de la adresa 16)
    4 => X"00000005", -- 5 (impar)
    5 => X"00000002", -- 2 (par)
    6 => X"00000007", -- 7 (impar)
    7 => X"00000004", -- 4 (par)

    others => X"00000000");

begin

process(clk)
begin
    if rising_edge(clk) then
        if en='1' and MemWrite ='1' then
            MEM(conv_integer(ALUResIn(7 downto 2))) <= RD2;
        end if;
    end if;    
end process;

    MemData <= MEM(conv_integer(ALUResIn(7 downto 2)));
    ALUResOut <= ALUResIn;
end Behavioral;
