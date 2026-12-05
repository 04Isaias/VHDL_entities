-- December 12, 2026
-- Isaias M Ramirez
-- The circuit describes a binary to bcd format converter for a 4-bit input
-- for a 4 bit input and a single BCD Digit
-- The intent is that using the carry,
-- connecting multiple converters in series could enable the conversion
-- of binary inputs with more than 4 bits.
-- the circuit is inspired by the one found in "fpga prototyping by VHDL examples - Pong P. Chu"


library IEEE; 
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity bin2bcd_single is
    port(
        clk             : in    std_logic;
        reset           : in    std_logic;
        start           : in    std_logic;
        bin             : in    std_logic_vector(3 downto 0);
        ready           : out   std_logic;
        done_tick       : out   std_logic;
        bcd             : out   std_logic_vector(3 downto 0);
        bcd_carry       : out   std_logic -- used when connecting in series
    );
end bin2bcd_single;

architecture FSMD of bin2bcd_single is
    type tState_Type is (IDLE, OP, DONE);
    signal sCurrent_State, sNext_State : tState_Type;
    signal p2s_reg, p2s_next           : std_logic_vector(3 downto 0);
    signal n_reg, n_next               : unsigned (2 downto 0);
    signal bcd_reg, bcd_next           : unsigned (3 downto 0);
    signal bcd_temp                    : unsigned (3 downto 0);
begin
    --state and data registers
    process(clk)
    begin
        if(rising_edge(clk)) then
            if(reset = '1') then
                sCurrent_State <= IDLE;
                p2s_reg        <= (others => '0');
                n_reg          <= (others => '0');
                bcd_reg        <= (others => '0');
            else 
                sCurrent_State <= sNext_State;
                p2s_reg        <= p2s_next;
                n_reg          <= n_next;
                bcd_reg        <= bcd_next;
            end if;
        end if ;
    end process;
    --next state logic
    sNext_State <= IDLE when sCurrent_State = DONE else
                   OP   when sCurrent_State = IDLE AND start = '1' else
                   DONE when sCurrent_State = OP AND n_next = 0 else
                   sCurrent_State;
    --FSM next calculations
    next_calc : process(all) 
    begin
        ready       <= '0';
        done_tick   <= '0';
        p2s_next    <= p2s_reg;
        bcd_next    <= bcd_reg;
        n_next      <= n_reg;
        case sCurrent_State is
            when IDLE => 
                ready <= '1';
                if start = '1' then
                    bcd_next   <= (others =>'0');
                    n_next      <= "100";
                    p2s_next    <= bin;
                end if;
            when OP => 
                -- shift in binary bit
                p2s_next <= p2s_reg(2 downto 0) & '0';
                -- shift 4 BCD digits
                bcd_next  <= bcd_temp(2 downto 0) & p2s_reg(3);
                n_next    <= n_reg - 1;
            when DONE => 
                done_tick <= '1';
        end case;
    end process next_calc;
    bcd_carry <= bcd_temp(3);
    --Data path function units
    bcd_temp <= bcd_reg + 3 when bcd_reg > 4 else bcd_reg;
    --output
    bcd      <= std_logic_vector(bcd_reg);
end architecture FSMD;
