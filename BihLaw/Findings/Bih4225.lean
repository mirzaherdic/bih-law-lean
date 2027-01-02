import BihLaw.Defeasible

/-!
# BIH-4225: extraordinary leave for a death in the family, prisoner who has not agreed to work: forbidden (RS house rules 58/20 čl. 58 st. 3) vs may be granted (RS law on the execution of sanctions čl. 141 st. 1 tač. 4, čl. 142 st. 5)

Formalized in MH-3681. Texts: the house rules from the page of the prison in Banja Luka, not the gazette page; the law is 63/18 with 55/23 and 29/26 applied in this project.

**The house rules**, čl. 58 st. 3: 'Затворенику који се није позитивно изјаснио за своје радно ангажовање не могу се одобравати погодности ван круга установе.' St. 4 excepts a prisoner whose lasting unfitness for work the prison's doctor has found.

**The law.** Čl. 141 st. 1: 'mogu se odobravati sljedeće pogodnosti koje se koriste van kruga Ustanove …: 4) vanredni dopust do sedam dana … u slučaju teške bolesti ili smrti člana porodice, elementarnih nepogoda ili teških socijalnih slučajeva'.
St. 2: tač. 4 'je vanredna pogodnost koja se odobrava samo u izuzetnim slučajevima'. St. 3 frees it from the classification group, čl. 142 st. 5 from the shares of the sentence and the opinions of st. 1 to 4. Čl. 142 st. 6: the papers on the reason are
enclosed. Work is for prisoners 'koji su pristali na radno angažovanje' (čl. 105 st. 1). Bars that stay: čl. 140 st. 5 to 10, 142 st. 9, 158 st. 8, 203 st. 4, 219 st. 2.

**Readings.**
* 'Погодности ван круга установе' covers the extraordinary leave: the law uses these words for the whole list of čl. 141 st. 1, and the house rules name that article in čl. 59 st. 1. Other reading: `no_collision_if_regular_only`.
* Čl. 140 st. 1 grants benefits 'za dobro ponašanje i zalaganje na radu kao i aktivno učešće u realizaciji programa postupanja'. The theorem reads this as the ground of the rewards; the ground of the extraordinary leave is the event in the family.
  For: čl. 141 st. 1 tač. 3 alone is 'isključivo kao nagrada', tač. 4 names events. Against: čl. 140 st. 1 speaks of all benefits, and čl. 142 st. 5 lifts only čl. 142 st. 1 to 4. If effort at work is a condition here too, the bar repeats the law: `no_collision_if_effort_required`.
* 'Izuzetni slučajevi' is left to the director: an open term.

**Priority.** A bylaw against the law it was made under (čl. 17 st. 2): the law prevails, and that does not cure the bylaw.
-/

namespace BihLaw.Findings.Bih4225

open BihLaw

inductive Benefit where
  /-- čl. 141 st. 1 tač. 1 to 3, 5 to 7 -/
  | regular
  /-- čl. 141 st. 1 tač. 4 -/
  | extraordinary
  deriving Repr, DecidableEq

/-- A prisoner whose request for a benefit outside the prison is decided. -/
structure Request where
  benefit : Benefit
  /-- grave illness or death of a family member, a natural disaster or a grave social case (čl. 141 st. 1 tač. 4) -/
  listedEvent : Bool
  /-- the papers on the reason are enclosed (čl. 142 st. 6) -/
  documented : Bool
  /-- has declared for work -/
  agreedToWork : Bool
  /-- lasting unfitness for work found by the prison's doctor (house rules čl. 58 st. 4) -/
  lastingUnfit : Bool
  /-- effort at work (čl. 140 st. 1) -/
  effortAtWork : Bool
  /-- a bar of the law itself: čl. 140 st. 5 to 10, 142 st. 9, 158 st. 8, 203 st. 4, 219 st. 2 -/
  barredByLaw : Bool
  deriving Repr

def rules (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о кућном реду за издржавање казне затвора", gazette := "Službeni glasnik Republike Srpske 58/20", article }

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske", gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

def exceptional : OpenTerm Request :=
  { term := "samo u izuzetnim slučajevima"
    source := law "čl. 141 st. 2"
    decidedBy := "the prison director or the person the director authorises"
    why := "the law lists the events but does not say when a case is exceptional" }

/-- Čl. 141 st. 1 tač. 4 with st. 2 and čl. 142 st. 5, 6 (quoted above). Conduct: whether the leave is granted. -/
def leave : Norm Request Bool :=
  { source := law "čl. 141 st. 1 tač. 4, čl. 142 st. 5"
    scope := fun s => s.benefit = .extraordinary ∧ s.listedEvent = true ∧ s.documented = true ∧ exceptional.Holds s
    exceptions := [{ source := law "čl. 140 st. 5 to 10, 142 st. 9, 158 st. 8, 203 st. 4, 219 st. 2", holds := fun s => s.barredByLaw = true }]
    deontic := .permission fun _ c => c = true }

/-- House rules čl. 58 st. 3, with st. 4 as its exception (quoted above). -/
def workBar : Norm Request Bool :=
  { source := rules "čl. 58 st. 3"
    scope := fun s => s.agreedToWork = false
    exceptions := [{ source := rules "čl. 58 st. 4", holds := fun s => s.lastingUnfit = true }]
    deontic := .duty fun _ c => c = false }

def witness : Request :=
  { benefit := .extraordinary, listedEvent := true, documented := true, agreedToWork := false, lastingUnfit := false, effortAtWork := false, barredByLaw := false }

/-- The witness in words: the mother of a prisoner has died and the death certificate is enclosed. The prisoner is fit for work and has not agreed to it. The director finds the case exceptional: the law lets the leave be granted, the house rules forbid it. -/
theorem conflict (h : Determined [exceptional] witness) : GenuineConflict leave workBar := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩, ?_⟩, ⟨rfl, ?_⟩, true, rfl, fun e => Bool.noConfusion e⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [leave, List.mem_singleton] at he
    subst he
    exact fun h => Bool.noConfusion h
  · intro e he
    simp only [workBar, List.mem_singleton] at he
    subst he
    exact fun h => Bool.noConfusion h

/-! ## Controls -/

/-- The reading not taken: effort at work (čl. 140 st. 1) is a condition of the extraordinary leave too. -/
def leaveForEffort : Norm Request Bool := { leave with scope := fun s => leave.scope s ∧ s.effortAtWork = true }

/-- On that reading nothing collides, as whoever has not agreed to work shows no effort at it. -/
theorem no_collision_if_effort_required (s : Request) (hw : s.agreedToWork = false → s.effortAtWork = false) : ¬ Collide leaveForEffort workBar s :=
  fun hc => Bool.noConfusion ((hw hc.2.1.1).symm.trans hc.1.1.2)

/-- The reading not taken: čl. 58 speaks of the regular benefits only. -/
def regularBar : Norm Request Bool := { workBar with scope := fun s => workBar.scope s ∧ s.benefit = .regular }

/-- On that reading nothing collides. -/
theorem no_collision_if_regular_only (s : Request) : ¬ Collide leave regularBar s :=
  fun hc => Benefit.noConfusion (hc.1.1.1.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih4225
