import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0514: every bylaw of the act due "u roku od šest mjeseci od dana stupanja na snagu ovog zakona", a period that ended before 39/08 wrote the duty

Brčko distrikt BiH, Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni
glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25;
amendments applied in `corpus/`, no official consolidated text), čl. 53 st. 1, as 39/08 čl. 23 replaced the whole
article ("Član 53 mijenja se i glasi:"): "Nadležni organi i lica dužni su u roku od šest mjeseci od dana stupanja
na snagu ovog zakona donijeti sve podzakonske akte predviđene ovim zakonom."

**The reading.** Inside the act, "ovaj zakon" is the Zakon o predškolskom vaspitanju i obrazovanju, whose entry
into force čl. 56 fixes: "Ovaj zakon stupa na snagu 8. (osmog) dana od dana objavljivanja u «Službenom glasniku
Brčko distrikta Bosne i Hercegovine»." Read so (`Reading.act`, the reading of BIH-0409 and BIH-0410), the six months
ran from the eighth day after the publication of 13/07. That publication day is not on record (`meta.json`: the
gazette's site does not answer from the runner), but 13/07 is an issue of 2007, so it lies in 2007 and the six
months ended by 8 July 2008 at the latest (`deadline_act_le`). 39/08 was adopted by the Assembly on 19 September 2008
(its print, Broj: 01-02-176/08, `meta.json` notes) and entered into force on the eighth day after its publication
(its čl. 25), so no earlier than 27 September 2008; a bylaw under a provision 39/08 wrote cannot be adopted before
19 September 2008. The theorems take both publication days as parameters: 13/07's any day of 2007 (`defect`),
39/08's any day (for the defect) or any day on or after the adoption (for the control). The other reading
(`Reading.amendingLaw`) counts from 39/08's entry into force; the duty is then meetable (`amendingLaw_meetable`).
The finding rests on the first reading and says so.
-/

namespace BihLaw.Findings.Bih0514

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths Reading)

/-- A valid date of year `y` is one of the 12 × 31 day labels of that year (some of which do not exist). -/
theorem year_cases {p : Date} {y : Nat} (hv : p.Valid) (hy : p.year = y) :
    ∃ m, m < 12 ∧ ∃ d, d < 31 ∧ p = ⟨y, m + 1, d + 1⟩ := by
  obtain ⟨h1, h2, h3, h4⟩ := hv
  have := Date.daysIn_le p.year p.month
  refine ⟨p.month - 1, by omega, p.day - 1, by omega, ?_⟩
  cases p
  simp only at hy h1 h3 ⊢
  subst hy
  congr <;> omega

/-- Counting months forward never goes back (on keys, whatever day the count lands on). -/
theorem le_plusMonths {d : Date} (hv : d.Valid) (k : Nat) : d ≤ plusMonths d k := by
  obtain ⟨h1, h2, _, _⟩ := hv
  show d.key ≤ (plusMonths d k).key
  simp only [Date.key, plusMonths]
  omega

theorem le_refl' (a : Date) : a ≤ a := Nat.le_refl _

theorem le_trans' {a b c : Date} (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c := by
  rw [Date.le_def] at *
  omega

