with Ada.Numerics.Discrete_Random;
with Great_Egg_Hunt.Entities;

package Great_Egg_Hunt.Random is

   --  Seed = 0 selects time-based seeding; positive seeds are reproducible.
   procedure Reset (Seed : Integer := 0);

   function Random_Int (Low, High : Integer) return Integer;

   function Random_Row
     (Low, High : Entities.Row_Type) return Entities.Row_Type;
   function Random_Col
     (Low, High : Entities.Col_Type) return Entities.Col_Type;

   function Random_Direction return Entities.Chicken_Direction;

private
   package Random_Ints is new Ada.Numerics.Discrete_Random (Integer);
   Generator : Random_Ints.Generator;
end Great_Egg_Hunt.Random;
