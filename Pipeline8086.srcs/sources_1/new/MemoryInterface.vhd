----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/29/2025 03:06:46 PM
-- Design Name: 
-- Module Name: MemoryInterface - Behavioral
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

entity MemoryInterface is
    Port(
        cBus: inout std_logic_vector(19 downto 0);
        
        addrToMem: out std_logic_vector(19 downto 0);
        dataToMem: out std_logic_vector(15 downto 0);
        dataFromMem: in std_logic_vector(15 downto 0);
        
        clk: in std_logic;
        saveAddr: in std_logic;
        passAddr: in std_logic;
        getData: in std_logic
    );
end MemoryInterface;

architecture Behavioral of MemoryInterface is

signal addrInter: std_logic_vector(19 downto 0);

begin

addrToMem <= addrInter when passAddr='0' else cBus;
dataToMem <= cBus(15 downto 0);
cBus <= (x"0" & dataFromMem) when getData='1' else (others => 'Z');

process (clk)
begin
    if clk='1' and clk'event then
        if saveAddr='1' then
            addrInter <= cBus;
        end if;
    end if;
end process;

end Behavioral;