/-- 39/08: adopted by the Assembly on 19 September 2008 at its 19th extraordinary session (the print: "Skupština
Brčko distrikta BiH na 19. vanrednoj sjednici održanoj 19. septembra 2008. godine, usvaja"; Broj: 01-02-176/08). -/
def adopted39 : Date := ⟨2008, 9, 19⟩

/-- 13/07 in force on the eighth day after its publication day `p` (čl. 56). -/
def inForce13 (p : Date) : Date := p.addDays 8

/-- 39/08 in force on the eighth day after its publication day `q` (its čl. 25: "Ovaj zakon stupa na snagu osmog
(8.) dana od dana objavljivanja u Službenom glasniku …"). -/
@[irreducible] def inForce39 (q : Date) : Date := q.addDays 8

theorem inForce39_eq (q : Date) : inForce39 q = q.addDays 8 := by unfold inForce39; rfl

theorem inForce39_valid {q : Date} (hq : q.Valid) : (inForce39 q).Valid := by
  rw [inForce39_eq]; exact Date.addDays_valid hq 8

theorem inForce39_ge {q : Date} (hq : q.Valid) : q ≤ inForce39 q := by
  rw [inForce39_eq]; exact Date.le_addDays hq 8

/-- The last day of the six months "od dana stupanja na snagu ovog zakona", on each reading, counted to the day of
the same number in the sixth month. -/
def deadline (p q : Date) : Reading → Date
  | .act => plusMonths (inForce13 p) 6
  | .amendingLaw => plusMonths (inForce39 q) 6

/-- Whatever day of 2007 13/07 appeared, the six months ended before 39/08 was adopted (by 8 July 2008). -/
theorem deadline_act_lt (p q : Date) (hp : p.Valid) (hy : p.year = 2007) :
    deadline p q .act < adopted39 := by
  obtain ⟨m, hm, d, hd, rfl⟩ := year_cases hp hy
  have key : ∀ m, m < 12 → ∀ d, d < 31 →
      plusMonths ((⟨2007, m + 1, d + 1⟩ : Date).addDays 8) 6 < adopted39 := by decide +kernel
  exact key m hm d hd

theorem deadline_act_le (p q : Date) (hp : p.Valid) (hy : p.year = 2007) :
    deadline p q .act ≤ ⟨2008, 7, 8⟩ := by
  obtain ⟨m, hm, d, hd, rfl⟩ := year_cases hp hy
  have key : ∀ m, m < 12 → ∀ d, d < 31 →
      plusMonths ((⟨2007, m + 1, d + 1⟩ : Date).addDays 8) 6 ≤ ⟨2008, 7, 8⟩ := by decide +kernel
  exact key m hm d hd

/-- A competent body or person on a day, and one bylaw the act provides. -/
structure Situation where
  /-- the addressee is a competent body or person ("Nadležni organi i lica") that the act charges with a bylaw -/
  competent : Bool
  /-- the day of the situation -/
  day : Date
  /-- the bylaw is provided by a provision 39/08 wrote (39/08 čl. 20 inserted čl. 47 st. 3, "podzakonskim aktom koji
  donosi šef Odjeljenja"; 39/08 čl. 12 gave the rulebook of čl. 28 st. 3 to the šef Odjeljenja) -/
  from39 : Bool

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25",
    article }

/-- čl. 53 st. 1 (quoted above), with 13/07 published on day `p` and 39/08 on day `q`.

Conditions encoded: the addressee is a competent body or person, on a day the article governs (from 39/08's entry
into force; the article in this wording did not exist before). No exception is written elsewhere (st. 2 only keeps
the old bylaws in use until the new ones are adopted).

Complying (conduct: the day the bylaw is adopted): a bylaw provided by the text before 39/08 needs nothing here
(counting it as complying only helps compliance); a bylaw a provision of 39/08 provides is adopted on a calendar day
no later than the last day of the six months, and not before the Assembly adopted 39/08 (19 September 2008): a bylaw
cannot be adopted under a provision that is not yet a law's. Any later bound (publication, entry into force) only
makes compliance harder. -/
def adoptAt (p q : Date) (r : Reading) : Norm Situation Date :=
  { source := src "čl. 53 st. 1",
    enacted := 20080927, -- the earliest day 39/08 can have entered into force (adoption + 8); no theorem uses it
    scope := fun s => s.competent = true ∧ inForce39 q ≤ s.day,
    deontic := .duty fun s d =>
      s.from39 = false ∨ (d.Valid ∧ d ≤ deadline p q r ∧ adopted39 ≤ d) }

/-- The article on the reading the finding rests on. -/
def adopt (p q : Date) : Norm Situation Date := adoptAt p q .act

/-- The witness: the šef Odjeljenja on the day 39/08 enters into force, charged with the bylaw of čl. 47 st. 3 (the
conditions for receiving and using the funds of the preschool institutions the Distrikt founded, a paragraph 39/08
čl. 20 inserted). The article governs it; complying would need the bylaw adopted by 8 July 2008 at the latest and
not before 19 September 2008, and no day is both. -/
def witness (q : Date) : Situation := { competent := true, day := inForce39 q, from39 := true }

/-- Whatever day of 2007 13/07 appeared, and whatever day 39/08 appeared, the duty is impossible in the witness
situation. -/
theorem defect (p q : Date) (hp : p.Valid) (hy : p.year = 2007) : ImpossibleDuty (adopt p q) := by
  refine (impossibleDuty_iff (n := adopt p q) rfl).2
    ⟨witness q, ⟨⟨rfl, le_refl' (inForce39 q)⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by simp [witness])
  · exact not_between (deadline_act_lt p q hp hy) ⟨h1, h2⟩

/-- Control: counted from 39/08's entry into force, the duty can be met in every situation it governs, whatever day
on or after its adoption 39/08 appeared (the bylaw adopted on the day 39/08 enters into force, for instance). -/
theorem amendingLaw_meetable (p q : Date) (hq : q.Valid) (hq39 : adopted39 ≤ q) :
    ¬ ImpossibleDuty (adoptAt p q .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt p q .amendingLaw) rfl
    fun _ _ => ⟨inForce39 q, Or.inr ⟨inForce39_valid hq, le_plusMonths (inForce39_valid hq) 6,
      le_trans' hq39 (inForce39_ge hq)⟩⟩

end BihLaw.Findings.Bih0514
