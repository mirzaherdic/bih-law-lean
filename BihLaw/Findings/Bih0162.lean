import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0162 (rejected): work-injury wage compensation after 14 months of continuous incapacity: the employer pays until the insured is fit for work or invalidity is finally decided (ZZO čl. 58, čl. 36 tač. 4) vs a right only up to 14 months in the čl. 58 case (ZZO čl. 60 st. 2)

Zakon o zdravstvenom osiguranju (FBiH; Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18,
61/22; not an official consolidated text, the corpus's consolidation; čl. 36, 58 and 60 are 1997 texts untouched
by the amending acts). Examined in MH-432.

Čl. 58: 'Naknadu plaće zbod povrede na radu ili oboljenja od profesionalne bolesti obračunava i isplaćuje iz
svojih sredstava pravno, odnosno fizičko lice kod kojeg je zaposlen osiguranik, sve dok osiguranik nije radno
sposoban, odnosno do pravosnažnosti odluke nadležnog organa o utvrđivanju invalidnosti osiguranika, osim u slučaju
stečajnog postupka kada naknadu isplaćuje kantonalni zavod osiguranja.' Čl. 36 tač. 4 secures in work-injury cases
'naknada plaće za svo vrijeme trajanja bolovanja prouzrokovanog povredom na radu, odnosno oboljenjem od
profesionalne bolesti'. Čl. 60: after 12 months of sick leave the chosen doctor refers the insured to the pension
and invalidity body (st. 1); 'Osiguranik ima pravo na naknadu plaće na teret sredstava kantonalnog zavoda
osiguranja odnosno na teret sredstava pravnog ili fizičkog lica u slučaju iz člana 58. ovog zakona, do navršenih 14
mjeseci neprekidnog trajanja privremene spriječenosti za rad' (st. 2).

Read *a contrario*, čl. 60 st. 2 allows the employer not to pay after 14 months, where čl. 58 and čl. 36 tač. 4
oblige it to pay: the two collide (`collide_employer`, `collide_whole_sick_leave`). But čl. 60 st. 2 names the case
of čl. 58 expressly and adds one condition, the 14 completed months: its conditions are strictly narrower than
those of čl. 58, and narrower still than those of čl. 36 tač. 4. The three are provisions of one act, rank and
legal order with no clause on priority, so *lex specialis* settles the collision for čl. 60 st. 2 (`settled`), and
there is no genuine conflict in any situation (`no_genuine`). The act limits work-injury compensation elsewhere
too: after the end of employment, 'a ne duže od 12 mjeseci' (čl. 44 st. 2). Read without the *a contrario* step,
čl. 60 st. 2 is a mere grant and there is no collision at all. Either way the finding is no defect.

The fallback of čl. 60 st. 3 (the cantonal institute 'će i dalje isplaćivati' the compensation where the pension
body misses its 60-day term, and is refunded by that body) concerns the institute's own payments and is not part
of this finding.

Modelling choices.
* Situation: an employee continuously unfit for work after an injury at work or an occupational disease: the
  completed months of continuous incapacity, whether he is employed with a legal or natural person, whether he is
  fit for work again, whether a final decision on invalidity exists, whether the employer is in bankruptcy.
* Conduct: whether the compensation is paid for the period.
* Čl. 58's bankruptcy clause is an `Exception` (it moves the payer to the institute); it does not affect the
  comparison of conditions.
-/

namespace BihLaw.Findings.Bih0162

