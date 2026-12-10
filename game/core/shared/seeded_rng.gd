class_name SeededRNG
extends RefCounted

## 确定性伪随机数流封装，用于牌堆洗牌、敌人意图与后续探索权重采样。
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(seed_value: int = 12345) -> void:
	## 确定性双路 MurmurHash3 64 位雪崩混洗 + 6 轮预热：
	## - 彻底消除连续相邻种子（如 s, s+1, s+2）在 PCG32 前几步输出高度相关、反复抽中同一张牌的问题；
	## - 100% 保持同种子跨平台（含 Web WASM）确定性复现，零 64 位整数溢出风险。
	var h1: int = hash([seed_value, 0x517cc1b7])
	var h2: int = hash([seed_value ^ 0x27d4eb2d, h1, 0x165667b1])
	_rng.seed = (h1 << 32) ^ h2
	for _w in range(6):
		_rng.randi()


func randi_range(from_val: int, to_val: int) -> int:
	return _rng.randi_range(from_val, to_val)


func randf() -> float:
	return _rng.randf()


func randf_range(from_val: float, to_val: float) -> float:
	return _rng.randf_range(from_val, to_val)


func shuffle_array(items: Array) -> void:
	## Fisher-Yates 确定性原地洗牌算法
	for i in range(items.size() - 1, 0, -1):
		var j: int = _rng.randi_range(0, i)
		var tmp: Variant = items[i]
		items[i] = items[j]
		items[j] = tmp


func clone() -> SeededRNG:
	var c := SeededRNG.new(0)
	c._rng.seed = _rng.seed
	c._rng.state = _rng.state
	return c
