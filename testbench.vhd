library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity testbench is
end entity;

architecture sim of testbench is
  -- 100 MHz clock -> 1 / 100e6 = 10 ns period
  constant CLK_PERIOD : time := 10 ns;

  -- Signals wired to top.vhd
  signal clk      : std_logic := '0';
-- signal rst      : std_logic := '1';
  -- signal sw    : std_logic_vector(15 downto 0) := (others => '0');
  -- signal led   : std_logic_vector(15 downto 0);

  signal sim_done : boolean := false;
begin

  -- Instantiate top.vhd
  top: entity work.top
    port map (
      clk => clk
    --   rst => rst
      -- sw  => sw,
      -- led => led
    );

  -- 100 MHz clock generator
  clk_gen: process
  begin
    while not sim_done loop
      clk <= '0';
      wait for CLK_PERIOD / 2;
      clk <= '1';
      wait for CLK_PERIOD / 2;
    end loop;
    wait;
  end process;

  -- Stimulus sequence
  stim: process
  begin
    -- Hold reset active for 5 clock cycles
    -- rst <= '1';
    -- wait for CLK_PERIOD * 5;

    -- -- Release reset on falling edge to avoid race conditions
    -- wait until falling_edge(clk);
    -- rst <= '0';

    -- Run simulation for 100 clock cycles (1 us) — adjust as needed
    wait for CLK_PERIOD * 100;

    -- Stop clock and end simulation cleanly
    sim_done <= true;
    wait;
  end process;

end architecture;