import BihLaw.Defeasible

/-!
# BIH-3462, cross-check (MH-2510)

A criminal investigation of a judge of a court in Unsko-sanski kanton for an act in office. Written from the
articles and the claim alone, before the first module was opened. After the comparison the
suspicion was made an open term, `conflict_other_act` was split off, and `no_collision_if_immunity_makes_unlawful` added.
-/

namespace BihLaw.Findings.Bih3462CrossCheck

/-- Who the investigation is about. 'Sudija ili tužilac' in the state law are those the Council appoints (Zakon o
VSTV čl. 17: the courts and prosecutor's offices of all levels but the entities' constitutional courts); 'sudac suda
u Kantonu' are the judges of the cantonal and of the municipal courts there (Constitution of the canton čl. V.C.9,
V.C.13, VI.14, VI.16). -/
inductive Person where
  | municipalJudgeInCanton
  | cantonalJudgeInCanton
  | judgeElsewhere
  | prosecutor
  | other
  deriving DecidableEq

def Person.JudgeInCanton (p : Person) : Prop := p = .municipalJudgeInCanton ∨ p = .cantonalJudgeInCanton

/-- What the investigation is about. -/
inductive Act where
  /-- 'mišljenja koja daje ili … odluke koje donese u okviru svojih službenih dužnosti' -/
  | opinionOrDecisionInOffice
  /-- another act done while performing the judge's function -/
  | otherActInOffice
  | private_
  deriving DecidableEq

def Act.InOffice (a : Act) : Prop := a = .opinionOrDecisionInOffice ∨ a = .otherActInOffice

structure Case where
  person : Person
  act : Act

/-- The prosecutor's step. -/
inductive Step where
  | investigate
  | indict
  | none
  deriving DecidableEq

def kzp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03, 56/03, 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

