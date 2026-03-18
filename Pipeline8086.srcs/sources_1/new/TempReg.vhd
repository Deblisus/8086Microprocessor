----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/13/2025 08:05:25 PM
-- Design Name: 
-- Module Name: TempReg - Behavioral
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

entity TempReg is
    Port(
        clk: in std_logic;
        
        wr: in std_logic;
        word: in std_logic;
        upper: in std_logic;
        
        din: in std_logic_vector(15 downto 0);
        dout: out std_logic_vector(15 downto 0)
    );
end TempReg;

architecture Behavioral of TempReg is

signal data: std_logic_vector(15 downto 0) := x"0000";

begin

dout <= data;

process (clk) is
begin

if clk'event and clk='1' then
    if wr='1' then
        if word='0' then
            if upper='0' then
                data(7 downto 0) <= din(7 downto 0);
            else
                data(15 downto 8) <= din(7 downto 0);
            end if;
        else
            data <= din;
        end if;
    end if;
end if;

end process;

end Behavioral;
