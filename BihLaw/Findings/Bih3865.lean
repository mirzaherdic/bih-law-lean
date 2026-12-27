import BihLaw.Defeasible

/-!
# BIH-3865: release after 24 hours without a judge (SBK Zakon o unutarnjim poslovima čl. 32 st. 2) vs a prosecutor who has another 24 hours after the police's first 24 (FBiH Zakon o krivičnom postupku čl. 153)

Formalized in MH-2587.

**The cantonal law on internal affairs**:
* čl. 31 st. 2: 'Ovlaštene službene osobe ovlaštene su da u skladu sa zakonom privedu i zadrže u pritvoru osobe ukoliko postoji osnovana sumnja da je osoba počinila ili namjeravala počiniti krivično djelo.'
* čl. 32 st. 1: 'Policija može zadržati u pritvoru osobu radi izvođenja te osobe pred nadležna tijela pod osnovanom sumnjom da je ta osoba počinila krivično djelo zbog kojeg ona može biti zadržana u pritvoru u skladu sa Zakonom o kaznenom postupku.'
* čl. 32 st. 2: 'Policija će sve osobe pritvorene primjereno člancima 31 i 32 stavke 1 odmah izvesti pred suca koji će odrediti da li trebaju biti zadržane u pritvoru. Ukoliko je neka osoba u pritvoru 24 sata, a nije izvedena pred suca, policija će je osloboditi.'
* čl. 33 (as rewritten by 17/02 and 2/03): persons deprived of liberty under čl. 31 and 32 have the rights 'koja imaju u skladu sa Zakonom o kaznenom postupku Federacije Bosne i Hercegovine'. It secures rights of the person; it does not lengthen the detention.

**The criminal procedure law of the Federation** ("ZKP"), čl. 153:
* st. 1: 'Policijski organ može osobi oduzeti slobodu ako postoje osnovi sumnje da je ta osoba počinila krivično djelo i ako postoji bilo koji razlog predviđen u članu 146. ovog Zakona, ali je policijski organ dužan takvu osobu bez odlaganja,
  a najkasnije u roku od 24 sata sprovesti tužitelju.'
* st. 2: 'Izuzetno od stava (1) ovog člana, kada se radi o krivičnim djelima terorizma osoba se mora sprovesti tužitelju najkasnije u roku od 72 sata.'
* st. 4: a person not brought to the prosecutor in that time is released.
* st. 5: 'Tužitelj je dužan osobu kojoj je oduzeta sloboda ispitati bez odlaganja, a najkasnije u roku od 24 sata i u tom roku odlučiti da li će se osoba … pustiti na slobodu ili će dostaviti obrazloženi prijedlog za određivanje pritvora
  osiguravajući izvođenje osobe pred sudiju za prethodni postupak.'
* st. 6: the judge has 24 hours more for the decision. Left out of `federal`, which so says less than the law allows.

Modelling choices.
* **The federal norm is a permission** to keep the person deprived of liberty while its times run. St. 1 gives the police the power ('može'), st. 1, 2 and 5 end it. That the person may be kept until the prosecutor decides is an inference
  from st. 4 and 5: they order a release only when a time has passed or the prosecutor so decides.
* **'Bez odlaganja'** (st. 1 and 5) can end the time before the last hour. The texts give no measure, so it is an `OpenTerm` (`withoutDelay`) for ordinary offences. St. 2 has only the outer limit, so for terrorism nothing rests on it.
* **'U pritvoru' of the police.** Čl. 32 st. 2 speaks to the police and of the persons they hold. If the prosecutor, or another authority, takes the person over, čl. 32 st. 2 has nothing to say (`no_collision_if_taken_over`). The ZKP does not say where
  the person is kept while the prosecutor examines them; čl. 154 regulates only the detention a court ordered. So it is a fact of the situation (`heldByPolice`). In a terrorism case the police themselves may hold the person past 24 hours.
* **Is st. 2 subject to the ZKP?** čl. 31 st. 2 'u skladu sa zakonom', čl. 32 st. 1 'u skladu sa Zakonom o kaznenom postupku', čl. 33 tie the grounds, the manner and the person's rights to other laws. St. 2 has no such words and sets its own time. The other reading is a control (`settled_if_yields`).
* **Priority.** Two legal orders, so neither *specialis* nor *posterior* orders the norms, and no clause does. That the ZKP is later (1 August 2003) and that the cantonal words come from the time before it explain the clash and do not settle it.
-/

namespace BihLaw.Findings.Bih3865

/-- What the police know against the person. -/
inductive Suspicion where
  | none
  /-- 'osnovi sumnje' (ZKP čl. 153 st. 1) -/
  | grounds
  /-- 'osnovana sumnja' (cantonal law čl. 31, 32; ZKP čl. 146), the stronger one -/
  | wellFounded
  deriving DecidableEq, Repr

/-- A person the cantonal police arrested, looked at in a given hour. -/
structure Arrest where
  suspicion : Suspicion
  /-- a reason for detention of ZKP čl. 146 exists -/
  detentionReason : Bool
  /-- the offence is one of terrorism (ZKP čl. 153 st. 2) -/
  terrorism : Bool
  /-- full hours since the arrest -/
  hours : Nat
  /-- the hour in which the person was brought to the prosecutor; `none`: not yet -/
  toProsecutorAt : Option Nat
  /-- the prosecutor has decided to release the person (ZKP čl. 153 st. 5) -/
  prosecutorReleases : Bool
  /-- the person has been brought before a judge -/
  beforeJudge : Bool
  /-- the police hold the person ('u pritvoru' of čl. 32 st. 2) -/
  heldByPolice : Bool
  deriving DecidableEq, Repr

