import BihLaw.Defeasible

/-!
# BIH-2340, cross-check (MH-2161)

Second, independent formalization, written from the claim and the articles in `corpus/` only.

The state law gives 'emigranti koji su se vratili u Bosnu i Hercegovinu' a right to citizenship without three years of
permanent residence and without giving up the former citizenship (čl. 13 st. 1 tač. a). The Federation's law gives it only
to those who had left the territory of the Federation (čl. 12 st. 1 tač. a, st. 3). Both are applied by the same body in
one ruling: the competent authority of the entity decides under the state's čl. 13 (state law čl. 31 st. 2), in the
Federation the Federal Ministry of the Interior (FBiH law čl. 29 st. 2, čl. 33 tač. c).
-/

namespace BihLaw.Findings.Bih2340CrossCheck

/-- Where the emigrant lived before leaving for abroad: 'teritorija koja sada pripada' an entity (wording of čl. 47). -/
inductive Origin where
  | federation
  | republikaSrpska
  | brcko
  | outsideBiH
  deriving DecidableEq

/-- A foreigner who asks the Federal Ministry of the Interior for citizenship. -/
structure Applicant where
  /-- Not a citizen of Bosnia and Herzegovina ('stranac'). -/
  foreigner : Bool
  applied : Bool
  /-- Left with the intent to settle abroad for good ('s namjerom da se stalno nastani u inozemstvu'). -/
  emigrated : Bool
  leftFrom : Origin
  /-- Came back and lives in the Federation, so has also 'returned to Bosnia and Herzegovina'. -/
  returnedToFederation : Bool
  /-- tač. a -/
  ageYears : Nat
  /-- tač. b: full years of approved permanent residence in BiH before the request. -/
  permanentResidenceYears : Nat
  /-- tač. b, Federation only: permanent residence in the Federation at the request. -/
  permanentResidenceInFederation : Bool
  /-- tač. c -/
  knowsLanguage : Bool
  /-- tač. d: an expulsion or removal measure is in force. -/
  expelled : Bool
  /-- tač. e: sentenced to over three years for an intentional offence in the last eight years. -/
  convicted : Bool
  /-- tač. f: the former citizenship is given up or lost before the new one is acquired. -/
  formerCitizenshipEnds : Bool
  /-- tač. f: a bilateral agreement provides otherwise, or giving it up is not allowed or cannot reasonably be asked. -/
  renunciationNotRequired : Bool
  /-- tač. g -/
  criminalProceedings : Bool
  /-- tač. h: the security check (FBiH rulebook čl. 24 st. 3 tač. c) shows a threat. -/
  securityThreat : Bool
  /-- tač. i -/
  hasIncome : Bool
  /-- tač. j -/
  taxesPaid : Bool
  /-- tač. k -/
  signedDeclaration : Bool
  /-- tač. l: holds the guarantee, or is freed from it (state guarantee rulebook čl. 5 st. 1, returned emigrants). -/
  guaranteeOrFreed : Bool
  /-- Grounds of čl. 9 st. 2 (state) and čl. 8 st. 2 (Federation): security, public order, interests of the country. -/
  refusalGrounds : Bool
  /-- Another ground of the Federation's law is met: čl. 5 to 7 (descent, birth, adoption), 9 (spouse of a citizen of the
  Federation), 10 (child), 11 (stateless person, refugee), 12 st. 1 tač. b and st. 2 (descendant or spouse of an emigrant
  from the Federation), 13 (former citizen of the Federation), 14 (Council of Ministers), 15 (treaty), 26 to 28 (change or
  choice of entity citizenship, for citizens of BiH), 47 (citizens of BiH or of the SFRJ settled by 2000). -/
  otherFederationGround : Bool

/-- What the ruling gives. -/
structure Ruling where
  citizenshipBiH : Bool
  citizenshipFederation : Bool
  deriving DecidableEq

