with Great_Egg_Hunt.Formatting; use Great_Egg_Hunt.Formatting;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;
with Test_Support;

procedure Test_Formatting is

   procedure Test_Pad is
   begin
      Test_Support.Assert
        (Pad (5, 1) = "5", "pad width 1 keeps a one-digit value");
      Test_Support.Assert
        (Pad (5, 2) = "05", "pad width 2 adds one leading zero");
      Test_Support.Assert
        (Pad (5, 3) = "005", "pad width 3 adds two leading zeroes");
      Test_Support.Assert
        (Pad (123, 2) = "123", "pad keeps values wider than the width");
      Test_Support.Assert
        (Pad (0, 2) = "00", "pad formats zero with leading zeroes");
      Test_Support.Assert
        (Pad (-5, 2) = "-5", "pad keeps a negative value of full width");
      Test_Support.Assert
        (Pad (-42, 2) = "-42", "pad keeps a negative value wider than width");
   end Test_Pad;

   procedure Test_Trim_Image is
   begin
      Test_Support.Assert
        (Trim_Image (10) = "10", "trim image removes leading space");
      Test_Support.Assert
        (Trim_Image (0) = "0", "trim image keeps zero");
      Test_Support.Assert
        (Trim_Image (-3) = "-3", "trim image keeps negative sign");
   end Test_Trim_Image;

   procedure Test_Is_Blinking is
   begin
      Test_Support.Assert
        (not Is_Blinking (0), "chickens do not blink before countdown");
      Test_Support.Assert
        (Is_Blinking (1), "countdown tick 1 blinks chickens");
      Test_Support.Assert
        (not Is_Blinking (2), "countdown tick 2 stops blinking");
      Test_Support.Assert
        (not Is_Blinking (3), "countdown tick 3 stops blinking");
      Test_Support.Assert
        (Is_Blinking (4), "countdown tick 4 blinks again");
      Test_Support.Assert
        (Is_Blinking (5), "countdown tick 5 keeps blinking");
      Test_Support.Assert
        (not Is_Blinking (6), "countdown tick 6 stops blinking");
   end Test_Is_Blinking;

   procedure Test_Board_Layout is
      Layout : Board_Layout;
   begin
      Layout := Board_Layout_For (80, 80);
      Test_Support.Assert_Equal
        (Layout.Line_Offset, 29, "board layout centers 22-line board");
      Test_Support.Assert_Equal
        (Layout.Col_Offset, 5, "board layout centers 70-column board");

      Layout := Board_Layout_For (24, 80);
      Test_Support.Assert_Equal
        (Layout.Line_Offset, 1, "board layout fits 24-line terminal");
      Test_Support.Assert_Equal
        (Layout.Col_Offset, 5, "board layout fits 80-column terminal");

      Layout := Board_Layout_For (22, 70);
      Test_Support.Assert_Equal
        (Layout.Line_Offset, 0, "exact terminal height has zero offset");
      Test_Support.Assert_Equal
        (Layout.Col_Offset, 0, "exact terminal width has zero offset");

      Layout := Board_Layout_For (20, 60);
      Test_Support.Assert_Equal
        (Layout.Line_Offset, 0, "small terminal clamps line offset to zero");
      Test_Support.Assert_Equal
        (Layout.Col_Offset, 0, "small terminal clamps column offset to zero");

      Layout := Board_Layout_For (25, 71);
      Test_Support.Assert_Equal
        (Layout.Line_Offset, 1, "odd extra height divides by two");
      Test_Support.Assert_Equal
        (Layout.Col_Offset, 0, "odd extra width divides by two");
   end Test_Board_Layout;

   procedure Test_Center_Column is
   begin
      Test_Support.Assert_Equal
        (Center_Column (80, 10), 35, "center column for even remainder");
      Test_Support.Assert_Equal
        (Center_Column (80, 11), 34, "center column for odd remainder");
      Test_Support.Assert_Equal
        (Center_Column (70, 70), 0, "full-width text starts at column zero");
      Test_Support.Assert_Equal
        (Center_Column (81, 10), 35, "odd terminal width centers text");
      Test_Support.Assert_Equal
        (Center_Column (60, 70), -5, "center column preserves negative start");
   end Test_Center_Column;

   procedure Test_Stats_Line is
      S : String := Stats_Line (0, 0);
   begin
      Test_Support.Assert_Equal
        (S'Length, Integer (Screen_Width), "stats line spans board width");
      Test_Support.Assert
        (S (25 .. 46) = "Steps: 000  Carried: 0",
         "stats line centers steps and carried egg count");
      Test_Support.Assert
        (S (1) = ' ' and S (Integer (Screen_Width)) = ' ',
         "stats line keeps padding at both ends");

      S := Stats_Line (7, 2);
      Test_Support.Assert
        (S (25 .. 46) = "Steps: 007  Carried: 2",
         "stats line formats nonzero counters");
   end Test_Stats_Line;

begin
   Test_Support.Start;
   Test_Pad;
   Test_Trim_Image;
   Test_Is_Blinking;
   Test_Board_Layout;
   Test_Center_Column;
   Test_Stats_Line;
   Test_Support.Finish ("formatting");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Formatting;
