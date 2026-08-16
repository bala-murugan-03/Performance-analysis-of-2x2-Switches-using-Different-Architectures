library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity input_thread is
port(

    clk : in std_logic;
    rst : in std_logic;

    r0 : in std_logic;
    w0 : in std_logic_vector(31 downto 0);
    a0 : out std_logic;

    r1 : in std_logic;
    w1 : in std_logic_vector(31 downto 0);
    a1 : out std_logic;

    push : out std_logic;
    push_ack : in std_logic;
    push_data : out std_logic_vector(32 downto 0)
);
end;

architecture rtl of input_thread is

type state_type is (IDLE, PAUSE, SEND, DONE);

signal state : state_type := IDLE;

signal sel : std_logic := '0';

signal done0 : std_logic := '0';
signal done1 : std_logic := '0';
signal dest_reg : std_logic := '0';  -- for easy decoding at the output thread
signal length_reg : integer := 0;

signal src_reg : std_logic := '0';

begin

process(clk)
begin
    if rising_edge(clk) then

        if rst = '1' then

            state <= IDLE;
            push <= '0';
            a0 <= '0';
            a1 <= '0';
            length_reg <= 0;

        else

            push <= '0';
            a0 <= '0';
            a1 <= '0';

            case state is

            ------------------------------------------------
            -- IDLE
            ------------------------------------------------

            when IDLE =>

                if push_ack = '1' then

                    -- choose input

                    if r0 = '1' and (sel = '0' or r1 = '0') then

                        push <= '1';
                        push_data <= w0(24) & w0;
                        a0 <= '1';

                        src_reg <= '0';
                        sel <= '1';

                        if to_integer(unsigned(w0(23 downto 8))) > 1 then
                            state <= PAUSE;
                            length_reg <=
                              to_integer(unsigned(w0(23 downto 8))) - 1;
                            dest_reg <= w0(24);
                        else
                        	state <= DONE;
                        end if;


                    elsif r1 = '1' then

                        push <= '1';
                        push_data <= w1(24) & w1;
                        a1 <= '1';

                        src_reg <= '1';
                        sel <= '0';

                        if to_integer(unsigned(w1(23 downto 8))) > 1 then
                            state <= PAUSE;
                            length_reg <=
                              to_integer(unsigned(w1(23 downto 8))) - 1;
                            dest_reg <= w1(24);
                        else
                        	state <= DONE;
                        end if;

                    else
                    	state <= IDLE;
				        push <= '0';
				        done0 <= '0';
				        done1 <= '0';
						a0 <= '0';
						a1 <= '0';
						dest_reg <= '0';
                    end if;

				else
					state <= IDLE;
		            push <= '0';
					a0 <= '0';
					a1 <= '0';
                    dest_reg <= '0';
                end if;

            when PAUSE =>        -- Extra State for the word change to happen in the packet.
                push <= '0';
                push_data <= (others =>'0');
                a0 <= '0';
                a1 <= '0';
                state <= SEND;

            ------------------------------------------------
            -- SEND remaining packet
            ------------------------------------------------

            when SEND =>

                if push_ack = '1' then

                    push <= '1';

                    if src_reg = '0' then
                        push_data <= dest_reg & w0;
                        a0 <= '1';
                    else
                        push_data <= dest_reg & w1;
                        a1 <= '1';
                    end if;

                    length_reg <= length_reg - 1;

                    if length_reg = 1 then
                        state <= DONE;
                    else
                    	state <= PAUSE;   -- if more words are there in the packets
                    end if;

                 else
                 	state <= SEND;
                end if;

            when DONE =>
                state <= IDLE;
                push <= '0';
                push_data <= (others =>'0');
                a0 <= '0';
                a1 <= '0';
                dest_reg <= '0';
        end case;

        end if;

    end if;
end process;

end rtl;
