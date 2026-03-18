----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/13/2025 08:56:58 PM
-- Design Name: 
-- Module Name: AddrTempReg - Behavioral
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

entity AddrTempReg is
    Port(
        clk: in std_logic;
        
        rd: in std_logic;
        
        din: in std_logic_vector(19 downto 0);
        dout: out std_logic_vector(19 downto 0)
    );
end AddrTempReg;

architecture Behavioral of AddrTempReg is

signal data: std_logic_vector(19 downto 0) := x"00000";

begin

dout <= data when rd='1' else (others => 'Z');

process (clk)
begin
    if clk'event and clk='1' then
        data <= din;
    end if;
end process;

end Behavioral;
