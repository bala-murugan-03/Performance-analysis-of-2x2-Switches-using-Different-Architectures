library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity output_thread is
port(

    clk : in std_logic;
    rst : in std_logic;

    r: in std_logic;
    a : out std_logic;
    w : out std_logic_vector(31 downto 0);
    
    pop_1 : out std_logic;
    pop_ack_1 : in std_logic;
    pop_data_1 : in std_logic_vector(31 downto 0);
    
    pop_2 : out std_logic;
    pop_ack_2 : in std_logic;
    pop_data_2 : in std_logic_vector(31 downto 0)

);
end;

architecture rtl of output_thread is

type state_type is (IDLE, PAUSE, SEND, DONE);

signal state : state_type := IDLE;

signal sel : std_logic := '0';
signal length_reg : integer := 0;
signal src_q : std_logic := '0';

begin

process(clk)
begin
    if rising_edge(clk) then

        if rst = '1' then

            state <= IDLE;
            pop_1 <= '0';
            pop_2 <= '0';
            length_reg <= 0;
            src_q <= '0';
            a <= '0';
            w <= (others => '0');

        else

            case state is

            ------------------------------------------------
            -- IDLE : Pop header or data after the  header
            ------------------------------------------------
            when IDLE =>

                if pop_ack_1 = '1'  and (sel = '0' or pop_ack_2 = '0') then

                    src_q <= '0';
                    if (r = '1') then
                        a <= '1';
                        pop_1 <= '1';                     -- pop header
                        sel <= '1';
                        w <= pop_data_1(31 downto 0);
                        if to_integer(unsigned(pop_data_1(23 downto 8))) > 1 then
                            state <= PAUSE;
                            length_reg <= to_integer(unsigned(pop_data_1(23 downto 8))) - 1;
                        else
                            state <= DONE;
                        end if;
                    else
                        state <= IDLE;
                    end if;
                    
                elsif pop_ack_2 = '1' then
                
                    src_q <= '1';
                    if (r = '1') then
                        pop_2 <= '1';                     -- pop header
                        sel <= '0';
                        a <= '1';
                        w <= pop_data_2(31 downto 0);
                        if to_integer(unsigned(pop_data_2(23 downto 8))) > 1 then
                            state <= PAUSE;
                            length_reg <= to_integer(unsigned(pop_data_2(23 downto 8))) - 1;
                        else
                            state <= DONE;
                        end if;
                    else
                        state <= IDLE;
                    end if;
                                                        
                else
                    a <= '0';
                    src_q <= '0';
                    w <= (others => '0');
                    state <= IDLE;
                end if;
                
             when PAUSE =>		-- Extra State for the word change to happen in the packet
                state <= SEND;
                if(src_q = '0')  then
                    pop_1 <= '0';
                else
                    pop_2 <= '0';
                end if;
                a <= '0';
                
             when SEND =>        
             
                if (src_q = '0') then                    
                     if (r = '1') then  -- wait until ack from the next switch comes
                             pop_1 <= '1';
                             a <= '1';
                             w <= pop_data_1(31 downto 0);
                             length_reg <= length_reg - 1;
                             if length_reg > 1 then
                                    state <= PAUSE;
                             else
                                    state <= DONE;
                             end if;
                     else
                         pop_1 <= '0';
                         a <= '1';
                         state <= SEND;
                     end if;
                     
                else			 --src_q = 1
                     if (r = '1') then  -- wait until ack from the next switch comes
                           pop_2 <= '1';
                           a <= '1';
                           w <= pop_data_2(31 downto 0);
                           length_reg <= length_reg - 1;
                           if length_reg > 1 then
                                    state <= PAUSE;
                           else
                                    state <= DONE;
                           end if;
                    else
                       pop_2 <= '0';
                       a <= '1';
                       state <= SEND;
                    end if;
                end if;
                
    
            ------------------------------------------------
            -- DONE State : Hold the word until ack comes from the next switch
            ------------------------------------------------
            when DONE =>
            
                -- wait until ack from the next switch comes
                if (r = '1') then
                        a <= '0';
                        w <= (others => '0');
                        state <= IDLE;
                        if(src_q = '0') then
                            pop_1 <= '0';
                        else
                            pop_2 <=  '0';
                        end if;
                else
                    state <= DONE;
                end if;

            end case;

        end if;

    end if;
end process;

end rtl;
