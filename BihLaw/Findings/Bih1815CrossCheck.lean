import BihLaw.Defeasible

/-!
# BIH-1815, second formalization (MH-1693): who dismisses the judges in Hercegovačko-neretvanski kanton

Written without sight of the first module, from the claim and the texts in `corpus/`.

Read: Ustav Hercegovačko-neretvanskog kantona (HNK) čl. 54–64, 82–86; Ustav Federacije BiH čl. IV.C.4, V.4, V.11, VI.7;
Zakon o Visokom sudskom i tužilačkom vijeću BiH čl. 17, 58, 60, 88.

The Federation text still says 'Visoko sudsko i tužilačko vijeće Federacije'; its čl. IV.C.4 (4) names the Council of
BiH as the body that appoints, disciplines and dismisses the judges in the Federation, except those of its Constitutional
Court. It is one body here (`council`).

**Readings.**
* Čl. 63 st. 1 says 'konsenzusom sudija Vrhovnog suda Federacije, odnosno većinom glasova bošnjačkih i hrvatskih
  poslanika'. 'Odnosno' may mean 'or' or 'that is, as the case may be'; the norm accepts either body, the widest reading.
* The words 'ako ne budu smijenjeni … konsenzusom' also fix who dismisses: the judge stays in service unless dismissed in
  that way. The conduct is the dismissal decision, taken by one body.
* The end of office by selection after the reorganisation of the courts (čl. V.11 tač. 3, VI.7 tač. 4, second
  sentences) is no dismissal and is outside the situations here.
-/

namespace BihLaw.Findings.Bih1815CrossCheck

/-- The level of the court. -/
inductive Court where
  | cantonal
  | municipal
  | other
  deriving DecidableEq

/-- Who takes the decision to dismiss. -/
inductive Decider where
  | supremeCourtJudges
  | cantonalCourtJudges
  | bosniakAndCroatDeputies
  | council
  | other
  deriving DecidableEq

/-- A judge whose dismissal is to be decided. -/
structure Case where
  /-- the court is in Hercegovačko-neretvanski kanton -/
  hnk : Bool
  court : Court
  /-- a reserve judge ('sudije u rezervi', 'rezervne sudije') -/
  reserve : Bool
  ageYears : Nat
  resigned : Bool
  /-- a ground for dismissal set by law is present ('iz razloga propisanih zakonom', 's razlogom', 'u skladu sa zakonom') -/
  legalGround : Bool

/-- The dismissal decision. -/
structure Dismissal where
  by_ : Decider
  consensus : Bool
  majority : Bool

/-! ## Sources and priority data -/

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution
    act := "Ustav Hercegovačko-neretvanskog kantona"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04"
    article := article }

def federationSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Ustav FBiH čl. V.4: "Svaki kanton ima ustav … Ustavi kantona moraju biti u skladu sa ovim ustavom." The
Constitution of the Federation has priority over the canton's. That says which norm to apply; it does not reconcile
the two (*lex superior*). -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "Hercegovačko-neretvanski" ∧ src.act = "Ustav Hercegovačko-neretvanskog kantona"

/-- The canton's Constitution has no clause giving way to the Federation's in this matter, and the two are of
different legal orders: no reconciling rule decides. -/
theorem unsettled {S C : Type} {a b : Norm S C}
    (ha : a.source.jurisdiction = .canton "Hercegovačko-neretvanski") (hb : b.source.jurisdiction = .fbih)
    (hya : ¬ a.yields b.source) (hyb : ¬ b.yields a.source) : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_order_ne (by rw [ha, hb]; decide) hya hyb

/-! ## The canton's Constitution -/

/-- HNK čl. 63 st. 1: "Sudije kantonalnih sudova biće u službi do dobi od 70 godina, ukoliko ne podnesu ostavku, ili ne
budu smijenjeni, iz razloga propisanih zakonom, konsenzusom sudija Vrhovnog suda Federacije, odnosno većinom glasova
bošnjačkih i hrvatskih poslanika u Skupštini Kantona." Conditions: cantonal court of the canton; under 70, not
resigned; a ground set by law. -/
def cantonCantonal : Norm Case Dismissal :=
  { source := cantonSource "čl. 63 st. 1"
    scope := fun s => s.hnk = true ∧ s.court = .cantonal ∧ s.ageYears < 70 ∧ s.resigned = false ∧
      s.legalGround = true
    deontic := .duty fun _ c => (c.by_ = .supremeCourtJudges ∧ c.consensus = true) ∨
      (c.by_ = .bosniakAndCroatDeputies ∧ c.majority = true) }

