extends Node

@export var 图:Sprite2D
@export var 学习率:float=0.05

var 图一维矩:矩阵
var 当前网络:神经网络
var 梯度网络:神经网络
var 输出结果:矩阵
var 真实结果:矩阵

func get_图一维矩():
	var size:Vector2i=图.canvas_image.get_size()
	图一维矩=矩阵.new(size.x*size.y,1)
	for x in size.x:
		for y in size.y:
			var m_color=1.0-图.canvas_image.get_pixel(x, y).r
			图一维矩.设置元素(x*size.y+y,0,m_color)

func init_层():
	当前网络=神经网络.new([图一维矩.行数,16,16,10],
						[神经元.激活函数类型.SIGMOID,神经元.激活函数类型.SIGMOID,4])
	梯度网络=神经网络.new([图一维矩.行数,16,16,10])

func 概率输出():
	var size=输出结果.行数
	var 输出数组=[]
	for i in range(size):
		输出数组.append(输出结果.获取元素(i,0))
	return select_index_by_probability(输出数组)

# 根据概率数组随机选择索引
func select_index_by_probability(prob_array: Array) -> int:
	var r = randf()  # 生成0-1之间的随机数
	var cumulative = 0.0
	for i in range(prob_array.size()):
		cumulative += prob_array[i]
		if r <= cumulative:
			return i
	# 如果由于浮点精度问题没有返回，返回最后一个索引
	return prob_array.size() - 1

func 损失函数_交叉熵():
	var entropy=0
	for i in range(输出结果.行数):
		entropy+=真实结果.获取元素(i,0)*log(输出结果.获取元素(i,0))+(1-真实结果.获取元素(i,0))*log(1-输出结果.获取元素(i,0))
	return entropy

func 反向传播():
	var 上一层梯度=null
	var 网络层数 = 当前网络.神经元组.size()
	
	for i in range(网络层数 - 1, -1, -1):
		var 激活类型 = 当前网络.类型组[i]
		# 获取当前层的输入和输出
		var 层输入 = 当前网络.中间层输出[i - 1] if i > 0 else 图一维矩
		var 层输出 = 当前网络.中间层输出[i] if i < 网络层数 - 1 else 输出结果
		# 计算当前层的梯度
		var 当前层梯度
		if 上一层梯度 == null:
			# 输出层梯度 (假设使用交叉熵+Softmax)
			当前层梯度 = 输出结果.减(真实结果)
		else:
			# 隐藏层梯度
			var 权重梯度 = 当前网络.神经元组[i + 1].权重.转置().乘(上一层梯度)
			当前层梯度 = 权重梯度.逐元素乘法(神经元.激活函数导数(层输出, 激活类型))
		# 计算并存储权重和偏置的梯度
		梯度网络.神经元组[i].偏置 = 当前层梯度
		梯度网络.神经元组[i].权重 = 当前层梯度.乘(层输入.转置())
		上一层梯度 = 当前层梯度
	当前网络.更新参数(梯度网络,学习率)
