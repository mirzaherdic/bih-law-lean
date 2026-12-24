import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0737, cross-check (MH-1123)

Second formalization, written without reading `BihLaw.Findings.Bih0737` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1123 and the text in `corpus/`: OZVO = Okvirni zakon o
visokom obrazovanju u BiH (59/07, 59/09), ZVO = Закон о високом образовању of Bosansko-podrinjski kanton Goražde (3/26).

**The text.** OZVO čl. 32: "Prilikom izbora u isto ili više zvanje uzimaju se u obzir samo objavljeni radovi, knjige i
rezultati vlastitih istraživanja u primjeni, projekti, te mentorstva, odnosno javno predstavljeni oblici umjetničkog
stvaralaštva u vremenu od posljednjeg izbora." ZVO čl. 75 st. 4: "У поступку реизбора узимају се у обзир и раније
испуњени услови за исто научно-наставно звање."

**What are 'раније испуњени услови'?** The conditions for the title (ZVO čl. 81 st. 1): for a docent the doctorate, three
papers and teaching ability; for an associate professor papers, a book, professional success and mentorship. A degree or
time in service is no 'rad', and čl. 32 does not forbid counting it. But the canton's words take in every condition once
met, and ZVO čl. 81 st. 3 itself calls the works of st. 2 'Услови за избор'. So the works are among them, and the norms
below speak of works only.

**ZVO čl. 81 st. 3** counts the works "само уколико су настали у времену од посљедњег избора у звање". It covers elections to the
same and to a higher title (st. 2), so čl. 75 st. 4, on re-election only, is the narrower rule of the same act and
governs there; were st. 3 to prevail, čl. 75 st. 4 would have no effect on works.

**Titles.** Re-election exists for the docent, the associate professor, the senior assistant with a doctorate and the
college lecturer; only for the first two do the conditions for the title include works.

**Which law the canton must follow.** OZVO čl. 63 st. 1: the cantonal laws on higher education "uskladit će se s
odredbama ovog zakona"; st. 2 leaves the cantons only "pitanja … koja nisu regulirana ovim zakonom". ZVO čl. 15 applies
the framework law to questions ZVO does not regulate, so it gives way in nothing it does regulate. Neither norm yields.
-/

namespace BihLaw.Findings.Bih0737CrossCheck

open BihLaw

inductive Title where
  | docent | associate
  /-- titles with no works among their conditions, or no re-election -/
  | other
  deriving DecidableEq, Repr

inductive Kind where
  | paper | book | appliedResearch | project | mentorship | artwork
  deriving DecidableEq, Repr

/-- A work of the kinds OZVO čl. 32 lists. -/
structure Work where
  id : Nat
  kind : Kind
  /-- it arose after the last election -/
  sinceLastElection : Bool
  /-- it went to meet a condition for the title at the earlier election -/
  metCondition : Bool
  deriving DecidableEq, Repr

structure Situation where
  /-- the title the person stands for -/
  title : Title
  /-- the person already holds it: "izbor u isto zvanje", "реизбор" -/
  sameTitle : Bool
  inCanton : Bool
  /-- the election was not begun under the earlier law (ZVO čl. 155 st. 2 ends those under the old rules) -/
  begunUnderZvo : Bool
  /-- a theological faculty, school or academy (OZVO čl. 65) -/
  theological : Bool
  works : List Work
  deriving DecidableEq, Repr

/-- The works the commission and the senate take into account. -/
abbrev Conduct := List Work

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvo (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article }

/-- OZVO čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije." -/
def theological : Exception Situation :=
  { source := ozvo "čl. 65", holds := fun s => s.theological = true }

/-- OZVO čl. 32 (quoted above). Every election to the same or a higher title: only works since the last election count.
Exception: čl. 65. -/
def stateNorm : Norm Situation Conduct :=
  { source := ozvo "čl. 32"
    enacted := 20070815
    scope := fun _ => True
    exceptions := [theological]
    deontic := .duty fun _ c => ∀ w ∈ c, w.sinceLastElection = true }

/-- An earlier work by which a condition for the title was met. -/
def Earlier (w : Work) : Prop := w.sinceLastElection = false ∧ w.metCondition = true

/-- ZVO čl. 75 st. 4 (quoted above). Conditions: a re-election in the canton, begun under ZVO, to a scientific-teaching title with works
among its conditions, and an earlier work that met one. Those works must be counted ('узимају се у обзир и'). -/
def cantonNorm : Norm Situation Conduct :=
  { source := zvo "čl. 75 st. 4"
    enacted := 20260227
    scope := fun s => s.inCanton = true ∧ s.begunUnderZvo = true ∧ s.sameTitle = true ∧ s.title ≠ .other ∧ ∃ w ∈ s.works, Earlier w
    deontic := .duty fun s c => ∀ w ∈ s.works, Earlier w → w ∈ c }

theorem state_applies {s : Situation} (h : stateNorm.scope s) (ht : s.theological = false) : stateNorm.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  have : e = theological := by simpa [stateNorm] using he
  subst this
  simp [theological, ht]

theorem unsettled : ¬ Settled cantonNorm stateNorm ∧ ¬ Settled stateNorm cantonNorm :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem collides (s : Situation) (h : cantonNorm.scope s) (ht : s.theological = false) :
    Collide cantonNorm stateNorm s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, state_applies trivial ht, ?_⟩
  intro c ⟨h₁, h₂⟩
  obtain ⟨w, hw, he⟩ := h.2.2.2.2
  have h₃ : w.sinceLastElection = true := h₂ w (h₁ w hw he)
  rw [he.1] at h₃
  cases h₃

/-- A paper by which the docent met the condition of three papers at the first election. -/
def oldPaper (i : Nat) : Work := { id := i, kind := .paper, sinceLastElection := false, metCondition := true }

/-- A docent in Goražde up for re-election as docent, whose three papers are those of the first election. -/
def witness : Situation :=
  { title := .docent, sameTitle := true, inCanton := true, begunUnderZvo := true, theological := false
    works := [oldPaper 1, oldPaper 2, oldPaper 3] }

/-- ZVO has the three papers counted again; OZVO counts only works since the last election. Two legal orders, neither
norm yields: genuine. -/
theorem conflict : GenuineConflict cantonNorm stateNorm :=
  ⟨witness, collides witness ⟨rfl, rfl, rfl, by decide, oldPaper 1, by simp [witness], rfl, rfl⟩ rfl, unsettled⟩

/-- Control: in an election to a higher title ZVO čl. 75 st. 4 does not apply (čl. 81 st. 3 says what OZVO says). -/
theorem no_collide_higher (s : Situation) (h : s.sameTitle = false) : ¬ Collide cantonNorm stateNorm s := by
  intro hc
  have := hc.1.1.2.2.1
  rw [h] at this
  cases this

/-- Control: at a theological faculty the framework law does not apply (čl. 65), so nothing collides. -/
theorem no_collide_theological (s : Situation) (h : s.theological = true) : ¬ Collide cantonNorm stateNorm s :=
  not_collide_of_defeated_right ⟨theological, by simp [stateNorm], h⟩

end BihLaw.Findings.Bih0737CrossCheck
