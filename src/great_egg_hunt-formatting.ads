package Great_Egg_Hunt.Formatting is

   --  Right-align a decimal value, padding with leading zeroes to Width.
   function Pad (Val : Integer; Width : Positive := 2) return String;

   --  Decimal image without the leading space added by Integer'Image.
   function Trim_Image (Val : Integer) return String;

   --  Whether chickens should blink on the victory countdown.
   function Is_Blinking (Victory_Timer : Integer) return Boolean;

   type Board_Layout is record
      Line_Offset : Integer;
      Col_Offset  : Integer;
   end record;

   --  Compute non-negative board offsets for a terminal size.
   function Board_Layout_For
     (Terminal_Lines : Integer; Terminal_Cols : Integer) return Board_Layout;

   --  Compute the starting column for text centered in Terminal_Cols.
   function Center_Column
     (Terminal_Cols : Integer; Text_Length : Natural) return Integer;

   --  Build the centered stats line shown below the board.
   function Stats_Line
     (Steps_Taken : Integer; Eggs_Carried : Integer) return String;

end Great_Egg_Hunt.Formatting;
