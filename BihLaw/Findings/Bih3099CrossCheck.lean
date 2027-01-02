import BihLaw.Defeasible

/-!
# BIH-3099, cross-check (MH-3698)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o srednjoj školi (Službene novine Srednjobosanskog kantona 11/01,
17/04, 15/12), čl. 1–5, 24–26, 37–39, 60–80a, 97, 116–122; Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj
školi (Službene novine Srednjobosanskog kantona 4/13), read whole.

## Readings

* *Law čl. 78* leaves the 'posljedični odnos na ocjenu vladanja' of a disciplinary measure to the school's rules. Where
  these say which grade follows, the class council, which sets the grade (čl. 69 st. 3), has to give that grade.
  čl. 77 st. 1 asks only that the grade be lowered. Where the rules are silent, čl. 78 asks nothing of the council.
* *Rulebook čl. 21 st. 3* fixes one grade for each of four reprimands ('vladanje se ocjenjuje ocjenom …'). It names
  neither the 'opomena' nor the exclusion of čl. 76 st. 2 of the law, and has no words by which it gives way.
* *Rulebook čl. 11 st. 1*: for pupils with difficulties the elements of assessment, 'uključujući i vladanje', are
  adapted to the pupil: an exception.
* *15/12 čl. 1 st. (2)* (quoted in the law's `meta.json`): 'Bliži propis o napredovanju, vrednovanju i ocjenjivanju
  učenika donosi Ministarstvo'. It is later than čl. 78 and of the same rank. It may reach the grade for conduct
  (then čl. 78 no longer reserves the matter to the school and nothing collides, `no_collision_if_ministry_regulates`),
  or only what čl. 64, which it accompanies, regulates: knowledge in the subjects, with conduct in čl. 69, 77 and 78.
  No words decide.
-/

namespace BihLaw.Findings.Bih3099CrossCheck

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04, 15/12", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 4/13", article }

/-- The disciplinary measures of čl. 76 st. 2 of the law. -/
inductive Mjera where
  | opomena | ukorRazrednika | ukorOdjeljenskogVijeca | ukorDirektora | ukorNastavnickogVijeca | iskljucenje
  deriving DecidableEq

/-- The grades for conduct (law čl. 69 st. 2; rulebook čl. 20 st. 1, where 'primjerno' is 'uzorno'). -/
inductive Ocjena where
  | uzorno | vrloDobro | dobro | zadovoljavajuce | lose
  deriving DecidableEq

/-- A pupil's conduct is graded; one measure was imposed in the school year and is in force, neither mitigated nor
lifted (law čl. 77 st. 2), and the grade has not been repaired in a later period (rulebook čl. 21 st. 4; the last words
added after the comparison). -/
structure Ocjenjivanje where
  mjera : Mjera
  /-- The grade the school's rules attach to that measure, if they attach one. -/
  ocjenaPoPravilimaSkole : Option Ocjena
  ucenikSTeskocama : Bool

/-- The grade the class council gives. -/
structure Odluka where
  ocjena : Ocjena

/-- Law čl. 78: "Bliže odredbe o povredama discipline, … dužini trajanja izrečene odgojno-disciplinske mjere, njenom
ublažavanju i ukidanju i posljedičnom odnosu na ocjenu vladanja učenika, … utvrđuje se pravilima škole." -/
def poPravilimaSkole : Norm Ocjenjivanje Odluka :=
  { source := zakon "čl. 78",
    scope := fun s => s.ocjenaPoPravilimaSkole.isSome = true,
    deontic := .duty fun s c => s.ocjenaPoPravilimaSkole = some c.ocjena }

/-- The grade rulebook čl. 21 st. 3 fixes for a measure. -/
def fiksnaOcjena : Mjera → Option Ocjena
  | .ukorRazrednika => some .vrloDobro
  | .ukorOdjeljenskogVijeca => some .dobro
  | .ukorDirektora => some .zadovoljavajuce
  | .ukorNastavnickogVijeca => some .lose
  | .opomena => none
  | .iskljucenje => none

