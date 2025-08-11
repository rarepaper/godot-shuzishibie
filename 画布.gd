extends Sprite2D

# 加载笔刷纹理（确保 brush.png 放在项目目录中）
var brush_texture := preload("res://brush.png")
var brush_size := Vector2(3, 3)  # 笔刷大小（根据图片尺寸调整）
var canvas_image: Image
var canvas_texture: ImageTexture
var original_image: Image
var number_image:Image
func _ready():
	canvas_image = texture.get_image()  # 直接使用现有纹理
	original_image = canvas_image.duplicate()
	# 创建动态纹理
	canvas_texture = ImageTexture.create_from_image(canvas_image)
	texture = canvas_texture  # 应用到 Sprite2D

func _input(event):
	# 鼠标/触摸按下时绘制
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_draw_at_position(event.position)
			#print(event.position)

	# 鼠标移动时连续绘制
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_draw_at_position(event.position)

# 在指定位置绘制笔刷
func _draw_at_position(pos: Vector2):
	# 获取笔刷的 Image
	var brush_image: Image = brush_texture.get_image()
	# 计算绘制位置（使笔刷中心对准鼠标）
	var draw_pos := pos - brush_size / 2
	
	# 将 brush_image 绘制到 canvas_image 上
	canvas_image.blend_rect(
		brush_image,
		Rect2(Vector2.ZERO, brush_texture.get_size()),  # 源区域（整个笔刷）
		draw_pos  # 目标位置
	)
	
	# 更新纹理显示
	canvas_texture.update(canvas_image)



func _on_清空_button_down():
	canvas_image = original_image.duplicate()
	canvas_texture.update(canvas_image)


func 生成数字(number:int):
	var 路径="res://数字/"+str(number)+str(randi()%10)+".png"
	number_image=load(路径).get_image()
	canvas_image = number_image.duplicate()
	canvas_texture.update(canvas_image)



func 保存数字(number:int):
	var 路径="res://数字/"+str(number)+str(randi()%10)+".png"
	if texture is ImageTexture:
		var image: Image = texture.get_image()
		image.save_png(路径)  # 保存为PNG
		# 或者 image.save_jpg(path) 保存为JPG
	else:
		print("Sprite的texture不是ImageTexture类型")
