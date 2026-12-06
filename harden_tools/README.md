# Hardening the digital logic

## Note
Files taken from https://github.com/TinyTapeout/tt-support-tools, edited for our usage to do local hardening with custom size and pin placement of the digital RTL logic.

## Setup
```
pip install -r requirements.txt
```

## Hardening
Ensure `PDK_ROOT` is set to the appropriate path and `PDK` is set to gf180mcuD.
Then run `make` from this directory.

## Modifying
To customize this, change the `"custom"` size to desired tile size in `tech/gf180mcuD/tile_sizes.yaml`, and edit the `tech/gf180mcuD/def/generate_def.py` as needed to generate `tt_block_custom_pgvdd.def` that matches desired pin locations.

Also update the digital top level `tt_um_modulator_info.yaml`'s `top_module` and `source_files` properties as needed.

(Currently the digital top level `yaml` file name is hardcoded and should be changed in the future if we get around to it. Or alternatively directly use OpenLane and a `cfg` file to specify pin location, but we didn't realize that was the easier route until after having edited all the files in this repo to match our needs lol)