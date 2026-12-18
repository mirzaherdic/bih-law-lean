import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-0514, cross-check (MH-568)

Second formalization, written without reading `BihLaw.Findings.Bih0514` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-568, the text in
`corpus/brcko/zakon-o-predskolskom-vaspitanju-i-obrazovanju-u-brcko-distriktu-bosne-i-hercegovine/` (13/07 with
the ten amending acts applied by the project, MH-424, not an official consolidation) and the Assembly's prints of
13/07 and 39/08 (skupstinabd.ba, files '01B13-07' and '03B39-08', the ones the corpus was built from).

**The texts** (Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine, Službeni
glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25):

* čl. 53 st. 1, as 39/08 čl. 23 replaced the article ("Član 53 mijenja se i glasi"): "Nadležni organi i lica
  dužni su u roku od šest mjeseci od dana stupanja na snagu ovog zakona donijeti sve podzakonske akte
  predviđene ovim zakonom."
* čl. 53 st. 2 (same): "Do donošenja podzakonskih akata iz stava 1 ovoga člana primjenjuju se podzakonski akti
  koji su na snazi na dan stupanja na snagu ovog zakona, ukoliko nisu u suprotnosti sa odredbama ovog zakona."
  What applies in the meantime; it neither exempts anybody from st. 1 nor moves its period, so it is no
  exception.
* čl. 53 as 13/07 printed it: "Gradonačelnik će u roku od 3 mjeseca, na prijedlog Odjeljenja, donijeti akte
  predviđene članovima 10, 26 i 48 ovog zakona." (19/07 čl. 4 changed the body.) Three acts of one body; the
  duty of every competent body to adopt every bylaw of the act within six months is 39/08's.
* čl. 47 st. 3, inserted by 39/08 čl. 20: "Uslovi za primanje i raspolaganje finansijskim sredstvima iz stavova
  1 i 2 ovog člana, za predškolske ustanove koje je osnovao Distrikt, detaljnije se utvrđuju podzakonskim aktom
  koji donosi šef Odjeljenja." A bylaw the act provides only from 39/08: the witness.
