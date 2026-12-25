import BihLaw.Defects

/-!
# BIH-2135 (rejected): the request within 60 days of the birth (Kanton Sarajevo social protection law čl. 167) is no impossible duty

Formalized in MH-1576. Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (38/14 consolidated, amendments to 13/25
applied in `corpus/`):
* čl. 167 st. 1: 'Za ostvarivanje prava iz čl. 148. do 161. ovog zakona, zahtjev se podnosi u roku od 60 dana od dana poroda.'
* čl. 167 st. 2: 'Ukoliko je zahtjev podnesen po isteku ovog roka, pravo teče od prvog dana u mjesecu u kojem je zahtjev podnesen.'
* čl. 159 st. 2: an unemployed father may have the additional aid on the mother's death, her leaving the child or her taking up work.
* čl. 156 st. 3: the aid is paid 'najduže godinu dana od dana porođaja'.

**What st. 2 leaves of st. 1.** St. 2 admits a request made after the 60 days and says what it brings: the right runs from the first day of the month of the
request. No provision refuses a late request or fines it (čl. 173 and 175 name none). So čl. 167 as a whole asks for a request, and the 60 days decide
only from when the right runs. The father whose right arises later files then, as st. 2 provides. If he files in the month in which his right arises he
loses nothing. With st. 1 alone the duty would be impossible (`impossible_if_alone`); in BIH-0143 no provision admitted the late decision, and a fine
stood behind the time limit.
-/

namespace BihLaw.Findings.Bih2135

open BihLaw

/-- A right of čl. 148 to 161. Days are counted from the birth. -/
structure Right where
  /-- the day on which the right arises -/
  arises : Nat
  /-- within the year of čl. 156 st. 3 -/
  withinYear : arises ≤ 365

/-- Čl. 167. Conditions: whoever claims a right of čl. 148 to 161. Conduct: the day of the request. Compliant: a request made once the right has
arisen, within 60 days of the birth, or later where st. 2 is read with st. 1 (`lateAdmitted`). -/
def request (lateAdmitted : Bool) : Norm Right Nat :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
        gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := "čl. 167" }
    scope := fun _ => True
    deontic := .duty fun r day => r.arises ≤ day ∧ (day ≤ 60 ∨ lateAdmitted = true) }

/-- The rejection: read with st. 2, a request on the day the right arises is always one the article provides for. -/
theorem not_defect : ¬ ImpossibleDuty (request true) :=
  not_impossibleDuty_of_meetable (n := request true) rfl fun r _ => ⟨r.arises, Nat.le_refl _, .inr rfl⟩

/-- What the candidate rested on: st. 1 without st. 2. The mother dies on day 150. -/
theorem impossible_if_alone : ImpossibleDuty (request false) := by
  refine (impossibleDuty_iff (n := request false) rfl).2
    ⟨⟨150, by decide⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro d ⟨h, h'⟩
  have h1 : 150 ≤ d := h
  rcases h' with h2 | h2
  · omega
  · exact Bool.noConfusion h2

end BihLaw.Findings.Bih2135
