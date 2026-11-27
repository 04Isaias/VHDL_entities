-- November 27, 2026
-- Isaias M Ramirez
-- This is the simulation testbench for the parking_occupancy_system
-- it exercises both they counter and statemachine to verify desired behavior.
-- this file does not contain synthesizable code. 

library IEEE; 
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
use std.env.all;

entity parking_occupancy_sys_tb is 
end entity parking_occupancy_sys_tb;

architecture testbench of parking_occupancy_sys_tb is
    -- Components
    component parking_occupancy_sys is 
    generic(
        gCOUNTER_BITS : integer;
        gMAX_COUNT    : integer 
    );
    port(
        clk           : in  STD_LOGIC;
        reset         : in  STD_LOGIC;
        sensor_a      : in  STD_LOGIC;
        sensor_b      : in  STD_LOGIC;

        error         : out STD_LOGIC;
        vehicle_count : out STD_LOGIC_VECTOR(gCOUNTER_BITS -1 downto 0)
    );
    end component parking_occupancy_sys;
    -- Constants
    constant cCOUNTER_BITS : integer := 7;
    constant cMAX_COUNT    : integer := 100;
    constant cCLK_PERIOD   : time    := 20 ns; -- 1/f where f = 50Mhz 
    -- Signals
    signal sClk            : STD_LOGIC := '1';
    signal sReset          : STD_LOGIC;
    signal sSensor_a       : STD_LOGIC;
    signal sSensor_b       : STD_LOGIC;
    signal sError          : STD_LOGIC;
    signal sCar_cnt        : STD_LOGIC_VECTOR(cCOUNTER_BITS - 1 downto 0);
    -- procedures
    procedure reset(
        signal reset : out STD_LOGIC
    ) is 
    begin
        reset <= '1';
        wait for cCLK_PERIOD * 3;
        reset <= '0';
    end procedure;

    procedure car_enters(
        signal sensor_a : out STD_LOGIC;
        signal sensor_b : out STD_LOGIC
    ) is
    begin
        sensor_a <= '1';
        sensor_b <= '0';
        wait for cCLK_PERIOD * 2;
        sensor_a <= '1';
        sensor_b <= '1';
        wait for cCLK_PERIOD * 2;
        sensor_a <= '0';
        sensor_b <= '1';
        wait for cCLK_PERIOD * 2;
        sensor_a <= '0';
        sensor_b <= '0';
        wait for cCLK_PERIOD * 2;
    end procedure;

    procedure car_leaves(
        signal sensor_a : out STD_LOGIC;
        signal sensor_b : out STD_LOGIC
    ) is
    begin
        sensor_a <= '0';
        sensor_b <= '1';
        wait for cCLK_PERIOD * 2;
        sensor_a <= '1';
        sensor_b <= '1';
        wait for cCLK_PERIOD * 2;
        sensor_a <= '1';
        sensor_b <= '0';
        wait for cCLK_PERIOD * 2;
        sensor_a <= '0';
        sensor_b <= '0';
        wait for cCLK_PERIOD * 2;
    end procedure;

begin
    
    -- Connect up the DUT
    DUT : parking_occupancy_sys 
    generic map (
        gCOUNTER_BITS => cCOUNTER_BITS,
        gMAX_COUNT    => cMAX_COUNT
    )
    port map(
        clk => sClk,
        reset => sReset,
        sensor_a => sSensor_a,
        sensor_b => sSensor_b,
        error => sError,
        vehicle_count => sCar_cnt
    );
    
    --clock generation
    sClk <= NOT sClk after cCLK_PERIOD/2;

    sim_duration : process 
    begin
        wait for cCLK_PERIOD * 2200;
        stop;
    end process sim_duration;

    stimulus     : process
    begin
        reset(sReset);

        car_enters(sSensor_a, sSensor_b);
        car_leaves(sSensor_a, sSensor_b);

        for i in 0 to cMAX_COUNT + 1 loop
            car_enters(sSensor_a, sSensor_b);
        end loop;

        for i in 0 to cMAX_COUNT + 1 loop
            car_leaves(sSensor_a, sSensor_b);
        end loop;

    end process;

end architecture testbench;