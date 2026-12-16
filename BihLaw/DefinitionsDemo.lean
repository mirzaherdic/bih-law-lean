import BihLaw.Definitions

/-!
# BihLaw.DefinitionsDemo

**Fictional** controls for the defect kind `definition_defect` (`BihLaw.Definitions`, MH-349, MH-363).
Nothing here cites a real act or is a finding. Each failure is proved on a fictional set of definitions,
and a repaired version (or the other reading) is proved **not** to fail; `scripts/audit/test_audit.py`
checks that the failure proofs, reused on the repaired sets, do not compile
(`scripts/audit/fixtures/DefinitionFalseProof.lean`).

* **Several meanings, fixture BIH-9004** (`household_indeterminate`): a household is a community of
  family members, a family member a person living in a household. Among people living in a community,
  "all of them" and "none of them" both satisfy the two definitions. Repaired (`householdRepaired`):
  a household is a community of people living together; the meanings are fixed.
* **Two definitions of one term** (`young_unsatisfiable`): "u smislu ovog zakona" a young person is
  under 18 (čl. 2) and under 25 (čl. 30). A person of 20 is and is not one: no meaning. Repaired: čl. 30
  defines the term "u smislu ovog člana", a narrower scope, so it is not in the act's set at all.
* **A circle through a negation, with the reading as a parameter** (`sector_paradox`): the abstract
  form of the MH-349 lead. An authority is a listed body or a sector body; a sector body is a utility
  body that is "not an authority". On the reading that "authority" there takes the whole definition
  (`Use.whole`), a utility body that is not listed would be a sector body exactly when it is not one. On
  the reading that it means a listed body (`Use.listed`), the meanings are fixed (`sector_listed_determined`).
* **The inductive reading** (`supervision_indeterminate`, `supervision_least`): a public body is one
  financed from public funds or supervised by a public body. Two unfinanced bodies that supervise each
  other may be both public or neither; but "neither" is the least meaning, the usual reading of such a
  chain, so this circle is a defect only on a reading that says why the act does not take it. Mutual
  exclusion (`exclusion_noLeast`) has no least meaning at all.
-/

namespace BihLaw.DefinitionsDemo

open BihLaw.Definitions

def demoArt (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o fiktivnoj naknadi (fictional fixture)",
    gazette := "fictional", article }

/-! ## Several meanings: fixture BIH-9004 -/

/-- The two terms of fixture BIH-9004. -/
inductive Household where
  | household | member
  deriving DecidableEq, Repr

/-- A person, and whether they live in a community with others ("zajednica"). A household is read as
the people who make it up, so both terms are classes of persons. -/
structure Person where
  community : Bool
  deriving DecidableEq, Repr

/-- čl. 2 tač. 3: "Član porodice je lice koje živi u domaćinstvu." -/
def memberDef : Definition Household Person :=
  { term := .member, source := demoArt "čl. 2 tač. 3", scope := "u smislu ovog zakona",
    quote := "Član porodice je lice koje živi u domaćinstvu.",
    meaning := fun m p => m .household p }

/-- čl. 2 tač. 4: "Domaćinstvo je zajednica članova porodice." A person belongs to a household when they
live in a community and are a family member. -/
def householdDef : Definition Household Person :=
  { term := .household, source := demoArt "čl. 2 tač. 4", scope := "u smislu ovog zakona",
    quote := "Domaćinstvo je zajednica članova porodice.",
    meaning := fun m p => p.community && m .member p }

def household : DefinitionSet Household Person :=
  { defs := [memberDef, householdDef],
    defined := by intro t; cases t <;> simp [memberDef, householdDef],
    readings := [{ words := "zajednica članova porodice", source := demoArt "čl. 2 tač. 4",
                   taken := "both definitions read as fixed points: any meaning that satisfies them",
                   why := "the inductive (least) meaning makes nobody a family member, which the act cannot mean; nothing in it picks a larger one" }] }

