import BihLaw.Defeasible

/-!
# BIH-2341, cross-check (MH-2161)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

The state law opens facilitated naturalisation to the foreign spouse of any citizen of Bosnia and Herzegovina (čl. 10); the
Federation's law only to the spouse of a citizen of the Federation (čl. 9). The same body applies both in one ruling: the
competent authority of the entity decides under the state's čl. 10 (state law čl. 31 st. 2), in the Federation the Federal
Ministry of the Interior (FBiH law čl. 29 st. 2, čl. 33 tač. c).
-/

namespace BihLaw.Findings.Bih2341CrossCheck

/-- The citizenship of the applicant's husband or wife. -/
inductive SpouseCitizenship where
  | federation
  | republikaSrpska
  /-- A citizen of BiH resident in Brčko without a declared entity citizenship (state law čl. 30 st. 2). -/
  | biHUndeclared
  | foreign
  deriving DecidableEq

/-- A foreigner who asks the Federal Ministry of the Interior for citizenship. -/
structure Applicant where
  foreigner : Bool
  applied : Bool
  /-- The marriage still lasts at the request. -/
  married : Bool
  /-- Full years the marriage lasted before the request. -/
  marriageYears : Nat
  spouse : SpouseCitizenship
  /-- The former citizenship is given up or lost before the new one is acquired. -/
  formerCitizenshipEnds : Bool
  /-- A bilateral agreement provides otherwise, or giving it up is not allowed or cannot reasonably be asked. -/
  renunciationNotRequired : Bool
  /-- 'odobren stalni boravak na teritoriji Bosne i Hercegovine' -/
  permanentResidence : Bool
  /-- That residence is in the Federation at the request. -/
  residenceInFederation : Bool
  /-- Full years of it before the request. -/
  permanentResidenceYears : Nat
  /-- The security check (FBiH rulebook čl. 25 st. 2) shows a threat. -/
  securityThreat : Bool
  /-- The conditions of FBiH čl. 8 not named above are met: tač. a, c, d, e, g, i, j, k, l, and no ground of st. 2. -/
  otherConditionsOfArticle8 : Bool
  /-- Another ground of the Federation's law is met: čl. 5 to 7 (descent, birth, adoption), 10 (child), 11 (stateless
  person, refugee), 12 (emigrants from the Federation, descendants and spouses), 13 (former citizen of the Federation), 14
  (Council of Ministers), 15 (treaty), 26 to 28 (change or choice of entity citizenship, for citizens of BiH), 47 (citizens
  of BiH or of the SFRJ settled by 2000). -/
  otherFederationGround : Bool

/-- What the ruling gives. -/
structure Ruling where
  citizenshipBiH : Bool
  citizenshipFederation : Bool
  deriving DecidableEq

/-- The conditions the two articles share, tač. a to d: a marriage of 'najmanje pet godina prije podnošenja zahtjeva' that
still lasts; the end of the former citizenship unless excused; approved permanent residence in BiH; no threat to security. -/
def spouseConditions (s : Applicant) : Prop :=
  s.married = true ∧ 5 ≤ s.marriageYears ∧
    (s.formerCitizenshipEnds = true ∨ s.renunciationNotRequired = true) ∧
    s.permanentResidence = true ∧ s.securityThreat = false

/-- FBiH čl. 9: 'Stranac - bračni partner državljanina Federacije može steći državljanstvo Federacije pod sljedećim
uvjetima: …', tač. c with 'u momentu podnošenja zahtjeva ima stalni boravak na teritoriji Federacije'. -/
def federationSpouse (s : Applicant) : Prop :=
  spouseConditions s ∧ s.spouse = .federation ∧ s.residenceInFederation = true

/-- FBiH čl. 8: ordinary naturalisation, open to every foreigner; tač. b: 'odobren stalni boravak na teritoriji Bosne i
Hercegovine najmanje tri godine prije podnošenja zahtjeva, s tim da u momentu podnošenja zahtjeva ima stalni boravak na
teritoriji Federacije'. -/
def ordinaryNaturalisation (s : Applicant) : Prop :=
  s.permanentResidence = true ∧ 3 ≤ s.permanentResidenceYears ∧ s.residenceInFederation = true ∧
    (s.formerCitizenshipEnds = true ∨ s.renunciationNotRequired = true) ∧ s.securityThreat = false ∧
    s.otherConditionsOfArticle8 = true

