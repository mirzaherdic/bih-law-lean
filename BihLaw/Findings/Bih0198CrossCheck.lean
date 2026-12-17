import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0198, cross-check (MH-459)

Second formalization, written without reading `BihLaw.Findings.Bih0198` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-penzijskom-i-invalidskom-osiguranju/`.

**The act.** Zakon o penzijskom i invalidskom osiguranju (Službeni glasnik Republike Srpske 134/11,
82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS),
105/24 (odluka Ustavnog suda RS); no official consolidated text). čl. 133 and 145 are as 134/11 enacted
them; čl. 69 as 111/21 čl. 1 replaced it, čl. 87 with 103/15 čl. 9 (which added st. 2), čl. 142 st. 1
with 103/15 čl. 15 (corpus text, amendments applied by hand).

* čl. 133 st. 1: "Pravo na porodičnu penziju iza umrlog osiguranika član porodice ima od dana kad su
  ispunjeni uslovi za ostvarivanje prava, pod uslovom da je zahtjev za ostvarivanje prava podnesen u
  roku od tri mjeseca od dana ispunjenja uslova."
* čl. 133 st. 2: "Pravo na porodičnu penziju iza korisnika prava član porodice ima od prvog dana
  narednog mjeseca od dana ispunjenja uslova za ostvarivanje prava pod uslovom da je zahtjev za
  ostvarivanje prava podnesen u roku od tri mjeseca od dana ispunjenja uslova."
* čl. 69: "Pravo na porodičnu penziju imaju članovi porodice umrlog osiguranika koji je na dan smrti
  ispunjavao uslove za starosnu ili invalidsku penziju i članovi porodice umrlog korisnika starosne ili
  invalidske penzije."
* čl. 142 st. 1: "Korisniku starosne ili invalidske penzije … koji stekne status osiguranika u
  obaveznom osiguranju, na njegov zahtjev će se odrediti novi iznos penzije …": a pensioner can be
  insured again and stays a pension beneficiary.
* čl. 87: "Pravo na penziju obezbjeđuje se nakon prestanka osiguranja." st. 2: for the insured of
  čl. 12, 13 and 14 (self-employed, religious officials, farmers) that sentence does not apply in the
  procedure for an old-age pension: they draw an old-age pension while insured.
* čl. 145 st. 2: "Penzija za mjesec u kome je nastupila smrt korisnika isplaćuje se članovima porodice
  umrlog korisnika za cijeli mjesec." (the reason st. 2 starts the family pension a month later; it
  does not change who falls under st. 1).
* čl. 9 (osiguranik: a person insured in compulsory or voluntary insurance), čl. 10, 12, 70 (members
  of the family), čl. 71 (widow).

**The collision.** A self-employed craftsman draws an old-age pension and stays insured as
self-employed (čl. 12 t. a), čl. 87 st. 2). He dies on the 10th of a month; his widow, 55 on that day,
meets the conditions for a family pension that day (čl. 71 st. 1 t. a)) and files on the 20th of the
same month. He died both an insured person who met the conditions for an old-age pension (he had one)
and a pension beneficiary. čl. 133 st. 1 gives her the family pension from the 10th (the day the
conditions were met), st. 2 from the first day of the next month. One starting day cannot be both.

**Readings.**

* "iza umrlog osiguranika" and "iza korisnika prava" are read by the definitions: osiguranik is whoever
  is insured (čl. 9), korisnik prava whoever draws a right; "korisnik prava" in a family-pension
  provision is read with čl. 69 as a beneficiary of an old-age or invalidity pension. Nothing in
  čl. 133 says the deceased is "osiguranik" only if not a beneficiary, or the reverse.
* čl. 69's condition on a deceased insured ("na dan smrti ispunjavao uslove za starosnu ili invalidsku
  penziju") is part of st. 1's scope; a pension beneficiary falls under čl. 69 by the second branch.
  The member's own conditions (čl. 70–78) are one flag, alike in both norms.
* "u roku od tri mjeseca od dana ispunjenja uslova": the request is timely when filed no later than the
  same day of the third month after (counted in calendar months, as months are counted in the general
  administrative procedure); the witness files ten days after, timely on any count.
* "od prvog dana narednog mjeseca od dana ispunjenja uslova": the first day of the month after the one
  in which the conditions were met.
* čl. 136 (several bases of a pension, the claimant chooses one) is about one person entitled to
  several pensions, not about one family pension after one deceased under two paragraphs; it does not
  order st. 1 and st. 2. Neither paragraph carves out the other's cases or has a priority clause; their
  conditions cross (an insured who never drew a pension falls only under st. 1, a pensioner who was no
  longer insured only under st. 2), so *lex specialis* does not order them.
-/

namespace BihLaw.Findings.Bih0198CrossCheck

open BihLaw

/-- A calendar day as a month index (months counted from a fixed epoch) and the day of that month. -/
structure MDate where
  month : Nat
  day : Nat
  deriving Repr, DecidableEq

/-- `a` is no later than `b`. -/
def MDate.le (a b : MDate) : Prop := a.month < b.month ∨ (a.month = b.month ∧ a.day ≤ b.day)

/-- The same day `k` months later. -/
def MDate.addMonths (a : MDate) (k : Nat) : MDate := { a with month := a.month + k }

/-- The first day of the next month. -/
def MDate.firstOfNext (a : MDate) : MDate := { month := a.month + 1, day := 1 }

/-- A family member claims a family pension after a deceased person. -/
structure Situation where
  /-- the deceased was insured (osiguranik, čl. 9) on the day of death -/
  deceasedInsured : Bool
  /-- on the day of death the deceased met the conditions for an old-age or invalidity pension (čl. 69) -/
  deceasedMetPensionConditions : Bool
  /-- the deceased was a beneficiary of an old-age or invalidity pension (korisnik prava, čl. 69) -/
  deceasedBeneficiary : Bool
  /-- the claimant is a member of the family meeting the conditions of čl. 70–78 -/
  memberMeetsConditions : Bool
  /-- the day the conditions for the right were met -/
  conditionsMet : MDate
  /-- the day the request was filed -/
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

/-- "zahtjev … podnesen u roku od tri mjeseca od dana ispunjenja uslova" -/
def timely (s : Situation) : Prop := s.requestFiled.le (s.conditionsMet.addMonths 3)

/-- čl. 133 st. 1 with čl. 69: after a deceased insured who on the day of death met the conditions
for an old-age or invalidity pension, a family member meeting the conditions, request "u roku od tri
mjeseca od dana ispunjenja uslova". Duty: the pension belongs "od dana kad su ispunjeni uslovi". -/
def st1 : Norm Situation Conduct :=
  { source := zpioSrc "čl. 133 st. 1",
    enacted := 20120101,
    scope := fun s => s.deceasedInsured = true ∧ s.deceasedMetPensionConditions = true ∧
      s.memberMeetsConditions = true ∧ timely s,
    deontic := .duty fun s c => c.start = s.conditionsMet }

/-- čl. 133 st. 2 with čl. 69: after a deceased beneficiary of an old-age or invalidity pension
("iza korisnika prava"), a family member meeting the conditions, request within three months. Duty:
the pension belongs "od prvog dana narednog mjeseca od dana ispunjenja uslova". -/
def st2 : Norm Situation Conduct :=
  { source := zpioSrc "čl. 133 st. 2",
    enacted := 20120101,
    scope := fun s => s.deceasedBeneficiary = true ∧ s.memberMeetsConditions = true ∧ timely s,
    deontic := .duty fun s c => c.start = s.conditionsMet.firstOfNext }

/-- The witness: an old-age pensioner insured again (self-employed, čl. 87 st. 2) dies on the 10th of
month 600; his widow meets the conditions that day and files on the 20th. -/
def witness : Situation :=
  { deceasedInsured := true, deceasedMetPensionConditions := true, deceasedBeneficiary := true,
    memberMeetsConditions := true, conditionsMet := ⟨600, 10⟩, requestFiled := ⟨600, 20⟩ }

/-- An insured who never drew a pension: only st. 1. -/
def insuredOnly : Situation := { witness with deceasedBeneficiary := false }

/-- A pensioner no longer insured: only st. 2. -/
def pensionerOnly : Situation := { witness with deceasedInsured := false }

theorem witness_timely : timely witness := by
  unfold timely MDate.le MDate.addMonths witness; decide

theorem collide : Collide st1 st2 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, witness_timely⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, witness_timely⟩,
    fun c ⟨h1, h2⟩ => by
      simp only [witness, MDate.firstOfNext] at h1 h2
      rw [h1] at h2; cases h2⟩

theorem not_specific_12 : ¬ MoreSpecific st1 st2 :=
  not_moreSpecific_of (t := insuredOnly) ⟨rfl, rfl, rfl, witness_timely⟩
    (fun ⟨h, _⟩ => by simp [insuredOnly] at h)

theorem not_specific_21 : ¬ MoreSpecific st2 st1 :=
  not_moreSpecific_of (t := pensionerOnly) ⟨rfl, rfl, witness_timely⟩
    (fun ⟨h, _⟩ => by simp [pensionerOnly] at h)

theorem unsettled : ¬ Settled st1 st2 ∧ ¬ Settled st2 st1 :=
  unsettled_within_act_of_incomparable rfl not_specific_12 not_specific_21
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A pensioner who was insured again dies; his widow meets the conditions on the day of death and
files in time. čl. 133 st. 1 (after a deceased insured) has her family pension start on the day of
death, st. 2 (after a pension beneficiary) on the first day of the next month; no priority rule of
the act orders the two paragraphs. -/
theorem conflict : GenuineConflict st1 st2 :=
  ⟨witness, collide, unsettled⟩

/-- The two starting days differ in every case both paragraphs govern: the clash does not depend on
the day of the month the deceased died. -/
theorem clash_whenever_both (s : Situation) (c : Conduct) :
    ¬ (c.start = s.conditionsMet ∧ c.start = s.conditionsMet.firstOfNext) := by
  intro ⟨h1, h2⟩
  rw [h1] at h2
  have := congrArg MDate.month h2
  simp [MDate.firstOfNext] at this

/-- Control: after a deceased who was not insured on the day of death, st. 1 does not govern, so
there is no collision. -/
theorem no_collision_if_not_insured (s : Situation) (h : s.deceasedInsured = false) :
    ¬ Collide st1 st2 s := fun hc => by
  have := hc.1.1.1
  rw [h] at this; cases this

end BihLaw.Findings.Bih0198CrossCheck