/-- The conditions of naturalisation other than tač. b and f, the same in state čl. 9 st. 1 and FBiH čl. 8 st. 1. -/
def commonConditions (s : Applicant) : Prop :=
  18 ≤ s.ageYears ∧ s.knowsLanguage = true ∧ s.expelled = false ∧ s.convicted = false ∧
    s.criminalProceedings = false ∧ s.securityThreat = false ∧ s.hasIncome = true ∧ s.taxesPaid = true ∧
    s.signedDeclaration = true ∧ s.guaranteeOrFreed = true

/-- FBiH čl. 8 st. 1: every condition, with tač. b ('najmanje tri godine prije podnošenja zahtjeva, s tim da u momentu
podnošenja zahtjeva ima stalni boravak na teritoriji Federacije') and tač. f; and st. 2. -/
def ordinaryNaturalisation (s : Applicant) : Prop :=
  commonConditions s ∧ 3 ≤ s.permanentResidenceYears ∧ s.permanentResidenceInFederation = true ∧
    (s.formerCitizenshipEnds = true ∨ s.renunciationNotRequired = true) ∧ s.refusalGrounds = false

/-- FBiH čl. 12 st. 1 tač. a: 'emigranti koji su se vratili u Federaciju', 'bez ispunjavanja uvjeta iz člana 8. stav (1)
tač. b) i f)'; st. 3: 'pod pojmom emigrant smatra se lice koje se iselilo sa teritorije Federacije s namjerom da se stalno
nastani u inozemstvu'. -/
def federationEmigrant (s : Applicant) : Prop :=
  commonConditions s ∧ s.emigrated = true ∧ s.leftFrom = .federation ∧ s.returnedToFederation = true

/-- The Federation's law: a foreigner acquires citizenship only on a ground it lists (čl. 4: 'Državljanstvo Federacije stiče
se: …') and under that ground's conditions (čl. 8 st. 1: 'ako ispunjava sljedeće uvjete'). Where none is met, the ruling may
not give citizenship of the Federation. The ban is read from the closed list; no article says it in so many words. -/
def federationOnlyOnItsGrounds : Norm Applicant Ruling where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 34/16"
      article := "čl. 12 st. 1 tač. a, čl. 12 st. 3, čl. 8 st. 1 tač. b" }
  scope s := s.foreigner = true ∧ s.applied = true ∧ ¬ ordinaryNaturalisation s ∧ ¬ federationEmigrant s ∧
    s.otherFederationGround = false
  deontic := .duty fun _ c => c.citizenshipFederation = false

/-- State law čl. 13 st. 1 tač. a: 'Slijedeća lica imaju pravo da dobiju državljanstvo BiH na osnovu zahtjeva bez
ispunjavanja uslova iz člana 9. stav (1), tač. b) i f). a) emigranti koji su se vratili u Bosnu i Hercegovinu'. The law does
not define 'emigrant'; the plain meaning is one who emigrated from Bosnia and Herzegovina, from either entity or Brčko. The
other conditions of čl. 9 st. 1 stay. Čl. 9 st. 2 is kept as an exception, in case it reaches čl. 13.

The ruling allowed gives both citizenships: the authority of the entity decides (čl. 31 st. 2), citizenship of BiH goes with
that of an entity (čl. 27; a naturalised person chooses the entity only when resident in Brčko, čl. 30 st. 3), and the
Federation can give only its own. -/
def stateReturnedEmigrant : Norm Applicant Ruling where
  source :=
    { jurisdiction := .state
      rank := .law
      act := "Zakon o državljanstvu Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
      article := "čl. 13 st. 1 tač. a" }
  scope s := s.foreigner = true ∧ s.applied = true ∧ s.emigrated = true ∧ s.leftFrom ≠ .outsideBiH ∧
    s.returnedToFederation = true ∧ commonConditions s
  exceptions := [{
    source :=
      { jurisdiction := .state
        rank := .law
        act := "Zakon o državljanstvu Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
        article := "čl. 9 st. 2" }
    holds := fun s => s.refusalGrounds = true }]
  deontic := .permission fun _ c => c.citizenshipBiH = true ∧ c.citizenshipFederation = true

