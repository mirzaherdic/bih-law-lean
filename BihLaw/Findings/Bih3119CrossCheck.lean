import BihLaw.Defeasible

/-!
# BIH-3119: second, independent formalization (MH-2388)

A foreigner married to a citizen of the Federation, both living in Republika Srpska: Zakon o državljanstvu BiH čl. 10 opens
facilitated naturalisation to the spouse of any citizen of BiH; Zakon o državljanstvu Republike Srpske čl. 12 st. 1 only to
the spouse of a citizen of Republika Srpska.

Written from the claim and the articles in `corpus/` only, before the first module was opened. The situation type and the
conditions both laws share are also used by the second formalizations of BIH-3120 and BIH-3121.
-/

namespace BihLaw.Findings.Bih3119CrossCheck

/-- The citizenship of the applicant's spouse. Every citizen of an entity is a citizen of BiH (state law čl. 2 st. 1). -/
inductive Citizenship where
  | rs
  | federation
  | foreign
  deriving DecidableEq, Repr

/-- "Emigranti koji su se vratili" and "prva i druga generacija potomaka … koje su se vratile" (state law čl. 13 st. 1, RS law
čl. 13 st. 1). RS law čl. 14: an emigrant is one who moved away "iz Republike Srpske ili sa prostora bivše Bosne i Hercegovine
sa namjerom da se stalno nastani u inostranstvu"; the state law has no definition. The return is to Republika Srpska, so also
to BiH. -/
inductive Returnee where
  | emigrant
  | descendant
  | no
  deriving DecidableEq, Repr

/-- The spouse, and the marriage at the time of the request. -/
structure Spouse where
  citizenship : Citizenship
  returnee : Returnee
  /-- Full years of marriage before the request. -/
  years : Nat
  /-- "Još uvijek traje" at the request. -/
  lasting : Bool
  deriving DecidableEq, Repr

/-- A request for citizenship by naturalisation. -/
structure Situation where
  /-- The applicant is a foreigner ("stranac", "strani državljanin"). -/
  foreigner : Bool
  /-- The body of Republika Srpska decides: the entities' bodies decide under čl. 9, 10 and 13 of the state law (its čl. 31
  st. 2), and a foreigner living in Republika Srpska applies there (RS law čl. 31 st. 1 and 3). -/
  rsDecides : Bool
  age : Nat
  /-- Legal capacity by emancipation at 16 (RS law čl. 11 st. 1 tač. a). -/
  emancipated : Bool
  /-- Full years of approved permanent residence before the request, in BiH; `none` without that status. -/
  permanentBih : Option Nat
  /-- The same on the territory of Republika Srpska. -/
  permanentRs : Option Nat
  /-- The same on the territory of the Federation. -/
  permanentFederation : Option Nat
  knowsLanguage : Bool
  /-- An expulsion or removal was ever ordered (RS law čl. 11 st. 1 tač. g). -/
  expulsionOrdered : Bool
  /-- … and is still in force (state law čl. 9 st. 1 tač. d). -/
  expulsionInForce : Bool
  /-- Sentenced to more than three years for an intentional offence in the last eight years. -/
  sentenced : Bool
  criminalProceedings : Bool
  /-- The former citizenship ends before the new one is acquired. -/
  formerEnds : Bool
  /-- A bilateral agreement on dual citizenship covers the applicant's State (e.g. Sweden, čl. 2 of the agreement). -/
  dualAgreement : Bool
  /-- The applicant's State does not permit the renunciation. -/
  renunciationNotPermitted : Bool
  incomeSecured : Bool
  taxesPaid : Bool
  statementSigned : Bool
  guarantee : Bool
  returnee : Returnee
  /-- The former citizenship of the SFRY or the Kingdom was unjustly taken away (RS law čl. 40). -/
  unjustlyDeprived : Bool
  spouse : Option Spouse
  /-- Another ground of the RS law is met: descent, birth, adoption (čl. 6 to 10), a naturalised parent (čl. 15), a stateless
  person or refugee (čl. 16), special interest (čl. 17), acquiring again (čl. 28), čl. 38 and 39, an international agreement. -/
  otherRsGround : Bool
  deriving DecidableEq, Repr

