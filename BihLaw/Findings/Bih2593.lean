import BihLaw.Defeasible

/-!
# BIH-2593: a foreign citizen who is a civilian victim of war, Kanton Sarajevo

Formalized in MH-3068, on the same reading as BIH-2592.

* FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (FZ) čl. 12 st. 4: 'Strani državljani, koji su tjelesno oštećenje
  zadobili ili im je član porodice poginuo ili nestao kao civilna žrtva rata, ostvaruju prava utvrđena ovim zakonom, ako po istom osnovu ne ostvaruju
  prava od države čiji su državljani ili države na čijem teritoriju imaju prebivalište.' St. 7: 'O ostvarivanju prava iz stava (4) ovog člana, rješava
  nadležni općinski organ prema mjestu posljednjeg prebivališta stranog državljanina u Federaciji.' St. 1 (citizens with residence in the Federation)
  is the general rule beside which st. 4 stands.
* FZ čl. 10 st. 1 a), 18, 22 (from 60 % of damage), 20 (requests until 17. 2. 2024, except for leftover war material), 58 (applied from 1. 1. 2024).
* Kanton Sarajevo Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KZ) čl. 6: 'Prava po ovom zakonu ne mogu
  ostvariti osobe koje nisu državljani Bosne i Hercegovine, ukoliko ovim zakonom nije drugačije propisano.'

**The exception of čl. 6** needs a rule of KZ itself. Those KZ has for foreigners are on families with children (čl. 132 st. 3, 148a, 156 st. 2); the
chapter on civilian victims (čl. 120 to 129) has none. KZ čl. 2 applies the federal law only to questions KZ does not regulate; čl. 6 regulates this
one.

**The reading** of 'prava po ovom zakonu': the rights KZ regulates, the allowances of civilian victims among them, with the grounds for and against of
`BihLaw/Findings/Bih2592.lean` (KZ čl. 1, 120, 121, 124, 170; against: the canton's own rights only, or those of the law 36/99 which KZ čl. 1 names).
The reading not taken is the control `no_collision_if_only_cantonal_rights`.

**Priority.** Two legal orders and no clause by which one yields: 'ovim zakonom' in čl. 6 is KZ.
-/

namespace BihLaw.Findings.Bih2593

/-- A person who asks for the personal disability allowance. -/
structure Applicant where
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- a citizen of BiH -/
  citizenOfBiH : Bool
  /-- a citizen of another state -/
  citizenElsewhere : Bool
  /-- the last residence in the Federation was in a municipality of Kanton Sarajevo (FZ čl. 12 st. 7) -/
  lastResidenceInCanton : Bool
  /-- a civilian when hurt, by an event of FZ čl. 10 st. 1 a) -/
  civilianHurtByWarEvent : Bool
  /-- hurt by leftover war material after the war (FZ čl. 20 st. 2) -/
  leftoverMaterial : Bool
  /-- established damage of the organism, percent -/
  damage : Nat
  /-- has rights on the same ground from the state of citizenship or of residence -/
  rightsFromOtherState : Bool
  /-- finally convicted of a crime named in FZ čl. 13 st. 1 -/
  convictedOfListedCrime : Bool
  /-- serving a prison sentence of six months or more (FZ čl. 14 st. 1) -/
  servingSentence : Bool
  /-- uses or can use the same right under other rules, without the choice of FZ čl. 6 st. 2 -/
  sameRightElsewhere : Bool

inductive Act where
  /-- the right is exercised: claimed and recognised -/
  | exercise
  | goWithout
  deriving DecidableEq, Repr

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- FZ čl. 12 st. 4 and 7 with čl. 10, 18, 20, 22 and 58 (quoted or named above), for the allowance on the ground of one's own damage and a body of
Kanton Sarajevo. Conditions: a request since 1. 1. 2024 by a foreign citizen with the last residence in the canton, a civilian hurt by a war event with at
least 60 % damage, no rights on that ground from the other states, and a request in the time of čl. 20 unless the cause is leftover material.
Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
def foreignersRight : Norm Applicant Act :=
  { source := federal "čl. 12 st. 4, 7"
    enacted := 20230817
    scope := fun s => 20240101 ≤ s.requested ∧ s.citizenOfBiH = false ∧ s.citizenElsewhere = true ∧ s.lastResidenceInCanton = true ∧
      s.civilianHurtByWarEvent = true ∧ 60 ≤ s.damage ∧ s.rightsFromOtherState = false ∧
      (s.requested ≤ 20240217 ∨ s.leftoverMaterial = true)
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ a => a = .exercise }

/-- KZ čl. 6 (quoted above), for a claim the article reaches (`reach`). Condition: not a citizen of BiH. Compliant: the right is not exercised. -/
def onlyCitizensFor (reach : Applicant → Prop) : Norm Applicant Act :=
  { source := cantonal "čl. 6"
    scope := fun s => s.citizenOfBiH = false ∧ reach s
    deontic := .duty fun _ a => a ≠ .exercise }

/-- The reading taken: the article reaches the allowances of civilian victims. -/
def onlyCitizens : Norm Applicant Act := onlyCitizensFor fun _ => True

/-- Hurt by a shell in Sarajevo as a child in 1993 (70 % damage), then a resident of Novo Sarajevo; now a citizen and resident of another state only,
which gives nothing for it. The request is of 22 January 2024, within the time of čl. 20. -/
def witness : Applicant :=
  { requested := 20240122, citizenOfBiH := false, citizenElsewhere := true, lastResidenceInCanton := true, civilianHurtByWarEvent := true,
    leftoverMaterial := false, damage := 70, rightsFromOtherState := false, convictedOfListedCrime := false, servingSentence := false,
    sameRightElsewhere := false }

theorem foreignersRight_applies : foreignersRight.applies witness := by
  refine ⟨⟨by decide, rfl, rfl, rfl, rfl, by decide, rfl, Or.inl (by decide)⟩, ?_⟩
  intro e h
  simp only [foreignersRight, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp [witness]

/-- The federal law gives the witness its rights, decided by the municipality of the last residence, in the canton; the canton's law gives the rights it
regulates to no one who is not a citizen. -/
theorem conflict : GenuineConflict foreignersRight onlyCitizens :=
  ⟨witness, ⟨foreignersRight_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, .exercise, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same still arises: hurt by leftover war material after the war, such a person has no time limit for the request. -/
theorem conflict_later_request :
    GenuineConflictAt foreignersRight onlyCitizens { witness with requested := 20250512, leftoverMaterial := true } := by
  refine ⟨⟨⟨⟨by decide, rfl, rfl, rfl, rfl, by decide, rfl, Or.inr rfl⟩, ?_⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, .exercise, rfl, fun h => h rfl⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e h
  simp only [foreignersRight, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp [witness]

/-- Control: if čl. 6 reached only rights the canton gives of its own, or only those of 36/99, this claim would be outside it. -/
theorem no_collision_if_only_cantonal_rights (s : Applicant) :
    ¬ Collide foreignersRight (onlyCitizensFor fun _ => False) s :=
  fun ⟨_, hb, _⟩ => hb.1.2

/-- Control: whoever has such rights from another state has none under čl. 12 st. 4. -/
theorem no_collision_if_provided_for (s : Applicant) (h : s.rightsFromOtherState = true) : ¬ Collide foreignersRight onlyCitizens s :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1.2.2.2.2.2.2.1)

end BihLaw.Findings.Bih2593
