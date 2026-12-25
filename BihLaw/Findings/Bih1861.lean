import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1861: detention of a deputy of the Assembly of Hercegovačko-neretvanski kanton: allowed on the grounds of the law alone (FBiH Zakon o krivičnom postupku čl. 153 st. 1, 146 st. 1, 148 st. 1) vs never without the Assembly's approval (Ustav HNK čl. 34 st. 2)

Formalized in MH-1706. The cross-check (MH-1717) split the reasons of čl. 146 st. 1 b) to d) and added the sentence thresholds of c) and d).

FBiH Zakon o krivičnom postupku (ZKP):
* čl. 153 st. 1: 'Policijski organ može osobi oduzeti slobodu ako postoje osnovi sumnje da je ta osoba počinila krivično djelo i ako
  postoji bilo koji razlog predviđen u članu 146. ovog Zakona, …'
* čl. 146 st. 1: 'Ako postoji osnovana sumnja da je određena osoba učinila krivično djelo pritvor joj se može odrediti: a) ako se krije
  ili ako postoje druge okolnosti koje ukazuju na opasnost od bjekstva, b) … c) … d) …'
* čl. 145 st. 1: detention only under the conditions of this law and 'samo ako se isti cilj ne može ostvariti drugom mjerom'; st. 2: after
  the court has heard the suspect, 'osim u slučaju iz člana 146. stav (1) tačka a)'.
* čl. 148 st. 1: 'Pritvor se određuje rješenjem suda, a na prijedlog tužitelja.'
* čl. 223: where an approval is prescribed 'za krivično gonjenje', the prosecutor may not open or continue an investigation or indict without it.

Zakon o imunitetu Federacije BiH (19/03):
* čl. 5: 'Osim ako nije drugačije predviđeno ovim zakonom, krivični i parnični postupak protiv osoba navedenih u članu 3. ovog zakona vodi se
  prema važećem Zakonu o krivičnom i Zakonu o parničnom postupku.' Čl. 3 st. 1 names the 'članovi kantonalnih zakonodavnih tijela'.
* čl. 8: 'Na dan stupanja na snagu ovog zakona, stavljaju se van snage prethodne proceduralne zabrane krivičnog gonjenja ili pokretanja
  parničnog postupka protiv onih osoba koje su inače imale pravo na imunitet.'

Ustav Hercegovačko-neretvanskog kantona čl. 34 st. 2: 'Nijedan poslanik neće biti pritvoren ili lišen slobode od bilo kog organa vlasti u
Federaciji, bez odobrenja Skupštine Kantona.'

Modelling choices.
* **Deputies are inside the federal norm.** The ZKP speaks of any person; čl. 5 of the law on immunity says so for deputies by name and leaves
  deviations to that law alone, which has none on arrest or detention.
* **Čl. 8 of the law on immunity** ends earlier procedural bars to *prosecution* and to *starting civil proceedings*. Čl. 34 st. 2 bars neither:
  a deputy may be investigated, indicted and tried at liberty without the Assembly. So it is not read as reaching čl. 34 st. 2. The other
  reading is a control: if čl. 8 did end the approval, nothing would collide (`no_collision_if_repealed`); if it is read as a clause that
  gives the federal norms priority and leaves the canton's text standing, the pair is still not settled (`conflict_with_priority_clause`),
  because a law of the Federation does not repeal or displace a canton's constitution inside the canton's own legal order.
* **Čl. 223** is no exception of the permission: it speaks of approvals for prosecution and of the prosecutor's steps. The reading by analogy is a
  control too (`no_collision_if_223_extends`).
* **Open terms.** 'osnovi sumnje', 'osnovana sumnja', the risk of flight, the reasons of points b) to d) and the necessity of čl. 145 st. 1 are
  for the police, the prosecutor and the court to judge. 'ako se krije' is a fact of the situation.
* The police and the court are each an 'organ vlasti u Federaciji'. The main theorem uses the police only, where no doubt about the word arises.
* **Priority.** Two legal orders, no clause of either text yields to the other (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1861

/-- A person suspected of an offence, at the moment an authority of the Federation, its cantons or municipalities considers taking his or
her liberty. -/
structure Case where
  /-- 'poslanik' of the Assembly of the canton. -/
  deputy : Bool
  /-- 'odobrenje Skupštine Kantona' for the arrest or detention. -/
  approved : Bool
  /-- 'ako se krije' (čl. 146 st. 1 a). -/
  inHiding : Bool
  /-- 'na prijedlog tužitelja' (čl. 148 st. 1, 145 st. 2). -/
  motion : Bool
  /-- The court has heard the suspect on the reasons (čl. 145 st. 2). -/
  heard : Bool
  /-- The heaviest prison sentence for the offence, in years (čl. 146 st. 1 c, d). -/
  maxSentence : Nat
  deriving Repr

/-- What is done with the person's liberty. -/
inductive Measure where
  /-- The police take the person's liberty (čl. 153 st. 1). -/
  | arrest
  /-- The court orders detention (čl. 146 st. 1, 148 st. 1). -/
  | detention
  | atLiberty
  deriving Repr, DecidableEq

def procedureSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article := article }

