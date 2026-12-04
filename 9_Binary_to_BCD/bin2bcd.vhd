-- December 12, 2026
-- Isaias M Ramirez
-- The circuit describes a binary to bcd format converter
-- I'm not taking credit for this one, I made few small tweaks, but
-- the circuit is from "fpga prototyping by VHDL examples - Pong P. Chu"
-- In the future I'm going to make this somewhat generic.

library IEEE; 
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity bin2bcd is
    port(
        clk             : in    std_logic;
        reset           : in    std_logic;
        start           : in    std_logic;
        bin             : in    std_logic_vector(12 downto 0);
        ready           : out   std_logic;
        done_tick       : out   std_logic;
        bcd3, bcd2      : out   std_logic_vector(3 downto 0);
        bcd1, bcd0      : out   std_logic_vector(3 downto 0);
    );
end bin2bcd;

architecture FSMD of bin2bcd is
    type tState_Type is (IDLE, OP, DONE);
    signal sCurrent_State, sNext_State : tState_Type;
    signal p2s_reg, p2s_next           : std_logic_vector(12 downto 0);
    signal n_reg, n_next               : unsigned (3 downto 0);
    signal bcd3_reg, bcd3_next         : unsigned (3 downto 0);
    signal bcd2_reg, bcd2_next         : unsigned (3 downto 0);
    signal bcd1_reg, bcd1_next         : unsigned (3 downto 0);
    signal bcd0_reg, bcd0_next         : unsigned (3 downto 0);
    signal bcd3_temp, bcd2_temp         : unsigned (3 downto 0);
    signal bcd1_temp, bcd0_temp         : unsigned (3 downto 0);
begin
    --state and data registers
    process(clk)
    begin
        if(rising_edge(clk)) then
            if(reset = '1') then
                sCurrent_State <= IDLE;
                p2s_reg        <= (others => '0');
                n_reg          <= (others => '0');
                bcd3_reg       <= (others => '0');
                bcd2_reg       <= (others => '0');
                bcd1_reg       <= (others => '0');
                bcd0_reg       <= (others => '0');
            else 
                sCurrent_State <= sNext_State;
                p2s_reg        <= p2s_next;
                n_reg          <= n_next;
                bcd3_reg       <= bcd3_next;
                bcd2_reg       <= bcd2_next;
                bcd1_reg       <= bcd1_next;
                bcd0_reg       <= bcd0_next;
            end if;
        end if ;
    end process;
    --next state logic
    sNext_State <= IDLE when sCurrent_State = DONE else
                   OP   when sCurrent_State = IDLE AND start = '1' else
                   DONE when sCurrent_State = OP AND n_next = 0 else
                   IDLE;
    --FSM next calculations
    next_calc : process(all) 
    begin
        ready       <= '0';
        done_tick   <= '0';
        p2s_next    <= p2s_reg;
        bcd0_next    <= bcd0_reg;
        bcd1_next    <= bcd1_reg;
        bcd2_next    <= bcd2_reg;
        bcd3_next    <= bcd3_reg;
        case sCurrent_State is
            when IDLE => 
                ready <= '1';
                if start = '1' then
                    bcd3_next   <= (others =>'0');
                    bcd2_next   <= (others =>'0');
                    bcd1_next   <= (others =>'0');
                    bcd0_next   <= (others =>'0');
                    n_next      <= "1101";
                    p2s_next    <= bin;
                end if;
            when OP => 
                -- shift in binary bit
                p2s_next <= p2s_reg(11 downto 0) & '0';
                -- shift 4 BCD digits
                bcd0_next <= bcd0_temp(2 downto 0) & p2s_reg(12);
                bcd1_next <= bcd1_temp(2 downto 0) & bcd0_temp(3);
                bcd2_next <= bcd2_temp(2 downto 0) & bcd1_temp(3);
                bcd3_next <= bcd3_temp(2 downto 0) & bcd2_temp(3);
                n_next    <= n_reg - 1;
            when DONE => 
                done_tick <= '1';
        end case;
    end process next_calc;
    --Data path function units
    bcd0_temp <= bcd0_reg + 3 when bcd0_reg > 4 else bcd0_reg;
    bcd1_temp <= bcd1_reg + 3 when bcd1_reg > 4 else bcd1_reg;
    bcd2_temp <= bcd2_reg + 3 when bcd2_reg > 4 else bcd2_reg;
    bcd3_temp <= bcd3_reg + 3 when bcd3_reg > 4 else bcd3_reg;
    --output
    bcd0      <= std_logic_vector(bcd0_reg);
    bcd1      <= std_logic_vector(bcd1_reg);
    bcd2      <= std_logic_vector(bcd2_reg);
    bcd3      <= std_logic_vector(bcd3_reg);
end architecture FSMD;
