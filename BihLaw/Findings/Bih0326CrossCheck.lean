import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0326, cross-check (MH-579)

Second formalization, written without reading `BihLaw.Findings.Bih0326` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09), section 7 "Rektor univerziteta i direktor visoke škole":

* čl. 18 st. 1: "Rektora javnog univerziteta bira senat na osnovu javnog konkursa."
* čl. 18 st. 3: "Direktora javne visoke škole bira senat na osnovu javnog konkursa."
* čl. 18 st. 5: "Rektor, odnosno direktor bira se na mandat od četiri godine i može biti ponovo izabran."
* čl. 10 st. 1: "Visokoškolske ustanove u Bosni i Hercegovini su univerziteti i visoke škole."
* čl. 63 st. 1: "Zakoni Republike Srpske i kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se
  s odredbama ovog zakona …".
* čl. 65 st. 1: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije."

*Reading.* St. 5 speaks of "Rektor, odnosno direktor" of st. 1 and 3, so of a **public** university or
visoka škola; the scope says so (a private institution is outside both the state norm as read here and the
witness). "može biti ponovo izabran" names no number: each election is again "na mandat od četiri godine i
može biti ponovo izabran", so a rector who has served two mandates may be elected again. This is the
claim's reading. The alternative, that čl. 63 st. 2 ("Sva pitanja … koja nisu regulirana ovim zakonom
regulirat će se zakonima na nivou Republike Srpske i kantona") leaves the number of mandates to the entity,
needs the number to be unregulated by st. 5, which grants re-election without a limit; the act writes limits
where it wants them (čl. 33 st. 1: "bez mogućnosti reizbora" for an asistent). Encoded on the claim's reading.

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):

* čl. 57 st. 1: "Rektor univerziteta, odnosno direktor visoke škole bira se na osnovu javnog konkursa na
  period od četiri godine, sa mogućnošću još jednog izbora."
* čl. 56 st. 1: "Rektora univerziteta, odnosno direktora visoke škole bira i razrješava senat tajnim
  glasanjem."
* čl. 150 st. 1: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i teološke
  akademije."
* čl. 139 st. 1 (transitional): a rector elected under the earlier rules keeps the mandate until it ends; it
  does not touch the count of elections under this law, and the witness is a rector elected twice under it.

*Reading.* "sa mogućnošću još jednog izbora" allows one election after the first: at most two mandates. A
person already elected rector (director) twice may not be elected to that office again; the prohibition is
read from the number ("još jednog"), so it is written as a duty of the senate not to elect. The RS text
does not say "uzastopno" (consecutive); the witness is a person whose two mandates were consecutive and who
stands for a third right after, which falls under the cap on either reading.

**Conduct.** Whether the senate elects the candidate rector (director) again.
-/

namespace BihLaw.Findings.Bih0326CrossCheck

open BihLaw

inductive Office where
  | rector
  | collegeDirector
  deriving Repr, DecidableEq

/-- An election of a rector of a university or a director of a visoka škola by the senate. -/
structure Situation where
  /-- a university (Okvirni zakon čl. 10 st. 2) rather than a visoka škola (čl. 10 st. 3) -/
  office : Office
  /-- a higher-education institution in BiH (Okvirni zakon čl. 10 st. 1) -/
  higherEducationInstitution : Bool
  /-- a public institution (Okvirni zakon čl. 18 st. 1, 3: "javnog univerziteta", "javne visoke škole") -/
  publicInstitution : Bool
  /-- an institution under the RS law (RS čl. 1) -/
  inRS : Bool
  /-- a theological faculty, school or academy (Okvirni zakon čl. 65 st. 1, RS čl. 150 st. 1) -/
  theological : Bool
  /-- the candidate's earlier elections to this office at this institution -/
  priorElections : Nat
  deriving Repr, DecidableEq

