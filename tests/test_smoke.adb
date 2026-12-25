with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Game; use Great_Egg_Hunt.Game;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;
with Test_Support;

procedure Test_Smoke is

   procedure Test_Settings is
   begin
      Test_Support.Assert_Equal
        (Integer (Screen_Width), 70, "screen width is 70 columns");
      Test_Support.Assert_Equal
        (Integer (Screen_Height), 20, "screen height is 20 rows");
      Test_Support.Assert_Equal
        (Max_Levels, 10, "campaign has 10 levels");
   end Test_Settings;

   procedure Test_Basic_Field_Objects is
      State : Game_State;
   begin
      State.Player_Pos := (Row => 5, Col => 5);

      Test_Support.Assert
        (Get_Object_At (State, 5, 5) = Player,
         "player occupies the configured position");
      Test_Support.Assert
        (Get_Object_At (State, 1, 1) = Wall,
         "border cells are walls");
      Test_Support.Assert
        (Get_Object_At (State, 5, 6) = Empty,
         "unoccupied field cell is empty");
      Test_Support.Assert
        (Get_Object_At (State, 3, 3) = Basket,
         "corner basket with free capacity is a basket");
      Test_Support.Assert
        (Get_Object_At (State, Screen_Height - 2, Screen_Width - 2) =
           Basket,
         "bottom-right basket with free capacity is a basket");

      State.Required_Eggs := 3;
      State.Baskets (1) := 3;
      Test_Support.Assert
        (Get_Object_At (State, 3, 3) = Full_Basket,
         "filled basket is reported as full");
   end Test_Basic_Field_Objects;

begin
   Test_Support.Start;
   Test_Settings;
   Test_Basic_Field_Objects;
   Test_Support.Finish ("smoke");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Smoke;
