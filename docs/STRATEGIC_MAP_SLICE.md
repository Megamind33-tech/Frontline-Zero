# First Strategic Scene — Province Command Map

**Branch:** `empire-strategy-foundation`  
**Engine:** Godot 4.7.2 / Compatibility renderer  
**Scene:** `godot/strategic_map.tscn`  
**Script:** `godot/src/strategic_map.gd`

## Purpose

Introduce the first playable strategic layer without replacing or destabilising the existing tactical RTS scene (`godot/main.tscn`). This is a deliberately separate scene and is not yet wired as the project's default startup scene.

## Bible alignment

- Uses the Bible's layered world model: this is a strategic province overview, not a giant 3D battle map.
- Shows internal governance pressures through legitimacy, resistance and local autonomy.
- Gives local political entities their own identity and agency; not every province is treated as empty or automatically owned by a colonial administration.
- Connects economic investment, recurring income and political decisions.
- Uses an illustrative West African theatre. Province geometry, population and values are prototype placeholders, not researched historical borders or statistics. They must be replaced by source-verified historical scenario data before a historical campaign is represented as factual.

## First-scene interactions

1. Select any of five abstract provinces on the map.
2. Inspect administration, local polity, status, population, income, development, legitimacy, resistance pressure and autonomy.
3. Invest in infrastructure (£40): increases development and recurring income.
4. Political reform (£20): improves legitimacy and reduces resistance pressure.
5. Negotiate a local compact (£15): increases autonomy and legitimacy while reducing resistance pressure.
6. Advance a month: collect income from provinces administered by the player's authority and update the campaign date.

## Deliberate boundaries

- This is a local UI/gameplay prototype, not a persistent online simulation.
- It does not yet save strategic state, simulate offline time, run AI diplomacy, model external imperial competition, or connect province ownership to tactical battle outcomes.
- It does not alter `project.godot` or the existing tactical entry scene.
- Do not call the prototype numbers or abstract map historically accurate.
- Next slice: extract province state into a testable model, add save/load and a second faction's external pressure, then connect a selected province to a tactical battle instance.

## Validation status\n\nFiles are committed to the feature branch, but this scene has **not yet been executed in Godot**. Treat it as an implementation draft until Godot 4.7.2 parser, scene-startup, interaction and Android landscape checks pass. Do not claim runtime validation from the existing tactical-scene test results.\n\n## Open in Godot

Open the repository's `godot/` project in Godot 4.7.2, then open and run `res://strategic_map.tscn`. The existing default scene remains `res://main.tscn`.
