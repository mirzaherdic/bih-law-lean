import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409


/-!
# BIH-0517: the rulebook on medical examinations due "u roku od tri mjeseca od dana stupanja na snagu ovog Zakona", a period that ended seventeen years before 8/24 wrote the duty

Unsko-sanski kanton, Zakon o policijskim službenicima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona
27/24 – prečišćeni tekst), čl. 133 st. 2: "U roku od tri mjeseca od dana stupanja na snagu ovog Zakona ministar će u
saradnji sa Ministarstvom zdravstva, rada i socijalne politike donijeti pravilnik o redovnom i vanrednom zdravstvenom
pregledu policijskih službenika." ("ministar će … donijeti": the future tense of the transitional provisions states
a duty.) The consolidated text does not mark which law wrote which provision. The Zakon o izmjenama i dopunama Zakona
o policijskim službenicima USK (Službeni glasnik USK 8/24, item 314; adopted by the Assembly on 7. 3. 2024, Broj:
01/1-2-45-285/24; read in the gazette in MH-543 and again in MH-557) wrote every provision of this finding:
čl. 36 "U članu 133. dodaje se nova alineja 17. koja glasi: - evidencijama i registrima (član 34.)." (tač. q) of the
consolidated text) and "U istom članu dodaje se novi stav (2) koji glasi: „(2) U roku od tri mjeseca od dana
stupanja na snagu ovog Zakona ministar će …“"; čl. 5 "Iza člana 38. dodaju se novi članovi 38a. i 38b. koji
glase:"; čl. 31 "Iza člana 114. dodaje se novi član 114a. i 114b. koji glase:". It also replaced čl. 34 whole (its čl. 4)
("Član 34. mijenja se i glasi:"), whose st. 4 is the basis of the regulation on records of tač. q).

**The reading.** Inside the act, "ovaj Zakon" is the Zakon o policijskim službenicima USK of 14/06 (čl. 139: "Zakon o
policijskim službenicima Unsko-sanskog kantona – objavljen u Službenom glasniku Unsko-sanskog kantona, broj:
14/06"), which was in force before 1. 1. 2007 (čl. 126 st. 5: "… do kojeg će doći nakon stupanja na snagu ovog
Zakona, a prije 1. 1. 2007. godine …"). 14/06 appeared on 5 September 2006 (the issue's masthead) and entered into
force on the eighth day (its čl. 140, "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja …", not carried into
27/24), 13 September 2006. Read so (`Reading.act`, the reading of BIH-0409; for tač. q), whose lead-in "U roku od tri
mjeseca od stupanja na snagu ovog Zakona ministar će donijeti propise o:" is the text of 14/06, the reading of
BIH-0410), the three months ended on 13 December 2006 and the 30 days on 13 October 2006. 8/24 appeared on 8 March
2024 and entered into force on the eighth day (its čl. 39), 16 March 2024 (`meta.json` notes). On the corpus alone
(čl. 126 st. 5) the three months of st. 2 ended before 1 April 2007 whatever day of 2006 or earlier 14/06 entered into
force (`defect_of_before2007`). The other reading (`Reading.amendingLaw`) counts from 8/24's entry into force; each
duty is then meetable (`amendingLaw_meetable`). The finding rests on the first reading and says so.
-/

namespace BihLaw.Findings.Bih0517

open BihLaw
open BihLaw.Findings.Bih0409 (not_between plusMonths Reading)

/-- 14/06: published 5 September 2006 (masthead), in force on the eighth day (its čl. 140). -/
def published14 : Date := ⟨2006, 9, 5⟩
def inForce14 : Date := published14.addDays 8
theorem inForce14_eq : inForce14 = ⟨2006, 9, 13⟩ := by decide +kernel

/-- 8/24: adopted 7 March 2024, published 8 March 2024 (masthead), in force on the eighth day (its čl. 39). -/
def adopted8 : Date := ⟨2024, 3, 7⟩
def published8 : Date := ⟨2024, 3, 8⟩
def inForce8 : Date := published8.addDays 8
theorem inForce8_eq : inForce8 = ⟨2024, 3, 16⟩ := by decide +kernel

