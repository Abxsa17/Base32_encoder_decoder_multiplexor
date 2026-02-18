library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity toplevel is
    Port (      port_id : out std_logic_vector(7 downto 0);	--solo para depurar
           write_strobe : out std_logic;	 						--solo para depurar
            read_strobe : out std_logic;							--solo para depurar
               out_port : out std_logic_vector(7 downto 0);	--solo para depurar
                in_port : out std_logic_vector(7 downto 0);	--solo para depurar
						reset : in std_logic;
						  clk : in std_logic;
						   rx : in std_logic;
				         tx : out std_logic;
		     		      LED : out std_logic);	 --led de comprobacion y reset
end toplevel ;

architecture behavioral of toplevel is
----------------------------------------------------------------
-- declaracion del picoblaze
----------------------------------------------------------------
  component Base32Encoder
       Port (
        clk         : IN  std_logic;
        reset       : IN  std_logic;
        port_id     : IN  std_logic_vector(7 downto 0);
        write_strobe: IN  std_logic;
        puerto_entrada     : IN  std_logic_vector(7 downto 0);
        puerto_salida_uno    : OUT std_logic_vector(7 downto 0);
        puerto_salida_dos    : OUT std_logic_vector(7 downto 0)
	    );
	 end component;
	 component Base32Decoder is --Base32Decoder
    Port (
        clk         : IN  std_logic;
        reset       : IN  std_logic;
        port_id     : IN  std_logic_vector(7 downto 0);
        write_strobe: IN  std_logic;
        puerto_entrada : IN std_logic_vector(7 downto 0);
        puerto_salida     : OUT std_logic_vector(7 downto 0)
    );
	 end component;
	 
    component Uppercase_converter
      Port (
        clk          : in std_logic;
        reset        : in std_logic;
        port_id      : in std_logic_vector(7 downto 0);
        write_strobe : in std_logic;
        puerto_entrada      : in std_logic_vector(7 downto 0);
        puerto_salida     : out std_logic_vector(7 downto 0)
    );
	 end component;
	 
  component picoblaze
    Port (      address : out std_logic_vector(7 downto 0);
            instruction : in std_logic_vector(15 downto 0);
                port_id : out std_logic_vector(7 downto 0);
           write_strobe : out std_logic;
               out_port : out std_logic_vector(7 downto 0);
            read_strobe : out std_logic;
                in_port : in std_logic_vector(7 downto 0);
              interrupt : in std_logic;
                  reset : in std_logic; 
						  clk : in std_logic);
    end component;

-----------------------------------------------------------------
-- declaracin de la ROM de programa
-----------------------------------------------------------------
  component ver12 --PROGRAMA ASM COMPILADO testver6, ver_8
    port( address : in std_logic_vector(7 downto 0);
		clk : in std_logic;
		dout : out std_logic_vector(15 downto 0));
    end component;

-----------------------------------------------------------------
-- Signals usadas para conectar el picoblaze y la ROM de programa
-----------------------------------------------------------------
signal     address : std_logic_vector(7 downto 0);
signal instruction : std_logic_vector(15 downto 0);
		
-----------------------------------------------------------------
-- Signals para debugging 
-----------------------------------------------------------------
signal readstrobe: std_logic;
signal writestrobe: std_logic;
signal portid: std_logic_vector(7 downto 0);
signal inport: std_logic_vector(7 downto 0);
signal outport: std_logic_vector(7 downto 0);
signal picoint: std_logic;

type ram_type is array (0 to 127) of std_logic_vector (7 downto 0);
signal RAM : ram_type := (
x"49", x"4E", x"54", x"52", x"4F", x"44", x"55", x"43",
x"45", x"20", x"55", x"4E", x"41", x"20", x"50", x"41",
x"4C", x"41", x"42", x"52", x"41", x"20", x"3A", x"29",
x"00", x"43", x"4F", x"44", x"45", x"3A", x"59", x"2F", 
x"4E", x"00", x"44", x"45", x"43", x"4F", x"44", x"45",
x"3A", x"59", x"2F", x"4E", x"00", x"4D", x"41", x"47",
x"49", x"43", x"3A", x"59", x"2F", x"4E", x"00", x"43",
x"4F", x"44", x"49", x"46", x"49", x"43", x"41", x"44", 
x"4F", x"42", x"33", x"32", x"3A", x"20", x"00", x"44",
x"43", x"4F", x"44", x"49", x"46", x"49", x"43", x"41",
x"44", x"4F", x"42", x"33", x"32", x"3A", x"20", x"00",
x"43", x"4F", x"4d", x"50", x"39", x"3a", x"00", x"00",
x"00", x"00", x"00", x"00", x"00", x"00", x"00", x"00",
x"00", x"00", x"00", x"00", x"00", x"00", x"00", x"00",
x"50", x"41", x"53", x"53", x"57", x"4F", x"52", x"44",
x"3A", x"00", x"00", x"00", x"00", x"00", x"00", x"00"
);

