with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Ada.Containers.Vectors;

package Great_Egg_Hunt.Game is

   type Chicken_Record is record
      Pos             : Position;
      Dir             : Chicken_Direction;
      Speed           : Integer;
      Tick            : Integer;
      Steps_Until_Egg : Integer;
      Sitting_Ticks   : Integer;
   end record;

   package Chicken_Vectors is new Ada.Containers.Vectors
     (Positive, Chicken_Record);

   type Egg_Record is record
      Pos       : Position;
      Lifetime  : Integer;
      Age       : Integer;
      Is_Rotten : Boolean;
   end record;

   package Egg_Vectors is new Ada.Containers.Vectors (Positive, Egg_Record);

   type Basket_Array is array (1 .. 4) of Integer;

   type Game_State is record
      Player_Pos     : Position;
      Steps_Taken    : Integer      := 0;
      Chickens       : Chicken_Vectors.Vector;
      Eggs           : Egg_Vectors.Vector;
      Eggs_Carried   : Integer      := 0;
      Baskets        : Basket_Array := [others => 0];
      Required_Eggs  : Integer      := 5;
      Level          : Integer      := 1;
      Game_Over      : Boolean      := False;
      Level_Finished : Boolean      := False;
      Victory_Timer  : Integer      := 0;
   end record;

   procedure Initialize (State : out Game_State; Level : Integer);

   --  Deterministic initialization for tests. Seed must be positive:
   --  Seed = 0 keeps the time-based seeding used by the two-argument
   --  Initialize.
   procedure Initialize
     (State : out Game_State; Level : Integer; Seed : Integer);

   procedure Update (State : in out Game_State);
   procedure Move_Player (State : in out Game_State; Dir : Move_Direction);

   function Get_Object_At
     (State : Game_State; Row : Row_Type; Col : Col_Type) return Object_Type;

private

   function Is_Valid_Pos (Pos : Position) return Boolean;
   function Is_At_Basket (Pos : Position) return Boolean;

end Great_Egg_Hunt.Game;
