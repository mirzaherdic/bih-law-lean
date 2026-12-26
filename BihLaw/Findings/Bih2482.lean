import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-2482: advertising a civil service post again after its advertisement was annulled: free one year after the advertisement was published (state Zakon o državnoj službi čl. 19 st. 3, 21a) vs an offence until one year after the annulment (čl. 63a st. 9 tač. a)

Zakon o državnoj službi u institucijama Bosne i Hercegovine (Službeni glasnik BiH 12/02, 19/02 to 18/24; an unofficial consolidation with 18/24
applied by the project). Formalized in MH-1857.

* Čl. 19 st. 1 and 2: a vacant post is first filled by internal, then by external transfer. St. 3: 'Ako ovakav eksterni premještaj nije moguć,
  upražnjeno mjesto oglašava se putem javnog konkursa, koji se provodi u skladu s ovim zakonom.'
* Čl. 21a: 'Objavljeni oglas Agencija može poništiti na obrazložen zahtjev institucije …, pri čemu se ista radna mjesta ne mogu ponovo oglašavati u
  periodu od jedne godine od dana objavljivanja oglasa.'
* Čl. 63a st. 9 tač. a: fined is the 'odgovorno lice u instituciji, koje: a) poništi oglas bez obrazloženog zahtjeva ili pokuša isto radno mjesto ponovo
  oglasiti prije isteka roka od jedne godine od dana poništenja (član 28. stav 8.)'.

**The permission.** Čl. 21a by itself only forbids, and a ban that ends grants nothing by its end alone (so BIH-0628 was decided). Here the act has a
rule of its own for the time after it: čl. 19 st. 3 sends every vacant post that no transfer can fill to a public competition. Čl. 21a takes the
post out of that rule for one year from the publication. When the year has passed, čl. 19 st. 3 governs again, and what it orders may be done.
So the permission is čl. 19 st. 3 and čl. 21a is its exception.

**The ban.** Čl. 63a st. 9 a) names the period itself, 'od dana poništenja', and is read by its words, as a penal provision is (so BIH-0627 was
decided). The reference in brackets is wrong (čl. 28 st. 8 is on the oath) and cannot correct them.

**Readings not taken.** (1) The offence only sanctions the ban of čl. 21a, so 'poništenja' is a slip: nothing collides (`no_collision_by_reference`).
(2) Čl. 63a is a second limit on čl. 19 st. 3 beside čl. 21a: nothing collides (`no_collision_if_second_limit`). Against it: both provisions fix the
length of one and the same wait after one and the same act, 'jedna godina', so the longer would leave the shorter without any effect
(`second_limit_empties_21a`). The finding rests on this.

Modelling choices.
* Situation: a post in an institution on the day its responsible person seeks the advertisement. Conduct: whether they seek it. (The Agency
  advertises, čl. 21 st. 1; the institution asks, and the offence is the attempt.)
* 'Jedna godina' ends on the same date of the next year; that day itself is counted against the permission and left out of the offence.
* Priority: one act; the conditions cross (`unsettled_within_act_of_incomparable`); no clause.
-/

namespace BihLaw.Findings.Bih2482

open BihLaw

/-- The same date one year later. -/
def yearAfter (d : Date) : Date := { d with year := d.year + 1 }

/-- A post in an institution of BiH. -/
structure Post where
  /-- the post is vacant -/
  vacant : Bool
  /-- it can be filled by an internal or external transfer (čl. 19 st. 1, 2) -/
  transferPossible : Bool
  /-- the day its advertisement was published -/
  published : Date
  /-- the day the Agency annulled that advertisement, if it did -/
  annulled : Option Date
  /-- the day the new advertisement is sought -/
  today : Date
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24", article }

/-- Čl. 21a (quoted above): the advertisement was annulled and a year from its publication has not passed. -/
def waitOf21a : Exception Post :=
  { source := src "čl. 21a", holds := fun p => p.annulled.isSome = true ∧ p.today ≤ yearAfter p.published }

