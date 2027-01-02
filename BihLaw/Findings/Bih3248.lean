import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-3248: annual leave of an SBK police officer with exactly five years of service: two working days more ('od 3 do 5 godina') vs four ('od 5 do 7 godina') (KU čl. 26 st. 1 tač. b)

Formalized in MH-2240, on the readings of BIH-0759 (the same table in the canton's police officials law, čl. 101 st. 2 tač. b) and BIH-2452.

Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona (Službene novine Srednjobosanskog
kantona 7/25; "KU"), čl. 26:
* st. 1: 'Polazna osnova godišnjeg odmora (najmanji broj radnih dana) iz člana 19. ovog Ugovora za policijske službenike uvećava se prema sljedećim osnovama i mjerilima:' and, 'b) po osnovu
  radnog staža: - za ostvareni radni staž od 3 do 5 godina, 2 radna dana - … od 5 do 7 godina, 4 - … od 7 do 10 godina, 5 - … od 10 do 12 godina, 6 - … od 12 do 15 godina, 7 - … od 15 do 20
  godina, 9 - … od 20 do 25 godina, 11 - … preko 25 godina, 12 radnih dana'. Tač. a adds four or three days for education, tač. c days for health and social circumstances.
* st. 2: 'Ukupno trajanje godišnjeg odmora uvećava se na način da se polazni osnov uvećava za zbir svih dodatnih dana utvrđenih po tačkama iz stava (1) ovoga člana, s tim da ukupno trajanje
  godišnjeg odmora ne može biti duže od 30 radnih dana u jednoj godini.' The base is 'najmanje 18 radnih dana' (čl. 19 st. 2).

Readings the proof rests on.
* 'Od x do y' includes both ends, as in BIH-0759. The last band begins 'preko 25 godina', so an officer with exactly 25 years has an increase only if 'od 20 do 25 godina' includes 25.
  With 'do 5 godina' read as below five years nothing collides (`apart_if_exclusive`).
* The bands for service are alternatives, steps of one ground. St. 2 adds up the days 'po tačkama', that is of the grounds a, b and c, and the bands stand inside one of them. Read to the letter
  as adding both steps at a shared end nothing collides (`no_clash_if_added`), and an officer with exactly five years would get six days for service, one with eight years five
  (`added_exceeds_later_band`).

What does not decide it.
* One act, one item, one date; neither band contains the other. KU čl. 5 st. 3 (the more favourable right) speaks of a right regulated differently by the laws, the agreement, a work rulebook or a
  contract, not by two lines of the agreement. The law's table has the same overlap, so the higher act settles nothing.
* The ceiling of 30 days: at five years the leave itself differs unless the other increases reach ten days (`leave_differs_at_five`). At 20 years it does not, as everyone has at least three days for
  education and 18 + 3 + 9 is already 30 (`leave_same_at_twenty`): there only the increases differ.

Time: KU applies from 1. 5. 2025 (čl. 80) for one year and 90 days more (čl. 74), to 29. 7. 2026; leave fixed in that time is enough, so the finding does not rest on the extension in 8/26
(BIH-3249).

Modelling choices.
* Situation: a police officer by the length of service, in whole months, when the leave is fixed. Below three years there is no increase for service; not modelled.
* Conduct: the working days added to the base for service, the other grounds being the same whichever band is taken.
-/

namespace BihLaw.Findings.Bih3248

open BihLaw BihLaw.Patterns

/-- A police officer of the canton whose annual leave is being fixed. -/
structure Officer where
  /-- Service ('ostvareni radni staž') when the leave is fixed. -/
  service : Qty .month
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 7/25", article }

/-- A line 'za ostvareni radni staž od … do …' of čl. 26 st. 1 tač. b, both ends included, and the working days it adds. -/
def row (line : String) (lo hi : Qty .month) (added : Nat) : ClassRule Officer .month .workingDay :=
  { source := kuSource ("čl. 26 st. 1 tač. b alineja " ++ line)
    enacted := 20250501
    measure := Officer.service
    band := { lower := .atLeast lo, upper := .atMost hi }
    outcome := workingDays added }

/-- KU čl. 26 st. 1 tač. b, first line: "Polazna osnova godišnjeg odmora … uvećava se …: b) po osnovu radnog staža: - za ostvareni radni staž od 3 do 5 godina, 2 radna dana".

Conditions encoded: from three to five years of service, both included. Compliant: 2 working days are added. -/
def threeToFive : ClassRule Officer .month .workingDay := row "1" (years 3) (years 5) 2

/-- KU čl. 26 st. 1 tač. b, second line: "- za ostvareni radni staž od 5 do 7 godina, 4 radna dana".

Conditions encoded: from five to seven years of service, both included. Compliant: 4 working days are added. -/
def fiveToSeven : ClassRule Officer .month .workingDay := row "2" (years 5) (years 7) 4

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
is both. One item of one paragraph, neither band narrower than the other (four years are in the first only, six in the
second only), no clause on priority: the collision is genuine. -/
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

/-- The increases differ in the same way at every other shared end of the list: 7, 10, 12, 15 and 20 years. -/
theorem other_shared_ends :
    Collide (row "2" (years 5) (years 7) 4).toNorm (row "3" (years 7) (years 10) 5).toNorm ⟨years 7⟩ ∧
    Collide (row "3" (years 7) (years 10) 5).toNorm (row "4" (years 10) (years 12) 6).toNorm ⟨years 10⟩ ∧
    Collide (row "4" (years 10) (years 12) 6).toNorm (row "5" (years 12) (years 15) 7).toNorm ⟨years 12⟩ ∧
    Collide (row "5" (years 12) (years 15) 7).toNorm (row "6" (years 15) (years 20) 9).toNorm ⟨years 15⟩ ∧
    Collide (row "6" (years 15) (years 20) 9).toNorm (row "7" (years 20) (years 25) 11).toNorm ⟨years 20⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;>
    exact collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- The whole leave by čl. 19 st. 2 and 26 st. 2: 18 days, the increases on the other grounds (tač. a, c) and the one for service, at most 30. -/
def leave (other service : Nat) : Nat := min 30 (18 + other + service)

/-- At five years the leave itself differs, unless the other increases reach ten days. -/
theorem leave_differs_at_five (other : Nat) (h : other < 10) : leave other 2 ≠ leave other 4 := by
  unfold leave; omega

/-- At 20 years the ceiling makes the leave the same: everyone has at least three days for education (tač. a). -/
theorem leave_same_at_twenty (other : Nat) (h : 3 ≤ other) : leave other 9 = leave other 11 := by
  unfold leave; omega

/-- Control, the other reading: with 'do 5 godina' read as below five years the bands never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast (years 3), .below (years 5)⟩ : Band .month)
    ⟨.atLeast (years 5), .atMost (years 7)⟩ :=
  Band.halfOpen_disjoint _ _ _

/-- Control, the literal reading of 'zbir svih dodatnih dana' (st. 2): each line only adds its days to a sum, so it asks for at least its own days. -/
theorem no_clash_if_added (o : Officer) :
    ¬ Deontic.Clash (atLeast fun _ => workingDays 2) (atLeast fun _ => workingDays 4) o :=
  not_clash_atLeast_atLeast _ _ o

/-- What that reading gives: more for service at exactly five years than the five days 'od 7 do 10 godina'. -/
theorem added_exceeds_later_band : (workingDays 5) < (workingDays (2 + 4)) := by decide

end BihLaw.Findings.Bih3248
