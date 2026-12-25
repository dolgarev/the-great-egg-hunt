package body Great_Egg_Hunt.Random is

   procedure Reset (Seed : Integer := 0) is
   begin
      if Seed = 0 then
         Raw_Random.Reset (Generator);
      else
         Raw_Random.Reset (Generator, Seed);
      end if;
   end Reset;

   function Random_Int (Low, High : Integer) return Integer is
      Width : constant Long_Long_Integer :=
        Long_Long_Integer (High) - Long_Long_Integer (Low) + 1;
      Limit        : Integer;
      Accept_Count : Integer;
      Val          : Value_Range;
   begin
      if Width <= 0 then
         raise Constraint_Error with "random range has low greater than high";
      elsif Width > Long_Long_Integer (Pool_Size) then
         raise Constraint_Error with "random range exceeds generator pool";
      end if;

      Limit := Integer (Width);
      Accept_Count := (Pool_Size / Limit) * Limit;
      loop
         Val := Raw_Random.Random (Generator);
         exit when Integer (Val) < Accept_Count;
      end loop;
      return Low + (Integer (Val) mod Limit);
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
