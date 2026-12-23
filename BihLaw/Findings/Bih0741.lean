import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0741: remedy period of at least a year after the periodic check (Bosansko-podrinjski kanton Goražde Закон о високом образовању čl. 25 st. 2) vs withdrawal, or a remedy within at most six months (čl. 27 st. 1–2): settled by *lex specialis*

Rejected in MH-763, in the shape of BIH-0666 (Tuzlanski kanton).

Закон о високом образовању (Službene novine Bosansko-podrinjskog kantona Goražde 3/26; the Serbian edition, as adopted):
* čl. 25 ('Периодично утврђивање услова за рад') st. 1: 'Министарство најмање једанпут у три године утврђује да ли
  високошколска установа испуњава услове прописане овим законом.' St. 2: 'Ако Министарство утврди да високошколска
  установа, односно организациона јединица високошколске установе, не испуњава услове, одредиће рок за отклањање
  утврђених недостатака, који не може бити мањи од једне године.'
* čl. 27 ('Одузимање лиценце') st. 1: 'Ако се након издавања лиценце и почетка рада … утврди да је високошколска установа
  престала испуњавати прописане услове за рад … Министарство ће рјешењем одузети лиценцу.' St. 2: 'Ако су пропусти или
  недостаци отклоњиве природе, … Министарство може високошколској установи рјешењем наложити отклањање истих, одређујући
  истовремено примјерен рок за њихово отклањање, који не може бити дужи од шест мјесеци.'

Modelling choices.
* Situation: a licensed, working institution is found not to meet the conditions for its work. Such an institution met
  them when licensed (čl. 23), so it has 'ceased' to meet them (čl. 27) whenever it 'does not' (čl. 25). What varies is
  how this is established and whether the deficiency can be remedied. An institution licensed but not yet working, or
  licensed without ever meeting the conditions, is outside the type: čl. 27 st. 1 does not reach it, so nothing collides.
* čl. 25 st. 2 has two limbs, the institution and its organisational unit. Only the first meets čl. 27, which speaks of
  the institution, and only that limb is written here; the restriction sits in the situation type, so it does not make
  either norm look narrower. The other ground of čl. 27 st. 1 (the activity has stopped) is outside for the same reason.
* The channel decides the case. St. 2 of čl. 25 has no words limiting it to the check of st. 1, but it stands under the
  heading of the periodic check, and its 'утврди' takes up the 'утврђује' of st. 1; čl. 27 says only 'ако се … утврди',
  by any route: the Ministry's supervision (čl. 149) or an inspection report (čl. 149 st. 2, 4; čl. 150). Read without
  the link to st. 1, čl. 25 st. 2 would cover every finding of the Ministry and leave čl. 27 st. 2 next to nothing.
* Both provisions stand in one act of one date, so *lex posterior* does not order them.
-/

namespace BihLaw.Findings.Bih0741

/-- How the deficiency is established. -/
inductive Channel where
  /-- The Ministry's periodic check of čl. 25 st. 1. -/
  | periodicCheck
  /-- Any other way: inspection, a report, the institution's own notice. -/
  | other
  deriving Repr, DecidableEq

/-- A licensed, working institution found not to meet the conditions for its work. -/
structure Deficiency where
  channel : Channel
  /-- 'отклоњиве природе' (čl. 27 st. 2), as the Ministry establishes in the case. -/
  remediable : Bool
  deriving Repr

/-- What the Ministry does. -/
inductive Measure where
  /-- Withdraws the licence. -/
  | withdraw
  /-- Sets a period, in months, for remedying the deficiency. -/
  | remedy (months : Nat)
  deriving Repr, DecidableEq

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Закон о високом образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26",
    article := article }

/-- čl. 25 st. 2 with st. 1. Conditions encoded: the deficiency is established at the periodic check. Compliant: a remedy
period of at least one year. -/
def periodic : Norm Deficiency Measure :=
  { source := bpkSource "čl. 25 st. 2"
    scope := fun s => s.channel = .periodicCheck
    deontic := .duty fun _ m => ∃ n, m = .remedy n ∧ 12 ≤ n }

/-- čl. 27 st. 1–2. Conditions encoded: none beyond the situation type. Compliant: withdrawal, or, where the deficiency
can be remedied, a period of at most six months. -/
def licence : Norm Deficiency Measure :=
  { source := bpkSource "čl. 27 st. 1–2"
    scope := fun _ => True
    deontic := .duty fun s m => m = .withdraw ∨ (s.remediable = true ∧ ∃ n, m = .remedy n ∧ n ≤ 6) }

/-- The texts do collide: a remediable deficiency found at the periodic check. No measure meets both. -/
theorem collide : Collide periodic licence { channel := .periodicCheck, remediable := true } := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  rintro m ⟨⟨n, rfl, hn⟩, h | ⟨_, k, hk, hk6⟩⟩
  · cases h
  · cases hk
    omega

/-- čl. 25 st. 2 is strictly narrower: only the periodic check, against a finding made in any way. -/
theorem more_specific : MoreSpecific periodic licence :=
  ⟨fun _ _ => trivial, { channel := .other, remediable := true }, trivial, fun h => Channel.noConfusion h⟩

/-- *Lex specialis* settles the collision for čl. 25 st. 2: one act, no clause on priority. -/
theorem settled : Settled periodic licence :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict periodic licence :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled) h

end BihLaw.Findings.Bih0741
