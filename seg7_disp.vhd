library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity seg7_disp is
    port(
        clk             : in std_logic;
        rst_n           : in std_logic;
        tick            : in std_logic;
        segments        : out std_logic_vector (7 downto 0);    -- DP G F E D C R A
        digits          : out std_logic_vector (3 downto 0);    -- D1 D2 D3 D4
        disp_val        : in unsigned(13 downto 0);             -- 0 to 9999-ish
        disp_val_valid  : in std_logic;
        dp_pos          : in std_logic_vector(3 downto 0) := "1000"
    );
end entity;

architecture behavioral of seg7_disp is
    constant SEG_BLANK : std_logic_vector(7 downto 0) := "00000000";

    function bcd_to_seg(bcd: unsigned(3 downto 0)) return std_logic_vector is
    begin
        case bcd is
            when "0000" => return "00111111"; -- 0 | x"3F" | with DP: x"BF"
            when "0001" => return "00000110"; -- 1 | x"06" | with DP: x"86"
            when "0010" => return "01011011"; -- 2 | x"5B" | with DP: x"DB"
            when "0011" => return "01001111"; -- 3 | x"4F" | with DP: x"CF"
            when "0100" => return "01100110"; -- 4 | x"66" | with DP: x"E6"
            when "0101" => return "01101101"; -- 5 | x"6D" | with DP: x"ED"
            when "0110" => return "01111101"; -- 6 | x"7D" | with DP: x"FD"
            when "0111" => return "00000111"; -- 7 | x"07" | with DP: x"87"
            when "1000" => return "01111111"; -- 8 | x"7F" | with DP: x"FF"
            when "1001" => return "01101111"; -- 9 | x"6F" | with DP: x"EF"
            when others => return SEG_BLANK; -- >9 | Blank
        end case;
    end function;

    function bin_to_bcd(bin : unsigned(13 downto 0)) return unsigned is
        variable bcd : unsigned(15 downto 0) := (others => '0');
        variable tmp : unsigned(13 downto 0) := bin;
    begin
        for i in 0 to 13 loop
            if bcd(3 downto 0)   > 4 then bcd(3 downto 0)   := bcd(3 downto 0)   + 3; end if;
            if bcd(7 downto 4)   > 4 then bcd(7 downto 4)   := bcd(7 downto 4)   + 3; end if;
            if bcd(11 downto 8)  > 4 then bcd(11 downto 8)  := bcd(11 downto 8)  + 3; end if;
            if bcd(15 downto 12) > 4 then bcd(15 downto 12) := bcd(15 downto 12) + 3; end if;
            bcd := bcd(14 downto 0) & tmp(13);
            tmp := tmp(12 downto 0) & '0';
        end loop;
        return bcd;
    end function;

    signal dig_1    : std_logic_vector(7 downto 0)  := SEG_BLANK;
    signal dig_2    : std_logic_vector(7 downto 0)  := SEG_BLANK;
    signal dig_3    : std_logic_vector(7 downto 0)  := SEG_BLANK;
    signal dig_4    : std_logic_vector(7 downto 0)  := SEG_BLANK;
    signal dig_sel  : unsigned(1 downto 0)          := (others => '0');
    signal nseg     : std_logic_vector(7 downto 0)  := (others => '0');
    signal ndig     : std_logic_vector(3 downto 0)  := (others => '0');

begin
    update: process(clk)
    variable bcd : unsigned(15 downto 0);
    begin
        if rising_edge(clk) then
            if rst_n = '0' then
                dig_1 <= SEG_BLANK;
                dig_2 <= SEG_BLANK;
                dig_3 <= SEG_BLANK;
                dig_4 <= SEG_BLANK;
                dig_sel <= (others => '0');
                nseg    <= (others => '0');
                ndig    <= (others => '0');

            else
                if disp_val_valid = '1' then
                    bcd := bin_to_bcd(disp_val);
                    dig_1 <= bcd_to_seg(bcd(15 downto 12));
                    dig_2 <= bcd_to_seg(bcd(11 downto 8));
                    dig_3 <= bcd_to_seg(bcd(7 downto 4));
                    dig_4 <= bcd_to_seg(bcd(3 downto 0)); 
                end if;

                if tick = '1' then
                    dig_sel <= dig_sel + 1;
                    case dig_sel is
                        when "00" =>
                            nseg <= dig_1 or (dp_pos(3) & "0000000");
                            ndig <= "1000";
                        when "01" =>
                            nseg <= dig_2 or (dp_pos(2) & "0000000");
                            ndig <= "0100";
                        when "10" =>
                            nseg <= dig_3 or (dp_pos(1) & "0000000");
                            ndig <= "0010";
                        when others =>
                            nseg <= dig_4 or (dp_pos(0) & "0000000");
                            ndig <= "0001";
                    end case;
                end if;
            end if;
        end if;
    end process;

    --flip active L/H here
    segments<=nseg;
    digits<=ndig;
end architecture;