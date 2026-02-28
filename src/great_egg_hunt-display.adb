with Terminal_Interface.Curses; use Terminal_Interface.Curses;

package body Great_Egg_Hunt.Display is
   use type Entities.Row_Type;
   use type Entities.Col_Type;

   procedure Clear_Screen is
   begin
      Clear;
   end Clear_Screen;

   procedure Move_Cursor (Row : Entities.Row_Type; Col : Entities.Col_Type) is
   begin
      Move_Cursor
        (Line => Line_Position (Row - 1), Column => Column_Position (Col - 1));
   end Move_Cursor;

   procedure Hide_Cursor is
      Visibility : Cursor_Visibility := Invisible;
   begin
      Set_Cursor_Visibility (Visibility);
   end Hide_Cursor;

   procedure Show_Cursor is
      Visibility : Cursor_Visibility := Normal;
   begin
      Set_Cursor_Visibility (Visibility);
   end Show_Cursor;

   procedure Put (S : String) is
   begin
      Add (Str => S);
   end Put;

   procedure Put_Line (S : String) is
   begin
      Add (Str => S);
      New_Line;
   end Put_Line;

   procedure New_Line is
   begin
      Add (Ch => Character'Val (10));
   end New_Line;

end Great_Egg_Hunt.Display;
