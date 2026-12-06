-- December 5, 2026
-- Isaias M Ramirez
-- This circuit is a VGA controller design
-- The circuit is based off of the one found in "fpga prototyping by VHDL examples - Pong P. Chu"

library IEEE; 
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity vga_sync is 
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
end entity vga_sync;

architecture hybrid_arch of vga_sync is
    constant HD : integer := 640;        -- horizontal display area
    constant HF : integer := 16;         -- h. front porch
    constant HB : integer := 48;         -- h. back porch
    constant HR : integer := 96;         -- h. retrace
    constant HT : integer := HD+HF+HB+HR;-- h. total (800)
    constant VD : integer := 480;        -- vertical display area
    constant VF : integer := 10;         -- v. front porch
    constant VB : integer := 33;         -- v. back porch
    constant VR : integer := 2;          -- v. retrace
    constant VT : integer := VD+VF+VB+VR;-- v. total (525)
    -- sync counter and signals
    signal x,y         : unsigned (COUNTER_WIDTH-1 downto 0);
    signal hcount      : std_logic_vector (COUNTER_WIDTH-1 downto 0);
    signal vcount      : std_logic_vector (COUNTER_WIDTH-1 downto 0);
    signal hsync_i     : std_logic;
    signal vsync_i     : std_logic;
    signal video_on_i  : std_logic;
    signal q_reg       : std_logic;
    signal tick_25M    : std_logic;
begin
    -- 25M Hz pixel tick generation
    clk_gen_cnt : process(clk)
    begin
        if(rising_edge(clk)) then
            if(reset = '1') then
                q_reg <= '0';
            else
                q_reg <= not q_reg;
            end if;
        end if;
    end process clk_gen_cnt;
    tick_25M <= q_reg;
    -- instantiate frame counter
    counter_unit : entity work.frame_counter
        generic map(
            HMAX          => HT,
            VMAX          => VT,
            COUNTER_WIDTH => COUNTER_WIDTH
        )
        port map(
            clk         => clk,
            reset       => reset,
            inc         => tick_25M,
            sync_clr    => '0',
            hcount      => hcount,
            vcount      => vcount,
            frame_start => open,
            frame_end   => open
        );
    x  <= unsigned(hcount);
    y  <= unsigned(vcount);
    hc <= hcount;
    vc <= vcount;
    -- horizontal sync decoding
    hsync_i   <= '0' when ((x >= HD+HF)) AND (x <= (HD+HF+HR-1)) else '1';
    -- vertical sync decoding
    vsync_i   <= '0' when ((y >= VD+VF)) AND (y <= (VD+VF+VR-1)) else '1';
    -- display on/off
    video_on_i <= '1' when (x < HD) AND (y < VD) else '0';
    -- buffered output to vga monitor
    buff_proc : process(clk) 
    begin
        if(rising_edge(clk)) then
            vsync <= vsync_i;
            hsync <= hsync_i;
            if (video_on_i = '1') then
                rgb <= vga_si_rgb;
            else
                rgb <= (others => '0'); -- black when off
            end if;
        end if;
    end process buff_proc;
    

end architecture hybrid_arch;