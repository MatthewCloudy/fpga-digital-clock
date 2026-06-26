LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY top IS
    PORT (
        clk  : IN STD_LOGIC;
        btnC : IN STD_LOGIC;
        btnU : IN STD_LOGIC;
        btnD : IN STD_LOGIC;
        btnL : IN STD_LOGIC;
        btnR : IN STD_LOGIC;
        seg  : OUT STD_LOGIC_VECTOR (6 DOWNTO 0);
        an   : OUT STD_LOGIC_VECTOR (3 DOWNTO 0)
    );
END top;

ARCHITECTURE behavioural OF top IS
signal LED_number: integer := 0;
signal LED_display: integer := 0;
signal minutes: integer range 0 to 59 := 0;
signal minutes_ones_digit: integer := 0;
signal minutes_tens_digit: integer := 0;
signal hours: integer range 0 to 23 := 0;
signal hours_ones_digit: integer := 0;
signal hours_tens_digit: integer := 0;
signal counter : integer range 0 to 3 := 0;
signal second: natural range 0 to 60 := 0;
signal clk_ticks: natural range 0 to 100_000_000 := 0;
signal button_ticks: natural range 0 to 10_000_000 := 0;
signal refresh_counter: natural range 0 to 100_000 := 0;
signal button_flag: bit := '0';
BEGIN
    -- wlaczenie odpowiednich segmentow wyswietlacza
    process(LED_number)
    BEGIN
        case LED_number is
            when 0 => seg <= "1000000";
            when 1 => seg <= "1111001";
            when 2 => seg <= "0100100";
            when 3 => seg <= "0110000";
            when 4 => seg <= "0011001";
            when 5 => seg <= "0010010";
            when 6 => seg <= "0000010";
            when 7 => seg <= "1111000";
            when 8 => seg <= "0000000";
            when 9 => seg <= "0010000";
            when others => seg <= "1111111";
        end case;
    END process;
    
    -- wyswietlanie odpowiedniej liczby na danym wyswietlaczu
    process(LED_display)
    BEGIN
        case LED_display is
            when 0 => 
                an <= "0111";
                LED_number <= hours_tens_digit;
            when 1 => 
                an <= "1011";
                LED_number <= hours_ones_digit;  
            when 2 => 
                an <= "1101";
                LED_number <= minutes_tens_digit;
            when 3 => 
                an <= "1110";
                LED_number <= minutes_ones_digit;
            when others =>
                an <= "1111";
        END case;
    END process;
    
    -- przelaczanie na kolejne wyswietlacze
    process(clk)
    BEGIN
        if rising_edge(clk) then
            refresh_counter <= refresh_counter + 1;
            if refresh_counter = 100_000 then
                refresh_counter <= 0;
                LED_display <= counter;    
                counter <= counter + 1;
                if counter > 3 then
                    counter <= 0;
                END if;
            END if;
        END if;
    END process;
    
    -- logika zwiekszania sygnalow zliczajacych minuty i godziny
    process(clk)
    BEGIN
        if rising_edge(clk) then
            if btnC = '0' AND btnL = '0' AND btnR = '0' AND btnU = '0' AND btnD = '0' and button_flag = '0' then
                if clk_ticks = 100_000_000 then
                    clk_ticks <= 0;
                    if second = 59 then
                        second <= 0;
                        if minutes > 58 then
                            minutes <= 0;
    
                            if hours > 22 then
                                hours <= 0;
                            else
                                hours <= hours + 1;
                            end if;
                        else
                            minutes <= minutes + 1;
                        end if;
                    else
                        second <= second + 1;
                    end if;
                else
                    clk_ticks <= clk_ticks + 1;
                end if;
            end if;
            
            if btnC = '0' AND btnL = '0' AND btnR = '0' AND btnU = '0' AND btnD = '0' and button_flag = '1' then
                if button_ticks = 10_000_000 then
                    button_ticks <= 0;
                    button_flag <= '0';
                else
                    button_ticks <= button_ticks + 1;
                end if;
            end if;
        
            if btnC = '1' AND button_flag = '0' then
                button_flag <= '1';
                second <= 0;
                minutes <= 0;
                hours <= 0;
                clk_ticks <= 0;
            end if;
            
            if btnU = '1' then
                if button_flag = '0' then
                    button_flag <= '1';
                    if hours = 23 then
                        hours <= 0;
                    else
                        hours <= hours + 1;
                    end if;
                end if;
            end if;
            
            if btnD = '1' then
                if button_flag = '0' then
                    button_flag <= '1';
                    if hours = 0 then
                        hours <= 23;
                    else
                        hours <= hours - 1;
                    end if;
                end if;
            end if;
            
            if btnR = '1' then
                if button_flag = '0' then
                    button_flag <= '1';
                    if minutes = 59 then
                        minutes <= 0;
                    else
                        minutes <= minutes + 1;
                    end if;
                end if;
            end if;
            
            if btnL = '1' then
                if button_flag = '0' then
                    button_flag <= '1';
                    if minutes = 0 then
                        minutes <= 59;
                    else
                        minutes <= minutes - 1;
                    end if;
                end if;
            end if;
          
        end if;
 
    END process;
    
    process(minutes)
    BEGIN
        minutes_tens_digit <= minutes / 10;
        minutes_ones_digit <= minutes mod 10;
    END process;
    
    process(hours)
    BEGIN
        hours_tens_digit <= hours / 10;
        hours_ones_digit <= hours mod 10;
    END process;
END behavioural; 