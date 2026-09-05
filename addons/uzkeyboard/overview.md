# UzKeyboard 概觀

Godot 4 螢幕虛擬鍵盤：以 `Control` + GDScript 實作。鍵盤轉發按鍵與組字狀態；**畫面**在可抽換的 View 裡；**組字、候選、字典**都在可抽換的語言包裡。v0.1 附台灣注音包（繁體候選）。

遊戲不綁 `LineEdit`：選字後透過 `on_commit(text)` 交給專案自行附加。

## 概念

層分開，避免把某一語言的規則寫進 UI 或索引，也避免把控件型別寫進鍵盤邏輯：


| 層                            | 角色                                                                                                    |
| ---------------------------- | ----------------------------------------------------------------------------------------------------- |
| **索引 Autoload** `UZKeyboard` | 載入核心類別、依名稱載入語言包、註冊語言腳本。其他腳本只認這個名稱，不認索引檔路徑。                                                            |
| **鍵盤 Control**               | `@export lang_pack` 指定 `langs/{name}`；把 layout / composition / candidates 交給 View；依 `key_id` 呼叫語言或殼層鍵；`on_commit`。 |
| **View**                     | 組字 / 候選 / 按鍵可分三個物件或同一物件。有對應方法才呼叫。未指定則用 `ViewDefault` 動態產生 UI。                                         |
| **語言包 Lang pack**            | `langs/{name}/register.gd` 向索引註冊。實作組字緩衝、查字典、回傳 composition / candidates。                              |


語言不知道按鈕長什麼樣；鍵盤與索引不知道「聲母／介音／韻母」。之後加拼音再放一個 `langs/pinyin/`，不必改 Control 或索引。自訂排版只換 View，不必改語言包。

```mermaid
flowchart LR
  export["lang_pack export"] -->|"load_lang_pack"| idx[Index]
  idx --> reg["langs/name/register.gd"]
  tap[KeyUI] -->|"on_key key_id"| kb[KeyboardControl]
  kb -->|"reserved ids"| shell[backspace_clear_hide]
  kb -->|"other ids"| lang[Lang]
  lang --> dict[LangDict]
  lang -->|"composition candidates layout"| kb
  kb -->|"set_text"| comp[composition_view]
  kb -->|"set_candidates"| cand[candidates_view]
  kb -->|"bind_keys"| keys[keys_view]
  defView[ViewDefault] -.->|"slot unset or no method"| comp
  defView -.-> cand
  defView -.-> keys
  kb -->|"on_commit text"| game[GameCallback]
```





## 邏輯



### 啟動

1. 啟用外掛後，Autoload `UZKeyboard`（`index_uzkeyboard.gd`）在 `_ready` 呼叫 `index()`。
2. 用 `G.load_script` 載入 `Keyboard` / `Lang` / `View` / `ViewDefault` / `Candidates`。此時尚未載入任何語言。
3. 若場景有 `UREQ`，再 `gbind` 一份索引，方便走 UREQ；沒有 UREQ 時 Autoload 仍可直接用。
4. 場景實例化 `scenes/uzkeyboard.tscn`（根節點只有一個 Control）。Inspector 設 `lang_pack`（例如 `zhuyin`）。可選：指定 `composition_view` / `candidates_view` / `keys_view`。
5. Control `_ready`：`_ensure_views()`（缺方法的槽共用一個 `ViewDefault` 子節點）→ `load_lang_pack(lang_pack)` → `register(index)` → `set_lang` → `bind_keys`（語言 layout 加上殼層鍵）。


### 一次按鍵

1. View 呼叫 `on_key(key_id)`。
2. 殼層 id（`backspace` / `clear` / `hide`）由鍵盤處理，不進語言。其餘 → `lang.handle_key(key_id)` → `{ composition, candidates, commit? }`。
3. 鍵盤 `set_text`、`set_candidates`（有方法的 View 才呼叫）。
4. 若有 `commit`，呼叫 `on_commit`。
5. 點候選：`lang.select(index)` → 字串 → `on_commit`，並清空組字。
6. 退格：組字非空則 `lang.backspace()`；已空則 `on_backspace`（讓遊戲刪已送出的字）。
7. 清除只清組字；隱藏只設 `visible`。

