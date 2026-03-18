----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/13/2025 02:52:20 PM
-- Design Name: 
-- Module Name: MemAddrGenerator - Behavioral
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
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity MemAddrGenerator is
    Port(
        offset: in std_logic_vector(15 downto 0);
        segment_reg: in std_logic_vector(15 downto 0);
        
        physical_addr: out std_logic_vector(19 downto 0)
    );
end MemAddrGenerator;

architecture Behavioral of MemAddrGenerator is

begin

physical_addr <= (segment_reg & x"0") + offset;

end Behavioral;