/-- An employee unfit for work after an injury at work or an occupational disease, at a point of the incapacity. -/
structure Case where
  /-- The incapacity is caused by an injury at work or an occupational disease (čl. 36, 58). -/
  workInjury : Bool
  /-- The insured is employed with a legal or natural person (čl. 58 'kod kojeg je zaposlen osiguranik'). -/
  employed : Bool
  /-- The insured is fit for work again (čl. 58 'sve dok osiguranik nije radno sposoban'; čl. 43 st. 2). -/
  fit : Bool
  /-- A final decision of the competent body establishing invalidity exists (čl. 58 'do pravosnažnosti odluke'). -/
  invalidityFinal : Bool
  /-- The employer is in bankruptcy proceedings (čl. 58 'osim u slučaju stečajnog postupka'). -/
  bankruptcy : Bool
  /-- Completed months of continuous temporary incapacity (čl. 60 st. 2 'do navršenih 14 mjeseci neprekidnog
  trajanja privremene spriječenosti za rad'). -/
  monthsCompleted : Nat
  deriving Repr

/-- Conduct: the wage compensation is paid for the period. -/
abbrev Paid := Bool

def source (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- The case of čl. 58: an injury at work or occupational disease of an employee, not yet fit for work, no final
decision on invalidity. -/
def ArticleFiftyEightCase (s : Case) : Prop :=
  s.workInjury = true ∧ s.employed = true ∧ s.fit = false ∧ s.invalidityFinal = false

/-- Čl. 58: "Naknadu plaće zbod povrede na radu ili oboljenja od profesionalne bolesti obračunava i isplaćuje iz
svojih sredstava pravno, odnosno fizičko lice kod kojeg je zaposlen osiguranik, sve dok osiguranik nije radno
sposoban, odnosno do pravosnažnosti odluke nadležnog organa o utvrđivanju invalidnosti osiguranika, osim u slučaju
stečajnog postupka kada naknadu isplaćuje kantonalni zavod osiguranja."

Conditions encoded: the case of čl. 58 (above). Exception: bankruptcy (the institute pays). Compliant: paid. -/
def employerPays : Norm Case Paid :=
  { source := source "čl. 58"
    scope := ArticleFiftyEightCase
    exceptions := [{ source := source "čl. 58", holds := fun s => s.bankruptcy = true }]
    deontic := .duty fun _ p => p = true }

/-- Čl. 36 tač. 4: "Kod povreda na radu, ili oboljenja od profesionalne bolesti, osiguranicima se obavezno
osigurava: … naknada plaće za svo vrijeme trajanja bolovanja prouzrokovanog povredom na radu, odnosno oboljenjem od
profesionalne bolesti."

Conditions encoded: sick leave caused by an injury at work or occupational disease, the insured not yet fit.
Compliant: paid. -/
def wholeSickLeave : Norm Case Paid :=
  { source := source "čl. 36 tač. 4"
    scope := fun s => s.workInjury = true ∧ s.fit = false
    deontic := .duty fun _ p => p = true }

/-- Čl. 60 st. 2 (a contrario): "Osiguranik ima pravo na naknadu plaće na teret sredstava kantonalnog zavoda
osiguranja odnosno na teret sredstava pravnog ili fizičkog lica u slučaju iz člana 58. ovog zakona, do navršenih
14 mjeseci neprekidnog trajanja privremene spriječenosti za rad."

Conditions encoded: the case of čl. 58, 14 months of continuous incapacity completed. Allowed: not paid. -/
def limit : Norm Case Paid :=
  { source := source "čl. 60 st. 2 (a contrario)"
    scope := fun s => ArticleFiftyEightCase s ∧ 14 ≤ s.monthsCompleted
    deontic := .permission fun _ p => p = false }

/-- The finding's witness: an employee injured at work, still unfit in month 15, no final decision on invalidity,
the employer not in bankruptcy. -/
def witness : Case :=
  { workInjury := true, employed := true, fit := false, invalidityFinal := false, bankruptcy := false,
    monthsCompleted := 14 }

/-- The same employee in month 4. -/
def early : Case := { witness with monthsCompleted := 3 }

theorem collide_employer : Collide limit employerPays witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, by decide⟩,
    ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, false, rfl, Bool.noConfusion⟩
  intro e he
  simp only [employerPays, List.mem_cons, List.mem_nil_iff, or_false] at he
  subst he
  simp [witness]

theorem collide_whole_sick_leave : Collide limit wholeSickLeave witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, false, rfl, Bool.noConfusion⟩

theorem limit_not_early : ¬ limit.scope early := fun ⟨_, h⟩ => absurd h (by decide)

/-- *Lex specialis* settles both collisions for čl. 60 st. 2: its conditions are those of čl. 58 plus the 14
completed months (strictly narrower than čl. 58, and than čl. 36 tač. 4), the provisions are of one act, and no
clause on priority points the other way. -/
theorem settled : Settled limit employerPays ∧ Settled limit wholeSickLeave :=
  ⟨settled_specialis_within_act rfl rfl rfl
      ⟨fun _ h => h.1, ⟨early, ⟨rfl, rfl, rfl, rfl⟩, limit_not_early⟩⟩
      (fun _ h => h) (fun _ h => h) (fun _ h => h),
    settled_specialis_within_act rfl rfl rfl
      ⟨fun _ h => ⟨h.1.1, h.1.2.2.1⟩, ⟨early, ⟨rfl, rfl⟩, limit_not_early⟩⟩
      (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- So there is no genuine conflict in any situation. -/
theorem no_genuine (s : Case) :
    ¬ GenuineConflictAt limit employerPays s ∧ ¬ GenuineConflictAt limit wholeSickLeave s :=
  ⟨not_genuine_of_settled (Or.inl settled.1), not_genuine_of_settled (Or.inl settled.2)⟩

end BihLaw.Findings.Bih0162
