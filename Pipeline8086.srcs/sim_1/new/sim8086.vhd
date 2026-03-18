----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/16/2025 09:47:03 AM
-- Design Name: 
-- Module Name: sim8086 - Behavioral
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

entity sim8086 is
--  Port ( );
end sim8086;

architecture Behavioral of sim8086 is

component Main8086 is
    Port(
        clk: in std_logic;
        
        IP: out std_logic_vector(15 downto 0);
        IND: out std_logic_vector(15 downto 0);
        AX: out std_logic_vector(15 downto 0);
        CX: out std_logic_vector(15 downto 0);
        DX: out std_logic_vector(15 downto 0);
        BX: out std_logic_vector(15 downto 0);
        INSTR0: out std_logic_vector(7 downto 0);
        ALU_BUS: out std_logic_vector(15 downto 0);
        B_BUS: out std_logic_vector(15 downto 0);
        C_BUS: out std_logic_vector(19 downto 0);
        Q_BUS: out std_logic_vector(7 downto 0);
        STATE: out std_logic_vector(7 downto 0);
        
        MEMADDRESS: out std_logic_vector(19 downto 0);
        MEMDATA: out std_logic_vector(15 downto 0);
        
        ALUA: out std_logic_vector(15 downto 0);
        ALUB: out std_logic_vector(15 downto 0);
        GENREGSEL: out std_logic_vector(2 downto 0);
        FLAGREG: out std_logic_vector(15 downto 0)
    );
end component;

signal clk: std_logic := '1';
signal IP, IND, AX, CX, DX, BX: std_logic_vector(15 downto 0);
signal STATE, INSTR0: std_logic_vector(7 downto 0);

signal ALUBUS, BBUS: std_logic_vector(15 downto 0);
signal CBUS: std_logic_vector(19 downto 0);
signal QBUS: std_logic_vector(7 downto 0);

signal MEMADDR: std_logic_vector(19 downto 0);
signal MEMDATA: std_logic_vector(15 downto 0);

signal ALUA, ALUB: std_logic_vector(15 downto 0);
signal GREGSEL: std_logic_vector(2 downto 0);
signal FLAGS: std_logic_vector(15 downto 0);

begin

CPU: Main8086 port map(
    clk => clk,
    IP => IP,
    IND => IND,
    AX => AX,
    CX => CX,
    DX => DX,
    BX => BX,
    INSTR0 => INSTR0,
    ALU_BUS => ALUBUS,
    B_BUS => BBUS,
    C_BUS => CBUS,
    Q_BUS => QBUS,
    STATE => STATE,
    MEMADDRESS => MEMADDR,
    MEMDATA => MEMDATA,
    ALUA => ALUA,
    ALUB => ALUB,
    GENREGSEL => GREGSEL,
    FLAGREG => FLAGS
);

process
begin
    wait for 5 ns;
    clk <= not clk;
end process;

end Behavioral;
