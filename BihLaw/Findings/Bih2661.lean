import BihLaw.Findings.Bih2657

/-!
# BIH-2661: the head of a secondary school in Zeničko-dobojski kanton convicted of an offence punishable by three months of prison must be dismissed (Zakon o srednjoj školi čl. 145 st. 1 tač. c) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1934. The federal norm, the shape of the loss and the common questions (a measure a body must take as a legal consequence; deletion;
cantonal laws), with the readings not taken, are in `BihLaw/Findings/Bih2657.lean`.

**The cantonal law.** Zakon o srednjoj školi, Službene novine Zeničko-dobojskog kantona 9/17 (7. 8. 2017), in force on the eighth day after publication,
15. 8. 2017 (čl. 177).
* čl. 145 st. 1: 'Školski odbor je obavezan razriješiti direktora prije isteka mandata ako se utvrdi da: … c) je izrečena pravosnažna presuda ili mjera zbog
  počinjenog jednog ili više krivičnih djela za koja se odredbama važećeg krivičnog zakona može izreći kazna zatvora u trajanju od tri mjeseca i više'.
* čl. 4 st. 3: 'Srednja škola ima svojstvo pravnog lica.'
* čl. 120 st. 2: a worker sentenced to at least three months of prison for a listed offence is given notice. That is about employment; it does not
  speak of the head's mandate and is not at issue.

Modelling choices (beside those of BIH-2657).
* 'ako se utvrdi da': the board establishes a fact, that a final judgment exists. It weighs nothing, so this is no open term; in the situation the judgment
  is final and known.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih2661

open BihLaw Bih1792 Bih2657

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/17", article := article }

/-- ZDK čl. 145 st. 1 tač. c (quoted above). Conditions: head in office; an offence that can bring three months of prison or more; a final judgment or
measure. Compliant: the mandate is ended. -/
def head : Norm Person Measure := loss (cantonalSource "čl. 145 st. 1 tač. c") 20170815 Head 3 EndsMandate

/-- The witness in words: a head, an adult, is fined for theft (KZ čl. 286 st. 1, up to three years of prison) by a judgment that has just become final.
Čl. 145 st. 1 tač. c orders the board to dismiss them; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no end of a function follow a fine. -/
theorem conflict : GenuineConflict federal head :=
  ⟨_, head_genuineAt "Zeničko-dobojski" rfl (by decide) .fine trivial (by simp [Imposed])⟩

/-- The same head with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict federal head :=
  ⟨_, head_genuineAt "Zeničko-dobojski" rfl (by decide) .suspended trivial (by simp [Imposed])⟩

end BihLaw.Findings.Bih2661
