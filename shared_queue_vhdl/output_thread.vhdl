library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity output_thread is
port(

    clk : in std_logic;
    rst : in std_logic;

    r0 : in std_logic;
    a0 : out std_logic;
    w0 : out std_logic_vector(31 downto 0);

    r1 : in std_logic;
    a1 : out std_logic;
    w1 : out std_logic_vector(31 downto 0);

    pop : out std_logic;
    pop_ack : in std_logic;
    pop_data : in std_logic_vector(32 downto 0)

);
end;

architecture rtl of output_thread is

type state_type is (IDLE, WAIT_ACK);

signal state : state_type := IDLE;

signal dest_reg   : std_logic := '0';

begin

process(clk)
begin
    if rising_edge(clk) then

        if rst = '1' then

            state <= IDLE;
            pop <= '0';
            a0 <= '0';
            a1 <= '0';
            w0 <= (others => '0');
            w1 <= (others => '0');

        else

            -- defaults
            pop <= '0';

            case state is

            ------------------------------------------------
            -- IDLE : Pop header or data after the  header
            ------------------------------------------------
            when IDLE =>

                if pop_ack = '1' then

                    pop <= '1';                     -- pop header
                    dest_reg <= pop_data(32);

                    if pop_data(32) = '1' then
                        a0 <=  '1' ;    -- This is the req signal for the next switch to write it
                        a1 <= '0';
                        w0 <= pop_data(31 downto 0);
                    else
                        a1 <= '1';
                        a0 <=  '0';
                        w1 <= pop_data(31 downto 0);
                    end if;
                    state <= WAIT_ACK;

                else
                    a0 <= '0';
                    a1 <= '0';
                    w0 <= (others => '0');
                    w1 <= (others => '0');
                end if;

            ------------------------------------------------
            -- WAIT FOR ACK : Hold first word
            ------------------------------------------------
            when WAIT_ACK =>

                -- wait until ack from the next switch comes
                if (dest_reg = '1' and r0 = '1') then
                        a0 <= '0';
                        state <= IDLE;
                        pop <= '0';
                elsif (dest_reg = '0' and r1 = '1') then
                        state  <= IDLE;
                        a1 <= '0';
                        pop <= '0';
                else
                    state <= WAIT_ACK;
                end if;

            end case;

        end if;

    end if;
end process;

end rtl;
