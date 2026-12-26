import BihLaw.Defeasible

/-!
# BIH-3126, second formalization (MH-2390)

Written from the claim and the articles alone. A child born abroad of one parent with the citizenship of Republika Srpska
and one with that of the Federation, who do not agree. RS čl. 8 st. 1 tač. b looks at the parent who applied to an
authority of RS or to a mission; BiH čl. 28 st. 2 tač. b only at the parent who had the child entered at the mission.
-/

namespace BihLaw.Findings.Bih3126CrossCheck

/-- An entity's citizenship; also the conduct: the one entity citizenship the child is registered with. A person has one at
a time: BiH čl. 28 st. 2 gives the citizenship of one entity, čl. 29 and RS čl. 29 st. 3 replace the one by the other. -/
inductive Entity where
  | rs
  | fbih
  deriving Repr, DecidableEq

inductive Office where
  /-- "nadležni organ Republike Srpske" -/
  | rsAuthority
  /-- "diplomatsko-konzularno predstavništvo Bosne i Hercegovine" -/
  | mission
  | fbihAuthority
  deriving Repr, DecidableEq

/-- A parent has the child entered in the register of births: the parent's own citizenship, and where. -/
structure Filing where
  parent : Entity
  office : Office
  deriving Repr, DecidableEq

structure Situation where
  mother : Option Entity
  father : Option Entity
  bornAbroad : Bool
  bornUnderConstitution : Bool
  /-- The child has no citizenship but what these laws give: "ako bi ono inače bilo bez državljanstva". -/
  otherwiseStateless : Bool
  /-- The parents agree on the child's entity citizenship. -/
  agreed : Bool
  /-- The entries the parents obtained, in order of time. -/
  filings : List Filing
  deriving Repr, DecidableEq

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

def bihSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := article }

def DifferentEntities (s : Situation) : Prop :=
  (s.mother = some .rs ∧ s.father = some .fbih) ∨ (s.mother = some .fbih ∧ s.father = some .rs)

/-- What the RS readings share. "djeteta iz člana 6. ovog zakona": čl. 6 names, for a child born abroad with one RS
parent, only the child who would otherwise be stateless (tač. v). The condition is kept here and read as having no foreign
citizenship. If the BiH citizenship of čl. 6 of the state law counts too, no child of these parents meets it; the paragraph,
which speaks expressly of a child born abroad, is not read so (BIH-3114). -/
def RsCase (s : Situation) : Prop :=
  DifferentEntities s ∧ s.bornAbroad = true ∧ s.bornUnderConstitution = true ∧ s.otherwiseStateless = true ∧
    s.agreed = false

/-- An application of the RS parent to an authority RS čl. 8 names. -/
def RsApplication (f : Filing) : Prop := f.parent = .rs ∧ (f.office = .rsAuthority ∨ f.office = .mission)

/-- RS čl. 8 st. 1 tač. b podtač. 2: "ukoliko roditelji nisu saglasni, ako roditelj koji je podnio prijavu nadležnom organu
Republike Srpske, odnosno diplomatsko-konzularnom predstavništvu Bosne i Hercegovine u inostranstvu radi upisa djeteta u
matičnu knjigu ima državljanstvo Republike Srpske". Čl. 41 applies it from the entry into force of the Constitution. -/
def applicant : Norm Situation Entity :=
  { source := rsSource "čl. 8 st. 1 tač. b"
    scope := fun s => RsCase s ∧ ∃ f ∈ s.filings, RsApplication f
    deontic := .duty fun _ c => c = .rs }

/-- The same where "roditelj koji je podnio prijavu" is only the parent who applied first. -/
def firstApplicant : Norm Situation Entity :=
  { applicant with scope := fun s => RsCase s ∧ ∃ f, s.filings.head? = some f ∧ RsApplication f }

/-- BiH čl. 28 st. 2 tač. b podtač. 2, first indent: "ako dogovor nije postignut, dijete će steći: - u slučaju sticanja
porijeklom, državljanstvo entiteta roditelja koji je u diplomatsko-konzularnom predstavništvu Bosne i Hercegovine upisao
dijete u matičnu knjigu rođenih". The child acquires by descent under čl. 6 tač. a (both parents citizens of BiH, čl. 2
st. 1). An entry elsewhere does not count. -/
def mission : Norm Situation Entity :=
  { source := bihSource "čl. 28 st. 2 tač. b"
    scope := fun s => DifferentEntities s ∧ s.bornAbroad = true ∧ s.bornUnderConstitution = true ∧ s.agreed = false ∧
      ∃ f ∈ s.filings, f.office = .mission
    deontic := .duty fun s c => ∃ f ∈ s.filings, f.office = .mission ∧ c = f.parent }

/-- Born abroad without a foreign citizenship, mother of RS, father of the Federation, no agreement. The mother applied
first, to an authority of RS; then the father had the child entered at the mission. -/
def witness : Situation :=
  { mother := some .rs, father := some .fbih, bornAbroad := true, bornUnderConstitution := true
    otherwiseStateless := true, agreed := false, filings := [⟨.rs, .rsAuthority⟩, ⟨.fbih, .mission⟩] }

theorem unsettled : ¬ Settled applicant mission ∧ ¬ Settled mission applicant :=
  unsettled_of_order_ne (by simp [applicant, mission, rsSource, bihSource]) (fun h => h) (fun h => h)

