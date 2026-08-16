library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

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
end;

architecture rtl of switch_2x2 is

-- Queue for data moving from Port 1 to Port 1
signal push_11 : std_logic;
signal pop_11  : std_logic;

signal push_ack_11 : std_logic;
signal pop_ack_11  : std_logic;

signal push_data_11 : std_logic_vector(31 downto 0);
signal pop_data_11  : std_logic_vector(31 downto 0);

-- Queue for data moving from Port 1 to Port 2
signal push_12 : std_logic;
signal pop_12  : std_logic;

signal push_ack_12 : std_logic;
signal pop_ack_12  : std_logic;

signal push_data_12 : std_logic_vector(31 downto 0);
signal pop_data_12  : std_logic_vector(31 downto 0);

-- Queue for data moving from Port 2 to Port 1
signal push_21 : std_logic;
signal pop_21  : std_logic;

signal push_ack_21 : std_logic;
signal pop_ack_21  : std_logic;

signal push_data_21 : std_logic_vector(31 downto 0);
signal pop_data_21  : std_logic_vector(31 downto 0);

-- Queue for data moving from Port 2 to Port 2
signal push_22 : std_logic;
signal pop_22  : std_logic;

signal push_ack_22 : std_logic;
signal pop_ack_22  : std_logic;

signal push_data_22 : std_logic_vector(31 downto 0);
signal pop_data_22  : std_logic_vector(31 downto 0);

begin

    -- Queue Instantiations

    ----------- Queue for Port 1 to Port 1------------
    queue_inst_11: entity work.queuebase
    generic map(
        name => "Q_11",
        queue_depth => 16,
        data_width => 32
    )
    port map(
        clk => clk,
        reset => reset,

        data_in  => push_data_11,
        push_req => push_11,
        push_ack => push_ack_11,

        data_out => pop_data_11,
        pop_req  => pop_11,
        pop_ack  => pop_ack_11
    );

    ----------- Queue for Port 1 to Port 2------------
    queue_inst_12: entity work.queuebase
    generic map(
        name => "Q_12",
        queue_depth => 16,
        data_width => 32
    )
    port map(
        clk => clk,
        reset => reset,

        data_in  => push_data_12,
        push_req => push_12,
        push_ack => push_ack_12,

        data_out => pop_data_12,
        pop_req  => pop_12,
        pop_ack  => pop_ack_12
    );

    ----------- Queue for Port 2 to Port 1------------
    queue_inst_21: entity work.queuebase
    generic map(
        name => "Q_21",
        queue_depth => 16,
        data_width => 32
    )
    port map(
        clk => clk,
        reset => reset,

        data_in  => push_data_21,
        push_req => push_21,
        push_ack => push_ack_21,

        data_out => pop_data_21,
        pop_req  => pop_21,
        pop_ack  => pop_ack_21
    );

    ----------- Queue for Port 2 to Port 2------------
    queue_inst_22: entity work.queuebase
    generic map(
        name => "Q_22",
        queue_depth => 16,
        data_width => 32
    )
    port map(
        clk => clk,
        reset => reset,

        data_in  => push_data_22,
        push_req => push_22,
        push_ack => push_ack_22,

        data_out => pop_data_22,
        pop_req  => pop_22,
        pop_ack  => pop_ack_22
    );

    -- Input Thread Instantiation

    i_inst_1: entity work.input_thread
    port map(
        clk => clk,
        rst => reset,

        r => in_data_1_pipe_write_req(0),
        a => in_data_1_pipe_write_ack(0),
        w => in_data_1_pipe_write_data,

        push_1 => push_11,
        push_ack_1 => push_ack_11,
        push_data_1 => push_data_11,

        push_2 => push_12,
        push_ack_2 => push_ack_12,
        push_data_2 => push_data_12
    );

    i_inst_2: entity work.input_thread
    port map(
        clk => clk,
        rst => reset,

        r => in_data_2_pipe_write_req(0),
        a => in_data_2_pipe_write_ack(0),
        w => in_data_2_pipe_write_data,

        push_1 => push_21,
        push_ack_1 => push_ack_21,
        push_data_1 => push_data_21,

        push_2 => push_22,
        push_ack_2 => push_ack_22,
        push_data_2 => push_data_22
    );

    -- Output Thread Instantiation

    -----------For Output Port 1-------------
    o_inst_1: entity work.output_thread
    port map(
        clk => clk,
        rst => reset,

        r => out_data_1_pipe_read_req(0),
        a => out_data_1_pipe_read_ack(0),
        w => out_data_1_pipe_read_data,

        pop_1 => pop_11,
        pop_ack_1 => pop_ack_11,
        pop_data_1 => pop_data_11,

        pop_2 => pop_21,
        pop_ack_2 => pop_ack_21,
        pop_data_2 => pop_data_21
    );

    -----------For Output Port 2-------------
    o_inst_2: entity work.output_thread
    port map(
        clk => clk,
        rst => reset,

        r => out_data_2_pipe_read_req(0),
        a => out_data_2_pipe_read_ack(0),
        w => out_data_2_pipe_read_data,

        pop_1 => pop_12,
        pop_ack_1 => pop_ack_12,
        pop_data_1 => pop_data_12,

        pop_2 => pop_22,
        pop_ack_2 => pop_ack_22,
        pop_data_2 => pop_data_22
    );

end rtl;
