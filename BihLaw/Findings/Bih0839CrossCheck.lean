import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0839, cross-check (MH-1149)

Second formalization, written without reading `BihLaw.Findings.Bih0839` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1149 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-sarajevo/zakon-o-visokom-obrazovanju/` (Službene novine Kantona Sarajevo 36/22, 28/25).

**The texts.**

* Framework law čl. 5 st. 1: higher education "organizira se u tri ciklusa"; the first of "najmanje tri i najviše četiri godine
  … najmanje 180 odnosno 240 ECTS bodova"; the second leads to the master's title, "traje jednu ili dvije godine, a
  vrednuje se sa 60 odnosno 120 ECTS bodova, i to tako da u zbiru s prvim ciklusom nosi 300 ECTS bodova".
* Framework law čl. 5 st. 3: "Iz odredbi stava 1. ovog člana izuzima se studij medicinske grupe nauka u prvom ciklusu koji se
  vrednuje do 360 ECTS bodova."
* Cantonal law čl. 89 st. 3: "Integrisani studij iz člana 88. tačka c) ovog zakona traje traje pet ili šest godina studija, a
  vrednuje se sa najmanje 300, odnosno najmanje 360 ECTS bodova."
* Cantonal law čl. 3 tač. s: an integrated study "traje pet ili šest studijskih godina i vodi do stručnog zvanja magistra,
  odnosno doktora, a vrednuje se sa 300, odnosno 360 ECTS bodova". Neither article names a field of study.
* Framework law čl. 63 st. 1: "… kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona
  …"; st. 2 leaves to the cantons only "pitanja … koja nisu regulirana ovim zakonom". So the framework law binds the
  canton's, and as the two are laws of different legal orders with no clause yielding, nothing reconciles them.
* Framework law čl. 65: it does not apply to "teološke fakultete, visoke teološke škole i akademije" (an exception to
  each of its norms below). The cantonal law has no such clause (čl. 170 only keeps the faculties' legal personality).

**Readings.**

* 'Odnosno' pairs the values with the years: five years with (at least) 300, six with (at least) 360.
* Cantonal čl. 3 writes the values without 'najmanje', čl. 89 with it. The witness, six years at 360, is an integrated
  study under both wordings, so nothing rests on 'najmanje'.
* The framework law does not name integrated studies. Either it allows one as the first two cycles taken together, which
  then carry the 300 of st. 1, or it allows none outside the medical exemption. The witness is unlawful on both:
  `conflict` takes the first reading, the one kinder to the canton, `conflict_strict` the second. On the first an
  integrated study of five years and 300 ECTS honours both laws (`five_years_lawful`).
* St. 3 exempts the medical group's first cycle. It is an exception to st. 1, false in the witness; what is 'medicinska
  grupa nauka' at its edges does not matter, as the witness is a study of law.
* The canton's rule is a permission: the institution may set up such a study (čl. 88 tač. c, 89 st. 3).

**The witness.** A six-year integrated study of law, from secondary school to the master's title, valued 360 ECTS.
-/

namespace BihLaw.Findings.Bih0839CrossCheck

open BihLaw

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- The title the integrated study leads to (cantonal čl. 88 tač. c). -/
inductive Title where
  | master
  /-- 'stručno zvanje doktora' -/
  | professionalDoctor
  deriving DecidableEq, Repr

/-- A study that takes students from secondary school to the title. -/
structure Situation where
  title : Title
  /-- a study of the 'medicinska grupa nauka' -/
  medicalGroup : Bool
  /-- the institution is one the canton's law governs (čl. 1) -/
  inCanton : Bool
  /-- a theological faculty, school or academy -/
  theological : Bool
  deriving DecidableEq, Repr

/-- How the institution sets up the study. -/
structure Conduct where
  /-- one integrated study instead of a first and a second cycle -/
  integrated : Bool
  years : Nat
  /-- ECTS points in all, from secondary school to the title -/
  ects : Nat
  deriving DecidableEq, Repr

def stateExceptions : List (Exception Situation) :=
  [{ source := stateSrc "čl. 5 st. 3", holds := fun s => s.medicalGroup = true },
   { source := stateSrc "čl. 65", holds := fun s => s.theological = true }]

/-- Framework law čl. 5 st. 1 al. 2: the road to the master's title carries "u zbiru s prvim ciklusom … 300 ECTS bodova".
Exceptions: st. 3 (the medical group) and čl. 65 (theological institutions). -/
def stateTotal : Norm Situation Conduct where
  source := stateSrc "čl. 5 st. 1"
  enacted := 20070815
  scope s := s.title = .master
  exceptions := stateExceptions
  deontic := .duty fun _ c => c.ects = 300

/-- The same provision on the stricter reading: the study is also organised in separate cycles, so none is integrated. -/
def stateTotalStrict : Norm Situation Conduct :=
  { stateTotal with deontic := .duty fun _ c => c.integrated = false ∧ c.ects = 300 }

/-- Cantonal law čl. 89 st. 3 with čl. 88 tač. c and čl. 3 tač. s: an integrated study, in any field, to either title, of
five years and at least 300 ECTS or six years and at least 360. -/
def cantonIntegrated : Norm Situation Conduct where
  source := cantonSrc "čl. 89 st. 3"
  enacted := 20220916
  scope s := s.inCanton = true
  deontic := .permission fun _ c =>
    c.integrated = true ∧ ((c.years = 5 ∧ 300 ≤ c.ects) ∨ (c.years = 6 ∧ 360 ≤ c.ects))

/-- A study of law in the canton, to the master's title. -/
def law : Situation := { title := .master, medicalGroup := false, inCanton := true, theological := false }

theorem state_applies : stateTotal.applies law := by
  refine ⟨rfl, ?_⟩
  simp [stateTotal, stateExceptions, law]

/-- The six-year integrated study of law valued 360 ECTS: the canton allows it; the framework law fixes 300 for the first two
cycles together and exempts only the medical group. -/
theorem conflict : GenuineConflict cantonIntegrated stateTotal := by
  refine ⟨law, ⟨Norm.applies_of_no_exceptions rfl rfl, state_applies, ⟨true, 6, 360⟩,
      ⟨rfl, Or.inr ⟨rfl, by decide⟩⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonIntegrated, stateTotal, stateSrc, cantonSrc]) (fun h => h) (fun h => h)⟩
  intro h
  exact absurd (show (360 : Nat) = 300 from h) (by decide)

/-- The same study is unlawful if the framework law allows no integrated study at all outside the medical group. -/
theorem conflict_strict : GenuineConflict cantonIntegrated stateTotalStrict := by
  refine ⟨law, ⟨Norm.applies_of_no_exceptions rfl rfl, state_applies, ⟨true, 6, 360⟩,
      ⟨rfl, Or.inr ⟨rfl, by decide⟩⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonIntegrated, stateTotalStrict, stateTotal, stateSrc, cantonSrc])
      (fun h => h) (fun h => h)⟩
  intro h
  exact absurd h.1 (by decide)

/-- On the reading of `conflict`, a five-year integrated study valued 300 ECTS honours both laws. -/
theorem five_years_lawful :
    ∃ c : Conduct, (c.integrated = true ∧ c.years = 5 ∧ 300 ≤ c.ects) ∧ c.ects = 300 :=
  ⟨⟨true, 5, 300⟩, ⟨rfl, rfl, by decide⟩, rfl⟩

/-! ### Added after the comparison with the first module (MH-1149) -/

/-- Cantonal čl. 89 st. 3 read as a floor and nothing more: a six-year integrated study must carry at least 360 ECTS. -/
def cantonSixYearFloor : Norm Situation Conduct :=
  { cantonIntegrated with deontic := .duty fun _ c => c.integrated = true ∧ c.years = 6 ∧ 360 ≤ c.ects }

/-- The clash does not need the permission reading: no design of a six-year integrated study meets both the canton's floor and
the framework's 300 (unlike the cantonal 'najmanje 300' alone, which 300 meets). -/
theorem conflict_as_floor : GenuineConflict cantonSixYearFloor stateTotal := by
  refine ⟨law, ⟨Norm.applies_of_no_exceptions rfl rfl, state_applies, ?_⟩,
    unsettled_of_order_ne (by simp [cantonSixYearFloor, cantonIntegrated, stateTotal, stateSrc, cantonSrc])
      (fun h => h) (fun h => h)⟩
  intro c ⟨⟨_, _, h1⟩, h2⟩
  have h2 : c.ects = 300 := h2
  omega

/-- If six years went only with the title of doctor ('magistra, odnosno doktora'), five years remain: 330 ECTS are allowed
by 'najmanje 300' and are not the framework's 300. -/
theorem conflict_five_years :
    ∃ c : Conduct, c.years = 5 ∧ Deontic.Clash (.permission fun _ d => d = c) stateTotal.deontic law ∧
      (c.integrated = true ∧ ((c.years = 5 ∧ 300 ≤ c.ects) ∨ (c.years = 6 ∧ 360 ≤ c.ects))) :=
  ⟨⟨true, 5, 330⟩, rfl, ⟨_, rfl, fun h => absurd (show (330 : Nat) = 300 from h) (by decide)⟩,
    rfl, Or.inl ⟨rfl, by decide⟩⟩

end BihLaw.Findings.Bih0839CrossCheck
