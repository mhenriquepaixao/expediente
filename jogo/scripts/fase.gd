class_name Fase
extends Node2D
## Lê fases/fase1.txt, monta o cenário e controla relógio, HUD, tarefas e fim de jogo.
##
## R/L = ponto onde a loira aparece (por trás / pela frente)
## Legenda do mapa (cada letra = 16x16 px):
##   # piso        C rack de servidor (sólido)   = prateleira      ^ tachinhas
##   o documento   c café    B caixa com documento    K caixa com café
##   b bug  t telefone  e e-mail  i impressora   p/P colegas
##   1 2 3 tarefas   A bebedouro (salva)   S início   F ponto (saída)
##   h RH  g financeiro  k contador (colegas)   x boleto  z leão do imposto   4 5 tarefas
##   s cofre  w estante  m mural   n freira que abençoa
##   u ponto onde toca uma chamada de vídeo
##   M recepção da Marcia
##   N Nelci, da limpeza, com o carrinho amarelo
##   D mesa   v planta   q quadro   r lousa   l luminária

const T := 16
const MIN_POR_SEG := 3.0          # minutos do jogo por segundo real
const INICIO := 8 * 60.0
const FIM := 18 * 60.0
const NOMES := {1: "chamados", 2: "impressora", 3: "phishing", 4: "boletos", 5: "balancete"}
const ACOES := {1: "atender chamados", 2: "consertar a impressora", 3: "caçar phishing", 4: "conferir boletos", 5: "fechar o balancete"}
const PAPOS := {
	"colega1": ["Tem um minutinho?", "Você que é da TI, né?", "Meu PC tá lento...", "Arruma meu celular também?"],
	"rh": ["Já fez o treinamento obrigatório?", "Faltou bater 1 minuto no ponto!", "Vamos dar um feedback rapidinho?", "Tem dinâmica de grupo hoje!"],
	"financeiro": ["Cadê a nota fiscal disso?", "Não tem verba. Nem pra dizer não.", "Monitor novo? Ano que vem...", "Quem aprovou esse mouse?"],
	"contador": ["Não bate por 1 centavo!", "Agora não, é fechamento!", "Débito é na esquerda, viu?", "O SPED caiu. É com você?"],
	"colega2": ["Já reiniciei, juro!", "A internet caiu ou é só aqui?", "Não mexi em nada!", "Sumiu tudo da minha tela!"],
}
const PLACAS := [
	[20, "DIAS SEM INCIDENTE: 0"], [49, "SORRIA, VOCÊ ESTÁ NO RH"], [66, "FUNCIONÁRIO DO MÊS: O CAFÉ"], [90, "NÃO CHUTE A IMPRESSORA"],
	[132, "VERBA? QUE VERBA?"], [148, "FIADO SÓ AMANHÃ"], [177, "O IOGURTE TEM DONO"], [185, "WI-FI: A SENHA DE SEMPRE"],
	[205, "SILÊNCIO: FECHAMENTO"], [222, "CUIDADO COM O LEÃO"], [246, "SERVIDOR NÃO É CABIDE"], [264, "NÃO DESLIGUE. SÉRIO."], [280, "SAÍDA (EM TESE)"],
]
const PENSAMENTOS := [
	"Na minha máquina funciona...", "Se ninguém ligar, eu almoço.", "É sempre o cabo.", "Será que é DNS?", "Hoje não é dia de deploy.",
	"Fico parado que não me veem.", "Será que eu tenho cara de Rogério?", "Tá escrito MARCIO no crachá...", "Formatar resolve. Quase sempre.",
]
const CHAMADAS := [
	["chefe", "Chefe", "Você está no mudo!"], ["financeiro", "Financeiro", "Essa reunião podia ser um e-mail."],
	["rh", "RH", "Alô? Tá me ouvindo? Alô?"], ["contador", "Contabilidade", "Sua tela não tá aparecendo!"],
	["chefe", "Chefe (de novo)", "Era só pra saber se deu certo."],
]
const TOQUE := 6.0                # segundos tocando
const ZONAS := [[0, "Recepção"], [35, "RH"], [75, "Impressoras"], [115, "Financeiro"], [155, "Copa"], [191, "Contabilidade"], [231, "Sala dos servidores"], [277, "Reta final"]]
const CORES := ["ffffff", "f4e0f6", "e2f0ff", "dcf4e0", "fff0d0", "f6e4cc", "d8dfe0", "ffe4dc"]

