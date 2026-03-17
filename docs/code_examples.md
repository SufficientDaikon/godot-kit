# Code Examples – major framework changes

This document collects before/after snippets for each of the big “K‑script” refactors
that shipped with the handoff.  Each section shows:

* **Old** (pre‑Kscript) pattern – what most of the game code looked like before the
  new module was introduced.
* **New** K‑script API – the current, centralized approach.
* A brief note on why the old way was brittle and how the new one improves things.

---

## 1. Centralised economy / gold spending

### Before

Gold was read/modified inline wherever a purchase occurred:

```gdscript
# turrets/shop/etc.
var cost = 50
if GameData.Gold >= cost:
    GameData.Gold -= cost              # direct mutation
    $GoldLabel.text = str(GameData.Gold)
else:
    $Popup.show("Not enough gold")
```

Different callers duplicated the check, failed to emit UI events, and sometimes
forgot to guard against negative balances.

### After

All currency logic goes through an autoloaded `KEconomy` singleton:

```gdscript
# any script
if KEconomy.spend(cost, &"turret_build"):
    # spend succeeded – UI listens to KEconomy.gold_changed signal
else:
    # failure event already fired; no further bookkeeping needed
```

`KEconomy` also provides `earn()`, `can_spend()`, and emits Kore events so
labels/analytics/save systems react automatically.

> **Why the change?**  
> Decentralised gold code was error‑prone and hard to audit.  Centralising
> spending prevents overspend bugs, consolidates reason strings, and decouples
> UI from game logic.

---

## 2. Interest‑calculation bug

### Before

Interest was applied manually by several callers (usually `RoundFlow`), and the
formula ensured at least one coin was granted even when the rate was zero:

```gdscript
func _apply_interest_old():
    # old code lived in GameScene or RoundFlow
    var amt = max(1, floor(GameData.Gold * GameData.interest))
    GameData.Gold += amt
    # …emit signals…
```

This meant `interest = 0.0` still produced +1 gold; negative rates behaved
nonsensically.

### After

`KEconomy.apply_interest()` encapsulates the logic and guards against
zero/negative rates:

```gdscript
func apply_interest() -> int:
    var rate: float = GameData.interest
    if rate <= 0.0:
        return 0
    var interest_amount: int = roundi(float(GameData.Gold) * rate)
    if interest_amount <= 0:
        return 0
    GameData.Gold += interest_amount
    gold_changed.emit(GameData.Gold, interest_amount, &"interest")
    _kore_emit(&"gold_interest", { "amount": interest_amount, "rate": rate })
    return interest_amount
```

`KRoundFlow.end_wave()` simply calls this; callers no longer need to re‑implement
or re‑remember the formula.

> **Why the change?**  
> Centralising and tightening the formula fixes the “max‑1 bug”, makes tests
> possible, and eliminates duplicated code.

---

## 3. Upgrade rolling / picking / reroll / stack mode

### Before

Every upgrade UI rolled its own offers and applied them directly to turret
arrays:

```gdscript
# UpgradeUI.gd (pre‑KUpgrades)
func _roll_upgrades():
    offers.clear()
    for i in 3:
        var rarity = randf() < 0.6 ? "common" :
                     (randf() < 0.75 ? "rare" : "mythic")
        var pool = $Pools.get_node(rarity)
        var idx = randi_range(0, pool.get_child_count() - 1)
        var up = pool.get_child(idx).duplicate()
        offers.append(up)
    _display_offers(offers)
end

func _on_offer_selected(index):
    var up = offers[index]
    if up.colour == "Blue":
        TurretData.BlueTurretUpgrades.append(up)
    # …similar logic for Red/Green/Nexus…
```

Reroll cost and stack‑mode logic were tangled in the UI as well.

### After

`KUpgrades` provides a simple API; the UI becomes a presentation layer:

```gdscript
var offers = KUpgrades.roll(3)           # weighted rarity, fresh colour
# …display `offers` …

# player picks slot 0
KUpgrades.pick(0)

# user taps reroll button
if KUpgrades.reroll():
    rerollCost = KUpgrades.get_reroll_cost()

# to switch to “omega” (all‑turret) stacking:
KUpgrades.set_stack_mode(&"OMEGA")
```

The singleton handles cost doubling, gold checks (using KEconomy when available),
the PER_TURRET vs OMEGA target logic, and emits `offers_rolled`/`upgrade_picked`
signals.

> **Why the change?**  
> Previously every upgrade screen re‑implemented the same random‑draw and
> application rules.  Bugs crept in when reroll cost reset or stacking behaviour
> changed.  `KUpgrades` consolidates the rules, making the UI testable and DMA‑able.

---

## 4. Round flow and `advance_upgrade`

### Before

Flow state lived in `SceneHandler` or `GameScene` and upgrade‑count management
was manual:

