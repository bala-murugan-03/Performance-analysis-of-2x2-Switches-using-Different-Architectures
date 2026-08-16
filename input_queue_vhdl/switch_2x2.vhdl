library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity switch_2x2 is
port(

    clk : in std_logic;
    reset : in std_logic;

    in_data_1_pipe_write_data : in std_logic_vector(31 downto 0);
    in_data_1_pipe_write_req  : in std_logic_vector(0 downto 0);
    in_data_1_pipe_write_ack  : out std_logic_vector(0 downto 0);

    in_data_2_pipe_write_data : in std_logic_vector(31 downto 0);
    in_data_2_pipe_write_req  : in std_logic_vector(0 downto 0);
    in_data_2_pipe_write_ack  : out std_logic_vector(0 downto 0);

    out_data_1_pipe_read_data : out std_logic_vector(31 downto 0);
    out_data_1_pipe_read_req  : in std_logic_vector(0 downto 0);
    out_data_1_pipe_read_ack  : out std_logic_vector(0 downto 0);

    out_data_2_pipe_read_data : out std_logic_vector(31 downto 0);
    out_data_2_pipe_read_req  : in std_logic_vector(0 downto 0);
    out_data_2_pipe_read_ack  : out std_logic_vector(0 downto 0)

);
end switch_2x2;

architecture rtl of switch_2x2 is

signal push_1 : std_logic;
signal pop_1  : std_logic;

signal push_ack_1 : std_logic;
signal pop_ack_1  : std_logic;

signal push_data_1 : std_logic_vector(31 downto 0);
signal pop_data_1  : std_logic_vector(31 downto 0);

signal push_2 : std_logic;
signal pop_2  : std_logic;

signal push_ack_2 : std_logic;
signal pop_ack_2  : std_logic;

signal push_data_2 : std_logic_vector(31 downto 0);
signal pop_data_2  : std_logic_vector(31 downto 0);

begin

-- Queue Instantiation

queue_inst_1: entity work.queuebase
generic map(
    name => "inputQ_1",
    queue_depth => 16,
    data_width => 32
)
port map(

    clk => clk,
    reset => reset,

    data_in  => push_data_1,
    push_req => push_1,
    push_ack => push_ack_1,

    data_out => pop_data_1,
    pop_req  => pop_1,
    pop_ack  => pop_ack_1
);

queue_inst_2: entity work.queuebase
generic map(
    name => "inputQ_2",
    queue_depth => 16,
    data_width => 32
)
port map(

    clk => clk,
    reset => reset,

    data_in  => push_data_2,
    push_req => push_2,
    push_ack => push_ack_2,

    data_out => pop_data_2,
    pop_req  => pop_2,
    pop_ack  => pop_ack_2
);

-- Input Thread Instantiation

i_inst_1: entity work.input_thread
port map(

    clk => clk,
    rst => reset,

    r => in_data_1_pipe_write_req(0),
    a => in_data_1_pipe_write_ack(0),
    w => in_data_1_pipe_write_data,

    push => push_1,
    push_ack => push_ack_1,
    push_data => push_data_1
);

i_inst_2: entity work.input_thread
port map(

    clk => clk,
    rst => reset,

    r => in_data_2_pipe_write_req(0),
    a => in_data_2_pipe_write_ack(0),
    w => in_data_2_pipe_write_data,

    push => push_2,
    push_ack => push_ack_2,
    push_data => push_data_2
);

-- Output Thread Instantiation

o_inst: entity work.output_thread
port map(

    clk => clk,
    rst => reset,

    r1 => out_data_1_pipe_read_req(0),
    a1 => out_data_1_pipe_read_ack(0),
    w1 => out_data_1_pipe_read_data,

    r2 => out_data_2_pipe_read_req(0),
    a2 => out_data_2_pipe_read_ack(0),
    w2 => out_data_2_pipe_read_data,

    pop_1 => pop_1,
    pop_ack_1 => pop_ack_1,
    pop_data_1 => pop_data_1,

    pop_2 => pop_2,
    pop_ack_2 => pop_ack_2,
    pop_data_2 => pop_data_2

);

end rtl;
