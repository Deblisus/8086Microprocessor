----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 01/05/2026 02:36:15 AM
-- Design Name: 
-- Module Name: FlagRegister - Behavioral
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

entity FlagRegister is
    Port(
        clk: in std_logic;
        fout: out std_logic_vector(15 downto 0);
        zero: in std_logic;
        carry: in std_logic;
        sign: in std_logic;
        overflow: in std_logic;
        
        saveFlags: in std_logic
    );
end FlagRegister;

architecture Behavioral of FlagRegister is

signal flags: std_logic_vector(15 downto 0) := x"0000";

begin

fout <= flags;

process (clk)
begin
    if clk'event and clk='1' then
        if saveFlags='1' then
            flags(0) <= carry;
            flags(6) <= zero;
            flags(7) <= sign;
            flags(11) <= overflow;
        end if;
    end if;
end process;

end Behavioral;
