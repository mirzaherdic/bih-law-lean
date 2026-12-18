import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0527: the minister to adopt the rulebook on the Svetosavska nagrada "u roku od šest mjeseci od dana stupanja na snagu ovog zakona", a period that ended before the duty was written

Republika Srpska, Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20,
55/23, 59/26; amendments applied in `corpus/`, no official consolidated text), čl. 173a (the one 92/20 čl. 26 inserted:
"Poslije člana 173. dodaje se novi član 173a. koji glasi:"; the act has a second čl. 173a, from 59/26 čl. 5, which is
BIH-0526), in GLAVA XVIII (transitional and final provisions): the minister adopts "u roku od šest mjeseci od dana
stupanja na snagu ovog zakona" four rulebooks, item 3 being the "Pravilnik o postupku za dodjeljivanje Svetosavske
nagrade (član 119a. stav 11)". The award itself is 92/20's: its čl. 17 inserted čl. 119a.

**The reading.** Inside the act, "ovaj zakon" is the Zakon o srednjem obrazovanju i vaspitanju, whose entry into
force čl. 179 fixes: "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u „Službenom glasniku Republike
Srpske“." (41/18 published 16 May 2018, act list of Službeni glasnik Republike Srpske 41/2018; in force 24 May 2018).
Read so (`Reading.act`, the reading of BIH-0409, certified in MH-537), the six months ended on 24 November 2018,
a year and a half before the National Assembly adopted 92/20 (18 June 2020, Broj: 02/1-021-576/20, "Datum: 18. jun
2020. godine" in the adopted text) and before it entered into force (26 September 2020, the eighth day after
publication on 18 September 2020, the date on the issue's pages; its čl. 27). 92/20 has no period of its own: its
čl. 1–26 are amending instructions and its čl. 27 only fixes its entry into force. The other reading
(`Reading.amendingLaw`) counts from 92/20's entry into force; the duty is then meetable (`amendingLaw_meetable`).
The finding rests on the first reading.

Item 2 was replaced by 55/23 čl. 48 (now the "Pravilnik o standardima rada nastavnika i stručnih saradnika u srednjoj
školi (član 105. stav 6)", the paragraph 55/23 čl. 29 rewrote): a new item under the same lead-in, the shape of
BIH-0410. On the same reading it was born expired too (`defect_item2`, from 55/23's entry into force, 30 June 2023).
-/

namespace BihLaw.Findings.Bih0527

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

/-- 41/18: published 16 May 2018 (act list of Službeni glasnik Republike Srpske 41/2018, read in MH-545), in force on
the eighth day (čl. 179). -/
def published41 : Date := ⟨2018, 5, 16⟩
def inForce41 : Date := published41.addDays 8
theorem inForce41_eq : inForce41 = ⟨2018, 5, 24⟩ := by decide

/-- 92/20: adopted by the National Assembly on 18 June 2020 (Broj: 02/1-021-576/20, the adopted text), published on
18 September 2020 (`meta.json` notes; the running head of the issue's pages, "18.9.2020."), in force on the eighth day
after publication (its čl. 27). -/
def adopted92 : Date := ⟨2020, 6, 18⟩
def published92 : Date := ⟨2020, 9, 18⟩
def inForce92 : Date := published92.addDays 8
theorem inForce92_eq : inForce92 = ⟨2020, 9, 26⟩ := by decide

/-- 55/23: adopted by the National Assembly on 8 June 2023 (Broj: 02/1-021-633/23, the adopted text), published on
22 June 2023, in force on the eighth day after publication (its čl. 50; as in BIH-0444). -/
def adopted55 : Date := ⟨2023, 6, 8⟩
def published55 : Date := ⟨2023, 6, 22⟩
def inForce55 : Date := published55.addDays 8
theorem inForce55_eq : inForce55 = ⟨2023, 6, 30⟩ := by decide

def start : Reading → Date
  | .act => inForce41
  | .amendingLaw => inForce92

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2018, 11, 24⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2021, 3, 26⟩ := by decide

/-- The minister on a day, and one rulebook of čl. 173a. -/
structure Situation where
  /-- the addressee is the minister ("Ministar") -/
  minister : Bool
  /-- the day of the situation -/
  day : Date
  /-- the minister has adopted the rulebook (for item 3, the Pravilnik o postupku za dodjeljivanje Svetosavske nagrade
  of čl. 119a, which 92/20 čl. 17 inserted) -/
  hasRulebook : Bool

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26",
    article }

/-- čl. 173a (92/20), item 3: "Ministar će u roku od šest mjeseci od dana stupanja na snagu ovog zakona donijeti: …
3) Pravilnik o postupku za dodjeljivanje Svetosavske nagrade (član 119a. stav 11), …" ("Ministar će … donijeti": the
future tense of the act's transitional provisions states a duty, as in čl. 173).

Conditions encoded: the addressee is the minister, on a day the article governs (from 92/20's entry into force,
26 September 2020; the article did not exist before). No exception is written elsewhere (čl. 175 keeps older bylaws
in use until those of čl. 172–174 are adopted; there was no older rulebook on an award the act did not know).

Complying (conduct: the day the minister adopts the rulebook): a minister who already has it needs nothing
(counting that as complying only helps compliance); otherwise the rulebook is adopted on a calendar day no later than
the last day of the six months, and not before the National Assembly adopted the award it regulates (čl. 119a,
18 June 2020): a rulebook on the procedure for an award cannot be adopted under an article that is not yet a law's.
Any later bound (publication, entry into force) only makes compliance harder. -/
def adoptAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 173a",
    enacted := 20200926,
    scope := fun s => s.minister = true ∧ inForce92 ≤ s.day,
    deontic := .duty fun s d =>
      s.hasRulebook = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted92 ≤ d) }

