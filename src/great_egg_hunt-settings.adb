package body Great_Egg_Hunt.Settings is

   function Basket_Index (Pos : Position) return Natural is
   begin
      for I in Basket_Positions'Range loop
         if Basket_Positions (I) = Pos then
            return I;
         end if;
      end loop;
      return 0;
   end Basket_Index;

   function Basket_Corner_Index
     (Row : Row_Type; Col : Col_Type) return Natural
   is
   begin
      if Row = 1 and then (Col = 1 or else Col = 2) then
         return 1;
      elsif Row = 1
        and then (Col = Screen_Width - 1 or else Col = Screen_Width)
      then
         return 2;
      elsif Row = Screen_Height and then (Col = 1 or else Col = 2) then
         return 3;
      elsif Row = Screen_Height
        and then (Col = Screen_Width - 1 or else Col = Screen_Width)
      then
         return 4;
      end if;
      return 0;
   end Basket_Corner_Index;

end Great_Egg_Hunt.Settings;
