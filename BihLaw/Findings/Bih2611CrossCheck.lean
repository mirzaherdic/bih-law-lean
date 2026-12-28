import BihLaw.Defeasible

/-!
# BIH-2611, second formalization (MH-2748)

Written from the claim and the articles alone. The Council of Ministers' decision on travel to work calls every giving of false data, and
every failure to update data, a serious breach of official duties (čl. 6 st. 5). Zakon o radu u institucijama BiH lists the serious breaches
itself (čl. 60 st. 3) and leaves others only to a special law ("posebnim zakonom", tač. l); to a bylaw it leaves the minor ones (st. 4, 6).

What carries the result:

* **A bylaw against a law**: `unsettled_of_rank_ne`. No clause of either act gives way to the other.
* **The list is closed.** St. 3 says what serious breaches "su", without 'naročito', and its last item opens it to a special law only. St. 4
  gives the bylaw the minor breaches. An inference from these words: with an open list nothing would collide (`no_conflict_if_list_open`).
* **The decision is no special law.** It is a bylaw under the pay law, čl. 30 st. 2 ("način i postupak ostvarivanja prava") and čl. 41
  st. 2 ("detaljno urediti pravo na ostvarivanje naknada"). Neither the pay law nor čl. 50 st. 6 of the labour law ("Visina naknade")
  speaks of breaches of duty. If a bylaw under a special law counted, nothing would collide (`no_conflict_if_bylaw_counts`).
* **'Kršenje pravila radne discipline' (tač. i) is open.** Neither act says what these rules are, and whether data for an allowance fall
  under them is for the disciplinary commission. The theorem takes as a hypothesis that they do not in the witness situation;
  `no_collision_if_work_discipline` shows the other case. False data that are a criminal offence, an abuse of authority or a cause of
  greater damage may fall under tač. a), c) or g); the witness does not.
* **Fault** (st. 1) is a separate point that needs no open term: `conflict_without_fault`.
-/

namespace BihLaw.Findings.Bih2611CrossCheck

/-- Something an employed person did or failed to do about the data for the travel allowance. -/
structure Situation where
  /-- Employed in an institution of BiH (decision čl. 1, čl. 3 st. 1 "Zaposlenom u instituciji Bosne i Hercegovine"). -/
  inInstitution : Bool
  /-- Not a civil servant (labour law čl. 1 st. 2 tač. a). -/
  notCivilServant : Bool
  /-- Another law regulates the disciplinary liability of the service (police, indirect taxation). -/
  ownDisciplinaryLaw : Bool
  /-- "Dostavljanje neistinitih podataka". -/
  gaveFalseData : Bool
  /-- "neažuriranje podataka". -/
  didNotUpdateData : Bool
  /-- "relevantnih za ostvarivanje prava na naknadu troškova prijevoza na posao i prijevoza sa posla". -/
  relevantToAllowance : Bool
  /-- Čl. 60 st. 1: "kada je povreda rezultat njegove vlastite krivice". -/
  ownFault : Bool
  /-- St. 3 tač. a): a criminal offence or misdemeanour with harm to the employer's reputation that makes the employee unfit. -/
  offence : Bool
  /-- Tač. b): a state, military or official secret. -/
  secret : Bool
  /-- Tač. c): "zloupotreba ili prekoračenje službenih ovlaštenja". -/
  abuseOfAuthority : Bool
  /-- Tač. d): entrusted tasks not done, or done carelessly. -/
  tasksNeglected : Bool
  /-- Tač. e): activities that keep citizens or others from their rights with the employer. -/
  hindersCitizens : Bool
  /-- Tač. f): "bavljenje djelatnostima ili radom" against the employer's interests. -/
  contraryActivity : Bool
  /-- Tač. g): greater material damage, by intent or gross negligence. -/
  greaterDamage : Bool
  /-- Tač. h): unjustified absence of more than two days in a month. -/
  absence : Bool
  /-- Tač. j): entrusted tasks done late and in a disorderly way. -/
  tasksLate : Bool
  /-- Tač. k): improper behaviour towards citizens, colleagues and others. -/
  improperBehaviour : Bool
  /-- Tač. l): "svaka druga povreda koja se posebnim zakonom utvrdi kao teža povreda". -/
  bySpecialLaw : Bool
  /-- Čl. 97 st. 4 of the labour law: conduct in a strike, which the law itself calls a serious breach outside čl. 60. -/
  strikeBreach : Bool
  deriving Repr, DecidableEq

