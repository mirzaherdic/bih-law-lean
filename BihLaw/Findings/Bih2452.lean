import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2452: annual leave of a BPK police officer with exactly five years of service: two working days more ('od 3 do 5 godina') vs four ('od 5 do 7 godina') (KU čl. 22 st. 1 tač. e, f)

Formalized in MH-1839.

The counterpart of BIH-0742: the agreement repeats the table of the police officials law (ZPS čl. 112 st. 2).

Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona
Goražde 2/26; "KU"), in force from 4. 2. 2026, applied from 1. 2. 2026 to 31. 12. 2026 and at most 90 days more (čl. 71, 73), čl. 22:
* st. 1: 'Polazni osnov za utvrđivanje dužine godišnjeg odmora (najmanji broj radnih dana) iz člana 16. ovog Kolektivnog ugovora za policijskog službenika uvećava se prema sljedećim osnovama
  i mjerilima:' and, for service, 'e) radni staž od 3 do 5 godina - dva radna dana', 'f) … od 5 do 7 godina - četiri', 'g) … od 7 do 10 godina - pet', 'h) … od 10 do 12 godina - šest',
  'i) … od 12 do 15 godina - sedam', 'j) … od 15 do 20 godina - devet', 'k) … od 20 do 25 godina - jedanaest', 'l) … preko 25 godina - dvanaest radnih dana'.
* st. 2: 'Ukupno trajanje godišnjeg odmora policijskog službenika utvrđuje se na način da se polazni osnov uvećava za zbir svih dodatnih dana utvrđenih u tačkama od a) do o) stava (1) ovog
  člana, s tim da ukupno trajanje godišnjeg odmora ne može biti duže od 36 radnih dana u jednoj godini.'

Readings the proof rests on.
* 'Od x do y' includes both ends, as in BIH-0742 and BIH-0685. The last band begins 'preko 25 godina', so an officer with exactly 25 years has an increase only if 'od 20 do 25 godina' includes 25.
  With 'do 5 godina' read as below five years nothing collides (`apart_if_exclusive`).
* The bands for service are alternatives, steps of one ground. St. 2 adds up the days of all items; read to the letter it would add both steps at a shared end (`no_clash_if_added`), and an
  officer with exactly five years would get six days for service, one with eight years five (`added_exceeds_later_band`). The sum is of the different grounds.

What does not decide it.
* One act, one paragraph, one date; neither band contains the other. KU čl. 3 st. 2 (the most favourable right) speaks of a right regulated differently 'drugim propisima i drugim aktima', not by two
  items of the agreement. The law's table has the same overlap.
* The ceiling of 36 days leaves room: 20 days, four for education and two or four for service are 26 or 28.

Modelling choices.
* Situation: a police officer by the length of service, in whole months, when the leave is fixed. Below three years there is no increase for service; not modelled.
* Conduct: the working days added to the base for service, the other grounds being the same whichever band is taken.
-/

namespace BihLaw.Findings.Bih2452

open BihLaw BihLaw.Patterns

/-- A police officer of the canton's Police Administration whose annual leave is being fixed. -/
structure Officer where
  /-- Service ('radni staž') when the leave is fixed. -/
  service : Qty .month
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw,
    act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

/-- An item 'radni staž od … do …' of čl. 22 st. 1, both ends included, and the working days it adds. -/
def row (item : String) (lo hi : Qty .month) (added : Nat) : ClassRule Officer .month .workingDay :=
  { source := kuSource ("čl. 22 st. 1 tač. " ++ item)
    enacted := 20260204
    measure := Officer.service
    band := { lower := .atLeast lo, upper := .atMost hi }
    outcome := workingDays added }

/-- KU čl. 22 st. 1 tač. e: "Polazni osnov za utvrđivanje dužine godišnjeg odmora (najmanji broj radnih dana) … za policijskog službenika
uvećava se prema sljedećim osnovama i mjerilima: … radni staž od 3 do 5 godina - dva radna dana".

Conditions encoded: from three to five years of service, both included. Compliant: 2 working days are added. -/
def threeToFive : ClassRule Officer .month .workingDay := row "e" (years 3) (years 5) 2

