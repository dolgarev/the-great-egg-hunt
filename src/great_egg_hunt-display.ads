with Great_Egg_Hunt.Entities;

package Great_Egg_Hunt.Display is

   procedure Clear_Screen;
   procedure Move_Cursor (Row : Entities.Row_Type; Col : Entities.Col_Type);
   procedure Hide_Cursor;
   procedure Show_Cursor;

   procedure Put (S : String);
   procedure Put_Line (S : String);
   procedure New_Line;

end Great_Egg_Hunt.Display;