/-- The periods of the provisions: three months, or 30 days. -/
inductive Period where
  | months (k : Nat)
  | days (k : Nat)

def Period.after : Period → Date → Date
  | .months k, d => plusMonths d k
  | .days k, d => d.addDays k

def start : Reading → Date
  | .act => inForce14
  | .amendingLaw => inForce8

/-- The last day of the period "od (dana) stupanja na snagu ovog Zakona", on each reading. -/
def deadline (π : Period) (r : Reading) : Date := π.after (start r)

theorem deadline_months_act : deadline (.months 3) .act = ⟨2006, 12, 13⟩ := by decide +kernel
theorem deadline_days_act : deadline (.days 30) .act = ⟨2006, 10, 13⟩ := by decide +kernel
theorem deadline_months_amendingLaw : deadline (.months 3) .amendingLaw = ⟨2024, 6, 16⟩ := by decide +kernel
theorem deadline_days_amendingLaw : deadline (.days 30) .amendingLaw = ⟨2024, 4, 15⟩ := by decide +kernel

/-- The body a provision charges (the minister, or the Odsjek za pravne i kadrovske poslove Uprave policije) on a
day, and what it must do. -/
structure Situation where
  /-- the addressee is the body the provision names -/
  addressee : Bool
  /-- the day of the situation -/
  day : Date
  /-- what the provision asks rests on a provision 8/24 wrote: the rulebook of čl. 133 st. 2; the regulation on
  records and registers of čl. 34 (replaced by 8/24) under tač. q); the alignment of approvals with the conditions of
  čl. 38a and the books of records of approvals under čl. 38a st. 2 (čl. 38b); the record of suspended officers
  (čl. 114b) -/
  newBasis : Bool

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst",
    article }

