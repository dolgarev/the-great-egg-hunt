package Great_Egg_Hunt.Entities is

   type Row_Type is new Integer range 1 .. 80;
   type Col_Type is new Integer range 1 .. 120;

   type Position is record
      Row : Row_Type;
      Col : Col_Type;
   end record;

   type Move_Direction is (Up, Down, Left, Right, None);
   type Chicken_Direction is (N, NE, E, SE, S, SW, W, NW);

   type Object_Type is
     (Empty, Player, Chicken, Sitting_Chicken, Egg, Basket, Full_Basket, Wall,
      Rotten_Egg);

end Great_Egg_Hunt.Entities;
