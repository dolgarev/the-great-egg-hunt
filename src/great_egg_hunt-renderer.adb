with Great_Egg_Hunt.Entities; use Great_Egg_Hunt.Entities;
with Great_Egg_Hunt.Formatting;
with Great_Egg_Hunt.Input;
with Great_Egg_Hunt.Key_Reader;
with Great_Egg_Hunt.Menu;
with Great_Egg_Hunt.Settings; use Great_Egg_Hunt.Settings;

package body Great_Egg_Hunt.Renderer is

   Colors_Initialized : Boolean := False;

   Stats_Color      : constant Color_Pair := Color_Pair (1);
   Player_Color     : constant Color_Pair := Color_Pair (2);
   Chicken_Color    : constant Color_Pair := Color_Pair (3);
   Egg_Color        : constant Color_Pair := Color_Pair (4);
   Basket_Color     : constant Color_Pair := Color_Pair (5);
   Rotten_Egg_Color : constant Color_Pair := Color_Pair (6);
   Wall_Color       : constant Color_Pair := Color_Pair (7);
   Countdown_Color  : constant Color_Pair := Color_Pair (8);
   Blink_Color      : constant Color_Pair := Color_Pair (9);

   procedure Apply_Color
     (Win : Window; Color : Color_Pair; Bold : Boolean := False)
   is
      Effective_Color : constant Color_Pair :=
        (if Colors_Initialized then Color else Color_Pair'First);
   begin
      if Bold then
         Set_Character_Attributes
           (Win,
            Attr  => (Bold_Character => True, others => False),
            Color => Effective_Color);
      else
         Set_Character_Attributes
           (Win, Attr => (others => False), Color => Effective_Color);
      end if;
   end Apply_Color;

   procedure Draw_Text_Clipped
     (Win       : Window;
      Row       : Line_Position;
      Start_Col : Integer;
      Text      : String)
   is
      L     : Line_Count;
      C     : Column_Count;
      Clip  : Formatting.Text_Clip;
   begin
      if Text'Length = 0 then
         return;
      end if;

      Get_Size (Win, L, C);
      Clip :=
        Formatting.Clip_Text
          (Integer (L), Integer (C), Integer (Row), Start_Col, Text'Length);
      if not Clip.Visible then
         return;
      end if;

      declare
         First_Index : constant Positive :=
           Text'First + Integer (Clip.First_Char);
         Last_Index : constant Positive :=
           Text'First + Integer (Clip.Last_Char);
      begin
         Move_Cursor (Win, Row, Column_Position (Clip.Col));
         Add (Win, Text (First_Index .. Last_Index));
      end;
   end Draw_Text_Clipped;

   procedure Center_Text (Win : Window; Row : Line_Position; Text : String) is
      L : Line_Count;
      C : Column_Count;
      Col : Integer;
   begin
      Get_Size (Win, L, C);
      Col := Formatting.Center_Column (Integer (C), Text'Length);
      Draw_Text_Clipped (Win, Row, Col, Text);
   end Center_Text;

   procedure Initialize_Colors is
   begin
      Colors_Initialized := False;
      if not Has_Colors then
         return;
      end if;

      begin
         Start_Color;
         Init_Pair (Stats_Color, White, Black);      -- stats
         Init_Pair (Player_Color, Cyan, Black);      -- player
         Init_Pair (Chicken_Color, Yellow, Black);   -- chicken
         Init_Pair (Egg_Color, White, Black);        -- egg
         Init_Pair (Basket_Color, Magenta, Black);   -- basket
         Init_Pair (Rotten_Egg_Color, Green, Black); -- rotten egg
         Init_Pair (Wall_Color, Blue, Black);        -- walls
         Init_Pair (Countdown_Color, White, Blue);   -- corner countdown
         Init_Pair (Blink_Color, Yellow, Cyan);      -- blinking chicken
         Colors_Initialized := True;
      exception
         when others =>
            Colors_Initialized := False;
      end;
   end Initialize_Colors;

   procedure Draw_Result_Screen
     (Win         : Window;
      Row         : Line_Position;
      Title       : String;
      Title_Color : Color_Pair;
      Detail      : String;
      Prompt      : String)
   is
   begin
      Apply_Color (Win, Title_Color);
      Center_Text (Win, Row - 1, Title);
      Apply_Color (Win, Stats_Color);
      Center_Text (Win, Row + 1, Detail);
      Center_Text (Win, Row + 3, Prompt);
      Refresh (Win);
   end Draw_Result_Screen;

   procedure Show_Splash_Screen is
      Win : constant Window := Standard_Window;
      L   : Line_Count;
      C   : Column_Count;
      Row : Line_Position;
   begin
      Get_Size (Win, L, C);
      Row := Line_Position (L) / 2 - 3;
      Erase (Win);

      Apply_Color (Win, Egg_Color);
      Center_Text (Win, Row - 3, "T H E   G R E A T");

      Apply_Color (Win, Chicken_Color);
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

      Apply_Color (Win, Stats_Color);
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

   procedure Show_Game_Over (State : Game_State) is
      Win : constant Window := Standard_Window;
      L   : Line_Count;
      C   : Column_Count;
      Row : Line_Position;
   begin
      Get_Size (Win, L, C);
      Row := Line_Position (L) / 2;
      Erase (Win);
      Draw_Result_Screen
        (Win, Row,
         "G A M E   O V E R",
         Rotten_Egg_Color,
         "A chicken caught you! Steps: " & State.Steps_Taken'Image,
         "Press 'R' to Restart or 'Q' to Quit");
   end Show_Game_Over;

   procedure Show_Level_Complete (State : Game_State) is
      Win    : constant Window := Standard_Window;
      L      : Line_Count;
      C      : Column_Count;
      Row    : Line_Position;
      Prompt : constant String :=
        (if State.Level < Max_Levels
         then "Press 'R' for Next Level or 'Q' to Quit"
         else "Press 'R' to Restart from Level 1 or 'Q' to Quit");
   begin
      Get_Size (Win, L, C);
      Row := Line_Position (L) / 2;
      Erase (Win);
      Draw_Result_Screen
        (Win, Row,
         "C O N G R A T U L A T I O N S !",
         Egg_Color,
         "Level " & State.Level'Image & " finished in " &
           State.Steps_Taken'Image & " steps!",
         Prompt);
   end Show_Level_Complete;

   procedure Draw_Corner_Countdown
     (Win : Window; State : Game_State; Col : Col_Type; Idx : Natural)
   is
      S : constant String :=
        Formatting.Pad (State.Required_Eggs - State.Baskets (Idx), 2);
   begin
      Apply_Color (Win, Countdown_Color);
      if Col = 1 or Col = Screen_Width - 1 then
         Add (Win, S (1 .. 1));
      else
         Add (Win, S (2 .. 2));
      end if;
   end Draw_Corner_Countdown;

   procedure Draw_Wall
     (Win : Window; State : Game_State; Row : Row_Type; Col : Col_Type)
   is
      Idx : constant Natural := Basket_Corner_Index (Row, Col);
   begin
      if Idx /= 0 then
         Draw_Corner_Countdown (Win, State, Col, Idx);
      else
         Apply_Color (Win, Wall_Color);
         if Row = 1 or Row = Screen_Height then
            Add (Win, "-");
         else
            Add (Win, "|");
         end if;
      end if;
   end Draw_Wall;

   procedure Draw_Chicken
     (Win : Window; State : Game_State; Symbol : String)
   is
   begin
      if Formatting.Is_Blinking (State.Victory_Timer) then
         Apply_Color (Win, Blink_Color);
      else
         Apply_Color (Win, Chicken_Color);
      end if;
      Add (Win, Symbol);
   end Draw_Chicken;

   procedure Draw_Object
     (Win   : Window;
      State : Game_State;
      Obj   : Object_Type;
      Row   : Row_Type;
      Col   : Col_Type)
   is
   begin
      case Obj is
         when Empty =>
            Apply_Color (Win, Stats_Color);
            Add (Win, " ");
         when Player =>
            Apply_Color (Win, Player_Color);
            Add (Win, "@");
         when Chicken =>
            Draw_Chicken (Win, State, "C");
         when Sitting_Chicken =>
            Draw_Chicken (Win, State, "S");
         when Egg =>
            Apply_Color (Win, Egg_Color);
            Add (Win, "o");
         when Basket =>
            Apply_Color (Win, Basket_Color);
            Add (Win, "U");
         when Full_Basket =>
            Apply_Color (Win, Basket_Color, Bold => True);
            Add (Win, "O");
         when Rotten_Egg =>
            Apply_Color (Win, Rotten_Egg_Color);
            Add (Win, "*");
         when Wall =>
            Draw_Wall (Win, State, Row, Col);
      end case;
   end Draw_Object;

   procedure Draw_Cell
     (Win   : Window;
      State : Game_State;
      Row   : Row_Type;
      Col   : Col_Type;
      L_Off : Line_Position;
      C_Off : Column_Position;
      L     : Line_Count;
      C     : Column_Count)
   is
      Obj     : constant Object_Type := Get_Object_At (State, Row, Col);
      Abs_Row : constant Integer := Integer (L_Off) + Integer (Row) - 1;
      Abs_Col : constant Integer := Integer (C_Off) + Integer (Col) - 1;
   begin
      if Formatting.Cell_Visible
        (Integer (L), Integer (C), Abs_Row, Abs_Col)
      then
         Move_Cursor
           (Win, Line_Position (Abs_Row), Column_Position (Abs_Col));
         Draw_Object (Win, State, Obj, Row, Col);
      end if;
   end Draw_Cell;

   procedure Draw_Board
     (Win   : Window;
      State : Game_State;
      L_Off : Line_Position;
      C_Off : Column_Position;
      L     : Line_Count;
      C     : Column_Count)
   is
   begin
      for R in 1 .. Screen_Height loop
         for Col in 1 .. Screen_Width loop
            Draw_Cell (Win, State, R, Col, L_Off, C_Off, L, C);
         end loop;
      end loop;
   end Draw_Board;

   procedure Draw_Stats
     (Win   : Window;
      State : Game_State;
      L_Off : Line_Position;
      C_Off : Column_Position)
   is
   begin
      Apply_Color (Win, Stats_Color);
      Draw_Text_Clipped
        (Win,
         L_Off + Line_Position (Integer (Screen_Height) + 1),
         Integer (C_Off),
         Formatting.Stats_Line (State.Steps_Taken, State.Eggs_Carried));
   end Draw_Stats;

   procedure Draw_Game (State : Game_State) is
      Win : constant Window := Standard_Window;
      L   : Line_Count;
      C   : Column_Count;
   begin
      Get_Size (Win, L, C);
      declare
         Layout : constant Formatting.Board_Layout :=
           Formatting.Board_Layout_For (Integer (L), Integer (C));
         L_Off  : constant Line_Position :=
           Line_Position (Layout.Line_Offset);
         C_Off  : constant Column_Position :=
           Column_Position (Layout.Col_Offset);
      begin
         Draw_Stats (Win, State, L_Off, C_Off);
         Draw_Board (Win, State, L_Off, C_Off, L, C);
      end;
      Refresh (Win);
   end Draw_Game;

   procedure Draw_Level_Selection
     (Win : Window; Row : Line_Position; Selection : Integer)
   is
      Level_Str : constant String := Selection'Image;
   begin
      Apply_Color (Win, Egg_Color);
      Center_Text (Win, Row, "  S E L E C T   L E V E L  ");

      Apply_Color (Win, Stats_Color);
      Center_Text
        (Win, Row + 2,
         "Choose a level from 1 to " & Formatting.Trim_Image (Max_Levels));

      Apply_Color (Win, Player_Color);
      Center_Text (Win, Row + 4, "> Level " & Level_Str & " <");

      Apply_Color (Win, Stats_Color);
      Center_Text
        (Win, Row + 6,
         "UP/DOWN - select   ENTER/SPACE - confirm   Q - quit");
   end Draw_Level_Selection;

   procedure Show_Level_Selection (Selected_Level : out Integer) is
      Win               : constant Window := Standard_Window;
      L                 : Line_Count;
      C                 : Column_Count;
      Row               : Line_Position;
      Current_Selection : Integer := 1;
      Event             : Input.Key_Event;
      Action            : Input.Menu_Action;
      Outcome           : Menu.Selection_Outcome;
   begin
      Get_Size (Win, L, C);
      Row := Line_Position (Integer (L) / 2 - 4);
      if Row < 0 then
         Row := 0;
      end if;

      loop
         Erase (Win);
         Draw_Level_Selection (Win, Row, Current_Selection);
         Refresh (Win);

         Event := Key_Reader.Read_Key (Win);
         Action := Input.Map_Menu_Action (Event);
         Menu.Apply_Menu_Action (Current_Selection, Action, Outcome);

         case Outcome is
            when Menu.Still_Selecting =>
               null;
            when Menu.Confirmed =>
               Selected_Level := Current_Selection;
               exit;
            when Menu.Cancelled =>
               Selected_Level := 0;
               exit;
         end case;
      end loop;

      Erase (Win);
      Refresh (Win);
   end Show_Level_Selection;

end Great_Egg_Hunt.Renderer;
