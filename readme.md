# FiveM Backdoor Scanner

## Usage

From console:
```
backdoor-scan
```

## Configuration

Add search patterns in `config.lua` (If you want more)

```lua
config.badStrings = {
    'globalThis[x("fubo")',
    'eval;globalThis[x("fubo")]'
}
```