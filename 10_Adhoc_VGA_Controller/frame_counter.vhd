-- December 5, 2026
-- Isaias M Ramirez
-- This circuit is a frame counter inteded to be used in a VGA controller design
-- The circuit is based off of the one found in "fpga prototyping by VHDL examples - Pong P. Chu"

library IEEE; 
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity frame_counter is
    generic(
        HMAX                : integer := 640;
        VMAX                : integer := 480;
        COUNTER_WIDTH       : integer := 11
    );
    port(
        clk, reset          : in  std_logic;
        inc                 : in  std_logic;
        sync_clr            : in  std_logic;
        hcount              : out std_logic_vector (COUNTER_WIDTH-1 downto 0);
        vcount              : out std_logic_vector (COUNTER_WIDTH-1 downto 0);
        frame_start         : out std_logic;
        frame_end           : out std_logic
    );
end frame_counter;

architecture counter_arch of frame_counter is 
    signal hc_reg, hc_next : unsigned (COUNTER_WIDTH-1 downto 0);
    signal vc_reg, vc_next : unsigned (COUNTER_WIDTH-1 downto 0);
begin
    -- horizontal and vertical pixel counters
    -- registers
    reg_proc : process(clk) 
    begin
        if (rising_edge(clk)) then
            if(sync_clr = '1' or reset = '1') then
                vc_reg <= (others => '0');
                hc_reg <= (others => '0');
            else 
                vc_reg <= vc_next;
                hc_reg <= hc_next;
            end if;
        end if;
    end process reg_proc;
    -- next-state logic for counters
    -- horz counter logic
    hc_logic : process (all)
    begin
        if(inc = '1') then
            if hc_reg = (HMAX - 1) then
                hc_next <= (others => '0');
            else
                hc_next <= hc_reg + 1;
            end if;
        else
            hc_next <= hc_reg;
        end if;
    end process hc_logic;
    -- vert counter logic
    vc_logic : process (all)
    begin
        if(inc = '1') AND hc_reg = (HMAX-1) then
            if vc_reg = (VMAX - 1) then
                vc_next <= (others => '0');
            else
                vc_next <= vc_reg + 1;
            end if;
        else
            vc_next <= vc_reg;
        end if;
    end process vc_logic;
    -- outputs
    hcount         <= std_logic_vector(hc_reg);
    vcount         <= std_logic_vector(vc_reg);
    frame_start    <= '1' when vc_reg = 0 and hc_reg = 0 else '0';
    frame_end      <= '1' when vc_reg = (VMAX-1) AND hc_reg = (HMAX-1) else '0';
end architecture counter_arch;