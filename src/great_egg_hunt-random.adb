package body Great_Egg_Hunt.Random is

   procedure Reset (Seed : Integer := 0) is
   begin
      if Seed = 0 then
         Random_Ints.Reset (Generator);
      else
         Random_Ints.Reset (Generator, Seed);
      end if;
   end Reset;

   function Random_Int (Low, High : Integer) return Integer is
      Val : constant Integer := Random_Ints.Random (Generator);
   begin
      return Low + (abs Val mod (High - Low + 1));
   end Random_Int;

   function Random_Row (Low, High : Entities.Row_Type) return Entities.Row_Type
   is
   begin
      return Entities.Row_Type (Random_Int (Integer (Low), Integer (High)));
   end Random_Row;

   function Random_Col (Low, High : Entities.Col_Type) return Entities.Col_Type
   is
   begin
      return Entities.Col_Type (Random_Int (Integer (Low), Integer (High)));
   end Random_Col;

   function Random_Direction return Entities.Chicken_Direction is
   begin
      return Entities.Chicken_Direction'Val (Random_Int (0, 7));
   end Random_Direction;

end Great_Egg_Hunt.Random;
