with Great_Egg_Hunt.Random;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;
with Great_Egg_Hunt.Spawn;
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
      return Basket_Index (Pos) /= 0;
   end Is_At_Basket;

   function Make_Initial_Chicken (Pos : Position) return Chicken_Record is
   begin
      return
        (Pos             => Pos,
         Dir             => Random.Random_Direction,
         Speed           =>
           Random.Random_Int (Chicken_Speed_Min, Chicken_Speed_Max),
         Tick            => 0,
         Steps_Until_Egg =>
           Random.Random_Int (Chicken_Wait_Min, Chicken_Wait_Max),
         Sitting_Ticks   => 0);
   end Make_Initial_Chicken;

   procedure Spawn_Initial_Chickens
     (State : in out Game_State; Count : Natural)
   is
      Max_Candidates : constant :=
        Integer (Screen_Height) * Integer (Screen_Width);
      Candidates     : Spawn.Position_Array (1 .. Max_Candidates);
      Candidate_Count : Natural := 0;
      Selected_Count  : Natural;
   begin
      for Row in Row_Type range 2 .. Screen_Height - 1 loop
         for Col in Col_Type range 2 .. Screen_Width - 1 loop
            declare
               Pos : constant Position := (Row => Row, Col => Col);
            begin
               if Pos /= State.Player_Pos and then not Is_At_Basket (Pos) then
                  Candidate_Count := Candidate_Count + 1;
                  Candidates (Candidate_Count) := Pos;
               end if;
            end;
         end loop;
      end loop;

      Spawn.Select_Unique_Positions
        (Candidates (1 .. Candidate_Count), Count, Selected_Count);

      for I in 1 .. Selected_Count loop
         State.Chickens.Append (Make_Initial_Chicken (Candidates (I)));
      end loop;
   end Spawn_Initial_Chickens;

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
      Num_Chickens        := Integer'Max (Level + 1, 0);
      State.Required_Eggs := Level + 2;

      Spawn_Initial_Chickens (State, Natural (Num_Chickens));
   end Initialize;

   function Compute_Next_Position
     (Pos : Position; Dir : Chicken_Direction) return Position
   is
      New_Pos : Position := Pos;
   begin
      case Dir is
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
      return New_Pos;
   end Compute_Next_Position;

   procedure Bounce_Chicken
     (C : in out Chicken_Record; New_Pos : Position)
   is
   begin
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
   end Bounce_Chicken;

   function Try_Lay_Egg
     (State : in out Game_State; C : in out Chicken_Record) return Boolean
   is
   begin
      if C.Steps_Until_Egg <= 0 then
         C.Steps_Until_Egg :=
           Random.Random_Int (Chicken_Wait_Hatch_Min, Chicken_Wait_Hatch_Max);
         if State.Eggs.Length < Max_Eggs_Total then
            State.Eggs.Append
              (Egg_Record'
                 (Pos      => C.Pos,
                  Lifetime =>
                    Random.Random_Int (Egg_Lifetime_Min, Egg_Lifetime_Max),
                  Age      => 0,
                  Is_Rotten => False));
            --  Don't sit on own egg this tick
            return True;
         end if;
      end if;
      return False;
   end Try_Lay_Egg;

   procedure Try_Sit_On_Egg
     (State : in out Game_State; C : in out Chicken_Record)
   is
   begin
      for E of State.Eggs loop
         if E.Pos = C.Pos and then not E.Is_Rotten then
            C.Sitting_Ticks :=
              Random.Random_Int (Chicken_Sitting_Min, Chicken_Sitting_Max);
            exit;
         end if;
      end loop;
   end Try_Sit_On_Egg;

   function Is_Egg_Being_Sat_On
     (State : Game_State; Pos : Position) return Boolean
   is
   begin
      for C of State.Chickens loop
         if C.Pos = Pos and then C.Sitting_Ticks > 0 then
            return True;
         end if;
      end loop;
      return False;
   end Is_Egg_Being_Sat_On;

   procedure Hatch_Egg
     (State        : in out Game_State;
      Pos          : Position;
      New_Chickens : in out Chicken_Vectors.Vector)
   is
      use Egg_Vectors;
      E_Cursor : Cursor := State.Eggs.First;
   begin
      while Has_Element (E_Cursor) loop
         declare
            E : constant Egg_Record := Element (E_Cursor);
         begin
            if E.Pos = Pos and then not E.Is_Rotten then
               if Random.Random_Int (1, 100) <= Hatch_Probability then
                  State.Eggs.Delete (E_Cursor);
                  if State.Chickens.Length + New_Chickens.Length <
                    Max_Chickens
                  then
                     New_Chickens.Append
                       (Chicken_Record'
                          (Pos             => Pos,
                           Dir             => Random.Random_Direction,
                           Speed           =>
                             Random.Random_Int
                               (Chicken_Speed_Min, Chicken_Speed_Max),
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
         Next (E_Cursor);
      end loop;
   end Hatch_Egg;

   procedure Move_Chicken
     (State   : in out Game_State;
      C       : in out Chicken_Record;
      New_Pos : Position)
   is
      Found : Boolean := False;
   begin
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
         Found := Try_Lay_Egg (State, C);
         if not Found then
            Try_Sit_On_Egg (State, C);
         end if;
      end if;
   end Move_Chicken;

   procedure Update_Chicken
     (State        : in out Game_State;
      C            : in out Chicken_Record;
      New_Chickens : in out Chicken_Vectors.Vector)
   is
   begin
      if C.Sitting_Ticks > 0 then
         C.Sitting_Ticks := C.Sitting_Ticks - 1;
         if C.Sitting_Ticks = 0 then
            Hatch_Egg (State, C.Pos, New_Chickens);
         end if;
      else
         C.Tick := C.Tick + 1;
         if C.Tick >= C.Speed then
            C.Tick := 0;
            declare
               New_Pos : constant Position :=
                 Compute_Next_Position (C.Pos, C.Dir);
            begin
               if Is_Valid_Pos (New_Pos) then
                  Move_Chicken (State, C, New_Pos);
               else
                  Bounce_Chicken (C, New_Pos);
               end if;
            end;
         end if;
      end if;
   end Update_Chicken;

   procedure Update_Chickens (State : in out Game_State) is
      use Chicken_Vectors;
      New_Chickens : Chicken_Vectors.Vector;
      C_Cursor     : Cursor := State.Chickens.First;
      Initial_Last : constant Natural := Natural (State.Chickens.Length);
   begin
      while Has_Element (C_Cursor) loop
         declare
            C : Chicken_Record := Element (C_Cursor);
         begin
            Update_Chicken (State, C, New_Chickens);

            if C.Pos = State.Player_Pos
              and then not Is_At_Basket (State.Player_Pos)
            then
               State.Game_Over := True;
            end if;

            State.Chickens.Replace_Element (C_Cursor, C);
         end;
         Next (C_Cursor);
      end loop;

      if not New_Chickens.Is_Empty then
         for New_Chick of New_Chickens loop
            State.Chickens.Append (New_Chick);
         end loop;

         --  The original implementation appended hatched chickens during
         --  the cursor loop, so they were also processed in the same Update.
         declare
            First_New    : constant Positive :=
              Positive (Initial_Last + 1);
            Last_New     : constant Positive :=
              Positive (Natural (State.Chickens.Length));
            Late_Hatches : Chicken_Vectors.Vector;
         begin
            for I in First_New .. Last_New loop
               declare
                  C : Chicken_Record := State.Chickens.Element (I);
               begin
                  Update_Chicken (State, C, Late_Hatches);

                  if C.Pos = State.Player_Pos
                    and then not Is_At_Basket (State.Player_Pos)
                  then
                     State.Game_Over := True;
                  end if;

                  State.Chickens.Replace_Element (I, C);
               end;
            end loop;
         end;
      end if;
   end Update_Chickens;

   function Update_Egg
     (State : in out Game_State; E : in out Egg_Record) return Boolean
   is
   begin
      if E.Is_Rotten then
         return False;
      end if;

      if not Is_Egg_Being_Sat_On (State, E.Pos) then
         E.Lifetime := E.Lifetime - 1;
         E.Age      := E.Age + 1;
      end if;

      if E.Lifetime <= 0 then
         declare
            Prob : constant Integer := Random.Random_Int (1, 100);
         begin
            if Prob <= Egg_Disappear_Prob then
               return True;
            else
               E.Is_Rotten := True;
            end if;
         end;
      elsif E.Age >= Egg_Rot_Age then
         E.Is_Rotten := True;
      end if;

      return False;
   end Update_Egg;

   procedure Update_Eggs (State : in out Game_State) is
   begin
      for I in reverse State.Eggs.First_Index .. State.Eggs.Last_Index loop
         declare
            E : Egg_Record := State.Eggs.Element (I);
         begin
            if Update_Egg (State, E) then
               State.Eggs.Delete (I);
            else
               State.Eggs.Replace_Element (I, E);
            end if;
         end;
      end loop;
   end Update_Eggs;

   procedure Update (State : in out Game_State) is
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

      Update_Chickens (State);
      Update_Eggs (State);
   end Update;

   function Try_Apply_Move
     (State : in out Game_State; Dir : Move_Direction) return Boolean
   is
      New_Pos : Position := State.Player_Pos;
   begin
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
            return False;
      end case;

      if New_Pos.Row = 1 or New_Pos.Row = Screen_Height or
        New_Pos.Col = 1 or New_Pos.Col = Screen_Width
      then
         return False;
      end if;

      for E of State.Eggs loop
         if E.Is_Rotten and then E.Pos = New_Pos then
            return False;
         end if;
      end loop;

      State.Player_Pos  := New_Pos;
      State.Steps_Taken := State.Steps_Taken + 1;
      return True;
   end Try_Apply_Move;

   procedure Deliver_To_Basket (State : in out Game_State) is
      Idx        : constant Natural := Basket_Index (State.Player_Pos);
      Space_Left : Integer;
      To_Deliver : Integer;
   begin
      if State.Eggs_Carried <= 0 or else Idx = 0 then
         return;
      end if;

      Space_Left := State.Required_Eggs - State.Baskets (Idx);
      if Space_Left > 0 then
         To_Deliver :=
           (if State.Eggs_Carried > Space_Left then Space_Left
            else State.Eggs_Carried);
         State.Baskets (Idx) := State.Baskets (Idx) + To_Deliver;
         State.Eggs_Carried  := State.Eggs_Carried - To_Deliver;
      end if;
   end Deliver_To_Basket;

   procedure Check_Level_Completed (State : in out Game_State) is
   begin
      State.Level_Finished := True;
      for B of State.Baskets loop
         if B < State.Required_Eggs then
            State.Level_Finished := False;
         end if;
      end loop;
   end Check_Level_Completed;

   procedure Pick_Up_Eggs (State : in out Game_State) is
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
   end Pick_Up_Eggs;

   procedure Move_Player (State : in out Game_State; Dir : Move_Direction) is
   begin
      if State.Game_Over or State.Level_Finished then
         return;
      end if;

      if not Try_Apply_Move (State, Dir) then
         return;
      end if;

      Deliver_To_Basket (State);
      Check_Level_Completed (State);
      Pick_Up_Eggs (State);
   end Move_Player;

   function Get_Object_At
     (State : Game_State; Row : Row_Type; Col : Col_Type) return Object_Type
   is
   begin
      if State.Player_Pos.Row = Row and State.Player_Pos.Col = Col then
         return Player;
      end if;

      declare
         Idx : constant Natural := Basket_Index ((Row, Col));
      begin
         if Idx /= 0 then
            if State.Baskets (Idx) >= State.Required_Eggs then
               return Full_Basket;
            else
               return Basket;
            end if;
         end if;
      end;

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