/-- The article on the reading the finding rests on. -/
def adopt : Norm Situation Date := adoptAt .act

/-- The witness: the minister on 26 September 2020, the day čl. 173a (92/20) enters into force, with no rulebook on
the Svetosavska nagrada (none could exist: the award is 92/20's). The article governs it; complying would need the
rulebook adopted by 24 November 2018 and not before 18 June 2020, and no day is both. -/
def witness : Situation := { minister := true, day := ⟨2020, 9, 26⟩, hasRulebook := false }

theorem defect : ImpossibleDuty adopt := by
  refine (impossibleDuty_iff (n := adopt) rfl).2 ⟨witness, ⟨⟨rfl, by decide⟩, by simp [adopt, adoptAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted92) (by decide) ⟨h1, h2⟩

/-- Control: counted from 92/20's entry into force (to 26 March 2021), the duty can be met in every situation it
governs (the rulebook adopted on 12 January 2021, for instance, the day the Ministry adopted the item 4 rulebook on
professional-pedagogical supervision, Službeni glasnik Republike Srpske 6/21, `corpus/rs/pravilnik-o-postupku-
sprovodjenja-strucno-pedagoskog-nadzora-u-srednjoj-skoli`). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (adoptAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2021, 1, 12⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

/-- čl. 173a item 2 as 55/23 čl. 48 replaced it: "2) Pravilnik o standardima rada nastavnika i stručnih saradnika u
srednjoj školi (član 105. stav 6)," under the same lead-in "Ministar će u roku od šest mjeseci od dana stupanja na
snagu ovog zakona donijeti:".

Conditions encoded: the minister, on a day the item in this wording governs (from 55/23's entry into force,
30 June 2023). Complying: a minister who already has the rulebook needs nothing; otherwise it is adopted on a
calendar day no later than the last day of the six months and not before the National Assembly adopted the
paragraph it implements (čl. 105 st. 6 as 55/23 čl. 29 wrote it, 8 June 2023). -/
def item2 : Norm Situation Date :=
  { source := src "čl. 173a",
    enacted := 20230630,
    scope := fun s => s.minister = true ∧ inForce55 ≤ s.day,
    deontic := .duty fun s d =>
      s.hasRulebook = true ∨ (d.Valid ∧ d ≤ deadline .act ∧ adopted55 ≤ d) }

/-- Item 2 on the same reading: the minister on 30 June 2023 without the rulebook on the standards of work of
teachers and associates (in fact adopted on 1 August 2023, Službeni glasnik Republike Srpske 75/23,
`corpus/rs/pravilnik-o-standardima-rada-nastavnika-i-strucnih-saradnika-u-srednjoj-skoli`). Complying would need it
adopted by 24 November 2018 and not before 8 June 2023. -/
theorem defect_item2 : ImpossibleDuty item2 := by
  refine (impossibleDuty_iff (n := item2) rfl).2
    ⟨{ minister := true, day := ⟨2023, 6, 30⟩, hasRulebook := false }, ⟨⟨rfl, by decide⟩, by simp [item2]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := adopted55) (by decide) ⟨h1, h2⟩

end BihLaw.Findings.Bih0527
