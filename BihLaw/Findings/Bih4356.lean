import BihLaw.Defeasible

/-!
# BIH-4356: a foreign citizen who is a civilian victim of war, without reciprocity, Srednjobosanski kanton

Formalized in MH-3773.

* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23), applied from 1. 1. 2024 (čl. 58).
* "SZ": Srednjobosanski kanton, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom (10/05 to 4/26).

* FZ čl. 12 st. 4: 'Strani državljani, koji su tjelesno oštećenje zadobili ili im je član porodice poginuo ili nestao kao civilna žrtva rata, ostvaruju
  prava utvrđena ovim zakonom, ako po istom osnovu ne ostvaruju prava od države čiji su državljani ili države na čijem teritoriju imaju prebivalište.'
  St. 7: 'O ostvarivanju prava iz stava (4) ovog člana, rješava nadležni općinski organ prema mjestu posljednjeg prebivališta stranog državljanina u
  Federaciji.'
* FZ čl. 10 st. 1 a), 18, 22 (the personal benefit from 60 % of damage), 20 (requests on that ground until 17. 2. 2024, except for leftover war material),
  31, 34 f) ('roditelji … imaju pravo na porodičnu invalidninu'), 6 st. 1, 13 st. 1, 14 st. 1 (who has no rights).
* SZ čl. 106 st. 3: 'Strani državljani koji su dobili tjelesno oštećenje ili im je član porodice poginuo kao civilna žrtva rata, ostvaruju prava utvrđena
  ovim zakonom ako po istom osnovu ne ostvaruju prava od države čiji su državljani ili države na čijem području imaju prebivalište, u skladu s
  reciprocitetom.' St. 1 keeps the rights to citizens otherwise. The parent: čl. 113 st. 1.

**'U skladu s reciprocitetom'** is read as a condition of the right. SZ does not say what kind of reciprocity it means, or who establishes it: a treaty, the
law of the other state, or its practice. The witness comes from a state where there is none of them, so nobody has anything to weigh, and the proof holds
for every meaning that asks at least one (`conflict_for_any_form`). If the words added no condition (only a reminder that treaties are to be applied),
nothing would collide: control `no_collision_if_words_add_nothing`. Against that: the rest of the sentence is the federal one word for word, and the words
would then say nothing about a foreigner whose state has no treaty with BiH.

**The reading taken.** 'Pravo … utvrđeno ovim zakonom' in SZ is the benefit both laws name, on the canton's conditions. For it: SZ čl. 1 'bliže'
regulates 'osnovna prava civilnih žrtava rata i članova njihovih porodica', so rights that exist; čl. 104 gives persons recognised under the rules
applied in the Federation their rights 'u obimu i pod uvjetima propisanim ovim zakonom'; the benefits have the same names and grounds, and the centre
decides on them (čl. 130; FZ čl. 12 st. 6, 38). FZ čl. 4 lets a canton widen the rights, not narrow them, and čl. 56 orders it to align its rules.
Against it: FZ čl. 11 st. 2 says that these benefits 'ostvaruju se po ovom zakonu', so SZ may be read as speaking only of a benefit of the canton's
own; and SZ čl. 122 st. 1 denies its rights to whoever has them 'prema drugim propisima'. If FZ were such an 'other' rule, SZ would leave its
beneficiaries to FZ; but FZ čl. 6 st. 1 says the same, so each law would send them to the other, and both clauses are read as meaning rules on other
persons (veterans, insured persons). No clause excludes the other reading: it is the control `no_collision_if_only_cantonal_rights`.

**Priority.** Two legal orders and no clause by which one yields. The federal law is the one to apply; that does not settle the pair.

**Text.** The amending law 2/06 of SZ was not found; no later law replaced this provision. The proof is about the text as it stands in `corpus/`.
-/

namespace BihLaw.Findings.Bih4356

/-- A foreign citizen who claims the personal benefit, or as a parent the family benefit. -/
structure Applicant where
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- a citizen of BiH -/
  citizenOfBiH : Bool
  /-- a citizen of another state -/
  citizenElsewhere : Bool
  /-- the last residence in the Federation is or was in a municipality of the canton (FZ čl. 12 st. 7) -/
  lastResidenceInCanton : Bool
  /-- a civilian when hurt, by an event of FZ čl. 10 st. 1 a) and SZ čl. 103 st. 1 -/
  civilianHurtByWarEvent : Bool
  /-- hurt by leftover war material after the war (FZ čl. 20 st. 2) -/
  leftoverMaterial : Bool
  /-- established damage of the body, percent -/
  damage : Nat
  /-- the parent of a civilian killed in those circumstances, who claims the family benefit (FZ čl. 34 f; SZ čl. 113 st. 1) -/
  parentOfKilledCivilian : Bool
  /-- has rights on the same ground from the state of citizenship or of residence -/
  rightsFromOtherState : Bool
  /-- a treaty of BiH with the applicant's state secures such rights to the citizens of both -/
  treaty : Bool
  /-- the law of that state gives citizens of BiH such rights -/
  lawOfOtherState : Bool
  /-- that state grants them in practice -/
  practiceOfOtherState : Bool
  /-- finally convicted of a crime named in FZ čl. 13 st. 1 -/
  convictedOfListedCrime : Bool
  /-- serving a prison sentence of six months or more (FZ čl. 14 st. 1) -/
  servingSentence : Bool
  /-- uses or can use the same right under other rules (FZ čl. 6 st. 1), without the choice of st. 2 -/
  sameRightElsewhere : Bool

