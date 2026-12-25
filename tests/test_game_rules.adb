with Ada.Containers; use type Ada.Containers.Count_Type;
with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Game; use Great_Egg_Hunt.Game;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;
with Test_Helpers; use Test_Helpers;
with Test_Support;

procedure Test_Game_Rules is

   procedure Test_Get_Object_At_Baskets is
      State : Game_State;
   begin
      for I in Basket_Positions'Range loop
         State := Empty_State
           (Player => (Row => 10, Col => 10), Required_Eggs => 4);
         State.Baskets (I) := 3;

         Test_Support.Assert
           (Get_Object_At
              (State, Basket_Positions (I).Row, Basket_Positions (I).Col) =
              Basket,
            "basket" & Integer'Image (I) & " is open while not full");

         State.Baskets (I) := 4;
         Test_Support.Assert
           (Get_Object_At
              (State, Basket_Positions (I).Row, Basket_Positions (I).Col) =
              Full_Basket,
            "basket" & Integer'Image (I) & " is full at required eggs");
      end loop;
   end Test_Get_Object_At_Baskets;

   procedure Test_Basket_Mapping is
      State : Game_State;
   begin
      State := Empty_State (Player => (Row => 10, Col => 10));
      for I in Basket_Positions'Range loop
         Test_Support.Assert_Equal
           (Basket_Index (Basket_Positions (I)), I,
            "basket position maps to its index");
         Test_Support.Assert
           (Get_Object_At
              (State, Basket_Positions (I).Row, Basket_Positions (I).Col) =
              Basket,
            "shared basket position is a basket cell");
      end loop;

      Test_Support.Assert_Equal
        (Basket_Index ((Row => 10, Col => 10)), 0,
         "non-basket position has no basket index");
      Test_Support.Assert_Equal
        (Basket_Index ((Row => 1, Col => 1)), 0,
         "field corner is not a basket position");

      Test_Support.Assert_Equal
        (Basket_Corner_Index (1, 1), 1, "top-left corner is basket 1");
      Test_Support.Assert_Equal
        (Basket_Corner_Index (1, 2), 1, "top-left inner corner is basket 1");
      Test_Support.Assert_Equal
        (Basket_Corner_Index (1, Screen_Width - 1), 2,
         "top-right inner corner is basket 2");
      Test_Support.Assert_Equal
        (Basket_Corner_Index (1, Screen_Width), 2,
         "top-right corner is basket 2");
      Test_Support.Assert_Equal
        (Basket_Corner_Index (Screen_Height, 1), 3,
         "bottom-left corner is basket 3");
      Test_Support.Assert_Equal
        (Basket_Corner_Index (Screen_Height, 2), 3,
         "bottom-left inner corner is basket 3");
      Test_Support.Assert_Equal
        (Basket_Corner_Index (Screen_Height, Screen_Width - 1), 4,
         "bottom-right inner corner is basket 4");
      Test_Support.Assert_Equal
        (Basket_Corner_Index (Screen_Height, Screen_Width), 4,
         "bottom-right corner is basket 4");
      Test_Support.Assert_Equal
        (Basket_Corner_Index (1, 3), 0,
         "top wall outside corners is not a basket HUD cell");
      Test_Support.Assert_Equal
        (Basket_Corner_Index (Screen_Height - 1, 1), 0,
         "side wall outside corners is not a basket HUD cell");
   end Test_Basket_Mapping;

   procedure Test_Get_Object_At_Priority_And_Entities is
      State : Game_State;
   begin
      State := Empty_State
        (Player => (Row => 10, Col => 10), Required_Eggs => 3);
      State.Chickens.Append
        (Make_Chicken (Pos => (Row => 5, Col => 5), Dir => E));
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 5, Col => 6), Dir => E, Sitting_Ticks => 5));
      State.Eggs.Append (Make_Egg (Pos => (Row => 6, Col => 5)));
      State.Eggs.Append
        (Make_Egg (Pos => (Row => 6, Col => 6), Is_Rotten => True));

      Test_Support.Assert
        (Get_Object_At (State, 5, 5) = Chicken, "standing chicken");
      Test_Support.Assert
        (Get_Object_At (State, 5, 6) = Sitting_Chicken,
         "sitting chicken while Sitting_Ticks > 0");
      Test_Support.Assert
        (Get_Object_At (State, 6, 5) = Egg, "fresh egg");
      Test_Support.Assert
        (Get_Object_At (State, 6, 6) = Rotten_Egg, "rotten egg");

      State.Chickens.Append
        (Make_Chicken (Pos => (Row => 7, Col => 7), Dir => S));
      State.Eggs.Append (Make_Egg (Pos => (Row => 7, Col => 7)));
      Test_Support.Assert
        (Get_Object_At (State, 7, 7) = Chicken,
         "chicken has priority over egg");

      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 7, Col => 8), Dir => S, Sitting_Ticks => 1));
      State.Eggs.Append (Make_Egg (Pos => (Row => 7, Col => 8)));
      Test_Support.Assert
        (Get_Object_At (State, 7, 8) = Sitting_Chicken,
         "sitting chicken has priority over egg");

      State.Eggs.Append (Make_Egg (Pos => (Row => 1, Col => 1)));
      Test_Support.Assert
        (Get_Object_At (State, 1, 1) = Egg, "egg has priority over wall");

      Test_Support.Assert
        (Get_Object_At (State, 1, 10) = Wall, "top wall");
      Test_Support.Assert
        (Get_Object_At (State, Screen_Height, 10) = Wall, "bottom wall");
      Test_Support.Assert
        (Get_Object_At (State, 10, 1) = Wall, "left wall");
      Test_Support.Assert
        (Get_Object_At (State, 10, Screen_Width) = Wall, "right wall");
      Test_Support.Assert
        (Get_Object_At (State, 9, 9) = Empty, "empty cell");

      State.Baskets (1) := State.Required_Eggs;
      State.Chickens.Append
        (Make_Chicken
           (Pos => (Row => 3, Col => 3), Dir => N, Sitting_Ticks => 1));
      State.Eggs.Append (Make_Egg (Pos => (Row => 3, Col => 3)));
      Test_Support.Assert
        (Get_Object_At (State, 3, 3) = Full_Basket,
         "basket has priority over chicken and egg");

      State.Player_Pos := (Row => 3, Col => 3);
      Test_Support.Assert
        (Get_Object_At (State, 3, 3) = Player,
         "player has priority over full basket, chicken and egg");
   end Test_Get_Object_At_Priority_And_Entities;

   procedure Test_Move_Player_Basic_And_Walls is
      State : Game_State;
   begin
      State := Empty_State (Player => (Row => 5, Col => 5));
      Move_Player (State, Up);
      Test_Support.Assert
        (State.Player_Pos = (Row => 4, Col => 5) and State.Steps_Taken = 1,
         "move up updates position and step count");
      Move_Player (State, Down);
      Test_Support.Assert
        (State.Player_Pos = (Row => 5, Col => 5) and State.Steps_Taken = 2,
         "move down updates position and step count");
      Move_Player (State, Left);
      Test_Support.Assert
        (State.Player_Pos = (Row => 5, Col => 4) and State.Steps_Taken = 3,
         "move left updates position and step count");
      Move_Player (State, Right);
      Test_Support.Assert
        (State.Player_Pos = (Row => 5, Col => 5) and State.Steps_Taken = 4,
         "move right updates position and step count");
      Move_Player (State, None);
      Test_Support.Assert
        (State.Player_Pos = (Row => 5, Col => 5) and State.Steps_Taken = 4,
         "None direction is a no-op");

      State := Empty_State (Player => (Row => 2, Col => 5));
      Move_Player (State, Up);
      Test_Support.Assert
        (State.Player_Pos = (Row => 2, Col => 5) and State.Steps_Taken = 0,
         "top wall blocks movement");

      State := Empty_State (Player => (Row => Screen_Height - 1, Col => 5));
      Move_Player (State, Down);
      Test_Support.Assert
        (State.Player_Pos = (Row => Screen_Height - 1, Col => 5) and
           State.Steps_Taken = 0,
         "bottom wall blocks movement");

      State := Empty_State (Player => (Row => 5, Col => 2));
      Move_Player (State, Left);
      Test_Support.Assert
        (State.Player_Pos = (Row => 5, Col => 2) and State.Steps_Taken = 0,
         "left wall blocks movement");

      State := Empty_State (Player => (Row => 5, Col => Screen_Width - 1));
      Move_Player (State, Right);
      Test_Support.Assert
        (State.Player_Pos = (Row => 5, Col => Screen_Width - 1) and
           State.Steps_Taken = 0,
         "right wall blocks movement");
   end Test_Move_Player_Basic_And_Walls;

   procedure Test_Move_Player_Eggs is
      State : Game_State;
   begin
      State := Empty_State (Player => (Row => 5, Col => 5));
      State.Eggs.Append
        (Make_Egg (Pos => (Row => 5, Col => 6), Lifetime => 100, Age => 0));
      State.Eggs.Append
        (Make_Egg
           (Pos => (Row => 5, Col => 4), Lifetime => 0, Age => 100,
            Is_Rotten => True));

      Move_Player (State, Left);
      Test_Support.Assert
        (State.Player_Pos = (Row => 5, Col => 5) and State.Steps_Taken = 0 and
           State.Eggs_Carried = 0,
         "rotten egg blocks movement");
      Test_Support.Assert
        (State.Eggs.Length = 2, "blocked pickup leaves both eggs");
      Test_Support.Assert
        (State.Eggs.Element (2).Is_Rotten,
         "rotten egg stays in place after blocked move");

      Move_Player (State, Right);
      Test_Support.Assert
        (State.Player_Pos = (Row => 5, Col => 6) and State.Steps_Taken = 1,
         "player moves onto fresh egg");
      Test_Support.Assert
        (State.Eggs_Carried = 1, "fresh egg is picked up");
      Test_Support.Assert
        (State.Eggs.Length = 1 and State.Eggs.Element (1).Pos = (5, 4) and
           State.Eggs.Element (1).Is_Rotten,
         "picked fresh egg is removed and rotten egg remains");
   end Test_Move_Player_Eggs;

   procedure Test_Move_Player_Delivery_All_Baskets is
      State : Game_State;
      Start : Position;
      Dir   : Move_Direction;
   begin
      for I in Basket_Positions'Range loop
         case I is
            when 1 =>
               Start := (Row => 4, Col => 3);
               Dir   := Up;
            when 2 =>
               Start := (Row => 4, Col => Screen_Width - 2);
               Dir   := Up;
            when 3 =>
               Start := (Row => Screen_Height - 3, Col => 3);
               Dir   := Down;
            when others =>
               Start := (Row => Screen_Height - 3, Col => Screen_Width - 2);
               Dir   := Down;
         end case;

         State := Empty_State (Player => Start, Required_Eggs => 3);
         State.Baskets (I) := 1;
         State.Eggs_Carried := 5;
         Move_Player (State, Dir);

         Test_Support.Assert
           (State.Player_Pos = Basket_Positions (I),
            "player reaches basket" & Integer'Image (I));
         Test_Support.Assert_Equal
           (State.Baskets (I), 3,
            "basket" & Integer'Image (I) & " fills to required eggs");
         Test_Support.Assert_Equal
           (State.Eggs_Carried, 3,
            "excess eggs remain carried at basket" & Integer'Image (I));
         Test_Support.Assert
           (not State.Level_Finished,
            "level is not finished while other baskets are empty");
      end loop;

      State := Empty_State (Player => (Row => 4, Col => 3), Required_Eggs => 5);
      State.Baskets (1) := 4;
      State.Eggs_Carried := 3;
      Move_Player (State, Up);
      Test_Support.Assert_Equal
        (State.Baskets (1), 5, "delivery is clamped to remaining basket space");
      Test_Support.Assert_Equal
        (State.Eggs_Carried, 2, "only the remainder beyond capacity is delivered");

      State := Empty_State (Player => (Row => 4, Col => 3), Required_Eggs => 5);
      State.Baskets (1) := 5;
      State.Eggs_Carried := 2;
      Move_Player (State, Up);
      Test_Support.Assert_Equal
        (State.Baskets (1), 5, "full basket accepts no more eggs");
      Test_Support.Assert_Equal
        (State.Eggs_Carried, 2, "carried eggs stay when basket is full");
   end Test_Move_Player_Delivery_All_Baskets;

   procedure Test_Move_Player_Level_Finished_And_No_Ops is
      State : Game_State;
   begin
      State := Empty_State (Player => (Row => 17, Col => 3), Required_Eggs => 3);
      State.Baskets := [1 => 3, 2 => 3, 3 => 2, 4 => 3];
      State.Eggs_Carried := 1;
      Move_Player (State, Down);

      Test_Support.Assert
        (State.Player_Pos = (Row => 18, Col => 3), "player reaches last basket");
      Test_Support.Assert
        (State.Baskets (3) = 3 and State.Eggs_Carried = 0,
         "last basket completes delivery");
      Test_Support.Assert
        (State.Level_Finished and State.Steps_Taken = 1,
         "level finishes when all baskets are full");

      Move_Player (State, Up);
      Test_Support.Assert
        (State.Player_Pos = (Row => 18, Col => 3) and State.Steps_Taken = 1,
         "finished level ignores further movement");

      State := Empty_State (Player => (Row => 5, Col => 5));
      State.Game_Over := True;
      State.Steps_Taken := 7;
      State.Eggs.Append (Make_Egg (Pos => (Row => 5, Col => 6)));
      Move_Player (State, Right);
      Test_Support.Assert
        (State.Player_Pos = (Row => 5, Col => 5) and State.Steps_Taken = 7 and
           State.Eggs_Carried = 0 and State.Eggs.Length = 1,
         "game over ignores movement and pickup");
   end Test_Move_Player_Level_Finished_And_No_Ops;

begin
   Test_Support.Start;
   Test_Get_Object_At_Baskets;
   Test_Basket_Mapping;
   Test_Get_Object_At_Priority_And_Entities;
   Test_Move_Player_Basic_And_Walls;
   Test_Move_Player_Eggs;
   Test_Move_Player_Delivery_All_Baskets;
   Test_Move_Player_Level_Finished_And_No_Ops;
   Test_Support.Finish ("game rules");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Game_Rules;
