import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0256 (rejected): a family pension after a deceased pensioner from the first day of the month after death (FBiH ZPIO čl. 108 st. 2) vs a right only when the widow turns 50 (čl. 70 st. 6)

Zakon o penzijskom i invalidskom osiguranju (FBiH; Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25,
6/26; not an official consolidated text, the corpus's consolidation). Čl. 4, 70, 108 and 110 are the 13/18 text,
unchanged by 90/21–6/26. In force on 1 March 2018 (čl. 153). Formalized in MH-464.

The norms. Čl. 108 (heading '(Momenat ostvarivanja prava na porodičnu penziju)') st. 2: 'Pravo na porodičnu penziju
iza umrlog korisnika prava član porodice stiče od prvog dana narednog mjeseca od dana smrti, pod uslovom da je zahtjev
za ostvarivanje prava podnesen u roku od tri mjeseca od dana ispunjenja uslova.' Čl. 70 (heading '(Uslovi za porodičnu
penziju udovice)') st. 6: 'Udovica koja do smrti supruga nije navršila 50 ali je imala navršenih 45 godina života ima
pravo na porodičnu penziju kad navrši 50 godina života.' Čl. 4 st. 2: 'Prava iz penzijskog i invalidskog osiguranja
ostvaruju se i koriste pod uslovima propisanim ovim zakonom.'

Read literally, čl. 108 st. 2 covers every family member of a deceased pensioner who files within three months of
meeting the conditions, whenever she meets them. For a widow aged 45 to 49 at the death, with no other basis in čl. 70,
it then gives the pension from the month after the death, years before čl. 70 st. 6 gives her any right
(`literal_collides`), and specialis does not settle it: the two provisions' conditions cross (`literal_unsettled`).

Why the candidate is rejected. The act reads čl. 108 st. 2 as fixing the moment from which a family member who has the
right at the death acquires it, not as a rule that backdates a right whose conditions are met later:

* čl. 110 st. 3 gives the one case of conditions met after a pensioner's death that the act backdates to the death, the
  mother of a child born after it (čl. 70 st. 8), an express rule: 'ima pravo na porodičnu penziju … prvog dana
  narednog mjeseca od dana smrti korisnika penzije, ukoliko je zahtjev podnijela u roku od tri mjeseca od dana rođenja
  djeteta.' If čl. 108 st. 2 already covered every later day of meeting the conditions, that half of čl. 110 st. 3 would
  repeat it word for word (the month after the death; three months from the day the conditions are met, the birth).
* čl. 70 st. 6 names the moment itself: the right arises 'kad navrši 50 godina života'. Read with čl. 4 st. 2, the
  widow has no right before then. A backdating reading would pay the widow of a pensioner for up to five years in
  which no condition of čl. 70 held, while the widow of a deceased insured person in the same position gets the pension
  only from her fiftieth birthday (čl. 108 st. 1, 'od dana kad su ispunjeni uslovi').
* čl. 108 st. 3, the late request, also gives the pension only 'ako su na taj dan ispunjeni uslovi'.

Read so (`Reading.rightAtDeath`), čl. 108 st. 2 governs only a family member who meets the conditions on the day of
death, and the widow of čl. 70 st. 6 never does: the two provisions never collide (`compatible`, `no_genuine`). The
widow's start day is then her fiftieth birthday, as čl. 70 st. 6 and čl. 112 say. The candidate's own counter-argument,
that the time limit of čl. 108 st. 2 runs 'od dana ispunjenja uslova', does not need a later day: the paragraph copies
the formula of st. 1, and for the family member it governs that day is the day of death.

Modelling choices.
* Situation: the widow of a man who has died (the other family members and the widower of čl. 71 are left out, for both
  norms alike); whether the deceased was a pension beneficiary; her age at the death; whether she meets a condition of
  čl. 70 other than reaching 50 on the day of death (st. 1 tač. b or c, st. 9) or later but before turning 50
  (st. 1 tač. b within the year, st. 7, st. 8, st. 9); whether her request was filed within three months of the day the conditions
  were met (the late request of čl. 108 st. 3 is left to that flag, for both norms alike); the first day of the month
  after the death and the day she turns 50, as day numbers from 1 January 2023.
* Conduct: the day from which the family pension runs.
-/

namespace BihLaw.Findings.Bih0256

/-- The widow of a deceased man, applying for a family pension. -/
structure Widow where
  /-- The deceased was a pension beneficiary ('korisnik prava', čl. 108 st. 2), not an insured person (st. 1). -/
  deceasedWasBeneficiary : Bool
  /-- Her age in whole years on the day of his death. -/
  ageAtDeath : Nat
  /-- On the day of death she meets a condition of čl. 70 other than her age: st. 1 tač. b (wholly unable to earn a
  living) or tač. c (children with a right to the family pension), st. 9 (the widow of a šehid or fallen defender,
  already 45). -/
  otherBasisAtDeath : Bool
  /-- After the death but before she turns 50 she comes to meet such a condition: st. 1 tač. b within a year, st. 7,
  st. 8 (a child born after the death; čl. 110 st. 3 gives its own start day), st. 9 on turning 45. -/
  otherBasisBefore50 : Bool
  /-- The request was filed within three months of the day the conditions were met (čl. 108 st. 1 and 2). -/
  timely : Bool
  /-- The first day of the month after the death (day number from 1 January 2023). -/
  firstDayAfterDeathMonth : Nat
  /-- The day she turns 50 (day number from 1 January 2023). -/
  fiftiethBirthday : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article }