殼層鍵由鍵盤併入 `bind_keys` 的 layout（`kind: fn`），與語言鍵同一條 `on_key`。語言 layout 可另含 `kind: fn`（例如注音包的「空白」，id 為 `space`，不是殼層 id）。

### 語言介面（duck-typed）

語言包**不必** `extends` `uzkeyboard_lang.gd`。該檔只是方法清單參考。鍵盤以 `has_method` 呼叫，缺方法則略過：

- `get_id()` / `get_layout()` — layout 為列的陣列，每鍵 `{ id, label, kind }`，`kind` 為 `char` | `tone` | `fn`。
- `handle_key(key_id)` → `{ composition, candidates, commit? }`
- `get_composition()` / `get_candidates()`
- `select(index)` → 要送出的字串
- `backspace()` / `clear()`
- 可選：`load_dict(path)` / `set_opts(dict)`

`id` 用穩定名稱（如 `&"b"`、`&"tone_3"`），畫面標籤才是 `ㄅ`、`ˇ`。語言包不要使用殼層保留 id：`backspace`、`clear`、`hide`。

### View 介面（duck-typed）

View **不必** `extends` `uzkeyboard_view.gd`。三個 `@export` 可指向不同 Node，或同一個 Node 實作多個方法。只在 `has_method` 時呼叫：

- `set_text(txt)` — 組字
- `set_candidates(arr, on_select)` — `on_select(index)`
- `bind_keys(layout, on_key)` — 語言列加上殼層列；`on_key(key_id)`。可動態產生按鍵，或綁場景既有按鈕。

未指定或沒有對應方法的槽，由鍵盤建立的 `ViewDefault` 接手。可混用（例如只自訂 `keys_view`）。`ViewDefault` 依被呼叫的方法懶長子樹，不改鍵盤根節點 anchors。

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
# 可選 View（缺方法則該槽走 ViewDefault）
keyboard.composition_view = some_node   # set_text
keyboard.candidates_view = some_node    # set_candidates
keyboard.keys_view = some_node          # bind_keys
```

範例：`_test/test_uzkeyboard.tscn` 在實例上設 `lang_pack = zhuyin`，commit 接到 Label，不內建 LineEdit。不指定 View 時外觀與先前動態 UI 相同。

## 結構

```
addons/uzkeyboard/
  plugin.cfg
  addon_uzkeyboard.gd          # EditorPlugin：註冊 Autoload UZKeyboard
  overview.md
  scripts/
    index_uzkeyboard.gd        # Autoload 索引（核心類別 + 語言表）
    uzkeyboard.gd              # 鍵盤 Control：lang_pack + View 轉發
    uzkeyboard_lang.gd         # 語言方法清單參考 (不必繼承)
    uzkeyboard_view.gd         # View 方法清單參考 (不必繼承)
    uzkeyboard_view_default.gd # 預設動態 UI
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
    uzkeyboard.tscn            # 僅根 Control；未指定 View 時由 ViewDefault 長子節點
  _test/
    test_uzkeyboard.tscn       # lang_pack = zhuyin
    test_uzkeyboard.gd         # @export 接 Label / 鍵盤
```

索引公開：`Keyboard`、`Lang`、`View`、`ViewDefault`、`Candidates`，以及 `load_lang_pack` / `import_lang_script` / `get_lang_script` / `new_lang`。語言腳本以 `G.load_script` 載入，**不用** `preload`。UI 不用 `@onready` / `$path`。

## 範圍（v0.1）

有：螢幕鍵盤、注音語言包、繁體候選、callback 送出、可換語言介面、可抽換 View。

沒有：拼音實作、實體鍵盤 IME、簡體、詞聯想、系統 IME 取代、內建 LineEdit 綁定。
