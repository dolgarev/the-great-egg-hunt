with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;

package Great_Egg_Hunt.Spawn is

   type Position_Array is array (Positive range <>) of Position;

   --  Select up to Requested unique positions from Candidates using a
   --  partial Fisher-Yates shuffle.  The selected positions are placed in
   --  the first Selected_Count entries of Candidates; the rest are ignored.
   --  Candidate positions must already be distinct and free of obstacles.
   procedure Select_Unique_Positions
     (Candidates     : in out Position_Array;
      Requested      : Natural;
      Selected_Count : out Natural);

end Great_Egg_Hunt.Spawn;
