----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/15/2025 04:42:55 PM
-- Design Name: 
-- Module Name: GeneralRegisterFIle - Behavioral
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

entity GeneralRegisterFIle is
    Port(
        regSel: in std_logic_vector(2 downto 0);
        regBus: inout std_logic_vector(15 downto 0);
        
        word: in std_logic;
        upper: in std_logic;
        
        clk: in std_logic;
        WrEn: in std_logic;
        RdEn: in std_logic;
        
        AXout: out std_logic_vector(15 downto 0);
        CXout: out std_logic_vector(15 downto 0);
        DXout: out std_logic_vector(15 downto 0);
        BXout: out std_logic_vector(15 downto 0)
    );
end GeneralRegisterFIle;

architecture Behavioral of GeneralRegisterFIle is

-- 0 = AX
-- 1 = CX
-- 2 = DX
-- 3 = BX
-- 4 = SP
-- 5 = BP
-- 6 = SI
-- 7 = DI
type reg_array is array (0 to 7) of std_logic_vector(15 downto 0);
signal regFile : reg_array := (x"FFFF", -- AX
                               x"0201", -- CX
                               x"0003", -- DX
                               x"0001", -- BX
                               x"0005", -- SP
                               x"0006", -- BP
                               x"0000", -- SI
                               x"0008");-- DI

 signal rout: std_logic_vector(15 downto 0);

begin


regBus <= rout when RdEn='1' else (others => 'Z');

process (clk)
begin
if clk'event and clk='1' then
    if WrEn='1' then
        if word='0' then -- byte
            if upper='0' then -- lower byte
                regFile(conv_integer(regSel))(7 downto 0) <= regBus(7 downto 0);
            else -- upper byte
                regFile(conv_integer(regSel))(15 downto 8) <= regBus(7 downto 0);
            end if;
        else -- word
            regFile(conv_integer(regSel)) <= regBus;
        end if;
    end if;
    
    if word = '1' then
        rout <= regFile(conv_integer(regSel));
    elsif upper = '1' then
        rout <= x"00" & regFile(conv_integer(regSel))(15 downto 8);
    else
        rout <= x"00" & regFile(conv_integer(regSel))(7 downto 0);
    end if;
end if;
end process;

AXout <= regFile(0);
CXout <= regFile(1);
DXout <= regFile(2);
BXout <= regFile(3);

end Behavioral;
