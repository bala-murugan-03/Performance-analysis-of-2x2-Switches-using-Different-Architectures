library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity input_thread is
port(

    clk : in std_logic;
    rst : in std_logic;

    r : in std_logic;
    w : in std_logic_vector(31 downto 0);
    a : out std_logic;

    push : out std_logic;
    push_ack : in std_logic;
    push_data : out std_logic_vector(31 downto 0)
);
end;

architecture rtl of input_thread is

type state_type is (IDLE, DONE);

signal state : state_type := IDLE;

begin

process(clk)
begin
    if rising_edge(clk) then

        if rst = '1' then

            state <= IDLE;
            push <= '0';
            a <= '0';

        else

            push <= '0';
            a <= '0';

            case state is

            ------------------------------------------------
            -- IDLE
            ------------------------------------------------

            when IDLE =>

                if push_ack = '1' and r = '1' then
                        push <= '1';
                        push_data <= w;
                        a <= '1';
                        state <= DONE;
				else
					state <= IDLE;
		            push <= '0';
					a <= '0';
                end if;

            ------------------------------------------------
                -- DONE
            ------------------------------------------------

            when DONE =>
                state <= IDLE;
                push <= '0';
                push_data <= (others =>'0');
                a <= '0';
        end case;

        end if;

    end if;
end process;

end rtl;