/-- What the body does with the request. -/
inductive Decision where
  | grant
  | refuse
  deriving DecidableEq, Repr

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

/-! ## Open terms -/

/-- State law čl. 9 st. 1 tač. h and čl. 10 tač. d. -/
def noThreat : OpenTerm Situation where
  term := "da ne predstavlja prijetnju po sigurnost Bosne i Hercegovine"
  source := stateSource "čl. 10 tač. d"
  decidedBy := "the entity body that decides on the request, on the evidence of the security agency and the Service for Foreigners' Affairs"
  why := "whether a person is a threat to security is an assessment"

/-- RS law čl. 11 st. 1 tač. ž and čl. 12 st. 1 tač. g. -/
def noThreatRs : OpenTerm Situation where
  term := "da ne predstavlja prijetnje po bezbjednost Bosne i Hercegovine i Republike Srpske"
  source := rsSource "čl. 12 st. 1 tač. g"
  decidedBy := "Ministarstvo uprave i lokalne samouprave Republike Srpske"
  why := "whether a person is a threat to security is an assessment"

/-- State law čl. 9 st. 2: naturalisation is refused although the conditions are met. -/
def refusalGround : OpenTerm Situation where
  term := "ako postoje osnovani razlozi za sumnju da bi se odobravanjem naturalizacije tom licu bila ugrožena sigurnost Bosne i Hercegovine i javni red i mir, ili ako naturalizacija nije u skladu sa interesima Bosne i Hercegovine iz nekog drugog razloga"
  source := stateSource "čl. 9 st. 2"
  decidedBy := "the entity body that decides on the request"
  why := "grounded suspicion and the interests of BiH are assessed on all the applicant's circumstances"

/-- RS law čl. 11 st. 2, the same with the interests of Republika Srpska. -/
def refusalGroundRs : OpenTerm Situation where
  term := "ako postoje osnovani razlozi za sumnju da bi se sticanjem državljanstva po tom zahtjevu ugrozila bezbjednost Bosne i Hercegovine i Republike Srpske i javni red i mir ili ako sticanje državljanstva prirođenjem nije u skladu sa interesima Bosne i Hercegovine i Republike Srpske"
  source := rsSource "čl. 11 st. 2"
  decidedBy := "Ministarstvo uprave i lokalne samouprave Republike Srpske"
  why := "grounded suspicion and public interests are assessed in the procedure"

/-- State law čl. 9 st. 1 tač. f, čl. 10 tač. b; in the same words RS law čl. 11 st. 1 tač. đ, čl. 12 st. 1 tač. b. -/
def unreasonable : OpenTerm Situation where
  term := "ne može se razumno zahtijevati"
  source := stateSource "čl. 10 tač. b"
  decidedBy := "the entity body that decides on the request; Ministarstvo civilnih poslova for the release from the guarantee"
  why := "what can reasonably be required depends on an assessment of the circumstances"

/-! ## Conditions -/

/-- The former citizenship is given up, or need not be: "osim ako … bilateralnim sporazumom"; "ne zahtijeva ako to nije
dopušteno ili se ne može razumno zahtijevati". Both laws say the same. The state law refers to the agreement "iz člana 14.",
which the consolidated text has in čl. 16. -/
def FormerSettled (s : Situation) : Prop :=
  s.formerEnds = true ∨ s.dualAgreement = true ∨ s.renunciationNotPermitted = true ∨ unreasonable.Holds s

/-- "Da je brak trajao najmanje pet godina prije podnošenja zahtjeva i da još uvijek traje" (both laws, tač. a). -/
def FiveYears (m : Spouse) : Prop := 5 ≤ m.years ∧ m.lasting = true

/-- RS rulebook on evidence for naturalisation, čl. 11 st. 1 and 2: no guarantee where a dual citizenship agreement covers the
applicant, or renunciation is not permitted or cannot reasonably be required; nor where čl. 40 asks for none. -/
def GuaranteeNotNeeded (s : Situation) : Prop :=
  s.dualAgreement = true ∨ s.renunciationNotPermitted = true ∨ unreasonable.Holds s ∨ s.unjustlyDeprived = true