/-- The condition of the procedure law for an investigation, the immunity left aside ('istragu … koja se o nekoj stvari
u skladu sa zakonom vodi'; KZP FBiH čl. 231 st. 1, 'ako postoji osnovana sumnja da je izvršeno krivično djelo'). -/
def suspicion : OpenTerm Case where
  term := "osnovana sumnja da je izvršeno krivično djelo"
  source := kzp "čl. 231 st. 1"
  decidedBy := "the prosecutor who orders the investigation"
  why := "whether the evidence gathered points to an offence is weighed in each case"

def vstv : String := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
def ustavUsk : String := "Ustav Unsko-sanskog kantona"

/-- Zakon o VSTV čl. 87 st. 2: "Posjedovanje imuniteta neće spriječiti ili odgoditi istragu u krivičnom ili građanskom
postupku koja se o nekoj stvari u skladu sa zakonom vodi protiv sudije ili tužioca." Conditions: a judge or prosecutor;
an investigation run by the law. It holds whatever the act is, also for the opinions and decisions st. 1 protects,
and allows the investigation only, not the indictment. -/
def investigationMayRun : Norm Case Step where
  source := ⟨.state, .law, vstv, "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", "čl. 87 st. 2"⟩
  scope s := s.person ≠ .other ∧ suspicion.Holds s
  deontic := .permission fun _ c => c = .investigate

/-- Constitution of the canton čl. V.C.8 st. 1: "Sudac suda u Kantonu ne može biti krivično gonjen ni odgovoran u
građanskom postupku za bilo koju radnju učinjenu u obavljanju sudačke funkcije." Conditions: a judge of a court in the
canton; any act in the performance of the function. `gonjenje` is the reading of 'krivično gonjen'. -/
def noProsecution (gonjenje : Step → Prop) : Norm Case Step where
  source := ⟨.canton "Unsko-sanski", .constitution, ustavUsk,
    "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst), 11/04", "čl. V.C.8 st. 1"⟩
  scope s := s.person.JudgeInCanton ∧ s.act.InOffice
  deontic := .duty fun _ c => ¬ gonjenje c

/-- The reading taken: the investigation is part of prosecution. In the procedure the courts of the canton apply, the
investigation is the prosecutor's own activity (KZP FBiH čl. 21 tač. j) and a part of the duty 'otkrivanje i gonjenje'
(čl. 45 st. 1, st. 2 tač. a and b), and it may not be run where circumstances 'isključuju krivično gonjenje'
(čl. 231 st. 3, čl. 239 st. 1 tač. d). A ban on prosecution so stops the investigation, and that is the effect čl. 87
st. 2 denies to immunity ('neće spriječiti'). -/
def withInvestigation (c : Step) : Prop := c ≠ .none

/-- The narrow reading: only the charge is prosecution. -/
def chargeOnly (c : Step) : Prop := c = .indict

/-- A judge of a municipal court in the canton is suspected of a crime committed by the act `a`. -/
def suspected (a : Act) : Case := ⟨.municipalJudgeInCanton, a⟩

/-- … by a judgment they gave. -/
def witness : Case := suspected .opinionOrDecisionInOffice

theorem unsettled (g : Step → Prop) :
    ¬ Settled investigationMayRun (noProsecution g) ∧ ¬ Settled (noProsecution g) investigationMayRun :=
  unsettled_of_order_ne (by simp [investigationMayRun, noProsecution]) id id

theorem genuine_at (a : Act) (ha : a.InOffice) (h : Determined [suspicion] (suspected a)) :
    GenuineConflictAt investigationMayRun (noProsecution withInvestigation) (suspected a) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨by simp [suspected], h _ (List.mem_singleton.2 rfl)⟩,
      Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, ha⟩,
      .investigate, rfl, fun h => h (by simp [withInvestigation])⟩,
    unsettled _⟩

/-- **BIH-3462, second formalization.** In `witness` the state law lets the investigation run although the judge has
immunity, and the constitution of the canton forbids to prosecute the judge for that act, investigation included. A
judgment is an act in office on any reading, and the case falls under both articles. No rule orders a state law and a
cantonal constitution. -/
theorem conflict (h : Determined [suspicion] witness) :
    GenuineConflict investigationMayRun (noProsecution withInvestigation) :=
  ⟨witness, genuine_at _ (Or.inl rfl) h⟩

/-- The same for an act in office that is neither an opinion nor a decision (a falsified record). -/
theorem conflict_other_act (h : Determined [suspicion] (suspected .otherActInOffice)) :
    GenuineConflict investigationMayRun (noProsecution withInvestigation) :=
  ⟨_, genuine_at _ (Or.inr rfl) h⟩

/-- Control: if 'krivično gonjen' meant only the charge, nothing would collide in any case. -/
theorem no_collision_if_charge_only (s : Case) : ¬ Collide investigationMayRun (noProsecution chargeOnly) s := by
  rintro ⟨_, _, c, hc, hn⟩
  have hc : c = .investigate := hc
  subst hc
  exact hn (by simp [chargeOnly])

/-- 'U skladu sa zakonom' read to take in KZP čl. 231 st. 3 with the canton's immunity as one of the 'okolnosti koje
isključuju krivično gonjenje'. -/
def investigationUnlessImmune : Norm Case Step :=
  { investigationMayRun with
    exceptions := [⟨kzp "čl. 231 st. 3", fun s => s.person.JudgeInCanton ∧ s.act.InOffice⟩] }

/-- Control: then the investigation is not one the state law protects, and nothing collides. -/
theorem no_collision_if_immunity_makes_unlawful (s : Case) :
    ¬ Collide investigationUnlessImmune (noProsecution withInvestigation) s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- Čl. V.C.14 st. 3 and VI.17 st. 3 leave the immunity of cantonal and municipal judges to the law of the Federation.
Read as an exception, they would take every case out of čl. V.C.8 st. 1. -/
def noProsecutionRemitted : Norm Case Step :=
  { noProsecution withInvestigation with
    exceptions := [⟨⟨.canton "Unsko-sanski", .constitution, ustavUsk,
      "Službeni glasnik Unsko-sanskog kantona 1/04 (prečišćeni tekst), 11/04", "čl. V.C.14 st. 3; čl. VI.17 st. 3"⟩,
      fun s => s.person.JudgeInCanton⟩] }

/-- Control: so read, čl. V.C.8 st. 1 governs no case at all; the reference would empty it. This is why it is not
read as an exception. -/
theorem remission_empties (s : Case) : ¬ noProsecutionRemitted.applies s :=
  fun h => h.2 _ (List.mem_singleton.2 rfl) h.1.1

end BihLaw.Findings.Bih3462CrossCheck