/-- How the employer and the disciplinary commission treat it. -/
structure Treatment where
  /-- As a serious breach of official duty (penalties of čl. 62 st. 1 tač. b, up to the end of employment). -/
  serious : Bool
  /-- The employee is held liable in disciplinary proceedings. -/
  liable : Bool
  deriving Repr, DecidableEq

def decision (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o visini, načinu i postupku ostvarivanja prava na naknadu za prijevoz na posao i prijevoz s posla u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 72/17, 61/22, 41/26", article }

def labour (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

/-- Čl. 60 st. 3 tač. i). -/
def workDiscipline : OpenTerm Situation :=
  { term := "kršenje pravila radne discipline", source := labour "čl. 60 st. 3 tač. i"
    decidedBy := "the disciplinary commission of the employer (čl. 61 st. 5), then the Court of BiH"
    why := "Neither the law nor the decision says what the rules of work discipline are, or whether data for an allowance fall under them." }

/-- Čl. 6 st. 5: "Dostavljanje neistinitih podataka ili neažuriranje podataka relevantnih za ostvarivanje prava na naknadu troškova
prijevoza na posao i prijevoza sa posla smatra se težom povredom službenih dužnosti i podliježe disciplinskoj i materijalnoj
odgovornosti." 'Ili': either is enough. No word on fault, on the amount or on the kind of employee. -/
def seriousByDecision : Norm Situation Treatment :=
  { source := decision "čl. 6 st. 5", enacted := 20170824
    scope := fun s => s.inInstitution = true ∧ (s.gaveFalseData = true ∨ s.didNotUpdateData = true) ∧ s.relevantToAllowance = true
    deontic := .duty fun _ c => c.serious = true ∧ c.liable = true }

/-- The persons the labour law governs here: čl. 1 st. 2 tač. a, "zaposlenika u institucijama Bosne i Hercegovine i njenim organima koji nisu
državni službenici". Civil servants (st. 3) and services with a disciplinary law of their own are left out: the claim is not about them. -/
def Governed (s : Situation) : Prop :=
  s.inInstitution = true ∧ s.notCivilServant = true ∧ s.ownDisciplinaryLaw = false

/-- An item of čl. 60 st. 3 other than i) and l) holds, or čl. 97 st. 4. -/
def ListedFact (s : Situation) : Prop :=
  s.offence = true ∨ s.secret = true ∨ s.abuseOfAuthority = true ∨ s.tasksNeglected = true ∨ s.hindersCitizens = true ∨
    s.contraryActivity = true ∨ s.greaterDamage = true ∨ s.absence = true ∨ s.tasksLate = true ∨ s.improperBehaviour = true ∨
    s.strikeBreach = true

/-- Čl. 60 st. 3: "Teže povrede službenih dužnosti su: a) … l) svaka druga povreda koja se posebnim zakonom utvrdi kao teža povreda"; st. 1:
liability is for "službenih dužnosti propisanih ovim zakonom"; st. 4: the rulebook lays down "lakše povrede". What is under no item, and
which no law calls serious, is not to be treated as a serious breach. Whether it is a minor one or none is left open. -/
def closedList : Norm Situation Treatment :=
  { source := labour "čl. 60 st. 1; čl. 60 st. 3; čl. 60 st. 4"
    scope := fun s => Governed s ∧ ¬ ListedFact s ∧ ¬ workDiscipline.Holds s ∧ s.bySpecialLaw = false
    deontic := .duty fun _ c => c.serious = false }

/-- A driver of a ministry, not a civil servant, moved closer to work and by slight negligence told the staff office some weeks later. The
allowance was a few marks too high. There is no offence, no greater damage and nothing about the driver's tasks. -/
def witness : Situation :=
  { inInstitution := true, notCivilServant := true, ownDisciplinaryLaw := false
    gaveFalseData := false, didNotUpdateData := true, relevantToAllowance := true, ownFault := true
    offence := false, secret := false, abuseOfAuthority := false, tasksNeglected := false, hindersCitizens := false
    contraryActivity := false, greaterDamage := false, absence := false, tasksLate := false, improperBehaviour := false
    bySpecialLaw := false, strikeBreach := false }

