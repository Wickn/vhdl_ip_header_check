LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE IEEE.std_logic_textio.all;
use ieee.numeric_std.all;
use ieee.std_logic_unsigned.all;
LIBRARY STD;
USE STD.textio.all;

entity DE10_LITE_Empty_Top is
	port(
		LEDR	: out std_logic_vector(9 downto 0);
		KEY 	: in 	std_logic_vector(1 downto 0);
		SW		: in 	std_logic_vector(9 downto 0);
		ADC_CLK_10 : in std_logic
	);
end DE10_LITE_Empty_Top;

architecture DE10_LITE_Empty_Top_xxxx of DE10_LITE_Empty_Top is
	component header_checksum is
		port(
			clk 				: in  std_logic;								-- clock signal
			reset 			: in  std_logic;								-- reset
			start_of_data 	: in  std_logic;								-- start of ip packet on data_in, i.e. first byte of header
			data_in 			: in  std_logic_vector(7 downto 0);		-- actual IP packet data
			chksum_calc 	: out std_logic;								-- raised 1. cycle when cksum calc result is available on cksum_ok
			chksum_ok 		: out std_logic;								-- shows if checksum is valid (only used when cksum_calc = '1')
			chksum_ok_cnt 	: out std_logic_vector(15 downto 0);	-- count number of good checksums
			chksum_ko_cnt 	: out std_logic_vector(15 downto 0)	-- count number of bad  checksums
		);
	end component;

	--Inputs
	signal clk					: std_logic;
	signal reset_tb 			: std_logic;
	signal start_of_data_tb : std_logic;
	signal data_in_tb 		: std_logic_vector(7 downto 0);
	
	--Output
	signal chksum_calc_tb 	: std_logic;
	signal chksum_ok_tb 		: std_logic;
	signal chksum_ok_cnt_tb : std_logic_vector(15 downto 0);
	signal chksum_ko_cnt_tb : std_logic_vector(15 downto 0);
	
	signal Q1, Q2, Q3, g_or_b: std_logic;
	signal counter : std_logic_vector(5 downto 0);
	signal resetreset : std_logic;
	
	type TableArrayType is array (0 to 19) of STD_LOGIC_VECTOR (7 downto 0); 
	constant GoodHeader : TableArrayType := (x"45", x"df", x"ad", x"f8", x"2b", x"f6", x"4b", x"83", x"c6", x"11", x"0e", x"46", x"1f", x"4d", x"ce", x"dc", x"eb", x"7a", x"e6", x"b1");
	constant BadHeader  : TableArrayType := (x"45", x"e3", x"89", x"2c", x"7b", x"f5", x"0d", x"6b", x"80", x"06", x"28", x"0a", x"5d", x"7f", x"09", x"da", x"78", x"8c", x"1f", x"98");
begin

	uut: header_checksum
		port map (
			clk 				=> clk,					-- clock signal
			reset 			=> resetreset,			-- reset
			start_of_data 	=> start_of_data_tb,	-- start of ip packet on data_in, i.e. first byte of header
			data_in 			=> data_in_tb,			-- actual IP packet data
			chksum_calc 	=> chksum_calc_tb,	-- raised 1. cycle when cksum calc result is available on cksum_ok
			chksum_ok 		=> chksum_ok_tb,		-- shows if checksum is valid (only used when cksum_calc = '1')
			chksum_ok_cnt 	=> chksum_ok_cnt_tb,	-- count number of good checksums
			chksum_ko_cnt 	=> chksum_ko_cnt_tb	-- count number of bad  checksums
		);
		clk <= ADC_CLK_10;
		
		resetreset <= not key(0);
		reset_tb <= key(0);
		LEDR(9 downto 5) <= chksum_ko_cnt_tb(4 downto 0);
		LEDR(4 downto 0) <= chksum_ok_cnt_tb(4 downto 0);
		data_in_tb <= GoodHeader(to_integer(unsigned(counter))) when g_or_b = '1' else
		              BadHeader(to_integer(unsigned(counter)));
		stimulus : process(clk)
	begin
		if clk'event and clk='1' then
			if reset_tb = '0' then
				Q1  <= '0';
				Q2  <= '0';
				Q3  <= '0';
				start_of_data_tb <= '0';
				g_or_b <= '0';
				counter <= (others => '0');
			else
				Q1 <= NOT key(1);
				Q2 <= Q1;
				Q3 <= Q2;
				if Q2 = '1' and Q3 = '0' then
					counter <= (others => '0');
					start_of_data_tb <= '1';
					g_or_b <= SW(0);
				else
					start_of_data_tb <= '0';
					if counter /= 19 then
						counter <= counter + 1;
					end if;
				end if;
			end if;
		end if;
	end process;
end DE10_LITE_Empty_Top_xxxx;