var mapa: PackedStringArray = []
var largura := 0
var jogador: Jogador
var minijogo: Minijogo
var minutos := INICIO
var pontos := 0
var docs := 0
var docs_total := 0
var energia := 3
var vidas := 3
var feitas := {}
var acabou := false

var _mundo := Node2D.new()
var _itens: Array[Dictionary] = []
var _tiros: Array[Dictionary] = []
var _tarefas: Array[Dictionary] = []
var _colegas: Array[Dictionary] = []
var _pontos_agua: Array[Dictionary] = []
var _gatilhos: Array[Dictionary] = []
var _pontos_chamada: Array[float] = []
var _chamada: Control
var _toca := 0.0
var _proximo_toque := 0.0
var _n_chamada := 0
var _marcia: Sprite2D
var _falou_marcia := false
var _espinhos: Array[Rect2] = []
var _saida := Vector2.ZERO
var _renascer := Vector2.ZERO
var _zona := -1
var _t := 0.0
var _hud := CanvasLayer.new()
var _l := {}
var _coracoes: Array[Sprite2D] = []
var _ceu := ColorRect.new()
var _dica: Label
var _pausa: Control
var _trocando := false
var _aviso_extra := false
var _pode_sair := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_mundo.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_mundo)
	var txt := FileAccess.get_file_as_string("res://fases/fase1.txt")
	mapa = txt.split("\n", false)
	for l in mapa:
		largura = maxi(largura, l.length())
	_fundo()
	_montar()
	_montar_hud()
	Jogo.musica(true)

# ------------------------------------------------------------------ mapa

func letra(c: Vector2i) -> String:
	if c.y < 0 or c.y >= mapa.size() or c.x < 0 or c.x >= mapa[c.y].length():
		return " "
	return mapa[c.y][c.x]

func tem_chao(c: Vector2i) -> bool:
	return letra(c) in ["#", "C", "=", "B", "K"]

func _fundo() -> void:
	var cl := CanvasLayer.new()
	cl.layer = -10
	add_child(cl)
	_ceu.size = Vector2(480, 270)
	cl.add_child(_ceu)
	var par := Parallax2D.new()
	par.scroll_scale = Vector2(0.25, 0)
	par.repeat_size = Vector2(480, 0)
	par.repeat_times = 3
	par.z_index = -20
	add_child(par)
	var cid := Jogo.sprite("cidade")
	cid.centered = false
	cid.position.y = 10
	par.add_child(cid)
	for x in range(0, largura * T, 160):
		var p := Jogo.sprite("parede")
		p.centered = false
		p.position.x = x
		p.z_index = -15
		var z := 0
		for i in ZONAS.size():
			if x / 16 >= ZONAS[i][0] - 5:
				z = i
		p.modulate = Color(CORES[z])
		add_child(p)

	for i in range(1, ZONAS.size()):      # colunas entre os setores
		_bloco(Rect2(ceilf((ZONAS[i][0] - 5) / 10.0) * 160 - 8, 0, 16, 240), Color("8a7468"), -14)
		_bloco(Rect2(ceilf((ZONAS[i][0] - 5) / 10.0) * 160 - 6, 0, 3, 240), Color("a89084"), -14)
	for x in largura:                      # poços escuros
		if letra(Vector2i(x, 15)) == " ":
			_bloco(Rect2(x * T, 240, T, 32), Color("1c1626"), -14)
			_bloco(Rect2(x * T, 240, T, 3), Color("120e1a"), -13)

func _bloco(r: Rect2, cor: Color, z: int) -> void:
	var b := ColorRect.new()
	b.position = r.position
	b.size = r.size
	b.color = cor
	b.z_index = z
	add_child(b)