/-- Rulebook čl. 11 st. 1: "Načine, postupke i elemente vrednovanja učenika s teškoćama, … uključujući i vladanje,
nastavnici trebaju uskladiti s teškoćom i ličnošću učenika." -/
def teskoce : Exception Ocjenjivanje :=
  { source := pravilnik "čl. 11 st. 1", holds := fun s => s.ucenikSTeskocama = true }

/-- Rulebook čl. 21 st. 3: "Ocjenu vladanja smanjuje odjeljensko vijeće … posebno kada mu je izrečena
odgojno-disciplinska mjera, i to: - za ukor razrednika, vladanje se ocjenjuje ocjenom vrlo dobro (4), - za ukor
odjeljenskog vijeća, … dobro (3), - za ukor direktora škole, … zadovoljavajuće (2), - za ukor nastavničkog vijeća, …
loše (1)." -/
def fiksno : Norm Ocjenjivanje Odluka :=
  { source := pravilnik "čl. 21 st. 3",
    scope := fun s => (fiksnaOcjena s.mjera).isSome = true,
    exceptions := [teskoce],
    deontic := .duty fun s c => fiksnaOcjena s.mjera = some c.ocjena }

/-- A pupil got the class teacher's reprimand; the school's rules lower the grade for it to 'dobro'. -/
def witness : Ocjenjivanje :=
  { mjera := .ukorRazrednika, ocjenaPoPravilimaSkole := some .dobro, ucenikSTeskocama := false }

/-- In `witness` the school's rules, to which the law leaves the matter, give 'dobro', and the rulebook 'vrlo dobro':
one pupil gets one grade. A bylaw against a law of the same canton, neither yielding. -/
theorem conflict : GenuineConflict poPravilimaSkole fiksno := by
  refine ⟨witness, ⟨⟨rfl, by simp [poPravilimaSkole]⟩, ⟨rfl, by simp [fiksno, teskoce, witness]⟩, ?_⟩, ?_⟩
  · intro c ⟨h1, h2⟩
    have h1' : some Ocjena.dobro = some c.ocjena := h1
    have h2' : some Ocjena.vrloDobro = some c.ocjena := h2
    rw [← h2'] at h1'
    cases h1'
  · exact unsettled_of_rank_ne (by simp [poPravilimaSkole, fiksno, zakon, pravilnik]) (fun h => h) (fun h => h)

/-- Control: nothing collides where the school's rules attach the rulebook's grade. -/
theorem no_collision_same_grade (s : Ocjenjivanje) (h : s.ocjenaPoPravilimaSkole = fiksnaOcjena s.mjera) :
    ¬ Collide poPravilimaSkole fiksno s := by
  intro ⟨⟨ha, _⟩, _, hc⟩
  have ha' : s.ocjenaPoPravilimaSkole.isSome = true := ha
  cases ho : s.ocjenaPoPravilimaSkole with
  | none => rw [ho] at ha'; cases ha'
  | some o => exact hc ⟨o⟩ ⟨ho, h.symm.trans ho⟩

/-- Control: nor where they are silent on it. -/
theorem no_collision_silent_rules (s : Ocjenjivanje) (h : s.ocjenaPoPravilimaSkole = none) :
    ¬ Collide poPravilimaSkole fiksno s := by
  intro ⟨⟨ha, _⟩, _⟩
  have ha' : s.ocjenaPoPravilimaSkole.isSome = true := ha
  rw [h] at ha'
  cases ha'

/-- The other reading: since 15/12 the Ministry regulates the grade for conduct too, where it has done so. -/
def propisMinistarstva : Exception Ocjenjivanje :=
  { source := zakon "15/12 čl. 1 st. 2", holds := fun s => (fiksnaOcjena s.mjera).isSome = true }

def poPravilimaOsimPropisa : Norm Ocjenjivanje Odluka :=
  { poPravilimaSkole with exceptions := [propisMinistarstva] }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_ministry_regulates (s : Ocjenjivanje) : ¬ Collide poPravilimaOsimPropisa fiksno s := by
  intro ⟨⟨_, he⟩, ⟨hb, _⟩, _⟩
  exact he propisMinistarstva (by simp [poPravilimaOsimPropisa]) hb

end BihLaw.Findings.Bih3099CrossCheck
