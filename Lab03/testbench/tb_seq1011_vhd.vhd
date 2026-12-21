-- ============================================================================
-- DSD Lab 3 - testbench for seq1011_moore_vhd (GHDL)
--   ghdl -a seq1011_moore_vhd.vhd tb_seq1011_vhd.vhd
--   ghdl -e tb_seq1011_vhd ; ghdl -r tb_seq1011_vhd
-- Same input stream as the Ex2 test table: 1 0 1 1 0 1 1 1 0 1 1
-- ============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_seq1011_vhd is
end entity;

architecture sim of tb_seq1011_vhd is
  signal clk   : std_logic := '0';
  signal rst_n : std_logic := '0';
  signal en, x, z : std_logic := '0';
  signal state : std_logic_vector(2 downto 0);
  type int_arr is array (0 to 10) of integer;
  constant bits : std_logic_vector(0 to 10) := "10110111011";
  constant exp  : int_arr := (1, 2, 3, 4, 2, 3, 4, 1, 2, 3, 4);
begin
  clk <= not clk after 10 ns;

  dut : entity work.seq1011_moore_vhd
    port map (clk => clk, rst_n => rst_n, en => en, x => x, z => z, state => state);

  process
    variable errors, hits : integer := 0;
  begin
    wait for 35 ns;
    rst_n <= '1';
    for i in 0 to 10 loop
      wait until falling_edge(clk);
      x  <= bits(i);
      en <= '1';
      wait until falling_edge(clk);
      en <= '0';
      if to_integer(unsigned(state)) /= exp(i) or
         (z = '1') /= (exp(i) = 4) then
        report "bit " & integer'image(i + 1) & ": state " &
               integer'image(to_integer(unsigned(state))) severity error;
        errors := errors + 1;
      end if;
      if z = '1' then hits := hits + 1; end if;
    end loop;
    if errors = 0 and hits = 3 then
      report "VHDL Moore 1011 detector: ALL PASS (11 bits, 3 detections)";
    else
      report "VHDL Moore 1011 detector: FAILED" severity error;
    end if;
    wait;
  end process;
end architecture;