func _montar() -> void:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(T, T)
	ts.add_physics_layer()
	ts.set_physics_layer_collision_layer(0, 1)
	var fonte := TileSetAtlasSource.new()
	fonte.texture = load("res://arte/tiles.png")
	fonte.texture_region_size = Vector2i(T, T)
	ts.add_source(fonte, 0)
	for i in 5:
		fonte.create_tile(Vector2i(i, 0))
		if i == 4:
			continue
		var td := fonte.get_tile_data(Vector2i(i, 0), 0)
		td.add_collision_polygon(0)
		var h := -2.0 if i == 3 else 8.0
		td.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-8, -8), Vector2(8, -8), Vector2(8, h), Vector2(-8, h)]))
		td.set_collision_polygon_one_way(0, 0, i == 3)
	var tm := TileMapLayer.new()
	tm.tile_set = ts
	_mundo.add_child(tm)
	for y in mapa.size():
		for x in mapa[y].length():
			var c := Vector2i(x, y)
			var pe := Vector2(x * T + 8, y * T + T)      # centro da base da célula
			match mapa[y][x]:
				"#": tm.set_cell(c, 0, Vector2i(1 if letra(c + Vector2i.UP) == "#" else 0, 0))
				"C": tm.set_cell(c, 0, Vector2i(2, 0))
				"=": tm.set_cell(c, 0, Vector2i(3, 0))
				"^":
					tm.set_cell(c, 0, Vector2i(4, 0))
					_espinhos.append(Rect2(x * T + 2, y * T + 9, 12, 7))
				"o":
					docs_total += 1
					criar_item("documento", pe + Vector2(0, -8))
				"c": criar_item("cafe", pe + Vector2(0, -8))
				"B", "K":
					var cx := Caixa.new()
					cx.fase = self
					cx.tem_cafe = mapa[y][x] == "K"
					if not cx.tem_cafe:
						docs_total += 1
					cx.position = pe + Vector2(0, -8)
					_mundo.add_child(cx)
				"b", "t", "e", "i", "x", "z":
					var ini := Inimigo.new()
					ini.fase = self
					ini.tipo = {"b": "bug", "t": "telefone", "e": "email", "i": "impressora", "x": "boleto", "z": "leao"}[mapa[y][x]]
					ini.position = pe
					_mundo.add_child(ini)
				"p", "P", "h", "g", "k":
					var nome: String = {"p": "colega1", "P": "colega2", "h": "rh", "g": "financeiro", "k": "contador"}[mapa[y][x]]
					var s := _enfeite(nome, pe, 2, 3)
					s.flip_h = true
					_colegas.append({"s": s, "nome": nome, "pos": pe, "espera": 0.0})
				"1", "2", "3", "4", "5":
					var n := int(mapa[y][x])
					var s := _enfeite("tarefa%d" % n, pe, 2)
					_superficie(pe, 46, 24)
					var ex := Jogo.texto("!", 20, Color("ffce46"))
					ex.position = pe + Vector2(-4, -72)
					_mundo.add_child(ex)
					_tarefas.append({"n": n, "s": s, "pos": pe, "ex": ex})
				"n":
					var fr := Freira.new()
					fr.fase = self
					fr.position = pe
					_mundo.add_child(fr)
				"u": _pontos_chamada.append(pe.x)
				"R", "L": _gatilhos.append({"x": pe.x, "frente": mapa[y][x] == "L"})
				"A": _pontos_agua.append({"s": _enfeite("bebedouro", pe, 2), "pos": pe, "ok": false})
				"S":
					_enfeite("elevador", pe)
					_renascer = pe
				"F":
					_saida = pe
					_enfeite("ponto", pe)
				"D":
					_enfeite("mesa", pe)
					_superficie(pe, 46, 24)
				"N":
					var ne := Nelci.new()
					ne.position = pe
					ne.pos_jogador = func(): return jogador.position
					ne.dizer = flutuar
					ne.fase = self
					_mundo.add_child(ne)
				"M":
					_marcia = _enfeite("marcia", pe, 3)
				"s": _enfeite("cofre", pe)
				"w": _enfeite("estante", pe)
				"m": _enfeite("mural", pe - Vector2(8, 0))
				"v": _enfeite("planta", pe)
				"q": _enfeite("quadro", pe - Vector2(8, 0))
				"r": _enfeite("lousa", pe - Vector2(8, 0))
				"l": _enfeite("luminaria", pe)
	var avisos := PLACAS.map(func(q): return [q[0], q[1], false])
	for z in ZONAS:
		if z[0] > 0:
			avisos.append([z[0] + 4, z[1].to_upper(), true])      # placa azul na entrada do setor
	for pl in avisos:
		var lb := Jogo.texto(pl[1], 9 if pl[2] else 7, Color.WHITE if pl[2] else Color("3a3048"))
		lb.add_theme_constant_override("outline_size", 0)
		var tam := lb.get_minimum_size() + Vector2(12, 0)
		tam.x = maxf(tam.x, 60)
		var moldura := Jogo.painel(Rect2(pl[0] * T - tam.x / 2, 142, tam.x, 17), Color("3f62a8") if pl[2] else Color("fff6d8"))
		moldura.get_theme_stylebox("panel").border_color = Color("f4ecd8") if pl[2] else Color("c8584e")
		moldura.z_index = -12
		add_child(moldura)
		lb.size = Vector2(tam.x, 17)
		lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		moldura.add_child(lb)
	jogador = Jogador.new()
	jogador.fase = self
	jogador.position = _renascer
	jogador.machucou.connect(_ao_machucar)
	jogador.caiu.connect(_perder_vida)
	_mundo.add_child(jogador)

