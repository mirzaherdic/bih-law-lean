import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0515, cross-check (MH-568)

Second formalization, written without reading `BihLaw.Findings.Bih0515` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-568, the text in
`corpus/brcko/zakon-o-visokom-obrazovanju-u-brcko-distriktu-bosne-i-hercegovine/` (the official consolidated text
21/24, with 4/26 applied by the project; 4/26 touches none of the articles used here) and, for the history, the
Assembly's prints of 30/09 and 44/22 (skupstinabd.ba, laws register).

**The texts** (Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine, Službeni glasnik Brčko distrikta
BiH 21/24 (prečišćeni tekst), 4/26):

* čl. 160b (inserted by 44/22 čl. 17): "Rok za donošenje pravilnika iz člana 128 zakona je šest mjeseci od dana
  stupanja na snagu ovog zakona."
* čl. 128 st. 2 (as 44/22 čl. 16 replaced it): "Opšteprihvaćeni standardi i kriteriji za izbor u zvanja detaljnije
  se razrađuju pravilnikom koji donosi šef Odjeljenja." The rulebook, and who adopts it. The 2009 st. 2 (30/09) gave
  a rulebook on the standards alone to the Odjeljenje, on the proposal of the institution: the rulebook on standards
  *and criteria* of the šef Odjeljenja exists only from 44/22.
* čl. 70a (inserted by 44/22 čl. 11): "Postupak licenciranja studijskih programa u Brčko distriktu Bosne i
  Hercegovine utvrđuje se podzakonskim aktom koji donosi šef Odjeljenja, u skladu s Preporukama … koje donosi
  Agencija, u roku od šest mjeseci od dana stupanja na snagu ovog zakona." The same time limit for another bylaw of
  44/22 (in `corpus/` the splitter printed čl. 70a inside čl. 70's last paragraph; the words are as 44/22 prints
  them).
* čl. 160a (29/18): "Šef Odjeljenja za obrazovanje dužan je donijeti podzakonske akte propisane ovim zakonom u roku
  od šest mjeseci od dana stupanja na snagu ovog zakona." The duty in general, with the same words for the period.
* čl. 1 (as 44/22 čl. 1 changed it): "Zakonom o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (u
  daljnjem tekstu: Zakon) propisuju se …".
* čl. 164: "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine stupio je na snagu 24. oktobra 2009.
  godine, a njegove izmjene i dopune 17. jula 2018. godine, 8. maja 2020. godine i 20. decembra 2022. godine."

**Dates**, all from čl. 164's own words: the Zakon in force on 24 October 2009, so the six months end on 24 April
2010 (`periodEnd`, the same day number six months later); 44/22, which wrote čl. 160b, čl. 128 st. 2 and čl. 70a,
in force on 20 December 2022 (`dutyStart`; 44/22 was adopted on 30 November 2022, its čl. 18 puts it in force on the
eighth day after publication). The proof holds for any period end before 20 December 2022
(`impossible_of_periodEnd`).

**What complying means.** The šef Odjeljenja adopts the rulebook of čl. 128 st. 2 (`adopts`) on a day within the
period. What is possible: čl. 160b and the present čl. 128 st. 2 govern only from 20 December 2022. The situation
is the šef Odjeljenja on that day with no such rulebook (`adoptedAtStart = false`); a rulebook already adopted would
count as compliance (left disjunct of `CompliantBy`), so the witness excludes it, and any adoption falls on that day
or later.

**The defect.** The šef Odjeljenja, with no rulebook on 20 December 2022, had to adopt it by 24 April 2010 and can
do so only from 20 December 2022 (`defect`). The bylaw on licensing study programmes of čl. 70a is a case of the
same shape (`defect_licensing`).

**Reading.** čl. 160b is an article *of the Zakon*: 44/22 čl. 17 inserts it after čl. 160a, and in it "pravilnika
iz člana 128 zakona" is the Zakon's čl. 128. In the consolidated text "ovaj zakon" is the Zakon (čl. 1 names it so),
and čl. 164 keeps the Zakon's entry into force (24 October 2009) apart from that of "njegove izmjene i dopune". So
"stupanja na snagu ovog zakona" is 24 October 2009. Read as 44/22's entry into force, the duty is meetable
(`amending_law_reading_meetable`); the Assembly very likely meant that. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0515CrossCheck

open BihLaw

