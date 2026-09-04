# UzKeyboard 概觀

Godot 4 螢幕虛擬鍵盤：以 `Control` + GDScript 實作。鍵盤只負責顯示與轉發按鍵；**組字、候選、字典**都在可抽換的語言包裡。v0.1 附台灣注音包（繁體候選）。

遊戲不綁 `LineEdit`：選字後透過 `on_commit(text)` 交給專案自行附加。

## 概念

三層分開，避免把某一語言的規則寫進 UI 或索引：


| 層                            | 角色                                                                                                    |
| ---------------------------- | ----------------------------------------------------------------------------------------------------- |
| **索引 Autoload** `UZKeyboard` | 載入核心類別、依名稱載入語言包、註冊語言腳本。其他腳本只認這個名稱，不認索引檔路徑。                                                            |
| **鍵盤 Control**               | `@export lang_pack` 指定 `langs/{name}`；依語言 `get_layout()` 動態產生按鍵與候選；轉發 `key_id`；呼叫 commit / backspace。 |
| **語言包 Lang pack**            | `langs/{name}/register.gd` 向索引註冊。實作組字緩衝、查字典、回傳 composition / candidates。                              |


語言不知道按鈕長什麼樣；鍵盤與索引不知道「聲母／介音／韻母」。之後加拼音再放一個 `langs/pinyin/`，不必改 Control 或索引。

```mermaid
flowchart LR
  export["lang_pack export"] -->|"load_lang_pack"| idx[Index]
  idx --> reg["langs/name/register.gd"]
  tap[KeyButton] -->|"key_id"| kb[KeyboardControl]
  kb -->|"handle_key"| lang[Lang]
  lang --> dict[LangDict]
  lang -->|"composition candidates layout"| kb
  kb --> cands[CandidateBar]
  kb -->|"on_commit text"| game[GameCallback]
```





## 邏輯



### 啟動

1. 啟用外掛後，Autoload `UZKeyboard`（`index_uzkeyboard.gd`）在 `_ready` 呼叫 `index()`。
2. 用 `G.load_script` 載入 `Keyboard` / `Lang` / `Candidates`。此時尚未載入任何語言。
3. 若場景有 `UREQ`，再 `gbind` 一份索引，方便走 UREQ；沒有 UREQ 時 Autoload 仍可直接用。
4. 場景實例化 `scenes/uzkeyboard.tscn`（根節點只有一個 Control）。Inspector 設 `lang_pack`（例如 `zhuyin`）。
5. Control `_ready`：`load_lang_pack(lang_pack)` → `langs/{name}/register.gd` 的 `register(index)` → `set_lang`。`_setup_ui()` 用程式長出組字列、候選宿主、按鍵區、功能列。



### 一次按鍵

1. 語言鍵：`lang.handle_key(key_id)` → `{ composition, candidates, commit? }`。
2. 鍵盤更新組字 Label、重建候選按鈕。
3. 若有 `commit`，呼叫 `on_commit`。
4. 點候選：`lang.select(index)` → 字串 → `on_commit`，並清空組字。
5. 退格：組字非空則 `lang.backspace()`；已空則 `on_backspace`（讓遊戲刪已送出的字）。
6. 清除只清組字；隱藏只設 `visible`。

功能鍵（退格 / 隱藏）由鍵盤殼產生，不進語言 layout。語言 layout 可另含 `kind: fn`（例如注音包的「空白」）。

### 語言介面（duck-typed）

語言包**不必** `extends` `uzkeyboard_lang.gd`。該檔只是方法清單參考。鍵盤以 `has_method` 呼叫，缺方法則略過：

- `get_id()` / `get_layout()` — layout 為列的陣列，每鍵 `{ id, label, kind }`，`kind` 為 `char` | `tone` | `fn`。
- `handle_key(key_id)` → `{ composition, candidates, commit? }`
- `get_composition()` / `get_candidates()`
- `select(index)` → 要送出的字串
- `backspace()` / `clear()`
- 可選：`load_dict(path)` / `set_opts(dict)`

`id` 用穩定名稱（如 `&"b"`、`&"tone_3"`），畫面標籤才是 `ㄅ`、`ˇ`。

### 語言包慣例

`langs/{pack_name}/register.gd`：

```gdscript
func register (index) -> StringName :
	# G.load_script 本包語言腳本
	# index.import_lang_script(id, script)
	return id
```

索引只認資料夾名與 `register.gd`，不內建任何語言 id。

### 注音包（v0.1）

`langs/zhuyin/`：

- 大千 26 鍵位置，標籤為注音符號。
- 組字槽順序：**聲母 → 介音 → 韻母 → 聲調**。不合順序的鍵忽略。
- 字典 JSON：`大千 keycode → 字串陣列`（例如 `2j6` → `毒`）。組字列仍顯示注音；查詢前把注音轉成 keycode。有聲調則精確查；無聲調則合併該音節各調（keycode 後綴 `6/3/4/7`）。
- 空白：有候選則選第一個；組字空則 `commit` 一個空白字元。
- 預設表：`langs/zhuyin/data/bpmf.json`（由同目錄 `bpmf.cin` 以 `langs/zhuyin/tools/cin_to_json.py` 轉出，可 `load_dict` 換成其他 keycode 表）。



### 送出 API

鍵盤 Control：

```gdscript
keyboard.lang_pack = &"zhuyin"           # 或 Inspector；_ready 時載入包
keyboard.set_commit_handler(func (text : String) : ...)
keyboard.on_backspace = func () : ...   # 組字已空仍退格
keyboard.set_lang(&"zhuyin")             # 包已註冊後可再切
keyboard.register_lang(&"pinyin", some_script)
keyboard.show_keyboard() / hide_keyboard()
```

範例：`_test/test_uzkeyboard.tscn` 在實例上設 `lang_pack = zhuyin`，commit 接到 Label，不內建 LineEdit。

## 結構

```
addons/uzkeyboard/
  plugin.cfg
  addon_uzkeyboard.gd          # EditorPlugin：註冊 Autoload UZKeyboard
  overview.md
  scripts/
    index_uzkeyboard.gd        # Autoload 索引（核心類別 + 語言表）
    uzkeyboard.gd              # 鍵盤 Control：@export lang_pack + 動態 UI
    uzkeyboard_lang.gd         # 語言方法清單參考 (不必繼承)
    uzkeyboard_candidates.gd   # 候選按鈕重建（無 Control 子類）
  langs/
    zhuyin/
      register.gd
      uzkeyboard_lang_zhuyin.gd
      uzkeyboard_dict_zhuyin.gd
      data/
        bpmf.cin               # 大千 keycode 字表來源
        bpmf.json              # 執行期字典 (keycode → 字)
      tools/
        cin_to_json.py         # cin → json
  scenes/
    uzkeyboard.tscn            # 僅根 Control；子節點由腳本產生
  _test/
    test_uzkeyboard.tscn       # lang_pack = zhuyin
    test_uzkeyboard.gd         # @export 接 Label / 鍵盤
```

索引公開：`Keyboard`、`Lang`、`Candidates`，以及 `load_lang_pack` / `import_lang_script` / `get_lang_script` / `new_lang`。語言腳本以 `G.load_script` 載入，**不用** `preload`。UI 不用 `@onready` / `$path`。

## 範圍（v0.1）

有：螢幕鍵盤、注音語言包、繁體候選、callback 送出、可換語言介面。

沒有：拼音實作、實體鍵盤 IME、簡體、詞聯想、系統 IME 取代、內建 LineEdit 綁定。