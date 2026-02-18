library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
--funciona bien 05/02
entity Base32DecoderORIGINAL is
    Port (
        clk         : IN  std_logic;
        reset       : IN  std_logic;
        port_id     : IN  std_logic_vector(7 downto 0);
        write_strobe: IN  std_logic;
        puerto_entrada_uno : IN  std_logic_vector(7 downto 0);
        puerto_entrada_dos : IN  std_logic_vector(7 downto 0);
        puerto_salida     : OUT std_logic_vector(7 downto 0)
       -- data_ready  : OUT std_logic
    );
end Base32Decoder;

architecture Behavioral of Base32DecoderORIGINAL is
    type state_type is (IDLE, PROCESS_FIRST, PROCESS_SECOND, OUTPUT_DATA);
    signal current_state : state_type := IDLE;
    signal first5       : std_logic_vector(4 downto 0);
    signal last3        : std_logic_vector(2 downto 0);
    signal temp_output  : std_logic_vector(7 downto 0);
begin
    process(clk, reset)
    begin 
        if reset = '1' then
            puerto_salida <= (others => '0');
            first5 <= (others => '0');
            last3 <= (others => '0');
--            data_ready <= '0';
            current_state <= IDLE;
            temp_output <= (others => '0');
            
        elsif rising_edge(clk) then
            case current_state is
                when IDLE =>
--                    data_ready <= '0';
                    if write_strobe = '1' and port_id = x"84" then
                        current_state <= PROCESS_FIRST;
                    end if;

                when PROCESS_FIRST =>
                    -- Decodificar el primer carácter
                    case puerto_entrada_uno is
                        when x"41" => first5 <= "00000"; -- A
                        when x"42" => first5 <= "00001"; -- B
                        when x"43" => first5 <= "00010"; -- C
                        when x"44" => first5 <= "00011"; -- D
                        when x"45" => first5 <= "00100"; -- E
                        when x"46" => first5 <= "00101"; -- F
                        when x"47" => first5 <= "00110"; -- G
                        when x"48" => first5 <= "00111"; -- H
                        when x"49" => first5 <= "01000"; -- I
                        when x"4A" => first5 <= "01001"; -- J
                        when x"4B" => first5 <= "01010"; -- K
                        when x"4C" => first5 <= "01011"; -- L
                        when x"4D" => first5 <= "01100"; -- M
                        when x"4E" => first5 <= "01101"; -- N
                        when x"4F" => first5 <= "01110"; -- O
                        when x"50" => first5 <= "01111"; -- P
                        when x"51" => first5 <= "10000"; -- Q
                        when x"52" => first5 <= "10001"; -- R
                        when x"53" => first5 <= "10010"; -- S
                        when x"54" => first5 <= "10011"; -- T
                        when x"55" => first5 <= "10100"; -- U
                        when x"56" => first5 <= "10101"; -- V
                        when x"57" => first5 <= "10110"; -- W
                        when x"58" => first5 <= "10111"; -- X
                        when x"59" => first5 <= "11000"; -- Y
                        when x"5A" => first5 <= "11001"; -- Z
                        when x"32" => first5 <= "11010"; -- 2
                        when x"33" => first5 <= "11011"; -- 3
                        when x"34" => first5 <= "11100"; -- 4
                        when x"35" => first5 <= "11101"; -- 5
                        when x"36" => first5 <= "11110"; -- 6
                        when x"37" => first5 <= "11111"; -- 7
                        when others => first5 <= "00000";
                    end case;
                    current_state <= PROCESS_SECOND;

                when PROCESS_SECOND =>
                    -- Decodificar el segundo carácter
                   case puerto_entrada_dos is
                        when x"41" => last3 <= "000"; -- A
                        when x"42" => last3 <= "000"; -- B 001
                        when x"43" => last3 <= "000"; -- C 010
                        when x"44" => last3 <= "000"; -- D011
                        when x"45" => last3 <= "001"; -- E -100
                        when x"46" => last3 <= "001"; -- 101F
                        when x"47" => last3 <= "001"; -- 110G
                        when x"48" => last3 <= "001"; -- 111H
                        when x"49" => last3 <= "010"; -- I000
                        when x"4A" => last3 <= "010"; -- J1
                        when x"4B" => last3 <= "010"; -- K2
                        when x"4C" => last3 <= "010"; -- L3
                        when x"4D" => last3 <= "011"; -- M4
                        when x"4E" => last3 <= "011"; -- N5
                        when x"4F" => last3 <= "011"; -- O6
                        when x"50" => last3 <= "011"; -- P7
                        when x"51" => last3 <= "100"; -- Q0
                        when x"52" => last3 <= "100"; -- R
                        when x"53" => last3 <= "100"; -- S
                        when x"54" => last3 <= "100"; -- T
								when x"55" => last3 <= "101"; -- U
                        when x"56" => last3 <= "101"; -- V
                        when x"57" => last3 <= "110"; -- W
                        when x"58" => last3 <= "111"; -- X
                        when x"59" => last3 <= "110"; -- Y
                        when x"5A" => last3 <= "110"; -- Z
                        when x"32" => last3 <= "110"; -- 2
                        when x"33" => last3 <= "110"; -- 3
                        when x"34" => last3 <= "111"; -- 4
                        when x"35" => last3 <= "111"; -- 5
                        when x"36" => last3 <= "111"; -- 6
                        when x"37" => last3 <= "111"; -- 7
                        when others => last3 <= "000";
                    end case;
                    current_state <= OUTPUT_DATA;

               -- when OUTPUT_DATA =>
                    -- Combinar los bits decodificados
                   -- temp_output <= first5 & last5(4 downto 2);
                    --puerto_salida <= first5 & last5(4 downto 2);
                   -- data_ready <= '1';
                   -- current_state <= IDLE;
            --end case;
				 when OUTPUT_DATA =>
                    -- Reconstituir el byte original: 5 bits del primero + 3 bits del segundo
                    puerto_salida <= first5 & last3;
                    current_state <= IDLE;
						--  data_ready <= '1';
            end case;
        end if;
    end process;
end Behavioral;