func _enfeite(nome: String, pe: Vector2, quadros := 1, z := 0) -> Sprite2D:
	var s := Jogo.sprite(nome, quadros)
	s.position = pe - Vector2(0, s.texture.get_height() / 2.0)
	s.z_index = z
	_mundo.add_child(s)
	return s

func _superficie(pe: Vector2, larg: float, alt: float) -> void:
	var b := StaticBody2D.new()
	var f := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(larg, 6)
	f.shape = r
	f.one_way_collision = true
	b.position = pe + Vector2(0, -alt + 3)
	b.add_child(f)
	_mundo.add_child(b)

# ------------------------------------------------------------------ itens e tiros

func criar_item(tipo: String, p: Vector2) -> void:
	var s := Jogo.sprite(tipo, 4 if tipo == "documento" else 2)
	s.position = p
	s.z_index = 2
	_mundo.add_child(s)
	_itens.append({"s": s, "tipo": tipo, "nasceu": _t})

func pegar_documento(p: Vector2) -> void:
	docs += 1
	Jogo.som("documento")
	pontuar(10, p)

func pontuar(n: int, p: Vector2) -> void:
	pontos += n
	flutuar("+%d" % n, p)

func flutuar(t: String, p: Vector2, cor := Color.WHITE, dur := 0.7) -> void:
	var l := Jogo.texto(t, 11, cor)
	l.z_index = 10
	_mundo.add_child(l)
	l.position = p - Vector2(l.get_minimum_size().x / 2, 8)
	if dur > 1.0:
		Jogo.empilhar(l)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 18, dur)
	tw.tween_callback(l.queue_free)

func atirar(p: Vector2, dir: float) -> void:
	var s := Jogo.sprite("bolinha")
	s.position = p
	s.z_index = 4
	_mundo.add_child(s)
	_tiros.append({"s": s, "v": Vector2(dir * 95, -70)})

# ------------------------------------------------------------------ laço principal

