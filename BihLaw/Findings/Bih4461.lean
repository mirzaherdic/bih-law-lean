import BihLaw.Defeasible

/-!
# BIH-4461: a foreign citizen, living abroad, who is a civilian victim of war, Županija Zapadnohercegovačka

Formalized in MH-3789.

* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine čl. 12 st. 4: 'Strani državljani, koji su tjelesno oštećenje zadobili ili im
  je član porodice poginuo ili nestao kao civilna žrtva rata, ostvaruju prava utvrđena ovim zakonom, ako po istom osnovu ne ostvaruju prava od države čiji su
  državljani ili države na čijem teritoriju imaju prebivalište.' St. 7: 'O ostvarivanju prava iz stava (4) ovog člana, rješava nadležni općinski organ prema
  mjestu posljednjeg prebivališta stranog državljanina u Federaciji.'
* FZ čl. 10 st. 1 a), 18, 22 (the personal allowance from 60 % of damage), 20 (requests until 17. 2. 2024, except for leftover war material), 58 (applied from
  1. 1. 2024), 6 st. 1, 13 st. 1, 14 st. 1 (who has no rights).
* "SZ": Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom of the canton, čl. 132 st. 1: 'Prava utvrđena ovim zakonom,
  ostvaruju i koriste državljani Bosne i Hercegovine sa prebivalištem u Županiji (u daljnjem tekstu: korisnik), ako ovim Zakonom nije drukčije uređeno.'
  Čl. 7 st. 3: 'Stranim državljanima s trajnim nastanjenjem u Županiji osiguravaju se ona prava koja su u odnosu na njih utvrđena ovim i Federalnim Zakonom i
  međunarodnim ugovorima.'

**Who is left out.** Čl. 132 st. 1 does not say 'samo', but it says who the beneficiary ('korisnik') is, and its proviso makes sense only if nobody else is one
unless SZ says so. It is read as keeping the rights to them. An inference: if it only gave rights and kept none from others, nothing would collide
(`no_collision_if_only_a_grant`).

**'Ako ovim Zakonom nije drukčije uređeno.'** SZ has one rule for foreigners: čl. 7 st. 3, for those permanently settled in the canton. It is an `Exception`;
the witness lives abroad. Čl. 7 st. 4 (others, temporarily) gives only 'prava socijalne skrbi'. Čl. 156 st. 2 has the Ministry pay 'korisnicima sa
prebivalištem u inozemstvu': a rule on payment. Even if it did away with the condition of residence, the beneficiary would have to be a citizen of BiH
(`conflict_without_residence`).

**The reading taken**: the rights SZ regulates under the names the federal law uses are the rights of civilian victims both laws mean. For it: SZ čl. 1
regulates 'prava civilnih žrtava rata i članova njihovih obitelji'; the allowances have the same names and grounds (SZ čl. 135, FZ čl. 11 st. 1), the
municipal centre decides on them (SZ čl. 148, FZ čl. 12 st. 6, 38), and each law keeps one person from drawing the same right twice (SZ čl. 8 st. 1, FZ čl. 6
st. 1). FZ čl. 4 lets a canton widen the rights, not narrow them. Against it: SZ čl. 136 to 142 set amounts and a base of their own, and FZ čl. 11 st. 2 says
that its rights 'ostvaruju se po ovom zakonu'; so SZ may speak only of rights the canton gives of its own. No clause excludes that: it is the control
`no_collision_if_only_cantonal_rights`.

**Priority.** Two legal orders and no clause by which one yields ('ovim Zakonom' in SZ is SZ). FZ čl. 56 told the cantons to align their rules within six
months; it says which law was to follow, not that SZ gives way.
-/

namespace BihLaw.Findings.Bih4461

/-- A person who asks for the personal disability allowance. -/
structure Applicant where
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- a citizen of BiH -/
  citizenOfBiH : Bool
  /-- a citizen of another state -/
  citizenElsewhere : Bool
  /-- residence ('prebivalište') in the canton now -/
  residentInCanton : Bool
  /-- a foreigner permanently settled ('s trajnim nastanjenjem') in the canton (SZ čl. 7 st. 3) -/
  settledInCanton : Bool
  /-- the last residence in the Federation was in a municipality of the canton (FZ čl. 12 st. 7) -/
  lastResidenceInCanton : Bool
  /-- has rights on the same ground from the state of citizenship or of residence -/
  rightsFromOtherState : Bool
  /-- a civilian when hurt, by an event of FZ čl. 10 st. 1 a) -/
  civilianHurtByWarEvent : Bool
  /-- hurt by leftover war material after the war (FZ čl. 20 st. 2) -/
  leftoverMaterial : Bool
  /-- established damage of the body, percent -/
  damage : Nat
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
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article := article }

/-- FZ čl. 12 st. 4 and 7 with čl. 10, 18, 20, 22 and 58 (quoted or named above), for the allowance on the ground of one's own damage. Conditions: a request
since 1. 1. 2024 by a foreign citizen with the last residence in the canton, a civilian hurt by a war event with at least 60 % damage, no rights on that
ground from the other states, and a request in the time of čl. 20 unless the cause is leftover material. Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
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

