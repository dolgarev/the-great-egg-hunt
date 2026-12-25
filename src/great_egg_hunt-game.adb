with Great_Egg_Hunt.Random;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;
with Ada.Containers;    use Ada.Containers;

package body Great_Egg_Hunt.Game is

   function Is_Valid_Pos (Pos : Position) return Boolean is
   begin
      return
        Pos.Row >= 2 and Pos.Row < Screen_Height and Pos.Col >= 2 and
        Pos.Col < Screen_Width;
   end Is_Valid_Pos;

   function Is_At_Basket (Pos : Position) return Boolean is
   begin
      return
        (Pos.Row = 3 and Pos.Col = 3) or
        (Pos.Row = 3 and Pos.Col = Screen_Width - 2) or
        (Pos.Row = Screen_Height - 2 and Pos.Col = 3) or
        (Pos.Row = Screen_Height - 2 and Pos.Col = Screen_Width - 2);
   end Is_At_Basket;

   procedure Initialize (State : out Game_State; Level : Integer) is
   begin
      Initialize (State, Level, Seed => 0);
   end Initialize;

   procedure Initialize
     (State : out Game_State; Level : Integer; Seed : Integer)
   is
      Num_Chickens : Integer;
   begin
      Random.Reset (Seed);
      State.Player_Pos := (Row => Screen_Height / 2, Col => Screen_Width / 2);
      State.Steps_Taken    := 0;
      State.Level          := Level;
      State.Game_Over      := False;
      State.Level_Finished := False;
      State.Eggs_Carried   := 0;
      State.Baskets        := [others => 0];
      State.Victory_Timer  := 0;
      State.Chickens.Clear;
      State.Eggs.Clear;

      --  Level 1: 2 chickens, 3 eggs
      --  Level 10: 11 chickens, 12 eggs
      Num_Chickens        := Level + 1;
      State.Required_Eggs := Level + 2;

      for I in 1 .. Num_Chickens loop
         State.Chickens.Append
           (Chicken_Record'
              (Pos             =>
                 (Row => Random.Random_Row (2, Screen_Height - 1),
                  Col => Random.Random_Col (2, Screen_Width - 1)),
               Dir             => Random.Random_Direction,
               Speed           => Random.Random_Int (1, 3), Tick => 0,
               Steps_Until_Egg =>
                 Random.Random_Int (Chicken_Wait_Min, Chicken_Wait_Max),
               Sitting_Ticks   => 0));
      end loop;
   end Initialize;

   procedure Update (State : in out Game_State) is
      New_Pos : Position;
      Found   : Boolean;
   begin
      if State.Game_Over then
         return;
      end if;

      if State.Level_Finished then
         if State.Victory_Timer < Victory_Duration then
            State.Victory_Timer := State.Victory_Timer + 1;
         end if;
         return;
      end if;

      declare
         use Chicken_Vectors;
         C_Cursor : Cursor := State.Chickens.First;
      begin
         while Has_Element (C_Cursor) loop
            declare
               C : Chicken_Record := Element (C_Cursor);
            begin
               if C.Sitting_Ticks > 0 then
                  C.Sitting_Ticks := C.Sitting_Ticks - 1;
                  if C.Sitting_Ticks = 0 then
                     --  Check hatching
                     declare
                        E_Cursor : Egg_Vectors.Cursor := State.Eggs.First;
                     begin
                        while Egg_Vectors.Has_Element (E_Cursor) loop
                           declare
                              E : constant Egg_Record :=
                                Egg_Vectors.Element (E_Cursor);
                           begin
                              if E.Pos = C.Pos and then not E.Is_Rotten then
                                 if Random.Random_Int (1, 100) <=
                                   Hatch_Probability
                                 then
                                    --  Hatch!
                                    State.Eggs.Delete (E_Cursor);
                                    if State.Chickens.Length < Max_Chickens
                                    then
                                       State.Chickens.Append
                                         (Chicken_Record'
                                            (Pos             => C.Pos,
                                             Dir => Random.Random_Direction,
                                             Speed => Random.Random_Int (1, 3),
                                             Tick            => 0,
                                             Steps_Until_Egg =>
                                               Random.Random_Int
                                                 (Chicken_Wait_Hatch_Min,
                                                  Chicken_Wait_Hatch_Max),
                                             Sitting_Ticks   => 0));
                                    end if;
                                 end if;
                                 exit;
                              end if;
                           end;
                           Egg_Vectors.Next (E_Cursor);
                        end loop;
                     end;
                  end if;
               else
                  C.Tick := C.Tick + 1;
                  if C.Tick >= C.Speed then
                     C.Tick  := 0;
                     New_Pos := C.Pos;
                     case C.Dir is
                        when N =>
                           New_Pos.Row := New_Pos.Row - 1;
                        when NE =>
                           New_Pos.Row := New_Pos.Row - 1;
                           New_Pos.Col := New_Pos.Col + 1;
                        when E =>
                           New_Pos.Col := New_Pos.Col + 1;
                        when SE =>
                           New_Pos.Row := New_Pos.Row + 1;
                           New_Pos.Col := New_Pos.Col + 1;
                        when S =>
                           New_Pos.Row := New_Pos.Row + 1;
                        when SW =>
                           New_Pos.Row := New_Pos.Row + 1;
                           New_Pos.Col := New_Pos.Col - 1;
                        when W =>
                           New_Pos.Col := New_Pos.Col - 1;
                        when NW =>
                           New_Pos.Row := New_Pos.Row - 1;
                           New_Pos.Col := New_Pos.Col - 1;
                     end case;

                     if Is_Valid_Pos (New_Pos) then
                        Found := False;
                        --  Collision check
                        for J_C of State.Chickens loop
                           if J_C.Pos = New_Pos then
                              Found := True;
                              C.Dir := Random.Random_Direction;
                              exit;
                           end if;
                        end loop;

                        if not Found then
                           for E of State.Eggs loop
                              if E.Is_Rotten and then E.Pos = New_Pos then
                                 Found := True;
                                 C.Dir := Random.Random_Direction;
                                 exit;
                              end if;
                           end loop;
                        end if;

                        if not Found then
                           C.Pos             := New_Pos;
                           C.Steps_Until_Egg := C.Steps_Until_Egg - 1;

                           if C.Steps_Until_Egg <= 0 then
                              C.Steps_Until_Egg :=
                                Random.Random_Int
                                  (Chicken_Wait_Hatch_Min,
                                   Chicken_Wait_Hatch_Max);
                              if State.Eggs.Length < Max_Eggs_Total then
                                 State.Eggs.Append
                                   (Egg_Record'
                                      (Pos      => C.Pos,
                                       Lifetime =>
                                         Random.Random_Int
                                           (Egg_Lifetime_Min,
                                            Egg_Lifetime_Max),
                                       Age      => 0, Is_Rotten => False));
                                 --  Don't sit on own egg this tick
                                 Found := True;
                              end if;
                           end if;

                           --  Check if sitting
                           if not Found then
                              for E of State.Eggs loop
                                 if E.Pos = C.Pos and then not E.Is_Rotten then
                                    C.Sitting_Ticks :=
                                      Random.Random_Int
                                        (Chicken_Sitting_Min,
                                         Chicken_Sitting_Max);
                                    exit;
                                 end if;
                              end loop;
                           end if;
                        end if;
                     else
                        --  Bounce logic
                        if New_Pos.Row < 2 or New_Pos.Row >= Screen_Height then
                           case C.Dir is
                              when N =>
                                 C.Dir := S;
                              when NE =>
                                 C.Dir := SE;
                              when NW =>
                                 C.Dir := SW;
                              when S =>
                                 C.Dir := N;
                              when SE =>
                                 C.Dir := NE;
                              when SW =>
                                 C.Dir := NW;
                              when others =>
                                 null;
                           end case;
                        end if;
                        if New_Pos.Col < 2 or New_Pos.Col >= Screen_Width then
                           case C.Dir is
                              when E =>
                                 C.Dir := W;
                              when NE =>
                                 C.Dir := NW;
                              when SE =>
                                 C.Dir := SW;
                              when W =>
                                 C.Dir := E;
                              when NW =>
                                 C.Dir := NE;
                              when SW =>
                                 C.Dir := SE;
                              when others =>
                                 null;
                           end case;
                        end if;
                     end if;
                  end if;
               end if;

               if C.Pos = State.Player_Pos
                 and then not Is_At_Basket (State.Player_Pos)
               then
                  State.Game_Over := True;
               end if;

               State.Chickens.Replace_Element (C_Cursor, C);
            end;
            Next (C_Cursor);
         end loop;
      end;

      --  Update Eggs
      declare
         use Egg_Vectors;
      begin
         for I in reverse State.Eggs.First_Index .. State.Eggs.Last_Index loop
            declare
               E       : Egg_Record := State.Eggs.Element (I);
               Deleted : Boolean    := False;
            begin
               if not E.Is_Rotten then
                  declare
                     Is_Being_Sat_On : Boolean := False;
                  begin
                     for C of State.Chickens loop
                        if C.Pos = E.Pos and then C.Sitting_Ticks > 0 then
                           Is_Being_Sat_On := True;
                           exit;
                        end if;
                     end loop;

                     if not Is_Being_Sat_On then
                        E.Lifetime := E.Lifetime - 1;
                        E.Age      := E.Age + 1;
                     end if;
                  end;

                  if E.Lifetime <= 0 then
                     declare
                        Prob : constant Integer := Random.Random_Int (1, 100);
                     begin
                        if Prob <= Egg_Disappear_Prob then
                           State.Eggs.Delete (I);
                           Deleted := True;
                        else
                           E.Is_Rotten := True;
                        end if;
                     end;
                  elsif E.Age >= Egg_Rot_Age then
                     E.Is_Rotten := True;
                  end if;
               end if;

               if not Deleted then
                  State.Eggs.Replace_Element (I, E);
               end if;
            end;
         end loop;
      end;
   end Update;

   procedure Move_Player (State : in out Game_State; Dir : Move_Direction) is
      New_Pos : Position := State.Player_Pos;
   begin
      if State.Game_Over or State.Level_Finished then
         return;
      end if;

      case Dir is
         when Up =>
            New_Pos.Row := New_Pos.Row - 1;
         when Down =>
            New_Pos.Row := New_Pos.Row + 1;
         when Left =>
            New_Pos.Col := New_Pos.Col - 1;
         when Right =>
            New_Pos.Col := New_Pos.Col + 1;
         when None =>
            return;
      end case;

      if New_Pos.Row = 1 or New_Pos.Row = Screen_Height or New_Pos.Col = 1 or
        New_Pos.Col = Screen_Width
      then
         return;
      end if;

      for E of State.Eggs loop
         if E.Is_Rotten and then E.Pos = New_Pos then
            return;
         end if;
      end loop;

      State.Player_Pos  := New_Pos;
      State.Steps_Taken := State.Steps_Taken + 1;

      if State.Eggs_Carried > 0 and then Is_At_Basket (State.Player_Pos) then
         declare
            Idx        : Integer := 0;
            Space_Left : Integer;
            To_Deliver : Integer;
         begin
            if State.Player_Pos.Row = 3 and State.Player_Pos.Col = 3 then
               Idx := 1;
            elsif State.Player_Pos.Row = 3 and
              State.Player_Pos.Col = Screen_Width - 2
            then
               Idx := 2;
            elsif State.Player_Pos.Row = Screen_Height - 2 and
              State.Player_Pos.Col = 3
            then
               Idx := 3;
            elsif State.Player_Pos.Row = Screen_Height - 2 and
              State.Player_Pos.Col = Screen_Width - 2
            then
               Idx := 4;
            end if;

            if Idx /= 0 then
               Space_Left := State.Required_Eggs - State.Baskets (Idx);
               if Space_Left > 0 then
                  To_Deliver          :=
                    (if State.Eggs_Carried > Space_Left then Space_Left
                     else State.Eggs_Carried);
                  State.Baskets (Idx) := State.Baskets (Idx) + To_Deliver;
                  State.Eggs_Carried  := State.Eggs_Carried - To_Deliver;

               end if;
            end if;
         end;
      end if;

      State.Level_Finished := True;
      for B of State.Baskets loop
         if B < State.Required_Eggs then
            State.Level_Finished := False;
         end if;
      end loop;

      declare
         use Egg_Vectors;
         E_Cursor : Cursor := State.Eggs.First;
      begin
         while Has_Element (E_Cursor) loop
            if (not Element (E_Cursor).Is_Rotten)
              and then Element (E_Cursor).Pos = State.Player_Pos
            then
               State.Eggs_Carried := State.Eggs_Carried + 1;
               State.Eggs.Delete (E_Cursor);
            else
               Next (E_Cursor);
            end if;
         end loop;
      end;
   end Move_Player;

   function Get_Object_At
     (State : Game_State; Row : Row_Type; Col : Col_Type) return Object_Type
   is
   begin
      if State.Player_Pos.Row = Row and State.Player_Pos.Col = Col then
         return Player;
      end if;

      if Is_At_Basket ((Row, Col)) then
         declare
            Idx : Integer := 0;
         begin
            if Row = 3 and Col = 3 then
               Idx := 1;
            elsif Row = 3 and Col = Screen_Width - 2 then
               Idx := 2;
            elsif Row = Screen_Height - 2 and Col = 3 then
               Idx := 3;
            elsif Row = Screen_Height - 2 and Col = Screen_Width - 2 then
               Idx := 4;
            end if;

            if Idx /= 0 and then State.Baskets (Idx) >= State.Required_Eggs
            then
               return Full_Basket;
            else
               return Basket;
            end if;
         end;
      end if;

      for C of State.Chickens loop
         if C.Pos.Row = Row and C.Pos.Col = Col then
            if C.Sitting_Ticks > 0 then
               return Sitting_Chicken;
            else
               return Chicken;
            end if;
         end if;
      end loop;

      for E of State.Eggs loop
         if E.Pos.Row = Row and E.Pos.Col = Col then
            return (if E.Is_Rotten then Rotten_Egg else Egg);
         end if;
      end loop;

      if Row = 1 or Row = Screen_Height or Col = 1 or Col = Screen_Width then
         return Wall;
      end if;

      return Empty;
   end Get_Object_At;

end Great_Egg_Hunt.Game;
