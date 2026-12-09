library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RMS_calc is
    port(
        clk: in std_logic;
        rst_n: in std_logic;
        sample: in std_logic_vector(11 downto 0);
        sample_valid: in std_logic := '0';
        rms_calc_trig: in std_logic := '0';
        rms_out: out unsigned(23 downto 0)
    );
end entity;

architecture behavioral of RMS_calc is
    signal accumulator: unsigned(33 downto 0);
    signal FSM_state: std_logic <= '0';
begin

    --here instance of cordic ip core

    update: process(clk) is
    begin
        if rising_edge(clk) then
            case FSM_state is
                when '0' => --IDLE
                    if rms_calc_trig then
                        accumulator <= accumulator << 10; --division by 1024 = bitshift by 10
                        --here input data in the CORDIC IP core interface
                        FSM_state <= '1';
                    end if;

                when others => --Wait for DOUT
                    FSM_state <= '0';
                    --move output of CORDIC to rms_out
        end if;
    end process;

end architecture;