with Great_Egg_Hunt.Game;             use Great_Egg_Hunt.Game;
with Terminal_Interface.Curses; use Terminal_Interface.Curses;

package Great_Egg_Hunt.Renderer is

   procedure Initialize_Colors;

   procedure Show_Splash_Screen;
   procedure Show_Level_Selection (Selected_Level : out Integer);

   procedure Show_Game_Over (State : Game_State);

   procedure Show_Level_Complete (State : Game_State);

   procedure Hide_Cursor;

   procedure Show_Cursor;

   procedure Draw_Game (State : Game_State);

   procedure Center_Text (Win : Window; Row : Line_Position; Text : String);

end Great_Egg_Hunt.Renderer;
