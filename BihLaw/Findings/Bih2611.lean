import BihLaw.Defeasible

/-!
# BIH-2611: data for the travel allowance not updated: a serious breach by a decision of the Council of Ministers (72/17 čl. 6 st. 5) vs serious breaches only those of the law or of a special law (state Zakon o radu u institucijama BiH čl. 60 st. 1, 3)

Formalized in MH-2666. The result rests on one open term.

**The decision** (Službeni glasnik BiH 72/17, 61/22, 41/26), čl. 6 st. 5: 'Dostavljanje neistinitih podataka ili neažuriranje podataka relevantnih za ostvarivanje prava na naknadu troškova prijevoza na posao i prijevoza sa posla smatra
se težom povredom službenih dužnosti i podliježe disciplinskoj i materijalnoj odgovornosti.' It covers every 'zaposleni u institucijama Bosne i Hercegovine' (čl. 1, čl. 3 st. 1). It names no intent, damage or benefit.

**The law** (Službeni glasnik BiH 26/04 to 88/23):
* čl. 60 st. 1: 'Zaposlenik će disciplinski odgovarati za povredu jedne ili više službenih dužnosti propisanih ovim zakonom, kada je povreda rezultat njegove vlastite krivice.'
* čl. 60 st. 3: 'Teže povrede službenih dužnosti su:' items a) to k), and 'l) svaka druga povreda koja se posebnim zakonom utvrdi kao teža povreda.' A further serious breach therefore needs a law.
* čl. 60 st. 4: the rulebook on disciplinary responsibility lays down the minor breaches ('utvrđuju se lakše povrede službene dužnosti'), not the serious ones.
* The class matters: another period for starting the procedure (čl. 61 st. 3), and penalties up to the end of employment instead of a reprimand (čl. 62 st. 1).
* čl. 1 st. 2 a: employees who are not civil servants. For civil servants (čl. 1 st. 3) the Zakon o državnoj službi čl. 54 has its own rule, whose st. 4 lets the Council of Ministers regulate the breaches in more detail: kept out.

**No law authorises the decision to add a serious breach.** Its preamble names čl. 50 st. 4 a) and st. 6 of the labour law (the amount) and čl. 41 of the pay law (st. 2: 'detaljno urediti pravo na ostvarivanje naknada'). None speaks of breaches of duty.

**The open term.** Item i) is 'kršenje pravila radne discipline', which the law does not define. If the body finds that leaving the data without update breaks those rules, the law itself makes it a serious breach and nothing collides
(`no_collision_if_discipline`). The theorem supposes it does not. The other items are given by facts, each taken wider than its words, so that the law's list is never read too narrowly (`Listed`).
-/

namespace BihLaw.Findings.Bih2611

open BihLaw

/-- What was wrong with the data for the allowance. -/
inductive DataFault where
  /-- 'neažuriranje podataka' -/
  | notUpdated
  /-- 'dostavljanje neistinitih podataka' -/
  | untrue
  /-- nothing -/
  | none
  deriving Repr, DecidableEq

/-- A person employed in an institution of BiH, reported for the data on the travel allowance; the body has to say what breach, if any, this is (čl. 61). -/
structure Case where
  /-- employed in an institution of BiH -/
  inInstitution : Bool
  /-- 'državni službenik' -/
  civilServant : Bool
  data : DataFault
  /-- the data are 'relevantni za ostvarivanje prava na naknadu' -/
  relevant : Bool
  /-- 'rezultat njegove vlastite krivice' -/
  ownFault : Bool
  /-- a): the act is any criminal offence or misdemeanour -/
  offence : Bool
  /-- b): it concerns a secret -/
  secret : Bool
  /-- c): official powers were used -/
  powersUsed : Bool
  /-- d), j): it was done in carrying out work entrusted to the employee -/
  entrustedWork : Bool
  /-- e), f): it is an activity or work of the employee beside the post -/
  otherActivity : Bool
  /-- g): it caused the employer any damage -/
  damage : Bool
  /-- h): absence from work -/
  absence : Bool
  /-- k): it is behaviour towards citizens, colleagues or others in performing the duty -/
  towardsPersons : Bool
  /-- l): a special law lays it down as a serious breach -/
  bySpecialLaw : Bool
  deriving Repr

/-- How the body classes what the employee did. -/
inductive Class where
  | noBreach
  | minor
  | serious
  deriving Repr, DecidableEq

def decisionSource : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Odluka o visini, načinu i postupku ostvarivanja prava na naknadu za prijevoz na posao i prijevoz s posla u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 72/17, 61/22, 41/26", article := "čl. 6 st. 5" }

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article }