func _physics_process(d: float) -> void:
	if acabou or get_tree().paused and minijogo == null:
		return
	_t += d
	minutos += MIN_POR_SEG * d
	if minutos >= FIM and not _aviso_extra:
		_aviso_extra = true
		avisar("18h! Agora é hora extra...", Color("fa5a5a"))
		Jogo.som("erro")
	_atualizar_hud()
	if minijogo:
		return
	var c := jogador.corpo()
	for i in range(_itens.size() - 1, -1, -1):
		var it := _itens[i]
		var s: Sprite2D = it.s
		s.frame = int(_t * 6 + s.position.x * 0.02) % s.hframes
		if _t - it.nasceu > 0.25 and c.grow(5).has_point(s.position):
			_itens.remove_at(i)
			if it.tipo == "documento":
				pegar_documento(s.position)
			else:
				jogador.turbo = 9.0
				energia = mini(3, energia + 1)
				Jogo.som("cafe")
				flutuar("CAFÉ! Turbo ligado", s.position, Color("ffce46"), 1.2)
			s.queue_free()
	for i in range(_tiros.size() - 1, -1, -1):
		var tiro := _tiros[i]
		tiro.v.y += 120 * d
		tiro.s.position += tiro.v * d
		tiro.s.rotation += 6 * d
		var pt: Vector2 = tiro.s.position
		var bateu := c.grow(3).has_point(pt)
		if bateu:
			jogador.ferir(pt.x)
		if bateu or letra(Vector2i(pt / T)) in ["#", "C", "B", "K"] or pt.y > 300:
			tiro.s.queue_free()
			_tiros.remove_at(i)
	for e in _espinhos:
		if e.intersects(c):
			jogador.ferir(e.get_center().x + signf(jogador.velocity.x))
	for a in _pontos_agua:
		if not a.ok and absf(a.pos.x - jogador.position.x) < 14 and absf(a.pos.y - jogador.position.y) < 40:
			a.ok = true
			a.s.frame = 1
			_renascer = a.pos
			energia = 3
			Jogo.som("agua")
			flutuar("Hidratado! Progresso salvo", a.pos + Vector2(0, -44), Color("78c8fa"), 1.4)
	_atualizar_colegas(d)
	_ver_loira()
	_ver_chamada(d)
	if _marcia:
		_marcia.frame = 2 if absf(_marcia.position.x - jogador.position.x) < 50 else int(_t * 2) % 2
		if not _falou_marcia and _t > 0.4 and absf(_marcia.position.x - jogador.position.x) < 45:
			_falou_marcia = true
			flutuar("Corre, Marcio, que hoje tá cheio!", _marcia.position + Vector2(24, -34), Color("bfe0ff"), 2.4)
	if jogador.parado > 4.0:
		jogador.parado = -3.0
		flutuar(PENSAMENTOS.pick_random(), jogador.position + Vector2(0, -40), Color("d8ecff"), 2.2)
	_interagir()
	_ver_zona()

func _atualizar_colegas(d: float) -> void:
	for k in _colegas:
		k.espera -= d
		k.s.frame = int(_t * 2) % 2
		k.s.flip_h = jogador.position.x < k.pos.x
		if k.espera <= 0 and jogador.is_on_floor() and absf(k.pos.x - jogador.position.x) < 17 and absf(k.pos.y - jogador.position.y) < 12:
			k.espera = 7.0
			jogador.preso = 1.7
			minutos += 15
			Jogo.som("papo")
			flutuar(PAPOS[k.nome].pick_random(), k.pos + Vector2(0, -40), Color.WHITE, 1.7)
			flutuar("+15 min", k.pos + Vector2(0, -56), Color("fa5a5a"), 1.7)

## Chamada de vídeo: E atende (pontos, mas prende na reunião); ignorar custa 5 minutos.
func _ver_chamada(d: float) -> void:
	if _chamada == null:
		for i in range(_pontos_chamada.size() - 1, -1, -1):
			if jogador.position.x >= _pontos_chamada[i]:
				_pontos_chamada.remove_at(i)
				_abrir_chamada()
				break
		return
	_toca -= d
	_proximo_toque -= d
	if _proximo_toque <= 0:
		_proximo_toque = 1.9
		Jogo.som("chamada")
	_chamada.position.x = sin(_t * 45) * 1.5 if fmod(_t, 0.9) < 0.35 else 0.0
	var quem: Array = CHAMADAS[(_n_chamada - 1) % CHAMADAS.size()]
	if Input.is_action_just_pressed("agir") and not _perto_de_tarefa():
		_fechar_chamada()
		minutos += 10
		jogador.preso = 1.8
		pontuar(150, jogador.position + Vector2(0, -36))
		flutuar(quem[2], jogador.position + Vector2(0, -54), Color("bfe0ff"), 2.2)
	elif _toca <= 0:
		_fechar_chamada()
		minutos += 5
		flutuar("Chamada perdida: +5 min", jogador.position + Vector2(0, -44), Color("fa5a5a"), 1.8)

