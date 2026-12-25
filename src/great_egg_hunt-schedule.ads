with Ada.Real_Time;

package Great_Egg_Hunt.Schedule is

   --  A fixed-rate tick schedule anchored at Reset time.
   --
   --  If the loop falls behind, Advance allows at most one immediate
   --  catch-up tick and skips remaining overdue ticks.  This avoids both
   --  drifting away from the grid and a burst of catch-up updates.
   type Tick_Schedule is private;

   procedure Reset
     (S      : out Tick_Schedule;
      Now    : Ada.Real_Time.Time;
      Period : Ada.Real_Time.Time_Span);

   --  Compute the deadline for the next loop iteration and advance the
   --  schedule's grid.  The caller passes the current time explicitly.
   procedure Advance
     (S        : in out Tick_Schedule;
      Now      : Ada.Real_Time.Time;
      Deadline : out Ada.Real_Time.Time);

   function Next_Tick_At (S : Tick_Schedule) return Ada.Real_Time.Time;

private

   type Tick_Schedule is record
      Next_Tick : Ada.Real_Time.Time;
      Period    : Ada.Real_Time.Time_Span;
   end record;

end Great_Egg_Hunt.Schedule;
