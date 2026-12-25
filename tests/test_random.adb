with Great_Egg_Hunt.Random; use Great_Egg_Hunt.Random;
with Test_Support;

procedure Test_Random is

   procedure Test_Deterministic_Sequences is
      type Sequence is array (1 .. 32) of Integer;
      First  : Sequence;
      Second : Sequence;
      Other  : Sequence;
      Wide   : Sequence;

      procedure Fill (Result : out Sequence; Seed : Integer) is
      begin
         Reset (Seed);
         for I in Result'Range loop
            Result (I) := Random_Int (-1_000, 1_000);
         end loop;
      end Fill;
   begin
      Fill (First, 42);
      Fill (Second, 42);
      Fill (Other, 43);
      Fill (Wide, 1_234_567_890);

      Test_Support.Assert
        (First = Second, "same seed produces the same sequence");
      Test_Support.Assert
        (First /= Other, "different seeds produce different sequences");

      Fill (Second, 1_234_567_890);
      Test_Support.Assert
        (Wide = Second, "wide seed produces the same sequence");
      Test_Support.Assert
        (Wide /= First and then Wide /= Other,
         "wide seed differs from small seeds");
   end Test_Deterministic_Sequences;

   procedure Test_Seed_Distinctness is
      Max_Seeds : constant := 200;
      type Fingerprint is array (1 .. 10) of Integer;
      Seen      : array (1 .. Max_Seeds) of Fingerprint :=
        [others => [others => 0]];
      Current   : Fingerprint;
      Count     : Natural := 0;
      Duplicate : Boolean;
   begin
      for Seed in 1 .. Max_Seeds loop
         Reset (Seed);
         for I in Current'Range loop
            Current (I) := Random_Int (1, 100);
         end loop;

         Duplicate := False;
         for I in 1 .. Count loop
            if Seen (I) = Current then
               Duplicate := True;
               exit;
            end if;
         end loop;

         if not Duplicate then
            Count := Count + 1;
            Seen (Count) := Current;
         end if;
      end loop;

      Test_Support.Assert
        (Count > 100, "different seeds produce more than 100 distinct samples");
   end Test_Seed_Distinctness;

   procedure Test_Uniform_Range
     (Low, High : Integer; Message : String)
   is
      Samples_Per_Value : constant Natural := 1_000;
      Samples           : constant Positive :=
        (High - Low + 1) * Samples_Per_Value;
      Counts            : array (Low .. High) of Natural := (others => 0);
      Out_Of_Range      : Boolean := False;
      Balanced          : Boolean := True;
      Value             : Integer;
   begin
      Reset (20261224);
      for I in 1 .. Samples loop
         Value := Random_Int (Low, High);
         if Value < Low or else Value > High then
            Out_Of_Range := True;
         else
            Counts (Value) := Counts (Value) + 1;
         end if;
      end loop;

      Test_Support.Assert
        (not Out_Of_Range, Message & " stays inside the requested range");
      for V in Low .. High loop
         if Counts (V) < 800 or else Counts (V) > 1_200 then
            Balanced := False;
         end if;
      end loop;
      Test_Support.Assert (Balanced, Message & " is statistically balanced");
   end Test_Uniform_Range;

   procedure Test_Boundary_Ranges is
      Single_Ok : Boolean := True;
      Pool_Ok   : Boolean := True;
      Value     : Integer;
      Pool_Low  : constant Integer := -(Pool_Size / 2);
      Pool_High : constant Integer := Pool_Size / 2 - 1;
   begin
      Reset (7);
      for I in 1 .. 100 loop
         if Random_Int (42, 42) /= 42 then
            Single_Ok := False;
         end if;
         if Random_Int (Integer'First, Integer'First) /= Integer'First then
            Single_Ok := False;
         end if;
         if Random_Int (Integer'Last, Integer'Last) /= Integer'Last then
            Single_Ok := False;
         end if;
      end loop;
      Test_Support.Assert
        (Single_Ok, "single-value ranges return their only value");

      Reset (99);
      for I in 1 .. 1_000 loop
         Value := Random_Int (Pool_Low, Pool_High);
         if Value < Pool_Low or else Value > Pool_High then
            Pool_Ok := False;
         end if;
      end loop;
      Test_Support.Assert
        (Pool_Ok, "range equal to pool size returns in-range values");
   end Test_Boundary_Ranges;

   procedure Expect_Constraint_Error
     (Low, High : Integer; Message : String)
   is
      Raised : Boolean := False;
   begin
      begin
         if Random_Int (Low, High) /= 0 then
            null;
         end if;
      exception
         when Constraint_Error =>
            Raised := True;
      end;
      Test_Support.Assert (Raised, Message);
   end Expect_Constraint_Error;

   procedure Test_Invalid_Ranges is
   begin
      Reset (11);
      Expect_Constraint_Error
        (2, 1, "low greater than high raises Constraint_Error");
      Expect_Constraint_Error
        (0, Pool_Size, "range wider than pool raises Constraint_Error");
      Expect_Constraint_Error
        (-(Pool_Size / 2), Pool_Size / 2,
         "range just over pool raises Constraint_Error");
      Expect_Constraint_Error
        (Integer'First, Integer'Last,
         "full Integer range raises Constraint_Error");
   end Test_Invalid_Ranges;

   procedure Test_Time_Based_Reset is
      Value_Ok : Boolean := True;
      Value    : Integer;
   begin
      Reset;
      for I in 1 .. 100 loop
         Value := Random_Int (1, 6);
         if Value < 1 or else Value > 6 then
            Value_Ok := False;
         end if;
      end loop;
      Test_Support.Assert
        (Value_Ok, "default time-based reset produces in-range values");

      Reset (0);
      for I in 1 .. 100 loop
         Value := Random_Int (1, 6);
         if Value < 1 or else Value > 6 then
            Value_Ok := False;
         end if;
      end loop;
      Test_Support.Assert
        (Value_Ok, "explicit zero seed produces in-range values");
   end Test_Time_Based_Reset;

begin
   Test_Support.Start;
   Test_Deterministic_Sequences;
   Test_Seed_Distinctness;
   Test_Uniform_Range (1, 4, "range 1..4");
   Test_Uniform_Range (10, 13, "range 10..13");
   Test_Uniform_Range (1, 23, "range 1..23");
   Test_Uniform_Range (1, 100, "range 1..100");
   Test_Uniform_Range (1, 529, "range 1..529");
   Test_Boundary_Ranges;
   Test_Invalid_Ranges;
   Test_Time_Based_Reset;
   Test_Support.Finish ("random");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Random;
