extends SceneTree
## Verify all three story steps resolve to playable voice tracks.
const STORY := "res://story/开场.txt"

func _initialize() -> void:
	var result: Dictionary = StoryScript.load_file(STORY)
	var steps: Array = result.get("steps", [])
	var passed: int = 0
	for index in range(3):
		if index >= steps.size():
			break
		var expected: String = "开场_%02d" % (index + 1)
		var step: Dictionary = steps[index]
		var stream: AudioStream = StoryVoice.load_stream(expected)
		if step.get("voice") == expected and stream != null and stream.get_length() > 1.0:
			passed += 1
			print("[opening] PASS %s %.2f s" % [expected, stream.get_length()])
		else:
			printerr("[opening] FAIL %s" % expected)
	print("[opening] RESULT %d/3" % passed)
	quit(0 if result.get("ok", false) and passed == 3 else 1)