/-- `Holds`: what the employee did breaks the rules of work discipline. -/
def discipline : OpenTerm Case :=
  { term := "kršenje pravila radne discipline", source := lawSource "čl. 60 st. 3 tač. i"
    decidedBy := "the first-instance disciplinary commission, on appeal the second-instance one"
    why := "the law does not say which rules are those of work discipline, or whether they include reporting data for an allowance" }

/-- Čl. 60 st. 3: the case may fall under an item of the law's list. Items a) to h) and k) are taken wider than their words. -/
def Listed (s : Case) : Prop :=
  s.offence = true ∨ s.secret = true ∨ s.powersUsed = true ∨ s.entrustedWork = true ∨ s.otherActivity = true ∨
    s.damage = true ∨ s.absence = true ∨ discipline.Holds s ∨ s.towardsPersons = true ∨ s.bySpecialLaw = true

/-- Decision čl. 6 st. 5 (quoted above). Conditions: an employee of an institution (čl. 1, 3 st. 1); untrue or not updated data; data relevant for the allowance. Compliant: it is classed as a serious breach. -/
def decision : Norm Case Class :=
  { source := decisionSource
    scope := fun s => s.inInstitution = true ∧ (s.data = .untrue ∨ s.data = .notUpdated) ∧ s.relevant = true
    deontic := .duty fun _ c => c = .serious }

/-- Law čl. 60 st. 1, 3 (quoted above). Conditions: an employee of an institution who is not a civil servant (čl. 1 st. 2 a). Compliant: a serious breach only for own fault and under an item of st. 3. -/
def law : Norm Case Class :=
  { source := lawSource "čl. 60 st. 1, 3"
    scope := fun s => s.inInstitution = true ∧ s.civilServant = false
    deontic := .duty fun s c => c = .serious → s.ownFault = true ∧ Listed s }

/-- A driver who moved farther from work, registered the new residence, and carelessly did not tell the institution. -/
def witness : Case :=
  { inInstitution := true, civilServant := false, data := .notUpdated, relevant := true, ownFault := true
    offence := false, secret := false, powersUsed := false, entrustedWork := false, otherActivity := false
    damage := false, absence := false, towardsPersons := false, bySpecialLaw := false }

theorem not_listed (h : ¬ discipline.Holds witness) : ¬ Listed witness := by
  intro hl
  simp only [Listed, witness, Bool.false_eq_true, false_or, or_false] at hl
  exact h hl

theorem unsettled : ¬ Settled decision law ∧ ¬ Settled law decision :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

/-- The witness in words: a driver of a ministry, not a civil servant, moves farther from work, registers the new residence in time, and through carelessness does not update the distance in the file on the allowance. The allowance paid is
lower than the one due, so the institution has no damage, and there is no offence. By the decision this must be classed as a serious breach. If it does not break the rules of work discipline, no item of čl. 60 st. 3 covers it, no special
law does, and the law does not let it be one. -/
theorem conflict (h : ¬ discipline.Holds witness) : GenuineConflict decision law :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ hc => not_listed h (hc.2 hc.1).2⟩,
    unsettled⟩

/-- The law is the norm to apply; that does not cure the decision. -/
theorem law_superior : PrevailsBy .superior law decision :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Controls -/

/-- Where the case is the employee's own fault and falls under an item of the law's list, nothing collides: both make it a serious breach. -/
theorem no_collision_if_listed (s : Case) (hf : s.ownFault = true) (hl : Listed s) : ¬ Collide decision law s :=
  fun hc => hc.2.2 .serious ⟨rfl, fun _ => ⟨hf, hl⟩⟩

/-- So nothing collides if the omission breaks the rules of work discipline (the main objection). -/
theorem no_collision_if_discipline (h : discipline.Holds witness) : ¬ Collide decision law witness :=
  no_collision_if_listed witness rfl (by simp [Listed, h])

/-- Nor for a false statement that is an offence. -/
theorem no_collision_if_offence (s : Case) (hf : s.ownFault = true) (ho : s.offence = true) : ¬ Collide decision law s :=
  no_collision_if_listed s hf (Or.inl ho)

/-- Civil servants are outside the law's norm as encoded. -/
theorem no_collision_civil_servant (s : Case) (h : s.civilServant = true) : ¬ Collide decision law s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- The reading not taken: 'posebnim zakonom' in item l) takes in a decision of the Council of Ministers. -/
def lawIfDecisionCounts : Norm Case Class :=
  { law with deontic := .duty fun s c => c = .serious → s.ownFault = true ∧ (Listed s ∨ decision.scope s) }

/-- On that reading only an employee without fault is left. -/
theorem no_collision_if_decision_counts (s : Case) (hf : s.ownFault = true) : ¬ Collide decision lawIfDecisionCounts s :=
  fun hc => hc.2.2 .serious ⟨rfl, fun _ => ⟨hf, Or.inr hc.1.1⟩⟩

end BihLaw.Findings.Bih2611
