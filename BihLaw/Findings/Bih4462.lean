import BihLaw.Defeasible

/-!
# BIH-4462: a civilian victim of war who is a citizen of Republika Srpska and lives in Županija Zapadnohercegovačka

Formalized in MH-3789.

* "FZ": FBiH Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine čl. 12 st. 1: 'Prava utvrđena ovim zakonom ostvaruju i koriste državljani Bosne
  i Hercegovine, sa prebivalištem na području Federacije.' St. 2: a request after six months of residence in the Federation. Čl. 7 forbids discrimination in
  the procedure. Čl. 10 st. 1 a), 18, 22 (the personal allowance from 60 % of damage), 20 (no time limit where the cause is leftover war material), 38 (the
  body of the residence decides), 58 (applied from 1. 1. 2024), 6 st. 1, 13 st. 1, 14 st. 1 (who has no rights).
* "SZ": Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom of the canton, čl. 132 st. 2: 'Državljani Bosne i Hercegovine koji
  nisi državljani Federacije, ostvaruju prava utvrđena ovim Zakonom, ako po istom osnovu ne ostvaruje prava u drugom entitetu čiji su državljani i ako taj
  entitet, ta prava osigurava i za državljane Federacije Bosne i Hercegovine.' ('nisi' and 'ostvaruje' as printed.)

**The condition that collides** is the second one: the other entity secures the rights for citizens of the Federation too. The first (no such rights drawn
there) fits FZ čl. 6 st. 1.

**Such persons exist.** State Zakon o državljanstvu Bosne i Hercegovine čl. 29: after a move to the other entity the entity citizenship changes 'ako to lice
želi'. And the condition is not met for citizens of Republika Srpska: its law on civilian victims of war (Službeni glasnik Republike Srpske 24/10) čl. 1
st. 2 and 3 gives the rights to its own citizens. That law takes requests only within five years of the injury (čl. 33 st. 1, 35 st. 1; late ones until the
end of 2007, čl. 34), so the witness can have nothing there and FZ čl. 6 st. 1 does not stand in the way.

**Residents too?** St. 2 does not mention residence. It is read as the rule for every citizen of BiH without the citizenship of the Federation, which is what
'ako ovim Zakonom nije drukčije uređeno' in st. 1 makes room for. It could also be read as adding, on reciprocity, those who do *not* live in the canton,
while st. 1 covers all residents whatever their entity citizenship. Then nothing collides (`no_collision_if_only_non_residents`). Against that: st. 2 says
nothing of persons living elsewhere, and where the residence lies outside the canton no centre of the canton is named to decide. No clause decides.

**The reading taken**: the rights SZ regulates under the names the federal law uses are the rights of civilian victims both laws mean. For it: SZ čl. 1
regulates 'prava civilnih žrtava rata i članova njihovih obitelji'; the allowances have the same names and grounds (SZ čl. 135, FZ čl. 11 st. 1), the
municipal centre decides on them (SZ čl. 148, FZ čl. 12 st. 6, 38), and each law keeps one person from drawing the same right twice (SZ čl. 8 st. 1, FZ čl. 6
st. 1). FZ čl. 4 lets a canton widen the rights, not narrow them. Against it: SZ čl. 136 to 142 set amounts and a base of their own, and FZ čl. 11 st. 2 says
that its rights 'ostvaruju se po ovom zakonu'; so SZ may speak only of rights the canton gives of its own. No clause excludes that: it is the control
`no_collision_if_only_cantonal_rights`.

**Priority.** Two legal orders and no clause by which one yields ('ovim Zakonom' in SZ is SZ). FZ čl. 56 told the cantons to align their rules within six
months; it says which law was to follow, not that SZ gives way.
-/

namespace BihLaw.Findings.Bih4462

/-- A person who asks a centre for social work in the canton for the personal disability allowance. -/
structure Applicant where
  /-- day of the request, `YYYYMMDD` -/
  requested : Nat
  /-- a citizen of BiH -/
  citizenOfBiH : Bool
  /-- a citizen of the Federation -/
  citizenOfFederation : Bool
  /-- residence ('prebivalište') in the canton at the request -/
  residentInCanton : Bool
  /-- full months of residence in the Federation immediately before the request -/
  monthsInFederation : Nat
  /-- draws rights on the same ground in the other entity, whose citizen they are -/
  rightsInOtherEntity : Bool
  /-- that entity secures these rights for citizens of the Federation too -/
  entityCoversFederationCitizens : Bool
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