/-- A person living in a community: "nobody is a member of a household" and "everyone living in a
community is" both satisfy čl. 2 tač. 3 and 4, and differ on that person. -/
theorem household_indeterminate : DefinitionIndeterminate household :=
  indeterminate_of (m₁ := fun _ _ => false) (m₂ := fun _ p => p.community)
    (by intro d hd; simp [household, memberDef, householdDef] at hd
        rcases hd with rfl | rfl <;> funext p <;> simp [memberDef, householdDef])
    (by intro d hd; simp [household, memberDef, householdDef] at hd
        rcases hd with rfl | rfl <;> funext p <;> simp [memberDef, householdDef])
    .household ⟨true⟩ (by decide)

/-- The repaired čl. 2 tač. 4: "Domaćinstvo je zajednica lica koja zajedno stanuju." -/
def householdRepaired : DefinitionSet Household Person :=
  { defs := [memberDef, { householdDef with
      quote := "Domaćinstvo je zajednica lica koja zajedno stanuju.", meaning := fun _ p => p.community }],
    defined := by intro t; cases t <;> simp [memberDef, householdDef] }

/-- Negative control: the repaired definitions fix both meanings. -/
theorem householdRepaired_determined : householdRepaired.Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂
  simp only [DefinitionSet.Satisfied, householdRepaired, List.forall_mem_cons, List.not_mem_nil,
    false_implies, implies_true, and_true, memberDef, householdDef] at h₁ h₂
  intro t
  cases t
  · rw [h₁.2, h₂.2]
  · rw [h₁.1, h₂.1, h₁.2, h₂.2]

theorem householdRepaired_not_indeterminate : ¬ DefinitionIndeterminate householdRepaired :=
  not_indeterminate_of_determined householdRepaired_determined

/-! ## Two definitions of one term -/

/-- One term, defined twice. -/
inductive Young where
  | young
  deriving DecidableEq, Repr

/-- A person, by age in completed years. -/
structure Aged where
  age : Nat
  deriving DecidableEq, Repr

/-- čl. 2: "Mlado lice, u smislu ovog zakona, je lice mlađe od 18 godina." -/
def young18 : Definition Young Aged :=
  { term := .young, source := demoArt "čl. 2", scope := "u smislu ovog zakona",
    quote := "Mlado lice, u smislu ovog zakona, je lice mlađe od 18 godina.",
    meaning := fun _ p => decide (p.age < 18) }

/-- čl. 30: "Mlado lice, u smislu ovog zakona, je lice mlađe od 25 godina." -/
def young25 : Definition Young Aged :=
  { term := .young, source := demoArt "čl. 30", scope := "u smislu ovog zakona",
    quote := "Mlado lice, u smislu ovog zakona, je lice mlađe od 25 godina.",
    meaning := fun _ p => decide (p.age < 25) }

def young : DefinitionSet Young Aged :=
  { defs := [young18, young25], defined := fun _ => ⟨young18, by simp, rfl⟩ }

/-- A person of 20 is a young person under čl. 30 and not under čl. 2, both "u smislu ovog zakona": no
meaning of the term satisfies both. -/
theorem young_unsatisfiable : DefinitionUnsatisfiable young := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm young18 (by simp [young])) ⟨20⟩
  have h₂ := congrFun (hm young25 (by simp [young])) ⟨20⟩
  simp only [young18, young25] at h₁ h₂
  rw [h₁] at h₂
  exact absurd h₂ (by decide)

/-- Repaired: čl. 30 says "u smislu ovog člana", so the act's set holds čl. 2 alone (a narrower scope is
never compared, `docs/method.md`). -/
def youngRepaired : DefinitionSet Young Aged :=
  { defs := [young18], defined := fun _ => ⟨young18, by simp, rfl⟩ }

/-- Negative control: the repaired set has a meaning. -/
theorem youngRepaired_satisfiable : ¬ DefinitionUnsatisfiable youngRepaired :=
  not_unsatisfiable_of_satisfied (m := fun _ p => decide (p.age < 18)) (by
    intro d hd
    simp [youngRepaired] at hd
    subst hd
    rfl)

/-! ## A circle through a negation, on two readings -/

/-- Two terms of the DEMO law. -/
inductive Sector where
  | authority | sectorBody
  deriving DecidableEq, Repr

/-- A body: listed in the DEMO law's list of authorities or not; in a utility sector or not. -/
structure Body where
  listed : Bool
  utility : Bool
  deriving DecidableEq, Repr

