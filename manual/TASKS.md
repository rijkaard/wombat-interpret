# Manual Step-2 Re-run — Tasks

## Flagged for Manual Review

### `fill_container` — 4 functions disambiguated with _1/_2/_3/_4 suffixes

These four functions all do "fill a container" work but are in separate scripts. They were given numeric suffixes to avoid inheritance conflicts. The actual semantics may differ enough to warrant distinct names:

| Key | Temp name | Inherits |
|-----|-----------|---------|
| `conttest.Q4P6` | `fill_container_1` | (none significant) |
| `fillcontainer.Q4JX` | `fill_container_2` | sndfx → sk_table → globals |
| `fillcontainerwithfurniture.Q4JX` | `fill_container_3` | furniture → itemmanip → sndfx → ... |
| `itemmanip.Q4DV` | `fill_container_4` | sndfx → sk_table → globals |

Conflict: `fillcontainerwithfurniture` inherits from `itemmanip` — both had `fill_container`, which would hide the parent.

### `get_caster` — 2 functions disambiguated with _1/_2 suffixes

| Key | Temp name | Note |
|-----|-----------|------|
| `globals.Q4RM` | `get_caster_1` | parent definition |
| `spelskil.Q4BB` | `get_caster_2` | spelskil inherits from globals via sndfx → sk_table |

Conflict: `spelskil` inherits from `globals` — having the same name at both levels hides the parent's version.

---

## Done

- [x] round-2 naming agents run (63 batches, fresh from Q-coded originals)
- [x] critique pass (41 batches)
- [x] `renames-2-critiqued.json` compiled (1520 entries, 55 critique changes)
- [x] conflict check: 4 inheritance conflicts found and resolved
- [x] rounds 1+2 applied to `manual/scripts/` (including signature patching)
- [x] rounds 3–9 applied to `manual/scripts/`
