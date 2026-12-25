import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1790, cross-check (MH-1588)

Second formalization, written without reading `BihLaw.Findings.Bih1790` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text in
`corpus/fbih/zakon-o-udruzenjima-i-fondacijama/` and
`corpus/canton-sarajevo/zakon-o-studentskom-organizovanju-na-podrucju-kantona-sarajevo/`.

**The federal law** (45/02):

* čl. 26 st. 1: "Udruženje se upisuje u registar udruženja, a fondacija u registar fondacija."
* čl. 26 st. 2: "Registar udruženja vodi Federalno ministarstvo ako se statutom udruženja predvidi da će udruženje
  djelovati na području dva ili više kantona, a ako se statutom predvidi da će udruženje djelovati na području jednog
  kantona, registar udruženja će vodit kantonalni organ."

**The cantonal law** (11/10):

* čl. 8 st. 4: a student organisation becomes a legal person "upisom u registar kod Ministarstva pravde i uprave Kantona
  Sarajevo i u registar kod Ministarstva obrazovanja i nauke".
* čl. 12 st. 1: "Studentska organizacija može početi da obavlja djelatnost nakon registracije kod Ministarstva pravde i
  uprave Kantona Sarajevo i upisa u Registar studentskih organizacija."
* čl. 7 st. 2, čl. 10 st. 7, čl. 13 st. 2: it is founded, and has its seat, at an institution of the canton. No article
  limits its work to the canton, or sends an organisation that works in several cantons to the Federal Ministry.

**Readings.**

* Čl. 26 st. 2 divides the register between two bodies by one fact, the territory in the statute. For an association of
  two or more cantons the cantonal body keeps no register, so an entry there is outside the law: the duty is entry with
  the Federal Ministry and not with the canton. If the federal article were read as asking only for the federal entry and
  leaving a second one open, an association could make both, and nothing would collide:
  `no_collision_if_double_entry` shows it. The 'a ako' of st. 2 and the single 'registar' of st. 1 exclude that reading.
* The entry in the education ministry's Register of student organisations is a further one, which the federal law does not
  touch; it is no part of this collision.
* The cantonal articles are read as a duty for an organisation that is to be a legal person and work. An unregistered
  group is under neither norm (`trajniRad`).

**Priority.** Two legal orders. Čl. 6 of the cantonal law ("ukoliko ovim zakonom nije drugačije određeno") is encoded as
`overrides` and has no effect across legal orders; the federal čl. 26 has no clause by which it yields.
-/

namespace BihLaw.Findings.Bih1790CrossCheck

open BihLaw

/-- One association that is to be registered. -/
structure Situation where
  /-- an association under the federal law (čl. 2 st. 1), not a foundation or a foreign organisation (čl. 26 st. 3) -/
  udruzenje : Bool
  /-- it is to become a legal person and start to work -/
  trajniRad : Bool
  /-- a student organisation at an institution of Kanton Sarajevo (cantonal čl. 7 st. 2, čl. 13 st. 2) -/
  studentskaOrganizacija : Bool
  /-- how many cantons its statute names as its territory -/
  kantonaPoStatutu : Nat

/-- In which registers of associations it is entered. -/
structure Upis where
  /-- kept by the Federal Ministry of Justice -/
  federalni : Bool
  /-- kept by the canton's Ministry of Justice and Administration -/
  kantonalni : Bool
  deriving Repr, DecidableEq

def federalSource : Source :=
  { jurisdiction := .fbih
    rank := .law
    act := "Zakon o udruženjima i fondacijama"
    gazette := "Službene novine Federacije BiH 45/02"
    article := "čl. 26 st. 2" }

def cantonalSource : Source :=
  { jurisdiction := .canton "Sarajevo"
    rank := .law
    act := "Zakon o studentskom organizovanju na području Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 11/10"
    article := "čl. 8 st. 4, čl. 12 st. 1" }

/-- Federal čl. 26 st. 1 and 2: with two or more cantons in the statute, entry in the register of the Federal Ministry
and not in the canton's; with one canton, the reverse. -/
def federal : Norm Situation Upis :=
  { source := federalSource
    enacted := 20020928
    scope := fun s => s.udruzenje = true ∧ s.trajniRad = true ∧ 1 ≤ s.kantonaPoStatutu
    deontic := .duty fun s c =>
      if 2 ≤ s.kantonaPoStatutu then c.federalni = true ∧ c.kantonalni = false
      else c.kantonalni = true ∧ c.federalni = false }

/-- Cantonal čl. 8 st. 4 and čl. 12 st. 1: every student organisation that is to be a legal person and work is entered in
the register at the canton's Ministry of Justice and Administration, whatever its territory. -/
def cantonal : Norm Situation Upis :=
  { source := cantonalSource
    enacted := 20100515
    scope := fun s => s.studentskaOrganizacija = true ∧ s.trajniRad = true
    overrides := fun src => src.act = federalSource.act
    deontic := .duty fun _ c => c.kantonalni = true }

/-- A students' association with its seat at a faculty in Sarajevo, whose statute provides for work in Kanton Sarajevo and
one more canton. -/
def witness : Situation :=
  { udruzenje := true
    trajniRad := true
    studentskaOrganizacija := true
    kantonaPoStatutu := 2 }

/-- **The conflict.** In `witness` the statute names two cantons, so by federal čl. 26 st. 2 the association belongs in the
Federal Ministry's register and the canton keeps none for it. As a student organisation it must, by cantonal čl. 8 st. 4
and čl. 12 st. 1, be entered in the canton's. -/
theorem conflict : GenuineConflict federal cantonal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by simp [federal, cantonal, federalSource, cantonalSource]) (fun h => h) (fun h => h)⟩
  intro c ⟨hf, hk⟩
  have hf' : c.federalni = true ∧ c.kantonalni = false := hf
  have hk' : c.kantonalni = true := hk
  rw [hf'.2] at hk'
  cases hk'

/-- Control: an association of one canton is entered in the canton's register under both laws. -/
theorem no_collision_in_one_canton (s : Situation) (h : s.kantonaPoStatutu = 1) : ¬ Collide federal cantonal s := by
  intro ⟨_, _, hc⟩
  refine hc { federalni := false, kantonalni := true } ⟨?_, rfl⟩
  simp [h]

/-- Čl. 26 st. 2 read as asking only for the federal entry, without excluding a second one in the canton. -/
def federalNonExclusive : Norm Situation Upis :=
  { federal with
    scope := fun s => federal.scope s ∧ 2 ≤ s.kantonaPoStatutu
    deontic := .duty fun _ c => c.federalni = true }

/-- Control: on that reading an association could be entered in both registers. The collision rests on the division of
the register in čl. 26 st. 2. -/
theorem no_collision_if_double_entry (s : Situation) : ¬ Collide federalNonExclusive cantonal s := by
  intro ⟨_, _, hc⟩
  exact hc { federalni := true, kantonalni := true } ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1790CrossCheck