```gdscript
# GameScene.gd
func start_upgrade_phase():
    upgrades_remaining = GameData.Gates
    show_upgrade_ui()

func _on_upgrade_picked():
    upgrades_remaining -= 1
    if upgrades_remaining == 0:
        goto_level_select()
```

Different scenes had to replicate gate‑count logic; a missing decrement meant
players could get stuck.

### After

`KRoundFlow` is a tiny state‑machine autoload:

```gdscript
KRoundFlow.enter_upgrade(GameData.Gates)   # sets _upgrades_remaining
# …
if not KRoundFlow.advance_upgrade():      # returns false when gates exhausted
    KRoundFlow.pick_level()
```

`advance_upgrade()` emits an `upgrade_advance` event when picks remain and
transitions to `LEVEL_SELECT` automatically when they don’t.

> **Why the change?**  
> Centralising phase transitions removes leaked state, eliminates off‑by‑one
> errors, and keeps all flow changes in one testable module.

---

## 5. Save versioning & upgrade serialization

### Before

The save code simply dumped a handful of fields; schema changes broke old runs:

```gdscript
func save_run_old():
    var data = {
        "gold": GameData.Gold,
        "level": GameData.Level,
        "blue_upgrades": TurretData.BlueTurretUpgrades
    }
    var f = FileAccess.open("user://save.json", FileAccess.WRITE)
    f.store_string(JSON.stringify(data))
```

`load_run` assumed the same structure and crashed if fields were renamed/removed.

### After

`SaveManager` tags every file with a `version` constant and migrates or bails
when it doesn’t match:

```gdscript
const SAVE_PATH := "user://run_save.json"
const SAVE_VERSION := 2

func save_run() -> void:
    var data := {
        "version": SAVE_VERSION,
        "gold": GameData.Gold,
        "level": GameData.Level,
        "gates": GameData.Gates,
        "interest": GameData.interest,
        "blue_upgrades": _serialize_upgrades(TurretData.BlueTurretUpgrades),
        # …remaining fields…
    }
    FileAccess.open(SAVE_PATH, FileAccess.WRITE).store_string(JSON.stringify(data, "\t"))

func load_run() -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        return false
    var json = JSON.new()
    if json.parse(FileAccess.open(SAVE_PATH).get_as_text()) != OK:
        return false
    var d: Dictionary = json.data
    if d.get("version", 0) != SAVE_VERSION:
        delete_save()          # incompatible – drop it
        return false
    GameData.Gold = d.get("gold", 0)
    # …restore other scalars…
    TurretData.BlueTurretUpgrades =
        _deserialize_upgrades(d.get("blue_upgrades", []))
    # …
    return true
```

Helpers `_serialize_upgrades`/`_deserialize_upgrades` convert `Upgrade` nodes to
script paths, allowing the saved run to reconstruct arbitrary upgrade instances.

> **Why the change?**  
> Versioning prevents corrupting players’ progress when the data model evolves.
> Serialization helpers isolate the ugly repeating logic from the rest of the
> codebase.

---

## 6. Stats refactor (dictionary → typed resource)

### Before

Enemy, turret and other gameplay code treated stats as untyped dictionaries:

```gdscript
# Enemy.gd (pre‑refactor)
var stats = EnemyData.get_stats(enemy_type)   # returns Dictionary
health = stats["health"]
damage = stats["damage"]
move_speed = stats["moveSpeed"]

func _on_hit(dmg):
    current_health -= dmg
```

Turret logic dug into `TurretData.data[myType]["stats"]["range"]` etc.  Missing
keys caused runtime errors and IDEs offered no autocompletion.

### After

A `CharacterStats` class/resource holds typed properties; data single‑sources
return that object.

```gdscript
# character_stats.gd (example resource)
extends Resource
class_name CharacterStats
@export var health: int = 1
@export var damage: int = 1
@export var attack_speed: float = 1.0
@export var range: float = 100.0
# …etc…

# EnemyData.gd
var data := {
    "BlueTank": preload("res://Data/BlueTankStats.tres") as CharacterStats,
    # …
}

func get_stats(enemy_type: String) -> CharacterStats:
    return data.get(enemy_type, CharacterStats.new())

# usage
var stats: CharacterStats = EnemyData.get_stats(self.enemy_type)
health = stats.health
move_speed = stats.move_speed
```

Scripts can now declare `var stats: CharacterStats` and rely on static typing,
auto‑complete, and early errors.  Turrets and enemies share the same `CharacterStats`
type, simplifying cross‑system logic.

> **Why the change?**  
> Typed stats eliminate the “magic string” problem, produce better editor tooling,
> and make large refactors (adding `armor`, renaming `damage` etc.) safe.

---

These before/after snippets should make it easy for incoming developers to
understand how the core gameplay framework has been cleaned up by the K‑script
modules.  When in doubt, look at the singleton’s source in
`addons/kore/modules/...` for the current implementation.
``` 