theorem unsettled : ¬ Settled seriousByDecision closedList ∧ ¬ Settled closedList seriousByDecision :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- **BIH-2611.** The driver of the witness situation did not update data relevant to the allowance: under the decision that is a serious
breach. No item of the law's list covers it, if it is no breach of the rules of work discipline (the hypothesis), and no special law calls
it serious: under the law it may not be treated as one. -/
theorem conflict (h : ¬ workDiscipline.Holds witness) : GenuineConflict seriousByDecision closedList :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, by simp [ListedFact, witness], h, rfl⟩,
      fun _ hc => Bool.noConfusion (hc.1.1.symm.trans hc.2)⟩,
    unsettled⟩

/-- The law is the norm to apply (*lex superior*). -/
theorem law_prevails (h : ¬ workDiscipline.Holds witness) : Prevails closedList seriousByDecision witness :=
  (superior_beats_posterior (a := closedList) (b := seriousByDecision) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, by simp [ListedFact, witness], h, rfl⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl, rfl⟩)).2

/-- Control: where the commission finds a breach of the rules of work discipline, the law calls it serious too, and nothing collides. -/
theorem no_collision_if_work_discipline {s : Situation} (h : workDiscipline.Holds s) : ¬ Collide seriousByDecision closedList s :=
  fun hc => hc.2.1.1.2.2.1 h

/-- The reading not taken: "posebnim zakonom" also takes in a bylaw issued under a special law, here čl. 6 st. 5 itself. -/
def listWithBylaws : Norm Situation Treatment :=
  { closedList with exceptions := [{ source := decision "čl. 6 st. 5", holds := seriousByDecision.scope }] }

theorem no_conflict_if_bylaw_counts : ¬ GenuineConflict seriousByDecision listWithBylaws :=
  fun ⟨_, h⟩ => h.1.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1.1

/-- The reading not taken: the list as examples, so that the law puts no limit on what else is treated as serious. -/
theorem no_conflict_if_list_open :
    ¬ GenuineConflict seriousByDecision { closedList with deontic := .duty fun _ _ => True } :=
  fun ⟨_, h⟩ => h.1.2.2 ⟨true, true⟩ ⟨⟨rfl, rfl⟩, trivial⟩

/-- Čl. 60 st. 1: "Zaposlenik će disciplinski odgovarati … kada je povreda rezultat njegove vlastite krivice": without fault, no disciplinary
liability. -/
def onlyForFault : Norm Situation Treatment :=
  { source := labour "čl. 60 st. 1", scope := fun s => Governed s ∧ s.ownFault = false
    deontic := .duty fun _ c => c.liable = false }

/-- A second collision, on the words of čl. 6 st. 5 without a condition of fault: the employee gave false data without fault (a mistake in
the residence register). It needs no open term. It is not the claim: 'podliježe disciplinskoj odgovornosti' may also be read as liability
under the law's own conditions, fault included, and then it is gone (`no_conflict_if_fault_understood`). -/
theorem conflict_without_fault : GenuineConflict seriousByDecision onlyForFault :=
  ⟨{ witness with gaveFalseData := true, didNotUpdateData := false, ownFault := false },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, rfl⟩,
      fun _ hc => Bool.noConfusion (hc.1.2.symm.trans hc.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 6 st. 5 read with the law's condition of fault. -/
def seriousWithFault : Norm Situation Treatment :=
  { seriousByDecision with scope := fun s => seriousByDecision.scope s ∧ s.ownFault = true }

theorem no_conflict_if_fault_understood : ¬ GenuineConflict seriousWithFault onlyForFault :=
  fun ⟨_, h⟩ => Bool.noConfusion (h.1.1.1.2.symm.trans h.1.2.1.1.2)

/-- The claim does not depend on that reading: the driver was at fault. -/
theorem conflict_with_fault (h : ¬ workDiscipline.Holds witness) : GenuineConflict seriousWithFault closedList :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inr rfl, rfl⟩, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl⟩, by simp [ListedFact, witness], h, rfl⟩,
      fun _ hc => Bool.noConfusion (hc.1.1.symm.trans hc.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2611CrossCheck