/-- Six months later: the same day number in the sixth month after (that month's last day where it has none). -/
def addSixMonths (d : Date) : Date :=
  if d.month ≤ 6 then
    { year := d.year, month := d.month + 6, day := min d.day (Date.daysIn d.year (d.month + 6)) }
  else
    { year := d.year + 1, month := d.month - 6, day := min d.day (Date.daysIn (d.year + 1) (d.month - 6)) }

/-- The Zakon's entry into force (čl. 164: "stupio je na snagu 24. oktobra 2009. godine"). -/
def inForce : Date := ⟨2009, 10, 24⟩

/-- Six months from the Zakon's entry into force. -/
def periodEnd : Date := addSixMonths inForce

theorem periodEnd_eq : periodEnd = ⟨2010, 4, 24⟩ := by decide

/-- 44/22's entry into force (čl. 164: "a njegove izmjene i dopune … 20. decembra 2022. godine"): the day čl. 160b,
čl. 128 st. 2 and čl. 70a in their present wording join the Zakon. -/
def dutyStart : Date := ⟨2022, 12, 20⟩

/-- Which bylaw. -/
inductive Bylaw where
  /-- "pravilnikom koji donosi šef Odjeljenja" on "Opšteprihvaćeni standardi i kriteriji za izbor u zvanja"
  (čl. 128 st. 2) -/
  | electionRulebook
  /-- "Postupak licenciranja studijskih programa … utvrđuje se podzakonskim aktom koji donosi šef Odjeljenja"
  (čl. 70a) -/
  | licensing
  | other
  deriving DecidableEq

/-- The body and the bylaw, on the day the duty arises. -/
structure Situation where
  /-- the šef Odjeljenja (who adopts both bylaws) -/
  sefOdjeljenja : Bool
  bylaw : Bylaw
  /-- the bylaw already adopted on the day the duty arises -/
  adoptedAtStart : Bool

structure Conduct where
  /-- "donošenje": adopts the bylaw -/
  adopts : Bool
  day : Date

def zvo (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26"
    article }

/-- Complying, the period ending on `p`: the bylaw already adopted, or adopted on a day the duty governs and within
the period. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.adoptedAtStart = true ∨ (c.adopts = true ∧ dutyStart ≤ c.day ∧ c.day ≤ p)

/-- čl. 160b with čl. 128 st. 2, the period ending on `p`. Its conditions: the rulebook of čl. 128 ("pravilnika iz
člana 128 zakona"), adopted by the šef Odjeljenja (čl. 128 st. 2). No exception is written. -/
def dutyBy (p : Date) : Norm Situation Conduct :=
  { source := zvo "čl. 160b"
    enacted := 20221220
    scope := fun s => s.sefOdjeljenja = true ∧ s.bylaw = .electionRulebook
    deontic := .duty (CompliantBy p) }

/-- čl. 160b as written: six months from 24 October 2009. -/
def duty : Norm Situation Conduct := dutyBy periodEnd

/-- čl. 70a, the period ending on `p`: the šef Odjeljenja and the bylaw on licensing study programmes. -/
def licensingBy (p : Date) : Norm Situation Conduct :=
  { source := zvo "čl. 70a"
    enacted := 20221220
    scope := fun s => s.sefOdjeljenja = true ∧ s.bylaw = .licensing
    deontic := .duty (CompliantBy p) }

/-- The witness: the šef Odjeljenja on 20 December 2022 with no rulebook under čl. 128 st. 2. -/
def witness : Situation := { sefOdjeljenja := true, bylaw := .electionRulebook, adoptedAtStart := false }

theorem not_compliant {p : Date} (hp : p < dutyStart) {s : Situation} (hn : s.adoptedAtStart = false)
    (c : Conduct) : ¬ CompliantBy p s c := by
  intro hc
  rcases hc with h | ⟨_, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossibleAt_of_notAdopted {p : Date} (hp : p < dutyStart) (s : Situation)
    (hs : s.sefOdjeljenja = true) (hb : s.bylaw = .electionRulebook) (hn : s.adoptedAtStart = false) :
    ImpossibleDutyAt (dutyBy p) s :=
  ⟨⟨⟨hs, hb⟩, fun _ h => by cases h⟩, not_compliant hp hn⟩

theorem impossible_of_periodEnd {p : Date} (hp : p < dutyStart) : ImpossibleDuty (dutyBy p) :=
  ⟨witness, impossibleAt_of_notAdopted hp witness rfl rfl rfl⟩

/-- čl. 160b as written is an impossible duty: the six months ended on 24 April 2010, the duty arose on
20 December 2022. -/
theorem defect : ImpossibleDuty duty := by
  show ImpossibleDuty (dutyBy periodEnd)
  rw [periodEnd_eq]
  exact impossible_of_periodEnd (by decide)

/-- čl. 70a has the same defect: the šef Odjeljenja without the licensing bylaw on 20 December 2022. -/
theorem defect_licensing : ImpossibleDuty (licensingBy periodEnd) := by
  rw [periodEnd_eq]
  exact ⟨{ sefOdjeljenja := true, bylaw := .licensing, adoptedAtStart := false },
    ⟨⟨rfl, rfl⟩, fun _ h => by cases h⟩, not_compliant (by decide) rfl⟩

/-- The reading not taken: six months from 44/22's entry into force, 20 June 2023. Read so, the šef Odjeljenja
complies by adopting the rulebook on 20 December 2022. -/
theorem amending_law_reading_meetable : ¬ ImpossibleDuty (dutyBy (addSixMonths dutyStart)) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (addSixMonths dutyStart)) rfl
    fun _ _ => ⟨⟨true, dutyStart⟩, Or.inr ⟨rfl, Nat.le_refl _, by decide⟩⟩

theorem amending_law_periodEnd_eq : addSixMonths dutyStart = ⟨2023, 6, 20⟩ := by decide

end BihLaw.Findings.Bih0515CrossCheck
