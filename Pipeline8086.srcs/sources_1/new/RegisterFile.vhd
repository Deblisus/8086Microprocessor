----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/24/2025 01:16:53 PM
-- Design Name: 
-- Module Name: RegisterFile - Behavioral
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

entity RegisterFile is
    Generic(
        regNo: integer := 4
    );
    Port(
        regSel: in std_logic_vector(regNo-1 downto 0);
        regOut: out std_logic_vector(15 downto 0);
        
        clk: in std_logic;
        WrEn: in std_logic;
        RdEn: in std_logic;
        
        WrData: in std_logic_vector(15 downto 0)
    );
end RegisterFile;

architecture Behavioral of RegisterFile is

type reg_array is array (0 to regNo-1) of std_logic_vector(15 downto 0);
signal regFile : reg_array := (others=>x"0000");

signal rout: std_logic_vector(15 downto 0);

begin

regOut <= rout;

process (clk, WrEn)
begin
    if clk'event and clk='1' then
        if WrEn = '1' then
            regFile(conv_integer(regSel)) <= WrData;
            rout <= (others => 'Z');
        elsif RdEn = '1' then
            rout <= regFile(conv_integer(regSel));
        else 
            rout <= (others => 'Z');
        end if;
    end if;
end process;


end Behavioral;
