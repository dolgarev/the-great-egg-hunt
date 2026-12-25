with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Game; use Great_Egg_Hunt.Game;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;
with Test_Helpers; use Test_Helpers;
with Test_Support;

procedure Test_Game_Flow is

   procedure Test_Game_Over_On_Contact is
      State : Game_State;
   begin
      State := Empty_State (Player => (Row => 10, Col => 10));
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 10, Col => 10), Dir => N, Speed => 10));
      Update (State);
      Test_Support.Assert
        (State.Game_Over,
         "chicken contacting player outside a basket ends the game");

      State := Empty_State (Player => (Row => 3, Col => 3));
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 3, Col => 3), Dir => N, Speed => 10));
      Update (State);
      Test_Support.Assert
        (not State.Game_Over,
         "player standing on a basket is safe from chicken contact");
   end Test_Game_Over_On_Contact;

   procedure Test_Game_Over_Stops_Update is
      State : Game_State;
      C     : Chicken_Record;
      Egg   : Egg_Record;
   begin
      State := Empty_State (Player => (Row => 10, Col => 10));
      State.Game_Over := True;
      State.Level_Finished := True;
      State.Victory_Timer := 0;
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 5, Col => 5), Dir => E, Speed => 1,
            Steps_Until_Egg => 20));
      State.Eggs.Append
        (Make_Egg (Pos => (Row => 5, Col => 7), Lifetime => 100, Age => 0));

      Update (State);
      C := State.Chickens.Element (1);
      Egg := State.Eggs.Element (1);
      Test_Support.Assert
        (C.Pos = (Row => 5, Col => 5) and C.Tick = 0 and
           C.Steps_Until_Egg = 20,
         "Game_Over stops chicken updates");
      Test_Support.Assert
        (not Egg.Is_Rotten and Egg.Lifetime = 100 and Egg.Age = 0,
         "Game_Over stops egg updates");
      Test_Support.Assert
        (State.Victory_Timer = 0,
         "Game_Over takes priority over victory timer");
   end Test_Game_Over_Stops_Update;

   procedure Test_Victory_Timer is
      State : Game_State;
      C     : Chicken_Record;
      Egg   : Egg_Record;
   begin
      State := Empty_State (Player => (Row => 10, Col => 10));
      State.Level_Finished := True;
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 5, Col => 5), Dir => E, Speed => 1,
            Steps_Until_Egg => 20));
      State.Eggs.Append
        (Make_Egg (Pos => (Row => 5, Col => 7), Lifetime => 100, Age => 0));

      Update (State);
      C := State.Chickens.Element (1);
      Egg := State.Eggs.Element (1);
      Test_Support.Assert
        (State.Victory_Timer = 1, "Victory_Timer increments when finished");
      Test_Support.Assert
        (C.Pos = (Row => 5, Col => 5) and C.Tick = 0 and
           C.Steps_Until_Egg = 20 and Egg.Lifetime = 100 and Egg.Age = 0,
         "finished level skips chicken and egg updates");

      for I in 1 .. Victory_Duration + 5 loop
         Update (State);
      end loop;
      Test_Support.Assert_Equal
        (State.Victory_Timer, Victory_Duration,
         "Victory_Timer caps at Victory_Duration");
   end Test_Victory_Timer;

   procedure Test_Seeded_Update_Reproducibility is
      First   : Game_State;
      Second  : Game_State;
      Initial : Game_State;
   begin
      Initialize (First, 3, 777);
      Initialize (Second, 3, 777);
      Initial := First;

      for Step in 1 .. 10 loop
         Update (First);
         Update (Second);
      end loop;

      Test_Support.Assert
        (Same_Game_State (First, Second),
         "same seed produces identical Update sequences");
      Test_Support.Assert
        (not Same_Game_State (Initial, First),
         "seeded Update calls advance the game state");
   end Test_Seeded_Update_Reproducibility;

begin
   Test_Support.Start;
   Test_Game_Over_On_Contact;
   Test_Game_Over_Stops_Update;
   Test_Victory_Timer;
   Test_Seeded_Update_Reproducibility;
   Test_Support.Finish ("game flow");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Game_Flow;
