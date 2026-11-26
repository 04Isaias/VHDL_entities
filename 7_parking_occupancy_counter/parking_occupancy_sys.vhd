-- November 22, 2026
-- Isaias M Ramirez
-- The circuit describes a parkinglot occupancy counter system
-- the system is made up of two compoenents:
-- 1 instance of the parking_occupancy_fsm
-- 1 instance of the generic_counter
-- The counter counts up or down depending on the output of the fsm
-- The system can be adjusted to the desired lot occupancy using the provided generics
-- for more information on the behavior of the system see the description of the components. 

library IEEE; 
use IEEE.std_logic_1164.all;

entity parking_occupancy_sys is 
    generic(
        gCOUNTER_BITS : integer := 7;
        gMAX_COUNT    : integer := 100
    );
    port(
        clk           : in  STD_LOGIC;
        reset         : in  STD_LOGIC;
        sensor_a      : in  STD_LOGIC;
        sensor_b      : in  STD_LOGIC;

        error         : out STD_LOGIC;
        vehicle_count : out STD_LOGIC_VECTOR(gCOUNTER_BITS -1 downto 0)
    );
begin
end entity parking_occupancy_sys;

architecture arch of parking_occupancy_sys is 
    --components
    component parking_occupancy_fsm is 
        port(
            clk             : in  STD_LOGIC;
            reset           : in  STD_LOGIC;
            err             : out STD_LOGIC;

            sensor_a        : in  STD_LOGIC;
            sensor_b        : in  STD_LOGIC; 
            car_enter       : out STD_LOGIC;
            car_exit        : out STD_LOGIC
        );
    end component;

    component generic_counter is 
        generic(
            gCOUNTER_BITS : integer;
            gMAX_COUNT    : integer;
        );
        port(
            clk           : in STD_LOGIC;
            reset         : in STD_LOGIC;
            en            : in STD_LOGIC;
            decrement     : in STD_LOGIC;     

            count         : out STD_LOGIC_VECTOR(gCOUNTER_BITS - 1 downto 0);
        );
    end component;
    --signals
    signal sCar_Enter     : STD_LOGIC;
    signal sCar_Exit      : STD_LOGIC;
    signal sCount_Enable  : STD_LOGIC;
begin
    -- logic for enabling the counter
    sCount_Enable <= sCar_Enter OR sCar_Exit;

    -- connecting components
    vehicle_counter : generic_counter 
    generic map(
        gCOUNTER_BITS => gCOUNTER_BITS,
        gMAX_COUNT  => gMAX_COUNT
    )
    port map(
        clk       => clk,
        reset     => reset,
        en        => sCount_Enable,
        decrement => sCar_Exit,
        count     => vehicle_count
    );
    lot_fsm : parking_occupancy_fsm
    port map(
        clk       => clk,
        reset     => reset,
        err       => error,
        sensor_a  => sensor_a,
        sensor_b  => sensor_b,
        car_enter => sCar_Enter,
        car_exit  => sCar_Exit
    );

end architecture arch;