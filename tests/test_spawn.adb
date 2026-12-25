with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Random;
with Great_Egg_Hunt.Spawn; use Great_Egg_Hunt.Spawn;
with Test_Support;

procedure Test_Spawn is

   Base_Candidates : constant Position_Array (1 .. 6) :=
     [(Row => 2, Col => 2),
      (Row => 2, Col => 3),
      (Row => 3, Col => 4),
      (Row => 4, Col => 2),
      (Row => 5, Col => 5),
      (Row => 6, Col => 6)];

   function Contains
     (Candidates : Position_Array; Pos : Position) return Boolean
   is
   begin
      for Candidate of Candidates loop
         if Candidate = Pos then
            return True;
         end if;
      end loop;
      return False;
   end Contains;

   procedure Test_Selects_Unique_Subset is
      Candidates : Position_Array (1 .. 6) := Base_Candidates;
      Selected   : Natural;
   begin
      Great_Egg_Hunt.Random.Reset (42);
      Select_Unique_Positions (Candidates, 3, Selected);

      Test_Support.Assert_Equal
        (Selected, 3, "selects the requested number of positions");
      Test_Support.Assert
        (Candidates (1) /= Candidates (2) and then
           Candidates (1) /= Candidates (3) and then
           Candidates (2) /= Candidates (3),
         "selected positions are unique");
      for I in 1 .. Selected loop
         Test_Support.Assert
           (Contains (Base_Candidates, Candidates (I)),
            "selected position comes from candidates");
      end loop;
      for Candidate of Base_Candidates loop
         Test_Support.Assert
           (Contains (Candidates, Candidate),
            "shuffle keeps every original candidate");
      end loop;
   end Test_Selects_Unique_Subset;

   procedure Test_Zero_And_Empty_Cases is
      Candidates : Position_Array (1 .. 2) :=
        [(Row => 2, Col => 2), (Row => 3, Col => 3)];
      Empty      : Position_Array (1 .. 0);
      Selected   : Natural;
   begin
      Great_Egg_Hunt.Random.Reset (1);
      Select_Unique_Positions (Candidates, 0, Selected);
      Test_Support.Assert_Equal
        (Selected, 0, "requesting zero positions selects none");

      Select_Unique_Positions (Empty, 5, Selected);
      Test_Support.Assert_Equal
        (Selected, 0, "empty candidates select none without looping");
   end Test_Zero_And_Empty_Cases;

   procedure Test_Fewer_Candidates_Than_Requested is
      Candidates : Position_Array (1 .. 2) :=
        [(Row => 2, Col => 2), (Row => 3, Col => 3)];
      Selected   : Natural;
   begin
      Great_Egg_Hunt.Random.Reset (9);
      Select_Unique_Positions (Candidates, 5, Selected);
      Test_Support.Assert_Equal
        (Selected, 2, "selection is capped by candidate count");
      Test_Support.Assert
        (Candidates (1) /= Candidates (2),
         "capped selection contains no duplicates");
   end Test_Fewer_Candidates_Than_Requested;

   procedure Test_Deterministic_For_Seed is
      First      : Position_Array (1 .. 6) := Base_Candidates;
      Second     : Position_Array (1 .. 6) := Base_Candidates;
      First_Count  : Natural;
      Second_Count : Natural;
   begin
      Great_Egg_Hunt.Random.Reset (123);
      Select_Unique_Positions (First, 4, First_Count);
      Great_Egg_Hunt.Random.Reset (123);
      Select_Unique_Positions (Second, 4, Second_Count);

      Test_Support.Assert_Equal
        (First_Count, Second_Count, "same seed selects the same count");
      for I in 1 .. First_Count loop
         Test_Support.Assert
           (First (I) = Second (I),
            "same seed selects the same positions");
      end loop;
   end Test_Deterministic_For_Seed;

   procedure Test_Selections_Valid_Across_Seeds is
      First_Choice : Position := Base_Candidates (1);
      Saw_Change   : Boolean := False;
   begin
      for Seed in 1 .. 100 loop
         declare
            Candidates : Position_Array (1 .. 6) := Base_Candidates;
            Selected   : Natural;
         begin
            Great_Egg_Hunt.Random.Reset (Seed);
            Select_Unique_Positions (Candidates, 4, Selected);
            Test_Support.Assert_Equal
              (Selected, 4, "valid selection count across seeds");
            for I in 1 .. Selected loop
               for J in I + 1 .. Selected loop
                  if Candidates (I) = Candidates (J) then
                     Test_Support.Assert (False, "duplicate across seeds");
                  end if;
               end loop;
            end loop;
            if Seed = 1 then
               First_Choice := Candidates (1);
            elsif Candidates (1) /= First_Choice then
               Saw_Change := True;
            end if;
         end;
      end loop;
      Test_Support.Assert
        (Saw_Change, "different seeds can select different positions");
   end Test_Selections_Valid_Across_Seeds;

begin
   Test_Support.Start;
   Test_Selects_Unique_Subset;
   Test_Zero_And_Empty_Cases;
   Test_Fewer_Candidates_Than_Requested;
   Test_Deterministic_For_Seed;
   Test_Selections_Valid_Across_Seeds;
   Test_Support.Finish ("spawn");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Spawn;
