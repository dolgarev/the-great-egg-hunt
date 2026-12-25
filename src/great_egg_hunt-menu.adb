with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;

package body Great_Egg_Hunt.Menu is

   procedure Apply_Menu_Action
     (Current : in out Integer;
      Action  : Input.Menu_Action;
      Outcome : out Selection_Outcome)
   is
   begin
      Outcome := Still_Selecting;
      case Action is
         when Input.Select_Up =>
            if Current > 1 then
               Current := Current - 1;
            end if;
         when Input.Select_Down =>
            if Current < Max_Levels then
               Current := Current + 1;
            end if;
         when Input.Confirm =>
            Outcome := Confirmed;
         when Input.Quit_Menu =>
            Outcome := Cancelled;
         when Input.Ignore =>
            null;
      end case;
   end Apply_Menu_Action;

   function Next_Level_After_Restart
     (Current_Level : Integer; Level_Finished : Boolean) return Integer
   is
   begin
      if not Level_Finished then
         return Current_Level;
      elsif Current_Level < Max_Levels then
         return Current_Level + 1;
      else
         return 1;
      end if;
   end Next_Level_After_Restart;

end Great_Egg_Hunt.Menu;
