library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Base32Decoder is
    Port (
        clk           : IN  std_logic;
        reset         : IN  std_logic;
        port_id       : IN  std_logic_vector(7 downto 0);
        write_strobe  : IN  std_logic;
        puerto_entrada: IN  std_logic_vector(7 downto 0);
        puerto_salida : OUT std_logic_vector(7 downto 0)
    );
end Base32Decoder;

architecture Behavioral of Base32Decoder is
    type state_type is (ESPERA_PRIMERO, ESPERA_SEGUNDO, PROCESAR);
    signal estado     : state_type := ESPERA_PRIMERO;
    signal primer_char: std_logic_vector(7 downto 0) := (others => '0');
    signal primer_val : std_logic_vector(4 downto 0) := (others => '0');
    signal segundo_val: std_logic_vector(4 downto 0) := (others => '0');
    
begin
    process(clk, reset)
    begin
        if reset = '1' then
            puerto_salida <= (others => '0');
            estado <= ESPERA_PRIMERO;
            primer_char <= (others => '0');
            primer_val <= (others => '0');
            segundo_val <= (others => '0');
        
        elsif rising_edge(clk) then
            -- Maquina de estado para recibir los dos caracteres Base32
            case estado is
                when ESPERA_PRIMERO =>
                    -- Recibe el primer caracter enviado por el usuario
                    if write_strobe = '1' and port_id = x"84" then  -- Mantenemos x"84" como puerto de entrada
                        primer_char <= puerto_entrada;
                        
                        -- Decodificar directamente
                        case puerto_entrada is
                            when x"41" => primer_val <= "00000"; -- A
                            when x"42" => primer_val <= "00001"; -- B
                            when x"43" => primer_val <= "00010"; -- C
                            when x"44" => primer_val <= "00011"; -- D
                            when x"45" => primer_val <= "00100"; -- E
                            when x"46" => primer_val <= "00101"; -- F
                            when x"47" => primer_val <= "00110"; -- G
                            when x"48" => primer_val <= "00111"; -- H
                            when x"49" => primer_val <= "01000"; -- I
                            when x"4A" => primer_val <= "01001"; -- J
                            when x"4B" => primer_val <= "01010"; -- K
                            when x"4C" => primer_val <= "01011"; -- L
                            when x"4D" => primer_val <= "01100"; -- M
                            when x"4E" => primer_val <= "01101"; -- N
                            when x"4F" => primer_val <= "01110"; -- O
                            when x"50" => primer_val <= "01111"; -- P
                            when x"51" => primer_val <= "10000"; -- Q
                            when x"52" => primer_val <= "10001"; -- R
                            when x"53" => primer_val <= "10010"; -- S
                            when x"54" => primer_val <= "10011"; -- T
                            when x"55" => primer_val <= "10100"; -- U
                            when x"56" => primer_val <= "10101"; -- V
                            when x"57" => primer_val <= "10110"; -- W
                            when x"58" => primer_val <= "10111"; -- X
                            when x"59" => primer_val <= "11000"; -- Y
                            when x"5A" => primer_val <= "11001"; -- Z
                            when x"32" => primer_val <= "11010"; -- 2
                            when x"33" => primer_val <= "11011"; -- 3
                            when x"34" => primer_val <= "11100"; -- 4
                            when x"35" => primer_val <= "11101"; -- 5
                            when x"36" => primer_val <= "11110"; -- 6
                            when x"37" => primer_val <= "11111"; -- 7
                            when others => primer_val <= "00000";
                        end case;
                        
                        estado <= ESPERA_SEGUNDO;
                    end if;
                
                when ESPERA_SEGUNDO =>
                    -- Recibe el segundo caracter enviado por el usuario
                    if write_strobe = '1' and port_id = x"84" then  -- Mismo puerto para recibir el segundo caracter
                        -- Decodificar directamente
                        case puerto_entrada is
                            when x"41" => segundo_val <= "00000"; -- A
                            when x"42" => segundo_val <= "00001"; -- B
                            when x"43" => segundo_val <= "00010"; -- C
                            when x"44" => segundo_val <= "00011"; -- D
                            when x"45" => segundo_val <= "00100"; -- E
                            when x"46" => segundo_val <= "00101"; -- F
                            when x"47" => segundo_val <= "00110"; -- G
                            when x"48" => segundo_val <= "00111"; -- H
                            when x"49" => segundo_val <= "01000"; -- I
                            when x"4A" => segundo_val <= "01001"; -- J
                            when x"4B" => segundo_val <= "01010"; -- K
                            when x"4C" => segundo_val <= "01011"; -- L
                            when x"4D" => segundo_val <= "01100"; -- M
                            when x"4E" => segundo_val <= "01101"; -- N
                            when x"4F" => segundo_val <= "01110"; -- O
                            when x"50" => segundo_val <= "01111"; -- P
                            when x"51" => segundo_val <= "10000"; -- Q
                            when x"52" => segundo_val <= "10001"; -- R
                            when x"53" => segundo_val <= "10010"; -- S
                            when x"54" => segundo_val <= "10011"; -- T
                            when x"55" => segundo_val <= "10100"; -- U
                            when x"56" => segundo_val <= "10101"; -- V
                            when x"57" => segundo_val <= "10110"; -- W
                            when x"58" => segundo_val <= "10111"; -- X
                            when x"59" => segundo_val <= "11000"; -- Y
                            when x"5A" => segundo_val <= "11001"; -- Z
                            when x"32" => segundo_val <= "11010"; -- 2
                            when x"33" => segundo_val <= "11011"; -- 3
                            when x"34" => segundo_val <= "11100"; -- 4
                            when x"35" => segundo_val <= "11101"; -- 5
                            when x"36" => segundo_val <= "11110"; -- 6
                            when x"37" => segundo_val <= "11111"; -- 7
                            when others => segundo_val <= "00000";
                        end case;
                        
                        estado <= PROCESAR;
                    end if;
                
                when PROCESAR =>
                    -- Combinar los 5 bits del primer valor con los 3 bits mas significativos del segundo
                    -- Esto reconstruye exactamente lo que hizo el codificador
                    puerto_salida <= primer_val & segundo_val(4 downto 2);
                    estado <= ESPERA_PRIMERO;
            end case;
        end if;
    end process;

end Behavioral;