structure Conduct where
  elect : Bool
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoRS (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

def stateTheological : Exception Situation :=
  { source := ozvo "čl. 65 st. 1", holds := fun s => s.theological = true }

def rsTheological : Exception Situation :=
  { source := zvoRS "čl. 150 st. 1", holds := fun s => s.theological = true }

/-- Okvirni zakon čl. 18 st. 5 read with st. 1 and 3: the rector of a public university, or the director of a
public visoka škola, "bira se na mandat od četiri godine i može biti ponovo izabran". Conditions: a public
higher-education institution and a candidate who already held the office (a re-election). No limit on the
number of earlier elections. Exception: čl. 65 st. 1. -/
def stateReelection : Norm Situation Conduct :=
  { source := ozvo "čl. 18 st. 5",
    scope := fun s => s.higherEducationInstitution = true ∧ s.publicInstitution = true ∧
      1 ≤ s.priorElections,
    exceptions := [stateTheological],
    deontic := .permission fun _ c => c.elect = true }

/-- RS čl. 57 st. 1: "na period od četiri godine, sa mogućnošću još jednog izbora": a candidate already
elected twice to the office is not elected again. Conditions: an RS higher-education institution (public or
private: the article does not distinguish) and two earlier elections. Exception: čl. 150 st. 1. -/
def rsCap : Norm Situation Conduct :=
  { source := zvoRS "čl. 57 st. 1",
    scope := fun s => s.inRS = true ∧ s.higherEducationInstitution = true ∧ 2 ≤ s.priorElections,
    exceptions := [rsTheological],
    deontic := .duty fun _ c => c.elect = false }

/-- The rector of a public RS university at the end of a second consecutive mandate, standing again. -/
def witness : Situation :=
  { office := .rector, higherEducationInstitution := true, publicInstitution := true, inRS := true,
    theological := false, priorElections := 2 }

/-- The director of a public RS visoka škola at the end of a second mandate. -/
def witnessDirector : Situation := { witness with office := .collegeDirector }

theorem state_applies (s : Situation) (h : stateReelection.scope s) (ht : s.theological = false) :
    stateReelection.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [stateReelection, List.mem_singleton] at he
  subst he
  simp [stateTheological, ht]

theorem rs_applies (s : Situation) (h : rsCap.scope s) (ht : s.theological = false) :
    rsCap.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [rsCap, List.mem_singleton] at he
  subst he
  simp [rsTheological, ht]

/-- Electing again is allowed by the Okvirni zakon and forbidden by the RS law. -/
theorem clash (s : Situation) : Deontic.Clash stateReelection.deontic rsCap.deontic s :=
  ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩

/-- A state law and an RS law, neither yielding to the other: no reconciling rule. -/
theorem unsettled : ¬ Settled stateReelection rsCap ∧ ¬ Settled rsCap stateReelection :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: the rector of a public, non-theological RS university, elected twice, stands for a third
mandate. Okvirni zakon čl. 18 st. 5 allows the re-election ("može biti ponovo izabran"); RS čl. 57 st. 1 has
used up "još jednog izbora" and forbids it. Different legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateReelection rsCap :=
  ⟨witness,
    ⟨state_applies witness ⟨rfl, rfl, by decide⟩ rfl, rs_applies witness ⟨rfl, rfl, by decide⟩ rfl,
      clash witness⟩,
    unsettled⟩

/-- The same for the director of a public RS visoka škola. -/
theorem conflict_director : GenuineConflictAt stateReelection rsCap witnessDirector :=
  ⟨⟨state_applies _ ⟨rfl, rfl, by decide⟩ rfl, rs_applies _ ⟨rfl, rfl, by decide⟩ rfl, clash _⟩,
    unsettled⟩

/-- Control: a first re-election (one earlier mandate) is within "još jednog izbora", so no collision. -/
theorem no_collision_second_mandate :
    ¬ Collide stateReelection rsCap { witness with priorElections := 1 } := by
  intro ⟨_, ⟨⟨_, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control: a theological faculty is outside both acts. -/
theorem no_collision_theological :
    ¬ Collide stateReelection rsCap { witness with theological := true } :=
  not_collide_of_defeated_left ⟨stateTheological, List.mem_singleton.mpr rfl, rfl⟩

end BihLaw.Findings.Bih0326CrossCheck