signal rxbuff_out,RAM_out: std_logic_vector(7 downto 0);
 --signals para el codificador
 signal Uppercase_converter_out : std_logic_vector (7 downto 0);
 signal Base32Encoder_outONE : std_logic_vector (7 downto 0);
 signal Base32Encoder_outTWO : std_logic_vector (7 downto 0);
 signal BASE32DECODERESULT : std_logic_vector (7 downto 0);


begin

	LED <= reset; 	-- para comprobar la programacion encendemos
						--	un led cada vez que reseteamos

	read_strobe <= readstrobe;
	write_strobe <= writestrobe;
	port_id <= portid;
	in_port <= inport;
	out_port <= outport;
	picoint <= NOT rx; 
	
	
 	
  processor: picoblaze
    port map(      address => address,
               instruction => instruction,
                   port_id => portid,
              write_strobe => writestrobe,
                  out_port => outport,
               read_strobe => readstrobe,
                   in_port => inport,
                 interrupt => picoint,
                     reset => reset,
                       clk => clk);
							  
							  
	program_coder: Base32Encoder --COMPONENETE CODIFICADOR
		 port map( port_id => portid,
				  write_strobe => writestrobe,
                     reset => reset,
					puerto_entrada => outport,
					puerto_salida_uno  => Base32Encoder_outONE,		
					puerto_salida_dos  => Base32Encoder_outTWO, 
                       clk => clk);
	programa_decoder : Base32Decoder --COMPONENTE DECODIFICADOR
    Port map (
                       clk => clk,
                     reset => reset,
							port_id => portid,        
				  write_strobe => writestrobe,
					puerto_entrada => outport,
				puerto_salida     => BASE32DECODERESULT
    );
							  
	program: Uppercase_converter--COMPONENTE CONVERSOR A MAYUSCULA
		 port map( port_id => portid,
				  write_strobe => writestrobe,
                     reset => reset,
					puerto_entrada => outport,
					puerto_salida  => Uppercase_converter_out,					
                       clk => clk);	  

  modifier: ver12 --NUESTRO PROGRAMA
    port map(     address => address,
              	     dout => instruction,
                      clk => clk);

	--registra el bit tx del puerto de salida, por si ste cambia
	txbuff:process(reset, clk)
	begin
		if (reset='1') then
			tx <= '1';
		elsif rising_edge(clk) then
			if (writestrobe = '1' and portid=x"FF") then
				tx <= outport(0);	
			end if;
		end if;
	end process;
	
	--añade 7ceros a rx para meterlos al puerto de entrada cuando se lea
	rxbuff:process(reset, clk)
	begin
		if (reset='1') then
			rxbuff_out <= (others=>'1');
		elsif rising_edge(clk) then
			if (readstrobe = '1' and portid =x"FF") then
				rxbuff_out <= rx & "0000000";	
			end if;		 
		end if;
	end process;
	
	-- Memoria RAM (escritura sincrona / lectura asincrona)
	process (clk)
	begin
		if (clk'event and clk = '1') then
			if (writestrobe = '1' and portid<x"80") then
				RAM(to_integer(unsigned(portid))) <= outport;
			end if;
		end if;
	end process;
	RAM_out <= RAM(to_integer(unsigned(portid)));
	
-- Multiplexor inport
inport <= RAM_out when (readstrobe = '1' and portid<x"80") else
			 rxbuff_out when (readstrobe = '1' and portid=x"FF") else
			 Uppercase_converter_out when (readstrobe = '1' and portid=x"81") else
			 Base32Encoder_outONE when (readstrobe = '1' and portid=x"82") else
			 Base32Encoder_outTWO when (readstrobe = '1' and portid=x"83") else
			 BASE32DECODERESULT   when (readstrobe = '1' and portid=x"84") else
			 x"00";

end behavioral;