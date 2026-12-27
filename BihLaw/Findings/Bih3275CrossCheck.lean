import BihLaw.Defeasible

/-!
# BIH-3275, cross-check: investigating a judge in Županija Posavska for an act in office

Second formalization (MH-2414), written from the articles in `corpus/` without the first one.

**State Zakon o Visokom sudskom i tužilačkom vijeću BiH ("ZVSTV"), čl. 87**, on the judges of every court, the cantonal and municipal ones too (čl. 17, 18):
* st. 1: 'Sudija ili tužilac ne može biti krivično gonjen, uhapšen ili zadržan u pritvoru niti može odgovarati u građanskom postupku za mišljenja koja daje ili za odluke koje donese u okviru svojih
  službenih dužnosti.'
* st. 2: 'Posjedovanje imuniteta neće spriječiti ili odgoditi istragu u krivičnom ili građanskom postupku koja se o nekoj stvari u skladu sa zakonom vodi protiv sudije ili tužioca.'

**The canton's Constitution, čl. 54 st. 2**: 'Suci Županijskog i općinskih sudova neće biti krivično gonjeni niti odgovorni u građanskom postupku za bilo koju radnju učinjenu u vršenju svoje funkcije.'

**St. 2 as a permission.** An immunity is no obstacle to a lawful investigation: whoever may investigate may do so although the judge has immunity. 'Imunitet' stands without a limit to st. 1.

**Does 'krivično gonjeni' take in the investigation?** Read as yes. ZKP FBiH, which governs prosecution in the canton, treats it so: where approval is needed 'za krivično gonjenje', the prosecutor may not even
'pokrenuti, odnosno nastaviti istragu' (čl. 223), and circumstances that exclude 'krivično gonjenje' bar and end the investigation (čl. 231 st. 3, 239 st. 1 d). St. 2 of čl. 87 has a use only if an immunity from
prosecution could otherwise stop an investigation. This is an inference. If only the indictment were prosecution, nothing would collide (`no_collision_if_investigation_is_not_prosecution`).

**ZVSTV čl. 93** ends the force of 'Zakoni ili zakonske odredbe' of the Federation that do not fit it. A constitution of a canton is not among them. If it were, nothing would collide (`no_collision_if_provision_ended`).

**The same Constitution on immunity 'zakonom'.** Čl. 52 st. 3 (Amendment XXVII, 18/21): 'Uvjeti za obnašanje dužnosti uključujući i imunitet za suce Županijskog/Kantonalnog suda utvrđuju se zakonom'; čl. 74 st. 3
(Amendment XXX) says so for the municipal judges. Two readings:
* they give the law the conditions and procedure, and čl. 54 st. 2, which no amendment of 2021 touched and the consolidated text of 2023 prints, still forbids prosecution: the conflict (`conflict`);
* they leave the whole immunity to the law, so čl. 54 st. 2 gives way to čl. 87 ZVSTV: settled for the state law (`settled_if_immunity_left_to_law`).
Neither provision names the other, so no word of the text decides. The claim takes the first reading; the doubt has to be weighed in the comparison.

**After the comparison with the first module** two things were changed: the founded suspicion is an open term (it was a plain condition), and the reading on which the immunity itself makes the investigation one not run
'u skladu sa zakonom' was added as a control (`no_collision_if_immunity_makes_unlawful`). The text decides neither this reading nor the one on the investigation.
-/

namespace BihLaw.Findings.Bih3275CrossCheck

inductive Court where
  /-- the cantonal court ('Županijski sud') -/
  | cantonal
  /-- a municipal court of the canton -/
  | municipal
  /-- any other court -/
  | other
  deriving Repr, DecidableEq

/-- A suspected offence of a judge in Županija Posavska. -/
structure Case where
  court : Court
  /-- 'radnju učinjenu u vršenju svoje funkcije' -/
  inExerciseOfFunction : Bool
  /-- the act is an opinion given or a decision taken within the official duties (ZVSTV čl. 87 st. 1) -/
  opinionOrDecision : Bool
  /-- the competent prosecutor's order (ZKP čl. 231 st. 1 and 2) -/
  prosecutorOrdered : Bool
  /-- limitation, amnesty, pardon or a bar other than the judge's immunity (ZKP čl. 231 st. 3) -/
  otherBar : Bool
  deriving Repr

/-- What is done against the judge. -/
inductive Conduct where
  | nothing
  /-- 'istraga' -/
  | investigation
  /-- the indictment and what follows it -/
  | indictment
  deriving Repr, DecidableEq

def zvstvSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article := article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .constitution, act := "Ustav Županije Posavske",
    gazette := "Narodne novine Županije Posavske 15/23", article := article }

def zkpSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03, 56/03, 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := article }

/-- The ground of an investigation is a judgment on the case. -/
def suspicion : OpenTerm Case :=
  { term := "osnovana sumnja da je izvršeno krivično djelo", source := zkpSource "čl. 231 st. 1",
    decidedBy := "the prosecutor who orders the investigation",
    why := "whether the evidence gathered points to an offence is weighed in each case" }

/-- 'istragu … koja se … u skladu sa zakonom vodi'. -/
def LawfulInvestigation (s : Case) : Prop :=
  suspicion.Holds s ∧ s.prosecutorOrdered = true ∧ s.otherBar = false

