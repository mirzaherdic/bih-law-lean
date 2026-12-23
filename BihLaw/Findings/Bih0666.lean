import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0666: remedy period of at least a year after the periodic check (TK Zakon o visokom obrazovanju čl. 26 st. 2) vs withdrawal, or a remedy within at most six months (čl. 28 st. 1–2): settled by *lex specialis*

Rejected in MH-735.

Zakon o visokom obrazovanju (Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje,
5/22, 11/22, 16/22, 5/25, 14/25):
* čl. 26 ('Periodično utvrđivanje uslova za rad') st. 1: 'Ministarstvo najmanje jedanput u pet godina utvrđuje da li
  visokoškolska ustanova ispunjava uslove propisane ovim zakonom.' St. 2: 'Ako Ministarstvo utvrdi da visokoškolska
  ustanova, odnosno organizaciona jedinica visokoškolske ustanove, ne ispunjava uslove odredit će rok za otklanjanje
  utvrđenih nedostataka, koji ne može biti manji od jedne godine.'
* čl. 28 ('Oduzimanje licence', as 16/22 čl. 7 worded it) st. 1: 'Ako se nakon izdavanja licence i početka rada … utvrdi
  da je visokoškolska ustanova prestala ispunjavati propisane uslove za rad … Ministarstvo će rješenjem oduzeti
  licencu.' St. 2: 'Ako su propusti ili nedostaci otklonjive prirode, … Ministarstvo može visokoškolskoj ustanovi
  rješenjem naložiti otklanjanje istih, određujući istovremeno primjeren rok za njihovo otklanjanje, koji ne može biti
  duži od šest mjeseci.'

Modelling choices.
* Situation: a licensed, working institution is found not to meet the conditions for its work. Such an institution met
  them when licensed (čl. 23, 24), so it has 'ceased' to meet them (čl. 28) whenever it 'does not' (čl. 26). What varies
  is how this is established and whether the deficiency can be remedied.
* čl. 26 st. 2 has two limbs, the institution and its organisational unit. Only the first meets čl. 28, which speaks of
  the institution, and only that limb is written here; the restriction sits in the situation type, so it does not make
  either norm look narrower. The other ground of čl. 28 st. 1 (the activity has stopped) is outside for the same reason.
* The channel decides the case. St. 2 of čl. 26 follows on the check of st. 1; čl. 28 says only 'ako se … utvrdi', by any
  route. Before 16/22 it began 'Ako se na osnovu inspekcijskog nadzora utvrdi' (21/21), and the two did not meet.
* Both provisions stand in one act, amendments included, so *lex posterior* does not order them.
-/

namespace BihLaw.Findings.Bih0666

/-- How the deficiency is established. -/
inductive Channel where
  /-- The Ministry's periodic check of čl. 26 st. 1. -/
  | periodicCheck
  /-- Any other way: inspection, a report, the institution's own notice. -/
  | other
  deriving Repr, DecidableEq

/-- A licensed, working institution found not to meet the conditions for its work. -/
structure Deficiency where
  channel : Channel
  /-- 'otklonjive prirode' (čl. 28 st. 2), as the Ministry establishes in the case. -/
  remediable : Bool
  deriving Repr

/-- What the Ministry does. -/
inductive Measure where
  /-- Withdraws the licence. -/
  | withdraw
  /-- Sets a period, in months, for remedying the deficiency. -/
  | remedy (months : Nat)
  deriving Repr, DecidableEq

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25",
    article := article }

/-- čl. 26 st. 2 with st. 1. Conditions encoded: the deficiency is established at the periodic check. Compliant: a remedy
period of at least one year. -/
def periodic : Norm Deficiency Measure :=
  { source := tkSource "čl. 26 st. 2"
    scope := fun s => s.channel = .periodicCheck
    deontic := .duty fun _ m => ∃ n, m = .remedy n ∧ 12 ≤ n }

/-- čl. 28 st. 1–2. Conditions encoded: none beyond the situation type. Compliant: withdrawal, or, where the deficiency
can be remedied, a period of at most six months. -/
def licence : Norm Deficiency Measure :=
  { source := tkSource "čl. 28 st. 1–2"
    scope := fun _ => True
    deontic := .duty fun s m => m = .withdraw ∨ (s.remediable = true ∧ ∃ n, m = .remedy n ∧ n ≤ 6) }

/-- The texts do collide: a remediable deficiency found at the periodic check. No measure meets both. -/
theorem collide : Collide periodic licence { channel := .periodicCheck, remediable := true } := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  rintro m ⟨⟨n, rfl, hn⟩, h | ⟨_, k, hk, hk6⟩⟩
  · cases h
  · cases hk
    omega

/-- čl. 26 st. 2 is strictly narrower: only the periodic check, against a finding made in any way. -/
theorem more_specific : MoreSpecific periodic licence :=
  ⟨fun _ _ => trivial, { channel := .other, remediable := true }, trivial, fun h => Channel.noConfusion h⟩

/-- *Lex specialis* settles the collision for čl. 26 st. 2: one act, no clause on priority. -/
theorem settled : Settled periodic licence :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict periodic licence :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled) h

end BihLaw.Findings.Bih0666
