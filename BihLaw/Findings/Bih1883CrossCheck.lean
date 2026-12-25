import BihLaw.Defeasible

/-!
# BIH-1883, second formalization (MH-1713): fingerprints and signature of a child under twelve

Written without sight of the first module. Texts read in `corpus/`: Zakon o putnim ispravama BiH čl. 8a, 18, 19c, 29–35;
Uputstvo 83/13 (whole). The amending act 60/13, which wrote čl. 19c, was read on the Agency's site for a clause on its application.

* **Law**, čl. 19c st. 4: "Otisci prstiju i potpis ne uzimaju se od djeteta do navršene 12. godine života." 60/13 čl. 15: "Ovaj
  Zakon stupa na snagu osmog dana od dana objavljivanja". It has no clause that puts st. 4 off.
* **Instruction**, čl. 2 st. 1: "Prilikom podnošenja zahtjeva za izdavanje putne isprave, uzimaju se sljedeći biometrijski podaci
  podnosioca zahtjeva: 1) fotografija, 2) otisci prstiju, 3) potpis." Čl. 7 st. 1 repeats the exemption, and st. 2 says: "Odredba iz
  stava (1) primjenjuje se po sticanju tehničkih uslova, odnosno po uvođenju novog obrasca knjižice putne isprave."

**What st. 2 leaves in force.** Čl. 7 is headed 'Izuzetak od pravila'. While the exception does not yet apply, the rule does: čl. 2
st. 1. The child is the 'podnosilac zahtjeva' of that rule though a parent files the application (law čl. 18 st. 2): čl. 1 says the
instruction covers the data of minors under twelve, and čl. 7 excepts them from it.

**When.** The collision lasts until the technical conditions are met or the new booklet is introduced (`no_collision_once_met`).

**Changed after the comparison with the first module.** The blind version (first commit of MH-1713) had two facts of the
situation for the conditions of čl. 7 st. 2, both false in the witness. The first module treats them as an open term, since no act
says when they were met. That is right, and the hypothesis is now stated here too. The first module also found that the price
rulebook 86/14 čl. 6 st. 2 speaks of passports of the new generation, so the collision ended by 12. 11. 2014.
-/

namespace BihLaw.Findings.Bih1883CrossCheck

/-- An application for a travel document for a person. -/
structure Application where
  /-- the document is electronic (čl. 19c st. 1) -/
  electronic : Bool
  /-- completed years of the person the document is for -/
  age : Nat
  /-- no medical reason, lasting or temporary, prevents taking prints (law čl. 19c st. 2, 29 st. 4; instruction čl. 5 st. 4) -/
  printsPossible : Bool
  /-- literate, and nothing else prevents signing (law čl. 19c st. 3; instruction čl. 6 st. 2) -/
  canSign : Bool
  /-- a travel document or identity card was applied for in the last 36 months (instruction čl. 2 st. 2) -/
  recentApplication : Bool
  /-- sent to have the data taken again (instruction čl. 2 st. 3) -/
  sentForRetaking : Bool

/-- What the authority takes from the person. -/
structure Taking where
  photograph : Bool
  fingerprints : Bool
  signature : Bool

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o putnim ispravama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13"
    article := article }

def instruction (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Uputstvo o načinu uzimanja biometrijskih podataka u postupku izdavanja putnih isprava"
    gazette := "Službeni glasnik BiH 83/13"
    article := article }

/-- Čl. 7 st. 2: from when the instruction's exemption applies. -/
def conditionsMet : OpenTerm Application :=
  { term := "po sticanju tehničkih uslova, odnosno po uvođenju novog obrasca knjižice putne isprave"
    source := instruction "čl. 7 st. 2"
    decidedBy := "the Agency and the Ministry of Civil Affairs, which introduce the booklet"
    why := "the instruction names no day, and no act read says when the conditions were met" }

/-- Čl. 19c st. 4. Conditions: an electronic document (st. 1), a child who has not completed twelve years. No exception. -/
def notFromChild : Norm Application Taking :=
  { source := law "čl. 19c st. 4"
    scope := fun s => s.electronic = true ∧ s.age < 12
    deontic := .duty fun _ c => c.fingerprints = false ∧ c.signature = false }

/-- Čl. 2 st. 1 with čl. 7 st. 2. Condition: an application for a travel document. Exceptions: čl. 7 st. 1, which by st. 2 holds
only once `conditionsMet` holds, and čl. 2 st. 2 unless st. 3 applies. Prints and signature are taken where they can be (čl. 5 st. 4, 6 st. 2). -/
def takenUntilConditionsMet : Norm Application Taking :=
  { source := instruction "čl. 7 st. 2"
    enacted := 20131105
    scope := fun _ => True
    exceptions :=
      [{ source := instruction "čl. 7 st. 1"
         holds := fun s => s.age < 12 ∧ conditionsMet.Holds s },
       { source := instruction "čl. 2 st. 2", holds := fun s => s.recentApplication = true ∧ s.sentForRetaking = false }]
    deontic := .duty fun s c => c.photograph = true ∧ (s.printsPossible = true → c.fingerprints = true) ∧
      (s.canSign = true → c.signature = true) }

/-- A bylaw against its law, and neither text gives way. -/
theorem unsettled :
    ¬ Settled notFromChild takenUntilConditionsMet ∧ ¬ Settled takenUntilConditionsMet notFromChild :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- They collide wherever both apply and the child can give a print or a signature. -/
theorem conflict_everywhere (s : Application) (ha : notFromChild.applies s) (hb : takenUntilConditionsMet.applies s)
    (hs : s.printsPossible = true ∨ s.canSign = true) :
    GenuineConflictAt notFromChild takenUntilConditionsMet s := by
  refine ⟨⟨ha, hb, ?_⟩, unsettled⟩
  intro c ⟨⟨h1, h2⟩, _, h3, h4⟩
  cases hs with
  | inl h => rw [h3 h] at h1; cases h1
  | inr h => rw [h4 h] at h2; cases h2

/-- A child of ten who can write, applying for a first passport after 5. 11. 2013 and before the conditions were met. -/
def witness : Application :=
  { electronic := true, age := 10, printsPossible := true, canSign := true, recentApplication := false, sentForRetaking := false }

/-- **Čl. 2 st. 1 and 7 st. 2 of the instruction against čl. 19c st. 4 of the law.** The witness is under twelve, so the law takes
neither prints nor signature. If the conditions of čl. 7 st. 2 are not yet met (hypothesis), the instruction's exemption does not
apply, so its rule takes both. -/
theorem conflict (h : ¬ conditionsMet.Holds witness) : GenuineConflict notFromChild takenUntilConditionsMet := by
  refine ⟨witness, conflict_everywhere witness (Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩) ⟨trivial, ?_⟩ (Or.inl rfl)⟩
  intro e he
  simp only [takenUntilConditionsMet, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact fun hc => h hc.2
  · exact fun hc => Bool.noConfusion hc.1

/-! ## Controls -/

/-- Once the conditions are met or the new booklet is introduced, the instruction exempts the same children: no collision. -/
theorem no_collision_once_met (s : Application) (h : conditionsMet.Holds s) :
    ¬ Collide notFromChild takenUntilConditionsMet s :=
  fun hc => hc.2.1.2 _ (.head _) ⟨hc.1.1.2, h⟩

/-- From twelve years on the law's exemption is silent. -/
theorem no_collision_from_twelve (s : Application) (h : 12 ≤ s.age) : ¬ Collide notFromChild takenUntilConditionsMet s :=
  fun hc => absurd hc.1.1.2 (Nat.not_lt.2 h)

end BihLaw.Findings.Bih1883CrossCheck
