import BihLaw.Findings.Bih2177
import BihLaw.Findings.Bih2197

/-!
# BIH-2199: a person convicted of a listed offence may not be appointed head of a preschool institution, nor one convicted of an offence that makes them unworthy be chosen as preschool teacher, without a limit of time (Tuzlanski kanton, Zakon o predškolskom odgoju i obrazovanju čl. 68 st. 2 tač. f, čl. 48 st. 5) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1598, with the shared model of BIH-1792 (federal norms, common questions, priority, readings not taken), the shape of BIH-2197 for the head
(`BihLaw/Findings/Bih2197.lean`) and that of BIH-2177 for the teacher (`BihLaw/Findings/Bih2177.lean`: a bar after an offence judged to make the person unfit).

**The cantonal law.** Закон о предшколском одгоју и образовању, Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25. Čl. 57a and
čl. 68 st. 2 are the text of 5/22 (31. 3. 2022; its čl. 12 and 15), in force on the eighth day after publication, 8. 4. 2022. Čl. 48 st. 5 is older, in the
text of 10/20; its date is not in the corpus (`enacted` 0, not given).
* čl. 68 st. 2: 'Za ravnatelja predškolske ustanove ne može biti imenovana osoba: a) koja je, sukladno članku 57a. ovog zakona, nepodobna za rad s djecom, …
  f) koja je pravomoćno osuđena za neko od kaznenih djela iz članka 57a. stavak (1) ovog zakona, …'
* čl. 57a st. 1: 'Za rad sa djecom nepodobna je osoba koja je pravomoćnom presudom osuđena na kaznu zatvora za kazneno djelo protiv …', the kinds of
  čl. 87 st. 1 of the primary schools law, '… osim ako je nastupila rehabilitacija po posebnom zakonu.'
* čl. 48 st. 5: 'За одгајатеља не може бити изабрано лице које је правоснажно осуђено за кривично дјело које га чини недостојним за обављање послова и радних
  задатака предшколског образовања.'

**The head** (`conflict`, `conflict_after_fine`; no open term). The limits of čl. 57a and item f: as in BIH-2197. 5/22 wrote čl. 57a and both items at once, and
gave item a the whole rule and item f only its offences. If both limits are read into item f, nothing collides (`Bih2197.no_collision_if_limits_read_in`).

**The teacher** (`conflict_teacher`, `conflict_teacher_after_fine`). Which offence makes a person unworthy is an open term; the law names no body for it, so the
institution that chooses the teacher judges. The theorems hold only if the offence of the witness is judged so. Čl. 57a st. 1, later and more precise, says who is
unfit for work with children and excepts the rehabilitated; čl. 48 st. 5 neither refers to it nor was changed by 5/22. An institution that fills 'недостојним'
with čl. 57a st. 1 finds nobody unworthy whom KZ has freed, and nothing collides (`Bih2177.no_collision_if_judged_within_limits`). This half is therefore the
weaker one.
-/

namespace BihLaw.Findings.Bih2199

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о предшколском одгоју и образовању",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 5/22, 5/25, 18/25", article := article }

/-! ## The head -/

/-- TK čl. 68 st. 2 tač. f (quoted above), on its words. Conditions: to be appointed head of a preschool institution; a final conviction for an offence of the
kinds čl. 57a st. 1 lists. -/
def cl68f : Norm Bih2197.Candidate Decision := Bih2197.headBar (cantonalSource "čl. 68 st. 2 tač. f") 20220408 false

/-- The witness in words: a person sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction, meets every other condition and applies for head of a preschool institution. The conviction is deleted only after 15 years, so item f bars them;
under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (Bih2197.onCandidate rehabilitation) cl68f :=
  Bih2197.head_after_prison true "Tuzlanski" rfl

/-- The commoner case: a teacher fined for light bodily injury paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine; item f bars
them. -/
theorem conflict_after_fine : GenuineConflict (Bih2197.onCandidate noConsequence) cl68f :=
  Bih2197.head_after_fine "Tuzlanski" rfl

/-! ## The teacher -/

/-- Unworthiness (čl. 48 st. 5). -/
def unworthy : OpenTerm Bih2177.Applicant :=
  { term := "кривично дјело које га чини недостојним за обављање послова и радних задатака предшколског образовања"
    source := cantonalSource "čl. 48 st. 5"
    decidedBy := "the preschool institution that chooses the teacher, under inspection and court review; the law names no body for it"
    why := "the paragraph names no offences and gives no measure of unworthiness" }

/-- TK čl. 48 st. 5 (quoted above). Conditions: to be chosen as preschool teacher; a final conviction; an offence that makes the person unworthy. -/
def cl48 : Norm Bih2177.Applicant Decision := Bih2177.judgedBar (cantonalSource "čl. 48 st. 5") 0 [.preschoolTeaching] unworthy

/-- The same person after prison applies as a preschool teacher, and the institution finds the offence makes them unworthy. Proved whether the bar is a legal
consequence or the institution's own decision. -/
theorem conflict_teacher (isConsequence : Bool) (h : Determined [unworthy] (Bih2177.injuryPrison .preschoolTeaching)) :
    GenuineConflict (Bih2177.onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) cl48 :=
  Bih2177.judged_after_prison isConsequence "Tuzlanski" rfl .preschoolTeaching (by decide) h

/-- The same after a fine for light bodily injury, on the reading that the bar is a legal consequence. -/
theorem conflict_teacher_after_fine (h : Determined [unworthy] (Bih2177.injuryFine .preschoolTeaching)) :
    GenuineConflict (Bih2177.onApplicant noConsequence) cl48 :=
  Bih2177.judged_after_fine "Tuzlanski" rfl .preschoolTeaching (by decide) h

end BihLaw.Findings.Bih2199