/-- What "not an authority" in the sector-body definition refers to: the whole definition of
"authority" (čl. 2), or the listed bodies only. The text allows both; the theorem names the one it
rests on. -/
inductive Use where
  | whole | listed
  deriving DecidableEq, Repr

/-- čl. 2: "Organ, u smislu ovog zakona, je organ sa liste iz Priloga 1 ili sektorski organ." -/
def authorityDef : Definition Sector Body :=
  { term := .authority, source := demoArt "čl. 2", scope := "u smislu ovog zakona",
    quote := "Organ, u smislu ovog zakona, je organ sa liste iz Priloga 1 ili sektorski organ.",
    meaning := fun m b => b.listed || m .sectorBody b }

/-- čl. 5: "Sektorski organ je subjekat u komunalnom sektoru koji nije organ u smislu ovog zakona.", with
"organ" read as `u` says. -/
def sectorDef (u : Use) : Definition Sector Body :=
  { term := .sectorBody, source := demoArt "čl. 5", scope := "u smislu ovog zakona",
    quote := "Sektorski organ je subjekat u komunalnom sektoru koji nije organ u smislu ovog zakona.",
    meaning := fun m b => b.utility && !(match u with | .whole => m .authority b | .listed => b.listed) }

def sector (u : Use) : DefinitionSet Sector Body :=
  { defs := [authorityDef, sectorDef u],
    defined := by intro t; cases t <;> simp [authorityDef, sectorDef],
    readings := [{ words := "koji nije organ u smislu ovog zakona", source := demoArt "čl. 5",
                   taken := match u with
                     | .whole => "'organ' takes the whole definition of čl. 2, sector bodies included"
                     | .listed => "'organ' means a body listed in Prilog 1",
                   why := "čl. 2 defines 'organ' for the whole act; čl. 5 st. 1 elsewhere says 'organ sa liste'" }] }

/-- On the reading `whole`: a utility body that is not listed would be a sector body exactly when it is
not one. -/
theorem sector_paradox : DefinitionUnsatisfiable (sector .whole) := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm authorityDef (by simp [sector])) ⟨false, true⟩
  have h₂ := congrFun (hm (sectorDef .whole) (by simp [sector])) ⟨false, true⟩
  simp only [authorityDef, sectorDef, Bool.false_or, Bool.true_and] at h₁ h₂
  rw [h₁] at h₂
  cases hs : m .sectorBody ⟨false, true⟩ <;> simp [hs] at h₂

/-- Negative control: on the reading `listed` there is no circle and the meanings are fixed. -/
theorem sector_listed_determined : (sector .listed).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂
  simp only [DefinitionSet.Satisfied, sector, List.forall_mem_cons, List.not_mem_nil,
    false_implies, implies_true, and_true, authorityDef, sectorDef] at h₁ h₂
  intro t
  cases t
  · rw [h₁.1, h₂.1, h₁.2, h₂.2]
  · rw [h₁.2, h₂.2]

theorem sector_listed_satisfiable : ¬ DefinitionUnsatisfiable (sector .listed) :=
  not_unsatisfiable_of_satisfied
    (m := fun t b => match t with
      | .authority => b.listed || (b.utility && !b.listed)
      | .sectorBody => b.utility && !b.listed)
    (by
      intro d hd
      simp [sector] at hd
      rcases hd with rfl | rfl <;> rfl)

/-! ## The inductive reading -/

/-- Two DEMO bodies; each supervises the other. -/
abbrev Entity := Bool

/-- One term. -/
inductive Public where
  | publicBody
  deriving DecidableEq, Repr

/-- čl. 3: "Javni organ je organ koji se finansira iz javnih sredstava ili nad kojim nadzor vrši javni
organ." Neither DEMO body is financed (`financed`), and each is supervised by the other. -/
def supervisionDef (financed : Entity → Bool) : Definition Public Entity :=
  { term := .publicBody, source := demoArt "čl. 3", scope := "u smislu ovog zakona",
    quote := "Javni organ je organ koji se finansira iz javnih sredstava ili nad kojim nadzor vrši javni organ.",
    meaning := fun m e => financed e || m .publicBody (!e) }

def supervision (financed : Entity → Bool) : DefinitionSet Public Entity :=
  { defs := [supervisionDef financed], defined := fun _ => ⟨supervisionDef financed, by simp, rfl⟩ }

