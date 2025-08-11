extends Resource
class_name 神经元
var 权重: 矩阵
var 偏置: 矩阵
var 当前激活函数: 激活函数类型 = 激活函数类型.SIGMOID  # 默认使用Sigmoid

## 激活函数枚举定义,SIGMOID=0,SOFTMAX=4
enum 激活函数类型 {
	SIGMOID,  # 值为0
	RELU,     # 值为1
	LEAKY_RELU, # 值为2
	TANH,      # 值为3
	SOFTMAX     # 
}

var 输入长度: int
var 输出长度: int



## 初始化神经网络
func _init(_输入长度: int,  _输出长度: int, _激活函数:激活函数类型=激活函数类型.SIGMOID):
	输入长度=_输入长度
	输出长度=_输出长度
	当前激活函数 = _激活函数
	权重=矩阵.new(_输出长度,输入长度,0,1)
	偏置=矩阵.new(_输出长度,1,0,0.1)

## 根据当前激活函数设置进行运算
func 运算(右乘列阵: 矩阵) -> 矩阵:
	var 线性结果 = 权重.乘(右乘列阵).加(偏置)
	match 当前激活函数:
		激活函数类型.SIGMOID:
			return sigmoid(线性结果)
		激活函数类型.RELU:
			return relu(线性结果)
		激活函数类型.LEAKY_RELU:
			return leaky_relu(线性结果)
		激活函数类型.TANH:
			return tanh激活(线性结果)
		激活函数类型.SOFTMAX:
			return softmax(线性结果)
		_:
			return sigmoid(线性结果)


## 各种激活函数实现
static func sigmoid(阵: 矩阵) -> 矩阵:
	var 结果 = 矩阵.new(阵.行数, 阵.列数)
	for x in 阵.行数:
		for y in 阵.列数:
			结果.设置元素(x, y, 1.0 / (1.0 + exp(-阵.获取元素(x, y))))
	return 结果

static func relu(阵: 矩阵) -> 矩阵:
	var 结果 = 矩阵.new(阵.行数, 阵.列数)
	for x in 阵.行数:
		for y in 阵.列数:
			结果.设置元素(x, y, max(0.0, 阵.获取元素(x, y)))
	return 结果

static func leaky_relu(阵: 矩阵, alpha: float = 0.01) -> 矩阵:
	var 结果 = 矩阵.new(阵.行数, 阵.列数)
	for x in 阵.行数:
		for y in 阵.列数:
			var val = 阵.获取元素(x, y)
			结果.设置元素(x, y, val if val > 0.0 else alpha * val)
	return 结果

static func tanh激活(阵: 矩阵) -> 矩阵:
	var 结果 = 矩阵.new(阵.行数, 阵.列数)
	for x in 阵.行数:
		for y in 阵.列数:
			结果.设置元素(x, y, tanh(阵.获取元素(x, y)))
	return 结果

static func softmax(阵: 矩阵) -> 矩阵:
	var 结果 = 矩阵.new(阵.行数, 阵.列数)
	
	# 计算指数并求和（数值稳定版）
	var max_val = 阵.获取元素(0, 0)
	for x in 阵.行数:
		for y in 阵.列数:
			max_val = max(max_val, 阵.获取元素(x, y))
	
	var exp_sum = 0.0
	var exp_values = []
	for x in 阵.行数:
		for y in 阵.列数:
			var exp_val = exp(阵.获取元素(x, y) - max_val)  # 减去最大值提高数值稳定性
			exp_values.append(exp_val)
			exp_sum += exp_val
	
	# 计算softmax概率
	var index = 0
	for x in 阵.行数:
		for y in 阵.列数:
			结果.设置元素(x, y, exp_values[index] / exp_sum)
			index += 1
	
	return 结果


##导数
static func 激活函数导数(阵: 矩阵, 激活类型: 激活函数类型) -> 矩阵:
	match 激活类型:
		激活函数类型.SIGMOID:
			var E = 矩阵.new(阵.行数, 阵.列数, 1)
			return 阵.逐元素乘法(E.减(阵))
		
		激活函数类型.RELU:
			var 结果 = 矩阵.new(阵.行数, 阵.列数)
			for x in 阵.行数:
				for y in 阵.列数:
					var val = 1.0 if 阵.获取元素(x, y) > 0.0 else 0.0
					结果.设置元素(x, y, val)
			return 结果
			
		激活函数类型.LEAKY_RELU:
			var 结果 = 矩阵.new(阵.行数, 阵.列数)
			for x in 阵.行数:
				for y in 阵.列数:
					var val = 1.0 if 阵.获取元素(x, y) > 0.0 else 0.01
					结果.设置元素(x, y, val)
			return 结果
			
		激活函数类型.TANH:
			var 结果 = 矩阵.new(阵.行数, 阵.列数)
			for x in 阵.行数:
				for y in 阵.列数:
					var val = 阵.获取元素(x, y)
					结果.设置元素(x, y, 1.0 - val * val)
			return 结果
			
		激活函数类型.SOFTMAX:
			# Softmax的梯度需要特殊处理，通常与交叉熵一起计算
			return 矩阵.new(阵.行数, 阵.列数, 1.0)  # 占位符，实际使用时需要结合损失函数
			
		_:
			return 矩阵.new(阵.行数, 阵.列数, 1.0)  # 默认返回全1矩阵