/-- The Federation's law: a foreigner acquires citizenship only on a ground it lists (čl. 4: 'Državljanstvo Federacije stiče
se: …') and 'pod sljedećim uvjetima' (čl. 9), 'ako ispunjava sljedeće uvjete' (čl. 8). Where none is met, the ruling may not
give citizenship of the Federation. The ban is read from the closed list; no article says it in so many words. The rulebook
(čl. 25 st. 1 tač. d) asks for proof that the spouse is a citizen of BiH 'i Federacije'. -/
def federationOnlyOnItsGrounds : Norm Applicant Ruling where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 34/16"
      article := "čl. 9, čl. 8 st. 1 tač. b" }
  scope s := s.foreigner = true ∧ s.applied = true ∧ ¬ federationSpouse s ∧ ¬ ordinaryNaturalisation s ∧
    s.otherFederationGround = false
  deontic := .duty fun _ c => c.citizenshipFederation = false

/-- State law čl. 10: 'Bračni drug državljanina Bosne i Hercegovine - stranac, može steći državljanstvo BiH pod slijedećim
uslovima: …', tač. c 'da ima odobren stalni boravak na teritoriji Bosne i Hercegovine', for no length of time. Citizens of
both entities are citizens of BiH (čl. 2 st. 1), with the same rights 'bez obzira na njihovo entitetsko državljanstvo'
(čl. 3). `residenceInFederation` marks the cases that come before the Federation's authority.

The ruling allowed gives both citizenships: the authority of the entity decides (čl. 31 st. 2), citizenship of BiH goes with
that of an entity (čl. 27; a naturalised person chooses the entity only when resident in Brčko, čl. 30 st. 3), and the
Federation can give only its own. Republika Srpska offers no way round: its law (čl. 12 st. 1 tač. v) asks for permanent
residence in Republika Srpska. -/
def stateSpouse : Norm Applicant Ruling where
  source :=
    { jurisdiction := .state
      rank := .law
      act := "Zakon o državljanstvu Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
      article := "čl. 10" }
  scope s := s.foreigner = true ∧ s.applied = true ∧ spouseConditions s ∧ s.spouse ≠ .foreign ∧
    s.residenceInFederation = true
  deontic := .permission fun _ c => c.citizenshipBiH = true ∧ c.citizenshipFederation = true

/-- A foreigner married for six years to a citizen of Republika Srpska. Both live in Sarajevo, where the foreigner has had
permanent residence for one year. The former citizenship ends before the new one begins. -/
def witness : Applicant where
  foreigner := true
  applied := true
  married := true
  marriageYears := 6
  spouse := .republikaSrpska
  formerCitizenshipEnds := true
  renunciationNotRequired := false
  permanentResidence := true
  residenceInFederation := true
  permanentResidenceYears := 1
  securityThreat := false
  otherConditionsOfArticle8 := true
  otherFederationGround := false

theorem state_applies : stateSpouse.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [stateSpouse, spouseConditions, witness])

theorem federation_applies : federationOnlyOnItsGrounds.applies witness :=
  Norm.applies_of_no_exceptions rfl
    (by simp [federationOnlyOnItsGrounds, federationSpouse, ordinaryNaturalisation, witness])

/-- **The conflict.** The witness meets every condition of the state's čl. 10, so the ruling that gives citizenship is
allowed. The spouse is not a citizen of the Federation (čl. 9), and one year of permanent residence is short of the three of
čl. 8 st. 1 tač. b: the Federation's law forbids the same ruling. Two legal orders and no clause by which one yields: nothing
settles it. That the spouse could change to citizenship of the Federation (FBiH čl. 27) is another situation. -/
theorem conflict : GenuineConflict stateSpouse federationOnlyOnItsGrounds :=
  ⟨witness, ⟨state_applies, federation_applies, ⟨true, true⟩, ⟨rfl, rfl⟩, by simp⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for the spouse of a citizen of the Federation the two laws agree. -/
theorem no_collision_if_federation_spouse (s : Applicant) (h : s.spouse = .federation) :
    ¬ Collide stateSpouse federationOnlyOnItsGrounds s := by
  rintro ⟨⟨⟨_, _, hc, _, hr⟩, _⟩, ⟨⟨_, _, hn, _⟩, _⟩, _⟩
  exact hn ⟨hc, h, hr⟩

/-- The reading not taken: the authority in the Federation could give citizenship of BiH without that of the Federation. -/
def stateSpouseBiHOnly : Norm Applicant Ruling :=
  { stateSpouse with
    deontic := .permission fun _ c => c.citizenshipBiH = true ∧ c.citizenshipFederation = false }

/-- Control: on that reading nothing collides, so the finding rests on the two citizenships being given together. -/
theorem no_conflict_if_separate :
    ¬ GenuineConflict stateSpouseBiHOnly federationOnlyOnItsGrounds := by
  rintro ⟨s, ⟨_, _, c, ha, hn⟩, _⟩
  exact hn ha.2

end BihLaw.Findings.Bih2341CrossCheck