func _abrir_chamada() -> void:
	var quem: Array = CHAMADAS[_n_chamada % CHAMADAS.size()]
	_n_chamada += 1
	_toca = TOQUE
	_proximo_toque = 0
	_chamada = Control.new()
	_hud.add_child(_chamada)
	_chamada.add_child(Jogo.painel(Rect2(306, 28, 168, 56)))
	var s := Jogo.sprite(quem[0], 2)
	s.position = Vector2(326, 57)
	s.scale = Vector2(1.4, 1.4)
	_chamada.add_child(s)
	_no(_chamada, quem[1], 13, Rect2(344, 31, 128, 18), Color("ffce46"))
	_no(_chamada, "está ligando...", 10, Rect2(344, 47, 128, 16))
	_no(_chamada, "Tarefa: atender" if DisplayServer.is_touchscreen_available() else "E: atender", 11, Rect2(344, 63, 128, 16), Color("8fe0a8"))

func _fechar_chamada() -> void:
	_chamada.queue_free()
	_chamada = null
	Jogo.som("desligou")

func _perto_de_tarefa() -> bool:
	for tf in _tarefas:
		if not feitas.has(tf.n) and absf(tf.pos.x - jogador.position.x) < 30 and absf(tf.pos.y - jogador.position.y) < 30:
			return true
	return false

## Aciona a loira quando o Marcio passa por um R ou L do mapa.
func _ver_loira() -> void:
	for i in range(_gatilhos.size() - 1, -1, -1):
		var g := _gatilhos[i]
		if jogador.position.x < g.x or not jogador.is_on_floor():
			continue
		_gatilhos.remove_at(i)
		var cx := int(jogador.position.x / T) + (11 if g.frente else -7)
		while not tem_chao(Vector2i(cx, 15)):
			cx -= 1
		var cy := 15
		while cy > 0 and letra(Vector2i(cx, cy - 1)) in ["C", "#"]:
			cy -= 1
		var lo := Loira.new()
		lo.fase = self
		lo.position = Vector2(cx * T + 8, cy * T)
		_mundo.add_child(lo)

const CORRECOES := ["É Marcio!", "Quem é Rogério?!", "Marcio. M-A-R-C-I-O."]
var _gritos := 0

func gritar() -> void:
	var fala: String = CORRECOES[_gritos % CORRECOES.size()]
	_gritos += 1
	get_tree().create_timer(1.3, false).timeout.connect(func():
		if is_inside_tree() and not acabou:
			flutuar(fala, jogador.position + Vector2(0, -38), Color("d8ecff"), 1.6))
	Jogo.som("rogerio")
	jogador.tremor = 0.9
	_l.aviso.modulate.a = 0
	if _l.aviso.has_meta("tw"):
		_l.aviso.get_meta("tw").kill()
	var l := _no(_hud, "ROGÉRIO", 38, Rect2(0, 62, 480, 46), Color("ff6aa8"))
	l.add_theme_constant_override("outline_size", 10)
	l.pivot_offset = Vector2(240, 23)
	var tw := l.create_tween()
	for i in 6:
		tw.tween_callback(func():
			l.text += "O"
			l.rotation = randf_range(-0.05, 0.05)).set_delay(0.11)
	tw.tween_callback(func(): l.text += "!")
	tw.tween_interval(0.35)
	tw.tween_property(l, "modulate:a", 0.0, 0.25)
	tw.tween_callback(l.queue_free)

func _interagir() -> void:
	_dica.visible = false
	for tf in _tarefas:
		if feitas.has(tf.n):
			continue
		tf.ex.position.y = tf.pos.y - 72 + sin(_t * 5) * 3
		if absf(tf.pos.x - jogador.position.x) < 30 and absf(tf.pos.y - jogador.position.y) < 30 and jogador.is_on_floor():
			_dica.text = "Aperte %s: %s" % ["Tarefa" if DisplayServer.is_touchscreen_available() else "E", ACOES[tf.n]]
			_dica.visible = true
			if Input.is_action_just_pressed("agir"):
				_abrir_tarefa(tf)
	if _saida.distance_to(jogador.position) < 22:
		if feitas.size() == NOMES.size():
			_terminar()
		else:
			var faltam := []
			for n in NOMES:
				if not feitas.has(n):
					faltam.append(NOMES[n])
			_dica.text = "Ainda falta: " + ", ".join(faltam)
			_dica.visible = true

