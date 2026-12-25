with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Game; use Great_Egg_Hunt.Game;
with Great_Egg_Hunt.Renderer; use Great_Egg_Hunt.Renderer;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;
with Great_Egg_Hunt.Input;
with Great_Egg_Hunt.Menu;
with Great_Egg_Hunt.Key_Reader;
with Great_Egg_Hunt.Schedule;
with Terminal_Interface.Curses; use Terminal_Interface.Curses;
with Ada.Environment_Variables;
with Ada.Real_Time; use Ada.Real_Time;

package body Great_Egg_Hunt.Application is

   use type Great_Egg_Hunt.Input.Key_Kind;

   procedure Initialize_UI (Win : out Window) is
   begin
      Ada.Environment_Variables.Set ("ESCDELAY", "25");
      Init_Screen;
      Win := Standard_Window;
      Initialize_Colors;

      Set_Echo_Mode (False);
      Set_Cbreak_Mode (True);
      Set_KeyPad_Mode (Win, True);
      Set_NoDelay_Mode (Win, True);

      Clear;
      Hide_Cursor;
   end Initialize_UI;

   procedure Shutdown_UI is
   begin
      Show_Cursor;
      End_Windows;
   end Shutdown_UI;

   procedure Wait_For_Any_Key (Win : Window) is
      Event : Input.Key_Event;
   begin
      loop
         Event := Key_Reader.Read_Key (Win);
         case Event.Kind is
            when Input.Key_Resize =>
               Show_Splash_Screen;
            when Input.Key_None =>
               null;
            when others =>
               exit;
         end case;
      end loop;
   end Wait_For_Any_Key;

   procedure Read_Player_Input
     (Win  : Window; Quit : out Boolean; Last_Move : out Move_Direction)
   is
      Event  : Input.Key_Event;
      Action : Input.Game_Action;
   begin
      Quit      := False;
      Last_Move := None;
      loop
         Event := Key_Reader.Read_Key (Win);
         exit when Event.Kind = Input.Key_None;

         Action := Input.Map_Game_Action (Event);
         case Action is
            when Input.Move_Up | Input.Move_Down |
              Input.Move_Left | Input.Move_Right =>
               Last_Move := Input.To_Move_Direction (Action);
            when Input.Game_Quit =>
               Quit := True;
               exit;
            when Input.No_Action =>
               null;
         end case;
      end loop;
   end Read_Player_Input;

   procedure Play_Level
     (Win           : Window;
      Period        : Time_Span;
      Level         : Integer;
      State         : out Game_State;
      Quit          : out Boolean)
   is
      Last_Move   : Move_Direction;
      Next_Update : Time;
      Timer       : Schedule.Tick_Schedule;
   begin
      Initialize (State, Level);
      Draw_Game (State);
      Quit := False;
      Schedule.Reset (Timer, Clock, Period);

      Play_Session :
      loop
         Set_NoDelay_Mode (Win, True);

         Read_Player_Input (Win, Quit, Last_Move);
         exit Play_Session when Quit;

         if Last_Move /= None then
            Move_Player (State, Last_Move);
         end if;

         Update (State);
         Draw_Game (State);

         exit Play_Session when State.Game_Over or
           (State.Level_Finished
            and then State.Victory_Timer >= Victory_Duration);

         Schedule.Advance (Timer, Clock, Next_Update);
         delay until Next_Update;
      end loop Play_Session;
      Set_NoDelay_Mode (Win, False);
   end Play_Level;

   procedure Show_Result_Screen (Win : Window; State : Game_State) is
   begin
      Set_NoDelay_Mode (Win, Mode => False);
      if State.Game_Over then
         Show_Game_Over (State);
      else
         Show_Level_Complete (State);
      end if;
   end Show_Result_Screen;

   procedure Wait_Result_Input
     (Win           : Window;
      State         : Game_State;
      Current_Level : in out Integer;
      Quit          : in out Boolean)
   is
      Event  : Input.Key_Event;
      Action : Input.Result_Action;
   begin
      Wait_Input :
      loop
         Event := Key_Reader.Read_Key (Win);
         if Event.Kind = Input.Key_Resize then
            Show_Result_Screen (Win, State);
         else
            Action := Input.Map_Result_Action (Event);
            case Action is
               when Input.Restart =>
                  Current_Level :=
                    Menu.Next_Level_After_Restart
                      (Current_Level, State.Level_Finished);
                  exit Wait_Input;
               when Input.Quit_Game =>
                  Quit := True;
                  exit Wait_Input;
               when Input.Wait =>
                  null;
            end case;
         end if;
      end loop Wait_Input;
   end Wait_Result_Input;

   procedure Run is
      Win           : Window;
      State         : Game_State;
      Current_Level : Integer := 1;
      Quit          : Boolean := False;
      Period        : constant Time_Span :=
        Milliseconds (Integer (Game_Tick_Delay * 1_000.0));
   begin
      Initialize_UI (Win);

      Show_Splash_Screen;
      Set_NoDelay_Mode (Win, Mode => False);
      Wait_For_Any_Key (Win);

      Show_Level_Selection (Current_Level);
      if Current_Level = 0 then
         Shutdown_UI;
         return;
      end if;

      Outer_Loop :
      loop
         Play_Level (Win, Period, Current_Level, State, Quit);
         exit Outer_Loop when Quit;

         Show_Result_Screen (Win, State);
         Wait_Result_Input (Win, State, Current_Level, Quit);
         exit Outer_Loop when Quit;
      end loop Outer_Loop;

      Shutdown_UI;
   end Run;

end Great_Egg_Hunt.Application;
