with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Input; use Great_Egg_Hunt.Input;
with Great_Egg_Hunt.Menu; use Great_Egg_Hunt.Menu;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;
with Test_Support;

procedure Test_Input_Logic is

   procedure Test_Key_Events is
   begin
      Test_Support.Assert
        (Make_Event (Key_None).Kind = Key_None and
           Make_Event (Key_None).Ch = ASCII.NUL,
         "key event defaults to empty none event");
      Test_Support.Assert
        (Char_Event ('w').Kind = Character_Key and
           Char_Event ('w').Ch = 'w',
         "character event stores kind and character");
   end Test_Key_Events;

   procedure Test_Key_From_Code is
   begin
      Test_Support.Assert
        (Key_From_Code (-1).Kind = Other_Key and
           Key_From_Code (-100).Kind = Other_Key,
         "negative key codes map to other keys");
      Test_Support.Assert
        (Key_From_Code (0).Kind = Character_Key and
           Key_From_Code (0).Ch = ASCII.NUL,
         "key code zero maps to NUL character");
      Test_Support.Assert
        (Key_From_Code (65).Kind = Character_Key and
           Key_From_Code (65).Ch = 'A',
         "key code 65 maps to ASCII A");
      Test_Support.Assert
        (Key_From_Code (255).Kind = Character_Key and
           Key_From_Code (255).Ch = Character'Val (255),
         "key code 255 maps to the highest character value");
      Test_Support.Assert
        (Key_From_Code (256).Kind = Other_Key and
           Key_From_Code (1_000_000).Kind = Other_Key,
         "key codes above 255 map to other keys");
   end Test_Key_From_Code;

   procedure Test_Game_Action_Mapping is
   begin
      Test_Support.Assert
        (Map_Game_Action (Make_Event (Cursor_Up)) = Move_Up,
         "arrow up maps to move up");
      Test_Support.Assert
        (Map_Game_Action (Make_Event (Cursor_Down)) = Move_Down,
         "arrow down maps to move down");
      Test_Support.Assert
        (Map_Game_Action (Make_Event (Cursor_Left)) = Move_Left,
         "arrow left maps to move left");
      Test_Support.Assert
        (Map_Game_Action (Make_Event (Cursor_Right)) = Move_Right,
         "arrow right maps to move right");

      Test_Support.Assert
        (Map_Game_Action (Char_Event ('w')) = Move_Up and
           Map_Game_Action (Char_Event ('W')) = Move_Up,
         "W and w map to move up");
      Test_Support.Assert
        (Map_Game_Action (Char_Event ('s')) = Move_Down and
           Map_Game_Action (Char_Event ('S')) = Move_Down,
         "S and s map to move down");
      Test_Support.Assert
        (Map_Game_Action (Char_Event ('a')) = Move_Left and
           Map_Game_Action (Char_Event ('A')) = Move_Left,
         "A and a map to move left");
      Test_Support.Assert
        (Map_Game_Action (Char_Event ('d')) = Move_Right and
           Map_Game_Action (Char_Event ('D')) = Move_Right,
         "D and d map to move right");
      Test_Support.Assert
        (Map_Game_Action (Char_Event ('q')) = Game_Quit and
           Map_Game_Action (Char_Event ('Q')) = Game_Quit,
         "Q and q map to quit game");

      Test_Support.Assert
        (Map_Game_Action (Char_Event ('x')) = No_Action and
           Map_Game_Action (Char_Event (' ')) = No_Action and
           Map_Game_Action (Make_Event (Key_Resize)) = No_Action and
           Map_Game_Action (Make_Event (Other_Key)) = No_Action and
           Map_Game_Action (Make_Event (Key_None)) = No_Action,
         "other game keys map to no action");
   end Test_Game_Action_Mapping;

   procedure Test_Move_Direction_Mapping is
   begin
      Test_Support.Assert
        (To_Move_Direction (Move_Up) = Up and
           To_Move_Direction (Move_Down) = Down and
           To_Move_Direction (Move_Left) = Left and
           To_Move_Direction (Move_Right) = Right,
         "move actions map to entity directions");
      Test_Support.Assert
        (To_Move_Direction (Game_Quit) = None and
           To_Move_Direction (No_Action) = None,
         "non-move actions map to no direction");
   end Test_Move_Direction_Mapping;

   procedure Test_Menu_Action_Mapping is
   begin
      Test_Support.Assert
        (Map_Menu_Action (Make_Event (Cursor_Up)) = Select_Up,
         "menu arrow up maps to select up");
      Test_Support.Assert
        (Map_Menu_Action (Make_Event (Cursor_Down)) = Select_Down,
         "menu arrow down maps to select down");
      Test_Support.Assert
        (Map_Menu_Action (Char_Event (' ')) = Confirm and
           Map_Menu_Action (Char_Event (Character'Val (10))) = Confirm and
           Map_Menu_Action (Char_Event (Character'Val (13))) = Confirm,
         "space, LF and CR confirm menu selection");
      Test_Support.Assert
        (Map_Menu_Action (Char_Event ('q')) = Quit_Menu and
           Map_Menu_Action (Char_Event ('Q')) = Quit_Menu,
         "Q and q quit menu selection");

      Test_Support.Assert
        (Map_Menu_Action (Char_Event ('w')) = Ignore and
           Map_Menu_Action (Make_Event (Cursor_Left)) = Ignore and
           Map_Menu_Action (Make_Event (Cursor_Right)) = Ignore and
           Map_Menu_Action (Make_Event (Key_Resize)) = Ignore and
           Map_Menu_Action (Make_Event (Other_Key)) = Ignore and
           Map_Menu_Action (Make_Event (Key_None)) = Ignore,
         "unrelated menu keys are ignored");
   end Test_Menu_Action_Mapping;

   procedure Test_Selection_Navigation is
      Current : Integer := 5;
      Outcome : Selection_Outcome;
   begin
      Apply_Menu_Action (Current, Select_Up, Outcome);
      Test_Support.Assert
        (Outcome = Still_Selecting and Current = 4,
         "menu up moves selection up");

      Apply_Menu_Action (Current, Select_Down, Outcome);
      Test_Support.Assert
        (Outcome = Still_Selecting and Current = 5,
         "menu down moves selection down");

      Apply_Menu_Action (Current, Ignore, Outcome);
      Test_Support.Assert
        (Outcome = Still_Selecting and Current = 5,
         "ignored menu action leaves selection unchanged");

      Apply_Menu_Action (Current, Confirm, Outcome);
      Test_Support.Assert
        (Outcome = Confirmed and Current = 5,
         "confirm keeps current level and confirms selection");

      Apply_Menu_Action (Current, Quit_Menu, Outcome);
      Test_Support.Assert
        (Outcome = Cancelled and Current = 5,
         "quit menu cancels selection");

      Current := 1;
      Apply_Menu_Action (Current, Select_Up, Outcome);
      Test_Support.Assert
        (Outcome = Still_Selecting and Current = 1,
         "menu selection cannot move above level 1");

      Current := Max_Levels;
      Apply_Menu_Action (Current, Select_Down, Outcome);
      Test_Support.Assert
        (Outcome = Still_Selecting and Current = Max_Levels,
         "menu selection cannot move past Max_Levels");
   end Test_Selection_Navigation;

   procedure Test_Result_Action_Mapping is
   begin
      Test_Support.Assert
        (Map_Result_Action (Char_Event ('r')) = Restart and
           Map_Result_Action (Char_Event ('R')) = Restart,
         "R and r restart or advance after result screen");
      Test_Support.Assert
        (Map_Result_Action (Char_Event ('q')) = Quit_Game and
           Map_Result_Action (Char_Event ('Q')) = Quit_Game,
         "Q and q quit from result screen");
      Test_Support.Assert
        (Map_Result_Action (Char_Event ('x')) = Wait and
           Map_Result_Action (Char_Event (' ')) = Wait and
           Map_Result_Action (Make_Event (Cursor_Up)) = Wait and
           Map_Result_Action (Make_Event (Key_Resize)) = Wait and
           Map_Result_Action (Make_Event (Other_Key)) = Wait and
           Map_Result_Action (Make_Event (Key_None)) = Wait,
         "unrelated result screen keys wait for input");
   end Test_Result_Action_Mapping;

   procedure Test_Level_Transitions is
      Next : Integer;
   begin
      for Level in 1 .. Max_Levels - 1 loop
         Next := Next_Level_After_Restart (Level, Level_Finished => True);
         Test_Support.Assert_Equal
           (Next, Level + 1, "victory advances to the next level");
      end loop;

      Test_Support.Assert_Equal
        (Next_Level_After_Restart (Max_Levels, Level_Finished => True),
         1,
         "victory after the final level wraps to level 1");

      for I in 1 .. 3 loop
         declare
            Level : constant Integer :=
              (if I = 1 then 1 elsif I = 2 then 5 else Max_Levels);
         begin
            Test_Support.Assert_Equal
              (Next_Level_After_Restart (Level, Level_Finished => False),
               Level,
               "game over restart keeps the same level");
         end;
      end loop;
   end Test_Level_Transitions;

begin
   Test_Support.Start;
   Test_Key_Events;
   Test_Key_From_Code;
   Test_Game_Action_Mapping;
   Test_Move_Direction_Mapping;
   Test_Menu_Action_Mapping;
   Test_Selection_Navigation;
   Test_Result_Action_Mapping;
   Test_Level_Transitions;
   Test_Support.Finish ("input logic");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Input_Logic;
