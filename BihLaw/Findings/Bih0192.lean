import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0192: pensions acquired on 31 July 1998 increased by 10 % (FBiH ZPIO čl. 140 st. 2, rights acquired 'do 31.07.1998.') and by 5 % (čl. 140 st. 3, rights acquired 'od 31.07.1998.')

Zakon o penzijskom i invalidskom osiguranju (FBiH; Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25,
6/26; not an official consolidated text, the corpus's consolidation; čl. 140 the 13/18 text, changed by none of the
amending laws). In force on the eighth day after publication on 21 February 2018 (čl. 153), so on 1 March 2018.
Formalized in MH-134.

čl. 140 (heading 'Isplata penzija korisnicima koji ostvaruju pravo'), a transitional provision on rights acquired
under the earlier regulations:

* st. 1: 'Korisnicima prava iz penzijskog i invalidskog osiguranja, koji su prava ostvarili po propisima koji su
  primjenjivani do stupanja na snagu ovog zakona, ta prava se obezbjeđuju i dalje, u dostignutom iznosu …';
* st. 2: 'Korisnicima prava iz penzijskog i invalidskog osiguranja, koji su prava ostvarili do 31.07.1998. godine,
  zakonski iznos penzije se povećava za 10%, te se usklađuje sa posljednjim koeficijentom …';
* st. 3: 'Korisnicima prava iz penzijskog i invalidskog osiguranja, koji su prava ostvarili od 31.07.1998. godine do
  31.12.2007. godine, zakonski iznos penzije se povećava za 5%, te se usklađuje …'.

Modelling choices (the slots of `BihLaw.Patterns.ClassRule`, `docs/patterns.md`).
* Situation: a beneficiary whose right was acquired under the regulations applied before 1 March 2018 (st. 1, the
  common condition of the article), and the day the right was acquired, counted in days since 1 January 1970
  (unit: calendar day; 31 July 1998 is day 10 438, 31 December 2007 day 13 878, counted once with the Gregorian
  calendar).
* Conduct: the increase the insurer applies to the statutory amount ('zakonski iznos penzije'), in basis points
  (10 % is 1 000, 5 % is 500). 'Se povećava za 10%' fixes one value; so does 'za 5%'. Neither paragraph says the two
  increases add up, and an increase of 15 % (or 15,5 %) is neither the one nor the other.
* The ends of the classes. St. 3's 'od 31.07.1998.' is inclusive ('od x'). St. 2's 'do 31.07.1998.' is read inclusive
  (`Upper.atMost`), as st. 3's own 'do 31.12.2007.' must be read: otherwise a right acquired on 31 December 2007
  falls under neither paragraph, and the act has no later class. That is a reading; the exclusive reading
  (`Upper.below`) is proved free of the collision below (`no_collision_if_do_exclusive`).
* No priority clause: neither paragraph has an 'izuzetno' or 'osim ako', st. 1 decides neither amount, and the two
  classes cross (each holds days the other does not), so specialis does not apply; one act, so posterior does not.
-/

namespace BihLaw.Findings.Bih0192

open BihLaw BihLaw.Patterns

/-- A beneficiary of a pension acquired before the law, as the insurer sees the case under čl. 140. -/
structure Beneficiary where
  /-- The right was acquired under the regulations applied before this law's entry into force (čl. 140 st. 1). -/
  acquiredUnderEarlierRules : Bool
  /-- The day the right was acquired, in days since 1 January 1970. -/
  acquiredDay : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službene novine Federacije BiH 13/18, 90/21, 19/22, 47/24, 19/25, 6/26", article }

/-- The day the right was acquired, as a quantity of calendar days since 1 January 1970. -/
def day (b : Beneficiary) : Qty .calendarDay := ⟨b.acquiredDay⟩

/-- 31 July 1998: day 10 438 since 1 January 1970. -/
def jul31_1998 : Qty .calendarDay := ⟨10438⟩

/-- 31 December 2007: day 13 878 since 1 January 1970. -/
def dec31_2007 : Qty .calendarDay := ⟨13878⟩

/-- čl. 140 st. 2: "Korisnicima prava iz penzijskog i invalidskog osiguranja, koji su prava ostvarili do
31.07.1998. godine, zakonski iznos penzije se povećava za 10%, te se usklađuje sa posljednjim koeficijentom prije
stupanja na snagu ovog zakona i dalje će se usklađivati po odredbama ovog zakona."

