# Escapa

A mini-game for the Los Últimos Jinetes Godot workshop: a little character
trapped in a square, seen from above. Pick up apples; each apple scores a
point and spawns an enemy that patrols horizontally or vertically. If it
touches you, you die.

- Move: arrow keys or WASD (diagonals too)
- Restart after dying: R

A Godot 4.x project with no external assets: big outlined coloured
polygons, and two generated sound effects (`recoger.wav`, `muerte.wav`).
The collision shapes are deliberately smaller than the drawings: grazing
an enemy does not kill you, it has to actually touch you.

Want your own sprites (say, from a role-playing game you like, with
permission, or drawn by you)? `player.tscn` and `enemy.tscn` each have a
hidden `Sprite` node: give it a texture, make it visible, hide the
`Drawing` node and scale to taste. The collision shape stays untouched.
Open it with the Godot editor and press Play.

Structure, designed to be taught over three sessions:

- `player.gd` — moving and staying inside the square (session 1)
- `apple.gd` — signals and placing itself at random (session 2)
- `enemy.gd` — patrolling and bouncing (session 2)
- `main.gd` — score, enemy spawning, death and restart (sessions 2 and 3)

`code-snippets.md` has the chunks of code worth writing live in class,
session by session, with what to say about each one.
