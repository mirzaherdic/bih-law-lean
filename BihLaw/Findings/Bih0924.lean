import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0924: restricting a researcher's scientific work for third parties: no restrictions except on four grounds (state framework law on scientific research čl. 4) vs the employer may restrict it or require its consent, also because the other organisation competes with it (Tuzlanski kanton Zakon o naučnoistraživačkom radu čl. 82)

Formalized in MH-887.

Okvirni zakon o osnovama znanstvenoistraživačke djelatnosti i koordinaciji unutarnje i međunarodne znanstvenoistraživačke
suradnje Bosne i Hercegovine (Službeni glasnik BiH 43/09, Croatian edition), čl. 4 (Sloboda znanstvenog rada i
djelovanja): 'Znanstveni rad ne podliježe nikakvim ograničenjima ili formalnim zahtjevima, osim onih koji proizlaze iz
poštovanja standarda i etičnosti u znanstvenoistraživačkom radu, zaštite ljudskih prava, zaštiti osobne i opće sigurnosti
na radu, te zaštiti okoliša.' čl. 21 leaves the cantons 'pitanja koja nisu propisana ovim Zakonom'.

Zakon o naučnoistraživačkom radu (Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25; čl. 82 as
in 14/17), čl. 82: 'Ugovorni odnos zaposlenih u naučnoistraživačkim organizacijama može se o naučnom ili stručnom radu kod
trećih lica ograničiti ili usloviti saglasnošću matične naučnoistraživačke organizacije ako je to predviđeno statutom ili
drugim općim aktom, ako se radi o naučnom ili stručnom radu koji bi negativno uticao na rad matične naučnoistraživačke
organizacije ili ako je riječ o ugovoru s organizacijom koja svojom djelatnošću konkuriše matičnoj naučnoistraživačkoj
organizaciji s kojom zaposleno lice ima ugovor o radu.'

Modelling choices.
* Situation: a contract an employee of a research organisation is about to conclude on work for a third party.
* Conduct: what the home organisation does about it (`Decision`).
* **Whom framework čl. 4 binds.** It names no addressee and excludes every restriction ('nikakvim') but four kinds, one of
  them from safety at work, a matter between employer and worker. It is read as reaching restrictions an employer sets
  under a cantonal law that authorises them. `no_collision_if_only_public` shows that the conflict disappears if only
  restrictions a public authority sets are meant; the finding's explanation gives this as its main doubt.
* A restriction on the contract under which scientific work is done is read as a restriction on that work. Čl. 82 speaks of
  the contract 'o naučnom ili stručnom radu'. For professional ('stručni') work čl. 4 says nothing: it is in the scope of
  the cantonal norm only.
* The first ground, 'poštovanja standarda i etičnosti', is an `OpenTerm`. The theorem takes as its hypothesis that the
  restriction in the witness does not arise from it. The other three grounds are facts of the situation.
* The three cases of čl. 82 are read as alternatives (the last joined by 'ili'). `conflict_if_cumulative` proves the
  conflict also where all three must be met.
* No clause of either act orders the norms. Whether the State may bind the cantons in this field is not decided.
-/

namespace BihLaw.Findings.Bih0924

/-- A contract on work for a third party that a person employed elsewhere is about to conclude. -/
structure Contract where
  /-- The person is employed in a research organisation under the cantonal law ('zaposlenih u naučnoistraživačkim
  organizacijama'). -/
  employedInResearchOrg : Bool
  /-- The work is for a third party ('kod trećih lica'). -/
  forThirdParty : Bool
  /-- The work is scientific ('naučni', 'znanstveni rad'). -/
  scientific : Bool
  /-- The work is professional ('stručni rad'). -/
  professional : Bool
  /-- The statute or another general act of the home organisation provides for the restriction. -/
  providedByStatute : Bool
  /-- The work would affect the home organisation's work negatively. -/
  harmsHome : Bool
  /-- The other party's activity competes with the home organisation. -/
  withCompetitor : Bool
  /-- A restriction here would arise from the protection of human rights. -/
  humanRights : Bool
  /-- A restriction here would arise from the protection of personal and general safety at work. -/
  safetyAtWork : Bool
  /-- A restriction here would arise from the protection of the environment. -/
  environment : Bool
  deriving Repr

/-- What the home organisation does about the contract. -/
inductive Decision where
  /-- It leaves the employee free to conclude it. -/
  | free
  /-- It makes the contract subject to its consent ('usloviti saglasnošću'). -/
  | consentRequired
  /-- It restricts the contract ('ograničiti'), up to refusing it. -/
  | restricted
  deriving Repr, DecidableEq

def frameworkSource : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovama znanstvenoistraživačke djelatnosti i koordinaciji unutarnje i međunarodne znanstvenoistraživačke suradnje Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 43/09",
    article := "čl. 4" }

def cantonSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o naučnoistraživačkom radu",
    gazette := "Službene novine Tuzlanskog kantona 14/17, 8/21, 16/22, 9/23, 3/24, 2/25, 18/25",
    article := "čl. 82" }

/-- Framework čl. 4: the restriction arises from 'poštovanja standarda i etičnosti u znanstvenoistraživačkom radu'. -/
def standardsAndEthics : OpenTerm Contract :=
  { term := "poštovanja standarda i etičnosti u znanstvenoistraživačkom radu"
    source := frameworkSource
    decidedBy := "the research organisation and its ethics body, under court review"
    why := "the law names no standards and gives no criteria; a body might count a conflict of interest under it" }

