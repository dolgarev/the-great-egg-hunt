with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;

package Great_Egg_Hunt.Settings is

    --  === Display ===
    Screen_Width  : constant Col_Type := 70;
    Screen_Height : constant Row_Type := 20;

    --  === Baskets ===
    Basket_Positions : constant array (1 .. 4) of Position :=
      [(Row => 3, Col => 3),
       (Row => 3, Col => Screen_Width - 2),
       (Row => Screen_Height - 2, Col => 3),
       (Row => Screen_Height - 2, Col => Screen_Width - 2)];

    --  Returns 1..4 for a basket cell, or 0 for a non-basket position.
    function Basket_Index (Pos : Position) return Natural;

    --  Returns 1..4 for a HUD corner cell showing a basket count, or 0.
    function Basket_Corner_Index
      (Row : Row_Type; Col : Col_Type) return Natural;

    --  === Campaign & Timing ===
    Max_Levels       : constant          := 10;
    Victory_Duration : constant          := 20;
    Game_Tick_Delay  : constant Duration := 0.1;

    --  === Entity Limits ===
    Max_Chickens   : constant := 20;
    Max_Eggs_Total : constant := 30;

    --  === Chicken Behavior ===
    --  Chicken movement speed in ticks per step
    Chicken_Speed_Min : constant := 1;
    Chicken_Speed_Max : constant := 3;

    --  Hatching chance from incubated egg (percentage)
    Hatch_Probability : constant := 40;

    --  Steps until a chicken lays an egg
    Chicken_Wait_Min       : constant := 10;
    Chicken_Wait_Max       : constant := 50;
    Chicken_Wait_Hatch_Min : constant := 20;
    Chicken_Wait_Hatch_Max : constant := 100;

    --  Duration a chicken sits on an egg
    Chicken_Sitting_Min : constant := 30;
    Chicken_Sitting_Max : constant := 60;

    --  === Egg Lifecycle ===
    --  Lifetime of a fresh egg
    Egg_Lifetime_Min : constant := 50;
    Egg_Lifetime_Max : constant := 150;

    --  Age at which an egg definitely rots
    Egg_Rot_Age : constant := 300;

    --  Probability that an expired egg disappears vs rots (percentage)
    Egg_Disappear_Prob : constant := 70;

end Great_Egg_Hunt.Settings;