/-- KU čl. 22 st. 1 tač. f: "… radni staž od 5 do 7 godina - četiri radna dana".

Conditions encoded: from five to seven years of service, both included. Compliant: 4 working days are added. -/
def fiveToSeven : ClassRule Officer .month .workingDay := row "f" (years 5) (years 7) 4

/-- Witness: an officer with exactly five years of service. -/
def witness : Officer := { service := years 5 }

/-- Two bands that share an end and add different leave collide there. -/
theorem collide_at_shared_end (l₁ l₂ : String) {x y z : Qty .month} {m n : Nat} (hxy : x ≤ y) (hyz : y ≤ z)
    (hne : m ≠ n) : Collide (row l₁ x y m).toNorm (row l₂ y z n).toNorm { service := y } :=
  ClassRule.collide
    (ClassRule.applies_of trivial ⟨hxy, Nat.le_refl _⟩ (fun _ he => nomatch he))
    (ClassRule.applies_of trivial ⟨Nat.le_refl _, hyz⟩ (fun _ he => nomatch he))
    (fun h => hne (congrArg Qty.val h))

theorem collide : Collide threeToFive.toNorm fiveToSeven.toNorm witness :=
  collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- The witness in words: an officer has exactly five years of service when the leave is fixed. Five years are 'od 3 do 5
godina', which adds 2 working days, and 'od 5 do 7 godina', which adds 4. One increase for service is fixed and no number
is both. One paragraph, neither band narrower than the other (four years are in the first only, six in the second only),
no clause on priority: the collision is genuine. -/
theorem conflict : GenuineConflict threeToFive.toNorm fiveToSeven.toNorm :=
  genuine_of_one_act collide rfl (t₁ := { service := years 4 }) (t₂ := { service := years 6 })
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two bands meet at five years only. -/
theorem overlap_only_at_five (s : Officer) (ha : threeToFive.toNorm.scope s) (hb : fiveToSeven.toNorm.scope s) :
    s.service = years 5 := by
  have h₁ : s.service.val ≤ 12 * 5 := ha.2.2
  have h₂ : 12 * 5 ≤ s.service.val := hb.2.1
  rw [Qty.ext_iff']
  show s.service.val = 12 * 5
  omega

/-- The same at every other shared end of the list: 7, 10, 12, 15 and 20 years. -/
theorem other_shared_ends :
    Collide (row "f" (years 5) (years 7) 4).toNorm (row "g" (years 7) (years 10) 5).toNorm ⟨years 7⟩ ∧
    Collide (row "g" (years 7) (years 10) 5).toNorm (row "h" (years 10) (years 12) 6).toNorm ⟨years 10⟩ ∧
    Collide (row "h" (years 10) (years 12) 6).toNorm (row "i" (years 12) (years 15) 7).toNorm ⟨years 12⟩ ∧
    Collide (row "i" (years 12) (years 15) 7).toNorm (row "j" (years 15) (years 20) 9).toNorm ⟨years 15⟩ ∧
    Collide (row "j" (years 15) (years 20) 9).toNorm (row "k" (years 20) (years 25) 11).toNorm ⟨years 20⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;>
    exact collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- Control, the other reading: with 'do 5 godina' read as below five years the bands never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast (years 3), .below (years 5)⟩ : Band .month)
    ⟨.atLeast (years 5), .atMost (years 7)⟩ :=
  Band.halfOpen_disjoint _ _ _

/-- Control, the literal reading of 'zbir svih dodatnih dana' (st. 2): each item only adds its days to a sum, so it asks for at least its own days. -/
theorem no_clash_if_added (o : Officer) :
    ¬ Deontic.Clash (atLeast fun _ => workingDays 2) (atLeast fun _ => workingDays 4) o :=
  not_clash_atLeast_atLeast _ _ o

/-- What that reading gives: more for service at exactly five years than the five days 'od 7 do 10 godina'. -/
theorem added_exceeds_later_band : (workingDays 5) < (workingDays (2 + 4)) := by decide

end BihLaw.Findings.Bih2452
