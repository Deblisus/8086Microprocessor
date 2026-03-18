----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/29/2025 12:08:46 PM
-- Design Name: 
-- Module Name: MainControl - Behavioral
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
--use IEEE.STD_LOGIC_UNSIGNED.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity MainControl is
    Port(
        Qin: in std_logic_vector(7 downto 0);
        -- Memory File Bytes
        MemWrEn: out std_logic; 
        MemRdEn: out std_logic;
        MemWord: out std_logic;
        -- Memory Interface
        ISaveAddr: out std_logic; 
        IPassAddr: out std_logic;
        IGetData: out std_logic;
        -- Segment Register
        SRegSelALU: out std_logic_vector(2 downto 0); 
        SRegSelB: out std_logic_vector(2 downto 0); 
        SRegSelC: out std_logic_vector(2 downto 0); 
        SRegWrEnALU: out std_logic;
        SRegRdEnALU: out std_logic;
        QRdEnALU: out std_logic;
        SRegRdEnB: out std_logic;
        SRegWrEnC: out std_logic;
        SRegRdEnC: out std_logic;
        QWrEnC: out std_logic;
        QRdEnC: out std_logic;
        QRdEnCtrl: out std_logic;
        QAddr: out std_logic_vector(2 downto 0);
        IPInc: out std_logic;
        -- General Register
        GRegSel: out std_logic_vector(2 downto 0);
        GRegWrEn: out std_logic;
        GRegRdEn: out std_logic;
        GRegWord: out std_logic;
        GRegUpper: out std_logic;
        -- Temp A
        TAWr: out std_logic;
        TAWord: out std_logic;
        TAUpper: out std_logic;
        -- Temp B
        TBWr: out std_logic;
        TBWord: out std_logic;
        TBUpper: out std_logic;
        -- ALU
        ALUEnable: out std_logic;
        ALUFunction: out std_logic_vector(2 downto 0);
        -- Temp Addr
        TMRd: out std_logic;
        -- Zeroer
        ZVal: out std_logic_vector(15 downto 0);
        ZRdEn: out std_logic;
        
        clk: in std_logic;
        -- Flags
        zero: in std_logic;
        carry: in std_logic;
        sign: in std_logic;
        overflow: in std_logic;
        saveFlags: out std_logic;
        
        instr0out: out std_logic_vector(7 downto 0);
        stateOut: out std_logic_vector(7 downto 0)
    );
end MainControl;

architecture Behavioral of MainControl is

signal instr0: std_logic_vector(7 downto 0);
signal instr1: std_logic_vector(7 downto 0);
signal instr2: std_logic_vector(7 downto 0);
signal instr3: std_logic_vector(7 downto 0);
signal instr4: std_logic_vector(7 downto 0);
signal instr5: std_logic_vector(7 downto 0);

signal state: integer := 0;

begin

