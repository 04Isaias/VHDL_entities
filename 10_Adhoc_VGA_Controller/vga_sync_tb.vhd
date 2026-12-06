-- November 27, 2026
-- Isaias M Ramirez
-- This is the simulation testbench for the parking_occupancy_system
-- it exercises both they counter and statemachine to verify desired behavior.
-- this file does not contain synthesizable code. 

library IEEE; 
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use std.env.all;

entity vga_sync_tb is 
end entity vga_sync_tb;

architecture testbench of vga_sync_tb is
    -- Components
    component vga_sync is 
    generic ( 
        CD            : integer := 12; -- color depth
        COUNTER_WIDTH : integer := 11
        ); 
    port (
        clk, reset      : in  std_logic; 
        --stream input
        vga_si_rgb      : in  std_logic_vector(CD-1 downto 0); 
        -- to vga monitor
        hsync           : out std_logic;
        vsync           : out std_logic;
        rgb             : out std_logic_vector(CD-1 downto 0);
        --frame counter output
        hc, vc          : out std_logic_vector(COUNTER_WIDTH-1 downto 0)
    );
    end component vga_sync;
    -- Constants
    constant cCOUNTER_BITS : integer := 11;
    constant cCOLOR_DEPTH  : integer := 12;
    constant cCLK_PERIOD   : time    := 20 ns; -- 1/f where f = 50Mhz 
    -- Signals
    signal sClk            : STD_LOGIC := '1';
    signal sReset          : STD_LOGIC;
    signal sColor_in       : STD_LOGIC_VECTOR (cCOLOR_DEPTH - 1 downto 0);
    signal sColor_out      : STD_LOGIC_VECTOR (cCOLOR_DEPTH - 1 downto 0);
    signal sHsync          : STD_LOGIC;
    signal sVsync          : STD_LOGIC;
    signal sHcounter       : STD_LOGIC_VECTOR (cCOUNTER_BITS-1 downto 0);
    signal sVcounter       : STD_LOGIC_VECTOR (cCOUNTER_BITS-1 downto 0);
    -- procedures
    procedure reset(
        signal reset : out STD_LOGIC
    ) is 
    begin
        reset <= '1';
        wait for cCLK_PERIOD * 3;
        reset <= '0';
    end procedure;

begin
    
    -- Connect up the DUT
    DUT : vga_sync 
    generic map (
        CD => cCOLOR_DEPTH,
        COUNTER_WIDTH => cCOUNTER_BITS
    )
    port map(
        clk         => sClk,
        reset       => sReset,
        vga_si_rgb  => sColor_in,
        hsync       => sHsync,
        vsync       => sVsync,
        rgb         => sColor_out,
        hc          => sHcounter, 
        vc          => sVcounter
    );

    --clock generation
    sClk <= NOT sClk after cCLK_PERIOD/2;

    sim_duration : process 
    begin
        wait for cCLK_PERIOD * 8800;
        stop;
    end process sim_duration;

    -- outputs
    sColor_in <= B"1111_1111_1111"; -- video stream
    stimulus     : process
    begin
        reset(sReset);
        wait for cCLK_PERIOD * 4400;
    end process;

end architecture testbench;