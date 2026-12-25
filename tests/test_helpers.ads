with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Game; use Great_Egg_Hunt.Game;

package Test_Helpers is

   function Empty_State
     (Player : Position; Required_Eggs : Integer := 3) return Game_State;

   function Make_Chicken
     (Pos             : Position;
      Dir             : Chicken_Direction := E;
      Speed           : Integer := 1;
      Tick            : Integer := 0;
      Steps_Until_Egg : Integer := 20;
      Sitting_Ticks   : Integer := 0) return Chicken_Record;

   function Make_Egg
     (Pos       : Position;
      Lifetime  : Integer := 100;
      Age       : Integer := 0;
      Is_Rotten : Boolean := False) return Egg_Record;

   function Same_Game_State (Left, Right : Game_State) return Boolean;

end Test_Helpers;