instr0out <= instr0;
stateOut <= std_logic_vector(to_unsigned(state, stateOut'length));

process(clk)
begin
if clk='1' and clk'event then
    MemWrEn <= '0';
    MemRdEn <= '0';
    MemWord <= '0';
    
    ISaveAddr <= '0';
    IPassAddr <= '0';
    IGetData <= '0';
    
    SRegSelALU <= "000";
    SRegSelB <= "000";
    SRegSelC <= "000";
    SRegWrEnALU <= '0';
    SRegRdEnALU <= '0';
    QRdEnALU <= '0';
    SRegRdEnB <= '0';
    SRegWrEnC <= '0';
    SRegRdEnC <= '0';
    QWrEnC <= '0';
    QRdEnC <= '0';
    QRdEnCtrl <= '0';
    QAddr <= "000";
    IPInc <= '0';
    
    GRegSel <= "000";
    GRegWrEn <= '0';
    GRegRdEn <= '0';
    GRegWord <= '0';
    GRegUpper <= '0';
    
    TAWr <= '0';
    TAWord <= '0';
    TAUpper <= '0';
    
    TBWr <= '0';
    TBWord <= '0';
    TBUpper <= '0';
    
    ALUEnable <= '0';
    ALUFunction <= "000";
    
    TMRd <= '0';
    
    ZVal <= x"0000";
    ZRdEn <= '0';
    
    saveFlags <= '0';
    
    if state=0 then -- Fetch first instruction byte
        SRegSelB <= "100";
        SRegSelC <= "000";
        SRegRdEnB <= '1';
        SRegRdEnC <= '1';
        state <= state + 1;
    elsif state=1 then
        IPInc <= '1';
        TMRd <= '1';
        IPassAddr <= '1';
        state <= state + 1;
    elsif state=2 then
        MemRdEn <= '1';
        IGetData <= '1';
        QWrEnC <= '1';
        QAddr <= "000";
        state <= state + 1;
    elsif state=3 then -- Write first instr byte to control
        QRdEnCtrl <= '1';
        QAddr <= "000";
        state <= state + 1;
    elsif state=4 then
        instr0 <= Qin;
        state <= state + 1;
    elsif instr0(7 downto 4)="1011" then -- MOV, immediate to register
        if state=5 then -- Fetch second byte to SegReg
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=6 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            state <= state + 1;
        elsif state=7 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "001";
            state <= state + 1;
        elsif instr0(3)='1' then -- Word
            if state=8 then -- Fetch third byte to SegReg
                SRegSelB <= "100";
                SRegSelC <= "000";
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=9 then
                IPInc <= '1';
                TMRd <= '1';
                IPassAddr <= '1';
                state <= state + 1;
            elsif state=10 then
                MemRdEn <= '1';
                IGetData <= '1';
                QWrEnC <= '1';
                QAddr <= "010";
                state <= state + 1;
            elsif state=11 then -- Write to register LOW
                QRdEnALU <= '1';
                QAddr <= "001";
                
                GRegSel <= instr0(2 downto 0);
                GRegWrEn <= '1';
                GRegUpper <= '0';
                GRegWord <= '0';
                
                state <= state + 1;
            elsif state=12 then -- Write to register HIGH
                QRdEnALU <= '1';
                QAddr <= "010";
                
                GRegSel <= instr0(2 downto 0);
                GRegWrEn <= '1';
                GRegUpper <= '1';
                GRegWord <= '0';
                
                state <= 0; -- DONE
            end if;
        elsif instr0(3)='0' then -- Byte
            if state=8 then -- Write to register LOW
                QRdEnALU <= '1';
                QAddr <= "001";
                
                GRegWrEn <= '1';
                GRegWord <= '0';
                GRegSel <= "0" & instr0(1 downto 0);
                GRegUpper <= instr0(2);
                
                state <= 0;
            end if;
        end if;
    elsif instr0(7 downto 2)="100010" then -- MOV, Reg/Mem to/from Reg
        if state=5 then -- Fetch second byte to Control
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=6 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            state <= state + 1;
        elsif state=7 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "001";
            state <= state + 1;
        elsif state=8 then -- Write second Byte to Control
            QRdEnCtrl <= '1';
            QAddr <= "001";
            state <= state + 1;
        elsif state=9 then
            instr1 <= Qin;
            state <= state + 1;
        elsif instr1(7 downto 6)="11" then -- Register Mode / Reg to Reg
            if state=10 then -- Write From Reg to BUS
                if instr0(0)='0' then
                    case instr0(1) is
                        when '0' => GRegSel <= "0" & instr1(4 downto 3);
                                    GRegUpper <= instr1(5);
                        when '1' => GRegSel <= "0" & instr1(1 downto 0);
                                    GRegUpper <= instr1(2);
                        when others => GRegSel <= "0" & instr1(4 downto 3);
                                       GRegUpper <= instr1(5);
                    end case;
                else
                    case instr0(1) is
                        when '0' => GRegSel <= instr1(5 downto 3);
                        when '1' => GRegSel <= instr1(2 downto 0);
                        when others => GRegSel <= instr1(5 downto 3);
                    end case;
                end if;
                GRegWord <= instr0(0);
                state <= state + 1;
            elsif state=11 then
                GRegRdEn <= '1';
                TAWr <= '1';
                TAWord <= instr0(0);
                state <= state + 1;
            elsif state=12 then -- Zero TempB
                ZRdEn <= '1';
                TBWr <= '1';
                TBWord <= '1';
                if instr0(0)='0' then
                    case instr0(1) is
                        when '0' => GRegSel <= "0" & instr1(1 downto 0);
                                    GRegUpper <= instr1(2);
                        when '1' => GRegSel <= "0" & instr1(4 downto 3);
                                    GRegUpper <= instr1(5);
                        when others => GRegSel <= "0" & instr1(1 downto 0);
                                       GRegUpper <= instr1(2);
                    end case;
                else
                    case instr0(1) is
                        when '0' => GRegSel <= instr1(2 downto 0);
                        when '1' => GRegSel <= instr1(5 downto 3);
                        when others => GRegSel <= instr1(2 downto 0);
                    end case;
                end if;
                state <= state + 1;
            elsif state=13 then -- Read From BUS to Reg destination
                ALUEnable <= '1';
                GRegWrEn <= '1';
                if instr0(0)='0' then
                    if instr0(1)='0' then
                        GRegUpper <= instr1(5);
                    else
                        GRegUpper <= instr1(2);
                    end if;
                end if;
                GRegWord <= instr0(0);
                state <= 0; -- DONE
            end if;
        else -- instr1(7 downto 6)="00" or instr1(7 downto 6)="01" or instr1(7 downto 6)="10" then -- Mem mode
            if state=10 then -- First Operand value for address offset
                case instr1(2 downto 0) is  -- TODO MARE, DECALARE REGSEL cu un clock, poate pusca
                    when "000" => GRegSel <= "011"; -- BX
                    when "001" => GRegSel <= "011"; -- BX
                    when "010" => GRegSel <= "101"; -- BP
                    when "011" => GRegSel <= "101"; -- BP
                    when "100" => GRegSel <= "110"; -- SI
                    when "101" => GRegSel <= "111"; -- DI
                    when "110" => GRegSel <= "101"; -- BP
                    when "111" => GRegSel <= "011"; -- BX
                    when others => GRegSel <= "011"; -- Default to BX
                end case;
                GRegWord <= '1';
                state <= state + 1;
            elsif state=11 then
                GRegRdEn <= '1';
                TAWr <= '1';
                TAWord <= '1';
                
                case instr1(1 downto 0) is
                    when "00" => GRegSel <= "110"; -- SI
                    when "01" => GRegSel <= "111"; -- DI
                    when "10" => GRegSel <= "110"; -- SI
                    when "11" => GRegSel <= "111"; -- DI
                    when others => GRegSel <= "110";
                end case;
                if instr1(2)='0' then
                    GRegWord <= '1';
                end if;
                state <= state + 1;
            elsif state=12 then
                if instr1(2)='0' then
                    GRegRdEn <= '1';
--                    GRegWord <= '1';
                else
                    ZRdEn <= '1';
                end if;
                TBWr <= '1';
                TBWord <= '1';  
                state <= state + 1;
            elsif state=13 then -- Write Mem offset to Segment Register
                ALUEnable <= '1';
                SRegWrEnALU <= '1';
                SRegSelALU <= "101"; -- 5 = IND
                if instr1(7 downto 6)="01" or instr1(7 downto 6)="10" then
                    state <= state + 1;
                else
                    state <= 23; -- TODO to change
                end if;
            elsif state=14 then -- Load IND to TempA
                SRegRdEnALU <= '1';
                SRegSelALU <= "101";
                TAWr <= '1';
                TAWord <= '1';
                state <= state + 1;
            elsif state=15 then -- Fetch First byte
                SRegSelB <= "100";
                SRegSelC <= "000";
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=16 then
                IPInc <= '1';
                TMRd <= '1';
                IPassAddr <= '1';
                state <= state + 1;
            elsif state=17 then
                MemRdEn <= '1';
                IGetData <= '1';
                QWrEnC <= '1';
                QAddr <= "010";
                state <= state + 1;
            elsif state=18 then -- Write lower byte to TempB
                QRdEnALU <= '1';
                QAddr <= "010";
                TBWr <= '1';
                TBWord <= '1'; -- Override leftover data on upper byte
                if instr1(7 downto 6)="10" then
                    state <= state + 1; -- continue with upper displacement
                else
                    state <= 23; -- TODO change to calculation
                end if;
            elsif state=19 then -- Fetch Second Byte
                SRegSelB <= "100";
                SRegSelC <= "000";
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=20 then
                IPInc <= '1';
                TMRd <= '1';
                IPassAddr <= '1';
                state <= state + 1;
            elsif state=21 then
                MemRdEn <= '1';
                IGetData <= '1';
                QWrEnC <= '1';
                QAddr <= "011";
                state <= state + 1;
            elsif state=22 then
                QRdEnALU <= '1';
                QAddr <= "011";
                TBWr <= '1';
                TBUpper <= '1';
                state <= state + 1;
            elsif state=23 then -- Write calculation res to SegReg
                ALUEnable <= '1';
                SRegWrEnALU <= '1';
                SRegSelALU <= "101"; -- 5 = IND
                state <= state + 1;
            elsif instr0(1)='0' then -- FROM Register
                if state=24 then -- Load Data from register
                    if instr0(0)='1' then -- Word
                        GRegSel <= instr1(5 downto 3);
                    else
                        GRegSel <= "0" & instr1(4 downto 3);
                        -- GRegUpper <= instr1(5);
                    end if;
                    if instr0(0)='1' then
                        GRegUpper <= instr1(5);
                    end if;
                    GRegWord <= instr0(0);
                    state <= state + 1;
                elsif state=25 then
                    GRegRdEn <= '1';
                    SRegWrEnALU <= '1';
                    SRegSelALU <= "110"; -- 6 - OPR
                    state <= state + 1;
                elsif state=26 then -- Write OPR to Mem
                    SRegSelB <= "101"; -- IND +
                    SRegSelC <= "001"; -- DS
                    SRegRdEnB <= '1';
                    SRegRdEnC <= '1';
                    state <= state + 1;
                elsif state=27 then
                    TMRd <= '1';
                    ISaveAddr <= '1';
                    state <= state + 1;
                elsif state=28 then
                    SRegSelC <= "110"; -- OPR
                    SRegRdEnC <= '1';
                    MemWord <= instr0(0);
                    MemWrEn <= '1';
                    state <= 0; -- DONE
                end if;
            elsif instr0(1)='1' then -- TO Register
                if state=24 then
                    SRegSelB <= "101"; -- IND +
                    SRegSelC <= "001"; -- DS
                    SRegRdEnB <= '1';
                    SRegRdEnC <= '1';
                    state <= state + 1;
                elsif state=25 then
                    TMRd <= '1';
                    IPassAddr <= '1';
                    MemWord <= instr0(0); -- WHY??? IDK
                    state <= state + 1;
                elsif state=26 then
                    MemRdEn <= '1';
                    IGetData <= '1';
                    SRegWrEnC <= '1';
                    SRegSelC <= "110"; -- 6 - OPR
                    state <= state + 1;
                elsif state=27 then -- Write From OP to GReg
                    SRegRdEnALU <= '1';
                    SRegSelALU <= "110"; -- OPR
                    if instr0(0)='1' then -- Word
                        GRegSel <= instr1(5 downto 3);
                    else
                        GRegSel <= "0" & instr1(4 downto 3);
                        GRegUpper <= instr1(5);
                    end if;
                    GRegWord <= instr0(0);
                    GRegWrEn <= '1';
                    state <= 0; -- DONE
                end if;
            end if;
        end if;
    elsif instr0(7 downto 1)="1100011" then -- MOV Immediate to Reg/Mem
        if state=5 then -- Fetch second byte to Control
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=6 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            state <= state + 1;
        elsif state=7 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "001";
            state <= state + 1;
        elsif state=8 then -- Write second Byte to Control
            QRdEnCtrl <= '1';
            QAddr <= "001";
            state <= state + 1;
        elsif state=9 then
            instr1 <= Qin;
            state <= state + 1;
        elsif state=10 then -- Fetch third byte
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=11 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            state <= state + 1;
        elsif state=12 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "010";
            if instr0(0)='1' then -- Word
                state <= state + 1;
            else
                state <= 16; -- Careful
            end if;
        elsif state=13 then -- Fetch fourth byte to Control
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=14 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            state <= state + 1;
        elsif state=15 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "011";
            state <= state + 1;
        elsif instr1(7 downto 6)="11" then -- Register Mode
            if instr0(0)='1' then -- Word to Reg
                if state=16 then -- Write lower Immediate to Reg
                    GRegSel <= instr1(2 downto 0);
                    GRegWrEn <= '1';
                    QAddr <= "010";
                    QRdEnALU <= '1';
                    state <= state + 1;
                elsif state=17 then -- Write upper Immediate to Reg
                    GRegSel <= instr1(2 downto 0);
                    GRegWrEn <= '1';
                    GRegUpper <= '1';
                    QAddr <= "011";
                    QRdEnALU <= '1';
                    state <= 0; -- DONE
                end if;
            else -- Byte to Reg
                if state=16 then
                    GRegSel <= "0" & instr1(1 downto 0);
                    GRegUpper <= instr1(2);
                    GRegWrEn <= '1';
                    QAddr <= "010";
                    QRdEnALU <= '1';
                    state <= 0; -- DONE
                end if;
            end if;
        else -- Other addressing methods
            if state=16 then -- First Operand value for address offset
                case instr1(2 downto 0) is  -- TODO MARE, DECALARE REGSEL cu un clock, poate pusca
                    when "000" => GRegSel <= "011"; -- BX
                    when "001" => GRegSel <= "011"; -- BX
                    when "010" => GRegSel <= "101"; -- BP
                    when "011" => GRegSel <= "101"; -- BP
                    when "100" => GRegSel <= "110"; -- SI
                    when "101" => GRegSel <= "111"; -- DI
                    when "110" => GRegSel <= "101"; -- BP
                    when "111" => GRegSel <= "011"; -- BX
                    when others => GRegSel <= "011"; -- Default to BX
                end case;
                state <= state + 1;
            elsif state=17 then
                GRegRdEn <= '1';
                GRegWord <= '1';
                TAWr <= '1';
                TAWord <= '1';
                
                case instr1(1 downto 0) is
                    when "00" => GRegSel <= "110"; -- SI
                    when "01" => GRegSel <= "111"; -- DI
                    when "10" => GRegSel <= "110"; -- SI
                    when "11" => GRegSel <= "111"; -- DI
                    when others => GRegSel <= "110";
                end case;
                state <= state + 1;
            elsif state=18 then
                if instr1(2)='0' then
                    GRegRdEn <= '1';
                    GRegWord <= '1';
                else
                    ZRdEn <= '1';
                end if;
                TBWr <= '1';
                TBWord <= '1';  
                state <= state + 1;
            elsif state=19 then -- Write Mem offset to Segment Register
                ALUEnable <= '1';
                SRegWrEnALU <= '1';
                SRegSelALU <= "101"; -- 5 = IND
                if instr1(7 downto 6)="01" or instr1(7 downto 6)="10" then
                    state <= state + 1;
                else
                    state <= 29; -- TODO to change
                end if;
            elsif state=20 then -- Load IND to TempA
                SRegRdEnALU <= '1';
                SRegSelALU <= "101";
                TAWr <= '1';
                TAWord <= '1';
                state <= state + 1;
            elsif state=21 then -- Fetch First byte
                SRegSelB <= "100";
                SRegSelC <= "000";
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=22 then
                IPInc <= '1';
                TMRd <= '1';
                IPassAddr <= '1';
                state <= state + 1;
            elsif state=23 then
                MemRdEn <= '1';
                IGetData <= '1';
                QWrEnC <= '1';
                QAddr <= "100";
                state <= state + 1;
            elsif state=24 then -- Write lower byte to TempB
                QRdEnALU <= '1';
                QAddr <= "100";
                TBWr <= '1';
                TBWord <= '1'; -- Override leftover data on upper byte
                if instr1(7 downto 6)="10" then
                    state <= state + 1; -- continue with upper displacement
                else
                    state <= 29; -- TODO change to calculation
                end if;
            elsif state=25 then -- Fetch Second Byte
                SRegSelB <= "100";
                SRegSelC <= "000";
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=26 then
                IPInc <= '1';
                TMRd <= '1';
                IPassAddr <= '1';
                state <= state + 1;
            elsif state=27 then
                MemRdEn <= '1';
                IGetData <= '1';
                QWrEnC <= '1';
                QAddr <= "101";
                state <= state + 1;
            elsif state=28 then
                QRdEnALU <= '1';
                QAddr <= "101";
                TBWr <= '1';
                TBUpper <= '1';
                state <= state + 1;
            elsif state=29 then -- Write calculation res to SegReg
                ALUEnable <= '1';
                SRegWrEnALU <= '1';
                SRegSelALU <= "101"; -- 5 = IND
                state <= state + 1;
            elsif state=30 then -- Write third byte to Control
                QRdEnCtrl <= '1';
                QAddr <= "010";
                state <= state + 1;
            elsif state=31 then
                instr2 <= Qin;
                if instr0(0)='1' then -- Word
                    state <= state + 1;
                else 
                    state <= 34; -- TODO change
                end if;
            elsif state=32 then -- Write fourth byte to Control
                QRdEnCtrl <= '1';
                QAddr <= "011";
                state <= state + 1;
            elsif state=33 then
                instr3 <= Qin;
                state <= state + 1;
            elsif state=34 then -- Write Immediate value to ALUBUS through Control
                if instr0(0)='1' then -- What to write to ALUBUS
                    ZVal <= instr3 & instr2;
                else
                    ZVal <= x"00" & instr2;
                end if;
                ZRdEn <= '1';
                SRegWrEnALU <= '1';
                SRegSelALU <= "110"; -- 6 - OPR
                state <= state + 1;
            elsif state=35 then -- Write OPR to Mem
                SRegSelB <= "101"; -- IND +
                SRegSelC <= "001"; -- DS
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=36 then
                TMRd <= '1';
                ISaveAddr <= '1';
                state <= state + 1;
            elsif state=37 then
                SRegSelC <= "110"; -- OPR
                SRegRdEnC <= '1';
                MemWord <= instr0(0);
                MemWrEn <= '1';
                state <= 0; -- DONE
            end if;
        end if;
    elsif instr0(7 downto 2)="000000" or instr0(7 downto 2)="000100" or instr0(7 downto 2)="001010" or instr0(7 downto 2)="000110" or instr0(7 downto 2)="001000" or instr0(7 downto 2)="001100" or instr0(7 downto 2)="000010" or instr0(7 downto 2)="001110" then
        -- Reg/Mem with reg to either
        -- ADD, ADC, SUB, SBB, AND, XOR, OR, CMP
        if state=5 then -- Fetch second byte to Control
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=6 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            state <= state + 1;
        elsif state=7 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "001";
            state <= state + 1;
        elsif state=8 then -- Write second Byte to Control
            QRdEnCtrl <= '1';
            QAddr <= "001";
            state <= state + 1;
        elsif state=9 then
            instr1 <= Qin;
            state <= state + 1;
        elsif instr1(7 downto 6)="11" then -- Reg mode
            if state=10 then -- Zero out both temp registers for operation + LOAD Destination
                ZRdEn <= '1';
                TBWr <= '1';
                TBWord <= '1';
                TAWr <= '1';
                TAWord <= '1';
                if instr0(0)='0' then -- Byte
                    case instr0(1) is
                        when '0' => GRegSel <= "0" & instr1(1 downto 0); -- FROM CPU => destination  = r/m
                                    GRegUpper <= instr1(2);
                        when '1' => GRegSel <= "0" & instr1(4 downto 3); -- TO CPU => destination = reg
                                    GRegUpper <= instr1(5);
                        when others => GRegSel <= "0" & instr1(1 downto 0);
                                       GRegUpper <= instr1(2);
                    end case;
                else
                    case instr0(1) is -- Word
                        when '0' => GRegSel <= instr1(2 downto 0); -- FROM CPU
                        when '1' => GRegSel <= instr1(5 downto 3); -- TO CPU
                        when others => GRegSel <= instr1(2 downto 0);
                    end case;
                end if;
                GRegWord <= instr0(0);
                state <= state + 1;
            elsif state=11 then -- Load SOURCE
                TAWr <= '1';
                TAWord <= instr0(0);
                GRegRdEn <= '1';
                if instr0(0)='0' then -- Byte
                    case instr0(1) is
                        when '0' => GRegSel <= "0" & instr1(4 downto 3); -- FROM CPU => destination  = r/m
                                    GRegUpper <= instr1(5);
                        when '1' => GRegSel <= "0" & instr1(1 downto 0); -- TO CPU => destination = reg
                                    GRegUpper <= instr1(2);
                        when others => GRegSel <= "0" & instr1(4 downto 3);
                                       GRegUpper <= instr1(5);
                    end case;
                else
                    case instr0(1) is -- Word
                        when '0' => GRegSel <= instr1(5 downto 3); -- FROM CPU
                        when '1' => GRegSel <= instr1(2 downto 0); -- TO CPU
                        when others => GRegSel <= instr1(5 downto 3);
                    end case;
                end if;
                GRegWord <= instr0(0);
                state <= state + 1;
            elsif state=12 then -- Extra clock to save
                GRegRdEn <= '1';
                TBWr <= '1';
                TBWord <= instr0(0);
                state <= state + 1;
            elsif state=13 then -- Save results and flags
                ALUEnable <= '1';
                saveFlags <= '1';
                case instr0(7 downto 2) is
                    when "000000" => ALUFunction <= "000"; -- ADD
                    when "000100" => ALUFunction <= "010"; -- ADC
                    when "001010" => ALUFunction <= "001"; -- SUB
                    when "000110" => ALUFunction <= "011"; -- SBB
                    when "001000" => ALUFunction <= "101"; -- AND
                    when "001100" => ALUFunction <= "110"; -- XOR
                    when "000010" => ALUFunction <= "100"; -- OR
                    when "001110" => ALUFunction <= "001"; -- CMP == SUB
                    when others => ALUFunction <= "000";
                end case;
                if instr0(7 downto 2)/="001110" then
                    GRegWrEn <= '1';
                    GRegWord <= instr0(0);
                end if;
                if instr0(0)='0' then
                    case instr0(1) is
                        when '0' => GRegSel <= "0" & instr1(1 downto 0);
                                    GRegUpper <= instr1(2);
                        when '1' => GRegSel <= "0" & instr1(4 downto 3);
                                    GRegUpper <= instr1(5);
                        when others => GRegSel <= "0" & instr1(1 downto 0);
                                       GRegUpper <= instr1(2);
                    end case;
                else
                    case instr0(1) is
                        when '0' => GRegSel <= instr1(2 downto 0);
                        when '1' => GRegSel <= instr1(5 downto 3);
                        when others => GRegSel <= instr1(2 downto 0);
                    end case;
                end if;
                state <= 0; -- DONE
            end if;
        else -- instr1(7 downto 6)="00" or instr1(7 downto 6)="01" or instr1(7 downto 6)="10" then -- Mem mode
            if state=10 then -- First Operand value for address offset
                case instr1(2 downto 0) is  -- TODO MARE, DECALARE REGSEL cu un clock, poate pusca
                    when "000" => GRegSel <= "011"; -- BX
                    when "001" => GRegSel <= "011"; -- BX
                    when "010" => GRegSel <= "101"; -- BP
                    when "011" => GRegSel <= "101"; -- BP
                    when "100" => GRegSel <= "110"; -- SI
                    when "101" => GRegSel <= "111"; -- DI
                    when "110" => GRegSel <= "101"; -- BP
                    when "111" => GRegSel <= "011"; -- BX
                    when others => GRegSel <= "011"; -- Default to BX
                end case;
                GRegWord <= '1';
                state <= state + 1;
            elsif state=11 then
                GRegRdEn <= '1';
                TAWr <= '1';
                TAWord <= '1';
                
                case instr1(1 downto 0) is
                    when "00" => GRegSel <= "110"; -- SI
                    when "01" => GRegSel <= "111"; -- DI
                    when "10" => GRegSel <= "110"; -- SI
                    when "11" => GRegSel <= "111"; -- DI
                    when others => GRegSel <= "110";
                end case;
                if instr1(2)='0' then
                    GRegWord <= '1';
                end if;
                state <= state + 1;
            elsif state=12 then
                if instr1(2)='0' then
                    GRegRdEn <= '1';
--                    GRegWord <= '1';
                else
                    ZRdEn <= '1';
                end if;
                TBWr <= '1';
                TBWord <= '1';  
                state <= state + 1;
            elsif state=13 then -- Write Mem offset to Segment Register
                ALUEnable <= '1';
                SRegWrEnALU <= '1';
                SRegSelALU <= "101"; -- 5 = IND
                if instr1(7 downto 6)="01" or instr1(7 downto 6)="10" then
                    state <= state + 1;
                else
                    state <= 23; -- TODO to change
                end if;
            elsif state=14 then -- Load IND to TempA
                SRegRdEnALU <= '1';
                SRegSelALU <= "101";
                TAWr <= '1';
                TAWord <= '1';
                state <= state + 1;
            elsif state=15 then -- Fetch First byte
                SRegSelB <= "100";
                SRegSelC <= "000";
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=16 then
                IPInc <= '1';
                TMRd <= '1';
                IPassAddr <= '1';
                state <= state + 1;
            elsif state=17 then
                MemRdEn <= '1';
                IGetData <= '1';
                QWrEnC <= '1';
                QAddr <= "010";
                state <= state + 1;
            elsif state=18 then -- Write lower byte to TempB
                QRdEnALU <= '1';
                QAddr <= "010";
                TBWr <= '1';
                TBWord <= '1'; -- Override leftover data on upper byte
                if instr1(7 downto 6)="10" then
                    state <= state + 1; -- continue with upper displacement
                else
                    state <= 23; -- TODO change to calculation
                end if;
            elsif state=19 then -- Fetch Second Byte
                SRegSelB <= "100";
                SRegSelC <= "000";
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=20 then
                IPInc <= '1';
                TMRd <= '1';
                IPassAddr <= '1';
                state <= state + 1;
            elsif state=21 then
                MemRdEn <= '1';
                IGetData <= '1';
                QWrEnC <= '1';
                QAddr <= "011";
                state <= state + 1;
            elsif state=22 then
                QRdEnALU <= '1';
                QAddr <= "011";
                TBWr <= '1';
                TBUpper <= '1';
                state <= state + 1;
            elsif state=23 then -- Write calculation res to SegReg
                ALUEnable <= '1';
                SRegWrEnALU <= '1';
                SRegSelALU <= "101"; -- 5 = IND
                state <= state + 1;
            elsif state=24 then -- Get data from memory
                SRegSelB <= "101"; -- IND +
                SRegSelC <= "001"; -- DS
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=25 then
                TMRd <= '1';
                IPassAddr <= '1';
                MemWord <= instr0(0); -- WHY??? IDK
                state <= state + 1;
            elsif state=26 then
                MemRdEn <= '1';
                IGetData <= '1';
                SRegWrEnC <= '1';
                SRegSelC <= "110"; -- 6 - OPR
                state <= state + 1;
            elsif state=27 then 
                -- Zero out calculation registers in case of byte operations
                ZRdEn <= '1';
                TAWr <= '1';
                TBWr <= '1';
                if instr0(1)='0' then -- From CPU to Mem
                    state <= state + 1;
                else 
                    state <= 34; -- Careful
                end if;
            elsif state=28 then -- FROM CPU to Mem ====================================== 
                -- Load Mem from OPR to TempA
                SRegSelALU <= "110"; -- OPR
                SRegRdEnALU <= '1';
                TAWr <= '1';
                TAWord <= instr0(0);
                
                -- Prepare GReg
                if instr0(0)='1' then -- Word
                    GRegSel <= instr1(5 downto 3);
                else
                    GRegSel <= "0" & instr1(4 downto 3);
                    -- GRegUpper <= instr1(5);
                end if;
                if instr0(0)='0' then
                    GRegUpper <= instr1(5);
                end if;
                GRegWord <= instr0(0);
                state <= state + 1;
            elsif state=29 then -- Load Data from register
                GRegRdEn <= '1';
                TBWr <= '1';
                TBWord <= instr0(0);
                state <= state + 1;
            elsif state=30 then -- Calculate and save result to OPR
                ALUEnable <= '1';
                saveFlags <= '1';
                case instr0(7 downto 2) is
                    when "000000" => ALUFunction <= "000"; -- ADD
                    when "000100" => ALUFunction <= "010"; -- ADC
                    when "001010" => ALUFunction <= "001"; -- SUB
                    when "000110" => ALUFunction <= "011"; -- SBB
                    when "001000" => ALUFunction <= "101"; -- AND
                    when "001100" => ALUFunction <= "110"; -- XOR
                    when "000010" => ALUFunction <= "100"; -- OR
                    when "001110" => ALUFunction <= "001"; -- CMP == SUB
                    when others => ALUFunction <= "000";
                end case;
                if instr0(7 downto 2)/="001110" then
                    SRegWrEnALU <= '1';
                    SRegSelALU <= "110"; -- OPR
                    state <= state + 1;
                else
                    state <= 0; -- Don't write result if CMP
                end if;
            elsif state=31 then
                SRegSelB <= "101"; -- IND +
                SRegSelC <= "001"; -- DS
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=32 then
                TMRd <= '1';
                ISaveAddr <= '1';
                state <= state + 1;
            elsif state=33 then
                SRegSelC <= "110"; -- OPR
                SRegRdEnC <= '1';
                MemWord <= instr0(0);
                MemWrEn <= '1';
                state <= 0; -- DONE
            elsif state=34 then -- TO CPU from Mem ====================================== 
                -- Prepare GReg
                if instr0(0)='1' then -- Word
                    GRegSel <= instr1(5 downto 3);
                else
                    GRegSel <= "0" & instr1(4 downto 3);
                    GRegUpper <= instr1(5);
                end if;
                GRegWord <= instr0(0);
                state <= state + 1;
            elsif state=35 then -- Load Data from register
                GRegRdEn <= '1';
                TAWr <= '1';
                TAWord <= instr0(0);
                state <= state + 1;
            elsif state=36 then
                SRegSelALU <= "110"; -- OPR
                SRegRdEnALU <= '1';
                TBWr <= '1';
                TBWord <= instr0(0);
                state <= state + 1;
                -- Prepare GReg
                if instr0(0)='1' then -- Word
                    GRegSel <= instr1(5 downto 3);
                else
                    GRegSel <= "0" & instr1(4 downto 3);
                    GRegUpper <= instr1(5);
                end if;
            elsif state=37 then
                ALUEnable <= '1';
                saveFlags <= '1';
                case instr0(7 downto 2) is
                    when "000000" => ALUFunction <= "000"; -- ADD
                    when "000100" => ALUFunction <= "010"; -- ADC
                    when "001010" => ALUFunction <= "001"; -- SUB
                    when "000110" => ALUFunction <= "011"; -- SBB
                    when "001000" => ALUFunction <= "101"; -- AND
                    when "001100" => ALUFunction <= "110"; -- XOR
                    when "000010" => ALUFunction <= "100"; -- OR
                    when "001110" => ALUFunction <= "001"; -- CMP == SUB
                    when others => ALUFunction <= "000";
                end case;
                if instr0(7 downto 2)/="001110" then
                    GRegWrEn <= '1';
                    GRegWord <= instr0(0);
                end if;
                state <= 0; -- DONE
            end if;
        end if;
    elsif instr0(7 downto 1)="1000000" then
        if state=5 then -- Fetch second byte to Control
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=6 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            state <= state + 1;
        elsif state=7 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "001";
            state <= state + 1;
        elsif state=8 then -- Write second Byte to Control
            QRdEnCtrl <= '1';
            QAddr <= "001";
            state <= state + 1;
        elsif state=9 then
            instr1 <= Qin;
            state <= state + 1;
        elsif state=10 then -- Fetch third byte
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=11 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            state <= state + 1;
        elsif state=12 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "010";
            if instr0(0)='1' then -- Word
                state <= state + 1;
            else
                state <= 16; -- Careful
            end if;
        elsif state=13 then -- Fetch fourth byte to Control
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=14 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            state <= state + 1;
        elsif state=15 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "011";
            state <= state + 1;
        elsif instr1(7 downto 6)="11" then -- Register Mode
            if state=16 then -- Zero registers
                ZRdEn <= '1';
                TAWr <= '1';
                TBWr <= '1';
                state <= state + 1;
            elsif state=17 then -- Write lower immediate to TempB
                QAddr <= "010";
                QRdEnALU <= '1';
                TBWr <= '1';
                if instr0(0)='0' then
                    state <= 19; -- TODO change
                else -- If word
                    state <= state + 1;
                end if;
            elsif state=18 then
                QAddr <= "011"; -- Write upper immediate to TempB if the case
                QRdEnALU <= '1';
                TBWr <= '1';
                TBUpper <= '1';
                state <= state + 1;
            elsif state=19 then -- Prepare to read
                if instr0(0)='0' then -- Byte
                    GRegSel <= "0" & instr1(1 downto 0);
                    GRegUpper <= instr1(2);
                else -- Word
                    GRegSel <= instr1(2 downto 0);
                end if;
                GRegWord <= instr0(0);
                state <= state + 1;
            elsif state=20 then -- Load reg to TempA
                GRegRdEn <= '1';
                TAWr <= '1';
                TAWord <= instr0(0);
                -- Prepare reg to write
                
                state <= state + 1;
            elsif state=21 then
                ALUEnable <= '1';
                saveFlags <= '1';
                if instr0(0)='0' then -- Byte
                    GRegSel <= "0" & instr1(1 downto 0);
                    GRegUpper <= instr1(2);
                else -- Word
                    GRegSel <= instr1(2 downto 0);
                end if;
                case instr1(5 downto 3) is
                    when "000" => ALUFunction <= "000"; -- ADD
                    when "001" => ALUFunction <= "100"; -- OR
                    when "010" => ALUFunction <= "010"; -- ADC
                    when "011" => ALUFunction <= "011"; -- SBB
                    when "100" => ALUFunction <= "101"; -- AND
                    when "101" => ALUFunction <= "001"; -- SUB
                    when "110" => ALUFunction <= "110"; -- XOR
                    when "111" => ALUFunction <= "001"; -- CMP == SUB
                    when others => ALUFunction <= "000";
                end case;
                if instr1(5 downto 3)/="111" then
                    GRegWrEn <= '1';
                    GRegWord <= instr0(0);
                end if;
                state <= 0; -- DONE
            end if;
        else -- Mem modes
            if state=16 then
                case instr1(2 downto 0) is  -- TODO MARE, DECALARE REGSEL cu un clock, poate pusca
                    when "000" => GRegSel <= "011"; -- BX
                    when "001" => GRegSel <= "011"; -- BX
                    when "010" => GRegSel <= "101"; -- BP
                    when "011" => GRegSel <= "101"; -- BP
                    when "100" => GRegSel <= "110"; -- SI
                    when "101" => GRegSel <= "111"; -- DI
                    when "110" => GRegSel <= "101"; -- BP
                    when "111" => GRegSel <= "011"; -- BX
                    when others => GRegSel <= "011"; -- Default to BX
                end case;
                GRegWord <= '1';
                state <= state + 1;
            elsif state=17 then
                GRegRdEn <= '1';
                TAWr <= '1';
                TAWord <= '1';
                
                case instr1(1 downto 0) is
                    when "00" => GRegSel <= "110"; -- SI
                    when "01" => GRegSel <= "111"; -- DI
                    when "10" => GRegSel <= "110"; -- SI
                    when "11" => GRegSel <= "111"; -- DI
                    when others => GRegSel <= "110";
                end case;
                if instr1(2)='0' then
                    GRegWord <= '1';
                end if;
                state <= state + 1;
            elsif state=18 then
                if instr1(2)='0' then
                    GRegRdEn <= '1';
--                    GRegWord <= '1';
                else
                    ZRdEn <= '1';
                end if;
                TBWr <= '1';
                TBWord <= '1';  
                state <= state + 1;
            elsif state=19 then -- Write Mem offset to Segment Register
                ALUEnable <= '1';
                SRegWrEnALU <= '1';
                SRegSelALU <= "101"; -- 5 = IND
                if instr1(7 downto 6)="01" or instr1(7 downto 6)="10" then
                    state <= state + 1;
                else
                    state <= 29; -- TODO to change
                end if;
            elsif state=20 then -- Load IND to TempA
                SRegRdEnALU <= '1';
                SRegSelALU <= "101";
                TAWr <= '1';
                TAWord <= '1';
                state <= state + 1;
            elsif state=21 then -- Fetch First byte
                SRegSelB <= "100";
                SRegSelC <= "000";
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=22 then
                IPInc <= '1';
                TMRd <= '1';
                IPassAddr <= '1';
                state <= state + 1;
            elsif state=23 then
                MemRdEn <= '1';
                IGetData <= '1';
                QWrEnC <= '1';
                QAddr <= "100";
                state <= state + 1;
            elsif state=24 then -- Write lower byte to TempB
                QRdEnALU <= '1';
                QAddr <= "100";
                TBWr <= '1';
                TBWord <= '1'; -- Override leftover data on upper byte
                if instr1(7 downto 6)="10" then
                    state <= state + 1; -- continue with upper displacement
                else
                    state <= 29; -- TODO change to calculation
                end if;
            elsif state=25 then -- Fetch Second Byte
                SRegSelB <= "100";
                SRegSelC <= "000";
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=26 then
                IPInc <= '1';
                TMRd <= '1';
                IPassAddr <= '1';
                state <= state + 1;
            elsif state=27 then
                MemRdEn <= '1';
                IGetData <= '1';
                QWrEnC <= '1';
                QAddr <= "101";
                state <= state + 1;
            elsif state=28 then
                QRdEnALU <= '1';
                QAddr <= "101";
                TBWr <= '1';
                TBUpper <= '1';
                state <= state + 1;
            elsif state=29 then -- Write calculation res to SegReg
                ALUEnable <= '1';
                SRegWrEnALU <= '1';
                SRegSelALU <= "101"; -- 5 = IND
                state <= state + 1;
            elsif state=30 then -- Get data from memory
                SRegSelB <= "101"; -- IND +
                SRegSelC <= "001"; -- DS
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=31 then
                TMRd <= '1';
                IPassAddr <= '1';
                MemWord <= instr0(0); -- WHY??? IDK
                state <= state + 1;
            elsif state=32 then
                MemRdEn <= '1';
                IGetData <= '1';
                SRegWrEnC <= '1';
                SRegSelC <= "110"; -- 6 - OPR
                state <= state + 1;
            elsif state=33 then 
                -- Zero out calculation registers in case of byte operations
                ZRdEn <= '1';
                TAWr <= '1';
                TBWr <= '1';
                state <= state + 1;
            elsif state=34 then
                SRegSelALU <= "110"; -- OPR
                SRegRdEnALU <= '1';
                TAWr <= '1';
                TAWord <= instr0(0);
                state <= state + 1;
            elsif state=35 then
                QAddr <= "010"; -- Lower byte of immediate
                QRdEnALU <= '1';
                TBWr <= '1';
                if instr0(0)='0' then -- byte
                    state <= 37;
                else
                    state <= state + 1; -- word
                end if;
            elsif state=36 then
                QAddr <= "011"; -- Upper byte of immediate
                QRdEnALU <= '1';
                TBWr <= '1';
                TBUpper <= '1';
                state <= state + 1;
            elsif state=37 then
                ALUEnable <= '1';
                saveFlags <= '1';
                case instr1(5 downto 3) is
                    when "000" => ALUFunction <= "000"; -- ADD
                    when "001" => ALUFunction <= "100"; -- OR
                    when "010" => ALUFunction <= "010"; -- ADC
                    when "011" => ALUFunction <= "011"; -- SBB
                    when "100" => ALUFunction <= "101"; -- AND
                    when "101" => ALUFunction <= "001"; -- SUB
                    when "110" => ALUFunction <= "110"; -- XOR
                    when "111" => ALUFunction <= "001"; -- CMP == SUB
                    when others => ALUFunction <= "000";
                end case;
                if instr1(5 downto 3)/="111" then
                    SRegWrEnALU <= '1';
                    SRegSelALU <= "110"; -- OPR
                    state <= state + 1;
                else
                    state <= 0; -- Don't write result if CMP
                end if;
            elsif state=38 then
                SRegSelB <= "101"; -- IND +
                SRegSelC <= "001"; -- DS
                SRegRdEnB <= '1';
                SRegRdEnC <= '1';
                state <= state + 1;
            elsif state=39 then
                TMRd <= '1';
                ISaveAddr <= '1';
                state <= state + 1;
            elsif state=40 then
                SRegSelC <= "110"; -- OPR
                SRegRdEnC <= '1';
                MemWord <= instr0(0);
                MemWrEn <= '1';
                state <= 0; -- DONE
            end if;
        end if;
    elsif instr0="11101001" or instr0="11101011" then
        if state=5 then -- Fetch lower immediate
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=6 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            state <= state + 1;
        elsif state=7 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "001";
            if instr0(1)='0' then -- Word immediate
                state <= state + 1;
            else 
                state <= 11; -- Careful
            end if;
        elsif state=8 then -- Fetch upper immediate
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=9 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            state <= state + 1;
        elsif state=10 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "010";
            state <= state + 1;
        elsif state=11 then -- Write IP to TempA
            SRegSelALU <= "100"; -- IP
            SRegRdEnALU <= '1';
            TAWR <= '1';
            TAWord <= '1';
            state <= state + 1;
        elsif state=12 then -- Write lower immediate to TempB + override upper bytes
            QAddr <= "001";
            QRdEnALU <= '1';
            TBWr <= '1';
            TBWord <= '1';
            if instr0(1)='0' then -- Word
                state <= state + 1;
            else
                state <= 14; -- TODO change
            end if;
        elsif state=13 then -- Write upper immediate to TempB
            QAddr <= "010";
            QRdEnALU <= '1';
            TBWr <= '1';
            TBUpper <= '1';
            state <= state + 1;
        elsif state=14 then
            ALUEnable <= '1';
            SRegSelALU <= "100";
            SRegWrEnALU <= '1';
            state <= 0; -- DONE?
        end if;
    elsif instr0="01110100" or instr0="01111111" then
        if state=5 then -- Fetch displacement byte
            SRegSelB <= "100";
            SRegSelC <= "000";
            SRegRdEnB <= '1';
            SRegRdEnC <= '1';
            state <= state + 1;
        elsif state=6 then
            IPInc <= '1';
            TMRd <= '1';
            IPassAddr <= '1';
            
            if instr0="01110100" and zero='1' then -- JE/JZ
                state <= state + 1; -- Jump
            elsif instr0="01111111" and sign=overflow and zero='0' then -- JNLE/JG
                state <= state + 1;
            else
                state <= 0; -- DONE
            end if;
        elsif state=7 then
            MemRdEn <= '1';
            IGetData <= '1';
            QWrEnC <= '1';
            QAddr <= "001";
            
            -- Write IP to TempA
            SRegSelALU <= "100"; -- IP
            SRegRdEnALU <= '1';
            TAWr <= '1';
            TAWord <= '1';
            
            state <= state + 1;
        elsif state=8 then -- Write Displacement byte to control
            QRdEnCtrl <= '1';
            QAddr <= "001";
            state <= state + 1;
        elsif state=9 then
            instr1 <= Qin;
            state <= state + 1;
        elsif state=10 then -- Write displacement to ALUBUS, according to if positive or negative
            ZRdEn <= '1';
            if instr1(7)='1' then
                ZVal <= x"FF" & instr1;
            else
                ZVal <= x"00" & instr1;
            end if;
            TBWr <= '1';
            TBWord <= '1';
            state <= state + 1;
        elsif state=11 then
            ALUEnable <= '1';
            SRegSelALU <= "100"; -- IP
            SRegWrEnALU <= '1';
            state <= 0; -- DONE
        end if;
    end if;
end if;
    
end process;

end Behavioral;
