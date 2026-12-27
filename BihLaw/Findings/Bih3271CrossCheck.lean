import BihLaw.Defeasible

/-!
# BIH-3271, cross-check: arrest and detention of a deputy of the Assembly of Županija Posavska

Second formalization (MH-2414), written from the articles in `corpus/` without the first one.

**The canton's Constitution, čl. 25 st. 2**: 'Nijedan zastupnik neće biti pritvoren ili uhićen od strane bilo kojeg tijela federalne ili županijske vlasti bez odobrenja Skupštine.' It has no exception, for
a person caught in the act either, and does not ask whether the act was one of the office (st. 1 does).

**FBiH Zakon o krivičnom postupku ("ZKP")**:
* čl. 153 st. 1: 'Policijski organ može osobi oduzeti slobodu ako postoje osnovi sumnje da je ta osoba počinila krivično djelo i ako postoji bilo koji razlog predviđen u članu 146. ovog Zakona, ali je
  policijski organ dužan takvu osobu bez odlaganja, a najkasnije u roku od 24 sata sprovesti tužitelju.' (St. 2: 72 hours for terrorism.)
* čl. 146 st. 1: 'Ako postoji osnovana sumnja da je određena osoba učinila krivično djelo pritvor joj se može odrediti: a) ako se krije …' and b) to d).
* čl. 148 st. 1: 'Pritvor se određuje rješenjem suda, a na prijedlog tužitelja.'; čl. 145 st. 1: 'samo ako se isti cilj ne može ostvariti drugom mjerom'.

**FBiH Zakon o imunitetu ("ZI", 19/03)** čl. 5 sends the criminal procedure against the persons of čl. 3, members of cantonal legislatures among them, to the ZKP, 'Osim ako nije drugačije predviđeno ovim
zakonom'. It provides otherwise for acts within the duties of the office only (čl. 3 st. 1, 6), and knows no approval of an assembly. The witness is suspected of an act outside the office.

**ZKP čl. 223** stops the prosecutor where a law or general act asks for prior approval 'za krivično gonjenje pojedinih osoba'. Čl. 25 st. 2 asks for approval of arrest and detention, not of prosecution, and čl. 223 forbids an
investigation or an indictment, not an arrest. So it does not take the approval of čl. 25 st. 2 into the ZKP. The other reading is the control `no_collision_if_approval_taken_over`.

**ZI čl. 8** ends earlier 'proceduralne zabrane krivičnog gonjenja'. Read to reach čl. 25 st. 2 it says which text to apply, across legal orders, and leaves the canton's text standing: still a finding. The reading on which the ban no
longer exists is the control `no_collision_if_ban_ended`.

**After the comparison with the first module** the judgments on the case (suspicion, the prognoses of čl. 146, the need for detention) were made open terms; they were plain conditions. 'Ako se krije' stays a fact.
-/

namespace BihLaw.Findings.Bih3271CrossCheck

/-- The body that would take the deputy's liberty. -/
inductive Body where
  /-- police of the canton or the Federation -/
  | police
  /-- a court of the canton or the Federation (ZKP čl. 1) -/
  | court
  /-- a body of the state: not 'federalne ili županijske vlasti' -/
  | stateBody
  deriving Repr, DecidableEq

structure Case where
  /-- 'zastupnik' in the Assembly of the canton -/
  deputy : Bool
  body : Body
  /-- 'odobrenje Skupštine' was given -/
  assemblyApproved : Bool
  /-- longest prison sentence for the offence, in years -/
  maxPrisonYears : Nat
  /-- čl. 146 st. 1 a: 'ako se krije' -/
  hides : Bool
  /-- čl. 148 st. 1, 145 st. 2: the prosecutor's motion, the suspect heard unless hiding -/
  motionAndHearing : Bool
  /-- the act is one 'u okviru … dužnosti' in the legislature (ZI čl. 3 st. 1) -/
  legislativeAct : Bool
  deriving Repr

structure Conduct where
  /-- the body arrests the deputy ('oduzeti slobodu', 'uhićen') or orders detention ('pritvor', 'pritvoren') -/
  deprivesOfLiberty : Bool
  /-- after an arrest by the police: hours until the person is brought to the prosecutor -/
  hoursToProsecutor : Nat
  deriving Repr

def zkpSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03, 56/03, 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := article }

def ziSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o imunitetu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/03", article := article }

def constitutionSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .constitution, act := "Ustav Županije Posavske",
    gazette := "Narodne novine Županije Posavske 15/23", article := "čl. 25 st. 2" }

/-! Judgments on the case that the law leaves to the police, the prosecutor and the court. -/

def groundsOfSuspicion : OpenTerm Case :=
  { term := "osnovi sumnje", source := zkpSource "čl. 153 st. 1",
    decidedBy := "the police body, then the prosecutor (čl. 153 st. 5)",
    why := "whether the known facts point to the person is a judgment on the evidence of the case" }

def foundedSuspicion : OpenTerm Case :=
  { term := "osnovana sumnja", source := zkpSource "čl. 146 st. 1",
    decidedBy := "the judge for preliminary proceedings, under appeal to the panel",
    why := "čl. 21 m) calls it a higher degree of suspicion based on collected evidence; the degree is weighed in each case" }

def otherMeasuresInsufficient : OpenTerm Case :=
  { term := "samo ako se isti cilj ne može ostvariti drugom mjerom", source := zkpSource "čl. 145 st. 1",
    decidedBy := "the judge for preliminary proceedings, under appeal to the panel",
    why := "whether a milder measure is enough depends on the case" }

def dangerOfFlight : OpenTerm Case :=
  { term := "druge okolnosti koje ukazuju na opasnost od bjekstva", source := zkpSource "čl. 146 st. 1 tač. a",
    decidedBy := "the police body for an arrest, the court for detention",
    why := "a prognosis from the circumstances" }

def evidenceAtRisk : OpenTerm Case :=
  { term := "osnovana bojazan … ili ako naročite okolnosti ukazuju da će ometati krivični postupak", source := zkpSource "čl. 146 st. 1 tač. b",
    decidedBy := "the police body for an arrest, the court for detention",
    why := "a prognosis from the circumstances" }

def mayRepeat : OpenTerm Case :=
  { term := "naročite okolnosti opravdavaju bojazan da će ponoviti krivično djelo", source := zkpSource "čl. 146 st. 1 tač. c",
    decidedBy := "the police body for an arrest, the court for detention",
    why := "a prognosis from the circumstances" }

def publicOrderThreat : OpenTerm Case :=
  { term := "u vanrednim okolnostima … stvarnom prijetnjom narušavanja javnog reda", source := zkpSource "čl. 146 st. 1 tač. d",
    decidedBy := "the police body for an arrest, the court for detention",
    why := "a prognosis from the circumstances" }

/-- 'bilo koji razlog predviđen u članu 146.' -/
def Ground146 (s : Case) : Prop :=
  (s.hides = true ∨ dangerOfFlight.Holds s) ∨ evidenceAtRisk.Holds s ∨ (mayRepeat.Holds s ∧ 3 ≤ s.maxPrisonYears) ∨
    (publicOrderThreat.Holds s ∧ 10 ≤ s.maxPrisonYears)

/-- The conditions of the police arrest (čl. 153 st. 1). -/
def PoliceMay (s : Case) : Prop := s.body = .police ∧ groundsOfSuspicion.Holds s ∧ Ground146 s

/-- The conditions of detention by the court (čl. 145 st. 1 and 2, 146 st. 1, 148 st. 1). -/
def CourtMay (s : Case) : Prop :=
  s.body = .court ∧ foundedSuspicion.Holds s ∧ Ground146 s ∧ otherMeasuresInsufficient.Holds s ∧ s.motionAndHearing = true

/-- ZKP čl. 153 st. 1, 146 st. 1, 148 st. 1: the police may arrest, the court may order detention. The arrested person is before the prosecutor within 24 hours (the 72 hours of st. 2 for terrorism are left
out, which only makes the permission narrower). ZI čl. 3 st. 1 and 6 take out acts of the legislative office. -/
def mayDeprive : Norm Case Conduct where
  source := zkpSource "čl. 153 st. 1, čl. 146 st. 1, čl. 148 st. 1"
  scope := fun s => PoliceMay s ∨ CourtMay s
  exceptions := [{ source := ziSource "čl. 3 st. 1", holds := fun s => s.legislativeAct = true }]
  deontic := .permission fun s c => c.deprivesOfLiberty = true ∧ (s.body = .police → c.hoursToProsecutor ≤ 24)

