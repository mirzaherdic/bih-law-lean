import Lake
open Lake DSL

package bihLaw

@[default_target]
lean_lib BihLaw

/-- Vendored Lexifina `Logic` modules (CC0), byte-identical to the pinned upstream commit or with the
adaptations listed in `docs/lexifina.md`. Only `BihLaw.Search` (MH-348) and `BihLaw.Threshold` (MH-351) import them. -/
@[default_target]
lean_lib Logic where
  srcDir := "vendor/lexifina"
  globs := #[.submodules `Logic]

/-- Builds `Logic` together with `BihLaw` (`docs/lexifina.md`). -/
@[default_target]
lean_lib LexifinaCompat where
  srcDir := "vendor"