func _abrir_tarefa(tf: Dictionary) -> void:
	_dica.visible = false
	minijogo = Minijogo.new()
	minijogo.tipo = tf.n
	minijogo.errou.connect(func(): minutos += 10)
	minijogo.concluido.connect(func():
		feitas[tf.n] = true
		tf.s.frame = 1
		tf.ex.queue_free()
		minijogo.queue_free()
		minijogo = null
		get_tree().paused = false
		pontuar(300, tf.pos + Vector2(0, -50))
		if feitas.size() == NOMES.size():
			avisar("Tudo pronto! Corra para bater o ponto", Color("50be78")))
	add_child(minijogo)
	get_tree().paused = true

func _ver_zona() -> void:
	var z := 0
	for i in ZONAS.size():
		if jogador.position.x / T >= ZONAS[i][0]:
			z = i
	if z > _zona:
		_zona = z
		avisar(ZONAS[z][1], Color("ffce46"))

# ------------------------------------------------------------------ dano e fim

func _ao_machucar() -> void:
	energia -= 1
	if energia <= 0:
		_perder_vida()

func _perder_vida() -> void:
	if _trocando or acabou:
		return
	_trocando = true
	vidas -= 1
	energia = 0
	Jogo.som("perdeu")
	if vidas <= 0:
		_fim_tela(false)
		return
	get_tree().paused = true
	await get_tree().create_timer(0.7).timeout
	get_tree().paused = false
	energia = 3
	jogador.renascer(_renascer)
	_trocando = false

func _terminar() -> void:
	Jogo.som("vitoria")
	_fim_tela(true)

func _fim_tela(venceu: bool) -> void:
	acabou = true
	Jogo.musica(false)
	_atualizar_hud()
	get_tree().paused = true
	var cl := CanvasLayer.new()
	cl.layer = 30
	add_child(cl)
	var f := ColorRect.new()
	f.color = Color(0.1, 0.08, 0.15, 0.7)
	f.size = Vector2(480, 270)
	cl.add_child(f)
	cl.add_child(Jogo.painel(Rect2(70, 30, 340, 210)))
	var no_prazo := minutos < FIM
	var bons_docs := docs >= int(docs_total * 0.7)
	var fala := "Esgotou a energia. Respire, tome uma água\ne tente de novo amanhã."
	if venceu:
		if no_prazo:
			pontos += int(FIM - minutos)
		var est := 1 + int(no_prazo) + int(bons_docs)
		for i in 3:
			var e := Jogo.sprite("estrela", 2)
			e.frame = 0 if i < est else 1
			e.position = Vector2(206 + i * 34, 82)
			e.scale = Vector2(1.3, 1.3)
			cl.add_child(e)
		fala = ["O sistema ficou de pé. Por pouco.\nAmanhã a gente conversa.", "Bom trabalho! Seu prêmio:\nplantão no fim de semana.", "Nada caiu hoje! Então pra que\na gente precisa da TI mesmo?"][est - 1]
	_no(cl, "Expediente encerrado!" if venceu else "Burnout!", 22, Rect2(70, 36, 340, 28), Color("ffce46") if venceu else Color("fa5a5a"))
	_no(cl, "Saída: %s%s     Pendências: %d/%d     Pontos: %d" % [_hora(), "" if no_prazo else " (hora extra)", docs, docs_total, pontos], 12, Rect2(70, 106, 340, 18))
	var ch := Jogo.sprite("chefe", 2)
	ch.position = Vector2(112, 164)
	ch.scale = Vector2(2, 2)
	cl.add_child(ch)
	cl.add_child(Jogo.painel(Rect2(146, 136, 250, 50), Color("f4ecd8")))
	var lf := _no(cl, fala, 13, Rect2(150, 143, 242, 40), Color("261e30"))
	lf.add_theme_constant_override("outline_size", 0)
	_no(cl, "Enter: jogar de novo     Esc: menu", 12, Rect2(70, 210, 340, 18), Color("a9c7e8"))
	await get_tree().create_timer(0.6).timeout
	_pode_sair = true

func _no(pai: Node, t: String, tam: int, r: Rect2, cor := Color.WHITE) -> Label:
	var l := Jogo.texto(t, tam, cor)
	l.position = r.position
	l.size = r.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pai.add_child(l)
	return l

