package body Great_Egg_Hunt.Key_Reader is

   function Read_Key (Win : Window) return Input.Key_Event is
      Raw : constant Real_Key_Code := Get_Keystroke (Win);
   begin
      if Raw = Key_None then
         return Input.Make_Event (Input.Key_None);
      elsif Raw = Key_Cursor_Up then
         return Input.Make_Event (Input.Cursor_Up);
      elsif Raw = Key_Cursor_Down then
         return Input.Make_Event (Input.Cursor_Down);
      elsif Raw = Key_Cursor_Left then
         return Input.Make_Event (Input.Cursor_Left);
      elsif Raw = Key_Cursor_Right then
         return Input.Make_Event (Input.Cursor_Right);
      elsif Raw = Key_Resize then
         return Input.Make_Event (Input.Key_Resize);
      elsif Raw <= 255 then
         return Input.Char_Event (Character'Val (Integer (Raw)));
      else
         return Input.Make_Event (Input.Other_Key);
      end if;
   end Read_Key;

end Great_Egg_Hunt.Key_Reader;