def immunitySource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o imunitetu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 19/03",
    article := article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .constitution,
    act := "Ustav Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04; Službene novine Federacije BiH 56/18 (presuda Ustavnog suda FBiH U-48/17)",
    article := article }

/-! ## Open terms -/

def groundsForSuspicion : OpenTerm Case :=
  { term := "osnovi sumnje", source := procedureSource "čl. 153 st. 1",
    decidedBy := "the police body, then the prosecutor (čl. 153 st. 5)",
    why := "whether the known facts point to the person is a judgment on the evidence of the case" }

def reasonableSuspicion : OpenTerm Case :=
  { term := "osnovana sumnja", source := procedureSource "čl. 146 st. 1",
    decidedBy := "the judge for preliminary proceedings, under appeal to the panel",
    why := "čl. 21 defines it as a higher degree of suspicion based on collected evidence; the degree is weighed in each case" }

def riskOfFlight : OpenTerm Case :=
  { term := "druge okolnosti koje ukazuju na opasnost od bjekstva", source := procedureSource "čl. 146 st. 1 tač. a",
    decidedBy := "the police body for an arrest, the court for detention",
    why := "a prognosis from the circumstances of the case" }

/-- Point b): tampering with evidence or influence on witnesses. -/
def obstruction : OpenTerm Case :=
  { term := "osnovana bojazan … ili ako naročite okolnosti ukazuju da će ometati krivični postupak", source := procedureSource "čl. 146 st. 1 tač. b",
    decidedBy := "the police body for an arrest, the court for detention",
    why := "a prognosis from the circumstances of the case" }

/-- Point c): repetition, completion or a threatened offence. -/
def repetition : OpenTerm Case :=
  { term := "naročite okolnosti opravdavaju bojazan da će ponoviti krivično djelo", source := procedureSource "čl. 146 st. 1 tač. c",
    decidedBy := "the police body for an arrest, the court for detention",
    why := "a prognosis from the circumstances of the case" }

/-- Point d): a real threat to public order in extraordinary circumstances, for a particularly grave offence. -/
def publicOrder : OpenTerm Case :=
  { term := "u vanrednim okolnostima … stvarnom prijetnjom narušavanja javnog reda", source := procedureSource "čl. 146 st. 1 tač. d",
    decidedBy := "the police body for an arrest, the court for detention",
    why := "a prognosis from the circumstances of the case" }

def necessity : OpenTerm Case :=
  { term := "samo ako se isti cilj ne može ostvariti drugom mjerom", source := procedureSource "čl. 145 st. 1",
    decidedBy := "the judge for preliminary proceedings, under appeal to the panel",
    why := "whether a milder measure is enough depends on the case" }

/-! ## The federal norms -/

/-- The reason of čl. 146 st. 1 a). -/
def reasonA (s : Case) : Prop := s.inHiding = true ∨ riskOfFlight.Holds s

/-- 'bilo koji razlog predviđen u članu 146.': c) only for offences with three years or more, d) only with ten years or more. -/
def anyReason (s : Case) : Prop :=
  reasonA s ∨ obstruction.Holds s ∨ (repetition.Holds s ∧ 3 ≤ s.maxSentence) ∨ (publicOrder.Holds s ∧ 10 ≤ s.maxSentence)

/-- ZKP čl. 153 st. 1 (quoted above). Conditions encoded: grounds for suspicion and any reason of čl. 146. No approval is among them.
The duty to bring the person before the prosecutor within 24 hours binds what follows and is not a condition of the arrest. -/
def policeArrest : Norm Case Measure :=
  { source := procedureSource "čl. 153 st. 1"
    enacted := 20030801
    scope := fun s => groundsForSuspicion.Holds s ∧ anyReason s
    deontic := .permission fun _ m => m = .arrest }

/-- ZKP čl. 146 st. 1 with čl. 145 st. 1, 2 and čl. 148 st. 1 (quoted above). Conditions encoded: reasonable suspicion, any reason of
čl. 146, necessity, the prosecutor's motion, and the hearing of the suspect except in the case of point a). -/
def courtDetention : Norm Case Measure :=
  { source := procedureSource "čl. 146 st. 1, 148 st. 1"
    enacted := 20030801
    scope := fun s => reasonableSuspicion.Holds s ∧ anyReason s ∧ necessity.Holds s ∧ s.motion = true ∧ (s.heard = true ∨ reasonA s)
    deontic := .permission fun _ m => m = .detention }

