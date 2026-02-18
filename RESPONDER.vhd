library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity responder is
    Port ( 
        clk         : in  std_logic;
        operand     : in  std_logic_vector(7 downto 0);
        Y      : out std_logic_vector(7 downto 0)
    );
end responder;

architecture Behavioral of responder is
begin
    process(clk)
    begin
        if rising_edge(clk) then
            -- Incrementa el operando en 1
            Y <= std_logic_vector(unsigned(operand) + 1);
        end if;
    end process;
end Behavioral;