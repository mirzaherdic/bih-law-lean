import BihLaw.Defeasible

/-!
# BIH-3264, cross-check: prosecuting a minister of Kanton 10 for an act in office

Second formalization (MH-2414), written from the articles in `corpus/` without the first one.

**The canton's Constitution, čl. 43** (text of 1996, touched by no amendment): 'Župan, predsjednik i zamjenici predsjednika i ministri ne mogu biti krivično gonjeni, niti
odgovorni u građanskom postupku za bilo koju radnju učinjenu u vršenju svojih ovlasti.'

**FBiH Zakon o krivičnom postupku ("ZKP"), čl. 18**: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako zakonom nije
drugačije propisano.'

**FBiH Zakon o imunitetu ("ZI", 19/03)** says what the laws of the Federation provide for this person:
* čl. 3 st. 2: '… kao i članovi kantonalnih vlada, neće biti građanski odgovorni za bilo koji postupak izvršen u okviru njihovih dužnosti u … izvršnim organima kantona.' Only st. 1, on
  members of the legislatures, has 'krivično ili građanski odgovorni'; čl. 1 draws the same line.
* čl. 5: 'Osim ako nije drugačije predviđeno ovim zakonom, krivični i parnični postupak protiv osoba navedenih u članu 3. ovog zakona vodi se prema važećem Zakonu o krivičnom … postupku.'

So for a minister the law does not provide otherwise, and the duty of čl. 18 stands.

**Can an act in the exercise of powers be an offence?** Yes: KZ FBiH čl. 387 st. 1 punishes an official who 'očito nesavjesno postupi u vršenju dužnosti'. Were an offence never such an act,
čl. 43 would forbid nothing as to prosecution.

**'Zakonom'.** The proviso of čl. 18 is read as a law; a constitution of a canton is not one, and čl. 5 ZI sends these very persons to the ZKP. The other reading is the control
`no_collision_if_constitution_counts`.

**ZI čl. 8** ends 'prethodne proceduralne zabrane krivičnog gonjenja … protiv onih osoba koje su inače imale pravo na imunitet'. A law of the Federation that names the rule to apply against a lower
legal order's text does not make the pair harmless: the canton's text still stands, unlawful where it collides (`docs/method/conflicts.md`, "Čl. 113 of the FBiH misdemeanour law", the first case). The
reading on which čl. 8 took čl. 43 out of force is the control `no_collision_if_ban_ended`.

**After the comparison with the first module** two things were changed: the evidence of an offence is an open term (it was a plain condition), and the reading of ZKP čl. 231 st. 3 on which čl. 43 is itself one of the
'druge okolnosti koje isključuju krivično gonjenje' was added as a control (`no_conflict_if_circumstance`). The conflict holds only if that reading is wrong, and no text in the corpus decides it.
-/

namespace BihLaw.Findings.Bih3264CrossCheck

inductive Office where
  | zupan
  | predsjednikVlade
  | zamjenikPredsjednikaVlade
  | ministar
  | noneOfThese
  deriving Repr, DecidableEq

/-- A suspected offence that falls under the ZKP of the Federation (courts and prosecutors of čl. 1). -/
structure Case where
  /-- office of the suspect in Kanton 10 when acting -/
  office : Office
  /-- 'radnju učinjenu u vršenju svojih ovlasti' -/
  inExerciseOfPowers : Bool
  /-- amnesty, pardon or limitation (ZKP čl. 231 st. 3, 239 st. 1 d) -/
  amnestyPardonOrTimeBar : Bool
  /-- a law or general act asks for prior approval of the prosecution, and it is not given (ZKP čl. 223) -/
  requiredApprovalMissing : Bool
  /-- a foreigner with immunity (ZKP čl. 222) or a witness given immunity (čl. 98) -/
  foreignOrWitnessImmunity : Bool
  /-- an act of a member of a legislature within the duties there (ZI čl. 3 st. 1) -/
  legislativeAct : Bool
  deriving Repr

/-- Whether the prosecutor takes up the prosecution. -/
structure Conduct where
  prosecutes : Bool
  deriving Repr

def constitutionSource : Source :=
  { jurisdiction := .canton "10", rank := .constitution, act := "Ustav Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 3/96, 9/00, 9/04, 10/05; Službene novine Federacije BiH 24/98",
    article := "čl. 43" }

def zkpGazette : String :=
  "Službene novine Federacije BiH 35/03, 37/03, 56/03, 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"

def zkpSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := zkpGazette, article := article }

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o imunitetu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/03", article := article }

/-- The conditions of čl. 43: one of the offices it names ('Župan, predsjednik i zamjenici predsjednika i ministri'), and an act 'u vršenju svojih ovlasti'. -/
def Protected (s : Case) : Prop := s.office ≠ .noneOfThese ∧ s.inExerciseOfPowers = true

/-- Čl. 43: 'ne mogu biti krivično gonjeni … za bilo koju radnju učinjenu u vršenju svojih ovlasti.' No exception. -/
def noProsecution : Norm Case Conduct where
  source := constitutionSource
  scope := Protected
  deontic := .duty fun _ c => c.prosecutes = false

