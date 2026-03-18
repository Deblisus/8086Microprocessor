----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/15/2025 04:52:48 PM
-- Design Name: 
-- Module Name: ALU - Behavioral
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

entity ALU is
    Port(
        input1: in std_logic_vector(15 downto 0); -- TODO
        input2: in std_logic_vector(15 downto 0); -- Maybe have the ALU registers in it, not outside
        output: out std_logic_vector(15 downto 0);
        
        enable: in std_logic;
        
        func: in std_logic_vector(2 downto 0);
        
        cin: in std_logic;
        zero: out std_logic;
        carryOut: out std_logic;
        sign: out std_logic;
        overflow: out std_logic
        
    );
end ALU;

architecture Behavioral of ALU is

signal AluRes: std_logic_vector(16 downto 0);
signal zeroIn, signIn, carryIn: std_logic;

begin

signIn <= AluRes(15);
carryIn <= AluRes(16);
overflow <= signIn xor carryIn;
sign <= signIn;
carryOut <= carryIn;

zero <= '1' when AluRes="00000000000000000" else '0';

process (input1, input2, func, cin)
begin
    case (func) is
        when "000" => AluRes <= ('0'&input1) + ('0'&input2); -- ADD
        when "001" => AluRes <= '0' & (input1 - input2);             -- SUBTRACT
        when "010" => AluRes <= ('0'&input1) + ('0'&input2) + cin; -- ADD + CARRY
        when "011" => AluRes <= '0' & (input1 - input2 - cin); -- SUB + BORROW
        when "100" => AluRes <= '0' & (input1 or input2);            -- OR
        when "101" => AluRes <= '0' & (input1 and input2);           -- AND
        when "110" => AluRes <= '0' & (input1 xor input2);           -- XOR
        when "111" => AluRes <= '0' & (input1 nand input2);          -- NAND
        when others => AluRes <= (others=>'0');
    end case;
end process;

output <= AluRes(15 downto 0) when enable='1' else (others => 'Z');

--process (enable, AluRes)
--begin
--    if enable='1' then
--        output <= AluRes(15 downto 0);
--    else
--        output <= (others => 'Z');
--    end if;
--end process;

end Behavioral;
