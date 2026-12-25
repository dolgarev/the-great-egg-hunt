with Great_Egg_Hunt.Random;

package body Great_Egg_Hunt.Spawn is

   procedure Select_Unique_Positions
     (Candidates     : in out Position_Array;
      Requested      : Natural;
      Selected_Count : out Natural)
   is
      Chosen : constant Natural :=
        Natural'Min (Requested, Candidates'Length);
   begin
      Selected_Count := Chosen;
      if Chosen = 0 then
         return;
      end if;

      for Offset in 0 .. Chosen - 1 loop
         declare
            Current : constant Positive := Candidates'First + Offset;
            Pick    : constant Positive :=
              Positive
                (Random.Random_Int
                   (Integer (Current), Integer (Candidates'Last)));
            Saved   : constant Position := Candidates (Current);
         begin
            Candidates (Current) := Candidates (Pick);
            Candidates (Pick)    := Saved;
         end;
      end loop;
   end Select_Unique_Positions;

end Great_Egg_Hunt.Spawn;
