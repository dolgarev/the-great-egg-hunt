with Ada.Containers; use type Ada.Containers.Count_Type;
with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Game; use Great_Egg_Hunt.Game;
with Great_Egg_Hunt.Random;
with Test_Helpers; use Test_Helpers;
with Test_Support;

procedure Test_Game_Eggs is

   procedure Test_Egg_Expiry_And_Neighbors is
      State : Game_State;
      Vanished_Seen : Boolean := False;
      Rotted_Seen   : Boolean := False;
   begin
      for Seed in 1 .. 100 loop
         exit when Vanished_Seen and Rotted_Seen;

         State := Empty_State (Player => (Row => 10, Col => 10));
         State.Eggs.Append
           (Make_Egg (Pos => (Row => 5, Col => 5), Lifetime => 100));
         State.Eggs.Append
           (Make_Egg (Pos => (Row => 5, Col => 6), Lifetime => 1));
         State.Eggs.Append
           (Make_Egg (Pos => (Row => 5, Col => 7), Lifetime => 100));
         Great_Egg_Hunt.Random.Reset (Seed);
         Update (State);

         declare
            Left_OK      : Boolean := False;
            Right_OK     : Boolean := False;
            Has_Middle   : Boolean := False;
            Middle_Rotten : Boolean := False;
            Middle_Lifetime : Integer := -1;
            Middle_Age   : Integer := -1;
         begin
            for E of State.Eggs loop
               if E.Pos = (Row => 5, Col => 5) then
                  Left_OK :=
                    not E.Is_Rotten and then E.Lifetime = 99 and then
                    E.Age = 1;
               elsif E.Pos = (Row => 5, Col => 7) then
                  Right_OK :=
                    not E.Is_Rotten and then E.Lifetime = 99 and then
                    E.Age = 1;
               elsif E.Pos = (Row => 5, Col => 6) then
                  Has_Middle := True;
                  Middle_Rotten := E.Is_Rotten;
                  Middle_Lifetime := E.Lifetime;
                  Middle_Age := E.Age;
               end if;
            end loop;

            if not Has_Middle then
               if not Vanished_Seen then
                  Vanished_Seen := True;
                  Test_Support.Assert
                    (State.Eggs.Length = 2,
                     "expired egg disappears from the vector");
                  Test_Support.Assert
                    (Left_OK,
                     "left neighbor survives middle egg disappearance");
                  Test_Support.Assert
                    (Right_OK,
                     "right neighbor survives middle egg disappearance");
               end if;
            elsif not Rotted_Seen then
               Rotted_Seen := True;
               Test_Support.Assert
                 (State.Eggs.Length = 3,
                  "rotting expired egg remains in the vector");
               Test_Support.Assert
                 (Middle_Rotten and Middle_Lifetime = 0 and Middle_Age = 1,
                  "expired egg rots after losing its last lifetime point");
               Test_Support.Assert
                 (Left_OK, "left neighbor is updated when middle egg rots");
               Test_Support.Assert
                 (Right_OK, "right neighbor is updated when middle egg rots");
            end if;
         end;
      end loop;

      Test_Support.Assert
        (Vanished_Seen, "a seed produces disappearing expired egg");
      Test_Support.Assert
        (Rotted_Seen, "a seed produces rotting expired egg");
   end Test_Egg_Expiry_And_Neighbors;

   procedure Test_Egg_Rot_Age_Boundary is
      State : Game_State := Empty_State (Player => (Row => 10, Col => 10));
      Below_OK : Boolean := False;
      At_OK    : Boolean := False;
   begin
      State.Eggs.Append
        (Make_Egg (Pos => (Row => 5, Col => 5), Lifetime => 100, Age => 298));
      State.Eggs.Append
        (Make_Egg (Pos => (Row => 5, Col => 6), Lifetime => 100, Age => 299));
      Update (State);

      for E of State.Eggs loop
         if E.Pos = (Row => 5, Col => 5) then
            Below_OK :=
              not E.Is_Rotten and then E.Lifetime = 99 and then E.Age = 299;
         elsif E.Pos = (Row => 5, Col => 6) then
            At_OK :=
              E.Is_Rotten and then E.Lifetime = 99 and then E.Age = 300;
         end if;
      end loop;

      Test_Support.Assert
        (State.Eggs.Length = 2, "age boundary keeps both eggs");
      Test_Support.Assert
        (Below_OK, "egg below Egg_Rot_Age stays fresh after aging");
      Test_Support.Assert
        (At_OK, "egg reaching Egg_Rot_Age becomes rotten");
   end Test_Egg_Rot_Age_Boundary;

   procedure Test_Egg_Not_Expired_Yet is
      State : Game_State := Empty_State (Player => (Row => 10, Col => 10));
      Egg   : Egg_Record;
   begin
      State.Eggs.Append
        (Make_Egg (Pos => (Row => 5, Col => 5), Lifetime => 2, Age => 0));
      Update (State);
      Egg := State.Eggs.Element (1);
      Test_Support.Assert
        (State.Eggs.Length = 1 and not Egg.Is_Rotten and
           Egg.Lifetime = 1 and Egg.Age = 1,
         "egg with lifetime left keeps aging without expiry roll");
   end Test_Egg_Not_Expired_Yet;

begin
   Test_Support.Start;
   Test_Egg_Expiry_And_Neighbors;
   Test_Egg_Rot_Age_Boundary;
   Test_Egg_Not_Expired_Yet;
   Test_Support.Finish ("game eggs");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Game_Eggs;
