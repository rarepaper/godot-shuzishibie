extends Resource
class_name 神经网络
@export var 神经元组:Array[神经元]
@export var 类型组:Array[神经元.激活函数类型]=[]
@export var 形状:Array

var 中间层输出:Array[矩阵]

##形状长度-1==类型组长度
func _init(_形状:Array,_类型组:Array=[]):
	形状=_形状
	if _类型组:
		类型组.append_array(_类型组)
	else :
		for i in 形状.size()-2:
			类型组.append(0)
		类型组.append(4)
	if 形状.size()-1!=类型组.size():
		push_error("神经元组与类型组长度不匹配")
	for i in 形状.size()-1:
		神经元组.append(神经元.new(形状[i],形状[i+1],类型组[i]))

static func from_资源(路径: String="res://保存/sigmoid.res"):
	var 资源:NeuralNetworkResource=load(路径)
	if !资源 is NeuralNetworkResource:
		push_error("加载失败: 资源类型不匹配")
		return false
	var 资源形状=[]
	资源形状.append(资源.权重[0][0].size())
	for i in 资源.权重:
		资源形状.append(i.size())
	#if 资源形状!=形状:
	#	push_warning(资源形状,形状,'形状发生改变')
	var 新神经网络:神经网络=神经网络.new(资源形状)
	var 层数=0
	for i in 新神经网络.神经元组:
		i.权重=矩阵.从数组创建(资源.权重[层数])
		i.偏置=矩阵.从数组创建(资源.偏置[层数])
		层数+=1
	新神经网络.类型组=资源.类型.duplicate()
	print("加载成功: ", 路径)
	return 新神经网络

func to_资源(路径: String="res://保存/sigmoid.res"):
	var res=NeuralNetworkResource.new()
	for i in 神经元组:
		res.权重.append(i.权重.数据)
		res.偏置.append(i.偏置.数据)
	res.类型=类型组.duplicate()
	var error = ResourceSaver.save(res, 路径)
	if error != OK:
		push_error("保存失败: " + str(error))
	else:
		print("保存成功: ", 路径)

func 前向传播(输入:矩阵):
	中间层输出.clear()
	var 结果 = 输入
	for i in range(神经元组.size()):
		结果 = 神经元组[i].运算(结果)
		if i < 神经元组.size() - 1:  # 不保存最后一层的输出
			中间层输出.append(结果)
	return 结果

func _to_string():
	var 字符串 ='形状:\n'
	var n = 0
	for i in 神经元组:
		字符串+='神经元'+str(n)+' '+str(i.权重.行数)+'*'+str(i.权重.列数)+' \n'
		n+=1
	return 字符串

##当前神经网络-梯度网络
func 更新参数(梯度:神经网络,学习率:float):
	for i in range(神经元组.size()):
		神经元组[i].权重=神经元组[i].权重.减(梯度.神经元组[i].权重.乘(学习率))
		神经元组[i].偏置=神经元组[i].偏置.减(梯度.神经元组[i].偏置.乘(学习率))
		
