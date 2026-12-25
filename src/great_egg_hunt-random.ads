with Ada.Numerics.Discrete_Random;
with Great_Egg_Hunt.Entities;

package Great_Egg_Hunt.Random is

   --  Raw generator values span 0 .. Pool_Size - 1.
   Pool_Size : constant Integer := 2**30;

   --  Seed = 0 selects time-based seeding; other seeds are reproducible.
   procedure Reset (Seed : Integer := 0);

   function Random_Int (Low, High : Integer) return Integer;

   function Random_Row
     (Low, High : Entities.Row_Type) return Entities.Row_Type;
   function Random_Col
     (Low, High : Entities.Col_Type) return Entities.Col_Type;

   function Random_Direction return Entities.Chicken_Direction;

private
   subtype Value_Range is Integer range 0 .. Pool_Size - 1;
   package Raw_Random is new Ada.Numerics.Discrete_Random (Value_Range);
   Generator : Raw_Random.Generator;
end Great_Egg_Hunt.Random;
