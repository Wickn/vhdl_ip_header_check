LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE IEEE.std_logic_textio.all;
use ieee.numeric_std.all;
use ieee.std_logic_unsigned.all;
LIBRARY STD;
USE STD.textio.all;

entity header_checksum_tb is
end header_checksum_tb;

architecture testbench of header_checksum_tb is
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
	
	-- Clock period definitions
	constant clk_period: time:=10 ns;

begin

	uut: header_checksum
		port map (
			clk 				=> clk,					-- clock signal
			reset 			=> reset_tb,			-- reset
			start_of_data 	=> start_of_data_tb,	-- start of ip packet on data_in, i.e. first byte of header
			data_in 			=> data_in_tb,			-- actual IP packet data
			chksum_calc 	=> chksum_calc_tb,	-- raised 1. cycle when cksum calc result is available on cksum_ok
			chksum_ok 		=> chksum_ok_tb,		-- shows if checksum is valid (only used when cksum_calc = '1')
			chksum_ok_cnt 	=> chksum_ok_cnt_tb,	-- count number of good checksums
			chksum_ko_cnt 	=> chksum_ko_cnt_tb	-- count number of bad  checksums
		);
	
	clk_process : process
	begin
		clk<='0';
		wait for clk_period/2;
		clk<='1';
		wait for clk_period/2;
	end process;
	
	stimulus : process(clk)
		file packets : TEXT open READ_MODE is "input_packets.txt";
		
		variable current_read_line 	: line;
		variable current_read_field1 	: std_logic_vector(7 downto 0);
		variable current_read_field2 	: std_logic;
		variable current_read_field3 	: std_logic;
	begin
		if rising_edge(clk) then
			readline(packets, current_read_line);
			hread(current_read_line, current_read_field1);
			read(current_read_line, current_read_field2);
			read(current_read_line, current_read_field3);
			
			data_in_tb <= current_read_field1;
			start_of_data_tb <= current_read_field2;
			reset_tb <= current_read_field3;
		end if;
	end process;
end testbench;