import BihLaw.Defeasible

/-!
# BIH-2427, second formalization (MH-2271)

Written from the claim and the articles alone. The police officers law gives a payment 'u slučaju smrti člana uže obitelji'
(čl. 101 st. 1 tač. d) in the amount the Government sets by a bylaw (čl. 102). For the death of a spouse or child the
Government's decree gives two average net salaries (čl. 11 st. 3 tač. b), the collective agreement three average salaries
(čl. 46 st. 2).

All situations lie after 28. 12. 2025, when the law entered into force, and within the 36 months of the agreement (čl. 74).
-/

namespace BihLaw.Findings.Bih2427CrossCheck

/-- Who died, in relation to the officer. -/
inductive Deceased where
  | spouse
  | child
  /-- "unuče bez oba roditelja" (decree only) -/
  | grandchildWithoutParents
  /-- "roditelj u skrbi" (agreement only; the decree has parents in tač. c, one average salary) -/
  | parentInCare
  deriving Repr, DecidableEq

structure Situation where
  /-- An officer of the Uprava policije with police powers (law čl. 2; agreement čl. 1, 6 tač. b). -/
  policeOfficer : Bool
  deceased : Deceased
  /-- Lived in one household with the officer (decree čl. 11 st. 4, 14). -/
  household : Bool
  /-- For a child or grandchild: under 18, under 26 in regular schooling and not employed, or unable to work (decree čl. 14
  tač. b, e). Without meaning for the others. -/
  dependentAge : Bool
  /-- The average monthly net salary in the Federation last published, in fening. -/
  averageNet : Nat
  deriving Repr, DecidableEq

/-! Conduct is a number: the payment made to the officer, in fening. -/

/-- Whether the decree pays: the household of čl. 11 st. 4 and 14, and the age of čl. 14 tač. b for a child or grandchild.
These are conditions of the payment, so they stand in the amount and not in the norm's scope. -/
def decreePays (s : Situation) : Bool :=
  s.household && (s.deceased == .spouse || s.dependentAge)

def decreeAmount (s : Situation) : Nat := if decreePays s then 2 * s.averageNet else 0

def decreeSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw
    act := "Uredba o plaćama, dodacima i naknadama policijskih službenika Županije Posavske"
    gazette := "Narodne novine Županije Posavske 11/14, 7/15, 8/15, 16/19, 4/22, 8/23"
    article := "čl. 11 st. 3 tač. b, st. 4 (under Zakon o policijskim službenicima 17/25 čl. 101 st. 1 tač. d, 102)" }

def agreementSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw
    act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutarnjih poslova Županije Posavske"
    gazette := "Narodne novine Županije Posavske 7/25"
    article := "čl. 46 st. 2" }

/-- Čl. 11 st. 3 tač. b: "u slučaju smrti bračnog druga, djeteta ili unučeta bez oba roditelja pod uvjetima iz članka 14. (2)
ove Uredbe, u iznosu od dvije prosječne mjesečne neto plaće isplaćene u Federaciji …"; st. 4: "isplaćuju se policijskom
službeniku, ukoliko su članovi uže obitelji živjeli u zajedničkom domaćinstvu sa policijskim službenikom". Čl. 14 has no
numbered paragraphs; its tač. b is meant. In force 1. 1. 2015 (čl. 21).

`outranks`: FBiH Zakon o radu čl. 141 st. 1 lets a collective agreement regulate rights "u skladu sa zakonom i drugim
propisima", and the decree is such a 'propis'. An inference: the agreement was not issued under the decree. -/
def decree : Norm Situation Nat :=
  { source := decreeSource
    enacted := 20150101
    scope := fun s => s.policeOfficer = true ∧
      (s.deceased = .spouse ∨ s.deceased = .child ∨ s.deceased = .grandchildWithoutParents)
    outranks := fun src => src.act = agreementSource.act
    deontic := .duty fun s c => c = decreeAmount s }

