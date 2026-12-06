# Development
* [DST Boss Health Scaling Mod](README.md)
* [CHANGELOG.md](CHANGELOG.md)
* [LICENSE.md](LICENSE.md)

Apache 2.0 licensed source code: https://github.com/GlenKPeterson/DST-Boss-Health-Scaling-Mod

DST Mod page on Steam: https://steamcommunity.com/sharedfiles/filedetails/?id=3851987580

## Installation
1. Create a folder called boss-health-scaling inside your …/DontStarveTogether/mods directory.
2. Copy the two files from the canvas into that folder.
3. Launch DST, open Mods → Client Mods, enable max_boss_health, and start any world.

On Linux that looks like (from the root directory of this project):
```bash
rm -rf ~/.steam/steam/steamapps/common/Don\'t\ Starve\ Together/mods/boss-health-scaling
mkdir -p ~/.steam/steam/steamapps/common/Don\'t\ Starve\ Together/mods/boss-health-scaling/images
cp -R ./src/* ~/.steam/steam/steamapps/common/Don\'t\ Starve\ Together/mods/boss-health-scaling/
```
Then restart DST.

## Editing Images
Edit them in gimp in imageSources/ then convert to tex:
```shell
docker run --rm \
  -v "$PWD:/data" \
  -w /data dstmodders/ktools:latest \
  ktech imageSources/BossHealthScaling512sq.png src/modicon.tex
```

## Debugging
Check ~/.klei/DoNotStarveTogether/<some-number>/Cluster_<another-number>/Master/server_log.txt for errors.

```lua
print(">>> boss-health-scaling <<< MODMAIN PRINT TEST")
GLOBAL.print(">>> boss-health-scaling <<< GLOBAL PRINT TEST")

local config, temp_options =
GLOBAL.KnownModIndex:GetModConfigurationOptions_Internal(modname, false)

print(">>> boss-health-scaling <<< CONFIG:", config, "TEMP:", temp_options)

local function printRecursive(tbl, indent, visited)
    indent = indent or ""
    visited = visited or {}

    -- Track this table reference to prevent infinite loops
    visited[tbl] = true

    for key, value in pairs(tbl) do
        if type(value) == "table" then
            print(indent .. tostring(key) .. " (table reference: " .. tostring(value) .. "):")

            -- Only recurse if we haven't visited this table reference yet
            if not visited[value] then
                printRecursive(value, indent .. "  ", visited)
            else
                print(indent .. "  [Circular Reference Detected]")
            end
        else
            -- Print primitive types (strings, numbers, booleans, etc.)
            print(indent .. tostring(key) .. ": " .. tostring(value))
        end
    end
end

local mobs = config[1].mobData

printRecursive(mobs, "", {})
print("----- end >>> boss-health-scaling test <<<")
```


## To Do:
