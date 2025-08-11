extends Node2D

@onready var 功能 = $功能
@onready var 显示结果 = $Control/显示结果
@onready var 概率分布 = $Control/概率分布
@onready var 图 = $SubViewportContainer/SubViewport/Node2D
var 自动训练=-1
var 记录=[]

func _ready():
	功能.get_图一维矩()
	功能.init_层()
	_on_加载_button_down()

func _process(_delta):
	if 自动训练==1:
		图.生成数字(int(显示结果.text))
		await get_tree().process_frame
		await get_tree().process_frame
		_on_button_button_down()
		
#测试用
func _on_timer_timeout():
	if 自动训练==1:
		图.生成数字(int(显示结果.text))
		await get_tree().process_frame
		await get_tree().process_frame
		_on_button_button_down()

#可打开概率分布，ai写的
func _on_button_button_down():
	功能.get_图一维矩()
	功能.输出结果=功能.当前网络.前向传播(功能.图一维矩)
	$"Control/VBoxContainer/1/预测".text=str(功能.概率输出())
	$"Control/概率分布".create_bar_chart(功能.输出结果.数据)
	_on_反向传播_button_down()


func _on_反向传播_button_down():
	var 文本=显示结果.text
	if 文本.is_valid_float():
		var munber=int(文本)
		var 真实结果:矩阵=矩阵.new(10,1)
		真实结果.设置元素(munber,0,1)
		功能.真实结果=真实结果
		$"Control/VBoxContainer/交叉熵".text=str(功能.损失函数_交叉熵())
		更新记录(int(显示结果.text)==int($"Control/VBoxContainer/1/预测".text))
		功能.反向传播()
	else :
		print('no')
	打乱显示结果()

func 打乱显示结果():
	显示结果.text=str(randi()%10)
	图._on_清空_button_down()

func _on_保存_button_down():
	功能.当前网络.to_资源()


func _on_加载_button_down():
	功能.当前网络=神经网络.from_资源()

func 更新记录(tf:bool):
	记录.append(tf)
	if 记录.size()>100:
		记录.pop_front()
	var t=float(记录.count(true))
	$"Control/正确率".text=str(t/记录.size())

func _on_shuzi_button_down():
	await get_tree().process_frame
	await get_tree().process_frame
	自动训练*=-1


func _on_保存数字_button_down():
	图.保存数字(int(显示结果.text))