func _unhandled_input(ev: InputEvent) -> void:
	if acabou:
		if _pode_sair and (ev.is_action_pressed("agir") or ev.is_action_pressed("pausa")):
			get_tree().paused = false
			if ev.is_action_pressed("agir"):
				get_tree().reload_current_scene()
			else:
				get_tree().change_scene_to_file("res://cenas/menu.tscn")
		return
	if minijogo or _trocando:
		return
	if ev.is_action_pressed("pausa"):
		get_tree().paused = not get_tree().paused
		_pausa.visible = get_tree().paused
	elif _pausa.visible and ev.is_action_pressed("agir"):
		get_tree().paused = false
		get_tree().change_scene_to_file("res://cenas/menu.tscn")

# ------------------------------------------------------------------ HUD

func _montar_hud() -> void:
	_hud.layer = 10
	add_child(_hud)
	var faixa := ColorRect.new()
	faixa.color = Color(0.15, 0.12, 0.19, 0.72)
	faixa.size = Vector2(480, 22)
	_hud.add_child(faixa)
	for i in 3:
		var s := Jogo.sprite("energia", 2)
		s.position = Vector2(14 + i * 14, 11)
		_hud.add_child(s)
		_coracoes.append(s)
	_l.vidas = _no(_hud, "", 12, Rect2(50, 2, 68, 18))
	var ic := Jogo.sprite("documento", 4)
	ic.position = Vector2(130, 11)
	_hud.add_child(ic)
	_l.docs = _no(_hud, "", 12, Rect2(138, 2, 50, 18))
	_l.hora = _no(_hud, "", 15, Rect2(200, 0, 80, 20))
	_l.tarefas = _no(_hud, "", 12, Rect2(290, 2, 90, 18))
	_l.pontos = _no(_hud, "", 12, Rect2(392, 2, 80, 18))
	_l.aviso = _no(_hud, "", 20, Rect2(0, 40, 480, 26))
	_dica = _no(_hud, "", 13, Rect2(0, 246, 480, 20), Color("ffce46"))
	_pausa = Control.new()
	_pausa.visible = false
	_hud.add_child(_pausa)
	_pausa.add_child(Jogo.painel(Rect2(130, 90, 220, 90)))
	_no(_pausa, "Pausa para o café", 18, Rect2(130, 98, 220, 24), Color("ffce46"))
	_no(_pausa, "Esc: voltar ao trabalho", 12, Rect2(130, 128, 220, 18))
	_no(_pausa, "Enter: sair para o menu", 12, Rect2(130, 148, 220, 18))
	_atualizar_hud()

func avisar(t: String, cor: Color) -> void:
	var l: Label = _l.aviso
	l.text = t
	l.add_theme_color_override("font_color", cor)
	l.modulate.a = 1
	if l.has_meta("tw") and l.get_meta("tw").is_valid():
		l.get_meta("tw").kill()
	var tw := l.create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	l.set_meta("tw", tw)

func _hora() -> String:
	return "%02d:%02d" % [int(minutos) / 60 % 24, int(minutos) % 60]

func _atualizar_hud() -> void:
	for i in 3:
		_coracoes[i].frame = 0 if i < energia else 1
	_l.vidas.text = "Marcio x%d" % vidas
	_l.docs.text = "%d/%d" % [docs, docs_total]
	_l.hora.text = _hora()
	_l.hora.add_theme_color_override("font_color", Color("fa5a5a") if minutos >= FIM - 60 else Color.WHITE)
	_l.tarefas.text = "Tarefas %d/%d" % [feitas.size(), NOMES.size()]
	_l.pontos.text = "%d pts" % pontos
	# o céu acompanha o relógio: manhã, tarde, pôr do sol, noite
	var k := clampf((minutos - INICIO) / (FIM - INICIO), 0, 1.2)
	var a := Color("9adcf4")
	if k < 0.6: _ceu.color = a.lerp(Color("78c0f0"), k / 0.6)
	elif k < 0.95: _ceu.color = Color("78c0f0").lerp(Color("ff9e6a"), (k - 0.6) / 0.35)
	else: _ceu.color = Color("ff9e6a").lerp(Color("2c2a58"), minf(1, (k - 0.95) / 0.2))
