library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_switch_2x2 is
end entity;

architecture tb of tb_switch_2x2 is

--------------------------------------------------
-- CLOCK / RESET
--------------------------------------------------

signal clk   : std_logic := '0';
signal reset : std_logic := '1';

--------------------------------------------------
-- INPUT
--------------------------------------------------

signal in_data_1_pipe_write_req  : std_logic_vector(0 downto 0) := (others=>'0');
signal in_data_1_pipe_write_ack  : std_logic_vector(0 downto 0);
signal in_data_1_pipe_write_data : std_logic_vector(31 downto 0) := (others=>'0');

signal in_data_2_pipe_write_req  : std_logic_vector(0 downto 0) := (others=>'0');
signal in_data_2_pipe_write_ack  : std_logic_vector(0 downto 0);
signal in_data_2_pipe_write_data : std_logic_vector(31 downto 0) := (others=>'0');

--------------------------------------------------
-- OUTPUT
--------------------------------------------------

signal out_data_1_pipe_read_req : std_logic_vector(0 downto 0) := (others=>'1');
signal out_data_1_pipe_read_ack : std_logic_vector(0 downto 0);
signal out_data_1_pipe_read_data : std_logic_vector(31 downto 0);

signal out_data_2_pipe_read_req : std_logic_vector(0 downto 0) := (others=>'1');
signal out_data_2_pipe_read_ack : std_logic_vector(0 downto 0);
signal out_data_2_pipe_read_data : std_logic_vector(31 downto 0);

--------------------------------------------------
-- PROCEDURE
--------------------------------------------------

procedure send_packet(
    signal clk_i : in std_logic;
    signal req   : out std_logic_vector(0 downto 0);
    signal ack   : in std_logic_vector(0 downto 0);
    signal data  : out std_logic_vector(31 downto 0);
    dest   : std_logic_vector(1 downto 0);
    length : integer;
    src    : std_logic
) is

    variable d      : std_logic_vector(31 downto 0);
    variable header : std_logic_vector(31 downto 0);

begin

    header := (others => '0');

    -- DESTINATION
    header(25 downto 24) := dest;

    -- LENGTH
    header(23 downto 8) :=
        std_logic_vector(to_unsigned(length,16));

    -- SEQUENCE ID
    if src = '0' then
        header(1 downto 0) := "01";  -- port1
    else
        header(1 downto 0) := "00";  -- port2
    end if;

    --------------------------------------------------
    -- HEADER
    --------------------------------------------------

    data <= header;
    req(0) <= '1';

    wait until rising_edge(clk_i);
    while ack(0) = '0' loop
        wait until rising_edge(clk_i);
    end loop;

    req(0) <= '0';

    --------------------------------------------------
    -- PAYLOAD
    --------------------------------------------------

    for i in 2 to length loop

        d := std_logic_vector(to_unsigned(i,32));

        data <= d;
        req(0) <= '1';

        wait until rising_edge(clk_i);
        while ack(0) = '0' loop
            wait until rising_edge(clk_i);
        end loop;

        req(0) <= '0';

    end loop;

end procedure;

--------------------------------------------------
-- BEGIN
--------------------------------------------------

begin

clk <= not clk after 5 ns;

--------------------------------------------------
-- DUT
--------------------------------------------------

dut: entity work.switch_2x2
port map(

    clk => clk,
    reset => reset,

    in_data_1_pipe_write_req  => in_data_1_pipe_write_req,
    in_data_1_pipe_write_ack  => in_data_1_pipe_write_ack,
    in_data_1_pipe_write_data => in_data_1_pipe_write_data,

    in_data_2_pipe_write_req  => in_data_2_pipe_write_req,
    in_data_2_pipe_write_ack  => in_data_2_pipe_write_ack,
    in_data_2_pipe_write_data => in_data_2_pipe_write_data,

    out_data_1_pipe_read_req => out_data_1_pipe_read_req,
    out_data_1_pipe_read_ack => out_data_1_pipe_read_ack,
    out_data_1_pipe_read_data => out_data_1_pipe_read_data,

    out_data_2_pipe_read_req => out_data_2_pipe_read_req,
    out_data_2_pipe_read_ack => out_data_2_pipe_read_ack,
    out_data_2_pipe_read_data => out_data_2_pipe_read_data
);

--------------------------------------------------
-- PROCESS 1 (SOURCE PORT 1)
--------------------------------------------------

process
begin
    wait for 15 ns;
    reset <= '0';

    report "CASE1";

    send_packet(clk, in_data_1_pipe_write_req, in_data_1_pipe_write_ack,   -- Port 1 to Port 1
                 in_data_1_pipe_write_data, "01", 1, '0');

    wait for 20 ns;

    send_packet(clk, in_data_1_pipe_write_req, in_data_1_pipe_write_ack,   -- Port 1 to Port 2
                 in_data_1_pipe_write_data, "10", 1, '0');

    wait for 50 ns;

    report "CASE2";

    send_packet(clk, in_data_1_pipe_write_req, in_data_1_pipe_write_ack,   -- Port 1 to Port 1 (2 words)
                 in_data_1_pipe_write_data, "01", 2, '0');

    send_packet(clk, in_data_1_pipe_write_req, in_data_1_pipe_write_ack,   -- Port 1 to Port 2 (2 words)
                 in_data_1_pipe_write_data, "10", 2, '0');

    wait for 200 ns;

    report "CASE3 worst";

    for i in 0 to 10 loop
        send_packet(clk, in_data_1_pipe_write_req, in_data_1_pipe_write_ack,   -- Port 1 to Port 2 (4 words)
                     in_data_1_pipe_write_data, "10", 4, '0');
    end loop;

    wait;
end process;

--------------------------------------------------
-- PROCESS 2 (SOURCE PORT 2)
--------------------------------------------------

process
begin
    wait for 15 ns;
    wait for 70 ns;

    send_packet(clk, in_data_2_pipe_write_req, in_data_2_pipe_write_ack,   -- Port 2 to Port 1
                 in_data_2_pipe_write_data, "01", 1, '1');

    wait for 20 ns;

    send_packet(clk, in_data_2_pipe_write_req, in_data_2_pipe_write_ack,  -- Port 2 to Port 2
                 in_data_2_pipe_write_data, "10", 1, '1');

    wait for 200 ns;

    send_packet(clk, in_data_2_pipe_write_req, in_data_2_pipe_write_ack,  -- Port 2 to Port 1 (2 words)
                 in_data_2_pipe_write_data, "01", 2, '1');

    send_packet(clk, in_data_2_pipe_write_req, in_data_2_pipe_write_ack,   -- Port 2 to Port 2 (2 words)
                 in_data_2_pipe_write_data, "10", 2, '1');

    wait for 200 ns;

    for i in 0 to 10 loop
        send_packet(clk, in_data_2_pipe_write_req, in_data_2_pipe_write_ack, -- Port 2 to Port 2 (4 words)
                     in_data_2_pipe_write_data, "10", 4, '1');
    end loop;

    wait;
end process;

end architecture;
