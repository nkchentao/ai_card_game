class_name SeededRNG
extends RefCounted

## 确定性伪随机数流封装，用于牌堆洗牌、敌人意图与后续探索权重采样。
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init(seed_value: int = 12345) -> void:
	_rng.seed = seed_value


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
