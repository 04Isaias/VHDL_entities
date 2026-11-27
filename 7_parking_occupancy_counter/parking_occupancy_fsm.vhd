-- November 26, 2026
-- Isaias M Ramirez
-- The circuit describes an fsm that uses the input from 2 sensors
-- each sensor starts at zero and goes high when an object blocks it's path
-- the sensors are placed at the entrance of a parking lot
-- one at the very start and one a bit further in
-- based on the triggering order of the sensors, a car can be detected as 
-- entering or leaving the parking lot.
-- The FSM asserts car_enter and car_exit for one clock cycle based on whenever each case is detected. 
-- If an invalid transition occurs, the FSM enters an error state which sets the err flag
-- the err flag is asserted until reset is aserted. 

library IEEE; 
use IEEE.std_logic_1164.all;

entity parking_occupancy_fsm is 
    port(
        clk             : in  STD_LOGIC;
        reset           : in  STD_LOGIC;
        err             : out STD_LOGIC;
        
        sensor_a        : in  STD_LOGIC;
        sensor_b        : in  STD_LOGIC; 
        car_enter       : out STD_LOGIC;
        car_exit        : out STD_LOGIC
    );
end entity parking_occupancy_fsm;

architecture Hybrid_FSM of parking_occupancy_fsm is
    type t_state is (IDLE, ENTERING, IN_PRESENT, LEAVING, OUT_PRESENT, ERROR);
    signal sCurrent_State : t_state := IDLE;
    signal sNext_State    : t_state := IDLE;
    signal sCar_Enter     : STD_LOGIC;
    signal sCar_Exit     : STD_LOGIC;
begin
    
    -- next state determination
    sNext_State <=  IDLE        when (sensor_a = '0' AND sensor_b = '0') else
                    ENTERING    when (sensor_a = '1' AND sensor_b = '0' 
                                      AND 
                                      (sCurrent_State = IDLE OR sCurrent_State = IN_PRESENT OR sCurrent_State = ENTERING)) else
                    LEAVING     when (sensor_a = '0' AND sensor_b = '1' 
                                      AND
                                      (sCurrent_State = IDLE OR sCurrent_State = OUT_PRESENT OR sCurrent_State = LEAVING)) else
                    IN_PRESENT  when ((sensor_a = '1' AND sensor_b = '1' AND (sCurrent_State = ENTERING OR sCurrent_State = IN_PRESENT))
                                      OR 
                                      (sensor_a = '0' AND sensor_b = '1' AND sCurrent_State = IN_PRESENT)) else
                    OUT_PRESENT when ((sensor_a = '1' AND sensor_b = '1' AND (sCurrent_State = LEAVING OR sCurrent_State = OUT_PRESENT))
                                      OR 
                                      (sensor_a = '1' AND sensor_b = '0' AND sCurrent_State = OUT_PRESENT)) else
                    ERROR;
    
    -- next state sequential logic
    next_state_proc : process (clk)
    begin
        if(rising_edge(clk))then
            if(reset = '1')then
                sCurrent_State <= IDLE;
            elsif(sCurrent_State /= ERROR) then
                sCurrent_State <= sNext_State;
            end if;
        end if;
    end process next_state_proc;

    -- output logic
    output_proc : process (clk)
    begin
        if(rising_edge(clk)) then
            if(reset = '1')then
                car_enter  <= '0';
                car_exit   <= '0';
                sCar_Enter <= '0';
                sCar_Exit  <= '0';
                err        <= '0';
            else
                sCar_Enter <= '0';
                sCar_Exit  <= '0';
                err        <= '0';
                if(sCurrent_State = IN_PRESENT AND sNext_State = IDLE) then
                    sCar_Enter <= '1';
                    sCar_Exit  <= '0';
                elsif(sCurrent_State = OUT_PRESENT AND sNext_State = IDLE)then 
                    sCar_Enter <= '0';
                    sCar_Exit  <= '1';
                elsif(sCurrent_State = ERROR OR sNext_State = ERROR) then
                    err        <= '1';
                end if;
                car_enter  <= sCar_Enter;
                car_exit   <= sCar_Exit;
            end if;
        end if;
    end process output_proc;
    



end architecture Hybrid_FSM;