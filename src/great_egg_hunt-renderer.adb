with Ada.Strings.Fixed;
with Ada.Strings;
with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;

package body Great_Egg_Hunt.Renderer is

   procedure Center_Text (Win : Window; Row : Line_Position; Text : String) is
      L : Line_Count;
      C : Column_Count;
   begin
      Get_Size (Win, L, C);
      declare
         Col : constant Column_Position :=
           Column_Position ((Integer (C) - Text'Length) / 2);
      begin
         Move_Cursor (Win, Row, Col);
         Add (Win, Text);
      end;
   end Center_Text;

   procedure Initialize_Colors is
   begin
      Start_Color;
      Init_Pair (Color_Pair (1), White, Black);   -- stats
      Init_Pair (Color_Pair (2), Cyan, Black);    -- player
      Init_Pair (Color_Pair (3), Yellow, Black);  -- chicken
      Init_Pair (Color_Pair (4), White, Black);   -- egg
      Init_Pair (Color_Pair (5), Magenta, Black); -- basket
      Init_Pair (Color_Pair (6), Green, Black);   -- rotten egg
      Init_Pair (Color_Pair (7), Blue, Black);    -- walls
      Init_Pair (Color_Pair (8), White, Blue);   -- corner countdown
      Init_Pair (Color_Pair (9), Yellow, Cyan);  -- blinking chicken
   end Initialize_Colors;

   procedure Show_Splash_Screen is
      Win : constant Window := Standard_Window;
      L   : Line_Count;
      C   : Column_Count;
      Row : Line_Position;
   begin
      Get_Size (Win, L, C);
      Row := Line_Position (L) / 2 - 3;
      Erase (Win);

      Set_Character_Attributes (Win, Color => Color_Pair (4));
      Center_Text (Win, Row - 3, "T H E   G R E A T");

      Set_Character_Attributes (Win, Color => Color_Pair (3));
      Center_Text
        (Win, Row + 0, "  ______ _____  _____   _    _ _    _ _   _ _______ ");
      Center_Text
        (Win, Row + 1, " |  ____/ ____|/ ____| | |  | | |  | | \ | |__   __|");
      Center_Text
        (Win, Row + 2, " | |__ | |  __| |  __  | |__| | |  | |  \| |  | |   ");
      Center_Text
        (Win, Row + 3, " |  __|| | |_ | | |_ | |  __  | |  | | . ` |  | |   ");
      Center_Text
        (Win, Row + 4, " | |___| |__| | |__| | | |  | | |__| | |\  |  | |   ");
      Center_Text
        (Win, Row + 5, " |______\_____|\_____| |_|  |_|\____/|_| \_|  |_|   ");

      Set_Character_Attributes (Win, Color => Color_Pair (1));
      Center_Text (Win, Row + 8, "Save the farm from the chicken chaos!");
      Center_Text (Win, Row + 10, "Press any key to START");

      Refresh (Win);
   end Show_Splash_Screen;

   procedure Hide_Cursor is
      Visibility : Cursor_Visibility := Invisible;
   begin
      Set_Cursor_Visibility (Visibility);
   end Hide_Cursor;

   procedure Show_Cursor is
      Visibility : Cursor_Visibility := Normal;
   begin
      Set_Cursor_Visibility (Visibility);
   end Show_Cursor;

   procedure Draw_Game (State : Game_State) is
      Win   : constant Window := Standard_Window;
      L     : Line_Count;
      C     : Column_Count;
      L_Off : Line_Position;
      C_Off : Column_Position;

      function Pad (Val : Integer; Width : Positive := 2) return String;

      function Pad (Val : Integer; Width : Positive := 2) return String is
         S : constant String :=
           Ada.Strings.Fixed.Trim (Val'Image, Ada.Strings.Both);
      begin
         if S'Length < Width then
            return [1 .. Width - S'Length => '0'] & S;
         else
            return S;
         end if;
      end Pad;

   begin
      Get_Size (Win, L, C);

      --  Game Board is 22 lines total height (20 board + 2 stats/padding)
      --  Board width is 70 cols
      L_Off := Line_Position (Integer (L) - 22) / 2;
      C_Off := Column_Position (Integer (C) - 70) / 2;

      if L_Off < 0 then
         L_Off := 0;
      end if;
      if C_Off < 0 then
         C_Off := 0;
      end if;

      --  Stats line
      Set_Character_Attributes
        (Win, Attr => (others => False), Color => Color_Pair (1));
      Move_Cursor (Win, L_Off + 21, C_Off);
      declare
         Stats_Str : String (1 .. 70) := (others => ' ');
         Info      : constant String  :=
           "Steps: " & Pad (State.Steps_Taken, 3) & "  Carried: " &
           Pad (State.Eggs_Carried, 1);
         Offset    : constant Integer := (70 - Info'Length) / 2;
      begin
         Stats_Str (Offset + 1 .. Offset + Info'Length) := Info;
         Add (Win, Stats_Str);
      end;

      --  Render board
      for R in 1 .. Screen_Height loop
         for Col in 1 .. Screen_Width loop
            declare
               Obj : constant Object_Type := Get_Object_At (State, R, Col);
            begin
               Move_Cursor
                 (Win, L_Off + Line_Position (R - 1),
                  C_Off + Column_Position (Col - 1));
               case Obj is
                  when Empty =>
                     Set_Character_Attributes
                       (Win, Attr => (others => False),
                        Color     => Color_Pair (1));
                     Add (Win, " ");
                  when Player =>
                     Set_Character_Attributes
                       (Win, Attr => (others => False),
                        Color     => Color_Pair (2));
                     Add (Win, "@");
                  when Chicken =>
                     if State.Victory_Timer > 0
                       and then (State.Victory_Timer mod 4) < 2
                     then
                        Set_Character_Attributes
                          (Win, Attr => (others => False),
                           Color     => Color_Pair (9));
                     else
                        Set_Character_Attributes
                          (Win, Attr => (others => False),
                           Color     => Color_Pair (3));
                     end if;
                     Add (Win, "C");
                  when Sitting_Chicken =>
                     if State.Victory_Timer > 0
                       and then (State.Victory_Timer mod 4) < 2
                     then
                        Set_Character_Attributes
                          (Win, Attr => (others => False),
                           Color     => Color_Pair (9));
                     else
                        Set_Character_Attributes
                          (Win, Attr => (others => False),
                           Color     => Color_Pair (3));
                     end if;
                     Add (Win, "S");
                  when Egg =>
                     Set_Character_Attributes
                       (Win, Attr => (others => False),
                        Color     => Color_Pair (4));
                     Add (Win, "o");
                  when Basket =>
                     Set_Character_Attributes
                       (Win, Attr => (others => False),
                        Color     => Color_Pair (5));
                     Add (Win, "U");
                  when Full_Basket =>
                     Set_Character_Attributes
                       (Win, Attr => (Bold_Character => True, others => False),
                        Color     => Color_Pair (5));
                     Add (Win, "O");
                  when Rotten_Egg =>
                     Set_Character_Attributes
                       (Win, Attr => (others => False),
                        Color     => Color_Pair (6));
                     Add (Win, "*");
                  when Wall =>
                     if (R = 1 or R = Screen_Height)
                       and then
                       (Col = 1 or Col = 2 or Col = Screen_Width - 1 or
                        Col = Screen_Width)
                     then
                        declare
                           Idx : Integer;
                        begin
                           if R = 1 then
                              Idx := (if Col <= 2 then 1 else 2);
                           else
                              Idx := (if Col <= 2 then 3 else 4);
                           end if;

                           Set_Character_Attributes
                             (Win, Color => Color_Pair (8));
                           declare
                              S : constant String :=
                                Pad
                                  (State.Required_Eggs - State.Baskets (Idx),
                                   2);
                           begin
                              if Col = 1 or Col = Screen_Width - 1 then
                                 Add (Win, S (1 .. 1));
                              else
                                 Add (Win, S (2 .. 2));
                              end if;
                           end;
                        end;
                     else
                        Set_Character_Attributes
                          (Win, Attr => (others => False),
                           Color     => Color_Pair (7));
                        if R = 1 or R = Screen_Height then
                           Add (Win, "-");
                        else
                           Add (Win, "|");
                        end if;
                     end if;
               end case;
            end;
         end loop;
      end loop;

      Refresh (Win);
   end Draw_Game;

   procedure Show_Game_Over (State : Game_State) is
      Win : constant Window := Standard_Window;
      L   : Line_Count;
      C   : Column_Count;
      Row : Line_Position;
   begin
      Get_Size (Win, L, C);
      Row := Line_Position (L) / 2;
      Erase (Win);
      Set_Character_Attributes (Win, Color => Color_Pair (6));
      Center_Text (Win, Row - 1, "G A M E   O V E R");
      Set_Character_Attributes (Win, Color => Color_Pair (1));
      Center_Text
        (Win, Row + 1,
         "A chicken caught you! Steps: " & State.Steps_Taken'Image);
      Center_Text (Win, Row + 3, "Press 'R' to Restart or 'Q' to Quit");
      Refresh (Win);
   end Show_Game_Over;

   procedure Show_Level_Complete (State : Game_State) is
      Win : constant Window := Standard_Window;
      L   : Line_Count;
      C   : Column_Count;
      Row : Line_Position;
   begin
      Get_Size (Win, L, C);
      Row := Line_Position (L) / 2;
      Erase (Win);
      Set_Character_Attributes (Win, Color => Color_Pair (4));
      Center_Text (Win, Row - 1, "C O N G R A T U L A T I O N S !");
      Set_Character_Attributes (Win, Color => Color_Pair (1));
      Center_Text
        (Win, Row + 1,
         "Level " & State.Level'Image & " finished in " &
         State.Steps_Taken'Image & " steps!");
      if State.Level < 10 then
         Center_Text (Win, Row + 3, "Press 'R' for Next Level or 'Q' to Quit");
      else
         Center_Text
           (Win, Row + 3, "Press 'R' to Restart from Level 1 or 'Q' to Quit");
      end if;
      Refresh (Win);
   end Show_Level_Complete;

   procedure Show_Level_Selection (Selected_Level : out Integer) is
      Win               : constant Window := Standard_Window;
      L                 : Line_Count;
      C                 : Column_Count;
      Row               : Line_Position;
      Key               : Key_Code;
      Current_Selection : Integer         := 1;
   begin
      Get_Size (Win, L, C);
      Row := Line_Position (Integer (L) / 2 - 4);
      if Row < 0 then
         Row := 0;
      end if;

      loop
         Erase (Win);

         Set_Character_Attributes (Win, Color => Color_Pair (4));
         Center_Text (Win, Row, "  S E L E C T   L E V E L  ");

         Set_Character_Attributes (Win, Color => Color_Pair (1));
         Center_Text (Win, Row + 2, "Choose a level from 1 to 10");

         --  Display current selection with highlight
         Set_Character_Attributes (Win, Color => Color_Pair (2));
         declare
            Level_Str : constant String := Current_Selection'Image;
            Text      : constant String := "> Level " & Level_Str & " <";
         begin
            Center_Text (Win, Row + 4, Text);
         end;

         Set_Character_Attributes (Win, Color => Color_Pair (1));
         Center_Text
           (Win, Row + 6,
            "UP/DOWN - select   ENTER/SPACE - confirm   Q - quit");

         Refresh (Win);

         Key := Get_Keystroke (Win);
          case Key is
             when Key_Cursor_Up =>
                if Current_Selection > 1 then
                   Current_Selection := Current_Selection - 1;
                end if;
             when Key_Cursor_Down =>
                if Current_Selection < 10 then
                   Current_Selection := Current_Selection + 1;
                end if;
             when Key_Resize =>
                null;
             when Character'Pos (' ') =>
                Selected_Level := Current_Selection;
                exit;
             when Character'Pos (ASCII.LF) | Character'Pos (ASCII.CR) =>
                Selected_Level := Current_Selection;
                exit;
             when Character'Pos ('q') | Character'Pos ('Q') =>
                Selected_Level := 0;
                exit;
             when others =>
                null;
          end case;
      end loop;

      Erase (Win);
      Refresh (Win);
   end Show_Level_Selection;

end Great_Egg_Hunt.Renderer;
