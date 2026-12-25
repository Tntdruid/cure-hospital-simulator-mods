# Mods for CURE - A Hospital Simulator

Unofficial mods for [CURE - A Hospital Simulator](https://store.steampowered.com/app/2786550/CURE_A_Hospital_Simulator/).
They run on [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) and change values in memory only, so no game files are modified.
Not affiliated with or supported by the developers of the game.

## CureBalance

| | Game | With the mod |
|---|---|---|
| Hospital levels | $500 (level 2) to $46,000 (level 20) | 25 % cheaper |
| Employee inventory | 3 to 10 items | 50 % more |
| Kelly, the first nurse | hospital level 6 | hospital level 1 |

Every number can be changed in `config.lua`. Wages, hiring costs, movement speed, pause length and the unlock level of
all 12 employees can be changed there too.

### Install

1. Back up your saves: `%LOCALAPPDATA%\Cure\Saved\SaveGames`.
2. Download `UE4SS_v4.0.0.zip` from the [UE4SS releases](https://github.com/UE4SS-RE/RE-UE4SS/releases/tag/v4.0.0) and
   unpack it into `Cure\Binaries\Win64` inside the game folder, so `dwmapi.dll` is next to `Cure-Win64-Shipping.exe`.
3. Download `CureBalance` from the [releases](../../releases) and unpack it into `Cure\Binaries\Win64\ue4ss\Mods`.
4. Add this line at the top of `ue4ss\Mods\mods.txt`:

   ```
   CureBalance : 1
   ```

5. Start the game.

### Settings

Edit `ue4ss\Mods\CureBalance\config.lua` and restart the game. `1.0` is unchanged, `0.75` is 25 % less, `1.5` is 50 % more.

```lua
EmployeeUnlockLevel = {
    Kelly = 1,
    Stan = 1,
},
```

### Uninstall

Set `CureBalance : 0` in `mods.txt`. To turn off all mods, rename `Cure\Binaries\Win64\dwmapi.dll`.

### Good to know

- Made for the Early Access version of December 2026 (Unreal Engine 5.5.4). A game update can break the mod.
- Co-op is not tested. Only use mods with friends who agree to it.
- If something goes wrong, look for `[CureBalance]` in `ue4ss\UE4SS.log`.

## Development

- `CureDev` runs `run.lua` from its own folder inside the running game and writes `out.txt`. It is a development tool:
  it executes any script placed there, so do not install it for normal play.
- Tests need Lua 5.4 and run from the repository root: `lua tools/test_balance.lua` and `lua tools/test_dev.lua`.

## License

MIT
