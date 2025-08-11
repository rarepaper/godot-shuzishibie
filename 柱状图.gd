extends Control
var tween:Tween
func create_bar_chart(data: Array):
	if tween:
		tween.kill()
	tween = create_tween()
	for i in range(data.size()):
		tween.tween_property(get_child(i),"value",data[i][0],0.05)
