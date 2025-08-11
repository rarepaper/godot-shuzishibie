## 矩阵数据存储为二维数组
extends RefCounted
class_name 矩阵
var 数据: Array = []
var 行数:int
var 列数:int
## 构造函数
func _init(_行数: int, _列数: int, 初始值: float = 0.0,随机:float=0.0) -> void:
	行数=_行数
	列数=_列数
	数据.resize(_行数)
	for i in _行数:
		数据[i] = []
		数据[i].resize(_列数)
		for j in _列数:
			数据[i][j] = randfn(初始值,随机)

## 设置元素值
func 设置元素(行: int, 列: int, 值: float) -> void:
	if 行 >= 0 and 行 < 行数 and 列 >= 0 and 列 < 列数:
		数据[行][列] = 值
	else:
		push_error("矩阵索引越界!")

## 获取元素值
func 获取元素(行: int, 列: int) -> float:
	if 行 >= 0 and 行 < 行数 and 列 >= 0 and 列 < 列数:
		return 数据[行][列]
	push_error("矩阵索引越界!")
	return 0.0

## 矩阵加法
func 加(right: 矩阵) -> 矩阵:
	if 行数 != right.行数 or 列数 != right.列数:
		push_error("矩阵尺寸不匹配，无法相加!")
		return null

	var 结果 = 矩阵.new(行数, 列数)
	for i in 行数:
		for j in 列数:
			结果.数据[i][j] = 数据[i][j] + right.数据[i][j]
	return 结果

## 乘法运算符重载 (*)
func 乘(right) -> 矩阵:
	# 矩阵乘矩阵
	if right is 矩阵:
		if 列数 != right.行数:
			push_error(行数,'*',列数,'与',right.行数,'*',right.列数,'\n',"矩阵尺寸不匹配，无法相减!")
			return null
		
		var 结果 = 矩阵.new(行数, right.列数)
		for i in 行数:
			for j in right.列数:
				var 和 = 0.0
				for k in 列数:
					和 += 数据[i][k] * right.数据[k][j]
				结果.数据[i][j] = 和
		return 结果
	# 矩阵乘标量
	elif right is float or right is int:
		var 结果 = 矩阵.new(行数, 列数)
		for i in 行数:
			for j in 列数:
				结果.数据[i][j] = 数据[i][j] * right
		return 结果
	else:
		push_error("不支持的乘法操作数类型!")
		return null

func 减(right: 矩阵) -> 矩阵:
	if 行数 != right.行数 or 列数 != right.列数:
		push_error(行数,'*',列数,'与',right.行数,'*',right.列数,'\n',"矩阵尺寸不匹配，无法相减!")
		return null
	
	var 结果 = 矩阵.new(行数, 列数)
	for i in 行数:
		for j in 列数:
			结果.数据[i][j] = 数据[i][j] - right.数据[i][j]
	return 结果

	


func 随机化(幅度:float):
	var 结果 = 矩阵.new(行数, 列数)
	for i in range(行数):
		for j in range(列数):
			var 随机值=获取元素(i,j)+(randf()-0.5)*2*幅度
			结果.设置元素(i,j,随机值)
	return 结果


## 转换为字符串便于调试
func _to_string() -> String:
	var 字符串 = "矩阵(\n"
	for 行 in 数据:
		字符串 += "  " + str(行) + "\n"
	字符串 += ")"
	return 字符串


func 标量乘法(系数: float) -> 矩阵:
	var 结果 = 矩阵.new(行数, 列数)
	for i in 行数:
		for j in 列数:
			结果.设置元素(i, j, 获取元素(i, j) * 系数)
	return 结果
func 转置() -> 矩阵:
	var 结果 = 矩阵.new(列数, 行数)
	for i in 行数:
		for j in 列数:
			结果.设置元素(j, i, 获取元素(i, j))
	return 结果

static func 从数组创建(数组: Array) -> 矩阵:
	if 数组.is_empty() or not 数组[0] is Array:
		push_error("无效的二维数组!")
		return null
	var _行数 = 数组.size()
	var _列数 = 数组[0].size()
	var 结果 = 矩阵.new(_行数, _列数)

	for i in _行数:
		if 数组[i].size() != _列数:
			push_error("不规则矩阵!")
			return null
		for j in _列数:
			结果.设置元素(i, j, 数组[i][j])
	return 结果


func 逐元素乘法(right: 矩阵) -> 矩阵:
	if 行数 != right.行数 or 列数 != right.列数:
		push_error("矩阵尺寸不匹配，无法相乘!")
		return null
	var 结果 = 矩阵.new(行数, 列数)
	for i in 行数:
		for j in 列数:
			结果.数据[i][j] = 数据[i][j] * right.数据[i][j]
	return 结果
	
