
library IEEE;
use IEEE.std_logic_1164.all;

entity top_micro is
  port ( CLOCK_50 : in  std_logic;                     -- reloj 50 MHz (G21)
         BUTTON0  : in  std_logic;                     -- cambia de modo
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
end entity top_micro;

architecture top_micro_arch of top_micro is

  component alu
    port ( A       : in  std_logic_vector(7 downto 0);
           B       : in  std_logic_vector(7 downto 0);
           ALU_Sel : in  std_logic_vector(2 downto 0);
           Result  : out std_logic_vector(7 downto 0);
           NZVC    : out std_logic_vector(3 downto 0));
  end component;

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

  -- Selector de modo: '0' = ALU, '1' = MEMORIA
  signal modo   : std_logic := '0';
  signal b_sync : std_logic := '1';   -- boton sincronizado con el reloj
  signal b_prev : std_logic := '1';   -- valor anterior del boton

  -- Señales de la ALU
  signal ALU_Sel    : std_logic_vector(2 downto 0);
  signal ALU_Result : std_logic_vector(7 downto 0);
  signal NZVC       : std_logic_vector(3 downto 0);

  -- Señales de la memoria
  signal mem_write   : std_logic;
  signal mem_reset_n : std_logic;
  signal data_out    : std_logic_vector(7 downto 0);
  signal port_out_00 : std_logic_vector(7 downto 0);

  signal dato_dip : std_logic_vector(7 downto 0);

  signal disp32 : std_logic_vector(7 downto 0);   
  signal disp10 : std_logic_vector(7 downto 0);  

begin

  CAMBIO_MODO : process (CLOCK_50)
  begin
    if (CLOCK_50'event and CLOCK_50 = '1') then
      b_sync <= BUTTON0;
      b_prev <= b_sync;
      if (b_prev = '1' and b_sync = '0') then   -- se acaba de presionar
        modo <= not modo;
      end if;
    end if;
  end process CAMBIO_MODO;

  dato_dip <= not DIP; -- se invierte dipswitch por la configuracion pull-up

  --alu
  
  ALU_Sel <= '0' & SW(9) & SW(8);   -- swd 10 gnd
  
  U1 : alu
    port map ( A       => SW(7 downto 0),
               B       => dato_dip,
               ALU_Sel => ALU_Sel,
               Result  => ALU_Result,
               NZVC    => NZVC);

  -- memoria
  
  mem_write   <= SW(8)     when modo = '1' else '0';
  mem_reset_n <= not SW(9) when modo = '1' else '1';

  U2 : memory
    port map ( address     => SW(7 downto 0),
               data_in     => dato_dip,
               write       => mem_write,
               clock       => CLOCK_50,
               reset       => mem_reset_n,
               data_out    => data_out,
               port_out_00 => port_out_00);

 -- displays
 
  disp32 <= data_out       when modo = '1' else ALU_Result;
  disp10 <= SW(7 downto 0) when modo = '1' else dato_dip;

  D3 : dec7seg port map (hex => disp32(7 downto 4), seg => HEX3_D);
  D2 : dec7seg port map (hex => disp32(3 downto 0), seg => HEX2_D);
  D1 : dec7seg port map (hex => disp10(7 downto 4), seg => HEX1_D);
  D0 : dec7seg port map (hex => disp10(3 downto 0), seg => HEX0_D);

  -- Puntos decimales apagados (activos en bajo: '1' = apagado)
  HEX0_DP <= '1';
  HEX1_DP <= '1';
  HEX2_DP <= '1';
  HEX3_DP <= '1';

 
  LEDG(7 downto 0) <= port_out_00 when modo = '1' else "0000" & NZVC;
  LEDG(8)          <= SW(8)       when modo = '1' else '0';
  LEDG(9)          <= modo;       -- encendido = MODO MEMORIA

end architecture top_micro_arch;