/-- ZVSTV čl. 87 st. 2: immunity will not prevent or delay the investigation. It covers judges of every court, and opinions and decisions as well as other acts. -/
def mayInvestigate : Norm Case Conduct where
  source := zvstvSource "čl. 87 st. 2"
  scope := LawfulInvestigation
  deontic := .permission fun _ c => c = .investigation

/-- The conditions of čl. 54 st. 2: a judge of the cantonal or a municipal court, 'bilo koju radnju učinjenu u vršenju svoje funkcije'. -/
def Protected (s : Case) : Prop := s.court ≠ .other ∧ s.inExerciseOfFunction = true

/-- Čl. 54 st. 2: 'neće biti krivično gonjeni'. -/
def noProsecution : Norm Case Conduct where
  source := constitutionSource "čl. 54 st. 2"
  scope := Protected
  deontic := .duty fun _ c => c = .nothing

/-- A municipal judge enters false data into the record of a hearing (KZ FBiH čl. 389 st. 1): an act in the exercise of the function, but no opinion or decision, so st. 1 of čl. 87 gives no immunity. The
prosecutor orders an investigation. -/
def witness : Case :=
  { court := .municipal, inExerciseOfFunction := true, opinionOrDecision := false,
    prosecutorOrdered := true, otherBar := false }

theorem unsettled : ¬ Settled mayInvestigate noProsecution ∧ ¬ Settled noProsecution mayInvestigate :=
  unsettled_of_order_ne (by simp [mayInvestigate, noProsecution, zvstvSource, constitutionSource]) (fun h => h) (fun h => h)

theorem genuine_at (s : Case) (hl : LawfulInvestigation s) (hp : Protected s) :
    GenuineConflictAt mayInvestigate noProsecution s :=
  ⟨⟨⟨hl, by simp [mayInvestigate]⟩, ⟨hp, by simp [noProsecution]⟩, .investigation, rfl, fun h => by cases h⟩, unsettled⟩

/-- The false record: the state law says that no immunity stops the investigation, the canton's Constitution forbids prosecution for any act in the function. The two legal orders give no rule that reconciles
them, and neither text yields. -/
theorem conflict (h : Determined [suspicion] witness) : GenuineConflict mayInvestigate noProsecution :=
  ⟨witness, genuine_at witness ⟨h _ (List.mem_singleton.2 rfl), rfl, rfl⟩ ⟨by decide, rfl⟩⟩

/-- It is there also where the act is a decision, which čl. 87 st. 1 protects from prosecution: st. 2 still allows the investigation. -/
theorem conflict_decision (h : Determined [suspicion] { witness with opinionOrDecision := true }) :
    GenuineConflictAt mayInvestigate noProsecution { witness with opinionOrDecision := true } :=
  genuine_at _ ⟨h _ (List.mem_singleton.2 rfl), rfl, rfl⟩ ⟨by decide, rfl⟩

/-! ## Controls: the readings not taken -/

/-- Čl. 54 st. 2 if prosecution began only with the indictment. -/
def noIndictment : Norm Case Conduct :=
  { noProsecution with deontic := .duty fun _ c => c ≠ .indictment }

theorem no_collision_if_investigation_is_not_prosecution : ¬ GenuineConflict mayInvestigate noIndictment := by
  intro ⟨_, ⟨_, _, c, hc, hn⟩, _⟩
  have hc' : c = .investigation := hc
  exact hn (by rw [hc']; exact fun h => by cases h)

/-- Čl. 87 st. 2 if 'u skladu sa zakonom' took in ZKP čl. 231 st. 3, and with it the immunity of čl. 54 st. 2. -/
def mayInvestigateUnlessImmune : Norm Case Conduct :=
  { mayInvestigate with exceptions := [{ source := zkpSource "čl. 231 st. 3", holds := Protected }] }

theorem no_collision_if_immunity_makes_unlawful : ¬ GenuineConflict mayInvestigateUnlessImmune noProsecution := by
  intro ⟨_, hc, _⟩
  exact not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, hc.2.1.1⟩ hc

/-- Čl. 54 st. 2 if ZVSTV čl. 93 had ended it. -/
def endedByZvstv : Norm Case Conduct :=
  { noProsecution with exceptions := [{ source := zvstvSource "čl. 93", holds := fun _ => True }] }

theorem no_collision_if_provision_ended : ¬ GenuineConflict mayInvestigate endedByZvstv := by
  intro ⟨_, hc, _⟩
  exact not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, trivial⟩ hc

/-- Čl. 54 st. 2 if čl. 52 st. 3 and 74 st. 3 ('uključujući i imunitet … utvrđuju se zakonom') made it give way to the law on the immunity of judges. -/
def immunityLeftToLaw : Norm Case Conduct :=
  { noProsecution with yields := fun src => src.act = "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine" }

theorem settled_if_immunity_left_to_law : Settled mayInvestigate immunityLeftToLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, immunityLeftToLaw, noProsecution, constitutionSource, mayInvestigate, zvstvSource])
  | posterior => exact absurd h.1 (by simp [SameOrder, immunityLeftToLaw, noProsecution, constitutionSource, mayInvestigate, zvstvSource])
  | superior => exact h.2 rfl
  | express => exact h.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih3275CrossCheck
