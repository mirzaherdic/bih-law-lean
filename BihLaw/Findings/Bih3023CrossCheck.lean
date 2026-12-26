import BihLaw.Defeasible

/-!
# BIH-3023, second formalization (MH-2383): which council appoints and dismisses the judges in Srednjobosanski kanton

Written without sight of the first module, from the claim and the texts in `corpus/`.

Read: Ustav Srednjobosanskog kantona (SBK) čl. 60–68, 84–89; Zakon o Visokom sudskom i tužilačkom vijeću BiH (25/04, …) čl. 1,
17, 88, 91–94; Ustav Federacije BiH čl. IV.C.4, V.4, V.11, VI.7.

**Reading.** The canton names, in full, the Council "Federacije Bosne i Hercegovine" (čl. 66; čl. 87 uses the short name
defined there). The state law abolished that Council on 1. 6. 2004 (čl. 91 st. 1) and gives the powers to the Council of
BiH. 'U skladu sa zakonom' (čl. 66) and 'u skladu sa zakonom Federacije' (čl. 87) say how the Council acts, not that a law
may name another body. Čl. 93 of the state law ends contrary 'zakoni ili zakonske odredbe'; a constitution is not named.

**The reading not taken.** Čl. 91 st. 2 makes the Council of BiH the legal successor of the abolished ones. If the canton's
words are read as naming the successor too, nothing collides (`no_collision_if_successor`). The Federation's own čl. V.11
tač. 2 and VI.7 tač. 3 still name the Council 'Federacije', beside čl. IV.C.4 (4), which names that of BiH.
-/

namespace BihLaw.Findings.Bih3023CrossCheck

inductive Body where
  /-- Visoko sudsko i tužilačko vijeće Federacije Bosne i Hercegovine (22/02), abolished 1. 6. 2004 -/
  | councilFederation
  /-- Visoko sudsko i tužilačko vijeće Bosne i Hercegovine -/
  | councilBiH
  | other
  deriving DecidableEq

inductive Court where
  | municipal
  | cantonal
  | supreme
  | constitutional
  deriving DecidableEq

inductive Act where
  | appoint
  | discipline
  | dismiss
  | otherAct
  deriving DecidableEq

/-- An act on the office of a judge (or president) of a court in the Federation, today (after 1. 6. 2004). -/
structure Situation where
  /-- the court is in Srednjobosanski kanton -/
  sbk : Bool
  court : Court
  act : Act

/-! ## Sources and priority data -/

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .constitution
    act := "Ustav Srednjobosanskog kantona"
    gazette := "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98 – ispravka, 8/98, 10/2000, 8/03, 2/04, 14/04"
    article := article }

def federationSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution
    act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 88/08"
    article := article }

/-- Ustav FBiH čl. V.4: "Ustavi kantona moraju biti u skladu sa ovim ustavom." This says which norm to apply; it does not
reconcile the two (*lex superior*). -/
def overCantonConstitution (src : Source) : Prop :=
  src.jurisdiction = .canton "Srednjobosanski" ∧ src.act = "Ustav Srednjobosanskog kantona"

def councilLawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24"
    article := article }

/-! ## The norms -/

def Handled (a : Act) : Prop := a = .appoint ∨ a = .discipline ∨ a = .dismiss

/-- SBK čl. 66: "Sudije Kantonalnog suda, uključujući i predsjednika Kantonalnog suda, bira, imenuje, provodi disciplinski postupak
i smjenjuje Visoko sudsko i tužilačko vijeće Federacije Bosne i Hercegovine (u daljnjem tekstu: Visoko sudsko i tužilačko
vijeće) u skladu sa zakonom." Čl. 87: "Sudije općinskih sudova, uključujući i predsjednike sudova, bira, imenuje, provodi disciplinski
postupak i smjenjuje Visoko sudsko i tužilačko vijeće u skladu sa zakonom Federacije." -/
def canton : Norm Situation Body :=
  { source := cantonSource "čl. 66; čl. 87"
    scope := fun s => s.sbk = true ∧ (s.court = .cantonal ∨ s.court = .municipal) ∧ Handled s.act
    deontic := .duty fun _ c => c = .councilFederation }

/-- Zakon o VSTV BiH čl. 17: the Council of BiH "(1) imenuje sudije, uključujući predsjednike sudova, … u sve sudove na državnom,
entitetskom, kantonalnom, okružnom, osnovnom i općinskom nivou …, sa izuzetkom ustavnih sudova entitetâ"; "(4) … vodi disciplinske
postupke, utvrđuje disciplinsku odgovornost i izriče disciplinske mjere"; čl. 88 st. 1 tač. e: "razrješenja od strane Vijeća kao
rezultat disciplinskog postupka". 'Vijeće' is the Council the law founds (čl. 1), an organ of Bosnia and Herzegovina. -/
def state : Norm Situation Body :=
  { source := councilLawSource "čl. 17 tač. 1, 4"
    scope := fun s => s.court ≠ .constitutional ∧ Handled s.act
    deontic := .duty fun _ c => c = .councilBiH }

/-- Ustav FBiH čl. IV.C.4 (4): "Visoko sudsko i tužilačko vijeće Bosne i Hercegovine, kao tijelo na državnom nivou, … Nadležnosti …
uključuju imenovanje, vođenje disciplinskog postupka protiv i smjenjivanja sudija, osim sudija Ustavnog suda Federacije". -/
def federation : Norm Situation Body :=
  { source := federationSource "čl. IV.C.4 st. 4"
    scope := fun s => s.court ≠ .constitutional ∧ Handled s.act
    outranks := overCantonConstitution
    deontic := .duty fun _ c => c = .councilBiH }

/-! ## The conflict -/

def witness : Situation := { sbk := true, court := .municipal, act := .appoint }

/-- Witness: a judge of a municipal court in the canton is appointed today. The canton's Constitution gives the appointment to
the Council of the Federation, the state law to the Council of BiH. -/
theorem conflict : GenuineConflict canton state := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, Or.inl rfl⟩, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h, h'⟩
  exact absurd (h.symm.trans h') (by decide)

/-- The same against čl. IV.C.4 (4) of the Constitution of the Federation. -/
theorem conflict_federation : GenuineConflict canton federation := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, Or.inl rfl⟩, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h, h'⟩
  exact absurd (h.symm.trans h') (by decide)

/-- The norm to apply is the Federation's (čl. V.4). -/
theorem federation_superior : PrevailsBy .superior federation canton :=
  ⟨Or.inr (Or.inr ⟨rfl, rfl⟩), id⟩

/-! ## Control: the reading not taken -/

/-- The canton's norm read as naming the abolished Council or its legal successor (state law čl. 91 st. 2: "Vijeće je pravni
sljednik bivših Visokih sudskih i tužilačkih vijeća"). -/
def cantonSuccessor : Norm Situation Body :=
  { canton with deontic := .duty fun _ c => c = .councilFederation ∨ c = .councilBiH }

theorem no_collision_if_successor (s : Situation) :
    ¬ Collide cantonSuccessor state s ∧ ¬ Collide cantonSuccessor federation s :=
  ⟨fun h => h.2.2 .councilBiH ⟨Or.inr rfl, rfl⟩, fun h => h.2.2 .councilBiH ⟨Or.inr rfl, rfl⟩⟩

end BihLaw.Findings.Bih3023CrossCheck