/-- The four grounds from which framework čl. 4 lets a restriction arise. -/
def Ground (k : Contract) : Prop :=
  standardsAndEthics.Holds k ∨ k.humanRights = true ∨ k.safetyAtWork = true ∨ k.environment = true

/-- Framework čl. 4: 'Znanstveni rad ne podliježe nikakvim ograničenjima ili formalnim zahtjevima, osim onih koji
proizlaze iz …'.

Conditions encoded: the work is scientific. Compliant: no restriction and no consent requirement, unless it arises from
one of the four grounds. -/
def frameworkFreedom : Norm Contract Decision :=
  { source := frameworkSource
    scope := fun k => k.scientific = true
    deontic := .duty fun k d => d = .free ∨ Ground k }

/-- The conditions of čl. 82 before its three cases: an employee of a research organisation, a third party, scientific or
professional work. -/
def Covered (k : Contract) : Prop :=
  k.employedInResearchOrg = true ∧ k.forThirdParty = true ∧ (k.scientific = true ∨ k.professional = true)

/-- Tuzlanski kanton čl. 82: 'Ugovorni odnos zaposlenih … može se … ograničiti ili usloviti saglasnošću matične
naučnoistraživačke organizacije ako … ako … ili ako …'.

Conditions encoded: `Covered`, and one of the three cases (statute or general act, negative effect, competitor). Allowed:
any decision, restricting and requiring consent included. -/
def cantonRestriction : Norm Contract Decision :=
  { source := cantonSource
    scope := fun k => Covered k ∧
      (k.providedByStatute = true ∨ k.harmsHome = true ∨ k.withCompetitor = true)
    deontic := .permission fun _ _ => True }

/-- Witness: a researcher employed by an institute in Tuzla is about to contract with a competing institute to carry out a
scientific study. The home institute refuses only because the other competes with it. The refusal has nothing to do with
human rights, safety at work or the environment. -/
def witness : Contract :=
  { employedInResearchOrg := true, forThirdParty := true, scientific := true, professional := false,
    providedByStatute := false, harmsHome := false, withCompetitor := true,
    humanRights := false, safetyAtWork := false, environment := false }

/-- Without any of the four grounds, a restriction breaks framework čl. 4. -/
theorem restriction_unlawful {k : Contract} (hs : ¬ standardsAndEthics.Holds k) (hr : k.humanRights = false)
    (hw : k.safetyAtWork = false) (he : k.environment = false) :
    ¬ (Decision.restricted = .free ∨ Ground k) := by
  rintro (h | h | h | h | h)
  · cases h
  · exact hs h
  · rw [hr] at h; cases h
  · rw [hw] at h; cases h
  · rw [he] at h; cases h

/-- In the witness both norms govern: the work is scientific (framework čl. 4), and an employee of a research organisation
contracts on it with a competitor (čl. 82, third case). Čl. 82 lets the home institute refuse; framework čl. 4 allows no
restriction that does not arise from its four grounds, and competition is none of them, provided the refusal is not
determined to arise from standards and ethics in research. Different legal orders and no deferring clause: genuine. -/
theorem conflict (h : ¬ standardsAndEthics.Holds witness) :
    GenuineConflict cantonRestriction frameworkFreedom :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, Or.inl rfl⟩, Or.inr (Or.inr rfl)⟩,
      Norm.applies_of_no_exceptions rfl rfl,
      ⟨.restricted, trivial, restriction_unlawful h rfl rfl rfl⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 82 with its three cases read as cumulative conditions. -/
def cantonCumulative : Norm Contract Decision :=
  { cantonRestriction with
    scope := fun k => Covered k ∧
      k.providedByStatute = true ∧ k.harmsHome = true ∧ k.withCompetitor = true }

/-- The witness with all three cases of čl. 82 met. -/
def witnessAll : Contract := { witness with providedByStatute := true, harmsHome := true }

/-- The conflict does not depend on reading the three cases of čl. 82 as alternatives. -/
theorem conflict_if_cumulative (h : ¬ standardsAndEthics.Holds witnessAll) :
    GenuineConflict cantonCumulative frameworkFreedom :=
  ⟨witnessAll,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, Or.inl rfl⟩, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl rfl,
      ⟨.restricted, trivial, restriction_unlawful h rfl rfl rfl⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a restriction that arises from one of the four grounds (a study that breaks research ethics) is allowed by
both. -/
theorem no_collision_on_ground (k : Contract) (hk : Ground k) :
    ¬ Collide cantonRestriction frameworkFreedom k := by
  rintro ⟨_, _, _, _, hd⟩
  exact hd (Or.inr hk)

/-- Control: for work that is only professional, framework čl. 4 does not govern. -/
theorem no_collision_if_not_scientific (k : Contract) (hk : k.scientific = false) :
    ¬ Collide cantonRestriction frameworkFreedom k := by
  rintro ⟨_, hf, _⟩
  have h : k.scientific = true := hf.1
  rw [hk] at h
  cases h

/-- Framework čl. 4 read as binding public authorities only: it says nothing about what an employer decides. -/
def frameworkPublicOnly : Norm Contract Decision :=
  { frameworkFreedom with deontic := .duty fun _ _ => True }

/-- The doubt made explicit: on that narrower reading the employer's decision under čl. 82 collides with nothing. -/
theorem no_collision_if_only_public (k : Contract) : ¬ Collide cantonRestriction frameworkPublicOnly k := by
  rintro ⟨_, _, _, _, hd⟩
  exact hd trivial

end BihLaw.Findings.Bih0924
