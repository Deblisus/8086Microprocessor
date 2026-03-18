----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/15/2025 02:35:58 PM
-- Design Name: 
-- Module Name: MemoryFile - Behavioral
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

entity MemoryFile is
    Port(
        addr: in std_logic_vector(19 downto 0);
        memOut: out std_logic_vector(15 downto 0);
        
        clk: in std_logic;
        WrEn: in std_logic;
        RdEn: in std_logic;
        word: in std_logic;
        
        WrData: in std_logic_vector(15 downto 0)
    );
end MemoryFile;

architecture Behavioral of MemoryFile is

-- 1024 bytes = 1 KB
-- 65536 bytes = 64 KB
type mem_array is array (0 to 32767) of std_logic_vector(15 downto 0); -- 262144 bytes in 256 KB
signal memFile : mem_array := (others=>x"0000");

signal rout: std_logic_vector(15 downto 0);
signal upper: std_logic;
signal wordAddr: std_logic_vector(14 downto 0);

begin

memOut <= rout;
upper <= addr(0);
wordAddr <= addr(15 downto 1);

process (clk)
begin
    if clk'event and clk='1' then
        if WrEn='1' then -- write
            if word='0' then -- byte
                if upper='0' then -- lower byte
                    memFile(conv_integer(wordAddr))(7 downto 0) <= WrData(7 downto 0);
                else -- upper byte
                    memFile(conv_integer(wordAddr))(15 downto 8) <= WrData(7 downto 0);
                end if;
            else -- word
                if upper='0' then -- whole word
                    memFile(conv_integer(wordAddr)) <= WrData;
                else -- split word
                    memFile(conv_integer(wordAddr))(15 downto 8) <= WrData(7 downto 0); -- lower byte
                    memFile(conv_integer(wordAddr)+1)(7 downto 0) <= WrData(15 downto 8); -- upper byte
                end if;
            end if;
            rout <= (others => 'Z');
        elsif RdEn='1' then -- read
            if word='0' then -- byte
                if upper='0' then -- lower byte
                    rout <= x"00" & memFile(conv_integer(wordAddr))(7 downto 0);
                else -- upper byte
                    rout <= x"00" & memFile(conv_integer(wordAddr))(15 downto 8);
                end if;
            else -- word
                if upper='0' then -- whole word
                    rout <= memFile(conv_integer(wordAddr));
                else -- split word
                    rout <= memFile(conv_integer(wordAddr)+1)(7 downto 0) & memFile(conv_integer(wordAddr))(15 downto 8);
                end if;
            end if;
        else
            rout <= (others => 'Z');
        end if;
    end if;
end process;

end Behavioral;
