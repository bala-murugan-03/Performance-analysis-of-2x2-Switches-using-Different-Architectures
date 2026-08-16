library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity output_thread is
port(

    clk : in std_logic;
    rst : in std_logic;

    -- output port 1
    r1 : in std_logic;
    a1 : out std_logic;
    w1 : out std_logic_vector(31 downto 0);

    -- output port 2
    r2 : in std_logic;
    a2 : out std_logic;
    w2 : out std_logic_vector(31 downto 0);

    -- queue 1
    pop_1 : out std_logic;
    pop_ack_1 : in std_logic;
    pop_data_1 : in std_logic_vector(31 downto 0);

    -- queue 2
    pop_2 : out std_logic;
    pop_ack_2 : in std_logic;
    pop_data_2 : in std_logic_vector(31 downto 0)

);
end;

architecture structural of output_thread is

signal pop1_fsm1, pop1_fsm2 : std_logic;
signal pop2_fsm1, pop2_fsm2 : std_logic;

signal q1_busy : std_logic := '0';
signal q2_busy : std_logic := '0';

signal lock_q1_fsm1 : std_logic;
signal lock_q2_fsm1 : std_logic;

signal lock_q1_fsm2 : std_logic;
signal lock_q2_fsm2 : std_logic;


begin

--------------------------------------------------
-- FSM for Output Port 1
--------------------------------------------------

fsm_out1 : entity work.output_fsm
generic map(
    DEST => "01"
)
port map(

    clk => clk,
    rst => rst,

    r_out => r1,
    a_out => a1,
    w_out => w1,

    pop_1 => pop1_fsm1,
    pop_ack_1 => pop_ack_1,
    pop_data_1 => pop_data_1,

    pop_2 => pop2_fsm1,
    pop_ack_2 => pop_ack_2,
    pop_data_2 => pop_data_2,
    
    q1_busy => lock_q1_fsm2,
    q2_busy => lock_q2_fsm2,
    
    lock_q1 => lock_q1_fsm1,
    lock_q2 => lock_q2_fsm1
);

--------------------------------------------------
-- FSM for Output Port 2
--------------------------------------------------

fsm_out2 : entity work.output_fsm
generic map(
    DEST => "10"
)
port map(

    clk => clk,
    rst => rst,

    r_out => r2,
    a_out => a2,
    w_out => w2,

    pop_1 => pop1_fsm2,
    pop_ack_1 => pop_ack_1,
    pop_data_1 => pop_data_1,

    pop_2 => pop2_fsm2,
    pop_ack_2 => pop_ack_2,
    pop_data_2 => pop_data_2,
    
    q1_busy => lock_q1_fsm1,
    q2_busy => lock_q2_fsm1,

    lock_q1 => lock_q1_fsm2,
    lock_q2 => lock_q2_fsm2
);


--locking of Queues
process(clk)
begin

    -- queue1 lock
    if lock_q1_fsm1='1' or lock_q1_fsm2='1' then
        q1_busy <= '1';
    else
        q1_busy <= '0';
    end if;

    -- queue2 lock
    if lock_q2_fsm1='1' or lock_q2_fsm2='1' then
        q2_busy <= '1';
    else
        q2_busy <= '0';
    end if;

end process;
--------------------------------------------------
-- Combine pop requests
--------------------------------------------------

pop_1 <= pop1_fsm1 or pop1_fsm2;
pop_2 <= pop2_fsm1 or pop2_fsm2;

end structural;
