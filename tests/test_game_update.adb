with Ada.Containers; use type Ada.Containers.Count_Type;
with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Game; use Great_Egg_Hunt.Game;
with Great_Egg_Hunt.Random;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;
with Test_Helpers; use Test_Helpers;
with Test_Support;

procedure Test_Game_Update is

   function Expected_Pos (Dir : Chicken_Direction) return Position is
   begin
      case Dir is
         when N  => return (Row => 9,  Col => 30);
         when NE => return (Row => 9,  Col => 31);
         when E  => return (Row => 10, Col => 31);
         when SE => return (Row => 11, Col => 31);
         when S  => return (Row => 11, Col => 30);
         when SW => return (Row => 11, Col => 29);
         when W  => return (Row => 10, Col => 29);
         when NW => return (Row => 9,  Col => 29);
      end case;
   end Expected_Pos;

   function Seed_With_Direction_Not_E return Integer is
      Seed : Integer := 1;
   begin
      loop
         Great_Egg_Hunt.Random.Reset (Seed);
         exit when
           Great_Egg_Hunt.Random.Random_Direction /= E;
         Seed := Seed + 1;
      end loop;
      return Seed;
   end Seed_With_Direction_Not_E;

   procedure Test_Chicken_Movement_And_Speed is
      State : Game_State;
      C     : Chicken_Record;

      procedure Check_Speed (Speed : Integer) is
      begin
         State := Empty_State (Player => (Row => 2, Col => 2));
         State.Chickens.Append
           (Make_Chicken
              (Pos => (Row => 10, Col => 30), Dir => E, Speed => Speed,
               Steps_Until_Egg => 20));

         for I in 1 .. Speed - 1 loop
            Update (State);
            C := State.Chickens.Element (1);
            Test_Support.Assert
              (C.Pos = (Row => 10, Col => 30) and C.Tick = I and
                 C.Steps_Until_Egg = 20,
               "chicken waits until Tick reaches Speed" &
                 Integer'Image (Speed));
         end loop;

         Update (State);
         C := State.Chickens.Element (1);
         Test_Support.Assert
           (C.Pos = (Row => 10, Col => 31) and C.Tick = 0 and
              C.Steps_Until_Egg = 19,
            "chicken moves when Tick reaches Speed" &
              Integer'Image (Speed));
      end Check_Speed;
   begin
      for Dir in Chicken_Direction loop
         State := Empty_State (Player => (Row => 2, Col => 2));
         State.Chickens.Append
           (Make_Chicken
              (Pos => (Row => 10, Col => 30), Dir => Dir, Speed => 1,
               Steps_Until_Egg => 20));
         Update (State);
         C := State.Chickens.Element (1);
         Test_Support.Assert
           (C.Pos = Expected_Pos (Dir) and C.Tick = 0 and
              C.Steps_Until_Egg = 19,
            "chicken moves one cell in direction " &
              Chicken_Direction'Image (Dir));
         Test_Support.Assert
           (State.Eggs.Is_Empty and not State.Game_Over,
            "movement does not lay eggs or end the game");
      end loop;

      Check_Speed (2);
      Check_Speed (3);
   end Test_Chicken_Movement_And_Speed;

   procedure Test_Chicken_Bounces is
      procedure Check_Bounce
        (Start        : Position;
         Dir          : Chicken_Direction;
         Expected_Dir : Chicken_Direction)
      is
         State : Game_State := Empty_State (Player => (Row => 10, Col => 10));
         C     : Chicken_Record;
      begin
         State.Chickens.Append
           (Make_Chicken
              (Pos => Start, Dir => Dir, Speed => 1, Steps_Until_Egg => 20));
         Update (State);
         C := State.Chickens.Element (1);
         Test_Support.Assert
           (C.Pos = Start and C.Dir = Expected_Dir and
              C.Steps_Until_Egg = 20,
            "bounce keeps position and reflects direction" &
              Chicken_Direction'Image (Dir));
      end Check_Bounce;
   begin
      Check_Bounce ((Row => 2, Col => 10), N, S);
      Check_Bounce ((Row => Screen_Height - 1, Col => 10), S, N);
      Check_Bounce ((Row => 10, Col => 2), W, E);
      Check_Bounce ((Row => 10, Col => Screen_Width - 1), E, W);
      Check_Bounce ((Row => 2, Col => 10), NE, SE);
      Check_Bounce ((Row => 2, Col => 10), NW, SW);
      Check_Bounce ((Row => Screen_Height - 1, Col => 10), SE, NE);
      Check_Bounce ((Row => Screen_Height - 1, Col => 10), SW, NW);
      Check_Bounce ((Row => 10, Col => Screen_Width - 1), SE, SW);
      Check_Bounce ((Row => 10, Col => 2), SW, SE);
      Check_Bounce ((Row => 2, Col => Screen_Width - 1), NE, SW);
   end Test_Chicken_Bounces;

   procedure Test_Chicken_Collisions is
      State        : Game_State;
      C            : Chicken_Record;
      Egg          : Egg_Record;
      Seed         : Integer;
      Expected_Dir : Chicken_Direction;
   begin
      Seed := Seed_With_Direction_Not_E;
      Great_Egg_Hunt.Random.Reset (Seed);
      Expected_Dir := Great_Egg_Hunt.Random.Random_Direction;

      State := Empty_State (Player => (Row => 10, Col => 10));
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 5, Col => 5), Dir => E, Speed => 1,
            Steps_Until_Egg => 20));
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 5, Col => 6), Dir => N, Speed => 10,
            Steps_Until_Egg => 20));
      Great_Egg_Hunt.Random.Reset (Seed);
      Update (State);
      C := State.Chickens.Element (1);
      Test_Support.Assert
        (C.Pos = (Row => 5, Col => 5) and C.Dir = Expected_Dir and
           C.Tick = 0 and C.Steps_Until_Egg = 20,
         "chicken collision blocks movement and rerolls direction");
      Test_Support.Assert
        (State.Chickens.Element (2).Pos = (Row => 5, Col => 6),
         "blocking chicken stays in place");

      State := Empty_State (Player => (Row => 10, Col => 10));
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 5, Col => 5), Dir => E, Speed => 1,
            Steps_Until_Egg => 20));
      State.Eggs.Append
        (Make_Egg
           (Pos => (Row => 5, Col => 6), Lifetime => 100, Age => 0,
            Is_Rotten => True));
      Great_Egg_Hunt.Random.Reset (Seed);
      Update (State);
      C := State.Chickens.Element (1);
      Egg := State.Eggs.Element (1);
      Test_Support.Assert
        (C.Pos = (Row => 5, Col => 5) and C.Dir = Expected_Dir and
           C.Tick = 0 and C.Steps_Until_Egg = 20,
         "rotten egg collision blocks movement and rerolls direction");
      Test_Support.Assert
        (Egg.Pos = (Row => 5, Col => 6) and Egg.Is_Rotten and
           Egg.Lifetime = 100 and Egg.Age = 0,
         "rotten egg is not modified by collision or aging");
   end Test_Chicken_Collisions;

   procedure Test_Laying_And_Sitting is
      State : Game_State;
      C     : Chicken_Record;
      Egg   : Egg_Record;
      Sitting : Integer;
      All_Aged : Boolean;
   begin
      Great_Egg_Hunt.Random.Reset (17);
      State := Empty_State (Player => (Row => 10, Col => 10));
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 5, Col => 5), Dir => E, Speed => 1,
            Steps_Until_Egg => 1));
      Update (State);
      C := State.Chickens.Element (1);
      Egg := State.Eggs.Element (1);
      Test_Support.Assert
        (C.Pos = (Row => 5, Col => 6) and C.Tick = 0 and
           C.Steps_Until_Egg in Chicken_Wait_Hatch_Min .. Chicken_Wait_Hatch_Max,
         "chicken lays an egg and resets hatch wait");
      Test_Support.Assert
        (C.Sitting_Ticks = 0, "chicken does not sit on its own new egg");
      Test_Support.Assert
        (State.Eggs.Length = 1 and Egg.Pos = (Row => 5, Col => 6) and
           not Egg.Is_Rotten and Egg.Age = 1 and
           Egg.Lifetime in Egg_Lifetime_Min - 1 .. Egg_Lifetime_Max - 1,
         "fresh egg is created and ages once in the same Update");

      State := Empty_State (Player => (Row => 10, Col => 10));
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 5, Col => 5), Dir => E, Speed => 1,
            Steps_Until_Egg => 1));
      for Row in 2 .. 6 loop
         for Col in 10 .. 15 loop
            State.Eggs.Append
              (Make_Egg (Pos => (Row => Row_Type (Row), Col => Col_Type (Col))));
         end loop;
      end loop;
      Test_Support.Assert_Equal
        (Integer (State.Eggs.Length), Max_Eggs_Total,
         "fixture is at the total egg limit");
      Great_Egg_Hunt.Random.Reset (23);
      Update (State);
      C := State.Chickens.Element (1);
      All_Aged := True;
      for E of State.Eggs loop
         All_Aged :=
           All_Aged and then not E.Is_Rotten and then E.Age = 1 and then
           E.Lifetime = 99;
      end loop;
      Test_Support.Assert
        (State.Eggs.Length = Max_Eggs_Total and
           C.Steps_Until_Egg in Chicken_Wait_Hatch_Min .. Chicken_Wait_Hatch_Max,
         "egg limit prevents laying while chicken still resets wait");
      Test_Support.Assert
        (All_Aged, "existing eggs age when chicken lays no new egg");

      State := Empty_State (Player => (Row => 10, Col => 10));
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 5, Col => 10), Dir => E, Speed => 1,
            Steps_Until_Egg => 20));
      State.Eggs.Append (Make_Egg (Pos => (Row => 5, Col => 11)));
      Great_Egg_Hunt.Random.Reset (7);
      Update (State);
      C := State.Chickens.Element (1);
      Egg := State.Eggs.Element (1);
      Sitting := C.Sitting_Ticks;
      Test_Support.Assert
        (C.Pos = (Row => 5, Col => 11) and
           Sitting in Chicken_Sitting_Min .. Chicken_Sitting_Max,
         "chicken starts sitting after stepping onto fresh egg");
      Test_Support.Assert
        (Egg.Pos = (Row => 5, Col => 11) and Egg.Lifetime = 100 and
           Egg.Age = 0 and not Egg.Is_Rotten,
         "egg pauses aging while chicken sits on it");

      Update (State);
      C := State.Chickens.Element (1);
      Egg := State.Eggs.Element (1);
      Test_Support.Assert
        (C.Pos = (Row => 5, Col => 11) and C.Sitting_Ticks = Sitting - 1,
         "sitting chicken stays in place and decrements Sitting_Ticks");
      Test_Support.Assert
        (Egg.Lifetime = 100 and Egg.Age = 0,
         "egg remains paused on following sitting tick");
   end Test_Laying_And_Sitting;

   procedure Test_Hatching is
      function Hatching_State return Game_State is
         State : Game_State := Empty_State (Player => (Row => 10, Col => 10));
      begin
         State.Chickens.Append
           (Make_Chicken
              (Pos => (Row => 5, Col => 5), Dir => N, Speed => 1,
               Steps_Until_Egg => 20, Sitting_Ticks => 1));
         State.Eggs.Append (Make_Egg (Pos => (Row => 5, Col => 5)));
         return State;
      end Hatching_State;

      State : Game_State;
      Parent : Chicken_Record;
      New_Chick : Chicken_Record;
      Egg : Egg_Record;
      Hatched_Seen : Boolean := False;
      Failed_Seen : Boolean := False;
   begin
      for Seed in 1 .. 100 loop
         exit when Hatched_Seen and Failed_Seen;
         State := Hatching_State;
         Great_Egg_Hunt.Random.Reset (Seed);
         Update (State);

         if State.Eggs.Is_Empty then
            if not Hatched_Seen then
               Hatched_Seen := True;
               Parent := State.Chickens.Element (1);
               New_Chick := State.Chickens.Element (2);
               Test_Support.Assert
                 (State.Chickens.Length = 2,
                  "successful hatch removes egg and adds a chicken");
               Test_Support.Assert
                 (Parent.Pos = (Row => 5, Col => 5) and
                    Parent.Sitting_Ticks = 0,
                  "hatching parent stays in place and resets Sitting_Ticks");
               Test_Support.Assert
                 (New_Chick.Speed in 1 .. 3 and
                    New_Chick.Tick =
                      (if New_Chick.Speed = 1 then 0 else 1) and
                    New_Chick.Sitting_Ticks = 0 and
                    New_Chick.Pos.Row in 2 .. Screen_Height - 1 and
                    New_Chick.Pos.Col in 2 .. Screen_Width - 1 and
                    New_Chick.Steps_Until_Egg in
                      Chicken_Wait_Hatch_Min - 1 .. Chicken_Wait_Hatch_Max,
                  "new chicken is processed once in the same tick");
            end if;
         else
            if not Failed_Seen then
               Failed_Seen := True;
               Parent := State.Chickens.Element (1);
               Egg := State.Eggs.Element (1);
               Test_Support.Assert
                 (State.Chickens.Length = 1 and
                    Parent.Sitting_Ticks = 0,
                  "failed hatch keeps chicken count and resets Sitting_Ticks");
               Test_Support.Assert
                 (Egg.Pos = (Row => 5, Col => 5) and not Egg.Is_Rotten and
                    Egg.Lifetime = 99 and Egg.Age = 1,
                  "egg survives failed hatch and ages when no longer sat on");
            end if;
         end if;
      end loop;
      Test_Support.Assert (Hatched_Seen, "a seed produces a successful hatch");
      Test_Support.Assert (Failed_Seen, "a seed produces a failed hatch");
   end Test_Hatching;

   procedure Test_Hatching_Respects_Max_Chickens is
      function Max_Chicken_State return Game_State is
         State : Game_State := Empty_State (Player => (Row => 10, Col => 10));
         Row   : Integer := 3;
         Col   : Integer := 10;
      begin
         State.Chickens.Append
           (Make_Chicken
              (Pos => (Row => 5, Col => 5), Dir => N, Speed => 1,
               Steps_Until_Egg => 20, Sitting_Ticks => 1));
         for I in 1 .. Max_Chickens - 1 loop
            State.Chickens.Append
              (Make_Chicken
                 (Pos => (Row => Row_Type (Row), Col => Col_Type (Col)),
                  Speed => 10, Steps_Until_Egg => 20));
            Col := Col + 1;
            if Col > 14 then
               Col := 10;
               Row := Row + 1;
            end if;
         end loop;
         State.Eggs.Append (Make_Egg (Pos => (Row => 5, Col => 5)));
         return State;
      end Max_Chicken_State;

      State : Game_State;
      Found : Boolean := False;
   begin
      for Seed in 1 .. 100 loop
         exit when Found;
         State := Max_Chicken_State;
         Great_Egg_Hunt.Random.Reset (Seed);
         Update (State);
         if State.Eggs.Is_Empty then
            Found := True;
            Test_Support.Assert
              (State.Chickens.Length = Max_Chickens,
               "hatching does not exceed Max_Chickens");
            Test_Support.Assert
              (State.Chickens.Element (1).Sitting_Ticks = 0,
               "capped hatching still resets parent Sitting_Ticks");
         end if;
      end loop;
      Test_Support.Assert
        (Found, "a seed produces a hatch roll at the chicken limit");
   end Test_Hatching_Respects_Max_Chickens;

begin
   Test_Support.Start;
   Test_Chicken_Movement_And_Speed;
   Test_Chicken_Bounces;
   Test_Chicken_Collisions;
   Test_Laying_And_Sitting;
   Test_Hatching;
   Test_Hatching_Respects_Max_Chickens;
   Test_Support.Finish ("game update");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Game_Update;
