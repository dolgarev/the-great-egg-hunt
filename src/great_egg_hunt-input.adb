package body Great_Egg_Hunt.Input is

   function Make_Event (Kind : Key_Kind) return Key_Event is
   begin
      return (Kind => Kind, Ch => ASCII.NUL);
   end Make_Event;

   function Char_Event (Ch : Character) return Key_Event is
   begin
      return (Kind => Character_Key, Ch => Ch);
   end Char_Event;

   function Key_From_Code (Code : Integer) return Key_Event is
   begin
      if Code in 0 .. 255 then
         return Char_Event (Character'Val (Code));
      else
         return Make_Event (Other_Key);
      end if;
   end Key_From_Code;

   function Map_Game_Action (Event : Key_Event) return Game_Action is
   begin
      case Event.Kind is
         when Cursor_Up =>
            return Move_Up;
         when Cursor_Down =>
            return Move_Down;
         when Cursor_Left =>
            return Move_Left;
         when Cursor_Right =>
            return Move_Right;
         when Character_Key =>
            case Event.Ch is
               when 'w' | 'W' =>
                  return Move_Up;
               when 's' | 'S' =>
                  return Move_Down;
               when 'a' | 'A' =>
                  return Move_Left;
               when 'd' | 'D' =>
                  return Move_Right;
               when 'q' | 'Q' =>
                  return Game_Quit;
               when others =>
                  return No_Action;
            end case;
         when Key_None | Key_Resize | Other_Key =>
            return No_Action;
      end case;
   end Map_Game_Action;

   function To_Move_Direction (Action : Game_Action) return Move_Direction is
   begin
      case Action is
         when Move_Up =>
            return Up;
         when Move_Down =>
            return Down;
         when Move_Left =>
            return Left;
         when Move_Right =>
            return Right;
         when Game_Quit | No_Action =>
            return None;
      end case;
   end To_Move_Direction;

   function Map_Menu_Action (Event : Key_Event) return Menu_Action is
   begin
      case Event.Kind is
         when Cursor_Up =>
            return Select_Up;
         when Cursor_Down =>
            return Select_Down;
         when Character_Key =>
            case Event.Ch is
               when ' ' | ASCII.LF | ASCII.CR =>
                  return Confirm;
               when 'q' | 'Q' =>
                  return Quit_Menu;
               when others =>
                  return Ignore;
            end case;
         when Key_None | Cursor_Left | Cursor_Right | Key_Resize | Other_Key =>
            return Ignore;
      end case;
   end Map_Menu_Action;

   function Map_Result_Action (Event : Key_Event) return Result_Action is
   begin
      if Event.Kind = Character_Key then
         case Event.Ch is
            when 'r' | 'R' =>
               return Restart;
            when 'q' | 'Q' =>
               return Quit_Game;
            when others =>
               return Wait;
         end case;
      end if;
      return Wait;
   end Map_Result_Action;

end Great_Egg_Hunt.Input;
