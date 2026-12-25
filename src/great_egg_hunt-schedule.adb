with Ada.Real_Time; use Ada.Real_Time;

package body Great_Egg_Hunt.Schedule is

   procedure Reset
     (S      : out Tick_Schedule;
      Now    : Ada.Real_Time.Time;
      Period : Ada.Real_Time.Time_Span)
   is
   begin
      if Period <= Time_Span_Zero then
         raise Constraint_Error with "tick period must be positive";
      end if;

      S.Period    := Period;
      S.Next_Tick := Now + Period;
   end Reset;

   procedure Advance
     (S        : in out Tick_Schedule;
      Now      : Ada.Real_Time.Time;
      Deadline : out Ada.Real_Time.Time)
   is
      Steps : Integer;
   begin
      if Now < S.Next_Tick then
         Deadline    := S.Next_Tick;
         S.Next_Tick := S.Next_Tick + S.Period;
      else
         --  The scheduled tick is due or overdue.  Let the caller run one
         --  tick immediately, then anchor the grid strictly after Now so
         --  missed ticks are skipped instead of queued.
         Deadline := Now;
         Steps := Integer ((Now - S.Next_Tick) / S.Period) + 1;
         S.Next_Tick := S.Next_Tick + S.Period * Steps;
      end if;
   end Advance;

   function Next_Tick_At (S : Tick_Schedule) return Ada.Real_Time.Time is
   begin
      return S.Next_Tick;
   end Next_Tick_At;

end Great_Egg_Hunt.Schedule;
