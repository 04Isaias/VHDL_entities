-- November 21, 2026
-- Isaias M Ramirez
-- The circuit describes a decimal resetwatch
-- The resetwatch can count from 00.0 to 99.9[s]
-- Each decimal digit is output in BCD format
-- This design defaults to be used with a 50[MHz] input clock
-- gDVSR is made a generic so that the resetwatch is generic to the clk used
-- gDVSR is 1 ms in nano seconds, so 1[ms] = gDVSR = 1/f * k 
-- Where constant k can be solved for if the frequecy of the clock is known.
-- The design is derived from:
-- FGA Prototyping by VHDL Examples Second Edition - Pong P. Chu
library IEEE; 
use IEEE.std_logic_1164.all;
use IEEE.NUMERIC_STD.all;

entity enhanced_stopwatch is
    generic (
        gDVSR : integer := 1_000_000
    );
    port(
        clk          :   in  STD_LOGIC;
        start, reset :   in  STD_LOGIC;
        d2, d1, d0   :   out STD_LOGIC_VECTOR ( 3 downto 0)
    );
end enhanced_stopwatch;

architecture sequential of enhanced_stopwatch is
    signal sMs_Reg, sMs_Next : unsigned ( 23 downto 0 );
    signal sD2_Reg, sD2_Next : unsigned ( 3 downto 0 );
    signal sD1_Reg, sD1_Next : unsigned ( 3 downto 0 );
    signal sD0_Reg, sD0_Next : unsigned ( 3 downto 0 );
    signal sD2_En,  sD1_En,  sD0_En : std_logic;
    signal sMs_Tick, sD1_Tick, sD0_Tick : std_logic;
begin
    --Register
    process (clk)
    begin
        if (rising_edge(clk)) then
            sMs_Reg <= sMs_Next;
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
    -- 10 sec counter
    sD2_En <= '1'     when sMs_Tick = '1' AND sD0_Tick = '1' AND sD1_Tick = '1' else '0';
    sD2_Next <= 
        "0000"        when reset = '1' OR (sD2_En = '1' and sD2_Reg = 9) else
        sD2_Reg + 1   when sD2_En = '1' else
        sD2_Reg;
    -- Output logic
    d2 <= std_logic_vector(sD2_Reg);
    d1 <= std_logic_vector(sD1_Reg);
    d0 <= std_logic_vector(sD0_Reg);
end architecture sequential;