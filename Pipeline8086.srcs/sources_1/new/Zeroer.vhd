----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/19/2025 05:56:37 PM
-- Design Name: 
-- Module Name: Zeroer - Behavioral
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

entity Zeroer is
    Port(
        aluBus: out std_logic_vector(15 downto 0);
        ZVal: in std_logic_vector(15 downto 0);
        RdEn: in std_logic
    );
end Zeroer;

architecture Behavioral of Zeroer is

begin

aluBus <= ZVal when RdEn='1' else (others => 'Z');

end Behavioral;
