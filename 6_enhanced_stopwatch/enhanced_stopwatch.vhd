-- November 21, 2026
-- Isaias M Ramirez
-- The circuit describes a decimal stopwatch
-- The enhanced stopwatch can count from 0.00.0 to 9.59.9 in M.SS.mS
-- Each decimal digit is output in seperate 4 bit number
-- This design defaults to be used with a 50[MHz] input clock
-- gDVSR is made a generic so that the stopwatch is generic to the clk used
-- gDVSR is 1 ms in nano seconds, so 1[ms] = gDVSR = 1/f * k 
-- Where constant k can be solved for if the frequecy of the clock is known.
-- The design is derived from:
-- FGA Prototyping by VHDL Examples Second Edition - Pong P. Chu
library IEEE; 
use IEEE.std_logic_1164.all;
use IEEE.NUMERIC_STD.all;

entity enhanced_stopwatch is
    generic (
        gDVSR : integer := 5_000_000
    );
    port(
        clk                    :   in  STD_LOGIC;
        start, reset, count_up :   in  STD_LOGIC;
        d3, d2, d1, d0         :   out STD_LOGIC_VECTOR ( 3 downto 0)
    );
end enhanced_stopwatch;

architecture sequential of enhanced_stopwatch is
    --signals
    signal sMs_Reg,    sMs_Next      : unsigned ( 23 downto 0 );
    signal sD3_Reg,    sD3_Next      : unsigned ( 3 downto 0 );
    signal sD2_Reg,    sD2_Next      : unsigned ( 3 downto 0 );
    signal sD1_Reg,    sD1_Next      : unsigned ( 3 downto 0 );
    signal sD0_Reg,    sD0_Next      : unsigned ( 3 downto 0 );
    signal sD3_Reg_CD, sD2_Reg_CD, 
           sD1_Reg_CD, sD0_Reg_CD    : unsigned ( 3 downto 0 );
    signal sD3_En, sD2_En, 
           sD1_En,  sD0_En           : std_logic;
    signal sMs_Tick, sD2_Tick,
           sD1_Tick, sD0_Tick        : std_logic;
begin
    --Register
    process (clk)
    begin
        if (rising_edge(clk)) then
            sMs_Reg <= sMs_Next;
            sD3_Reg <= sD3_Next;
            sD2_Reg <= sD2_Next;
            sD1_Reg <= sD1_Next;
            sD0_Reg <= sD0_Next;
        end if;
    end process;
    -- next-state logic
    -- 0.1 sec tick generator: mod - DVSR
    sMs_Next <= 
        (others=>'0') when reset = '1' OR (sMs_Reg=gDVSR AND start='1') else
        sMs_Reg + 1   when start = '1' else
        sMs_Reg;
    sMs_Tick <= '1'   when sMs_Reg = gDVSR else '0';
    -- 0.1 sec counter    
    sD0_En <= '1'     when sMs_Tick = '1' else '0';
    sD0_Next <= 
        "0000"        when reset = '1' OR (sD0_En = '1' and sD0_Reg = 9) else
        sD0_Reg + 1   when sD0_En = '1' else
        sD0_Reg;
    sD0_Tick <= '1'   when sD0_Reg = 9 else '0';
    -- 1 sec counter
    sD1_En <= '1'     when sMs_Tick = '1' AND sD0_Tick = '1' else '0';
    sD1_Next <= 
        "0000"        when reset = '1' OR (sD1_En = '1' and sD1_Reg = 9) else
        sD1_Reg + 1   when sD1_En = '1' else
        sD1_Reg;
    sD1_Tick <= '1'   when sD1_Reg = 9 else '0';
    -- 10's place sec counter
    sD2_En <= '1'     when sMs_Tick = '1' AND sD0_Tick = '1' AND sD1_Tick = '1' else '0';
    sD2_Next <= 
        "0000"         when reset = '1' OR (sD2_En = '1' and sD2_Reg = 5) else
        sD2_Reg + 1   when sD2_En = '1' else
        sD2_Reg;
    sD2_Tick <= '1'   when sD2_reg = 5 else '0';
    -- min counter
    sD3_En <= '1'     when sMs_Tick = '1' AND sD0_Tick = '1' AND sD1_Tick = '1'AND sD2_Tick = '1' else '0';
    sD3_Next <= 
        "0000"         when reset = '1' OR (sD3_En = '1' and sD3_Reg = 9) else
        sD3_Reg + 1   when sD3_En = '1' else
        sD3_Reg;
    -- Count down logic
    sD3_Reg_CD <= 9 - sD3_reg;
    sD2_Reg_CD <= 5 - sD2_reg;
    sD1_Reg_CD <= 9 - sD1_reg;
    sD0_Reg_CD <= 9 - sD0_reg;
    -- Output logic
    d3 <= 
        std_logic_vector(sD3_Reg) when count_up = '1' else
        std_logic_vector(sD3_Reg_CD) when count_up = '0' else
        (others=>'0');
    d2 <= 
        std_logic_vector(sD2_Reg) when count_up = '1' else
        std_logic_vector(sD2_Reg_CD) when count_up = '0' else
        (others=>'0');
    d1 <= 
        std_logic_vector(sD1_Reg) when count_up = '1' else
        std_logic_vector(sD1_Reg_CD) when count_up = '0' else
        (others=>'0');
    d0 <= 
        std_logic_vector(sD0_Reg) when count_up = '1' else
        std_logic_vector(sD0_Reg_CD) when count_up = '0' else
        (others=>'0');
end architecture sequential;