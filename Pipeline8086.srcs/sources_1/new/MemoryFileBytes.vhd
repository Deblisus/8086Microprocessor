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

entity MemoryFileBytes is
    Port(
        addr: in std_logic_vector(19 downto 0);
        memOut: out std_logic_vector(15 downto 0);
        
        clk: in std_logic;
        WrEn: in std_logic;
        RdEn: in std_logic;
        word: in std_logic;
        
        WrData: in std_logic_vector(15 downto 0)
    );
end MemoryFileBytes;

architecture Behavioral of MemoryFileBytes is

-- 1024 bytes = 1 KB
-- 65536 bytes = 64 KB
-- 32768 = 32 KB /4 => 8KB per segment
--type mem_array is array (0 to 32767) of std_logic_vector(7 downto 0); -- 262144 bytes in 256 KB
type mem_array is array (0 to 1023) of std_logic_vector(7 downto 0);
signal memFile : mem_array := (
    -- CS --------------------------------------------------------------------------------------------â
    0   => x"33", 1   => x"C0", 2   => x"33", 3   => x"D2", 
    4   => x"33", 5   => x"DB", 6   => x"8A", 7   => x"1C",
    8   => x"0A", 9   => x"DB", 10  => x"74", 11  => x"0D", 
    12  => x"81", 13  => x"C0", 14  => x"01", 15  => x"00",
    16  => x"03", 17  => x"D3", 18  => x"81", 19  => x"C6", 
    20  => x"01", 21  => x"00", 22  => x"E9", 23  => x"EB",
    24  => x"FF", 25  => x"FF", 26  => x"FF", 27  => x"FF", 
    28  => x"FF", 29  => x"FF", 30  => x"FF", 31  => x"FF",
    32  => x"FF", 33  => x"FF", 34  => x"FF", 35  => x"FF", 
    36  => x"FF", 37  => x"FF", 38  => x"FF", 39  => x"FF",
    40  => x"FF", 41  => x"FF", 42  => x"FF", 43  => x"FF", 
    44  => x"FF", 45  => x"FF", 46  => x"FF", 47  => x"FF",
    48  => x"FF", 49  => x"FF", 50  => x"FF", 51  => x"FF", 
    52  => x"FF", 53  => x"FF", 54  => x"FF", 55  => x"FF",
    56  => x"FF", 57  => x"FF", 58  => x"FF", 59  => x"FF", 
    60  => x"FF", 61  => x"FF", 62  => x"FF", 63  => x"FF",
    
    64 to 511 => x"FF",

    -- DS
    512 => x"01", 513 => x"02", 514 => x"03", 515 => x"04",
    516 => x"05", 517 => x"06", 518 => x"07", 519 => x"08",
    520 => x"09", 521 => x"0A", 522 => x"00", 523 => x"FF", 
    524 => x"FF", 525 => x"FF", 526 => x"FF", 527 => x"FF",
    
    -- Final catch-all to reach 1023
    others => x"FF"
);

signal rout: std_logic_vector(15 downto 0);

begin

memOut <= rout when RdEn='1' else (others => 'Z');

process (clk)
begin
    if clk'event and clk='1' then
        if WrEn='1' then -- write
            if word='0' then -- byte
                memFile(conv_integer(addr)) <= WrData(7 downto 0);
            else -- word
                memFile(conv_integer(addr)) <= WrData(7 downto 0);
                memFile(conv_integer(addr)+1) <= WrData(15 downto 8);
            end if;
        end if;
        
        if word='1' then
            rout <= memFile(conv_integer(addr)+1) & memFile(conv_integer(addr));
        else 
            rout <= x"00" & memFile(conv_integer(addr));
        end if;
    end if;
end process;

end Behavioral;
