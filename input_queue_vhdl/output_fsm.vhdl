library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity output_fsm is
generic(
    DEST : std_logic_vector(1 downto 0)   -- '0' for port1, '1' for port2
);
port(

    clk : in std_logic;
    rst : in std_logic;

    r_out : in std_logic;
    a_out : out std_logic;
    w_out : out std_logic_vector(31 downto 0);

    pop_1 : out std_logic;
    pop_ack_1 : in std_logic;
    pop_data_1 : in std_logic_vector(31 downto 0);

    pop_2 : out std_logic;
    pop_ack_2 : in std_logic;
    pop_data_2 : in std_logic_vector(31 downto 0);

    q1_busy: in std_logic;
    q2_busy: in std_logic;

    lock_q1: out std_logic;
    lock_q2: out std_logic

);
end;

architecture rtl of output_fsm is

type state_type is (IDLE, PAUSE, SEND, DONE);

signal state : state_type := IDLE;

signal sel : std_logic := '0';
signal src_q : std_logic := '0';
signal length_reg : integer := 0;

begin

process(clk)
begin
if rising_edge(clk) then

    if rst='1' then

        state <= IDLE;
        pop_1 <= '0';
        pop_2 <= '0';
        a_out <= '0';
        w_out <= (others=>'0');
        length_reg <= 0;
        lock_q1 <= '0';
        lock_q2 <= '0';

    else

        case state is

        ------------------------------------------------
        -- IDLE
        ------------------------------------------------
        when IDLE =>
            if(r_out = '1') then
                if (pop_ack_1='1' and pop_data_1(25 downto 24)=DEST)
                and (sel='0' or pop_ack_2='0' or q2_busy = '1' or pop_data_2(25 downto 24)/=DEST) and q1_busy = '0' then


                    pop_1 <= '1';
                    sel <= '1';
                    src_q <= '0';
                    a_out <= '1';
                    w_out <= pop_data_1;

                    if to_integer(unsigned(pop_data_1(23 downto 8))) > 1 then
                        state <= PAUSE;
                        lock_q1 <= '1';
                        length_reg <= to_integer(unsigned(pop_data_1(23 downto 8))) - 1;
                    else
                        state <= DONE;
                    end if;

                elsif pop_ack_2='1' and pop_data_2(25 downto 24)=DEST and q2_busy = '0' then

                    pop_2 <= '1';
                    sel <= '0';
                    src_q <= '1';
                    a_out <= '1';
                    w_out <= pop_data_2;

                    if to_integer(unsigned(pop_data_2(23 downto 8))) > 1 then
                        state <= PAUSE;
                        lock_q2 <= '1';
                        length_reg <= to_integer(unsigned(pop_data_2(23 downto 8))) - 1;
                    else
                        state <= DONE;
                    end if;

                else
                    a_out <= '0';
                    w_out <= (others=>'0');
                    state <= IDLE;
                end if;

            else
                a_out <= '0';
                w_out <= (others=>'0');
                state <= IDLE;
            end if;


        ------------------------------------------------
        -- PAUSE
        ------------------------------------------------
        when PAUSE =>
            a_out <= '0';
            if src_q = '0' then
                pop_1 <= '0';
            else
                pop_2 <= '0';
            end if;

            state <= SEND;


        ------------------------------------------------
        -- SEND
        ------------------------------------------------
        when SEND =>

            if src_q='0' then

                if r_out='1' then

                    pop_1 <= '1';
                    a_out <= '1';
                    w_out <= pop_data_1;

                    length_reg <= length_reg - 1;
                    if length_reg > 1 then
                         state <= PAUSE;
                    else
    --                 if src_q = '0' then
    --                    lock_q1 <= '0';
    --                 else
    --                    lock_q2 <= '0';
    --                 end if;
                       state <= DONE;
                    end if;

                else
                    pop_1 <= '0';
                    a_out <=  '0';
                    w_out <= (others => '0');
                    state <= SEND;
                end if;

            else

                if r_out='1' then

                    pop_2 <= '1';
                    a_out <= '1';
                    w_out <= pop_data_2;

                    length_reg <= length_reg - 1;

                    if length_reg > 1 then
                            state <= PAUSE;
                    else
        --                 if src_q = '0' then
        --                    lock_q1 <= '0';
        --                 else
        --                    lock_q2 <= '0';
        --                 end if;
                        state <= DONE;
                    end if;

                 else
                    pop_2 <= '0';
                    a_out <=  '0';
                    w_out <= (others => '0');
                    state <= SEND;
                end if;

            end if;



        ------------------------------------------------
        -- DONE
        ------------------------------------------------
        when DONE =>

            if r_out='1' then

                a_out <= '0';
                w_out <= (others=>'0');
                src_q <= '0';
                state <= IDLE;
                if src_q = '0' then
                    pop_1 <= '0';
                    lock_q1 <= '0';
                else
                    pop_2 <= '0';
                    lock_q2 <= '0';
                end if;

            else

                state <= DONE;

            end if;

        end case;

    end if;

end if;
end process;

end rtl;
