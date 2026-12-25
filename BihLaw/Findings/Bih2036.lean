import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2036 (rejected): a vacant preschool post covered by a contract for temporary and occasional work (Brčko Zakon o predškolskom vaspitanju i obrazovanju čl. 33b, 33c), public employees chosen by open competition (Statut čl. 20 st. 2)

Formalized in MH-1468, alike with BIH-2035.

Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine (13/07 to 31/25):
* čl. 33b: 'Izuzetno od člana 33a, na radno mjesto odgajatelja, stručnog saradnika i kuhara može se angažovati lice, zaključivanjem ugovora o
  obavljanju privremenih i povremenih poslova.';
* čl. 33c st. 1: with the Government's consent, for '… b) nedostatka, odnosno upražnjenih pozicija'; st. 2: 'može trajati do popunjavanja pozicije
  putem javnog konkursa', to be announced within three months.

Statut Brčko distrikta Bosne i Hercegovine (17/08, 39/09, 40/26):
* čl. 20 st. 2: 'Svaki javni zaposlenik Distrikta, izuzev gradonačelnika, … biraju se na osnovu otvorenog konkursa uz javni oglas za upražnjeno
  radno mjesto …, nakon čega će nezavisna komisija za izbor donijeti obavezujuću odluku o kandidatima';
* čl. 20 st. 4: 'javni zaposlenik' means 'sve zaposlenike čija se plaća isplaćuje iz budžeta Distrikta', including '… zaposlene u drugim
  institucijama Distrikta koje su osnovane zakonom'.

Zakon o radu Brčko distrikta Bosne i Hercegovine čl. 40, in the chapter 'RADNI ODNOS I RAD VAN RADNOG ODNOSA': the contract for temporary and
occasional work is made for work that is not work 'za koje se zaključuje ugovor o radu' (st. 1), earns a fee ('iznos naknade za izvršeni posao', st. 2), and
the person has breaks 'pod istim uslovima kao i za radnike u radnom odnosu' (st. 3), so is not one of them. Čl. 6 st. 1 tač. d: a worker gets
'plata'.

Čl. 20 of the Statute speaks of 'zaposlenici' and their 'plaća' throughout. On the meaning these words have in the District's law, the person on
such a contract is engaged ('angažovati'), not employed: the Statute's rule does not reach the engagement, and the post itself is still filled
by public competition, as the law says. The norms then never meet (`not_genuine`). They would collide only if everyone paid for work in the
institution were a 'javni zaposlenik' (`clash_if_anyPaidWork`).
-/

namespace BihLaw.Findings.Bih2036

/-- On what basis the person works (Zakon o radu, 'RADNI ODNOS I RAD VAN RADNOG ODNOSA'). -/
inductive Basis where
  | employment
  | temporaryContract
  deriving Repr, DecidableEq

/-- A person taken on for a preschool post in a public institution of the District. The persons čl. 20 st. 2 exempts (mayor, deputies, …) hold
other posts. -/
structure Engagement where
  basis : Basis
  /-- The post is vacant or lacks staff (čl. 33c st. 1 tač. b). -/
  vacant : Bool
  /-- The Government has consented. -/
  consent : Bool
  /-- The post has not yet been filled by public competition (čl. 33c st. 2). -/
  beforeFilling : Bool
  /-- The general and special conditions for the post are met (čl. 33d). -/
  qualified : Bool
  /-- The person comes from an employment service's records (čl. 33e). -/
  fromRecords : Bool
  deriving Repr

/-- The meaning of 'javni zaposlenik' (Statut čl. 20 st. 4). -/
inductive Reading where
  /-- A person in an employment relationship, paid a 'plaća'. -/
  | employed
  /-- Everyone paid for work in the institution. -/
  | anyPaidWork
  deriving Repr, DecidableEq

/-- Čl. 33b: 'na radno mjesto odgajatelja, stručnog saradnika i kuhara može se angažovati lice, zaključivanjem ugovora o obavljanju
privremenih i povremenih poslova', with čl. 33c to 33e. Conditions encoded: such a contract, a vacant post, the Government's consent, before
the post is filled, the conditions for the person, the records. Allowed: taking the person on without an open competition and a commission's decision. -/
def stopgap : Norm Engagement Bool :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o predškolskom vaspitanju i obrazovanju u Brčko distriktu Bosne i Hercegovine",
                gazette := "Službeni glasnik Brčko distrikta BiH 13/07, 19/07, 39/08, 21/10, 48/16, 22/17, 24/20, 13/21, 13/22, 31/23, 31/25",
                article := "čl. 33b, čl. 33c st. 1 tač. b, st. 2" }
    scope := fun e => e.basis = .temporaryContract ∧ e.vacant = true ∧ e.consent = true ∧ e.beforeFilling = true ∧ e.qualified = true ∧
      e.fromRecords = true
    deontic := .permission fun _ competition => competition = false }

/-- Statut čl. 20 st. 2 with st. 4: 'Svaki javni zaposlenik Distrikta … biraju se na osnovu otvorenog konkursa'. Conditions encoded: a public
employee, by the reading. Compliant: chosen by open competition and a commission's decision. -/
def openCompetition (r : Reading) : Norm Engagement Bool :=
  { source := { jurisdiction := .brcko, rank := .constitution, act := "Statut Brčko distrikta Bosne i Hercegovine",
                gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)",
                article := "čl. 20 st. 2, 4" }
    scope := fun e => r = .employed → e.basis = .employment
    deontic := .duty fun _ competition => competition = true }

/-- A person on a contract for temporary and occasional work is not in an employment relationship, so no engagement falls under both. -/
theorem not_genuine : ¬ GenuineConflict stopgap (openCompetition .employed) := by
  intro ⟨e, ⟨⟨⟨ht, _⟩, _⟩, ⟨hs, _⟩, _⟩, _⟩
  have h := hs rfl
  rw [ht] at h
  exact Basis.noConfusion h

/-- What the rejection rests on: if everyone paid for work were a public employee, the engagement would collide with the Statute. -/
theorem clash_if_anyPaidWork : GenuineConflict stopgap (openCompetition .anyPaidWork) :=
  ⟨⟨.temporaryContract, true, true, true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl (fun h => Reading.noConfusion h), ⟨false, rfl, fun h => Bool.noConfusion h⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2036
