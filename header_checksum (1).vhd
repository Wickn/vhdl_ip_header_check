library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.std_logic_unsigned.all;
use std.textio.all;

entity header_checksum is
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
end entity header_checksum;

architecture header_checksum_arch of header_checksum is
	signal new_cycle 		: std_logic;

	signal byte_count 	: std_logic_vector(5 downto 0);
	signal header_length : std_logic_vector(5 downto 0);
	signal prev_data_in  : std_logic_vector(7 downto 0);
	
	signal ok_cnt 			: std_logic_vector(15 downto 0);
	signal ko_cnt 			: std_logic_vector(15 downto 0);
	
	signal rolling_sum 	: std_logic_vector(20 downto 0);
begin
	main : process(clk)
	variable temp_sum : std_logic_vector(15 downto 0);
	begin

	chksum_ok_cnt <= ok_cnt;
	chksum_ko_cnt <= ko_cnt;
	
	if rising_edge(clk) then
		chksum_calc <= '0';
---------------------------------------------------
		if (reset = '1') then
			ok_cnt <= (others => '0');
			ko_cnt <= (others => '0');
			byte_count <= (others => '0');
			rolling_sum <= (others => '0');
---------------------------------------------------
		-- if start_of_data = 1
		-- save byte for IHL, reset old rolling checksum
		elsif (start_of_data = '1') then
			header_length <= data_in(3 downto 0) & "00"; -- "00" multiplies by 4 (shifting by two bits, 2^2)
			prev_data_in <= data_in; -- handles byte 0
			rolling_sum <= (others => '0');
			byte_count <= "000001";  -- next byte is byte 1
			new_cycle <= '1';
---------------------------------------------------
		else
			byte_count <= byte_count + 1;
---------------------------------------------------
			-- if byte_count is even
			-- save data as a previous
			-- else add to sum
			if (byte_count(0) = '0') then
				prev_data_in <= data_in;
			else
				rolling_sum <= rolling_sum + (prev_data_in & data_in);
			end if;
---------------------------------------------------
			-- if byte_count = header length
			-- finish checksum calculations
			if ((byte_count) = header_length) and new_cycle = '1' then
				if (rolling_sum(20 downto 16) > 0) then
					temp_sum := rolling_sum(15 downto 0) + rolling_sum(20 downto 16);
				end if;
				temp_sum := not temp_sum;
				if (temp_sum = 0) then
					ok_cnt <= ok_cnt + 1;
					chksum_ok <= '1';
				else
					ko_cnt <= ko_cnt + 1;
					chksum_ok <= '0';
				end if;
				chksum_calc <= '1';
				new_cycle <= '0';
			end if;
---------------------------------------------------
		end if;
	end if;
	end process;
end header_checksum_arch;