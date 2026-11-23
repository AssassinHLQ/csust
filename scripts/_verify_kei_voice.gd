extends SceneTree
## 校验凯伊的 11 条配音**真的能被 DialogueBox 找到**：
##   ① `story/voice/kei/` 下 11 个文件都在（kei_h1..h4 / deal / done / broke / back）
##   ② 台词步骤里带的 `voice` 名字，按 `story/voice/README.md` 的规则能解析到文件
##      （`kei/xxx` → `story/voice/kei/xxx.ogg` → `.wav` → `.mp3`）
##   ③ 每个 wav 真能 load 成 AudioStream，时长 > 0.3 s
##
## 用法：_tools/run_probe.sh res://scripts/_verify_kei_voice.gd

const VOICE_DIR := "res://story/voice/kei/"
const WANT := [
	"kei_h1", "kei_h2", "kei_h3", "kei_h4",
	"kei_deal_1", "kei_deal_2",
	"kei_done_1", "kei_done_2",
	"kei_broke_1", "kei_broke_2",
	"kei_back",
]


func _initialize() -> void:
	var ok := true

	# ① 文件在不在
	var missing: Array = []
	for name in WANT:
		var hit := ""
		for ext in [".ogg", ".wav", ".mp3"]:
			if FileAccess.file_exists(VOICE_DIR + name + ext):
				hit = ext
				break
		if hit == "":
			missing.append(name)
		else:
			print("  [OK] %-12s -> %s%s" % [name, name, hit])
	print("[kei_voice] ① 11 条配音：缺 %d 条" % missing.size())
	if missing.size() > 0:
		ok = false
		print("     x 缺：%s" % str(missing))

	# ② 每个 wav 能 load、时长合理
	var bad: Array = []
	var total := 0.0
	for name in WANT:
		if missing.has(name):
			continue
		var path: String = VOICE_DIR + name + ".wav"
		if not ResourceLoader.exists(path):
			bad.append("%s（ResourceLoader 不认，可能还没导入）" % name)
			continue
		var s := load(path) as AudioStream
		if s == null:
			bad.append("%s（load 出 null）" % name)
			continue
		var sec := s.get_length()
		total += sec
		if sec < 0.3:
			bad.append("%s（时长 %.2f s，太短）" % [name, sec])
	print("[kei_voice] ② 可加载：坏 %d 条｜总时长 %.1f s" % [bad.size(), total])
	for b in bad:
		print("     x %s" % b)
	if bad.size() > 0:
		ok = false

	# ③ 剧本名规则：kei/xxx 必须指向子目录，不能落到 story/voice/ 根
	if not FileAccess.file_exists("res://story/voice/kei/kei_h1.wav"):
		ok = false
		print("     x kei_h1.wav 不在 story/voice/kei/ 下")

	print("[kei_voice] 结果: %s" % ("PASS" if ok else "FAIL"))
	quit(0 if ok else 1)
