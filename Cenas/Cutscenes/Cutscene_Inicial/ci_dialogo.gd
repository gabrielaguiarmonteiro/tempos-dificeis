extends RichTextLabel

# Lista com todos os textos da cutscene na ordem correta
var textos_cutscene: Array[String] = [
	"Há muito tempo, os Ciclopes e os Caprinos viviam em reinos diferentes e estavam sempre brigando. Eles não se entendiam e viviam como inimigos.",
	"Mas, um dia, sem aviso, uma grande tempestade atingiu os dois reinos, deixando o reino gelado ainda mais gelado e o reino quente ainda mais quente!",
	"Com tudo isso acontecendo, os reis dos dois reinos decidiram se reunir e fazer um acordo de paz. Os Ciclopes e os Caprinos teriam que parar de brigar e se ajudar até que tudo voltasse ao normal.",
	"Foi então que, em busca de uma solução, eles se lembraram de uma antiga lenda. Ela contava a história de um mago muito poderoso que vivia nas montanhas e que seria capaz de acabar com a tempestade e trazer a paz de volta aos dois reinos. Seu nome era Mago Jorge!",
	"Então, os reis escolheram dois de seus guerreiros mais corajosos e de confiança para essa missão: Tom, escolhido pelo Rei dos Ciclopes, e Flora, escolhida pela Rainha dos Caprinos. Juntos, eles teriam que subir a montanha em busca do misterioso e poderoso Mago Jorge!"
]

# Função para alterar o texto na tela com base no índice atual do slide
func _mudar_texto(indice: int) -> void:
	if indice >= 0 and indice < textos_cutscene.size():
		text = textos_cutscene[indice]
	else:
		text = ""