/-- Whether there is evidence of an offence is a judgment on the case. -/
def evidence : OpenTerm Case :=
  { term := "postoje dokazi da je učinjeno krivično djelo", source := zkpSource "čl. 18",
    decidedBy := "the prosecutor, then the court that confirms or rejects the indictment",
    why := "whether the facts and evidence gathered show an offence is weighed in each case" }

/-- Where laws of the Federation provide otherwise ('osim ako zakonom nije drugačije propisano'). ZI čl. 3 st. 2 is not here: it speaks of civil liability only. -/
def otherwiseByLaw : List (Exception Case) :=
  [ { source := zkpSource "čl. 231 st. 3, čl. 239 st. 1 tač. d", holds := fun s => s.amnestyPardonOrTimeBar = true },
    { source := zkpSource "čl. 223", holds := fun s => s.requiredApprovalMissing = true },
    { source := zkpSource "čl. 98, 222", holds := fun s => s.foreignOrWitnessImmunity = true },
    { source := ziSource "čl. 3 st. 1", holds := fun s => s.legislativeAct = true } ]

/-- ZKP čl. 18: 'Tužilac je dužan poduzeti krivično gonjenje ako postoje dokazi da je učinjeno krivično djelo, osim ako zakonom nije drugačije propisano.' -/
def mustProsecute : Norm Case Conduct where
  source := zkpSource "čl. 18"
  scope := fun s => evidence.Holds s
  exceptions := otherwiseByLaw
  deontic := .duty fun _ c => c.prosecutes = true

/-- A minister of Kanton 10 grossly neglects a duty when deciding on public money, and damage follows (KZ čl. 387). No amnesty, limitation, approval or other immunity. -/
def witness : Case :=
  { office := .ministar, inExerciseOfPowers := true, amnestyPardonOrTimeBar := false,
    requiredApprovalMissing := false, foreignOrWitnessImmunity := false, legislativeAct := false }

theorem duty_applies (h : Determined [evidence] witness) : mustProsecute.applies witness :=
  ⟨h _ (List.mem_singleton.2 rfl), by simp [mustProsecute, otherwiseByLaw, witness]⟩

/-- The minister acted in the exercise of the office, so čl. 43 forbids any prosecution; if there is evidence of an offence, no law of the Federation provides otherwise, so čl. 18 orders it. The
prosecutor either prosecutes or not. Two legal orders, and neither text yields to the other. -/
theorem conflict (he : Determined [evidence] witness) : GenuineConflict noProsecution mustProsecute := by
  refine ⟨witness, ⟨⟨⟨by decide, rfl⟩, by simp [noProsecution]⟩, duty_applies he, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c h
  have h1 : c.prosecutes = false := h.1
  have h2 : c.prosecutes = true := h.2
  rw [h1] at h2
  cases h2

/-- The collision is not special to ministers: it is there for every protected person where čl. 18 applies. -/
theorem collides_for_all (s : Case) (h : Protected s) (hd : mustProsecute.applies s) :
    Collide noProsecution mustProsecute s :=
  ⟨⟨h, by simp [noProsecution]⟩, hd, fun c hc => by
    have h1 : c.prosecutes = false := hc.1
    have h2 : c.prosecutes = true := hc.2
    rw [h1] at h2
    cases h2⟩

/-! ## Controls: the readings not taken -/

/-- Čl. 18 if 'zakonom' took in the Constitution of the canton. -/
def mustProsecuteUnlessConstitution : Norm Case Conduct :=
  { mustProsecute with exceptions := { source := constitutionSource, holds := Protected } :: otherwiseByLaw }

theorem no_collision_if_constitution_counts : ¬ GenuineConflict noProsecution mustProsecuteUnlessConstitution := by
  intro ⟨s, hc, _⟩
  exact not_collide_of_defeated_right
    ⟨{ source := constitutionSource, holds := Protected }, by simp [mustProsecuteUnlessConstitution], hc.1.1⟩ hc

/-- Čl. 18 if čl. 43 were one of the 'druge okolnosti koje isključuju krivično gonjenje' of ZKP čl. 231 st. 3. -/
def mustProsecuteUnlessCircumstance : Norm Case Conduct :=
  { mustProsecute with exceptions := { source := zkpSource "čl. 231 st. 3", holds := Protected } :: otherwiseByLaw }

/-- Then the federal law itself stops wherever čl. 43 does. -/
theorem no_conflict_if_circumstance : ¬ GenuineConflict noProsecution mustProsecuteUnlessCircumstance := by
  intro ⟨s, hc, _⟩
  exact not_collide_of_defeated_right
    ⟨{ source := zkpSource "čl. 231 st. 3", holds := Protected }, by simp [mustProsecuteUnlessCircumstance], hc.1.1⟩ hc

/-- Čl. 43 if ZI čl. 8 had taken it out of force as to prosecution. -/
def noProsecutionUntilZi : Norm Case Conduct :=
  { noProsecution with exceptions := [{ source := ziSource "čl. 8", holds := fun _ => True }] }

theorem no_collision_if_ban_ended : ¬ GenuineConflict noProsecutionUntilZi mustProsecute := by
  intro ⟨s, hc, _⟩
  exact not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, trivial⟩ hc

end BihLaw.Findings.Bih3264CrossCheck