/-- SZ čl. 132 st. 1 (quoted above), for a claim the article reaches (`reach`). Compliant: the right is exercised only by a citizen of BiH with residence in
the canton. Exception: čl. 7 st. 3. -/
def residentCitizensFor (reach : Applicant → Prop) : Norm Applicant Act :=
  { source := cantonal "čl. 132 st. 1"
    scope := reach
    exceptions := [ { source := cantonal "čl. 7 st. 3", holds := fun s => s.citizenOfBiH = false ∧ s.settledInCanton = true } ]
    deontic := .duty fun s a => a = .exercise → s.citizenOfBiH = true ∧ s.residentInCanton = true }

/-- The reading taken: the article reaches the allowances of civilian victims. -/
def residentCitizens : Norm Applicant Act := residentCitizensFor fun _ => True

/-- Hurt by a shell in Posušje in 1993 (70 % damage), a resident there until 1996; now a citizen and resident of another state only, which gives nothing for
it. The request is of 22 January 2024, within the time of čl. 20. -/
def witness : Applicant :=
  { requested := 20240122, citizenOfBiH := false, citizenElsewhere := true, residentInCanton := false, settledInCanton := false,
    lastResidenceInCanton := true, rightsFromOtherState := false, civilianHurtByWarEvent := true, leftoverMaterial := false, damage := 70,
    convictedOfListedCrime := false, servingSentence := false, sameRightElsewhere := false }

theorem foreignersRight_applies : foreignersRight.applies witness :=
  ⟨⟨by decide, rfl, rfl, rfl, rfl, by decide, rfl, Or.inl (by decide)⟩, by
      intro e h
      simp only [foreignersRight, List.mem_cons, List.not_mem_nil, or_false] at h
      rcases h with h | h | h <;> subst h <;> simp [witness]⟩

theorem residentCitizens_applies : residentCitizens.applies witness :=
  ⟨trivial, by
      intro e h
      simp only [residentCitizens, residentCitizensFor, List.mem_cons, List.not_mem_nil, or_false] at h
      subst h; simp [witness]⟩

/-- The federal law gives the witness its rights, decided in the municipality of the last residence, in the canton; the canton's law keeps the rights it
regulates to citizens of BiH resident there. -/
theorem conflict : GenuineConflict foreignersRight residentCitizens :=
  ⟨witness, ⟨foreignersRight_applies, residentCitizens_applies, .exercise, rfl, fun h => Bool.noConfusion (h rfl).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same still arises: hurt by leftover war material after the war, such a person has no time limit for the request. -/
theorem conflict_later_request :
    GenuineConflictAt foreignersRight residentCitizens { witness with requested := 20250512, leftoverMaterial := true } :=
  ⟨⟨⟨⟨by decide, rfl, rfl, rfl, rfl, by decide, rfl, Or.inr rfl⟩, by
      intro e h
      simp only [foreignersRight, List.mem_cons, List.not_mem_nil, or_false] at h
      rcases h with h | h | h <;> subst h <;> simp [witness]⟩,
      ⟨trivial, by
        intro e h
        simp only [residentCitizens, residentCitizensFor, List.mem_cons, List.not_mem_nil, or_false] at h
        subst h; simp [witness]⟩,
      .exercise, rfl, fun h => Bool.noConfusion (h rfl).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- SZ čl. 132 st. 1 without the condition of residence, if čl. 156 st. 2 did away with it. -/
def citizensOnly : Norm Applicant Act :=
  { residentCitizens with deontic := .duty fun s a => a = .exercise → s.citizenOfBiH = true }

theorem conflict_without_residence : GenuineConflict foreignersRight citizensOnly :=
  ⟨witness, ⟨foreignersRight_applies, residentCitizens_applies, .exercise, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if čl. 132 reached only rights the canton gives of its own, this claim would be outside it. -/
theorem no_collision_if_only_cantonal_rights (s : Applicant) :
    ¬ Collide foreignersRight (residentCitizensFor fun _ => False) s :=
  fun ⟨_, hb, _⟩ => hb.1

/-- Čl. 132 st. 1 read as a grant to those it names, which keeps nothing from others. -/
def grantOnly : Norm Applicant Act :=
  { residentCitizens with deontic := .permission fun s a => a = .exercise ∧ s.citizenOfBiH = true ∧ s.residentInCanton = true }

/-- Control: then nothing collides. -/
theorem no_collision_if_only_a_grant (s : Applicant) : ¬ Collide foreignersRight grantOnly s :=
  fun ⟨_, _, h⟩ => h

/-- Control: a foreigner permanently settled in the canton is taken out of čl. 132 st. 1 by čl. 7 st. 3. -/
theorem no_collision_if_settled (s : Applicant) (h : s.settledInCanton = true) : ¬ Collide foreignersRight residentCitizens s :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.mem_cons_self ..) ⟨ha.1.2.1, h⟩

end BihLaw.Findings.Bih4461