/-! ## The canton's Constitution -/

/-- Ustav HNK čl. 34 st. 2 (quoted above). Conditions encoded: a deputy, no approval of the Assembly. It makes no difference whether the
act was done in office: only st. 1 speaks of acts in office. -/
def approvalNeeded : Norm Case Measure :=
  { source := constitutionSource "čl. 34 st. 2"
    enacted := 19961223
    scope := fun s => s.deputy = true ∧ s.approved = false
    deontic := .duty fun _ m => m = .atLiberty }

/-! ## The conflict -/

/-- A deputy is suspected of taking a bribe that has nothing to do with the work of the Assembly and is in hiding. The prosecutor moves for
detention, the court has heard the deputy; the Assembly has decided nothing. -/
def witness : Case :=
  { deputy := true, approved := false, inHiding := true, motion := true, heard := true, maxSentence := 5 }

theorem unsettled_arrest : ¬ Settled policeArrest approvalNeeded ∧ ¬ Settled approvalNeeded policeArrest :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

theorem unsettled_detention : ¬ Settled courtDetention approvalNeeded ∧ ¬ Settled approvalNeeded courtDetention :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The police find the deputy in hiding and have grounds for suspicion: čl. 153 st. 1 lets them take the deputy's liberty at once, and
Ustav HNK čl. 34 st. 2 forbids every authority in the Federation to do so before the Assembly approves. -/
theorem conflict (h : Determined [groundsForSuspicion] witness) : GenuineConflict policeArrest approvalNeeded :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨h _ (List.mem_singleton.2 rfl), Or.inl (Or.inl rfl)⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨.arrest, rfl, by decide⟩⟩,
    unsettled_arrest⟩

/-- The same for the court: on the prosecutor's motion it may order the deputy's detention. -/
theorem conflict_detention (hs : reasonableSuspicion.Holds witness) (hn : necessity.Holds witness) :
    GenuineConflict courtDetention approvalNeeded :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨hs, Or.inl (Or.inl rfl), hn, rfl, Or.inl rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨.detention, rfl, by decide⟩⟩,
    unsettled_detention⟩

/-! ## Controls -/

/-- With the Assembly's approval nothing collides. -/
theorem no_collision_approved (s : Case) (h : s.approved = true) : ¬ Collide policeArrest approvalNeeded s := by
  intro hc
  have := hc.2.1.1.2
  rw [h] at this
  cases this

/-- Nor for a person who is no deputy. -/
theorem no_collision_others (s : Case) (h : s.deputy = false) : ¬ Collide policeArrest approvalNeeded s := by
  intro hc
  have := hc.2.1.1.1
  rw [h] at this
  cases this

/-- The other reading of the law on immunity, čl. 8: the approval is one of the 'prethodne proceduralne zabrane' and is out of force. -/
def repealed : Exception Case :=
  { source := immunitySource "čl. 8", holds := fun _ => True }

/-- On that reading, if a federal law could end a provision of the canton's Constitution, nothing would be left to collide. -/
theorem no_collision_if_repealed (s : Case) :
    ¬ Collide policeArrest { approvalNeeded with exceptions := [repealed] } s :=
  not_collide_of_defeated_right ⟨repealed, by simp, trivial⟩

/-- Read as a clause of priority instead (čl. 5 and 8 name the norms to apply, the canton's text stands), the pair stays unsettled: such a
clause orders norms of one legal order and rank only. -/
theorem conflict_with_priority_clause (h : Determined [groundsForSuspicion] witness) :
    GenuineConflict { policeArrest with overrides := fun src => src.jurisdiction = .canton "Hercegovačko-neretvanski" } approvalNeeded :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨h _ (List.mem_singleton.2 rfl), Or.inl (Or.inl rfl)⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨.arrest, rfl, by decide⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- ZKP čl. 223 read by analogy: a missing approval that a constitution asks for also stops an arrest. -/
def approvalByAnalogy : Exception Case :=
  { source := procedureSource "čl. 223", holds := fun s => s.deputy = true ∧ s.approved = false }

/-- On that reading the federal law itself gives way. The words 'za krivično gonjenje' do not carry it. -/
theorem no_collision_if_223_extends (s : Case) :
    ¬ Collide { policeArrest with exceptions := [approvalByAnalogy] } approvalNeeded s := by
  intro hc
  exact hc.1.2 approvalByAnalogy (by simp) hc.2.1.1

end BihLaw.Findings.Bih1861
