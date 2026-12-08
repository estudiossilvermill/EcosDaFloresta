extends Node
## AudioManager (Autoload / Singleton)
##
## Registrar em: Project > Project Settings > Globals > Autoload
##   Caminho: res://scripts/audio_manager.gd
##   Nome do nó: AudioManager
##
## Uso:
##   AudioManager.tocar_menu()     # música do menu (loop)
##   AudioManager.parar_menu()     # fade-out ao sair do menu
##   AudioManager.tocar_fase()     # música das fases (loop, idempotente)
##   AudioManager.tocar_sucesso()  # jingle de conclusão (toca 1x, pausa a fase)

enum Faixa { NENHUMA, MENU, FASE }

# >>> Ajuste os caminhos conforme onde você colocar os arquivos no projeto <<<
# (load() em vez de preload(): carrega só ao rodar, então o script não dá erro
# de parse caso a Godot ainda não tenha terminado de importar os arquivos.)
const CAMINHO_MENU := "res://assets/audio/fase_1_intro.wav"
const CAMINHO_FASE := "res://assets/audio/fase_1_loop.wav"
const CAMINHO_SUCESSO := "res://assets/audio/fase_1_sucesso.wav"

const VOLUME_MUDO := -80.0
const FADE_PADRAO := 0.4

var _menu: AudioStreamPlayer
var _fase: AudioStreamPlayer
var _sucesso: AudioStreamPlayer

# Qual música "deveria" estar tocando. Se o jingle estiver tocando, ela só
# entra quando o jingle terminar (assim o jingle nunca é cortado por uma
# troca de cena).
var _desejada: Faixa = Faixa.NENHUMA
var _fade: Tween


func _ready() -> void:
	# A música continua tocando com o jogo pausado (menu de pausa) e durante
	# as trocas de cena. Se preferir silenciar no pause, remova esta linha.
	process_mode = Node.PROCESS_MODE_ALWAYS

	var musica_menu := _carregar(CAMINHO_MENU, true)
	var musica_fase := _carregar(CAMINHO_FASE, true)
	var jingle_sucesso := _carregar(CAMINHO_SUCESSO, false)

	_menu = _criar_player("Menu", musica_menu)
	_fase = _criar_player("Fase", musica_fase)
	_sucesso = _criar_player("Sucesso", jingle_sucesso)

	# Rede de segurança: se por algum motivo o loop não valer (ex.: WAV
	# comprimido em ADPCM), a faixa recomeça sozinha ao terminar.
	_menu.finished.connect(_menu.play)
	_fase.finished.connect(_fase.play)

	_sucesso.finished.connect(_ao_terminar_sucesso)


# ---------------------------------------------------------------- API pública

## Música do menu principal. Pode ser chamada em todo _ready() do menu.
func tocar_menu() -> void:
	_desejada = Faixa.MENU
	_aplicar()


## Para a música do menu com fade-out (use duracao = 0.0 para corte seco).
func parar_menu(duracao: float = FADE_PADRAO) -> void:
	if _desejada == Faixa.MENU:
		_desejada = Faixa.NENHUMA
	if duracao <= 0.0:
		_matar_fade()
		_menu.stop()
		_menu.volume_db = 0.0
	else:
		_fade_out_menu(duracao)


## Música das fases. Pode ser chamada em todo _ready() de fase: se a música
## já está tocando, nada acontece (não reinicia); se estava pausada pelo
## jingle, retoma de onde parou.
func tocar_fase() -> void:
	_desejada = Faixa.FASE
	_aplicar()


## Jingle de conclusão: pausa a música da fase e toca o jingle uma única vez.
## Ao terminar, a música desejada (fase, ou menu na tela de vitória) volta.
func tocar_sucesso() -> void:
	if _sucesso.playing:
		return
	_fase.stream_paused = true
	_sucesso.play()


# ------------------------------------------------------------------- interno

func _carregar(caminho: String, em_loop: bool) -> AudioStream:
	var stream := load(caminho) as AudioStream
	if stream == null:
		push_error("AudioManager: não foi possível carregar '%s'. Confira o caminho e se o arquivo foi importado (aba FileSystem)." % caminho)
		return null
	_configurar_loop(stream, em_loop)
	return stream


## Garante o loop por código, sem depender da aba Import da Godot.
## WAV: usa loop_mode (8/16 bits). OGG/MP3: usa a propriedade "loop".
func _configurar_loop(stream: AudioStream, ativo: bool) -> void:
	if stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		if not ativo:
			wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
			return
		var bytes_por_amostra := 0
		if wav.format == AudioStreamWAV.FORMAT_8_BITS:
			bytes_por_amostra = 1
		elif wav.format == AudioStreamWAV.FORMAT_16_BITS:
			bytes_por_amostra = 2
		if bytes_por_amostra > 0 and wav.loop_mode == AudioStreamWAV.LOOP_DISABLED:
			var canais := 2 if wav.stereo else 1
			wav.loop_begin = 0
			wav.loop_end = wav.data.size() / (bytes_por_amostra * canais)
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = ativo
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = ativo


func _criar_player(nome: String, stream: AudioStream) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = nome
	player.stream = stream
	add_child(player)
	return player


func _aplicar() -> void:
	# O jingle tem prioridade; _ao_terminar_sucesso() chama _aplicar() de novo.
	if _sucesso.playing:
		return
	match _desejada:
		Faixa.MENU:
			_parar_fase()
			_iniciar_menu()
		Faixa.FASE:
			_fade_out_menu(FADE_PADRAO)
			_iniciar_fase()


func _iniciar_menu() -> void:
	_matar_fade()
	_menu.volume_db = 0.0
	if not _menu.playing:
		_menu.play()


func _iniciar_fase() -> void:
	_fase.stream_paused = false  # retoma se estava pausada pelo jingle
	if not _fase.playing:
		_fase.play()


func _parar_fase() -> void:
	_fase.stream_paused = false
	_fase.stop()


func _fade_out_menu(duracao: float) -> void:
	if not _menu.playing or _fade != null:
		return
	_fade = create_tween()
	_fade.tween_property(_menu, "volume_db", VOLUME_MUDO, duracao)
	_fade.tween_callback(_finalizar_fade_menu)


func _finalizar_fade_menu() -> void:
	_menu.stop()
	_menu.volume_db = 0.0
	_fade = null


func _matar_fade() -> void:
	if _fade != null:
		_fade.kill()
		_fade = null


func _ao_terminar_sucesso() -> void:
	_aplicar()
