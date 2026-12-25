with Great_Egg_Hunt.Input;

package Great_Egg_Hunt.Menu is

   type Selection_Outcome is (Still_Selecting, Confirmed, Cancelled);

   procedure Apply_Menu_Action
     (Current : in out Integer;
      Action  : Input.Menu_Action;
      Outcome : out Selection_Outcome);

   function Next_Level_After_Restart
     (Current_Level : Integer; Level_Finished : Boolean) return Integer;

end Great_Egg_Hunt.Menu;