* čl. 28 st. 3, as 39/08 čl. 12 changed it: "… uređuju se pravilnikom koji donosi šef Odjeljenja." (before: "aktom
  gradonačelnika"). Another such bylaw.
* čl. 56: "Ovaj zakon stupa na snagu 8. (osmog) dana od dana objavljivanja u «Službenom glasniku Brčko
  distrikta Bosne i Hercegovine»."
* 39/08 čl. 25 (an article of the amending act, not applied to the text): "Ovaj zakon stupa na snagu osmog (8.)
  dana od dana objavljivanja u Službenom glasniku Brčko distrikta BiH."

**Dates.** The publication days of 13/07 and 39/08 are not on record (`meta.json`), so none is assumed. What is
read: 13/07 was adopted on 28 February 2007 (its preamble and signature) and is issue 13 *of 2007*, so it was
published on a day of 2007; 39/08 was adopted on 19 September 2008 (its signature: "Brčko, 19. septembra 2008.
godine"), and an act is published only after it is adopted, so it was published on 19 September 2008 or later.
Hence the act entered into force (čl. 56, `Date.addDays 8`) on 8 January 2008 at the latest, the six months ended on
8 July 2008 at the latest (`periodEnd_le`, checked for every day of 2007), and 39/08, hence the present čl. 53 st. 1,
entered into force on 19 September 2008 or later (`dutyStart_ge`; in fact on the eighth day after its publication,
27 September 2008 at the earliest). The six months are counted to the same day number of the sixth month after
(the last day of that month where it has no such day, `addSixMonths`); the proof holds for any count that ends
before 39/08's entry into force (`impossible_of_periodEnd`), so it does not rest on that count.

**What complying means.** The competent body adopts the bylaw the act provides (`adopts`) on a day within the
period. What is possible: st. 1 in this wording governs only from 39/08's entry into force, and the basis of the
witness bylaw (čl. 47 st. 3) exists only from then. The situation is the šef Odjeljenja on that day with the bylaw
of čl. 47 st. 3 not adopted (`adoptedAtStart = false`); a bylaw already adopted would count as compliance (the
left disjunct of `CompliantBy`), so the witness excludes it, and any adoption falls on that day or later.

**The defect.** Whatever the two publication days (in 2007, and on or after 19 September 2008), the body had to
adopt the bylaw by 8 July 2008 at the latest and can adopt it only from 19 September 2008 at the earliest: no
conduct complies (`defect`).

**Reading.** St. 1 is a paragraph *of the act*: 39/08 čl. 23 rewrites čl. 53 of the Zakon o predškolskom … ("Član
53 mijenja se i glasi"); in the same sentence "predviđene ovim zakonom" is the act's bylaws (not 39/08's alone, which
provides few), and st. 2 "na dan stupanja na snagu ovog zakona" speaks of the bylaws in force on the day the act
replaced the former rules (čl. 55). So "stupanja na snagu ovog zakona" is the act's entry into force under čl. 56.
Read as 39/08's entry into force the duty is meetable (`amending_law_reading_meetable`); the Assembly very likely
meant that. The finding rests on the text as written.
-/

namespace BihLaw.Findings.Bih0514CrossCheck

open BihLaw

/-- Six months later: the same day number in the sixth month after, or that month's last day where it has no
such day. -/
def addSixMonths (d : Date) : Date :=
  if d.month ≤ 6 then
    { year := d.year, month := d.month + 6, day := min d.day (Date.daysIn d.year (d.month + 6)) }
  else
    { year := d.year + 1, month := d.month - 6, day := min d.day (Date.daysIn (d.year + 1) (d.month - 6)) }

/-- The act's entry into force (čl. 56) when 13/07 was published on `pub13`. -/
def inForce (pub13 : Date) : Date := pub13.addDays 8

/-- The end of the six months of čl. 53 st. 1, counted from the act's entry into force. -/
def periodEnd (pub13 : Date) : Date := addSixMonths (inForce pub13)

/-- 39/08's entry into force (its čl. 25) when it was published on `pub39`: the day čl. 53 st. 1 in its present
wording, and čl. 47 st. 3, join the act. -/
def dutyStart (pub39 : Date) : Date := pub39.addDays 8

/-- For every day of 2007 on which 13/07 may have appeared, the six months ended on 8 July 2008 at the latest. -/
theorem periodEnd_le_2007 :
    ∀ m, m < 13 → ∀ d, d < 32 → (⟨2007, m, d⟩ : Date).Valid → periodEnd ⟨2007, m, d⟩ ≤ ⟨2008, 7, 8⟩ := by
  decide +kernel

theorem periodEnd_le {pub13 : Date} (hy : pub13.year = 2007) (hv : pub13.Valid) :
    periodEnd pub13 ≤ ⟨2008, 7, 8⟩ := by
  obtain ⟨y, m, d⟩ := pub13
  simp only at hy
  subst hy
  have := Date.daysIn_le 2007 m
  obtain ⟨_, h2, _, h4⟩ := hv
  exact periodEnd_le_2007 m (by simp only at h2; omega) d (by simp only at h4; omega) ⟨by assumption, h2,
    by assumption, h4⟩

/-- 39/08, adopted on 19 September 2008, entered into force on that day or later. -/
theorem dutyStart_ge {pub39 : Date} (hv : pub39.Valid) (h : (⟨2008, 9, 19⟩ : Date) ≤ pub39) :
    (⟨2008, 9, 19⟩ : Date) ≤ dutyStart pub39 := by
  have := Date.le_addDays hv 8
  rw [Date.le_def] at h this ⊢
  unfold dutyStart
  omega

/-- The body st. 1 addresses and the bylaw, on the day st. 1 in its present wording enters into force. -/
structure Situation where
  /-- "Nadležni organi i lica": the body or person competent for the bylaw (for čl. 47 st. 3, the šef
  Odjeljenja) -/
  competent : Bool
  /-- "podzakonske akte predviđene ovim zakonom": a bylaw the act provides for -/
  providedByAct : Bool
  /-- the bylaw already adopted on the day the duty arises -/
  adoptedAtStart : Bool

/-- What the body does. -/
structure Conduct where
  /-- "donijeti": adopts the bylaw -/
  adopts : Bool
  day : Date

def zpo (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25"
    article }

/-- Complying with čl. 53 st. 1 when the period ends on `p` and the duty governs from `q`: the bylaw already
adopted, or adopted on a day the duty governs and within the period. -/
def CompliantBy (p q : Date) (s : Situation) (c : Conduct) : Prop :=
  s.adoptedAtStart = true ∨ (c.adopts = true ∧ q ≤ c.day ∧ c.day ≤ p)

/-- čl. 53 st. 1 (39/08), the period ending on `p`, governing from `q`. Its conditions: a competent body or person
("Nadležni organi i lica") and a bylaw the act provides ("sve podzakonske akte predviđene ovim zakonom"). No
exception is written (st. 2 says what applies meanwhile). -/
def dutyBy (p q : Date) : Norm Situation Conduct :=
  { source := zpo "čl. 53 st. 1"
    scope := fun s => s.competent = true ∧ s.providedByAct = true
    deontic := .duty (CompliantBy p q) }

/-- čl. 53 st. 1 as written, for the publication days `pub13` of 13/07 and `pub39` of 39/08. -/
def duty (pub13 pub39 : Date) : Norm Situation Conduct := dutyBy (periodEnd pub13) (dutyStart pub39)

/-- The witness: the šef Odjeljenja, on the day 39/08 enters into force, without the bylaw of čl. 47 st. 3. -/
def witness : Situation := { competent := true, providedByAct := true, adoptedAtStart := false }

/-- Every competent body with a bylaw of the act not adopted on the day the duty arises is a case, whenever the
period ends before that day. -/
theorem impossibleAt_of_notAdopted {p q : Date} (hp : p < q) (s : Situation) (hc : s.competent = true)
    (hb : s.providedByAct = true) (hn : s.adoptedAtStart = false) : ImpossibleDutyAt (dutyBy p q) s := by
  refine ⟨⟨⟨hc, hb⟩, fun _ h => by cases h⟩, ?_⟩
  intro c hc'
  rcases hc' with h | ⟨_, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {p q : Date} (hp : p < q) : ImpossibleDuty (dutyBy p q) :=
  ⟨witness, impossibleAt_of_notAdopted hp witness rfl rfl rfl⟩

/-- čl. 53 st. 1 as written is an impossible duty, for every publication day of 13/07 in 2007 and of 39/08 on or
after its adoption (19 September 2008): the six months ended by 8 July 2008, the duty arose on 19 September 2008
or later. -/
theorem defect (pub13 pub39 : Date) (hy : pub13.year = 2007) (hv13 : pub13.Valid) (hv39 : pub39.Valid)
    (h39 : (⟨2008, 9, 19⟩ : Date) ≤ pub39) : ImpossibleDuty (duty pub13 pub39) := by
  apply impossible_of_periodEnd
  have h1 := periodEnd_le hy hv13
  have h2 := dutyStart_ge hv39 h39
  rw [Date.le_def] at h1 h2
  rw [Date.lt_def]
  exact Nat.lt_of_le_of_lt h1 (Nat.lt_of_lt_of_le (by decide) h2)

/-- Six months later is later. -/
theorem le_addSixMonths {d : Date} (hv : d.Valid) : d ≤ addSixMonths d := by
  have := Date.daysIn_le d.year d.month
  obtain ⟨_, _, _, _⟩ := hv
  rw [Date.le_def]
  unfold addSixMonths
  split
  · simp only [Date.key]; omega
  · simp only [Date.key]; omega

/-- The reading not taken: six months from 39/08's entry into force. Read so, the body complies by adopting the
bylaw on the day the duty arises. -/
theorem amending_law_reading_meetable {q : Date} (hq : q.Valid) :
    ¬ ImpossibleDuty (dutyBy (addSixMonths q) q) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy (addSixMonths q) q) rfl
    fun _ _ => ⟨⟨true, q⟩, Or.inr ⟨rfl, Nat.le_refl _, le_addSixMonths hq⟩⟩

end BihLaw.Findings.Bih0514CrossCheck