/-- Čl. 46 st. 2: "U slučaju smrti supružnika, djeteta i roditelja u skrbi uposlenika, uposlenik ima pravo na novčanu pomoć u
visini tri iznosa prosječne plaće isplaćene u Federaciji po posljednjem objavljenom statističkom podatku." No household and no
age. The paragraph does not say 'neto'; taken as net here, see `differ_if_gross`. `overrides`: čl. 2 st. 1, "… drugim pravnim
propisima ne mogu se utvrditi manja prava", and st. 2, "primjenjuje se za uposlenike najpovoljnije pravo". In force on signing,
30. 5. 2025 (čl. 78). -/
def agreement : Norm Situation Nat :=
  { source := agreementSource
    enacted := 20250530
    scope := fun s => s.policeOfficer = true ∧
      (s.deceased = .spouse ∨ s.deceased = .child ∨ s.deceased = .parentInCare)
    overrides := fun _ => True
    deontic := .duty fun s c => c = 3 * s.averageNet }

/-- An officer's spouse, who lived with the officer, dies; the average net salary is taken as 1.600,00 KM. -/
def witness : Situation :=
  { policeOfficer := true, deceased := .spouse, household := true, dependentAge := false, averageNet := 160000 }

/-- The agreement is later and claims priority; the decree stands above it. Nothing settles the pair. -/
theorem unsettled : ¬ Settled agreement decree ∧ ¬ Settled decree agreement :=
  ⟨fun h => h.2 .superior ⟨Or.inr (Or.inr rfl), fun h => h⟩,
   fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Every death of a spouse or child collides: two average salaries or nothing against three. -/
theorem genuine_at (s : Situation) (ho : s.policeOfficer = true) (hd : s.deceased = .spouse ∨ s.deceased = .child)
    (hn : 0 < s.averageNet) : GenuineConflictAt agreement decree s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨ho, hd.elim Or.inl fun h => Or.inr (Or.inl h)⟩,
    Norm.applies_of_no_exceptions rfl ⟨ho, hd.elim Or.inl fun h => Or.inr (Or.inl h)⟩, ?_⟩, unsettled⟩
  intro c h
  have h1 : c = 3 * s.averageNet := h.1
  have h2 : c = if decreePays s then 2 * s.averageNet else 0 := h.2
  split at h2 <;> omega

/-- **BIH-2427.** The decree gives the widowed officer 3.200,00 KM, the agreement 4.800,00 KM. -/
theorem conflict : GenuineConflict agreement decree :=
  ⟨witness, genuine_at witness rfl (Or.inl rfl) (by decide)⟩

/-- If the agreement's 'prosječna plaća' is the gross one (not lower than the net), the amounts differ all the same. -/
theorem differ_if_gross (s : Situation) (gross : Nat) (hg : s.averageNet ≤ gross) (hn : 0 < s.averageNet) :
    decreeAmount s < 3 * gross := by
  unfold decreeAmount
  split <;> omega

/-- Control: were the two acts of equal standing, the later agreement with its clause would prevail; the grandchild is a case
of the decree alone. -/
theorem settled_if_equal_standing : Settled agreement { decree with outranks := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 { witness with deceased := .grandchildWithoutParents } ⟨rfl, Or.inr (Or.inr rfl)⟩
    rcases h.2 with h | h | h <;> cases h
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: if the decree only set a minimum, three average salaries would honour both. Its words are 'u iznosu od', and law
čl. 102 has the bylaw set the amounts. -/
theorem no_conflict_if_minimum :
    ¬ Collide agreement { decree with deontic := .duty fun s c => decreeAmount s ≤ c } witness :=
  fun h => h.2.2 (3 * witness.averageNet) ⟨rfl, (by decide : decreeAmount witness ≤ 3 * witness.averageNet)⟩

end BihLaw.Findings.Bih2427CrossCheck
