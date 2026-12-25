import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1848 (rejected): administrative dispute against a cantonal labour ministry's decision on representativeness (FBiH Zakon o reprezentativnosti čl. 21 st. 5, 25 st. 6 vs Zakon o upravnim sporovima čl. 9, Zakon o upravnom postupku čl. 11 st. 1, 224 st. 4)

Formalized in MH-1350. Zakon o reprezentativnosti sindikata i udruženja poslodavaca ("ZRS"): Službene novine Federacije BiH 103/21, in force
30. 12. 2021. Zakon o upravnim sporovima ("ZUS"): 9/05, in force 24. 2. 2005. Zakon o upravnom postupku ("ZUP"): 2/98, 48/99, 61/22.

* ZRS čl. 21 st. 5 (čl. 25 st. 6 the same for a review): 'Protiv rješenja iz stava (4) ovog člana može se pokrenuti upravni spor.'
* ZUS čl. 9 st. 2: 'Upravni spor može se pokrenuti i protiv prvostepenog upravnog akta, ako zakonom nije dopuštena žalba na taj akt …'
* ZUP čl. 11 st. 1: 'Protiv rješenja donesenog u prvom stupnju stranka ima pravo žalbe. Samo zakonom može se propisati da u pojedinim upravnim
  stvarima žalba nije dopuštena, i to ako se na drugi način osigura zaštita prava i zakonitosti.'
* ZUP čl. 224 st. 4: appeals against first-instance decisions of cantonal bodies under federal laws go to the competent federal body.

**Does ZRS čl. 21 st. 5 exclude the appeal, though it does not say so? Yes.**
1. The rješenje of st. 4 is always a first-instance decision, and st. 5 opens the suit against that decision itself, with no condition. A suit against a
   first-instance decision presupposes that no appeal is allowed (ZUS čl. 9 st. 2); otherwise st. 5 would open nothing.
2. St. 5 is one sentence for the federal and the cantonal ministry. Against the federal one there is no appeal (no law names a body: ZUP čl. 11
   st. 2, 222 st. 1, 224 st. 7) and the suit is open at once; nothing shows another meaning for the cantonal one.
3. The same law writes the appeal where it wants one, with its body and time limit: čl. 24 st. 5 'može se uputiti žalba … u roku od 15 dana'.
4. The ZUP applies only to procedure 'koji nije uređen ovim zakonom' (ZRS čl. 26; ZUP čl. 3 likewise), and čl. 21 and 25 regulate the remedy.
5. The ZUP lets a law exclude the appeal if rights are protected otherwise; the suit is that protection.

Against it: the law on labour disputes of the same year writes 'nije dozvoljena žalba, ali se može pokrenuti upravni spor' (49/21 čl. 9 st. 3,
18 st. 4). That is the clearer wording, not a rule that only it will do.

So no appeal is allowed and the bar of ZUS čl. 9 has no case here (`not_genuine`). The candidate's other reading, that st. 5 only names the remedy
once the appeal is decided, also leaves nothing to collide (`not_genuine_if_after_appeal`). Only if st. 5 opened the suit at once *and* the appeal stayed
would the laws collide (`conflict_if_appeal_kept`): that reading makes the act contradict the condition its own words presuppose.
-/

namespace BihLaw.Findings.Bih1848

/-- An administrative decision a party wants to attack. -/
structure Decision where
  /-- A ministry's rješenje on representativeness (ZRS čl. 21 st. 4) or on its review (čl. 25 st. 5), or the decision on an appeal against it. -/
  representativeness : Bool
  /-- Made by a cantonal body under a federal law (ZUP čl. 224 st. 4); otherwise by a federal ministry with no appeal body. -/
  cantonal : Bool
  /-- Made in the first instance. -/
  firstInstance : Bool
  deriving Repr

inductive Step where
  | suit
  | appeal
  deriving Repr, DecidableEq

def zrs (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o reprezentativnosti sindikata i udruženja poslodavaca",
    gazette := "Službene novine Federacije BiH 103/21", article }

def zus (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnim sporovima",
    gazette := "Službene novine Federacije BiH 9/05", article }

/-- ZRS čl. 21 st. 5, 25 st. 6 (quoted above). Conditions: a ministry's first-instance decision on representativeness. Allowed: the suit. The law gives
way where 'drugim zakonom' it is otherwise determined (čl. 1). -/
def suitOpen : Norm Decision Step :=
  { source := zrs "čl. 21 st. 5, čl. 25 st. 6"
    enacted := 20211230
    scope := fun d => d.representativeness = true ∧ d.firstInstance = true
    yields := fun s => s.rank = .law ∧ s.act ≠ "Zakon o reprezentativnosti sindikata i udruženja poslodavaca"
    deontic := .permission fun _ c => c = .suit }

/-- ZUS čl. 9 with ZUP čl. 11 st. 1 and 224 st. 4, before any special law. Conditions: a first-instance decision against which an appeal lies, here one
of a cantonal body under a federal law. Compliant: no suit. -/
def appealFirst : Norm Decision Step :=
  { source := zus "čl. 9"
    enacted := 20050224
    scope := fun d => d.firstInstance = true ∧ d.cantonal = true
    deontic := .duty fun _ c => c ≠ .suit }

/-- ZUP čl. 11 st. 1, second sentence, used by ZRS čl. 21 st. 5 and 25 st. 6: no appeal against these decisions. -/
def appealExcluded : Exception Decision :=
  { source := zrs "čl. 21 st. 5, čl. 25 st. 6"
    holds := fun d => d.representativeness = true ∧ d.firstInstance = true }

/-- The bar of ZUS čl. 9 with the exclusion. -/
def appealFirstUnlessExcluded : Norm Decision Step := { appealFirst with exceptions := [appealExcluded] }

/-- Where the ZRS opens the suit no appeal is allowed, so the ZUS does not bar it. -/
theorem not_genuine : ¬ GenuineConflict suitOpen appealFirstUnlessExcluded :=
  fun ⟨_, h, _⟩ => h.2.1.2 appealExcluded (List.mem_cons_self ..) h.1.1

/-- The bar keeps its cases: any other first-instance decision of a cantonal body under a federal law. -/
theorem bar_still_applies : appealFirstUnlessExcluded.applies ⟨false, true, true⟩ := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he h
  cases he with
  | head => exact Bool.noConfusion h.1
  | tail _ h' => cases h'

/-! ## The other readings -/

/-- St. 5 read as naming the remedy against the decision on the appeal. -/
def suitAfterAppeal : Norm Decision Step :=
  { suitOpen with scope := fun d => d.representativeness = true ∧ d.firstInstance = false }

theorem not_genuine_if_after_appeal : ¬ GenuineConflict suitAfterAppeal appealFirst :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true (h.1.1.2.symm.trans h.2.1.1.1)

/-- The candidate's reading: the suit is open at once and the appeal stays. A union refused by a cantonal ministry could sue under one law and not
under the other; the ZRS is later but gives way to other laws, so no rule would decide. -/
theorem conflict_if_appeal_kept : GenuineConflict suitOpen appealFirst :=
  ⟨⟨true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .suit, rfl, fun h => h rfl⟩,
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩),
    fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih1848
