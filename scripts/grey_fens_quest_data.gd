extends RefCounted
## Piece 44 Grey Fens quest definitions and The Mire Pact outcomes.

const JOURNAL_ACT: String = "Act 3: The Wilds"
const QUESTS: Dictionary = {
	"fens_path_patrol": {
		"name": "Fen Path Patrol", "type": "main",
		"start": "Take the Glass Harbour ferry or the Rivercamp leech path",
		"steps": ["Enter the Grey Fens", "Open the fen gate with a fen token", "Reach the ferry landing"],
		"reward": {"coin": 35, "item": "fen_charm"},
	},
	"reed_maze_riddle": {
		"name": "Reed Maze Riddle", "type": "main",
		"start": "Follow the reeds into the reed maze",
		"steps": ["Search the reed maze", "Find the sunken shrine", "Return to the ferry landing"],
		"reward": {"coin": 40, "item": "reed_charm"},
	},
	"the_mire_pact": {
		"name": "The Mire Pact", "type": "main",
		"start": "Hear the Fen Witch in witch hollow",
		"steps": ["Meet the Fen Witch in witch hollow", "Choose to spare or break her hex", "Face the Mire Sovereign"],
		"reward": {"coin": 55, "item": "mire_pact_seal"},
		"requires_choice": true,
	},
	"the_mire_sovereign": {
		"name": "The Mire Sovereign", "type": "main",
		"start": "The mire throne waits beyond the bog heart",
		"steps": ["Reach the mire throne", "Enter the MireThroneArena", "Defeat The Mire Sovereign"],
		"reward": {"coin": 80, "item": "mire_crown"},
	},
	"fen_guides_errand": {
		"name": "Fen Guide's Errand", "type": "side",
		"start": "Find the Fen Guide at the mud hut village",
		"steps": ["Meet the Fen Guide", "Gather reeds in the reed maze", "Return to the Fen Guide"],
		"reward": {"coin": 20, "item": "reed_bundle"},
	},
	"lost_ferry_cargo": {
		"name": "Lost Ferry Cargo", "type": "side",
		"start": "Search the old sluice for the ferry cargo",
		"steps": ["Search the old sluice", "Recover cargo at the ferry landing", "Return to Glass Harbour"],
		"reward": {"coin": 25, "item": "fen_token"},
	},
	"bog_hearts_remedy": {
		"name": "Bog Heart Remedy", "type": "side",
		"start": "Collect bog hearts in the bog heart",
		"steps": ["Visit the bog heart", "Defeat a Bog Skulker", "Bring the heart to the Fen Guide"],
		"reward": {"coin": 30, "item": "bog_heart_tonic"},
	},
}
const OUTCOMES: Dictionary = {
	"the_mire_pact": {
		"spare_fen_witch": {
			"line": "You spare the Fen Witch; she whispers the reeds into a safer path.",
			"later": "Later, in the mire throne, the Fen Witch's sigil glows and the reeds part for you.",
			"reward": {"coin": 60, "item": "witch_sigil"},
		},
		"break_the_hex": {
			"line": "You break the Fen Witch's hex; the reeds fall silent and the mire opens.",
			"later": "Later, in the mire throne, the broken hex leaves the reeds still and the path bare.",
			"reward": {"coin": 70, "item": "broken_hex"},
		},
	},
}