inductive Act where
  /-- the right is exercised: claimed and recognised on this request -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
    gazette := "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- FZ čl. 12 st. 4 and 7 with čl. 10, 18, 20, 22, 31, 34 f) and 58 (quoted or named above). Conditions: a request since 1. 1. 2024 by a foreign citizen with
the last residence in the canton and no rights on that ground from the other states; and either a civilian hurt by a war event with at least 60 % damage,
in the time of čl. 20 unless the cause is leftover material, or the parent of a killed civilian. Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
def foreignersRight : Norm Applicant Act :=
  { source := federal "čl. 12 st. 4"
    enacted := 20230817
    scope := fun s => 20240101 ≤ s.requested ∧ s.citizenOfBiH = false ∧ s.citizenElsewhere = true ∧ s.lastResidenceInCanton = true ∧
      s.rightsFromOtherState = false ∧
      ((s.civilianHurtByWarEvent = true ∧ 60 ≤ s.damage ∧ (s.requested ≤ 20240217 ∨ s.leftoverMaterial = true)) ∨
        s.parentOfKilledCivilian = true)
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ a => a = .exercise }

/-- Reciprocity in its widest meaning: a treaty, the law or the practice of the other state. -/
def anyReciprocity (s : Applicant) : Prop :=
  s.treaty = true ∨ s.lawOfOtherState = true ∨ s.practiceOfOtherState = true

/-- SZ čl. 106 st. 3 (quoted above), with `reciprocity` for what the last words ask, for a claim the article reaches (`reach`). Condition: a foreign citizen.
Compliant: the right is exercised only without such rights from the other states and with reciprocity. -/
def withReciprocityFor (reciprocity reach : Applicant → Prop) : Norm Applicant Act :=
  { source := cantonal "čl. 106 st. 3"
    scope := fun s => s.citizenOfBiH = false ∧ s.citizenElsewhere = true ∧ reach s
    deontic := .duty fun s a => a = .exercise → s.rightsFromOtherState = false ∧ reciprocity s }

/-- The reading taken: the article reaches the benefits of civilian victims, and any form of reciprocity is enough. -/
def withReciprocity : Norm Applicant Act := withReciprocityFor anyReciprocity fun _ => True

/-- Hurt by a shell in Travnik in 1993 (70 % damage), later a resident there; now a citizen only of another state, which gives nothing for it, and under
whose treaties, law and practice a citizen of BiH would get nothing either. The request is of 22 January 2024, within the time of FZ čl. 20. -/
def witness : Applicant :=
  { requested := 20240122, citizenOfBiH := false, citizenElsewhere := true, lastResidenceInCanton := true, civilianHurtByWarEvent := true,
    leftoverMaterial := false, damage := 70, parentOfKilledCivilian := false, rightsFromOtherState := false, treaty := false,
    lawOfOtherState := false, practiceOfOtherState := false, convictedOfListedCrime := false, servingSentence := false, sameRightElsewhere := false }

theorem foreignersRight_applies : foreignersRight.applies witness :=
  ⟨⟨by decide, rfl, rfl, rfl, rfl, Or.inl ⟨rfl, by decide, Or.inl (by decide)⟩⟩, by
      intro e h
      simp only [foreignersRight, List.mem_cons, List.not_mem_nil, or_false] at h
      rcases h with h | h | h <;> subst h <;> simp [witness]⟩

/-- Whatever form of reciprocity SZ means, as long as it asks at least one of the three. -/
theorem conflict_for_any_form (reciprocity : Applicant → Prop) (hr : ∀ s, reciprocity s → anyReciprocity s) :
    GenuineConflictAt foreignersRight (withReciprocityFor reciprocity fun _ => True) witness :=
  ⟨⟨foreignersRight_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial⟩, .exercise, rfl, fun h => by
      rcases hr _ (h rfl).2 with h | h | h <;> cases h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The federal law gives the witness its rights because the other state gives none; the canton's asks reciprocity too, and there is none. -/
theorem conflict : GenuineConflict foreignersRight withReciprocity :=
  ⟨witness, conflict_for_any_form anyReciprocity fun _ h => h⟩

/-- The same today, without any time limit: a parent, a foreign citizen, of a civilian killed in the war. -/
theorem conflict_parent :
    GenuineConflictAt foreignersRight withReciprocity
      { witness with requested := 20250512, civilianHurtByWarEvent := false, damage := 0, parentOfKilledCivilian := true } :=
  ⟨⟨⟨⟨by decide, rfl, rfl, rfl, rfl, Or.inr rfl⟩, by
      intro e h
      simp only [foreignersRight, List.mem_cons, List.not_mem_nil, or_false] at h
      rcases h with h | h | h <;> subst h <;> simp [witness]⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial⟩, .exercise, rfl, fun h => by
      rcases (h rfl).2 with h | h | h <;> cases h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control, the reading not taken: if SZ spoke only of a benefit of the canton's own, it would not reach this claim. -/
theorem no_collision_if_only_cantonal_rights (s : Applicant) : ¬ Collide foreignersRight (withReciprocityFor anyReciprocity fun _ => False) s :=
  fun ⟨_, hb, _⟩ => hb.1.2.2

/-- Control, a reading not taken: if the last words added no condition, the two sentences would say the same. -/
theorem no_collision_if_words_add_nothing (s : Applicant) :
    ¬ Collide foreignersRight (withReciprocityFor (fun _ => True) fun _ => True) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2.2.2.2.1, trivial⟩

/-- Control: with reciprocity nothing collides. -/
theorem no_collision_with_reciprocity (s : Applicant) (h : anyReciprocity s) : ¬ Collide foreignersRight withReciprocity s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2.2.2.2.1, h⟩

end BihLaw.Findings.Bih4356
