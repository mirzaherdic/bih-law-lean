import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0797, cross-check (MH-1139)

Second formalization, written without reading `BihLaw.Findings.Bih0797` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1139 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (Službeni glasnik BiH 59/07, 59/09) and
`corpus/canton-zapadnohercegovacki/zakon-o-visokom-obrazovanju/` (Narodne novine Županije Zapadnohercegovačke 10/09).

**The texts.**

* Framework law čl. 16 st. 2: "Senat visokoškolske ustanove odlučuje o svim akademskim pitanjima, a posebno: … donosi
  nastavne planove i nastavne programe dodiplomskog, postdiplomskog i doktorskog studija". St. 3: it decides "na prijedlog
  stručnih tijela organizacionih jedinica".
* Framework law čl. 63 st. 1: "… kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona
  …"; st. 2 leaves to the cantons only "pitanja … koja nisu regulirana ovim zakonom". So the framework law binds the canton's.
* Cantonal law čl. 138 st. 1: "Nastavne planove i nastavne programe svih ciklusa donose znanstveno-nastavna (fakultetska)
  vijeća, odnosno umjetničko-nastavna vijeća ustrojbenih jedinica na koje suglasnost daje senat i nadležno ministarstvo."
* Cantonal law čl. 58 st. 1 tač. e: the senate "daje suglasnost na nastavne planove i nastavne programe dodiplomskog,
  diplomskog i doktorskog studija".
* Both laws leave out theological institutions (čl. 65; čl. 160).

**Readings.**

* 'Donosi' names the body whose act the plan is; each law names one. A consent ('suglasnost') to another body's act is
  not its adoption: the cantonal law itself uses the two words for two bodies in one sentence. Under the framework law
  the units' bodies propose and the senate adopts; under the canton's they adopt and the senate can only agree or refuse.
* The three cycles are the same in both laws ('postdiplomski' and 'diplomski' both name the second).
* Čl. 138 st. 1 speaks of institutions with organisational units that have such a council (čl. 60, 65, 66); an institution
  without one is outside it.
* Čl. 154 st. 6 lets the co-founders of the Sveučilište u Mostaru agree which laws apply to it "bez obzira na
  njegovo sjedište": an exception to the cantonal norm, false in the witness.
* The laws are of different legal orders, and neither yields to the other: nothing reconciles them.

**The witness.** The plan and programme of a first-cycle study at a faculty of a university of the canton.
-/

namespace BihLaw.Findings.Bih0797CrossCheck

open BihLaw

inductive Cycle where
  | first
  | second
  | third
  deriving DecidableEq, Repr

/-- The council of the organisational unit that runs the study (cantonal čl. 65, 66). -/
inductive Council where
  /-- 'znanstveno-nastavno (fakultetsko) vijeće' -/
  | scientificTeaching
  /-- 'umjetničko-nastavno vijeće' -/
  | artTeaching
  deriving DecidableEq, Repr

inductive Body where
  | senate
  | council (k : Council)
  | ministry
  deriving DecidableEq, Repr

/-- A teaching plan and programme to be adopted at a higher education institution. -/
structure Situation where
  /-- the study's cycle: both laws name all three -/
  cycle : Cycle
  /-- the institution is one the canton's law governs (čl. 1, čl. 2 st. 1) -/
  inCanton : Bool
  /-- the council of the unit that runs the study, if the institution has such a unit -/
  unitCouncil : Option Council
  /-- a theological faculty, school or academy -/
  theological : Bool
  /-- the co-founders of the Sveučilište u Mostaru agreed that other laws apply (cantonal čl. 154 st. 6) -/
  otherLawAgreed : Bool
  deriving DecidableEq, Repr

/-- How the plan and programme come about. -/
structure Conduct where
  /-- the body that adopts them ('donosi') -/
  adopter : Body
  senateConsents : Bool
  ministryConsents : Bool
  deriving DecidableEq, Repr

def stateSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Narodne novine Županije Zapadnohercegovačke 10/09", article }

/-- Framework law čl. 16 st. 2: "Senat visokoškolske ustanove … donosi nastavne planove i nastavne programe dodiplomskog,
postdiplomskog i doktorskog studija". It covers every institution in BiH (čl. 10 st. 1) and every cycle, except the
theological ones (čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije."). -/
def senateAdopts : Norm Situation Conduct where
  source := stateSrc "čl. 16 st. 2"
  enacted := 20070815
  scope _ := True
  exceptions := [{ source := stateSrc "čl. 65", holds := fun s => s.theological = true }]
  deontic := .duty fun _ c => c.adopter = .senate

/-- Cantonal law čl. 138 st. 1, with čl. 58 st. 1 tač. e: the councils of the units adopt the plans and programmes "svih
ciklusa"; the senate and the Ministry give consent. Exceptions: čl. 160 (theological institutions) and čl. 154 st. 6. -/
def councilAdopts : Norm Situation Conduct where
  source := cantonSrc "čl. 138 st. 1"
  enacted := 20090714
  scope s := s.inCanton = true ∧ s.unitCouncil.isSome = true
  exceptions :=
    [{ source := cantonSrc "čl. 160", holds := fun s => s.theological = true },
     { source := cantonSrc "čl. 154 st. 6", holds := fun s => s.otherLawAgreed = true }]
  deontic := .duty fun s c =>
    (∃ k, s.unitCouncil = some k ∧ c.adopter = .council k) ∧ c.senateConsents = true ∧ c.ministryConsents = true

def witness : Situation :=
  { cycle := .first, inCanton := true, unitCouncil := some .scientificTeaching, theological := false
    otherLawAgreed := false }

/-- Wherever the cantonal norm governs, the framework law's does too, and no way of adopting the plan meets both. -/
theorem collide_everywhere (s : Situation) (h : councilAdopts.applies s) : Collide senateAdopts councilAdopts s := by
  refine ⟨⟨trivial, ?_⟩, h, ?_⟩
  · have ht := h.2 { source := cantonSrc "čl. 160", holds := fun s => s.theological = true }
      (List.mem_cons_self ..)
    intro e he
    cases he with
    | head => exact ht
    | tail _ he => cases he
  · intro c hc
    have h1 : c.adopter = .senate := hc.1
    obtain ⟨k, _, h2⟩ := hc.2.1
    rw [h1] at h2
    cases h2

/-- The plan of a first-cycle study at a faculty of a university in the canton: the framework law has the senate adopt it,
the cantonal law the faculty's council, the senate only consenting. Two legal orders, neither norm yielding. -/
theorem conflict : GenuineConflict senateAdopts councilAdopts := by
  refine ⟨witness, collide_everywhere witness ⟨⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by simp [senateAdopts, councilAdopts, stateSrc, cantonSrc]) (fun h => h) (fun h => h)⟩
  simp [councilAdopts, witness]

end BihLaw.Findings.Bih0797CrossCheck
