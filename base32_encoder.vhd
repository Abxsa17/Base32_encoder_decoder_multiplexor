library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
--FUNCIONA PERFECTAMENTE 23-12-24
entity Base32Encoder is
    Port (
        clk         : IN  std_logic;
        reset       : IN  std_logic;
        port_id     : IN  std_logic_vector(7 downto 0);
        write_strobe: IN  std_logic;
        puerto_entrada     : IN  std_logic_vector(7 downto 0);
        puerto_salida_uno    : OUT std_logic_vector(7 downto 0);
        puerto_salida_dos    : OUT std_logic_vector(7 downto 0)
    );
end Base32Encoder;

architecture Behavioral of Base32Encoder is
    signal first5           : std_logic_vector(4 downto 0); -- Primeros 5 bits
    signal last5            : std_logic_vector(4 downto 0); -- Ultimos 5 bits
    signal toggle           : std_logic := '0'; -- Alterna entre las dos salidas
begin
    process(clk, reset)
    begin 
        if reset = '1' then
            puerto_salida_uno <= (others => '0'); -- Resetear salida
				puerto_salida_dos <= (others => '0'); -- Resetear salida
            toggle <= '0'; -- Reiniciar el alternador
				first5 <= (others => '0');
			   last5 <= (others => '0');
        elsif rising_edge(clk) then
            if write_strobe = '1' and port_id = x"82" then --agregado lo del port id
                -- Concatenar los 8 bits de entrada con "00"
                first5 <= puerto_entrada(7 downto 3);
                last5 <= puerto_entrada(2 downto 0)& "00";
                toggle <= '0'; -- Reiniciar el alternador
                elsif toggle = '0' then
                    -- Decodificar los primeros 5 bits (first5)
                    case first5 is
                        when "00000" => puerto_salida_uno <= "01000001"; -- A
                        when "00001" => puerto_salida_uno <= "01000010"; -- B
                        when "00010" => puerto_salida_uno <= "01000011"; -- C
                        when "00011" => puerto_salida_uno <= "01000100"; -- D
                        when "00100" => puerto_salida_uno <= "01000101"; -- E
                        when "00101" => puerto_salida_uno <= "01000110"; -- F
                        when "00110" => puerto_salida_uno <= "01000111"; -- G
                        when "00111" => puerto_salida_uno <= "01001000"; -- H
                        when "01000" => puerto_salida_uno <= "01001001"; -- I
                        when "01001" => puerto_salida_uno <= "01001010"; -- J
                        when "01010" => puerto_salida_uno <= "01001011"; -- K
                        when "01011" => puerto_salida_uno <= "01001100"; -- L
                        when "01100" => puerto_salida_uno <= "01001101"; -- M
                        when "01101" => puerto_salida_uno <= "01001110"; -- N
                        when "01110" => puerto_salida_uno <= "01001111"; -- O
                        when "01111" => puerto_salida_uno <= "01010000"; -- P
                        when "10000" => puerto_salida_uno <= "01010001"; -- Q
                        when "10001" => puerto_salida_uno <= "01010010"; -- R
                        when "10010" => puerto_salida_uno <= "01010011"; -- S
                        when "10011" => puerto_salida_uno <= "01010100"; -- T
                        when "10100" => puerto_salida_uno <= "01010101"; -- U
                        when "10101" => puerto_salida_uno <= "01010110"; -- V
                        when "10110" => puerto_salida_uno <= "01010111"; -- W
                        when "10111" => puerto_salida_uno <= "01011000"; -- X
                        when "11000" => puerto_salida_uno <= "01011001"; -- Y
                        when "11001" => puerto_salida_uno <= "01011010"; -- Z
                        when "11010" => puerto_salida_uno <= "00110010"; -- 2
                        when "11011" => puerto_salida_uno <= "00110011"; -- 3
                        when "11100" => puerto_salida_uno <= "00110100"; -- 4
                        when "11101" => puerto_salida_uno <= "00110101"; -- 5
                        when "11110" => puerto_salida_uno <= "00110110"; -- 6
                        when "11111" => puerto_salida_uno <= "00110111"; -- 7
                        when others => puerto_salida_uno <= "00111111"; -- '?'
                    end case;
                    toggle <= '1'; -- Alternar para la proxima salida
                else
                    -- Decodificar los a los ultimos 5 bits (last5)
						  
                    case last5 is
                        when "00000" => puerto_salida_dos <= "01000001"; -- A
                        when "00001" => puerto_salida_dos <= "01000010"; -- B
                        when "00010" => puerto_salida_dos <= "01000011"; -- C
                        when "00011" => puerto_salida_dos <= "01000100"; -- D
                        when "00100" => puerto_salida_dos <= "01000101"; -- E
                        when "00101" => puerto_salida_dos <= "01000110"; -- F
                        when "00110" => puerto_salida_dos <= "01000111"; -- G
                        when "00111" => puerto_salida_dos <= "01001000"; -- H
                        when "01000" => puerto_salida_dos <= "01001001"; -- I
                        when "01001" => puerto_salida_dos <= "01001010"; -- J
                        when "01010" => puerto_salida_dos <= "01001011"; -- K
                        when "01011" => puerto_salida_dos <= "01001100"; -- L
                        when "01100" => puerto_salida_dos <= "01001101"; -- M
                        when "01101" => puerto_salida_dos <= "01001110"; -- N
                        when "01110" => puerto_salida_dos <= "01001111"; -- O
                        when "01111" => puerto_salida_dos <= "01010000"; -- P
                        when "10000" => puerto_salida_dos <= "01010001"; -- Q
                        when "10001" => puerto_salida_dos <= "01010010"; -- R
                        when "10010" => puerto_salida_dos <= "01010011"; -- S
                        when "10011" => puerto_salida_dos <= "01010100"; -- T
                        when "10100" => puerto_salida_dos <= "01010101"; -- U
                        when "10101" => puerto_salida_dos <= "01010110"; -- V
                        when "10110" => puerto_salida_dos <= "01010111"; -- W
                        when "10111" => puerto_salida_dos <= "01011000"; -- X
                        when "11000" => puerto_salida_dos <= "01011001"; -- Y
                        when "11001" => puerto_salida_dos <= "01011010"; -- Z
                        when "11010" => puerto_salida_dos <= "00110010"; -- 2
                        when "11011" => puerto_salida_dos <= "00110011"; -- 3
                        when "11100" => puerto_salida_dos <= "00110100"; -- 4
                        when "11101" => puerto_salida_dos <= "00110101"; -- 5
                        when "11110" => puerto_salida_dos <= "00110110"; -- 6
                        when "11111" => puerto_salida_dos <= "00110111"; -- 7
                        when others =>  puerto_salida_dos  <= "00111111"; -- '?'
                    end case;
                    toggle <= '0'; -- Alternar para la proxima salida
                end if;
            end if;
    end process;
end Behavioral;

