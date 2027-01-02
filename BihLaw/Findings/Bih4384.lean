import BihLaw.Defeasible

/-!
# BIH-4384: whether a war invalid's personal disability allowance counts as income for the permanent allowance, Tuzlanski kanton

* FBiH Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (FZ) čl. 27 st. 3: 'Kod utvrđivanja prihoda
  domaćinstva, u smislu stava 1. ovog člana, ne uzimaju se u obzir prihodi ostvareni na ime novčane naknade, odnosno invalidnine za oštećenje organizma,
  novčane naknade za pomoć i njegu od strane drugog lica, dodatka na djecu i stipendije učenika i studenata.'
* Tuzlanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ) čl. 15 st. 1: 'Ukupan prihod domaćinstva
  čine prihodi koje članovi domaćinstva ostvaruju po osnovu: … 4. primanja po propisima o boračko-invalidskoj zaštiti i zaštiti civilnih žrtava rata'.
  St. 4: 'Prihodom se ne smatraju: lična invalidnina, novčana naknada za pomoć i njegu od strane drugog lica, ortopedski dodatak, stalna novčana pomoć,
  dječiji dodatak i stipendije učenika i studenata ostvareni u skladu sa Federalnim zakonom, Zakonom o materijalnoj podršci porodicama s djecom u
  Federaciji Bosne i Hercegovine i ovim zakonom.' 'Federalni zakon' is FZ (čl. 1).
* FBiH Zakon o pravima branilaca i članova njihovih porodica čl. 8 item 1 and čl. 9, 12: the 'lična invalidnina' of a war invalid, set by the degree of
  damage to the body ('oštećenje organizma'). So it is an 'invalidnina za oštećenje organizma'.

**What 'ostvareni u skladu sa …' belongs to** (`Limit`). Taken: to every item of the list. Grounds: (1) the participle stands once, after the whole list, in
the plural that a list of nouns of different gender takes (with 'stipendije' alone it would be 'ostvarene'; with 'dječiji dodatak i stipendije' it
fits too, so this does not decide); (2) FZ, named first, was the source of a 'lična invalidnina' and of the permanent allowance (but of the child
allowance and of scholarships as well: its čl. 6 st. 2, corrected in MH-3966); (3) history: 11/15 čl. 4 wrote st. 4 with the same list and no such words, so a
later law added them, and they were added to limit it; 5/12 and 12/00 too left out the disability benefit without naming a source; (4) otherwise st. 4 would
take out of st. 1 item 4 the first benefit of a war invalid without a word on those rules. On the other reading (the words limit the last items only) the
allowance is left out whatever its source and nothing collides: `no_collision_if_limit_on_last_items`.

FZ čl. 27 st. 1 lets the canton say which income counts; st. 3 limits that power in words, so it is no clause by which FZ yields.

A civilian victim's allowance is not claimed: KZ čl. 73 names it among the rights of KZ itself, so it may be one 'u skladu sa … ovim zakonom'.

**Priority.** Two legal orders; no clause of either article yields.
-/

namespace BihLaw.Findings.Bih4384

open BihLaw

/-- The rules a benefit is paid under. -/
inductive PaidUnder where
  /-- FZ, the law on support to families with children, or KZ -/
  | namedLaws
  /-- the rules on the protection of veterans and war invalids -/
  | veteransRules
  /-- the rules on civilian victims of war -/
  | civilianVictimsRules
  deriving DecidableEq, Repr

inductive Kind where
  | personalDisabilityAllowance
  | careAllowance
  | orthopaedicSupplement
  | permanentAllowance
  | childAllowance
  | scholarship
  /-- anything else, for example a family disability allowance -/
  | other
  deriving DecidableEq, Repr

/-- A receipt of a household member, when the household's income is worked out for the permanent allowance. -/
structure Receipt where
  kind : Kind
  basis : PaidUnder
  /-- it is paid for damage to the body ('za oštećenje organizma') -/
  forBodilyDamage : Bool
  deriving Repr

inductive Act where
  | count
  | leaveOut
  deriving DecidableEq, Repr

/-- How far the closing words of KZ čl. 15 st. 4 reach. -/
inductive Limit where
  | wholeList
  | lastItems
  deriving DecidableEq, Repr

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23", article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

/-- KZ čl. 15 st. 4: the receipts that are no income. -/
def LeftOut (l : Limit) (r : Receipt) : Prop :=
  r.kind ≠ .other ∧ match l with
    | .wholeList => r.basis = .namedLaws
    | .lastItems => (r.kind = .childAllowance ∨ r.kind = .scholarship) → r.basis = .namedLaws

/-- KZ čl. 15 st. 1 item 4 (quoted above). Condition: a receipt under the rules on war invalids or civilian victims of war. Exception: st. 4. Compliant: it is
counted in the household's income. -/
def counted (l : Limit) : Norm Receipt Act :=
  { source := cantonal "čl. 15 st. 1 tač. 4"
    scope := fun r => r.basis = .veteransRules ∨ r.basis = .civilianVictimsRules
    exceptions := [{ source := cantonal "čl. 15 st. 4", holds := LeftOut l }]
    deontic := .duty fun _ a => a = .count }

/-- FZ čl. 27 st. 3 (quoted above), for the benefits the finding is about. Condition: a disability benefit paid for damage to the body; the article names no
source. (Its other items, the care allowance, the child allowance and scholarships, are not needed.) Compliant: it is left out of the income. -/
def notCounted : Norm Receipt Act :=
  { source := federal "čl. 27 st. 3"
    scope := fun r => r.kind = .personalDisabilityAllowance ∧ r.forBodilyDamage = true
    deontic := .duty fun _ a => a = .leaveOut }

/-- The personal disability allowance of a war invalid, paid under the veterans' law by the degree of damage to the body. -/
def witness : Receipt := { kind := .personalDisabilityAllowance, basis := .veteransRules, forBodilyDamage := true }

/-- A war invalid who asks for the permanent allowance receives a personal disability allowance. It is a receipt under the rules on war invalids and not
one under the laws st. 4 names, so the canton has it counted; it is a disability benefit for damage to the body, so the federal law has it left out. -/
theorem conflict : GenuineConflict (counted .wholeList) notCounted :=
  ⟨witness, ⟨⟨Or.inl rfl, by
        intro e he
        simp only [counted, List.mem_cons, List.not_mem_nil, or_false] at he
        subst he
        intro h
        exact PaidUnder.noConfusion h.2⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h1, h2⟩ => Act.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control, the reading not taken: if the closing words limit only the child allowance and the scholarships, no disability allowance is counted and nothing
collides. -/
theorem no_collision_if_limit_on_last_items (r : Receipt) : ¬ Collide (counted .lastItems) notCounted r := by
  intro ⟨ha, hb, _⟩
  have hk : r.kind = .personalDisabilityAllowance := hb.1.1
  refine ha.2 { source := cantonal "čl. 15 st. 4", holds := LeftOut .lastItems } (List.Mem.head _) ⟨?_, ?_⟩
  · rw [hk]; exact Kind.noConfusion
  · intro h
    rw [hk] at h
    rcases h with h | h <;> exact Kind.noConfusion h

/-- Control: an allowance under the laws st. 4 names is left out by both. -/
theorem no_collision_under_named_laws (l : Limit) (r : Receipt) (h : r.basis = .namedLaws) : ¬ Collide (counted l) notCounted r := by
  intro ⟨ha, _, _⟩
  rcases ha.1 with h' | h' <;> exact PaidUnder.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih4384
