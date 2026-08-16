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

    push_1 : out std_logic;
    push_ack_1 : in std_logic;
    push_data_1 : out std_logic_vector(31 downto 0);
    
    push_2 : out std_logic;
    push_ack_2 : in std_logic;
    push_data_2 : out std_logic_vector(31 downto 0)
);
end;

architecture rtl of input_thread is

type state_type is (IDLE, PAUSE, SEND, DONE);

signal state : state_type := IDLE;
signal dest_reg : std_logic;
signal length_reg : integer := 0;

begin

process(clk)
begin
    if rising_edge(clk) then

        if rst = '1' then

            state <= IDLE;
            push_1 <= '0';
            push_2 <= '0';
            a <= '0';
            dest_reg <= '0';
	    length_reg <= 0;
        else

            push_1 <= '0';
            push_2 <= '0';
            a <= '0';

            case state is

            ------------------------------------------------
            -- IDLE
            ------------------------------------------------

            when IDLE =>

                if r = '1' and w(25 downto 24)="01" and push_ack_1 = '1' then
                
                        push_1 <= '1';
                        push_data_1 <= w;
                        a <= '1';
                        dest_reg <= '0';
			if to_integer(unsigned(w(23 downto 8))) > 1 then
		             state <= PAUSE;
		             length_reg <= to_integer(unsigned(w(23 downto 8))) - 1;
		        else
		            state <= DONE;
		        end if;
		                
		elsif r = '1' and w(25 downto 24)="10" and push_ack_2 = '1' then
			push_2 <= '1';
                        push_data_2 <= w;
                        a <= '1';
                        dest_reg <= '1';
			if to_integer(unsigned(w(23 downto 8))) > 1 then
		            state <= PAUSE;
		            length_reg <= to_integer(unsigned(w(23 downto 8))) - 1;
		            else
		               state <= DONE;
		             end if;
		                
                else
	           state <= IDLE;
		   push_1 <= '0';
		   push_2 <= '0';
                   push_data_1 <= (others => '0');
		   push_data_2 <= (others => '0');
		   a <= '0';
                end if;
                
	     when PAUSE =>        -- Extra State for the word change to happen in the packet.
	         
	            push_1 <= '0';
	            push_data_1 <= (others =>'0');
	            push_2 <= '0';
	            push_data_2 <= (others => '0');
	            a <= '0';
	            state <= SEND;
	            
             when SEND =>

                if dest_reg = '0' then
                
                if push_ack_1 = '1' then
                        push_1 <= '1';
	                    push_data_1 <= w;
	                    a <= '1';
	                    length_reg <= length_reg - 1;
	                    if length_reg = 1 then
		                    state <= DONE;
		             else
		                state <= PAUSE;   -- if more words are there in the packets
		             end if;
		 else
		      state <= SEND;
		 end if;

                else     -----dest_reg  = '1'
                
                if push_ack_2 = '1' then
                       push_2 <= '1';
	               push_data_2 <= w;
	               a <= '1';
	               length_reg <= length_reg - 1;
	               if length_reg = 1 then
		                state <= DONE;
		        else
                            state <= PAUSE;   -- if more words are there in the packets
		        end if;
		else
		     state <= SEND;
	        end if;

                end if;
	            
            ------------------------------------------------
                -- DONE
            ------------------------------------------------

            when DONE =>
                state <= IDLE;
                push_1 <= '0';
                push_data_1 <= (others =>'0');
                push_2  <= '0';
                push_data_2 <= (others =>'0');
                dest_reg <= '0';
                a <= '0';
        end case;

        end if;

    end if;
end process;

end rtl;
