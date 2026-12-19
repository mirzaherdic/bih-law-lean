import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Validity.Generated.CantonUnskoSanskiZakonOProstornomUredjenjuIGradjenju

/-!
# BIH-0569, cross-check (MH-624)

Second formalization, written without reading `BihLaw.Findings.Bih0569` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim (the finding's `defect`) and the text in
`corpus/canton-unsko-sanski/zakon-o-prostornom-uredjenju-i-gradjenju/` (Službeni glasnik USK 8/25 – novi
prečišćeni tekst, with 8/26 applied by hand; `meta.json` `validity`, read in MH-598).

**The duty.** Zakon o prostornom uređenju i građenju, čl. 126 (Naknadna akta o građenju), Odjeljak H
(Bespravno izgrađene građevine):

* st. 3: "Skupština Unsko-sanskog kantona može, na prijedlog Vlade Kantona, donijeti poseban propis kojim
  će se regulisati bespravna gradnja građevina na području Unsko-sanskog kantona."
* st. 4: "Do donošenja propisa iz stava (3) ovog člana općine/grad će svojom odlukom, u skladu sa ovim
  Zakonom, regulisati postupak, uslove i način izdavanja naknadne lokacijske informacije, odnosno
  urbanističke saglasnosti, odobrenja za građenje i odobrenja za upotrebu, odnosno legalizacije bespravno
  izgrađenih građevina u roku od 6 mjeseci od dana stupanja na snagu ovog Zakona."
* st. 5: "Odluke općina/gradova iz stava (4) ovog člana ostaju na snazi do donošenja posebnog propisa …
  iz stava (3) ovog člana."

Conditions of st. 4, encoded in `scope`: the addressee is a municipality or the city of the canton
("općine/grad"; čl. 1 st. 1 tač. b: the act governs building "na području Unsko-sanskog kantona"), and the
cantonal regulation of st. 3 has not been adopted ("Do donošenja propisa iz stava (3)"). No other article
carves cases out of st. 4 (čl. 127, buildings built before 23. 5. 1974 are not unlawfully built, narrows
what the decision governs, not who must adopt it); `exceptions` is empty.

What complying means (`compliant`): the municipality or city regulates, by its own decision ("svojom
odlukom"), the procedure, conditions and manner of issuing the subsequent acts, i.e. of legalisation, in line
with the act ("u skladu sa ovim Zakonom"), within six months of "dana stupanja na snagu ovog Zakona" — or it
already has such a decision in line with the act on the day of the situation (then nothing is left to do).

**The dates** (generated module `CantonUnskoSanskiZakonOProstornomUredjenjuIGradjenju`, from `meta.json`):

* the act (the 2011 law, Službeni glasnik USK 10/11, published 27. 6. 2011; its čl. 195 "Ovaj Zakon stupa
  na snagu osmog dana od dana objavljivanja"): in force 5. 7. 2011 (`act`);
* čl. 126 st. 3 and 4 in their present wording are the text of the amending law 3/16 (published 10. 2. 2016;
  its čl. 19, eighth day): applied from 18. 2. 2016 (`group3`, which lists "čl. 126 st. 4"). Before that day
  st. 4 had another wording (8/13: a last day for requests); the duty as written now governs only from
  18. 2. 2016, so the norm is dated with `group3` (`Norm.dated`) on the situation's day.

**The reading** (`Reading`). "Ovog Zakona" in a paragraph of the Zakon o prostornom uređenju i građenju is
read as that act (`Reading.act`): an amending law writes its text into the act it amends, and in the
consolidated text 8/25 the words stand in the act, whose entry into force is 5. 7. 2011. Six months from
5. 7. 2011 end on 5. 1. 2012 (the same day of the month; whether the last day is 4 or 5 January changes
nothing, 5 January is the later and is taken). The other reading, "ovog Zakona" as the amending law 3/16 that
wrote the paragraph (`Reading.amendingLaw`, six months from 18. 2. 2016, to 18. 8. 2016), makes the duty
meetable (`meetable_on_amending_reading`): the finding rests on the literal reading, as the claim says ("read
in the act").

**Why no conduct complies.** In the witness situation (a municipality on 18. 2. 2016, no cantonal regulation,
no decision in line with the act as 3/16 amended it) a decision in line can only be adopted on or after
18. 2. 2016: had one been adopted earlier, the municipality would have it on that day. The time limit ended on
5. 1. 2012. So no decision meets it (`defect`), and the same holds on every day the duty governs
(`no_compliance_any_day`): the duty can never be met by a municipality that lacks such a decision.
-/

namespace BihLaw.Findings.Bih0569CrossCheck

open BihLaw

/-- A municipality (or the city) of the canton, on a day. -/
structure Situation where
  /-- an općina or the grad of the Unsko-sanski kanton ("općine/grad", čl. 126 st. 4) -/
  municipality : Bool
  /-- the special regulation of čl. 126 st. 3 has been adopted by the cantonal Assembly -/
  cantonalRegulation : Bool
  /-- on `day` the municipality has a decision under st. 4 in line with the act as it stands -/
  decisionInLine : Bool
  /-- the day of the situation -/
  day : Date
  deriving Repr, DecidableEq

/-- What the municipality does: adopt a decision, on some day. -/
structure Conduct where
  /-- the municipality (city) adopts a decision of its own ("svojom odlukom") -/
  adopts : Bool
  /-- the decision regulates the procedure, conditions and manner of issuing the subsequent location
  information or urban planning consent, building and use permits, i.e. of legalisation -/
  regulatesLegalisation : Bool
  /-- the decision is in line with the act ("u skladu sa ovim Zakonom") -/
  inLineWithAct : Bool
  /-- the day it is adopted -/
  adoptedOn : Date
  deriving Repr, DecidableEq

/-- What "dana stupanja na snagu ovog Zakona" names. -/
inductive Reading where
  /-- the act's entry into force: the 2011 law, 5. 7. 2011 (the claim's reading) -/
  | act
  /-- the entry into force of the amending law 3/16 that wrote the paragraph, 18. 2. 2016 -/
  | amendingLaw
  deriving Repr, DecidableEq

/-- The day the six months run from, on each reading. -/
def periodStart : Reading → Date
  | .act => ⟨2011, 7, 5⟩
  | .amendingLaw => ⟨2016, 2, 18⟩

/-- The start days are the generated entry-into-force dates of the act and of 3/16's group. -/
theorem periodStart_act :
    (Validity.Generated.CantonUnskoSanskiZakonOProstornomUredjenjuIGradjenju.act Situation).inForce.date? =
      some (periodStart .act) := rfl

theorem periodStart_amendingLaw :
    (Validity.Generated.CantonUnskoSanskiZakonOProstornomUredjenjuIGradjenju.group3 Situation).inForce.date? =
      some (periodStart .amendingLaw) := rfl

/-- The last day of the six months ("u roku od 6 mjeseci od dana …"): the same day of the month, six months
later (the later of the two possible counts). -/
def lastDay : Reading → Date
  | .act => ⟨2012, 1, 5⟩
  | .amendingLaw => ⟨2016, 8, 18⟩

theorem lastDay_valid : (lastDay .act).Valid ∧ (lastDay .amendingLaw).Valid := by decide

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- Complying with st. 4 on reading `r`: the municipality already has a decision in line with the act, or it
adopts its own decision regulating legalisation, in line with the act, by the last day of the six months. A
decision answering a situation with no decision in line is adopted on or after the situation's day. -/
def compliant (r : Reading) (s : Situation) (c : Conduct) : Prop :=
  s.decisionInLine = true ∨
    (c.adopts = true ∧ c.regulatesLegalisation = true ∧ c.inLineWithAct = true ∧
      s.day ≤ c.adoptedOn ∧ c.adoptedOn ≤ lastDay r)

/-- čl. 126 st. 4: "Do donošenja propisa iz stava (3) ovog člana općine/grad će svojom odlukom, u skladu sa
ovim Zakonom, regulisati postupak, uslove i način izdavanja naknadne lokacijske informacije, odnosno
urbanističke saglasnosti, odobrenja za građenje i odobrenja za upotrebu, odnosno legalizacije bespravno
izgrađenih građevina u roku od 6 mjeseci od dana stupanja na snagu ovog Zakona." Conditions: a municipality
or the city; the regulation of st. 3 not adopted. Duty: `compliant r`. -/
def duty (r : Reading) : Norm Situation Conduct :=
  { source := src "čl. 126 st. 4",
    scope := fun s => s.municipality = true ∧ s.cantonalRegulation = false,
    deontic := .duty (compliant r) }

/-- St. 4 as 3/16 wrote it governs from 18. 2. 2016 (`group3`), on the situation's day. -/
def τ126 : Temporal Situation :=
  { validity := Validity.Generated.CantonUnskoSanskiZakonOProstornomUredjenjuIGradjenju.group3 Situation,
    source := src "čl. 126 st. 4; 3/16 čl. 19", time := fun s => s.day }

def dutyDated (r : Reading) : Norm Situation Conduct := (duty r).dated τ126

/-- A municipality of the canton on 18. 2. 2016, the day 3/16 enters into force, with no cantonal regulation
under st. 3 and no decision in line with the act as 3/16 amended it. -/
def witness : Situation :=
  { municipality := true, cantonalRegulation := false, decisionInLine := false, day := ⟨2016, 2, 18⟩ }

theorem governs_witness : τ126.Governs witness :=
  ⟨show (⟨2016, 2, 18⟩ : Date) ≤ witness.day by decide, Or.inl trivial⟩

theorem applies_witness (r : Reading) : (dutyDated r).applies witness :=
  Norm.dated_applies.2 ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, governs_witness⟩

/-- On every day the duty governs, a municipality without a decision in line cannot meet it on the act's
reading: the decision would be adopted on or after 18. 2. 2016, the time limit ended on 5. 1. 2012. -/
theorem no_compliance_any_day (s : Situation) (ha : (dutyDated .act).applies s)
    (hno : s.decisionInLine = false) (c : Conduct) : ¬ compliant .act s c := by
  intro h
  rcases h with h | ⟨_, _, _, hfrom, hto⟩
  · rw [hno] at h; cases h
  · have hg : (⟨2016, 2, 18⟩ : Date) ≤ s.day := ((Norm.dated_applies.1 ha).2).1
    have hk : (⟨2016, 2, 18⟩ : Date).key ≤ (lastDay .act).key :=
      Nat.le_trans hg (Nat.le_trans hfrom hto)
    exact absurd hk (by decide)

/-- A municipality on 18. 2. 2016 with no cantonal regulation and no decision in line with the act as 3/16
amended it: st. 4 governs it (its conditions hold, and its 3/16 wording applies from that day), and no
decision complies, since one adopted from that day on cannot be adopted within six months of 5. 7. 2011. -/
theorem defect : ImpossibleDuty (dutyDated .act) :=
  (impossibleDuty_iff (n := dutyDated .act) rfl).2
    ⟨witness, applies_witness .act, no_compliance_any_day witness (applies_witness .act) rfl⟩

/-! ## Controls -/

/-- On the other reading (six months from 3/16's entry into force), the same municipality complies by
adopting a decision in line with the act on 1. 3. 2016: the finding rests on the act's reading. -/
theorem meetable_on_amending_reading : ∃ c, compliant .amendingLaw witness c :=
  ⟨{ adopts := true, regulatesLegalisation := true, inLineWithAct := true, adoptedOn := ⟨2016, 3, 1⟩ },
    Or.inr ⟨rfl, rfl, rfl, by decide, by decide⟩⟩

/-- A municipality that already has a decision in line with the act has nothing left to do. -/
theorem met_with_decision_in_line (c : Conduct) :
    compliant .act { witness with decisionInLine := true } c :=
  Or.inl rfl

/-- Once the cantonal regulation of st. 3 is adopted, st. 4 governs nobody. -/
theorem not_applies_after_regulation (r : Reading) :
    ¬ (dutyDated r).applies { witness with cantonalRegulation := true } := by
  intro h
  have := (Norm.dated_applies.1 h).1.1.2
  cases this

/-- Before 18. 2. 2016 st. 4 in its 3/16 wording does not govern (it had 8/13's wording then). -/
theorem not_applies_before_3_16 (r : Reading) :
    ¬ (dutyDated r).applies { witness with day := ⟨2016, 2, 17⟩ } := by
  intro h
  have hg := (Norm.dated_applies.1 h).2.1
  exact absurd (show (⟨2016, 2, 18⟩ : Date) ≤ ⟨2016, 2, 17⟩ from hg) (by decide)

end BihLaw.Findings.Bih0569CrossCheck
