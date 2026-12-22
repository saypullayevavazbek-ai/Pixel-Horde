extends Node
## Real AdMob rewarded ads for Android.
## Rewards are granted ONLY from Google's on_user_earned_reward callback.

const REWARDED_ID := "ca-app-pub-5781280233134312/7102258956"
const APP_ID := "ca-app-pub-5781280233134312~3546157326"
const SKU_REMOVE_ADS := "remove_ads"
const INTERSTITIAL_EVERY := 3

var no_ads := false
var _runs := 0
var _cb: Callable = Callable()
var _initialized := false
var _loading := false
var _earned_current := false
var _rewarded_ad = null
var _rewarded_loader = null
var _initialization_listener = null
var _load_callback = null
var _reward_listener = null
var _content_callback = null


func _ready() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://iap.cfg") == OK:
		no_ads = cf.get_value("iap", "no_ads", false)

	if not _plugin_ready():
		print("[Monetization] AdMob native Android plugin is not available.")
		return

	_initialization_listener = OnInitializationCompleteListener.new()
	_initialization_listener.on_initialization_complete = _on_admob_initialized
	MobileAds.initialize(_initialization_listener)


func _save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("iap", "no_ads", no_ads)
	cf.save("user://iap.cfg")


func rewarded_available() -> bool:
	return _plugin_ready()


func show_rewarded(cb: Callable) -> void:
	if not _plugin_ready():
		cb.call(false)
		return

	_cb = cb
	_earned_current = false

	if _rewarded_ad != null and _rewarded_ad.can_show_ad():
		_show_loaded_rewarded()
	else:
		_load_rewarded_ad()


func on_run_end() -> void:
	_runs += 1
	if no_ads:
		return
	if _runs % INTERSTITIAL_EVERY == 0:
		_plugin_show_interstitial()


func buy_remove_ads() -> void:
	if _plugin_billing_ready():
		_plugin_purchase(SKU_REMOVE_ADS)
	elif OS.is_debug_build():
		grant_remove_ads()


func grant_remove_ads() -> void:
	no_ads = true
	_save()


func _on_admob_initialized(_status: InitializationStatus) -> void:
	_initialized = true
	print("[Monetization] AdMob initialized.")
	_load_rewarded_ad()


func _load_rewarded_ad() -> void:
	if not _initialized or _loading or not _plugin_ready():
		return
	if _rewarded_ad != null and _rewarded_ad.can_show_ad():
		return

	_loading = true
	_load_callback = RewardedAdLoadCallback.new()
	_load_callback.on_ad_loaded = _on_rewarded_ad_loaded
	_load_callback.on_ad_failed_to_load = _on_rewarded_ad_failed_to_load
	_rewarded_loader = RewardedAdLoader.new()
	print("[Monetization] Loading real rewarded ad.")
	_rewarded_loader.load(REWARDED_ID, AdRequest.new(), _load_callback)


func _show_loaded_rewarded() -> void:
	if _rewarded_ad == null or not _rewarded_ad.can_show_ad():
		_load_rewarded_ad()
		return

	_reward_listener = OnUserEarnedRewardListener.new()
	_reward_listener.on_user_earned_reward = _on_user_earned_reward
	_rewarded_ad.show(_reward_listener)


func _on_rewarded_ad_loaded(ad: RewardedAd) -> void:
	_loading = false
	_rewarded_ad = ad
	_content_callback = FullScreenContentCallback.new()
	_content_callback.on_ad_dismissed_full_screen_content = _on_rewarded_ad_dismissed
	_content_callback.on_ad_failed_to_show_full_screen_content = _on_rewarded_ad_failed_to_show
	_rewarded_ad.full_screen_content_callback = _content_callback
	print("[Monetization] Rewarded ad loaded.")
	if _cb.is_valid():
		_show_loaded_rewarded()


func _on_rewarded_ad_failed_to_load(error: LoadAdError) -> void:
	_loading = false
	print("[Monetization] Rewarded ad failed to load: ", error.message)
	if _cb.is_valid():
		reward_failed()


func _on_user_earned_reward(_item: RewardedItem) -> void:
	_earned_current = true
	reward_earned()


func _on_rewarded_ad_dismissed() -> void:
	if not _earned_current:
		reward_failed()
	_destroy_rewarded_ad()
	_load_rewarded_ad()


func _on_rewarded_ad_failed_to_show(error: AdError) -> void:
	print("[Monetization] Rewarded ad failed to show: ", error.message)
	reward_failed()
	_destroy_rewarded_ad()
	_load_rewarded_ad()


func _destroy_rewarded_ad() -> void:
	if _rewarded_ad != null:
		_rewarded_ad.destroy()
		_rewarded_ad = null
	_earned_current = false


## Called only after AdMob confirms the user earned the reward.
func reward_earned() -> void:
	if _cb.is_valid():
		var callback := _cb
		_cb = Callable()
		callback.call(true)


## Called when loading/showing fails or the user closes without earning.
func reward_failed() -> void:
	if _cb.is_valid():
		var callback := _cb
		_cb = Callable()
		callback.call(false)


func _plugin_ready() -> bool:
	return (
		OS.get_name() == "Android"
		and Engine.has_singleton("PoingGodotAdMob")
		and Engine.has_singleton("PoingGodotAdMobRewardedAd")
	)


func _plugin_show_interstitial() -> void:
	# No interstitial ad unit has been created yet.
	pass


func _plugin_billing_ready() -> bool:
	return false


func _plugin_purchase(_sku: String) -> void:
	pass