/-- RS law čl. 11 st. 1, all of tač. a to k, and no refusal under st. 2. Tač. đ falls away for the emigrants of čl. 40. -/
def RsOrdinary (s : Situation) : Prop :=
  (18 ≤ s.age ∨ (16 ≤ s.age ∧ s.emancipated = true)) ∧ (∃ y, s.permanentRs = some y ∧ 3 ≤ y) ∧
    s.knowsLanguage = true ∧ s.expulsionOrdered = false ∧ s.sentenced = false ∧
    (FormerSettled s ∨ (s.returnee ≠ .no ∧ s.unjustlyDeprived = true)) ∧
    s.criminalProceedings = false ∧ noThreatRs.Holds s ∧ s.incomeSecured = true ∧ s.taxesPaid = true ∧
    s.statementSigned = true ∧ (s.guarantee = true ∨ GuaranteeNotNeeded s) ∧ ¬ refusalGroundRs.Holds s

/-- RS law čl. 12 st. 1: "Bračni supružnik državljanina Republike Srpske koji je strani državljanin može steći državljanstvo
Republike Srpske pod sljedećim uslovima: a) … brak trajao najmanje pet godina …, b) da mu prestane ranije državljanstvo …,
v) da ima odobren stalni boravak na teritoriji Republike Srpske i g) da ne predstavlja prijetnje …" -/
def RsSpouse (s : Situation) : Prop :=
  (∃ m, s.spouse = some m ∧ m.citizenship = .rs ∧ FiveYears m) ∧ FormerSettled s ∧ s.permanentRs ≠ none ∧
    noThreatRs.Holds s

/-- Every way to the citizenship of Republika Srpska. Čl. 13 opens none beside čl. 11: it repeats its conditions. -/
def RsGround (s : Situation) : Prop := RsOrdinary s ∨ RsSpouse s ∨ s.otherRsGround = true

/-- A provision of the RS law as a limit on its body: it may grant only on a ground of the law. Čl. 5 lists the ways of
acquiring, and čl. 26 tač. v lets a citizenship be taken away "ako … nisu ispunjeni uslovi iz čl. 11, 12, 13, 15, 16. i 28",
so the conditions bind and are no mere examples. `who` are the persons the provision is about. Čl. 33 st. 2 sends a decision
contrary to the state law back to the RS body; it is no clause by which the law gives way, and it reaches only acquisitions,
not refusals. -/
def rsLimit (article : String) (who : Situation → Prop) : Norm Situation Decision :=
  { source := rsSource article
    scope := fun s => s.foreigner = true ∧ s.rsDecides = true ∧ who s
    deontic := .duty fun s c => c = .grant → RsGround s }

/-! ## The two norms -/

/-- RS law čl. 12 st. 1, for a married foreigner: facilitated naturalisation only beside a citizen of Republika Srpska. -/
def rsSpouseOnly : Norm Situation Decision := rsLimit "čl. 12 st. 1" fun s => s.spouse ≠ none

/-- State law čl. 10: "Bračni drug državljanina Bosne i Hercegovine - stranac, može steći državljanstvo BiH pod slijedećim
uslovima: a) da je brak trajao najmanje pet godina prije podnošenja zahtjeva i da još uvijek traje u momentu podnošenja
zahtjeva; b) da se odrekne ili na neki drugi način izgubi svoje ranije državljanstvo …; c) da ima odobren stalni boravak na
teritoriji Bosne i Hercegovine; d) da ne predstavlja prijetnju po sigurnost Bosne i Hercegovine."

