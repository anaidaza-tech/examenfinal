
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;    

entity alu is
  port ( A       : in  std_logic_vector(7 downto 0);   -- Registro A
         B       : in  std_logic_vector(7 downto 0);   -- Registro B
         ALU_Sel : in  std_logic_vector(2 downto 0);   -- operacion
         Result  : out std_logic_vector(7 downto 0);   -- resultado
         NZVC    : out std_logic_vector(3 downto 0));  -- banderas
end entity alu;

architecture alu_arch of alu is
begin

  ALU_PROCESS : process (A, B, ALU_Sel)


    variable Sum_uns  : unsigned(8 downto 0);
    variable Diff_uns : unsigned(8 downto 0);

  begin
    if (ALU_Sel = "000") then -- ADDITION (SUMA) 

      --- Sum 
      Sum_uns := unsigned('0' & A) + unsigned('0' & B);
      Result  <= std_logic_vector(Sum_uns(7 downto 0));

      --- Negative(N)
      NZVC(3) <= Sum_uns(7);

      --- Zero Flag (Z)
      if (Sum_uns(7 downto 0) = x"00") then
        NZVC(2) <= '1';
      else
        NZVC(2) <= '0';
      end if;

      --- Overflow (V)
      -- POS + POS = NEG  o  NEG + NEG = POS
      if ((A(7)='0' and B(7)='0' and Sum_uns(7)='1') or
          (A(7)='1' and B(7)='1' and Sum_uns(7)='0')) then
        NZVC(1) <= '1';
      else
        NZVC(1) <= '0';
      end if;

      --- Carry (C) 
      NZVC(0) <= Sum_uns(8);

    elsif (ALU_Sel = "001") then 

      
      Diff_uns := unsigned('0' & A) - unsigned('0' & B);
      Result   <= std_logic_vector(Diff_uns(7 downto 0));

      --- Negative (N)
      NZVC(3) <= Diff_uns(7);

      --- Zero(Z)
      if (Diff_uns(7 downto 0) = x"00") then
        NZVC(2) <= '1';
      else
        NZVC(2) <= '0';
      end if;

      --- Overflow (V) 
      -- POS - NEG = NEG  o  NEG - POS = POS   (libro, pag. 34)
      if ((A(7)='0' and B(7)='1' and Diff_uns(7)='1') or
          (A(7)='1' and B(7)='0' and Diff_uns(7)='0')) then
        NZVC(1) <= '1';
      else
        NZVC(1) <= '0';
      end if;

      --- Borrow (C)
      
      NZVC(0) <= Diff_uns(8);

    else -- no hay operacion

      Result <= x"00";
      NZVC   <= "0000";

    end if;
  end process ALU_PROCESS;

end architecture alu_arch;
