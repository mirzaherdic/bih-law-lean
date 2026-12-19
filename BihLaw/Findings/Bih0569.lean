import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409
import BihLaw.Validity.Generated.CantonUnskoSanskiZakonOProstornomUredjenjuIGradjenju

/-!
# BIH-0569: municipalities to regulate legalisation by decision "u roku od 6 mjeseci od dana stupanja na snagu ovog Zakona", a period that ended before the duty was written

Unsko-sanski kanton, Zakon o prostornom uređenju i građenju (Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni
tekst, 8/26; `corpus/canton-unsko-sanski/zakon-o-prostornom-uredjenju-i-gradjenju`), čl. 126 st. 4, whose text is
that of the amending law 3/16 (Zakon o izmjenama i dopunama Zakona o prostornom uređenju i građenju, Službeni glasnik
USK 3/16, čl. 16, which replaced st. (3), (4) and (5); `meta.json` `validity`, group of 3/16): until the cantonal
regulation of st. 3 is adopted, the municipalities and the city regulate by their decision, "u skladu sa ovim
Zakonom", subsequent building acts or legalisation of unlawfully built buildings "u roku od 6 mjeseci od dana
stupanja na snagu ovog Zakona". Formalized in MH-622.

**The reading.** The words stand in the act as its own text, and inside the act "ovaj Zakon" is the Zakon o
prostornom uređenju i građenju (čl. 1: "Zakonom o prostornom uređenju i građenju (u daljem tekstu: Zakon) uređuju
se"), whose entry into force the 2011 law's čl. 195 fixes ("Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja
u ''Službenom glasniku Unsko-sanskog kantona''.", `amending_acts.jsonl`, 10/11): published 27 June 2011, in force
5 July 2011 (`meta.json` `validity`, the generated module's `act`). Read so (`Reading.act`, the reading of BIH-0409
and BIH-0440), the six months ended on 5 January 2012, four years before 3/16 was published (10 February 2016) and
entered into force (18 February 2016, the eighth day, its čl. 19; the generated module's `group3`). 3/16 has no
period of its own (its articles that are not edits of the act are čl. 5, which strikes 'član 5.' of the bill, and
čl. 19, entry into force; `documentation/leads/mh-598-usk-spatial-history.md`). The other reading
(`Reading.amendingLaw`) counts from 3/16's entry into force, to 18 August 2016; the duty is then meetable
(`amendingLaw_meetable`). The finding rests on the first reading.
-/

namespace BihLaw.Findings.Bih0569

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading plusMonths)

namespace G
abbrev act := BihLaw.Validity.Generated.CantonUnskoSanskiZakonOProstornomUredjenjuIGradjenju.act
abbrev group2 := BihLaw.Validity.Generated.CantonUnskoSanskiZakonOProstornomUredjenjuIGradjenju.group2
abbrev group3 := BihLaw.Validity.Generated.CantonUnskoSanskiZakonOProstornomUredjenjuIGradjenju.group3
end G

/-- 10/11: published 27 June 2011, in force on the eighth day (čl. 195 of 10/11). -/
def published10 : Date := ⟨2011, 6, 27⟩
def inForce10 : Date := published10.addDays 8
theorem inForce10_eq : inForce10 = ⟨2011, 7, 5⟩ := by decide
/-- The same dates as `meta.json` `validity` (the generated `act`). -/
theorem inForce10_generated : (G.act Unit).inForce.date? = some inForce10 := by decide

/-- 8/13: published 20 May 2013 (the generated `group2`). 8/13 rewrote čl. 126 (its st. (4) the last day for
requests, 31 December 2016), and 3/16 replaced st. (3) to (5) of that text (the consolidated text 12/13), so the
provisions 3/16 wrote were adopted after this day: the earliest day they can be taken to exist. 3/16 was adopted on
25 January 2016 (the lead's table, read in the gazette); any later floor only makes compliance harder. -/
def published8 : Date := ⟨2013, 5, 20⟩
theorem published8_generated : (G.group2 Unit).published.date? = some published8 := by decide

/-- 3/16: published 10 February 2016, in force on the eighth day (its čl. 19: "Ovaj Zakon stupa na snagu osmog dana
od dana objavljivanja"). -/
def published3 : Date := ⟨2016, 2, 10⟩
def inForce3 : Date := published3.addDays 8
theorem inForce3_eq : inForce3 = ⟨2016, 2, 18⟩ := by decide
theorem inForce3_generated : (G.group3 Unit).inForce.date? = some inForce3 := by decide

def start : Reading → Date
  | .act => inForce10
  | .amendingLaw => inForce3

/-- The last day of the six months, counted to the day of the same number in the sixth month. -/
def deadline (r : Reading) : Date := plusMonths (start r) 6

theorem deadline_act : deadline .act = ⟨2012, 1, 5⟩ := by decide
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2016, 8, 18⟩ := by decide

/-- A municipality (or the city) of the canton on a day, and its decision on subsequent building acts and
legalisation. -/
structure Situation where
  /-- the addressee is a municipality or the city of the canton ("općine/grad") -/
  municipality : Bool
  /-- the day of the situation -/
  day : Date
  /-- the special cantonal regulation of st. 3 ("poseban propis kojim će se regulisati bespravna gradnja") has
  been adopted -/
  cantonalRegulation : Bool
  /-- the municipality's decision on subsequent building acts and legalisation is not in line with the act as 3/16
  amended it (for instance it keeps the last day for requests 8/13 wrote, 31 December 2016, where 3/16's st. 5 set
  31 December 2019), or there is no such decision -/
  departsFrom3 : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prostornom uređenju i građenju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 8/25 – prečišćeni tekst, 8/26", article }

/-- čl. 126 st. 4: "Do donošenja propisa iz stava (3) ovog člana općine/grad će svojom odlukom, u skladu sa ovim
Zakonom, regulisati postupak, uslove i način izdavanja naknadne lokacijske informacije, odnosno urbanističke
saglasnosti, odobrenja za građenje i odobrenja za upotrebu, odnosno legalizacije bespravno izgrađenih građevina u roku
od 6 mjeseci od dana stupanja na snagu ovog Zakona."

Conditions encoded: the addressee is a municipality or the city; the cantonal regulation of st. 3 is not adopted
("Do donošenja propisa iz stava (3)"); on a day the paragraph governs (from 3/16's entry into force, 18 February 2016;
the paragraph as written did not exist before). No exception is written elsewhere in the act.

Complying (conduct: the day the municipality adopts its decision): a municipality whose decision is already in line
with the act as 3/16 amended it needs nothing (counting every such municipality as complying only helps compliance);
otherwise the decision is adopted on a calendar day no later than the last day of the six months, and not before the
provisions it is to be in line with can exist (after 8/13 of 20 May 2013, whose text 3/16 replaced): a decision cannot
be brought "u skladu sa ovim Zakonom" with provisions that are not yet the law's. -/
def regulateAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 126 st. 4",
    enacted := 20160218,
    scope := fun s => s.municipality = true ∧ s.cantonalRegulation = false ∧ inForce3 ≤ s.day,
    deontic := .duty fun s d =>
      s.departsFrom3 = false ∨ (d.Valid ∧ d ≤ deadline r ∧ published8 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def regulate : Norm Situation Date := regulateAt .act

/-- The witness: a municipality of the canton on 18 February 2016, the day 3/16 enters into force, with no cantonal
regulation under st. 3 (none was adopted then: the only cantonal legalisation law found is 19/18, repealed by 28/19,
`corpus/SOURCES.md`), whose decision is not in line with the act as 3/16 amended it. The paragraph governs it;
complying would need a decision adopted by 5 January 2012 and not before 20 May 2013, and no day is both. -/
def witness : Situation :=
  { municipality := true, day := ⟨2016, 2, 18⟩, cantonalRegulation := false, departsFrom3 := true }

theorem defect : ImpossibleDuty regulate := by
  refine (impossibleDuty_iff (n := regulate) rfl).2
    ⟨witness, ⟨⟨rfl, rfl, by decide⟩, by simp [regulate, regulateAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := published8) (by decide) ⟨h1, h2⟩

/-- Control: counted from 3/16's entry into force (to 18 August 2016), the duty can be met in every situation it
governs (a decision adopted on 1 June 2016, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (regulateAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := regulateAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2016, 6, 1⟩, Or.inr ⟨by decide, by decide, by decide⟩⟩

/-- Control: once the cantonal regulation of st. 3 is adopted, the paragraph governs nothing. -/
theorem not_governed_after_regulation (s : Situation) (h : s.cantonalRegulation = true) :
    ¬ regulate.applies s := by
  intro ⟨⟨_, h2, _⟩, _⟩
  rw [h] at h2
  exact Bool.noConfusion h2

end BihLaw.Findings.Bih0569