Conditions encoded: a right acquired under the earlier regulations (st. 1), on a day up to and including 31 July
1998 ('do', read inclusive). Outcome: an increase of 10 %. -/
def tenPercent : ClassRule Beneficiary .calendarDay .basisPoint :=
  { source := src "čl. 140 st. 2", enacted := 20180301,
    conditions := fun b => b.acquiredUnderEarlierRules = true,
    measure := day,
    band := { upper := .atMost jul31_1998 },
    outcome := pct 10 }

/-- čl. 140 st. 3: "Korisnicima prava iz penzijskog i invalidskog osiguranja, koji su prava ostvarili od
31.07.1998. godine do 31.12.2007. godine, zakonski iznos penzije se povećava za 5%, te se usklađuje sa posljednjim
koeficijentom prije stupanja na snagu ovog zakona i dalje će se usklađivati po odredbama ovog zakona."

Conditions encoded: a right acquired under the earlier regulations (st. 1), on a day from 31 July 1998 up to and
including 31 December 2007. Outcome: an increase of 5 %. -/
def fivePercent : ClassRule Beneficiary .calendarDay .basisPoint :=
  { source := src "čl. 140 st. 3", enacted := 20180301,
    conditions := fun b => b.acquiredUnderEarlierRules = true,
    measure := day,
    band := { lower := .atLeast jul31_1998, upper := .atMost dec31_2007 },
    outcome := pct 5 }

/-- Witness: a pension acquired on 31 July 1998 under the regulations then in force. -/
def witness : Beneficiary := { acquiredUnderEarlierRules := true, acquiredDay := 10438 }

/-- A pension acquired on 1 January 1990: only st. 2. -/
def early : Beneficiary := { acquiredUnderEarlierRules := true, acquiredDay := 7305 }

/-- A pension acquired on 1 January 2000: only st. 3. -/
def later : Beneficiary := { acquiredUnderEarlierRules := true, acquiredDay := 10957 }

theorem collide : Collide tenPercent.toNorm fivePercent.toNorm witness :=
  ClassRule.collide
    (ClassRule.applies_of rfl ⟨trivial, Nat.le_refl _⟩ (fun _ h => nomatch h))
    (ClassRule.applies_of rfl ⟨Nat.le_refl _, by decide⟩ (fun _ h => nomatch h))
    (by decide)

/-- The witness in words: a beneficiary whose pension was acquired on 31 July 1998 under the regulations then in
force. 31 July 1998 is a day 'do 31.07.1998.' (st. 2, read inclusive, as st. 3 reads its own 'do') and a day 'od
31.07.1998. … do 31.12.2007.' (st. 3). St. 2 requires the insurer to increase the statutory amount by 10 %, st. 3 by
5 %; no amount is both. The two paragraphs are of one act with no clause on priority, and their classes cross (a
pension of 1990 falls only under st. 2, one of 2000 only under st. 3): no rule settles the collision. -/
theorem conflict : GenuineConflict tenPercent.toNorm fivePercent.toNorm :=
  genuine_of_one_act collide rfl (t₁ := early) (t₂ := later)
    ⟨rfl, trivial, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨rfl, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: read 'do 31.07.1998.' in st. 2 as exclusive ('until', not 'up to and including'), the two classes
are disjoint and the paragraphs never collide. The collision rests on the inclusive reading. -/
def tenPercentExclusive : ClassRule Beneficiary .calendarDay .basisPoint :=
  { tenPercent with band := { upper := .below jul31_1998 } }

theorem no_collision_if_do_exclusive (b : Beneficiary) :
    ¬ Collide tenPercentExclusive.toNorm fivePercent.toNorm b :=
  ClassRule.not_collide_of_disjoint (a := tenPercentExclusive) (b := fivePercent) (fun _ => rfl)
    (Band.halfOpen_disjoint _ _ jul31_1998) b

/-- The collision is confined to the one day: a pension acquired on 30 July 1998 or on 1 August 1998 falls under
one paragraph only. -/
theorem only_on_jul31 (b : Beneficiary) (h : Collide tenPercent.toNorm fivePercent.toNorm b) :
    b.acquiredDay = 10438 := by
  obtain ⟨⟨⟨_, _, h₂⟩, _⟩, ⟨⟨_, h₃, _⟩, _⟩, _⟩ := h
  have a : b.acquiredDay ≤ 10438 := h₂
  have c : 10438 ≤ b.acquiredDay := h₃
  omega

end BihLaw.Findings.Bih0192
