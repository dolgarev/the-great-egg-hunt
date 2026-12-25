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

   function Clip_Text
     (Terminal_Lines : Integer;
      Terminal_Cols  : Integer;
      Row            : Integer;
      Start_Col      : Integer;
      Text_Length    : Natural) return Text_Clip
   is
      Max_Col      : Integer := Terminal_Cols - 1;
      First_Offset : Integer;
      Last_Offset  : Integer;
   begin
      if Text_Length = 0
        or else Terminal_Lines <= 0
        or else Terminal_Cols <= 0
        or else Row < 0
        or else Row >= Terminal_Lines
      then
         return
           (Visible => False, Col => 0, First_Char => 0, Last_Char => 0);
      end if;

      if Row = Terminal_Lines - 1 then
         Max_Col := Max_Col - 1;
      end if;

      if Max_Col < 0 or else Start_Col > Max_Col then
         return
           (Visible => False, Col => 0, First_Char => 0, Last_Char => 0);
      end if;

      First_Offset := Integer'Max (0, -Start_Col);
      Last_Offset := Integer'Min (Text_Length - 1, Max_Col - Start_Col);
      if First_Offset > Last_Offset then
         return
           (Visible => False, Col => 0, First_Char => 0, Last_Char => 0);
      end if;

      return
        (Visible    => True,
         Col        => Natural (Integer'Max (0, Start_Col)),
         First_Char => Natural (First_Offset),
         Last_Char  => Natural (Last_Offset));
   end Clip_Text;

   function Cell_Visible
     (Terminal_Lines : Integer;
      Terminal_Cols  : Integer;
      Row            : Integer;
      Col            : Integer) return Boolean
   is
   begin
      return Terminal_Lines > 0
        and then Terminal_Cols > 0
        and then Row >= 0
        and then Row < Terminal_Lines
        and then Col >= 0
        and then Col < Terminal_Cols
        and then not (Row = Terminal_Lines - 1
                      and then Col = Terminal_Cols - 1);
   end Cell_Visible;

end Great_Egg_Hunt.Formatting;
