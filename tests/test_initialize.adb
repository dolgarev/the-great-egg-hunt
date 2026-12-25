with Ada.Containers; use type Ada.Containers.Count_Type;
with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Game; use Great_Egg_Hunt.Game;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;
with Test_Support;

procedure Test_Initialize is

   function Same_Chicken (Left, Right : Chicken_Record) return Boolean is
   begin
      return
        Left.Pos = Right.Pos and then
        Left.Dir = Right.Dir and then
        Left.Speed = Right.Speed and then
        Left.Tick = Right.Tick and then
        Left.Steps_Until_Egg = Right.Steps_Until_Egg and then
        Left.Sitting_Ticks = Right.Sitting_Ticks;
   end Same_Chicken;

   function Same_Egg (Left, Right : Egg_Record) return Boolean is
   begin
      return
        Left.Pos = Right.Pos and then
        Left.Lifetime = Right.Lifetime and then
        Left.Age = Right.Age and then
        Left.Is_Rotten = Right.Is_Rotten;
   end Same_Egg;

   function Same_State (Left, Right : Game_State) return Boolean is
   begin
      if Left.Player_Pos /= Right.Player_Pos
        or else Left.Steps_Taken /= Right.Steps_Taken
        or else Left.Eggs_Carried /= Right.Eggs_Carried
        or else Left.Required_Eggs /= Right.Required_Eggs
        or else Left.Level /= Right.Level
        or else Left.Game_Over /= Right.Game_Over
        or else Left.Level_Finished /= Right.Level_Finished
        or else Left.Victory_Timer /= Right.Victory_Timer
        or else Left.Chickens.Length /= Right.Chickens.Length
        or else Left.Eggs.Length /= Right.Eggs.Length
      then
         return False;
      end if;

      for I in Left.Baskets'Range loop
         if Left.Baskets (I) /= Right.Baskets (I) then
            return False;
         end if;
      end loop;

      for I in Left.Chickens.First_Index .. Left.Chickens.Last_Index loop
         if not Same_Chicken
           (Left.Chickens.Element (I), Right.Chickens.Element (I))
         then
            return False;
         end if;
      end loop;

      for I in Left.Eggs.First_Index .. Left.Eggs.Last_Index loop
         if not Same_Egg
           (Left.Eggs.Element (I), Right.Eggs.Element (I))
         then
            return False;
         end if;
      end loop;

      return True;
   end Same_State;

   procedure Test_Same_Seed_Is_Reproducible is
      First  : Game_State;
      Second : Game_State;
   begin
      Initialize (First, 5, 42);
      Initialize (Second, 5, 42);

      Test_Support.Assert
        (Same_State (First, Second),
         "same seed produces identical initial state");
   end Test_Same_Seed_Is_Reproducible;

   procedure Test_Different_Seeds_Differ is
      First  : Game_State;
      Second : Game_State;
   begin
      Initialize (First, 10, 101);
      Initialize (Second, 10, 202);

      Test_Support.Assert
        (not Same_State (First, Second),
         "different seeds produce different initial states");
   end Test_Different_Seeds_Differ;

   procedure Test_Level_Parameters is
      State : Game_State;
      Count : Integer;
   begin
      for Level in 1 .. Max_Levels loop
         Initialize (State, Level, 1000 + Level);
         Count := Integer (State.Chickens.Length);

         Test_Support.Assert_Equal
           (Count, Level + 1,
            "level" & Integer'Image (Level) & " chicken count");
         Test_Support.Assert_Equal
           (State.Required_Eggs, Level + 2,
            "level" & Integer'Image (Level) & " required eggs");
         Test_Support.Assert_Equal
           (State.Level, Level,
            "level" & Integer'Image (Level) & " is stored");
         Test_Support.Assert
           (State.Player_Pos =
              (Row => Screen_Height / 2, Col => Screen_Width / 2),
            "level" & Integer'Image (Level) & " centers the player");
         Test_Support.Assert
           (State.Eggs.Is_Empty, "initial eggs are empty");
         Test_Support.Assert
           (State.Steps_Taken = 0 and then State.Eggs_Carried = 0,
            "initial counters are zero");
         Test_Support.Assert
           (not State.Game_Over and then not State.Level_Finished,
            "initial game flags are false");

         for B of State.Baskets loop
            Test_Support.Assert_Equal
              (B, 0, "baskets start empty at level" & Integer'Image (Level));
         end loop;

         for C of State.Chickens loop
            Test_Support.Assert
              (C.Pos.Row in 2 .. Screen_Height - 1 and then
                 C.Pos.Col in 2 .. Screen_Width - 1,
               "chicken starts inside the playfield");
            Test_Support.Assert
              (C.Speed in 1 .. 3,
               "chicken speed is within the configured range");
            Test_Support.Assert_Equal
              (C.Tick, 0, "chicken tick starts at zero");
            Test_Support.Assert_Equal
              (C.Sitting_Ticks, 0, "chicken does not sit initially");
            Test_Support.Assert
              (C.Steps_Until_Egg in Chicken_Wait_Min .. Chicken_Wait_Max,
               "chicken egg wait is within the configured range");
         end loop;
      end loop;
   end Test_Level_Parameters;

   procedure Test_Chicken_Positions_Are_Unique is
      State : Game_State;
      Seen  : array (Row_Type, Col_Type) of Boolean;
      Fine  : Boolean;
   begin
      for Level in 1 .. Max_Levels loop
         for Seed_Offset in 1 .. 5 loop
            Initialize
              (State, Level, Seed => Level * 100 + Seed_Offset);
            Seen := [others => [others => False]];
            Fine := True;

            for C of State.Chickens loop
               if C.Pos = State.Player_Pos
                 or else Basket_Index (C.Pos) /= 0
                 or else Seen (C.Pos.Row, C.Pos.Col)
               then
                  Fine := False;
               end if;
               Seen (C.Pos.Row, C.Pos.Col) := True;
            end loop;

            Test_Support.Assert
              (Fine,
               "level" & Integer'Image (Level) &
                 " chicken positions are unique and avoid player/baskets");
         end loop;
      end loop;
   end Test_Chicken_Positions_Are_Unique;

   procedure Test_Legacy_Initialize_Works is
      State : Game_State;
   begin
      Initialize (State, 1);

      Test_Support.Assert_Equal
        (Integer (State.Chickens.Length), 2,
         "two-argument Initialize spawns level 1 chickens");
      Test_Support.Assert_Equal
        (State.Required_Eggs, 3,
         "two-argument Initialize sets level 1 required eggs");
      Test_Support.Assert_Equal
        (State.Level, 1, "two-argument Initialize stores level");
      Test_Support.Assert
        (State.Player_Pos =
           (Row => Screen_Height / 2, Col => Screen_Width / 2),
         "two-argument Initialize centers the player");
   end Test_Legacy_Initialize_Works;

begin
   Test_Support.Start;
   Test_Same_Seed_Is_Reproducible;
   Test_Different_Seeds_Differ;
   Test_Level_Parameters;
   Test_Chicken_Positions_Are_Unique;
   Test_Legacy_Initialize_Works;
   Test_Support.Finish ("initialize");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Initialize;
