import BihLaw.Findings.Bih2657

/-!
# BIH-2659: a worker or head of a secondary school in Unsko-sanski kanton convicted of an offence punishable by three months of prison must lose the employment or mandate (Zakon o srednjem obrazovanju čl. 135 st. 7, čl. 151 st. 1 tač. c) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a, b)

Formalized in MH-1934. The federal norm, the shape of the loss and the common questions (a measure a body must take as a legal consequence; deletion;
cantonal laws), with the readings not taken, are in `BihLaw/Findings/Bih2657.lean`.

**The cantonal law.** Zakon o srednjem obrazovanju, Službeni glasnik Unsko-sanskog kantona 29/25 (22. 12. 2025), in force on 1. 1. 2026 (čl. 198).
* čl. 135 st. 5: 'U slučaju kada je protiv lica iz stava (1) ovog člana [holders of leading posts, teaching, professional and other staff] potvrđena
  optužnica za krivična djela za koja se odredbama važećeg Krivičnog zakona Federacije Bosne i Hercegovine, a posebno za krivična djela protiv braka,
  porodice i mladeži te sve vidove teških krivičnih djela, kao i djela za koje se može izreći kazna zatvora u trajanju od tri mjeseca i više, škola je
  obavezna donijeti odluku o suspenziji …' St. 7: 'Licima iz stava (5) ovog člana kojima je izrečena osuđujuća pravosnažna presuda ili mjera zbog
  počinjenog jednog ili više krivičnih djela iz stava (5) ovog člana škola je obavezna donijeti rješenje o prestanku radnog odnosa …'
* čl. 151 st. 1: 'Školski odbor je obavezan razriješiti direktora prije isteka mandata ako: … c) je izrečena osuđujuća pravosnažna presuda ili mjera
  zbog počinjenog jednog ili više krivičnih djela za koja se, prema odredbama važećeg Krivičnog zakona Bosne i Hercegovine i Krivičnog zakona
  Federacije Bosne i Hercegovine, može izreći kazna zatvora u trajanju od tri mjeseca i više'. St. 2 and 3: if the board does not, the minister orders
  it and then dismisses the head.

Modelling choices (beside those of BIH-2657).
* St. 5 is broken as printed. Three groups of offences are named: against marriage, family and youth; 'teška krivična djela'; and those that can bring three
  months of prison or more. Only the last is modelled (the first two are left out, in favour of no conflict); theft is in it.
* 'Krivičnog zakona Bosne i Hercegovine i Krivičnog zakona Federacije': an offence under either code. Each code punishes its own
  offences, so 'i' joins two sources of offences and does not ask for both at once. Only offences under the KZ of the Federation are modelled.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih2659

open BihLaw Bih1792 Bih2657

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article := article }

/-- USK čl. 135 st. 7 with st. 5 and 1 (quoted above). Conditions: a school worker (or holder of a leading post employed there) with a confirmed indictment; an
offence that can bring three months of prison or more; a final judgment or measure. Compliant: the employment is ended. -/
def worker : Norm Person Measure := loss (cantonalSource "čl. 135 st. 7") 20260101 IndictedWorker 3 EndsEmployment

/-- USK čl. 151 st. 1 tač. c (quoted above). Conditions: head in office; an offence that can bring three months of prison or more; a final judgment or measure.
Compliant: the mandate is ended. -/
def head : Norm Person Measure := loss (cantonalSource "čl. 151 st. 1 tač. c") 20260101 Head 3 EndsMandate

/-- The witness in words: a teacher, an adult, is fined for theft (KZ čl. 286 st. 1, up to three years of prison) by a judgment that has just become final.
čl. 135 st. 7 orders the school to end the employment; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. b lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict federal worker :=
  ⟨_, worker_genuineAt "Unsko-sanski" rfl (by decide) .fine trivial (by simp [Imposed])⟩

/-- The same teacher with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict federal worker :=
  ⟨_, worker_genuineAt "Unsko-sanski" rfl (by decide) .suspended trivial (by simp [Imposed])⟩

/-- A head fined for theft: the board must dismiss them; KZ čl. 118 st. 1 tač. a and čl. 117 st. 2 exclude it. -/
theorem conflict_head : GenuineConflict federal head :=
  ⟨_, head_genuineAt "Unsko-sanski" rfl (by decide) .fine trivial (by simp [Imposed])⟩

end BihLaw.Findings.Bih2659
