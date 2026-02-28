with Great_Egg_Hunt.Entities;         use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Game;             use Great_Egg_Hunt.Game;
with Great_Egg_Hunt.Renderer;         use Great_Egg_Hunt.Renderer;
with Great_Egg_Hunt.Settings;         use Great_Egg_Hunt.Settings;
with Terminal_Interface.Curses; use Terminal_Interface.Curses;

procedure Main is

   State         : Game_State;
   Input_Char    : Character;
   Quit          : Boolean := False;
   Last_Move     : Move_Direction;
   Win           : Window;
   Key           : Real_Key_Code;
   Current_Level : Integer := 1;

begin
   Init_Screen;
   Win := Standard_Window;
   Initialize_Colors;

   Set_Echo_Mode (False);
   Set_Cbreak_Mode (True);
   Set_NoDelay_Mode (Win, Mode => True);
   Set_KeyPad_Mode (Win, True);

   Clear;
   Hide_Cursor;

   --  Splash Screen
   Show_Splash_Screen;
   Set_NoDelay_Mode (Win, Mode => False);
   Key := Get_Keystroke (Win);

   --  Level Selection
   Show_Level_Selection (Current_Level);
   if Current_Level = 0 then
      Show_Cursor;
      End_Windows;
      return;
   end if;

   Outer_Loop :
   loop
      Initialize (State, Current_Level);
      Quit := False;

      Play_Session :
      loop
         Draw_Game (State);

         Set_NoDelay_Mode (Win, Mode => True);
         Last_Move := None;

         Input_Loop :
         loop
            Key := Get_Keystroke (Win);
            exit Input_Loop when Key = Key_None;

            if Key = Key_Cursor_Up then
               Last_Move := Great_Egg_Hunt.Entities.Up;
            elsif Key = Key_Cursor_Down then
               Last_Move := Great_Egg_Hunt.Entities.Down;
            elsif Key = Key_Cursor_Left then
               Last_Move := Great_Egg_Hunt.Entities.Left;
            elsif Key = Key_Cursor_Right then
               Last_Move := Great_Egg_Hunt.Entities.Right;
            elsif Key <= 255 then
               Input_Char := Character'Val (Key);
               case Input_Char is
                  when 'w' | 'W' =>
                     Last_Move := Great_Egg_Hunt.Entities.Up;
                  when 's' | 'S' =>
                     Last_Move := Great_Egg_Hunt.Entities.Down;
                  when 'a' | 'A' =>
                     Last_Move := Great_Egg_Hunt.Entities.Left;
                  when 'd' | 'D' =>
                     Last_Move := Great_Egg_Hunt.Entities.Right;
                  when 'q' | 'Q' =>
                     Quit := True;
                     exit Play_Session;
                  when others =>
                     null;
               end case;
            end if;
         end loop Input_Loop;

         if Last_Move /= None then
            Move_Player (State, Last_Move);
         end if;

         Update (State);

         exit Play_Session when State.Game_Over or
           (State.Level_Finished
            and then State.Victory_Timer >= Victory_Duration);

         delay Game_Tick_Delay;
      end loop Play_Session;

      exit Outer_Loop when Quit;

      --  Result Screen
      Set_NoDelay_Mode (Win, Mode => False);
      if State.Game_Over then
         Show_Game_Over (State);
      else
         Show_Level_Complete (State);
      end if;

      Wait_Input :
      loop
         Key := Get_Keystroke (Win);
         if Key <= 255 then
            Input_Char := Character'Val (Key);
            case Input_Char is
               when 'r' | 'R' =>
                  if State.Level_Finished then
                     if Current_Level < Max_Levels then
                        Current_Level := Current_Level + 1;
                     else
                        Current_Level := 1;
                     end if;
                  end if;
                  exit Wait_Input; -- Restart or Next Level
               when 'q' | 'Q' =>
                  Quit := True;
                  exit Wait_Input;
               when others =>
                  null;
            end case;
         end if;
      end loop Wait_Input;

      exit Outer_Loop when Quit;
   end loop Outer_Loop;

   Show_Cursor;
   End_Windows;

end Main;
