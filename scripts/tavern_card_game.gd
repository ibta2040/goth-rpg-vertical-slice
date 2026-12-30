extends Node
## Tavern card game: high card plus one pair.

const OPPONENTS: Array = [
	{"name": "Rook", "bet": 5},
	{"name": "Mara", "bet": 10},
	{"name": "Vane", "bet": 20},
]

var rng_seed: int = 1

func hand_score(hand: Array) -> Array:
	var ranks: Array = []
	for c in hand:
		ranks.append(int(c))
	ranks.sort()
	var high: int = 0
	var pair_rank: int = 0
	for r in ranks:
		if r > high:
			high = r
	var counts: Dictionary = {}
	for r in ranks:
		counts[r] = int(counts.get(r, 0)) + 1
	for r in counts.keys():
		if int(counts[r]) >= 2 and int(r) > pair_rank:
			pair_rank = int(r)
	if pair_rank > 0:
		return [1, pair_rank, high]
	return [0, 0, high]

func winner(hand_a: Array, hand_b: Array) -> int:
	var sa: Array = hand_score(hand_a)
	var sb: Array = hand_score(hand_b)
	if sa > sb:
		return 1
	if sa < sb:
		return -1
	return 0

func opponent_count() -> int:
	return OPPONENTS.size()

func opponent_bet(index: int) -> int:
	if index < 0 or index >= OPPONENTS.size():
		return 0
	return int(OPPONENTS[index].get("bet", 0))

func deal_hand(seed: int) -> Array:
	var r: Array = []
	var s: int = seed
	for i in range(5):
		s = (s * 1103515245 + 12345) & 0x7fffffff
		r.append(2 + (s % 13))
	return r

func play_round(opponent_index: int, player_hand: Array, npc_hand: Array) -> Dictionary:
	var bet: int = opponent_bet(opponent_index)
	var w: int = winner(player_hand, npc_hand)
	var delta: int = 0
	if w == 1:
		delta = bet
	elif w == -1:
		delta = -bet
	GameManager.coin += delta
	var result: String = "tie"
	if w == 1:
		result = "win"
	elif w == -1:
		result = "loss"
	if w == 1 and StatsScreen:
		StatsScreen.record_card_win()
	return {"winner": w, "result": result, "gold_delta": delta, "bet": bet}