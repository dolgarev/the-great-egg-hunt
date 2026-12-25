with Ada.Real_Time; use Ada.Real_Time;
with Great_Egg_Hunt.Schedule; use Great_Egg_Hunt.Schedule;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;
with Test_Support;

procedure Test_Schedule is

   procedure Test_Reset_And_Grid_Deadlines is
      Origin   : constant Time := Clock;
      Timer    : Tick_Schedule;
      Deadline : Time;
      Period   : constant Time_Span :=
        Milliseconds (Integer (Game_Tick_Delay * 1_000.0));
   begin
      Test_Support.Assert
        (Period = Milliseconds (100),
         "game tick period remains 0.1 seconds");

      Reset (Timer, Origin, Period);
      Test_Support.Assert
        (Next_Tick_At (Timer) = Origin + Period,
         "reset schedules the first tick one period after origin");

      Advance (Timer, Origin + Milliseconds (30), Deadline);
      Test_Support.Assert
        (Deadline = Origin + Milliseconds (100),
         "normal tick targets the scheduled deadline");
      Test_Support.Assert
        (Next_Tick_At (Timer) = Origin + Milliseconds (200),
         "next tick stays on the fixed grid");

      Advance (Timer, Origin + Milliseconds (130), Deadline);
      Test_Support.Assert
        (Deadline = Origin + Milliseconds (200),
         "processing time does not shift the next grid deadline");

      Advance (Timer, Origin + Milliseconds (205), Deadline);
      Test_Support.Assert
        (Deadline = Origin + Milliseconds (300),
         "subsequent ticks remain anchored to the reset origin");
   end Test_Reset_And_Grid_Deadlines;

   procedure Test_On_Time_Boundary is
      Origin   : constant Time := Clock;
      Timer    : Tick_Schedule;
      Deadline : Time;
      Period   : constant Time_Span := Milliseconds (100);
   begin
      Reset (Timer, Origin, Period);
      Advance (Timer, Origin + Milliseconds (100), Deadline);
      Test_Support.Assert
        (Deadline = Origin + Milliseconds (100),
         "tick at exact deadline runs without extra waiting");
      Test_Support.Assert
        (Next_Tick_At (Timer) = Origin + Milliseconds (200),
         "on-time boundary advances to the next grid point");

      Advance (Timer, Origin + Milliseconds (100), Deadline);
      Test_Support.Assert
        (Deadline = Origin + Milliseconds (200),
         "following tick waits for the next grid deadline");
   end Test_On_Time_Boundary;

   procedure Test_Single_Overdue_Catch_Up is
      Origin   : constant Time := Clock;
      Timer    : Tick_Schedule;
      Deadline : Time;
      Period   : constant Time_Span := Milliseconds (100);
   begin
      Reset (Timer, Origin, Period);
      Advance (Timer, Origin + Milliseconds (150), Deadline);
      Test_Support.Assert
        (Deadline = Origin + Milliseconds (150),
         "overdue tick is due immediately");
      Test_Support.Assert
        (Next_Tick_At (Timer) = Origin + Milliseconds (200),
         "grid realigns to the next future deadline");

      Advance (Timer, Origin + Milliseconds (160), Deadline);
      Test_Support.Assert
        (Deadline = Origin + Milliseconds (200),
         "only one immediate catch-up tick is allowed");
   end Test_Single_Overdue_Catch_Up;

   procedure Test_Multiple_Missed_Ticks_Are_Skipped is
      Origin   : constant Time := Clock;
      Timer    : Tick_Schedule;
      Deadline : Time;
      Period   : constant Time_Span := Milliseconds (100);
   begin
      Reset (Timer, Origin, Period);
      Advance (Timer, Origin + Milliseconds (450), Deadline);
      Test_Support.Assert
        (Deadline = Origin + Milliseconds (450),
         "long delay yields one immediate tick at current time");
      Test_Support.Assert
        (Next_Tick_At (Timer) = Origin + Milliseconds (500),
         "overdue grid ticks are skipped rather than queued");

      Advance (Timer, Origin + Milliseconds (455), Deadline);
      Test_Support.Assert
        (Deadline = Origin + Milliseconds (500),
         "no catch-up burst follows the long delay");

      Advance (Timer, Origin + Milliseconds (505), Deadline);
      Test_Support.Assert
        (Deadline = Origin + Milliseconds (600),
         "subsequent iteration waits for the next grid tick");
      Test_Support.Assert
        (Next_Tick_At (Timer) = Origin + Milliseconds (700),
         "grid continues at the fixed period after recovery");
   end Test_Multiple_Missed_Ticks_Are_Skipped;

   procedure Test_Exact_Long_Delay_Boundary is
      Origin   : constant Time := Clock;
      Timer    : Tick_Schedule;
      Deadline : Time;
      Period   : constant Time_Span := Milliseconds (100);
   begin
      Reset (Timer, Origin, Period);
      Advance (Timer, Origin + Milliseconds (300), Deadline);
      Test_Support.Assert
        (Deadline = Origin + Milliseconds (300),
         "delay on a grid boundary runs one tick immediately");
      Test_Support.Assert
        (Next_Tick_At (Timer) = Origin + Milliseconds (400),
         "grid boundary delay skips to strictly future grid point");
   end Test_Exact_Long_Delay_Boundary;

   procedure Test_Reset_Starts_Fresh_Grid is
      Origin   : constant Time := Clock;
      New_Base : constant Time := Origin + Milliseconds (350);
      Timer    : Tick_Schedule;
      Deadline : Time;
      Period   : constant Time_Span := Milliseconds (100);
   begin
      Reset (Timer, Origin, Period);
      Advance (Timer, Origin + Milliseconds (450), Deadline);

      Reset (Timer, New_Base, Period);
      Test_Support.Assert
        (Next_Tick_At (Timer) = New_Base + Milliseconds (100),
         "reset on a new level clears the previous grid");
      Advance (Timer, New_Base + Milliseconds (20), Deadline);
      Test_Support.Assert
        (Deadline = New_Base + Milliseconds (100),
         "fresh schedule waits from the new reset origin");
   end Test_Reset_Starts_Fresh_Grid;

   procedure Test_Invalid_Period is
      Origin   : constant Time := Clock;
      Timer    : Tick_Schedule;
      Rejected : Boolean;
   begin
      Rejected := False;
      begin
         Reset (Timer, Origin, Time_Span_Zero);
      exception
         when Constraint_Error =>
            Rejected := True;
      end;
      Test_Support.Assert (Rejected, "zero period is rejected");

      Rejected := False;
      begin
         Reset (Timer, Origin, Milliseconds (-100));
      exception
         when Constraint_Error =>
            Rejected := True;
      end;
      Test_Support.Assert (Rejected, "negative period is rejected");
   end Test_Invalid_Period;

begin
   Test_Support.Start;
   Test_Reset_And_Grid_Deadlines;
   Test_On_Time_Boundary;
   Test_Single_Overdue_Catch_Up;
   Test_Multiple_Missed_Ticks_Are_Skipped;
   Test_Exact_Long_Delay_Boundary;
   Test_Reset_Starts_Fresh_Grid;
   Test_Invalid_Period;
   Test_Support.Finish ("schedule");
exception
   when E : others =>
      Test_Support.Report_Unexpected_Error (E);
end Test_Schedule;
