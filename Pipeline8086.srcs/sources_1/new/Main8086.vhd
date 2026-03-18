----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 12/13/2025 09:24:55 PM
-- Design Name: 
-- Module Name: Main8086 - Behavioral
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

entity Main8086 is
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
end Main8086;

architecture Behavioral of Main8086 is

component MemoryFileBytes is
    Port(
        addr: in std_logic_vector(19 downto 0);
        memOut: out std_logic_vector(15 downto 0);
        
        clk: in std_logic;
        WrEn: in std_logic;
        RdEn: in std_logic;
        word: in std_logic;
        
        WrData: in std_logic_vector(15 downto 0)
    );
end component;
component MemoryInterface is
    Port(
        cBus: inout std_logic_vector(19 downto 0);
        
        addrToMem: out std_logic_vector(19 downto 0);
        dataToMem: out std_logic_vector(15 downto 0);
        dataFromMem: in std_logic_vector(15 downto 0);
        
        clk: in std_logic;
        saveAddr: in std_logic;
        passAddr: in std_logic;
        getData: in std_logic
    );
end component;
component SegmentRegisterFile is
    Port(
        regSelALU: in std_logic_vector(2 downto 0);
        regSelB: in std_logic_vector(2 downto 0);
        regSelC: in std_logic_vector(2 downto 0);
        aluBus: inout std_logic_vector(15 downto 0);
        bBus: out std_logic_vector(15 downto 0);
        cBus: inout std_logic_vector(19 downto 0);
        
        Qaddr: in std_logic_vector(2 downto 0);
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
end component;
component GeneralRegisterFIle is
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
end component;
component TempReg is
    Port(
        clk: in std_logic;
        
        wr: in std_logic;
        word: in std_logic;
        upper: in std_logic;
        
        din: in std_logic_vector(15 downto 0);
        dout: out std_logic_vector(15 downto 0)
    );
end component;
component ALU is
    Port(
        input1: in std_logic_vector(15 downto 0);
        input2: in std_logic_vector(15 downto 0);
        output: out std_logic_vector(15 downto 0);
        
        enable: in std_logic;
        
        func: in std_logic_vector(2 downto 0);
        
        cin: in std_logic;
        zero: out std_logic;
        carryOut: out std_logic;
        sign: out std_logic;
        overflow: out std_logic
    );
end component;
component MemAddrGenerator is
    Port(
        offset: in std_logic_vector(15 downto 0);
        segment_reg: in std_logic_vector(15 downto 0);
        
        physical_addr: out std_logic_vector(19 downto 0)
    );
end component;
component AddrTempReg is
    Port(
        clk: in std_logic;
        
        rd: in std_logic;
        
        din: in std_logic_vector(19 downto 0);
        dout: out std_logic_vector(19 downto 0)
    );
end component;
component Zeroer is
    Port(
        aluBus: out std_logic_vector(15 downto 0);
        ZVal: in std_logic_vector(15 downto 0);
        RdEn: in std_logic
    );
end component;
component FlagRegister is
    Port(
        clk: in std_logic;
        fout: out std_logic_vector(15 downto 0);
        zero: in std_logic;
        carry: in std_logic;
        sign: in std_logic;
        overflow: in std_logic;
        
        saveFlags: in std_logic
    );
end component;
component MainControl is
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
end component;

-- signal IP, AX: std_logic_vector(15 downto 0);

-- Buses
signal ALUBUS, BBUS: std_logic_vector(15 downto 0);
signal CBUS: std_logic_vector(19 downto 0);
signal QBUS: std_logic_vector(7 downto 0);

-- Inter-Component signals
signal MEMAddr: std_logic_vector(19 downto 0);
signal MEMDataTo, MEMDataFrom: std_logic_vector(15 downto 0);

signal TempA, TempB: std_logic_vector(15 downto 0);
signal TempAddr: std_logic_vector(19 downto 0);

signal ZVal: std_logic_vector(15 downto 0);

-- Controls
signal MemWrEn, MemRdEn, MemWord: std_logic;
signal ISaveAddr, IPassAddr, IGetData: std_logic;
signal SRegWrEnALU, SRegRdEnALU, QRdEnALU, SRegRdEnB, SRegWrEnC, SRegRdEnC, QWrEnC, QRdEnC, QRdEnCtrl, IPInc: std_logic;
signal SRegSelALU, SRegSelB, SRegSelC, QAddr: std_logic_vector(2 downto 0);
signal GRegWrEn, GRegRdEn, GRegWord, GRegUpper: std_logic;
signal GRegSel: std_logic_vector(2 downto 0);
signal TAWr, TAWord, TAUpper, TBWr, TBWord, TBUpper, TMRd, ZRdEn: std_logic;
signal ALUEnable: std_logic;
signal ALUFunction: std_logic_vector(2 downto 0);

signal zero, carry, sign, overflow, saveFlags: std_logic;
signal Flags: std_logic_vector(15 downto 0);

begin

ALU_BUS <= ALUBUS;
B_BUS <= BBUS;
C_BUS <= CBUS;
Q_BUS <= QBUS;

MEMADDRESS <= MEMAddr;
MEMDATA <= MEMDataTo;

ALUA <= TempA;
ALUB <= TempB;
GENREGSEL <= GREGSEL;
FLAGREG <= Flags;

MEM: MemoryFileBytes port map(
    addr => MEMAddr,
    memOut => MEMDataFrom,
    
    clk => clk,
    WrEn => MemWrEn,
    RdEn => MemRdEn,
    word => MemWord,
    
    WrData => MEMDataTo
);

MEM_INTER: MemoryInterface port map(
    cBus => CBUS,
        
    addrToMem => MEMAddr,
    dataToMem => MEMDataTo,
    dataFromMem => MEMDataFrom,
    
    clk => clk,
    saveAddr => ISaveAddr,
    passAddr => IPassAddr,
    getData => IGetData
);

SEGREG: SegmentRegisterFile port map(
    regSelALU => SRegSelALU,
    regSelB => SRegSelB,
    regSelC => SRegSelC,
    aluBus => ALUBUS,
    bBus => BBUS,
    cBus => CBUS,
    
    Qaddr => QAddr,
    Qout => QBUS,
    IPinc => IPInc,
    QRdEnALU => QRdEnALU,
    QWrEnC => QWrEnC,
    QRdEnC => QRdEnC,
    QRdEnCtrl => QRdEnCtrl,
    
    clk => clk,
    WrEnALU => SRegWrEnALU,
    RdEnALU => SRegRdEnALU,
    RdEnB => SRegRdEnB,
    WrEnC => SRegWrEnC,
    RdEnC => SRegRdEnC,
    
    IPout => IP,
    INDout => IND
);

GENREG: GeneralRegisterFile port map(
    regSel => GRegSel,
    regBus => ALUBUS,
    
    word => GRegWord,
    upper => GRegUpper,
    
    clk => clk,
    WrEn => GRegWrEn,
    RdEn => GRegRdEn,
    
    AXout => AX,
    CXout => CX,
    DXout => DX,
    BXout => BX
);

TMPA: TempReg port map(
    clk => clk,
    wr => TAWr,
    word => TAWord,
    upper => TAUpper,
    
    din => ALUBUS,
    dout => TempA
);
TMPB: TempReg port map(
    clk => clk,
    wr => TBWr,
    word => TBWord,
    upper => TBUpper,
    
    din => ALUBUS,
    dout => TempB
);

ALUX: ALU port map(
    input1 => TempA,
    input2 => TempB,
    output => ALUBUS,
    
    enable => ALUEnable,
    
    func => ALUFunction,
    
    cin => flags(0),
    zero => zero,
    carryOut => carry,
    sign => sign,
    overflow => overflow
);

ADDRGEN: MemAddrGenerator port map( -- TODO : To check
    offset => BBUS, 
    segment_reg => CBUS(15 downto 0),
    
    physical_addr => TempAddr
);

TMPADDR: AddrTempReg port map(
    clk => clk,
    
    rd => TMRd,
    
    din => TempAddr,
    dout => CBUS
);

ZEROS: Zeroer port map(
    aluBus => ALUBUS,
    ZVal => ZVal,
    RdEn => ZRdEn
);

FLAGSX: FlagRegister port map(
    clk => clk,
    fout => flags,
    zero => zero,
    carry => carry,
    sign => sign,
    overflow => overflow,
    
    saveFlags => saveFlags
);

CTRL: MainControl port map(
    Qin => QBUS,
    MemWrEn => MemWrEn,
    MemRdEn => MemRdEn,
    MemWord => MemWord,
    ISaveAddr => ISaveAddr,
    IPassAddr => IPassAddr,
    IGetData => IGetData,
    SRegSelALU => SRegSelALU,
    SRegSelB => SRegSelB,
    SRegSelC => SRegSelC,
    SRegWrEnALU => SRegWrEnALU,
    SRegRdEnALU => SRegRdEnALU,
    QRdEnALU => QRdEnALU,
    SRegRdEnB => SRegRdEnB,
    SRegWrEnC => SRegWrEnC,
    SRegRdEnC => SRegRdEnC,
    QWrEnC => QWrEnC,
    QRdEnC => QRdEnC,
    QRdEnCtrl => QRdEnCtrl,
    QAddr => QAddr,
    IPInc => IPInc,
    GRegSel => GRegSel,
    GRegWrEn => GRegWrEn,
    GRegRdEn => GRegRdEn,
    GRegWord => GRegWord,
    GRegUpper => GRegUpper,
    TAWr => TAWr,
    TAWord => TAWord,
    TAUpper => TAUpper,
    TBWr => TBWr,
    TBWord => TBWord,
    TBUpper => TBUpper,
    ALUEnable => ALUEnable,
    ALUFunction => ALUFunction,
    TMRd => TMRd,
    ZVal => ZVal,
    ZRdEn => ZRdEn,
    
    clk => clk,
    zero => flags(6),
    carry => flags(0),
    sign => flags(7),
    overflow => flags(11),
    saveFlags => saveFlags,
    
    instr0out => INSTR0,
    stateOut => STATE
);

end Behavioral;
