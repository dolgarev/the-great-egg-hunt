with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;

package Great_Egg_Hunt.Settings is

    --  === Display ===
    Screen_Width  : constant Col_Type := 70;
    Screen_Height : constant Row_Type := 20;

    --  === Campaign & Timing ===
    Max_Levels       : constant          := 10;
    Victory_Duration : constant          := 20;
    Game_Tick_Delay  : constant Duration := 0.1;

    --  === Entity Limits ===
    Max_Chickens   : constant := 20;
    Max_Eggs_Total : constant := 30;

    --  === Chicken Behavior ===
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