The spouse is a citizen of BiH, of either entity (čl. 2 st. 1). The bodies of the entities decide (čl. 31 st. 2), and "Zakoni o
državljanstvu koje donose entiteti moraju biti u skladu sa … ovim zakonom" (čl. 1 st. 2). Čl. 9 st. 2 is read as reaching this
naturalisation too, the reading that narrows the permission. -/
def stateSpouse : Norm Situation Decision :=
  { source := stateSource "čl. 10"
    scope := fun s =>
      s.foreigner = true ∧ (∃ m, s.spouse = some m ∧ m.citizenship ≠ .foreign ∧ FiveYears m) ∧ FormerSettled s ∧
        s.permanentBih ≠ none ∧ noThreat.Holds s ∧ ¬ refusalGround.Holds s
    deontic := .permission fun _ c => c = .grant }

/-- A Swedish citizen aged 35, permanently resident in Republika Srpska for one year, married for six years to a citizen of
the Federation who lives there too. The agreement with Sweden lets the applicant keep the Swedish citizenship. -/
def witness : Situation :=
  { foreigner := true, rsDecides := true, age := 35, emancipated := false
    permanentBih := some 1, permanentRs := some 1, permanentFederation := none
    knowsLanguage := true, expulsionOrdered := false, expulsionInForce := false, sentenced := false
    criminalProceedings := false, formerEnds := false, dualAgreement := true, renunciationNotPermitted := false
    incomeSecured := true, taxesPaid := true, statementSigned := true, guarantee := false
    returnee := .no, unjustlyDeprived := false
    spouse := some { citizenship := .federation, returnee := .no, years := 6, lasting := true }
    otherRsGround := false }

theorem witness_no_rs_ground : ¬ RsGround witness := by
  rintro (h | h | h)
  · obtain ⟨y, hy, h3⟩ := h.2.1
    simp [witness] at hy
    omega
  · obtain ⟨m, hm, hc, _⟩ := h.1
    simp [witness] at hm
    subst hm
    cases hc
  · cases h

/-- **BIH-3119.** The applicant meets every condition of the state law, if the body finds no threat and no ground of refusal;
the RS law gives its body no ground to grant, only because the spouse holds the citizenship of the other entity. -/
theorem conflict (hthreat : noThreat.Holds witness) (hrefusal : ¬ refusalGround.Holds witness) :
    GenuineConflict stateSpouse rsSpouseOnly := by
  refine ⟨witness, ⟨?_, ?_, .grant, rfl, fun h => witness_no_rs_ground (h rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl
      ⟨rfl, ⟨_, rfl, by decide, by decide, rfl⟩, Or.inr (Or.inl rfl), by decide, hthreat, hrefusal⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩

/-! ## Controls -/

/-- The same applicant with a spouse who is a citizen of Republika Srpska has a ground there: only the spouse's entity
citizenship matters. -/
theorem ground_if_spouse_rs (s : Situation)
    (hs : s = { witness with spouse := some { citizenship := .rs, returnee := .no, years := 6, lasting := true } })
    (h : noThreatRs.Holds s) : RsGround s := by
  subst hs
  exact Or.inr (Or.inl ⟨⟨_, rfl, rfl, by decide, rfl⟩, Or.inr (Or.inl rfl), by decide, h⟩)

/-- The law of the Federation (Zakon o državljanstvu Federacije Bosne i Hercegovine čl. 9 tač. c) asks its spouses for "stalni
boravak na teritoriji Federacije" at the time of the request. -/
def FederationSpouse (s : Situation) : Prop :=
  (∃ m, s.spouse = some m ∧ m.citizenship = .federation ∧ FiveYears m) ∧ FormerSettled s ∧
    s.permanentBih ≠ none ∧ s.permanentFederation ≠ none

/-- So the applicant cannot turn to the Federation instead: neither entity's law opens what the state law gives. -/
theorem federation_closed : ¬ FederationSpouse witness := fun h => h.2.2.2 rfl

/-- Where the Federation's body decides, the RS law says nothing and nothing collides. -/
theorem no_collision_if_federation_decides (s : Situation) (h : s.rsDecides = false) :
    ¬ Collide stateSpouse rsSpouseOnly s := by
  intro hc
  have h1 : s.rsDecides = true := hc.2.1.1.2.1
  rw [h] at h1
  cases h1

end BihLaw.Findings.Bih3119CrossCheck