/-- The witness: the mother, a citizen of RS, applied to an authority of RS, so RS čl. 8 gives the citizenship of RS; the
father had the child entered at the mission, so BiH čl. 28 gives that of the Federation. -/
theorem conflict : GenuineConflict applicant mission := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, unsettled⟩
  · simp [applicant, RsCase, DifferentEntities, RsApplication, witness]
  · simp [mission, DifferentEntities, witness]
  · rintro c ⟨h1, h2⟩
    simp [witness] at h1 h2
    rw [h1] at h2; cases h2

/-- Also where only the first applicant counts under RS law. -/
theorem conflict_first : GenuineConflict firstApplicant mission := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩,
    unsettled_of_order_ne (by simp [firstApplicant, applicant, mission, rsSource, bihSource]) (fun h => h) (fun h => h)⟩
  · simp [firstApplicant, RsCase, DifferentEntities, RsApplication, witness]
  · simp [mission, DifferentEntities, witness]
  · rintro c ⟨h1, h2⟩
    simp [firstApplicant, applicant, witness] at h1 h2
    rw [h1] at h2; cases h2

/-- Control: with one entry only, nothing collides. The conflict needs both parents to have acted. -/
theorem no_collision_single (s : Situation) (f : Filing) (h : s.filings = [f]) : ¬ Collide applicant mission s := by
  rintro ⟨⟨⟨_, g, hg, hr⟩, _⟩, ⟨⟨_, _, _, _, k, hk, hm⟩, _⟩, hc⟩
  rw [h, List.mem_singleton] at hg hk
  rw [hg] at hr
  rw [hk] at hm
  exact hc .rs ⟨rfl, f, by rw [h]; exact List.mem_singleton.2 rfl, hm, hr.1.symm⟩

/-! ## After the comparison (MH-2390)

Added once the first module had been read; neither module had this condition. -/

/-- RS čl. 29 st. 3: "U svim slučajevima kad državljanin Republike Srpske stekne državljanstvo Federacije Bosne i
Hercegovine, prestaje mu državljanstvo Republike Srpske." To the letter it also takes a child who became a citizen of RS on
the application of the RS parent and whom the other parent then has entered at the mission. It stands among the rules on a
change of entity citizenship, and may mean only that. -/
def laterAcquisition : Exception Situation :=
  { source := rsSource "čl. 29 st. 3"
    holds := fun s => ∃ before g after, s.filings = before ++ g :: after ∧ g.office = .mission ∧ g.parent = .fbih ∧
      ∃ f ∈ before, RsApplication f }

/-- With čl. 29 st. 3 to the letter the witness above is no conflict: the RS law itself ends the citizenship of RS. -/
theorem witness_not_genuine :
    ¬ GenuineConflictAt { applicant with exceptions := [laterAcquisition] } mission witness :=
  not_genuine_of_defeated (Or.inl ⟨laterAcquisition, List.mem_singleton.2 rfl,
    [⟨.rs, .rsAuthority⟩], ⟨.fbih, .mission⟩, [], rfl, rfl, rfl, ⟨.rs, .rsAuthority⟩, List.mem_singleton.2 rfl, rfl, Or.inl rfl⟩)

/-- If besides only the first applicant counts, nothing collides in any situation. -/
theorem no_collision_first_and_later (s : Situation) :
    ¬ Collide { firstApplicant with exceptions := [laterAcquisition] } mission s := by
  rintro ⟨⟨⟨_, f, hf, hr⟩, he⟩, ⟨⟨_, _, _, _, g, hg, hm⟩, _⟩, hc⟩
  have hne : g.parent ≠ .rs := fun h => hc .rs ⟨rfl, g, hg, hm, h.symm⟩
  have hp : g.parent = .fbih := by
    cases h : g.parent with
    | rs => exact absurd h hne
    | fbih => rfl
  cases hl : s.filings with
  | nil => rw [hl] at hf; cases hf
  | cons x xs =>
    rw [hl] at hf hg
    cases hf
    rcases List.mem_cons.1 hg with h | h
    · rw [h] at hne; exact hne hr.1
    · obtain ⟨a, b, hab⟩ := List.append_of_mem h
      exact he laterAcquisition (List.mem_singleton.2 rfl)
        ⟨f :: a, g, b, by rw [hl, hab]; rfl, hm, hp, f, List.mem_cons_self _ _, hr⟩

/-- The father had the child entered at the mission first; the mother applied to an authority of RS afterwards. -/
def missionFirst : Situation := { witness with filings := [⟨.fbih, .mission⟩, ⟨.rs, .rsAuthority⟩] }

/-- With čl. 29 st. 3 to the letter a conflict is left only where any later application of the RS parent counts. -/
theorem conflict_mission_first : GenuineConflict { applicant with exceptions := [laterAcquisition] } mission := by
  refine ⟨missionFirst, ⟨⟨?_, ?_⟩, Norm.applies_of_no_exceptions rfl ?_, ?_⟩,
    unsettled_of_order_ne (by simp [applicant, mission, rsSource, bihSource]) (fun h => h) (fun h => h)⟩
  · simp [applicant, RsCase, DifferentEntities, RsApplication, missionFirst, witness]
  · intro e he
    rw [List.mem_singleton.1 he]
    rintro ⟨a, g, b, hl, hm, _, f, hf, _⟩
    match a, hl, hf with
    | [], _, hf => cases hf
    | [x], hl, _ =>
      simp [missionFirst, witness] at hl
      rw [← hl.2.1] at hm; cases hm
    | x :: y :: a, hl, _ => simp [missionFirst, witness] at hl
  · simp [mission, DifferentEntities, missionFirst, witness]
  · rintro c ⟨h1, h2⟩
    simp [applicant, missionFirst, witness, mission] at h1 h2
    rw [h1] at h2; cases h2

end BihLaw.Findings.Bih3126CrossCheck
