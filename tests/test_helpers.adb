with Ada.Containers; use type Ada.Containers.Count_Type;

package body Test_Helpers is

   function Empty_State
     (Player : Position; Required_Eggs : Integer := 3) return Game_State
   is
      Result : Game_State;
   begin
      Result.Player_Pos     := Player;
      Result.Steps_Taken    := 0;
      Result.Eggs_Carried   := 0;
      Result.Required_Eggs  := Required_Eggs;
      Result.Level          := 1;
      Result.Game_Over      := False;
      Result.Level_Finished := False;
      Result.Victory_Timer  := 0;
      Result.Baskets        := [others => 0];
      Result.Chickens.Clear;
      Result.Eggs.Clear;
      return Result;
   end Empty_State;

   function Make_Chicken
     (Pos             : Position;
      Dir             : Chicken_Direction := E;
      Speed           : Integer := 1;
      Tick            : Integer := 0;
      Steps_Until_Egg : Integer := 20;
      Sitting_Ticks   : Integer := 0) return Chicken_Record
   is
   begin
      return
        (Pos             => Pos,
         Dir             => Dir,
         Speed           => Speed,
         Tick            => Tick,
         Steps_Until_Egg => Steps_Until_Egg,
         Sitting_Ticks   => Sitting_Ticks);
   end Make_Chicken;

   function Make_Egg
     (Pos       : Position;
      Lifetime  : Integer := 100;
      Age       : Integer := 0;
      Is_Rotten : Boolean := False) return Egg_Record
   is
   begin
      return
        (Pos       => Pos,
         Lifetime  => Lifetime,
         Age       => Age,
         Is_Rotten => Is_Rotten);
   end Make_Egg;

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

   function Same_Game_State (Left, Right : Game_State) return Boolean is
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
   end Same_Game_State;

end Test_Helpers;