/-- FZ čl. 12 st. 1 and 2 with čl. 10, 11, 18, 20, 22, 38 and 58 (quoted or named above). Conditions: a request since 1. 1. 2024, a citizen of BiH, six months of
residence in the Federation and residence in the canton, a civilian hurt by a war event with at least 60 % damage, and a request in the time of čl. 20 unless
the cause is leftover material. Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
def allowance : Norm Applicant Act :=
  { source := federal "čl. 12 st. 1–2, čl. 11 st. 2"
    enacted := 20230817
    scope := fun s => 20240101 ≤ s.requested ∧ s.citizenOfBiH = true ∧ s.residentInCanton = true ∧ 6 ≤ s.monthsInFederation ∧
      s.civilianHurtByWarEvent = true ∧ 60 ≤ s.damage ∧ (s.requested ≤ 20240217 ∨ s.leftoverMaterial = true)
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ a => a = .exercise }

/-- SZ čl. 132 st. 2 (quoted above), for a claim the article reaches (`reach`). Condition: a citizen of BiH who is not a citizen of the Federation. Compliant:
the right is exercised only without such rights in the other entity and if that entity secures them for citizens of the Federation. -/
def reciprocityFor (reach : Applicant → Prop) : Norm Applicant Act :=
  { source := cantonal "čl. 132 st. 2"
    scope := fun s => s.citizenOfBiH = true ∧ s.citizenOfFederation = false ∧ reach s
    deontic := .duty fun s a => a = .exercise → s.rightsInOtherEntity = false ∧ s.entityCoversFederationCitizens = true }

/-- The reading taken: the article reaches the allowances of civilian victims, and residents of the canton. -/
def reciprocity : Norm Applicant Act := reciprocityFor fun _ => True

/-- A citizen of Republika Srpska who lost a leg to a mine near Mostar in 1999 (80 % damage), never asked for anything there, and has lived in Široki Brijeg for
three years without changing the entity citizenship. The request is of May 2025. -/
def witness : Applicant :=
  { requested := 20250512, citizenOfBiH := true, citizenOfFederation := false, residentInCanton := true, monthsInFederation := 36,
    rightsInOtherEntity := false, entityCoversFederationCitizens := false, civilianHurtByWarEvent := true, leftoverMaterial := true, damage := 80,
    convictedOfListedCrime := false, servingSentence := false, sameRightElsewhere := false }

theorem allowance_applies : allowance.applies witness :=
  ⟨⟨by decide, rfl, rfl, by decide, rfl, by decide, Or.inr rfl⟩, by
      intro e h
      simp only [allowance, List.mem_cons, List.not_mem_nil, or_false] at h
      rcases h with h | h | h <;> subst h <;> simp [witness]⟩

/-- The federal law asks only for citizenship of BiH and residence, which the witness has; the canton lets the right be exercised only if Republika Srpska gives
it to citizens of the Federation, which it does not. -/
theorem conflict : GenuineConflict allowance reciprocity :=
  ⟨witness, ⟨allowance_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial⟩, .exercise, rfl, fun h => Bool.noConfusion (h rfl).2⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: if čl. 132 st. 2 only added persons who do not live in the canton, no resident would fall under it. -/
theorem no_collision_if_only_non_residents (s : Applicant) :
    ¬ Collide allowance (reciprocityFor fun s => s.residentInCanton = false) s :=
  fun ⟨ha, hb, _⟩ => Bool.noConfusion (hb.1.2.2.symm.trans ha.1.2.2.1)

/-- Control: if čl. 132 reached only rights the canton gives of its own, this claim would be outside it. -/
theorem no_collision_if_only_cantonal_rights (s : Applicant) : ¬ Collide allowance (reciprocityFor fun _ => False) s :=
  fun ⟨_, hb, _⟩ => hb.1.2.2

/-- Control: with both conditions of st. 2 met nothing collides. -/
theorem no_collision_with_reciprocity (s : Applicant) (h1 : s.rightsInOtherEntity = false) (h2 : s.entityCoversFederationCitizens = true) :
    ¬ Collide allowance reciprocity s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => ⟨h1, h2⟩

/-- Control: a citizen of the Federation is outside st. 2. -/
theorem no_collision_for_federation_citizens (s : Applicant) (h : s.citizenOfFederation = true) : ¬ Collide allowance reciprocity s :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (h.symm.trans hb.1.2.1)

end BihLaw.Findings.Bih4462
