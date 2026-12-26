import BihLaw.Findings.Bih2657

/-!
# BIH-2660: the head of a preschool institution in Unsko-sanski kanton convicted of an offence punishable by three months of prison must be dismissed (Zakon o predškolskom odgoju i obrazovanju čl. 70 st. 1 tač. e) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1934. The federal norm, the shape of the loss and the common questions (a measure a body must take as a legal consequence; deletion;
cantonal laws), with the readings not taken, are in `BihLaw/Findings/Bih2657.lean`.

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju, Službeni glasnik Unsko-sanskog kantona 5/26 (10. 3. 2026), in force on the eighth day after
publication, 18. 3. 2026 (čl. 98).
* čl. 70 st. 1: 'Upravni odbor je obavezan razriješiti direktora prije isteka mandata ako: … e) je izrečena pravosnažna presuda ili mjera zbog počinjenog
  jednog ili više krivičnih djela za koja se prema odredbama važećeg Krivičnog zakona Bosne i Hercegovine … i Krivičnog zakona Federacije Bosne i
  Hercegovine … može izreći kazna zatvora u trajanju od tri mjeseca i više'. St. 2 and 3: if the board does not, the minister orders it and then
  dismisses the head.
* čl. 71 st. 1, 2: holders of leading posts and other staff against whom an indictment for such an offence was confirmed are suspended. St. 5: 'Licima iz
  stava (2) ovog člana koja su proglašena krivim za počinjenje krivičnog djela pravosnažnom presudom kojom im je izrečena kazna zatvora od tri mjeseca i
  više, predškolska ustanova je obavezna donijeti rješenje o prestanku radnog odnosa …'
* čl. 68 st. 1: 'Dužnost direktora prestaje: a) istekom mandata, b) na lični zahtjev - ostavkom, c) stjecanjem uvjeta za prestanak radnog odnosa,
  d) razrješenjem.'

**Does čl. 71 st. 5 replace čl. 70 st. 1 tač. e for the head? No.** Čl. 68 st. 1 keeps the two apart: the head's duty ends when the conditions for the end of
employment are met (tač. c, the case of čl. 71 st. 5) *and*, separately, by dismissal (tač. d, the case of čl. 70). Čl. 71 st. 5 says when the
employment must end; it does not say that a head convicted otherwise keeps the mandate. Čl. 70 st. 1 tač. e asks for the punishment the offence may
bring where čl. 71 st. 5, in the same law, asks for the punishment imposed: reading the second into the first would erase that difference. Both can be
obeyed at once (`articles_70_and_71_compatible`), so no rule of priority is called on. This is a reading of the act's structure; on the other one nothing
collides (`no_conflict_if_replaced`).

Modelling choices (beside those of BIH-2657).
* The board's decision needs the minister's consent (čl. 68 st. 5). KZ and the canton speak to the outcome, so the two are taken as one body.
* 'Krivičnog zakona Bosne i Hercegovine i Krivičnog zakona Federacije': an offence under either code. Each code punishes its own
  offences, so 'i' joins two sources of offences and does not ask for both at once. Only offences under the KZ of the Federation are modelled.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih2660

open BihLaw Bih1792 Bih2657

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article := article }

/-- USK čl. 70 st. 1 tač. e (quoted above). Conditions: head in office; an offence that can bring three months of prison or more; a final judgment or
measure. Compliant: the mandate is ended. -/
def head : Norm Person Measure := loss (cantonalSource "čl. 70 st. 1 tač. e") 20260318 Head 3 EndsMandate

/-- The witness in words: a head, an adult, is fined for theft (KZ čl. 286 st. 1, up to three years of prison) by a judgment that has just become final.
Čl. 70 st. 1 tač. e orders the board to dismiss them; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no end of a function follow a fine. -/
theorem conflict : GenuineConflict federal head :=
  ⟨_, head_genuineAt "Unsko-sanski" rfl (by decide) .fine trivial (by simp [Imposed])⟩

/-- The same head with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict federal head :=
  ⟨_, head_genuineAt "Unsko-sanski" rfl (by decide) .suspended trivial (by simp [Imposed])⟩

/-! ## Čl. 71 st. 5 beside čl. 70 st. 1 tač. e -/

/-- A prison sentence of at least three months, or long-term prison, was imposed. -/
def PrisonOfThreeMonths : Sanction → Prop
  | .prison m => 3 ≤ m
  | .longTermPrison => True
  | _ => False

/-- USK čl. 71 st. 5 with st. 2 and 1 (quoted above). Conditions: staff (a head included) with a confirmed indictment; an offence that can bring three months of
prison or more; a final judgment that imposes three months of prison or more; the conviction not deleted. Compliant: the employment is ended. -/
def employmentAfterPrison : Norm Person Measure :=
  { source := cantonalSource "čl. 71 st. 5"
    enacted := 20260318
    scope := fun p => IndictedWorker p ∧ 3 ≤ p.maxPrisonMonths ∧ PrisonOfThreeMonths p.conviction.sanction ∧ ¬ p.conviction.Deleted
    deontic := .duty fun _ m => EndsEmployment m }

/-- The two paragraphs never collide: ending the mandate and the employment obeys both, so neither has to give way. -/
theorem articles_70_and_71_compatible (p : Person) : ¬ Collide head employmentAfterPrison p :=
  fun ⟨_, _, h⟩ => h ⟨true, true, false⟩ ⟨rfl, rfl⟩

/-- After a fine čl. 71 st. 5 orders nothing: it leaves the head's mandate to čl. 70. -/
theorem article_71_silent_after_fine : ¬ employmentAfterPrison.applies (convictedOfTheft true .fine) :=
  fun h => h.1.2.2.1

/-- The reading not taken: čl. 71 st. 5 as the only rule on convicted heads, so that čl. 70 st. 1 tač. e applies only after three months of prison. -/
def headIfReplaced : Norm Person Measure :=
  { head with scope := fun p => head.scope p ∧ PrisonOfThreeMonths p.conviction.sanction }

/-- On that reading nothing collides with the KZ. -/
theorem no_conflict_if_replaced : ¬ GenuineConflict federal headIfReplaced := by
  rintro ⟨p, h, _⟩
  have hp : PrisonOfThreeMonths p.conviction.sanction := h.2.1.1.2
  refine no_collision_after_prison headIfReplaced ?_ h
  cases hs : p.conviction.sanction <;> simp_all [PrisonOfThreeMonths, Sanction.IsPrison]

end BihLaw.Findings.Bih2660
