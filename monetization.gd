extends Node
## Ads + IAP layer.
## Debug builds simulate ads/purchases so you can test the game flow.
## Release builds need the plugin hooks at the bottom filled in (see PUBLISH.md).

const TEST_REWARDED_ID := "ca-app-pub-3940256099942544/5224354917"
const TEST_INTERSTITIAL_ID := "ca-app-pub-3940256099942544/1033173712"
# Your real AdMob ids. Use the TEST ids above while testing; only use these in the final release.
const APP_ID := "ca-app-pub-5781280233134312~3546157326"
const REWARDED_ID := "ca-app-pub-5781280233134312/7102258956"
const INTERSTITIAL_ID := ""  # add after you create the interstitial block
const SKU_REMOVE_ADS := "remove_ads"
const INTERSTITIAL_EVERY := 3

var no_ads := false
var _runs := 0
var _cb: Callable = Callable()


func _ready() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://iap.cfg") == OK:
		no_ads = cf.get_value("iap", "no_ads", false)


func _save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("iap", "no_ads", no_ads)
	cf.save("user://iap.cfg")


func rewarded_available() -> bool:
	return OS.is_debug_build() or _plugin_ready()


func show_rewarded(cb: Callable) -> void:
	if _plugin_ready():
		_cb = cb
		_plugin_show_rewarded()
	elif OS.is_debug_build():
		cb.call(true)
	else:
		cb.call(false)


func on_run_end() -> void:
	_runs += 1
	if no_ads:
		return
	if _runs % INTERSTITIAL_EVERY == 0 and _plugin_ready():
		_plugin_show_interstitial()


func buy_remove_ads() -> void:
	if _plugin_billing_ready():
		_plugin_purchase(SKU_REMOVE_ADS)
	elif OS.is_debug_build():
		grant_remove_ads()


func grant_remove_ads() -> void:
	no_ads = true
	_save()


## Call this from your ad plugin's "user earned reward" callback.
func reward_earned() -> void:
	if _cb.is_valid():
		_cb.call(true)
	_cb = Callable()


## Call this from your ad plugin's "ad failed / dismissed without reward" callback.
func reward_failed() -> void:
	if _cb.is_valid():
		_cb.call(false)
	_cb = Callable()


# ---------------- PLUGIN HOOKS (fill in after installing plugins) ----------------
func _plugin_ready() -> bool:
	return false

func _plugin_show_rewarded() -> void:
	pass

func _plugin_show_interstitial() -> void:
	pass

func _plugin_billing_ready() -> bool:
	return false

func _plugin_purchase(_sku: String) -> void:
	pass