/-- She meets the conditions of a family pension on the day of death: 50 or older then (čl. 70 st. 1 tač. a), or
another condition of čl. 70 met that day. -/
def MetAtDeath (w : Widow) : Prop := 50 ≤ w.ageAtDeath ∨ w.otherBasisAtDeath = true

/-- How čl. 108 st. 2 is read: on its words alone, or, with čl. 110 st. 3, čl. 70 st. 6 and čl. 4 st. 2, as fixing the
moment for a family member who has the right at the death. -/
inductive Reading where
  /-- Every family member of a deceased pensioner who files in time, whenever she meets the conditions. -/
  | literal
  /-- Only a family member who meets the conditions on the day of death. -/
  | rightAtDeath
  deriving Repr, DecidableEq

/-- čl. 108 st. 2: "Pravo na porodičnu penziju iza umrlog korisnika prava član porodice stiče od prvog dana narednog
mjeseca od dana smrti, pod uslovom da je zahtjev za ostvarivanje prava podnesen u roku od tri mjeseca od dana
ispunjenja uslova."

Conditions encoded: the deceased was a pension beneficiary; the request was filed within three months of the day the
conditions were met; on the reading `rightAtDeath`, also that she meets the conditions on the day of death. Compliant:
the pension runs from the first day of the month after the death. -/
def afterDeceasedBeneficiary (r : Reading) : Norm Widow Nat :=
  { source := src "čl. 108 st. 2"
    enacted := 20180301
    scope := fun w => w.deceasedWasBeneficiary = true ∧ w.timely = true ∧
      match r with
      | .literal => True
      | .rightAtDeath => MetAtDeath w
    deontic := .duty fun w start => start = w.firstDayAfterDeathMonth }

/-- čl. 70 st. 6: "Udovica koja do smrti supruga nije navršila 50 ali je imala navršenih 45 godina života ima pravo na
porodičnu penziju kad navrši 50 godina života." With čl. 4 st. 2 ("Prava … ostvaruju se i koriste pod uslovima
propisanim ovim zakonom"), the right does not run before she turns 50.

Conditions encoded: a widow aged at least 45 and under 50 at the death; no other condition of čl. 70 met on the day of
death or later before she turns 50 (otherwise that provision gives her the right earlier, and st. 6 does not stand in
its way). Compliant: the pension runs from no earlier than her fiftieth birthday. -/
def atFifty : Norm Widow Nat :=
  { source := src "čl. 70 st. 6"
    enacted := 20180301
    scope := fun w => 45 ≤ w.ageAtDeath ∧ w.ageAtDeath < 50 ∧
      w.otherBasisAtDeath = false ∧ w.otherBasisBefore50 = false
    deontic := .duty fun w start => w.fiftiethBirthday ≤ start }

/-- The candidate's witness: an old-age pensioner dies on 10 May 2023; his widow, 47 then, with no child and able to
work, turns 50 on 3 February 2026 (day 1129) and files on 20 March 2026, within three months of that day. The first
day of the month after the death is 1 June 2023 (day 151). -/
def witness : Widow :=
  { deceasedWasBeneficiary := true, ageAtDeath := 47, otherBasisAtDeath := false, otherBasisBefore50 := false,
    timely := true, firstDayAfterDeathMonth := 151, fiftiethBirthday := 1129 }

/-- Read on its words alone, čl. 108 st. 2 collides with čl. 70 st. 6 on the witness: 1 June 2023 is before
3 February 2026. -/
theorem literal_collides : Collide (afterDeceasedBeneficiary .literal) atFifty witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl⟩,
    fun start ⟨h₁, h₂⟩ => by
      have h₁' : start = 151 := h₁
      have h₂' : 1129 ≤ start := h₂
      omega⟩

/-- … and on that reading no priority rule settles it: one act, no clause on priority, and the conditions cross (a
widow of 60 falls under čl. 108 st. 2 only; the widow of a deceased insured person under čl. 70 st. 6 only). -/
theorem literal_unsettled :
    ¬ Settled (afterDeceasedBeneficiary .literal) atFifty ∧ ¬ Settled atFifty (afterDeceasedBeneficiary .literal) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with ageAtDeath := 60 }) ⟨rfl, rfl, trivial⟩
      (fun h => absurd h.2.1 (by decide)))
    (not_moreSpecific_of (t := { witness with deceasedWasBeneficiary := false }) ⟨by decide, by decide, rfl, rfl⟩
      (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On the act's reading, čl. 108 st. 2 governs only a widow who meets the conditions on the day of death, and the
widow of čl. 70 st. 6 does not: under 50 then, with no other basis. The two never govern the same widow. -/
theorem compatible (w : Widow) : ¬ Collide (afterDeceasedBeneficiary .rightAtDeath) atFifty w := by
  intro ⟨⟨⟨_, _, hmet⟩, _⟩, ⟨⟨_, hlt, hother, _⟩, _⟩, _⟩
  rcases hmet with hage | hbasis
  · omega
  · rw [hother] at hbasis; exact Bool.noConfusion hbasis

/-- So, on the act's reading, there is no genuine conflict in any situation. -/
theorem no_genuine (w : Widow) : ¬ GenuineConflictAt (afterDeceasedBeneficiary .rightAtDeath) atFifty w :=
  fun h => compatible w h.1

end BihLaw.Findings.Bih0256
