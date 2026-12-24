import BihLaw.Patterns.Numeric

/-!
# BIH-1700 (rejected): identity card after a change of name: replacement to be requested within 15 days (FBiH Zakon o ličnom imenu čl. 17 st. 3–4, čl. 22 tač. 2) vs within 60 days (state Zakon o ličnoj karti čl. 15 st. 2)

Formalized in MH-1250.

* Zakon o ličnom imenu (Službene novine Federacije BiH 7/12) čl. 17 st. 3: 'Lice koje je promijenilo lično ime ili samo ime ili
  samo prezime dužno je u roku od 15 dana od dana izvršenog upisa promjene u matične knjige podnijeti zahtjev za zamjenu
  ličnih isprava (lična karta, putna isprava, vozačka dozvola i druge isprave) nadležnom organu.' St. 4: if the person does not, the
  cantonal ministry annuls the decision that allowed the change. Čl. 22 tač. 2 fines the same omission.
* Zakon o ličnoj karti državljana BiH (Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12) čl. 15 st. 2: 'U
  okolnostima predviđenim u članu 13. tač. 2. i 3. ovog zakona, imalac lične karte dužan je da podnese zahtjev za zamjenu lične
  karte u roku od 60 dana od nastanka razloga za njenu zamjenu.' Čl. 13 tač. 3: 'ako je došlo do promjene podataka koji su o
  imaocu lične karte navedeni u ličnoj karti'. Čl. 15 st. 5: without a request in that time the card stops being valid.

**Why it is no defect.** Both articles oblige the same person to do the same thing by a last day. A request within 15 days
honours both, in every situation (`no_collision`). The state article is worded as a duty ('dužan je da podnese zahtjev'), and
a period for performing a duty is no permission to use all of it against a shorter one (BIH-0133, BIH-0845). Nothing in the state
law says that the holder may wait, or that no other law may ask for the request sooner. Čl. 15 st. 5 settles only until when the old card
is valid. The annulment and the fine of the names law are consequences of missing its own 15 days; the state law
does not forbid them.

**The reading not taken** (`conflict_if_permission`): were the 60 days a freedom granted to the holder, a request on day 40
would be allowed by the state law and late under the names law. Whether the Federation may shorten a period of a state law that
regulates the replacement of the card (čl. 1 st. 1) is a question of competence, which this framework does not decide.

Modelling choices.
* Conduct: the day of the request, counted from the entry of the change in the register. The personal name is acquired by
  the entry (names law čl. 3 st. 1), so the ground for replacement ('promjena podataka') is taken to arise on that day too.
* Two ceilings do not collide whatever the days, so the rejection does not depend on that count.
-/

namespace BihLaw.Findings.Bih1700

open BihLaw.Patterns

/-- A person and the entry of a change in a register. -/
structure Change where
  /-- the person changed the personal name, or only the first name or the surname, and the change is entered -/
  nameChanged : Bool
  /-- the person holds an identity card that shows the changed data -/
  holdsCard : Bool
  deriving Repr

def namesSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ličnom imenu",
    gazette := "Službene novine Federacije BiH 7/12", article }

def cardSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12", article }

/-- Names law čl. 17 st. 3 (quoted above), for the identity card. Conditions encoded: the person changed the name and the
change is entered; the person has a card to replace. Compliant: the request at most 15 days after the entry. -/
def fifteenDays : Norm Change (Qty .calendarDay) :=
  { source := namesSource "čl. 17 st. 3"
    scope := fun s => s.nameChanged = true ∧ s.holdsCard = true
    deontic := atMost fun _ => days 15 }

/-- Identity card law čl. 15 st. 2 with čl. 13 tač. 3 (quoted above). Conditions encoded: a card holder whose data shown on the
card changed, here the name. Compliant: the request at most 60 days after the ground arose. -/
def sixtyDays : Norm Change (Qty .calendarDay) :=
  { source := cardSource "čl. 15 st. 2"
    scope := fun s => s.holdsCard = true ∧ s.nameChanged = true
    deontic := atMost fun _ => days 60 }

/-- Two last days for one act: the earlier one honours both, in every situation. -/
theorem no_collision (s : Change) : ¬ Collide fifteenDays sixtyDays s :=
  fun h => not_clash_atMost_atMost _ _ s h.2.2

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict fifteenDays sixtyDays :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- The state article under the reading **not** taken: the holder may wait until day 60. -/
def sixtyDaysAsPermission : Norm Change (Qty .calendarDay) :=
  { sixtyDays with deontic := mayUpTo fun _ => days 60 }

/-- Under that reading the two would collide, so the rejection rests on the wording 'dužan je'. -/
theorem conflict_if_permission : GenuineConflict sixtyDaysAsPermission fifteenDays :=
  ⟨⟨true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      clash_mayUpTo_atMost (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1700
