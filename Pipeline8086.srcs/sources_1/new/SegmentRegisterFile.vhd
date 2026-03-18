----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/15/2025 09:42:32 PM
-- Design Name: 
-- Module Name: SegmentRegisterFile - Behavioral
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
-- TODO, change from arith and unsigned to numeric_std

entity SegmentRegisterFile is 
    Port(
        regSelALU: in std_logic_vector(2 downto 0);
        regSelB: in std_logic_vector(2 downto 0);
        regSelC: in std_logic_vector(2 downto 0);
        aluBus: inout std_logic_vector(15 downto 0);
        bBus: out std_logic_vector(15 downto 0);
        cBus: inout std_logic_vector(19 downto 0);
        
        Qaddr: in std_logic_vector(2 downto 0); -- 0 to 5
        Qout: out std_logic_vector(7 downto 0);
        IPinc: in std_logic;
        QRdEnALU: in std_logic;
        QWrEnC: in std_logic;
        QRdEnC: in std_logic;
        QRdEnCtrl: in std_logic;
        
        clk: in std_logic;
        WrEnALU: in std_logic;
        RdEnALU: in std_logic;
        RdEnB: in std_logic;
        WrEnC: in std_logic;
        RdEnC: in std_logic;
        
        IPout: out std_logic_vector(15 downto 0);
        INDout: out std_logic_vector(15 downto 0)
    );
end SegmentRegisterFile;

architecture Behavioral of SegmentRegisterFile is

-- 0 = CS
-- 1 = DS
-- 2 = SS
-- 3 = ES
-- 4 = IP -- Don't touch generally
-- 5 = IND (indirect)
-- 6 = OPR (operand)
type reg_array is array (0 to 6) of std_logic_vector(15 downto 0);
signal regFile : reg_array := (x"0000", -- CS
                               x"0020", -- DS -- or x"0200"
                               x"0000", -- SS
                               x"0020", -- ES -- x"0200"
                               x"0000", -- IP
                               x"0000", -- IND
                               x"0000");-- OPR
type queue_array is array (0 to 5) of std_logic_vector(7 downto 0);
signal QFile : queue_array := (others => x"00");

signal Bout, ALUout: std_logic_vector(15 downto 0);
signal Cout: std_logic_vector(19 downto 0);

begin

IPout <= regFile(4);
INDout <= regFile(5);

bBus <= Bout;
cBus <= Cout;
aluBus <= ALUout;

ALUout <= (x"00" & QFile(conv_integer(Qaddr))) when QRdEnALU='1' else (others => 'Z');
Cout <= (x"000" & QFile(conv_integer(Qaddr))) when QRdEnC='1' else (others => 'Z');
Qout <= QFile(conv_integer(Qaddr)) when QRdEnCtrl='1' else (others => 'Z');
process (clk)
begin
    if clk'event and clk='1' then
        if QWrEnC='1' then
            QFile(conv_integer(Qaddr)) <= cBus(7 downto 0);
        end if;
    end if;
end process;

ALUout <= regFile(conv_integer(regSelALU)) when RdEnALU='1' else (others=> 'Z');
Bout <= regFile(conv_integer(regSelB)) when RdEnB='1' else (others => 'Z');
Cout <= (x"0" & regFile(conv_integer(regSelC))) when RdEnC='1' else (others => 'Z');
process (clk)
begin
    if clk'event and clk='1' then
        if IPInc='1' then
            regFile(4) <= regFile(4) + 1;
        elsif WrEnALU='1' then
            regFile(conv_integer(regSelALU)) <= aluBus;
        end if;
        
        if WrEnC='1' then
            regFile(conv_integer(regSelC)) <= cBus(15 downto 0);
        end if;
    end if;
end process;

end Behavioral;
