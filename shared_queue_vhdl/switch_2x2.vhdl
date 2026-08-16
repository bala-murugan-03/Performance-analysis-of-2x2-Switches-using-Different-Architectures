library ieee;
use ieee.std_logic_1164.all;

entity switch_2x2 is
port(

    clk : in std_logic;
    reset : in std_logic;

    in_data_1_pipe_write_req  : in std_logic_vector(0 downto 0);
    in_data_1_pipe_write_data : in std_logic_vector(31 downto 0);
    in_data_1_pipe_write_ack  : out std_logic_vector(0 downto 0);

    in_data_2_pipe_write_req  : in std_logic_vector(0 downto 0);
    in_data_2_pipe_write_data : in std_logic_vector(31 downto 0);
    in_data_2_pipe_write_ack  : out std_logic_vector(0 downto 0);

    out_data_1_pipe_read_req  : in std_logic_vector(0 downto 0);
    out_data_1_pipe_read_ack  : out std_logic_vector(0 downto 0);
    out_data_1_pipe_read_data : out std_logic_vector(31 downto 0);

    out_data_2_pipe_read_req  : in std_logic_vector(0 downto 0);
    out_data_2_pipe_read_ack  : out std_logic_vector(0 downto 0);
    out_data_2_pipe_read_data : out std_logic_vector(31 downto 0)

);
end entity switch_2x2;

architecture rtl of switch_2x2 is

signal push : std_logic;
signal pop  : std_logic;

signal push_ack : std_logic;
signal pop_ack  : std_logic;

signal push_data : std_logic_vector(32 downto 0);
signal pop_data  : std_logic_vector(32 downto 0);

begin

	--Queue Instantiation--

	queue_inst: entity work.QueueBase
	generic map(
	    name => "sharedQ",
	    queue_depth => 16,
	    data_width => 33
	)
	port map(

	    clk => clk,
	    reset => reset,

	    data_in  => push_data,
	    push_req => push,
	    push_ack => push_ack,

	    data_out => pop_data,
	    pop_req  => pop,
	    pop_ack  => pop_ack
	);


	--Input Thread Instantiation--

	i_inst: entity work.input_thread
	port map(

	    clk => clk,
	    rst => reset,

	    r0 => in_data_1_pipe_write_req(0),
	    a0 => in_data_1_pipe_write_ack(0),
	    w0 => in_data_1_pipe_write_data,

	    r1 => in_data_2_pipe_write_req(0),
	    a1 => in_data_2_pipe_write_ack(0),
	    w1 => in_data_2_pipe_write_data,

	    push => push,
	    push_ack => push_ack,
	    push_data => push_data
	);


	--Output Thread Instantiation--

	o_inst: entity work.output_thread
	port map(

	    clk => clk,
	    rst => reset,

	    r0 => out_data_1_pipe_read_req(0),
	    a0 => out_data_1_pipe_read_ack(0),
	    w0 => out_data_1_pipe_read_data,

	    r1 => out_data_2_pipe_read_req(0),
	    a1 => out_data_2_pipe_read_ack(0),
	    w1 => out_data_2_pipe_read_data,

	    pop => pop,
	    pop_ack => pop_ack,
	    pop_data => pop_data
	);


end rtl;
