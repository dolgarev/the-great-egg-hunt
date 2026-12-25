with Ada.Strings;
with Ada.Strings.Fixed;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;

package body Great_Egg_Hunt.Formatting is

   function Pad (Val : Integer; Width : Positive := 2) return String is
      S : constant String :=
        Ada.Strings.Fixed.Trim (Val'Image, Ada.Strings.Both);
   begin
      if S'Length < Width then
         return [1 .. Width - S'Length => '0'] & S;
      else
         return S;
      end if;
   end Pad;

   function Trim_Image (Val : Integer) return String is
   begin
      return Ada.Strings.Fixed.Trim (Val'Image, Ada.Strings.Both);
   end Trim_Image;

   function Is_Blinking (Victory_Timer : Integer) return Boolean is
   begin
      return Victory_Timer > 0 and then (Victory_Timer mod 4) < 2;
   end Is_Blinking;

   function Board_Layout_For
     (Terminal_Lines : Integer; Terminal_Cols : Integer) return Board_Layout
   is
      Line_Offset : constant Integer :=
        (Terminal_Lines - (Integer (Screen_Height) + 2)) / 2;
      Col_Offset : constant Integer :=
        (Terminal_Cols - Integer (Screen_Width)) / 2;
   begin
      return
        (Line_Offset => (if Line_Offset < 0 then 0 else Line_Offset),
         Col_Offset  => (if Col_Offset < 0 then 0 else Col_Offset));
   end Board_Layout_For;

   function Center_Column
     (Terminal_Cols : Integer; Text_Length : Natural) return Integer
   is
   begin
      return (Terminal_Cols - Text_Length) / 2;
   end Center_Column;

   function Stats_Line
     (Steps_Taken : Integer; Eggs_Carried : Integer) return String
   is
      Width  : constant Integer := Integer (Screen_Width);
      Info   : constant String :=
        "Steps: " & Pad (Steps_Taken, 3) & "  Carried: " &
        Pad (Eggs_Carried, 1);
      Offset : constant Integer := (Width - Info'Length) / 2;
      Result : String (1 .. Width) := (others => ' ');
   begin
      Result (Offset + 1 .. Offset + Info'Length) := Info;
      return Result;
   end Stats_Line;

end Great_Egg_Hunt.Formatting;