/-- The conditions of čl. 25 st. 2: a deputy ('Nijedan zastupnik') and a body 'federalne ili županijske vlasti'. -/
def BanScope (s : Case) : Prop := s.deputy = true ∧ s.body ≠ .stateBody

/-- Čl. 25 st. 2: 'neće biti pritvoren ili uhićen … bez odobrenja Skupštine'. -/
def onlyWithApproval : Norm Case Conduct where
  source := constitutionSource
  scope := BanScope
  deontic := .duty fun s c => c.deprivesOfLiberty = true → s.assemblyApproved = true

/-- A deputy is suspected of a robbery that has nothing to do with the office and is in hiding; the cantonal police find the deputy. The Assembly has approved nothing. -/
def arrest : Case :=
  { deputy := true, body := .police, assemblyApproved := false, maxPrisonYears := 10, hides := true,
    motionAndHearing := false, legislativeAct := false }

/-- The same deputy before the court, on the prosecutor's motion for detention. -/
def detention : Case := { arrest with body := .court, motionAndHearing := true }

theorem unsettled : ¬ Settled mayDeprive onlyWithApproval ∧ ¬ Settled onlyWithApproval mayDeprive :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever the ZKP allows it, the case is not one of the legislative office, and the Assembly has not approved, the ZKP allows what čl. 25 st. 2 forbids. -/
theorem genuine_at (s : Case) (hm : PoliceMay s ∨ CourtMay s) (hl : s.legislativeAct = false)
    (hb : BanScope s) (hn : s.assemblyApproved = false) : GenuineConflictAt mayDeprive onlyWithApproval s := by
  refine ⟨⟨⟨hm, ?_⟩, ⟨hb, by simp [onlyWithApproval]⟩, ⟨true, 1⟩, ⟨rfl, fun _ => by decide⟩, ?_⟩, unsettled⟩
  · simp [mayDeprive, hl]
  · intro h
    have h' : s.assemblyApproved = true := h rfl
    rw [hn] at h'
    cases h'

/-- The arrest: a deputy in hiding, on grounds of suspicion. Čl. 153 st. 1 lets the police take the deputy's liberty, čl. 25 st. 2 forbids every body of the canton to do so without the Assembly. -/
theorem conflict (h : Determined [groundsOfSuspicion] arrest) : GenuineConflict mayDeprive onlyWithApproval :=
  ⟨arrest, genuine_at arrest (Or.inl ⟨rfl, h _ (List.mem_singleton.2 rfl), Or.inl (Or.inl rfl)⟩) rfl ⟨rfl, by decide⟩ rfl⟩

/-- The same for the court's detention order. -/
theorem conflict_detention (hs : foundedSuspicion.Holds detention) (hn : otherMeasuresInsufficient.Holds detention) :
    GenuineConflictAt mayDeprive onlyWithApproval detention :=
  genuine_at detention (Or.inr ⟨rfl, hs, Or.inl (Or.inl rfl), hn, rfl⟩) rfl ⟨rfl, by decide⟩ rfl

/-! ## Controls -/

/-- With the Assembly's approval nothing collides. -/
theorem no_collision_if_approved (s : Case) (h : s.assemblyApproved = true) : ¬ Collide mayDeprive onlyWithApproval s := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => h

/-- The ZKP if its čl. 223 took over the approval of čl. 25 st. 2. -/
def mayDepriveUnless223 : Norm Case Conduct :=
  { mayDeprive with exceptions :=
      [{ source := zkpSource "čl. 223", holds := fun s => BanScope s ∧ s.assemblyApproved = false }] }

theorem no_collision_if_approval_taken_over : ¬ GenuineConflict mayDepriveUnless223 onlyWithApproval := by
  intro ⟨s, ⟨ha, hb, c, _, hn⟩, _⟩
  cases h : s.assemblyApproved with
  | true => exact hn fun _ => h
  | false => exact ha.2 _ (List.mem_singleton.2 rfl) ⟨hb.1, h⟩

/-- Čl. 25 st. 2 if ZI čl. 8 had taken it out of force. -/
def banUntilZi : Norm Case Conduct :=
  { onlyWithApproval with exceptions := [{ source := ziSource "čl. 8", holds := fun _ => True }] }

theorem no_collision_if_ban_ended : ¬ GenuineConflict mayDeprive banUntilZi := by
  intro ⟨s, hc, _⟩
  exact not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, trivial⟩ hc

end BihLaw.Findings.Bih3271CrossCheck