/-- What happens to the person in that hour. -/
inductive Conduct where
  | keptInDetention
  | released
  deriving DecidableEq, Repr

def cantonalSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article := "čl. 32 st. 2" }

def zkpSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- `Holds`: the police brought the person to the prosecutor, and the prosecutor has so far examined them, without delay. -/
def withoutDelay : OpenTerm Arrest :=
  { term := "bez odlaganja", source := zkpSource "čl. 153 st. 1, 5"
    decidedBy := "the judge for the preliminary proceedings who decides on the detention, and the court that hears a claim for compensation"
    why := "the law gives only the outer limit of 24 hours for each step and no measure of the delay inside it" }

/-- Cantonal law čl. 32 st. 2, second sentence (quoted above). Conditions: a person the police hold on a well-founded suspicion (čl. 31 st. 2, 32 st. 1), 24 hours in detention, not brought before a judge. Compliant: release. -/
def cantonal : Norm Arrest Conduct :=
  { source := cantonalSource
    scope := fun s => s.suspicion = .wellFounded ∧ s.heldByPolice = true ∧ 24 ≤ s.hours ∧ s.beforeJudge = false
    deontic := .duty fun _ c => c = .released }

/-- The hours in which the person must be brought to the prosecutor (ZKP čl. 153 st. 1, 2). -/
def deliveryLimit (s : Arrest) : Nat := if s.terrorism then 72 else 24

/-- The times of ZKP čl. 153 st. 1, 2 and 5 still run: not yet brought to the prosecutor and the limit not passed, or brought in time and the prosecutor's 24 hours not passed. -/
def TimeRuns (s : Arrest) : Prop :=
  match s.toProsecutorAt with
  | none => s.hours ≤ deliveryLimit s
  | some d => d ≤ deliveryLimit s ∧ d ≤ s.hours ∧ s.hours ≤ d + 24

/-- ZKP čl. 153 st. 1, 2 and 5 (quoted above). Conditions: grounds for suspicion and a reason of čl. 146; the times run; no delay, except where st. 2 sets only the outer limit (terrorism, before the prosecutor has the person); the prosecutor has
not decided on a release; no judge yet (from then on st. 6 and 7 govern). Allows: keeping the person deprived of liberty. -/
def federal : Norm Arrest Conduct :=
  { source := zkpSource "čl. 153 st. 1, 2, 5"
    scope := fun s => s.suspicion ≠ .none ∧ s.detentionReason = true ∧ TimeRuns s ∧ ((s.terrorism = true ∧ s.toProsecutorAt = none) ∨ withoutDelay.Holds s) ∧
      s.prosecutorReleases = false ∧ s.beforeJudge = false
    deontic := .permission fun _ c => c = .keptInDetention }

theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- An ordinary offence; brought to the prosecutor in hour 20; now hour 30, the person in the cells of the police. -/
def witness : Arrest := ⟨.wellFounded, true, false, 30, some 20, false, false, true⟩

/-- The witness in words: the police arrest a suspect who may flee, collect the evidence and bring them to the prosecutor in the 20th hour. The prosecutor waits for counsel and an interpreter and examines the suspect in the 30th hour; until then the
police keep the suspect in their cells. If all this was without delay, the ZKP lets the suspect be kept until the 44th hour. The cantonal law has the police release them at the 24th, since no judge has seen them. -/
theorem conflict (h : Determined [withoutDelay] witness) : GenuineConflict federal cantonal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, ⟨by decide, by decide, by decide⟩, Or.inr (h _ (List.mem_singleton.2 rfl)), rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩, .keptInDetention, rfl, fun h => Conduct.noConfusion h⟩, unsettled.2, unsettled.1⟩

/-- A terrorism case (FBiH criminal code čl. 201), hour 30, not yet brought to the prosecutor. -/
def terrorismWitness : Arrest := ⟨.wellFounded, true, true, 30, none, false, false, true⟩

/-- In a terrorism case the police may themselves hold the person for 72 hours before the prosecutor has them. Nothing rests on an open term or on who holds the person. -/
theorem conflict_terrorism : GenuineConflict federal cantonal :=
  ⟨terrorismWitness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, show 30 ≤ 72 by decide, Or.inl ⟨rfl, rfl⟩, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl⟩, .keptInDetention, rfl, fun h => Conduct.noConfusion h⟩, unsettled.2, unsettled.1⟩

/-! ## Controls -/

/-- If another authority has taken the person over, the cantonal law does not speak. -/
theorem no_collision_if_taken_over (s : Arrest) (h : s.heldByPolice = false) : ¬ Collide federal cantonal s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.1)

/-- If a judge sees the person before the 24 hours end, both laws are kept. -/
theorem no_collision_if_judge (s : Arrest) (h : s.beforeJudge = true) : ¬ Collide federal cantonal s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2.2.2)

/-- Nothing collides in the first 24 hours; the clash begins after them. -/
theorem no_collision_before_24 (s : Arrest) (h : s.hours < 24) : ¬ Collide federal cantonal s :=
  fun hc => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hc.2.1.1.2.2.1)

/-- The cantonal rule read as subject to the ZKP. -/
def cantonalYielding : Norm Arrest Conduct :=
  { cantonal with yields := fun src => src.act = "Zakon o krivičnom postupku Federacije Bosne i Hercegovine" }

/-- On that reading the ZKP prevails and there is no defect. -/
theorem settled_if_yields : Settled federal cantonalYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih3865