/-- Čl. 19 st. 3 (quoted above). Conditions encoded: a vacant post that neither an internal nor an external transfer can fill. Exception: čl. 21a.
Allowed: seeking the advertisement. -/
def advertise : Norm Post Bool :=
  { source := src "čl. 19 st. 3"
    scope := fun p => p.vacant = true ∧ p.transferPossible = false
    exceptions := [waitOf21a]
    deontic := .permission fun _ c => c = true }

/-- Čl. 63a st. 9 tač. a (quoted above), second limb. Conditions encoded: the post's advertisement was annulled and a year from the annulment has not
passed. Compliant: not seeking the advertisement. -/
def offence : Norm Post Bool :=
  { source := src "čl. 63a st. 9 tač. a"
    scope := fun p => ∃ d, p.annulled = some d ∧ p.today < yearAfter d
    deontic := .duty fun _ c => c = false }

/-- An advertisement published on 1. 3. 2025 was annulled on 1. 6. 2025; the post is still vacant, no transfer is possible, and on 1. 4. 2026 the
institution asks for it to be advertised again. -/
def witness : Post :=
  { vacant := true, transferPossible := false, published := ⟨2025, 3, 1⟩, annulled := some ⟨2025, 6, 1⟩, today := ⟨2026, 4, 1⟩ }

theorem advertise_applies : advertise.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he h
  simp only [advertise, List.mem_singleton] at he
  subst he
  exact absurd h.2 (by decide)

theorem collide : Collide advertise offence witness :=
  ⟨advertise_applies, Norm.applies_of_no_exceptions rfl ⟨_, rfl, by decide⟩, true, rfl, Bool.noConfusion⟩

/-- In the witness the year of čl. 21a ended on 1. 3. 2026, so čl. 19 st. 3 sends the vacant post to a competition; the year of čl. 63a st. 9 a) runs
until 1. 6. 2026, so whoever asks for the advertisement commits an offence. One act, crossing conditions (a vacant post never advertised; an annulled
post a transfer could fill), no clause: genuine. -/
theorem conflict : GenuineConflict advertise offence :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with annulled := none }) ⟨rfl, rfl⟩ (fun ⟨_, h, _⟩ => Option.noConfusion h))
      (not_moreSpecific_of (t := { witness with transferPossible := true }) ⟨_, rfl, by decide⟩ (fun h => Bool.noConfusion h.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The offence read by reference to čl. 21a: a year from the publication. -/
def offenceByReference : Norm Post Bool := { offence with scope := fun p => p.annulled.isSome = true ∧ p.today ≤ yearAfter p.published }

/-- Control: on that reading nothing collides. -/
theorem no_collision_by_reference (p : Post) : ¬ Collide advertise offenceByReference p :=
  fun ⟨⟨_, h⟩, ⟨h', _⟩, _⟩ => h waitOf21a (List.mem_singleton.2 rfl) h'

/-- The period of čl. 63a st. 9 a) as a second exception of čl. 19 st. 3. -/
def secondLimit : Exception Post := { source := src "čl. 63a st. 9 tač. a", holds := offence.scope }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_second_limit (p : Post) :
    ¬ Collide { advertise with exceptions := [waitOf21a, secondLimit] } offence p :=
  fun ⟨⟨_, h⟩, ⟨h', _⟩, _⟩ => h secondLimit (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) h'

/-- But then čl. 21a decides nothing: an advertisement is annulled only after it was published, so every day its year forbids (its last day
aside) the longer one forbids too. -/
theorem second_limit_empties_21a (p : Post) (d : Date) (hd : p.annulled = some d) (horder : p.published ≤ d)
    (h : p.today < yearAfter p.published) : secondLimit.holds p := by
  refine ⟨d, hd, ?_⟩
  simp only [Date.lt_def, Date.le_def, Date.key, yearAfter] at *
  omega

end BihLaw.Findings.Bih2482
