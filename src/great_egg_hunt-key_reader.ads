with Great_Egg_Hunt.Input;
with Terminal_Interface.Curses; use Terminal_Interface.Curses;

package Great_Egg_Hunt.Key_Reader is

   function Read_Key (Win : Window) return Input.Key_Event;

end Great_Egg_Hunt.Key_Reader;