/-- The duty of `article`, with period `π`:
* čl. 133 st. 2 (minister, three months, quoted above);
* čl. 133 tač. q) ("U roku od tri mjeseca od stupanja na snagu ovog Zakona ministar će donijeti propise o: … q)
  evidencijama i registrima (član 34.).");
* čl. 38b st. 1 ("Odsjek za pravne i kadrovske poslove Uprave policije poslove će po službenoj dužnosti u roku od 30
  dana od dana stupanja na snagu ovog Zakona provesti postupak usklađivanja uvjeta za obavljanje dodatne aktivnosti
  sa izdatim odobrenjima iz člana 38. stav (1) tačka b) Zakona.");
* čl. 38b st. 2 ("… će u roku od tri mjeseca od dana stupanja na snagu ovog Zakona uspostaviti knjige evidencije o
  izdatim odobrenjima iz stava (2) člana 38a. Zakona.");
* čl. 114b ("Odsjek nadležan za pravne i kadrovske poslove Uprave policije će u roku od 30 dana od dana stupanja na
  snagu ovog Zakona uspostaviti evidenciju policijskih službenika kojima je … izrečena suspenzija.").

Conditions encoded: the addressee is the body the provision names, on a day the provision governs (from 8/24's entry
into force, 16 March 2024; the provision did not exist before). No exception is written elsewhere.

Complying (conduct: the day the act is done): what rests on no provision of 8/24 needs nothing here (counting it as
complying only helps compliance); otherwise it is done on a calendar day no later than the last day of the period,
and not before the Assembly adopted 8/24 (7 March 2024): a rulebook, a procedure or a record under provisions that
are not yet a law's cannot be made. -/
def dutyAt (article : String) (π : Period) (r : Reading) : Norm Situation Date :=
  { source := src article,
    enacted := 20240316,
    scope := fun s => s.addressee = true ∧ inForce8 ≤ s.day,
    deontic := .duty fun s d =>
      s.newBasis = false ∨ (d.Valid ∧ d ≤ deadline π r ∧ adopted8 ≤ d) }

/-- čl. 133 st. 2 on the reading the finding rests on. -/
def medicalRulebook : Norm Situation Date := dutyAt "čl. 133 st. 2" (.months 3) .act

/-- The witness: the minister on 16 March 2024, when 8/24 enters into force, with no rulebook on regular and
extraordinary medical examinations of police officers adopted with the Ministry of Health, Labour and Social Policy.
Complying would need the rulebook adopted by 13 December 2006 and not before 7 March 2024, and no day is both. -/
def witness : Situation := ⟨true, ⟨2024, 3, 16⟩, true⟩

theorem impossible (article : String) (π : Period) (h : deadline π .act < adopted8) :
    ImpossibleDuty (dutyAt article π .act) := by
  refine (impossibleDuty_iff (n := dutyAt article π .act) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [dutyAt]⟩, ?_⟩
  intro d hd
  rcases hd with hd | ⟨_, h1, h2⟩
  · exact Bool.noConfusion hd
  · exact not_between h ⟨h1, h2⟩

theorem defect : ImpossibleDuty medicalRulebook := impossible _ _ (by decide +kernel)

theorem defect_q : ImpossibleDuty (dutyAt "čl. 133 tač. q" (.months 3) .act) := impossible _ _ (by decide +kernel)

theorem defect_38b_1 : ImpossibleDuty (dutyAt "čl. 38b st. 1" (.days 30) .act) := impossible _ _ (by decide +kernel)

theorem defect_38b_2 : ImpossibleDuty (dutyAt "čl. 38b st. 2" (.months 3) .act) :=
  impossible _ _ (by decide +kernel)

theorem defect_114b : ImpossibleDuty (dutyAt "čl. 114b" (.days 30) .act) := impossible _ _ (by decide +kernel)

/-- On the corpus alone: whatever valid day before 1 January 2007 14/06 entered into force (čl. 126 st. 5), three
months from it ended before 8/24 was adopted, so st. 2 is impossible counted from that day too. -/
theorem defect_of_before2007 (e : Date) (he : e.Valid) (hlt : e < ⟨2007, 1, 1⟩) :
    ImpossibleDuty { medicalRulebook with
      deontic := .duty fun s d => s.newBasis = false ∨ (d.Valid ∧ d ≤ plusMonths e 3 ∧ adopted8 ≤ d) } := by
  have hb : plusMonths e 3 < adopted8 := by
    obtain ⟨h1, h2, h3, h4⟩ := he
    have := Date.daysIn_le e.year e.month
    rw [Date.lt_def] at hlt ⊢
    simp only [Date.key, plusMonths, adopted8] at hlt ⊢
    omega
  refine (impossibleDuty_iff rfl).2 ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [medicalRulebook, dutyAt]⟩, ?_⟩
  intro d hd
  rcases hd with hd | ⟨_, h1, h2⟩
  · exact Bool.noConfusion hd
  · exact not_between hb ⟨h1, h2⟩

/-- Control: counted from 8/24's entry into force, each duty can be met in every situation it governs (the act done
on 16 March 2024, for instance). -/
theorem amendingLaw_meetable (article : String) (π : Period) (hπ : inForce8 ≤ deadline π .amendingLaw) :
    ¬ ImpossibleDuty (dutyAt article π .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := dutyAt article π .amendingLaw) rfl
    fun _ _ => ⟨inForce8, Or.inr ⟨by decide +kernel, hπ, by decide +kernel⟩⟩

theorem amendingLaw_meetable_months (article : String) :
    ¬ ImpossibleDuty (dutyAt article (.months 3) .amendingLaw) := amendingLaw_meetable _ _ (by decide +kernel)

theorem amendingLaw_meetable_days (article : String) :
    ¬ ImpossibleDuty (dutyAt article (.days 30) .amendingLaw) := amendingLaw_meetable _ _ (by decide +kernel)

end BihLaw.Findings.Bih0517