theorem supervision_satisfied_iff (financed : Entity → Bool) (m : Public → Entity → Bool) :
    (supervision financed).Satisfied m ↔ m .publicBody = fun e => financed e || m .publicBody (!e) := by
  simp [DefinitionSet.Satisfied, supervision, supervisionDef]

/-- With no body financed, "neither is public" and "both are public" both satisfy the definition. -/
theorem supervision_indeterminate : DefinitionIndeterminate (supervision fun _ => false) :=
  indeterminate_of (m₁ := fun _ _ => false) (m₂ := fun _ _ => true)
    ((supervision_satisfied_iff _ _).2 rfl) ((supervision_satisfied_iff _ _).2 rfl)
    .publicBody true (by decide)

/-- But "neither is public" is the least meaning: the inductive reading picks it, so this circle is no
defect on that reading. -/
theorem supervision_least : LeastMeaning (supervision fun _ => false) (fun _ _ => false) :=
  ⟨(supervision_satisfied_iff _ _).2 rfl, fun _ _ _ _ h => absurd h Bool.false_ne_true⟩

/-- Once a body is financed, the circle closes on it: the meanings are fixed (both public). -/
theorem supervision_financed_determined : (supervision fun e => e).Determined := by
  apply determined_of
  intro m₁ m₂ h₁ h₂ t
  cases t
  rw [supervision_satisfied_iff] at h₁ h₂
  have a₁ := congrFun h₁ true
  have b₁ := congrFun h₁ false
  have a₂ := congrFun h₂ true
  have b₂ := congrFun h₂ false
  simp only [Bool.true_or, Bool.false_or, Bool.not_true, Bool.not_false] at a₁ b₁ a₂ b₂
  funext e
  cases e
  · rw [b₁, b₂, a₁, a₂]
  · rw [a₁, a₂]

/-- Mutual exclusion: "A is a thing with `p` that is not B; B is a thing with `q` that is not A". -/
inductive Pair where
  | a | b
  deriving DecidableEq, Repr

def exclusion : DefinitionSet Pair Unit :=
  { defs := [{ term := .a, source := demoArt "čl. 4", scope := "u smislu ovog zakona",
               quote := "A je ono što nije B.", meaning := fun m x => !m .b x },
             { term := .b, source := demoArt "čl. 4", scope := "u smislu ovog zakona",
               quote := "B je ono što nije A.", meaning := fun m x => !m .a x }],
    defined := by intro t; cases t <;> simp }

theorem exclusion_satisfied_iff (m : Pair → Unit → Bool) :
    exclusion.Satisfied m ↔ m .a () = !m .b () := by
  simp only [DefinitionSet.Satisfied, exclusion, List.forall_mem_cons, List.not_mem_nil,
    false_implies, implies_true, and_true]
  constructor
  · intro ⟨h, _⟩
    exact congrFun h ()
  · intro h
    refine ⟨funext fun _ => h, funext fun _ => ?_⟩
    rw [h]
    cases m .b () <;> rfl

/-- The thing is A and not B, or B and not A: two meanings, and none below both, so the inductive
reading picks none either. -/
theorem exclusion_indeterminate : DefinitionIndeterminate exclusion :=
  indeterminate_of (m₁ := fun t _ => t == .a) (m₂ := fun t _ => t == .b)
    ((exclusion_satisfied_iff _).2 rfl) ((exclusion_satisfied_iff _).2 rfl) .a () (by decide)

theorem exclusion_noLeast : NoLeastMeaning exclusion :=
  noLeastMeaning_of (m₁ := fun t _ => t == .a) (m₂ := fun t _ => t == .b)
    ((exclusion_satisfied_iff _).2 rfl) ((exclusion_satisfied_iff _).2 rfl)
    (fun m hm l₁ l₂ => by
      have e := (exclusion_satisfied_iff m).1 hm
      cases ha : m .a () <;> cases hb : m .b () <;> rw [ha, hb] at e
      · exact absurd e (by decide)
      · exact absurd (l₁ .b () hb) (by decide)
      · exact absurd (l₂ .a () ha) (by decide)
      · exact absurd e (by decide))

end BihLaw.DefinitionsDemo
