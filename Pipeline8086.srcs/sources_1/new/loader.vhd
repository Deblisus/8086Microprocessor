----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/07/2025 02:04:24 PM
-- Design Name: 
-- Module Name: loader - Behavioral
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

entity loader is
--  Port ( );
    Port(
        clk: in std_logic;
        FC: in std_logic;
        IBL: in std_logic;
        SC: in std_logic;
        RNI: in std_logic;
        NXT: in std_logic;
        RESET: in std_logic;
        sout: out std_logic_vector(1 downto 0)
    );
end loader;

architecture Behavioral of loader is

--type lstate is (T0, T1, T2, T3);
signal State : std_logic_vector(1 downto 0) := "00";

begin

process (clk)
begin
    if clk'event and clk='1' then
        if RESET='1' then
            State <= "10";
        else 
            case State is
                when "00" =>
                    if FC='1' then
                        State <= "01";
                    end if;
                when "01" =>
                    if SC='1' and IBL='0' then
                        State <= "10";
                    elsif IBL='1' then
                        State <= "00";
                    end if;
                when "10" =>
                    if FC='0' and RNI='1' then
                        State <= "00";
                    elsif FC='0' and NXT='1' then
                        State <= "11";
                    end if;
                when "11" =>
                    if IBL='1' then
                        State <= "00";
                    elsif SC='1' and IBL='0' then
                        State <= "10";
                    elsif SC='0' then
                        State <= "01";
                    end if;
            end case;
            sout <= State;
        end if;
    end if;
end process;

end Behavioral;
