import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0199, cross-check (MH-459)

Second formalization, written without reading `BihLaw.Findings.Bih0199` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-penzijskom-i-invalidskom-osiguranju/`.

**The act.** Zakon o penzijskom i invalidskom osiguranju (Službeni glasnik Republike Srpske 134/11,
82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS),
105/24 (odluka Ustavnog suda RS); no official consolidated text). čl. 70, 71, 133 and 135 are as 134/11
enacted them; čl. 69 as 111/21 čl. 1 replaced it (corpus text, amendments applied by hand).

* čl. 135 st. 3: "Ako ostvaruje pravo u skladu sa članom 71. stav 9. ovog zakona, udovica ima pravo na
  porodičnu penziju od dana smrti osiguranika, odnosno korisnika penzije."
* čl. 71 st. 9: "Udovica ima pravo na porodičnu penziju i kad je dijete osiguranika, odnosno korisnika
  penzije rođeno nakon njegove smrti."
* čl. 133 st. 3: "Ako je zahtjev za ostvarivanje prava podnesen poslije isteka roka iz st. 1. i 2. ovog
  člana, pravo na porodičnu penziju član porodice ima od dana podnošenja zahtjeva i za tri mjeseca
  unazad ako su na taj dan ispunjeni uslovi za ostvarivanje prava."
* čl. 133 st. 1 and 2: the deadline "u roku od tri mjeseca od dana ispunjenja uslova" (after a deceased
  insured, after a pension beneficiary).
* čl. 69 (family members of a deceased insured who met the conditions for an old-age or invalidity
  pension, or of a deceased old-age or invalidity pensioner), čl. 70 t. a) (the spouse, "udovica").

**The collision.** An insured worker who met the conditions for an old-age pension dies on 10 March;
his child is born on 1 August; his widow files for a family pension under čl. 71 st. 9 on 15 March of
the next year, long after three months from his death and from the birth. čl. 135 st. 3 gives her the
pension from the day of his death; čl. 133 st. 3 from the day of the request "i za tri mjeseca unazad",
i.e. from 15 December. One starting day cannot be both.

**Readings.**

* "rok iz st. 1. i 2." is three months "od dana ispunjenja uslova". Which day a widow of čl. 71 st. 9
  meets the conditions (the husband's death, since the right then runs from it, or the child's birth)
  the text does not say; the witness files more than three months after both, so it is late on either
  reading (`late_from_death`, `late_from_birth`). The situation carries the day the conditions were met
  as a field, constrained by neither norm.
* "za tri mjeseca unazad": the same day three calendar months before the request.
* "ako su na taj dan ispunjeni uslovi": the conditions still hold on the day of the request (the widow
  of the witness is still a widow and the child alive): a flag, true in the witness.
* čl. 135 st. 3 says "od dana smrti" without any condition on when the request is filed; čl. 133 st. 3
  speaks of every "član porodice" and has no exception for the widow of čl. 71 st. 9. Neither refers to
  the other or has a priority clause. Their conditions cross: a widow of čl. 71 st. 9 who files in time
  falls only under čl. 135 st. 3, a late child only under čl. 133 st. 3, so *lex specialis* does not order
  them. That čl. 135 st. 3 only says from which day the right runs where the request is timely is a
  reading the text does not make.
* The deceased's qualification under čl. 69 and the member's own conditions are encoded alike in both
  norms.
-/

namespace BihLaw.Findings.Bih0199CrossCheck

open BihLaw

/-- A calendar day as a month index (months counted from a fixed epoch) and the day of that month. -/
structure MDate where
  month : Nat
  day : Nat
  deriving Repr, DecidableEq

/-- `a` is strictly later than `b`. -/
def MDate.after (a b : MDate) : Prop := b.month < a.month ∨ (a.month = b.month ∧ b.day < a.day)

def MDate.addMonths (a : MDate) (k : Nat) : MDate := { a with month := a.month + k }

def MDate.subMonths (a : MDate) (k : Nat) : MDate := { a with month := a.month - k }

/-- Who claims the family pension. -/
inductive Member where
  | widow
  | widower
  | child
  | parent
  | other
  deriving Repr, DecidableEq

structure Situation where
  /-- the deceased falls under čl. 69: an insured who met the conditions for an old-age or invalidity
  pension on the day of death, or an old-age or invalidity pensioner -/
  deceasedQualifies : Bool
  member : Member
  /-- the claimant meets the conditions for a family pension (čl. 70–78) on the day of the request -/
  conditionsHoldAtRequest : Bool
  /-- the widow claims under čl. 71 st. 9: the deceased's child was born after his death -/
  childBornAfterDeath : Bool
  death : MDate
  /-- the day the conditions for the right were met -/
  conditionsMet : MDate
  requestFiled : MDate
  deriving Repr, DecidableEq

/-- The day from which the family pension belongs. -/
structure Conduct where
  start : MDate
  deriving Repr, DecidableEq

def zpioSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- čl. 135 st. 3 with čl. 71 st. 9 and čl. 69: a widow ("udovica") who claims because the child of
the deceased insured or pensioner was born after his death. Duty: the pension belongs "od dana smrti
osiguranika, odnosno korisnika penzije". -/
def art135st3 : Norm Situation Conduct :=
  { source := zpioSrc "čl. 135 st. 3",
    enacted := 20120101,
    scope := fun s => s.deceasedQualifies = true ∧ s.member = .widow ∧ s.childBornAfterDeath = true,
    deontic := .duty fun s c => c.start = s.death }

/-- čl. 133 st. 3 with st. 1, 2 and čl. 69: a family member's request filed "poslije isteka roka iz
st. 1. i 2." (three months from the day the conditions were met), the conditions met on the day of
the request. Duty: the pension belongs "od dana podnošenja zahtjeva i za tri mjeseca unazad". -/
def art133st3 : Norm Situation Conduct :=
  { source := zpioSrc "čl. 133 st. 3",
    enacted := 20120101,
    scope := fun s => s.deceasedQualifies = true ∧ s.conditionsHoldAtRequest = true ∧
      s.requestFiled.after (s.conditionsMet.addMonths 3),
    deontic := .duty fun s c => c.start = s.requestFiled.subMonths 3 }

/-- The witness: death on day 10 of month 600, the child born on day 1 of month 605, the widow's
request on day 15 of month 612; the conditions taken as met at the birth. -/
def witness : Situation :=
  { deceasedQualifies := true, member := .widow, conditionsHoldAtRequest := true,
    childBornAfterDeath := true, death := ⟨600, 10⟩, conditionsMet := ⟨605, 1⟩,
    requestFiled := ⟨612, 15⟩ }

/-- The request is late counted from the husband's death. -/
theorem late_from_death : witness.requestFiled.after (witness.death.addMonths 3) := by
  unfold MDate.after MDate.addMonths witness; decide

/-- The request is late counted from the child's birth. -/
theorem late_from_birth : witness.requestFiled.after (witness.conditionsMet.addMonths 3) := by
  unfold MDate.after MDate.addMonths witness; decide

/-- The same widow filing two weeks after the birth: only čl. 135 st. 3. -/
def timelyWidow : Situation := { witness with requestFiled := ⟨605, 15⟩ }

/-- A child filing late: only čl. 133 st. 3. -/
def lateChild : Situation := { witness with member := .child, childBornAfterDeath := false }

theorem collide : Collide art135st3 art133st3 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, late_from_birth⟩,
    fun c ⟨h1, h2⟩ => by
      simp only [witness, MDate.subMonths] at h1 h2
      rw [h1] at h2; cases h2⟩

theorem not_specific_135_133 : ¬ MoreSpecific art135st3 art133st3 :=
  not_moreSpecific_of (t := timelyWidow) ⟨rfl, rfl, rfl⟩
    (fun ⟨_, _, h⟩ => by
      simp [timelyWidow, witness, MDate.after, MDate.addMonths] at h)

theorem not_specific_133_135 : ¬ MoreSpecific art133st3 art135st3 :=
  not_moreSpecific_of (t := lateChild) ⟨rfl, rfl, late_from_birth⟩
    (fun ⟨_, h, _⟩ => by simp [lateChild] at h)

theorem unsettled : ¬ Settled art135st3 art133st3 ∧ ¬ Settled art133st3 art135st3 :=
  unsettled_within_act_of_incomparable rfl not_specific_135_133 not_specific_133_135
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The child of a deceased insured is born after his death; his widow files for a family pension
under čl. 71 st. 9 more than three months after both the death and the birth. čl. 135 st. 3 has her
pension start on the day of his death, čl. 133 st. 3 three months before the request; no priority
rule of the act orders the two provisions. -/
theorem conflict : GenuineConflict art135st3 art133st3 :=
  ⟨witness, collide, unsettled⟩

/-- Control: where the request is filed within three months of the day the conditions were met,
čl. 133 st. 3 does not govern, so there is no collision. -/
theorem no_collision_if_timely (s : Situation) (h : ¬ s.requestFiled.after (s.conditionsMet.addMonths 3)) :
    ¬ Collide art135st3 art133st3 s := fun hc => h hc.2.1.1.2.2

end BihLaw.Findings.Bih0199CrossCheck
