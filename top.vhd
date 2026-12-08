library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity top is
    port(
        clk: in std_logic
    );
end entity;

architecture behavioral of top is
    constant CLK_PER_TICK: integer:=10;
    signal segments_out     : std_logic_vector (7 downto 0);          -- DP G F E D C R A
    signal digits_out       : std_logic_vector (3 downto 0);          -- D1 D2 D3 D4
    signal disp_val         : unsigned(13 downto 0) := (others => '0'); -- 0 to 9999-ish
    signal disp_val_valid   : std_logic := '0';

    signal tick : std_logic := '0';
    signal tick_clk_cntr : integer range 0 to CLK_PER_TICK-1 :=0;
    signal init_done : std_logic := '0';
begin

    tick_gen: process(clk)
    begin
        if rising_edge(clk) then

            -- this sim only
            if init_done='0' then
                disp_val_valid<='1';
                init_done<='1';
            else
                disp_val_valid<='0';
            end if;


            if tick_clk_cntr=CLK_PER_TICK-1 then
                tick_clk_cntr<=0;
                tick<='1';
            else
                tick_clk_cntr<=tick_clk_cntr+1;
                tick<='0';
            end if;
        end if;
    end process;

    display: entity work.seg7_disp
        port map (
            clk            => clk,
            rst_n          => '1',
            tick           => tick,
            segments       => segments_out,
            digits         => digits_out,
            disp_val       => to_unsigned(2137, 14),
            disp_val_valid => disp_val_valid,
            dp_pos         => "0100"
        );

end architecture;