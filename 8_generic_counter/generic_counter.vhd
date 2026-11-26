-- November 26, 2026
-- Isaias M Ramirez
-- The circuit describes a generic counter
-- gCOUNTER_BITS are the number of bits to use in the counter
-- gMAX_COUNT is the maximum count the counter should be able to reach
-- it is up to the user to specify gCOUNTER_BITS such that gMAX_COUNT is a reachable value
-- Minimum value of the counter is zero, it does not wrap around. 
-- counter is capable of decrementing and incrementing 
-- assert decrement and en to count down
-- assert en to count up

library IEEE; 
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity generic_counter is 
    generic(
        gCOUNTER_BITS : integer := 7;
        gMAX_COUNT    : integer := 100
    );
    port(
        clk           : in STD_LOGIC;
        reset         : in STD_LOGIC;
        en            : in STD_LOGIC;
        decrement     : in STD_LOGIC;     

        count         : out STD_LOGIC_VECTOR(gCOUNTER_BITS - 1 downto 0);
    );
end generic_counter;

architecture synch of generic_counter is
    subtype t_Valid_Range is integer range 0 to gMAX_COUNT -1;
    signal  sCount    : t_Valid_Range;
begin

    counter : process (clk) begin
        if(rising_edge(clk)) then
            if(reset = '1') then
                sCount <= 0;
            else
                if(en = '1' AND decrement = '1' AND sCount > 0) then
                    sCount <= sCount - 1;
                elsif (en = '1' AND decrement = '1' AND sCount <= gMAX_COUNT) then
                    sCount <= sCount + 1;
                end if;
            end if;
        end if;
    end process counter;

    count <= std_logic_vector(to_signed(sCount, gCOUNTER_BITS));

end architecture synch;