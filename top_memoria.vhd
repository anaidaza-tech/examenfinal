
library IEEE;
use IEEE.std_logic_1164.all;

entity top_memoria is
  port ( CLOCK_50 : in  std_logic;                     -- reloj 50 MHz (G21)
         SW       : in  std_logic_vector(9 downto 0);  -- switches SW0-SW9
         DIP      : in  std_logic_vector(7 downto 0);  -- dip-switch externo
         LEDG     : out std_logic_vector(9 downto 0);  
         HEX0_D   : out std_logic_vector(6 downto 0);  -- display 0
         HEX1_D   : out std_logic_vector(6 downto 0);  -- display 1
         HEX2_D   : out std_logic_vector(6 downto 0);  -- display 2
         HEX3_D   : out std_logic_vector(6 downto 0);  -- display 3
         HEX0_DP  : out std_logic;                     
         HEX1_DP  : out std_logic;
         HEX2_DP  : out std_logic;
         HEX3_DP  : out std_logic);
end entity top_memoria;

architecture top_memoria_arch of top_memoria is

  component memory
    port ( address     : in  std_logic_vector(7 downto 0);
           data_in     : in  std_logic_vector(7 downto 0);
           write       : in  std_logic;
           clock       : in  std_logic;
           reset       : in  std_logic;
           data_out    : out std_logic_vector(7 downto 0);
           port_out_00 : out std_logic_vector(7 downto 0));
  end component;

  component dec7seg
    port ( hex : in  std_logic_vector(3 downto 0);
           seg : out std_logic_vector(6 downto 0));
  end component;

  signal address     : std_logic_vector(7 downto 0);
  signal data_in     : std_logic_vector(7 downto 0);
  signal data_out    : std_logic_vector(7 downto 0);
  signal write_s     : std_logic;
  signal reset_n     : std_logic;
  signal port_out_00 : std_logic_vector(7 downto 0);

begin

  -- Entradas
  
  address <= SW(7 downto 0);  
  
  data_in <= not DIP;
  write_s <= SW(8);            -- SW8 arriba = escribir
  reset_n <= not SW(9);        -- SW9 arriba = reset. Se invierte porque el
                            

  U1 : memory
    port map ( address     => address,
               data_in     => data_in,
               write       => write_s,
               clock       => CLOCK_50,
               reset       => reset_n,
               data_out    => data_out,
               port_out_00 => port_out_00);

  LEDG(7 downto 0) <= port_out_00;   
  LEDG(8)          <= SW(8);         
  LEDG(9)          <= SW(9);         

  -- Display 3 y 2: dato leido (data_out)
  D3 : dec7seg port map (hex => data_out(7 downto 4), seg => HEX3_D);
  D2 : dec7seg port map (hex => data_out(3 downto 0), seg => HEX2_D);

  -- Display 1 y 0: direccion (donde esta guardado el dato)
  D1 : dec7seg port map (hex => address(7 downto 4), seg => HEX1_D);
  D0 : dec7seg port map (hex => address(3 downto 0), seg => HEX0_D);

  -- Puntos decimales apagados (activos en bajo: '1' = apagado)
  HEX0_DP <= '1';
  HEX1_DP <= '1';
  HEX2_DP <= '1';
  HEX3_DP <= '1';

end architecture top_memoria_arch;
