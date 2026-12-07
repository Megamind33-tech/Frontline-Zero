# Open-source foundation audit

**Status:** OpenVic adopted as a pinned Git submodule; see [OPENVIC_INTEGRATION.md](OPENVIC_INTEGRATION.md)  
**Existing branch:** `empire-strategy-foundation`  
**Historical world:** not yet populated; no fictional provinces or invented powers are approved

## Decision

Do not use Frontline Zero's prototype geography, faction names, or placeholder strategic map as the world foundation. The illustrative strategic map scene and its documentation have been removed from this branch.

Treat Frontline Zero as a possible source of tactical-combat technology only. It is not the strategic-game codebase decision.

The strongest candidate to investigate as the primary game foundation is **OpenVic** (`OpenVicProject/OpenVic`). It is a native Godot grand-strategy project and currently targets Godot 4.7.2, matching the existing Godot toolchain. Its source contains a province map view, shader-based province selection/highlighting, map modes, UI systems, and a separate C++ simulation GDExtension.

OpenVic is MIT-licensed, not GPL. MIT is permissive and allows commercial adaptation with preservation of its copyright and license notice. We may license our own original project under GPLv3 if that is the chosen public-source policy, while retaining third-party notices and respecting every dependency and asset license.

OpenVic is now pinned as a Git submodule at `third_party/OpenVic`, commit `d035891063a6925021fc36f9eaa0e00456b32774`. This is a reproducible upstream dependency, not a wholesale merge or a claim that it has been adapted to our campaign. Its current documented build presets are Windows, Linux and macOS; Android support for its C++ GDExtension is not established by the inspected build instructions. Its map and simulation code also have dependencies on OpenVic-specific C++ singletons and data formats. A mobile build and dependency audit are mandatory before shipping it as the production base.

## Candidate assessment

| Candidate | License / engine | Reusable value | Main risk |
|---|---|---|---|
| OpenVic | MIT; Godot 4.7.2 + C++ GDExtension | Grand-strategy UI, province map rendering/selection, simulation architecture, data-driven systems | Android extension build unverified; code coupled to OpenVic simulation and Victoria 2 data conventions |
| OpenGS | MIT; Godot 4.6 | 3D strategy map, province selection, map modes, dynamic borders, in-game province editor | Upgrade to Godot 4.7.2 required; asset and resource-folder licensing needs separate review; no Android validation found |
| Freeciv / OpenRA / Widelands | GPL-family; native non-Godot stacks | Reference implementations for economy, diplomacy, RTS simulation and multiplayer patterns | Not drop-in Godot projects; porting their engines would be a major rewrite and add integration complexity |
| Natural Earth | Public-domain geographic data | Coastlines, land, rivers, lakes, terrain features and general geographic reference | Modern geographic dataset, not a source of historically accurate 1700–1815 political boundaries |

## Recommended architecture

1. **Strategic world layer:** Build on a proven Godot grand-strategy map architecture. Prototype OpenVic's map pipeline in isolation first; compare its mobile feasibility with a lightweight native-Godot implementation informed by OpenGS.
2. **Geography:** Use Natural Earth only for base physical geography and suitable modern reference layers. Record dataset version, source and processing steps.
3. **Historical scenario data:** Keep time-dependent historical entities separate from physical geography. Each province/region must have sourced boundaries, historical name variants, polity/control relationships, local political authority, population evidence, and a confidence/source note. Do not derive 18th-century borders from modern national boundaries.
4. **Simulation:** Keep economy, trade, diplomacy, internal resistance, autonomy, military logistics and political legitimacy in data-driven systems, independent of map rendering.
5. **Tactical battles:** Keep Frontline Zero's battle prototype isolated as a possible tactical module. Integrate it only through a defined battle-state contract after its reusable code, assets and notices are audited.
6. **Persistence and multiplayer:** Use a server-authoritative simulation. The client renders state and sends commands; it does not decide authoritative world outcomes.
7. **Mobile gate:** Before selecting the final codebase, produce a minimal Android export with map rendering, province picking, data loading and one simulation tick. Measure memory, frame time and startup on a real Android device.

## Licensing policy

- Keep a third-party inventory with repository URL, exact commit, license, asset license, notices and modifications.
- MIT code: preserve copyright and license notices.
- GPL code: if incorporated into a combined derivative work, comply with the applicable GPL version and source-distribution obligations. A public repository alone does not automatically satisfy every GPL obligation.
- Assets and datasets must be reviewed independently from their repository's code license.
- Never assume a repository's README license covers every asset, dependency, submodule or externally hosted resource.
- Do not copy proprietary Victoria 2 data or assets into this project. OpenVic's own project documentation describes its data-loading approach; our historical scenario must use independently sourced, redistributable material.

## Historical integrity gates

- No placeholder country names, invented empires, or abstract provinces presented as historical fact.
- Natural Earth physical geography is not historical political geography.
- Local polities and communities must be represented as political actors with agency, sovereignty/autonomy states and resistance/independence pathways.
- Each scenario date and territorial/control dataset must have a documented source and uncertainty record.
- The campaign start date, theatre and playable powers must be taken from the approved game bible, not guessed from the map prototype.

## Next implementation sequence

1. Recover and re-read the approved game bible; lock start date, map scope and scenario roster.
2. Audit OpenVic's Android build path, C++ GDExtension dependencies, data formats and all asset/dependency licenses.
3. Run a clean OpenVic desktop build and Android proof-of-concept before choosing it as the production base.
4. Build a data-only global geography prototype using appropriately licensed physical map data; no historical political claims until verified scenario data is ready.
5. Make a documented base-selection decision: OpenVic adaptation, OpenGS map component adaptation, or a clean Godot implementation informed by both.
6. Only then replace the prototype tactical project's strategic layer or create a dedicated public game repository.

## Sources checked

- OpenVic: https://github.com/OpenVicProject/OpenVic
- OpenVic map view: https://github.com/OpenVicProject/OpenVic/blob/master/game/src/Systems/Session/Map/MapView.gd
- OpenGS: https://github.com/Thomas-Holtvedt/opengs
- Natural Earth terms: https://www.naturalearthdata.com/about/terms-of-use/
- Godot license: https://godotengine.org/license/

**Validation note:** OpenVic is pinned as a Git submodule, but has not yet been recursively cloned or built in a local working tree. This is not an Android compatibility certification. No upstream source files have been copied into the parent repository.
