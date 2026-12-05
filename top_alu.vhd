
library IEEE;
use IEEE.std_logic_1164.all;

entity top_alu is
  port ( SW      : in  std_logic_vector(9 downto 0);  -- switches SW0-SW9
         DIP     : in  std_logic_vector(7 downto 0);  -- dip-switch externo
         LEDG    : out std_logic_vector(9 downto 0);  
         HEX0_D  : out std_logic_vector(6 downto 0);  -- display 0
         HEX1_D  : out std_logic_vector(6 downto 0);  -- display 1
         HEX2_D  : out std_logic_vector(6 downto 0);  -- display 2
         HEX3_D  : out std_logic_vector(6 downto 0);  -- display 3
         HEX0_DP : out std_logic;                     
         HEX1_DP : out std_logic;
         HEX2_DP : out std_logic;
         HEX3_DP : out std_logic);
end entity top_alu;

architecture top_alu_arch of top_alu is

  component alu
    port ( A       : in  std_logic_vector(7 downto 0);
           B       : in  std_logic_vector(7 downto 0);
           ALU_Sel : in  std_logic_vector(2 downto 0);
           Result  : out std_logic_vector(7 downto 0);
           NZVC    : out std_logic_vector(3 downto 0));
  end component;

  component dec7seg
    port ( hex : in  std_logic_vector(3 downto 0);
           seg : out std_logic_vector(6 downto 0));
  end component;

  signal A          : std_logic_vector(7 downto 0);
  signal B          : std_logic_vector(7 downto 0);
  signal ALU_Sel    : std_logic_vector(2 downto 0);
  signal ALU_Result : std_logic_vector(7 downto 0);
  signal NZVC       : std_logic_vector(3 downto 0);

begin

  -- Entradas
  
  A <= SW(7 downto 0);             
  B <= not DIP;
  ALU_Sel <= '0' & SW(9) & SW(8);   


  -- ALU

  U1 : alu
    port map ( A       => A,
               B       => B,
               ALU_Sel => ALU_Sel,
               Result  => ALU_Result,
               NZVC    => NZVC);

  -- Salidas

  LEDG(3 downto 0) <= NZVC;         -- LEDG3=N LEDG2=Z LEDG1=V LEDG0=C
  LEDG(9 downto 4) <= "000000";     -- LEDs que no se usan, apagados

  -- Display 3 y 2: resultado de la ALU
  D3 : dec7seg port map (hex => ALU_Result(7 downto 4), seg => HEX3_D);
  D2 : dec7seg port map (hex => ALU_Result(3 downto 0), seg => HEX2_D);

  -- Display 1 y 0: registro B (lo que se marca en el dip-switch)
  D1 : dec7seg port map (hex => B(7 downto 4), seg => HEX1_D);
  D0 : dec7seg port map (hex => B(3 downto 0), seg => HEX0_D);

  -- activos en bajo: '1' = apagado
  HEX0_DP <= '1';
  HEX1_DP <= '1';
  HEX2_DP <= '1';
  HEX3_DP <= '1';

end architecture top_alu_arch;