/-- HNK čl. 83 st. 1: "Općinske sudije biće u službi do dobi od 70 godina života, osim ako ne podnesu ostavku ili ne
budu u skladu sa zakonom smijenjeni konsenzusom sudija suda Kantona." -/
def cantonMunicipal : Norm Case Dismissal :=
  { source := cantonSource "čl. 83 st. 1"
    scope := fun s => s.hnk = true ∧ s.court = .municipal ∧ s.ageYears < 70 ∧ s.resigned = false ∧
      s.legalGround = true
    deontic := .duty fun _ c => c.by_ = .cantonalCourtJudges ∧ c.consensus = true }

/-! ## The Constitution of the Federation -/

/-- Čl. V.11 tač. 2: "Sudije kantonalnih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski
postupak protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom."
Tač. 3: "Sudije kantonalnih sudova, osim sudija u rezervi, imenuju se doživotno, osim ako ne podnesu ostavku, ako se
ne penzionišu ili ne budu s razlogom smijenjeni od strane Visokog sudskog i tužilačkog vijeća u skladu sa zakonom
Federacije."
Conditions: a judge of a cantonal court who has not resigned, with a ground set by law. Reserve judges fall under tač.
2, which does not except them. -/
def federationCantonal : Norm Case Dismissal :=
  { source := federationSource "čl. V.11 tač. 2 i 3"
    scope := fun s => s.court = .cantonal ∧ s.resigned = false ∧ s.legalGround = true
    outranks := overCantonConstitution
    deontic := .duty fun _ c => c.by_ = .council }

/-- Čl. VI.7 tač. 3: "Sudije općinskih sudova, uključujući i predsjednike sudova, odabira, imenuje, provodi disciplinski
postupak protiv i smjenjuje Visoko sudsko i tužilačko vijeće Federacije u skladu sa zakonom."
Tač. 4: "Sudije općinskih sudova, osim rezervnih sudija, imenuju se doživotno, osim ako ne podnesu ostavku, ako se ne
penzionišu ili ne budu smijenjeni od strane Visokog sudskog i tužilačkog vijeća u skladu sa zakonom." -/
def federationMunicipal : Norm Case Dismissal :=
  { source := federationSource "čl. VI.7 tač. 3 i 4"
    scope := fun s => s.court = .municipal ∧ s.resigned = false ∧ s.legalGround = true
    outranks := overCantonConstitution
    deontic := .duty fun _ c => c.by_ = .council }

/-! ## The conflict -/

/-- A judge of 50, not a reserve judge, not resigned, for whose dismissal the law gives a ground. -/
def judgeOf (court : Court) : Case :=
  { hnk := true, court := court, reserve := false, ageYears := 50, resigned := false, legalGround := true }

/-- Witness: such a judge of the canton's cantonal court. Neither body of čl. 63 st. 1 is the Council. -/
theorem conflict : GenuineConflict cantonCantonal federationCantonal := by
  refine ⟨judgeOf .cantonal, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩, unsettled rfl rfl id id⟩
  intro c ⟨h, h'⟩
  rcases h with h | h
  · exact absurd (h.1.symm.trans h') (by decide)
  · exact absurd (h.1.symm.trans h') (by decide)

/-- Witness: such a judge of a municipal court of the canton. -/
theorem conflict_municipal : GenuineConflict cantonMunicipal federationMunicipal := by
  refine ⟨judgeOf .municipal, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩, unsettled rfl rfl id id⟩
  intro c ⟨h, h'⟩
  exact absurd (h.1.symm.trans h') (by decide)

/-- The norm to apply is the Federation's (čl. V.4). -/
theorem federation_superior : PrevailsBy .superior federationCantonal cantonCantonal ∧
    PrevailsBy .superior federationMunicipal cantonMunicipal :=
  ⟨⟨Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩, ⟨Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩⟩

end BihLaw.Findings.Bih1815CrossCheck