/-- A foreign citizen of 60 who left Banja Luka for good in the 1970s and lost the Yugoslav citizenship there, came back this
year and lives in Sarajevo. No permanent residence yet, and the foreign citizenship is kept. (Wording changed after the
comparison: as first written, the witness had been released from the former citizenship. Someone whose citizenship of BiH
ended by release has a way of their own in state čl. 14, which may take them out of čl. 13; the first module leaves them out.) -/
def witness : Applicant where
  foreigner := true
  applied := true
  emigrated := true
  leftFrom := .republikaSrpska
  returnedToFederation := true
  ageYears := 60
  permanentResidenceYears := 0
  permanentResidenceInFederation := false
  knowsLanguage := true
  expelled := false
  convicted := false
  formerCitizenshipEnds := false
  renunciationNotRequired := false
  criminalProceedings := false
  securityThreat := false
  hasIncome := true
  taxesPaid := true
  signedDeclaration := true
  guaranteeOrFreed := true
  refusalGrounds := false
  otherFederationGround := false

theorem state_applies : stateReturnedEmigrant.applies witness := by
  refine ⟨by simp [stateReturnedEmigrant, commonConditions, witness], ?_⟩
  intro e he
  rw [List.mem_singleton.mp he]
  simp [witness]

theorem federation_applies : federationOnlyOnItsGrounds.applies witness :=
  Norm.applies_of_no_exceptions rfl
    (by simp [federationOnlyOnItsGrounds, ordinaryNaturalisation, federationEmigrant, witness])

/-- **The conflict.** The witness is an emigrant who returned to Bosnia and Herzegovina, so the state law allows the ruling
that gives citizenship. The witness left from what is now Republika Srpska, so is no 'emigrant' for the Federation's law and
lacks the three years of čl. 8 st. 1 tač. b: that law forbids the same ruling. Two legal orders and no clause by which one
yields: nothing settles it. -/
theorem conflict : GenuineConflict stateReturnedEmigrant federationOnlyOnItsGrounds :=
  ⟨witness, ⟨state_applies, federation_applies, ⟨true, true⟩, ⟨rfl, rfl⟩, by simp⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The state rule read at its full strength: 'imaju pravo da dobiju' binds the authority to give citizenship. -/
def stateRightAsDuty : Norm Applicant Ruling :=
  { stateReturnedEmigrant with
    deontic := .duty fun _ c => c.citizenshipBiH = true ∧ c.citizenshipFederation = true }

/-- Read as a duty, no ruling honours both laws. -/
theorem conflict_as_duty : GenuineConflict stateRightAsDuty federationOnlyOnItsGrounds :=
  ⟨witness, ⟨state_applies, federation_applies, fun c h => by
      have h1 : c.citizenshipFederation = true := h.1.2
      have h2 : c.citizenshipFederation = false := h.2
      rw [h1] at h2; cases h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for an emigrant who left the Federation the two laws agree. The conflict lies in čl. 12 st. 3 alone. -/
theorem no_collision_if_left_federation (s : Applicant) (h : s.leftFrom = .federation) :
    ¬ Collide stateReturnedEmigrant federationOnlyOnItsGrounds s := by
  rintro ⟨⟨⟨_, _, he, _, hr, hc⟩, _⟩, ⟨⟨_, _, _, hn, _⟩, _⟩, _⟩
  exact hn ⟨hc, he, h, hr⟩

/-- The reading not taken: the authority in the Federation could give citizenship of BiH without that of the Federation. -/
def stateReturnedEmigrantBiHOnly : Norm Applicant Ruling :=
  { stateReturnedEmigrant with
    deontic := .permission fun _ c => c.citizenshipBiH = true ∧ c.citizenshipFederation = false }

/-- Control: on that reading nothing collides, so the finding rests on the two citizenships being given together. -/
theorem no_conflict_if_separate :
    ¬ GenuineConflict stateReturnedEmigrantBiHOnly federationOnlyOnItsGrounds := by
  rintro ⟨s, ⟨_, _, c, ha, hn⟩, _⟩
  exact hn ha.2

end BihLaw.Findings.Bih2340CrossCheck
