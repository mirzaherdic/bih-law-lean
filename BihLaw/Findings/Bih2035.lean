import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2035 (rejected): a vacant teaching post covered by a contract for temporary and occasional work (Brčko Zakon o obrazovanju u osnovnim i srednjim školama čl. 117a, 117b), public employees chosen by open competition (Statut čl. 20 st. 2)

Formalized in MH-1468, alike with BIH-2036.

Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine (21/24, consolidated, 27/26, 35/26):
* čl. 113 st. 1: teachers 'zasnivaju radni odnos u školi na osnovu javnog konkursa';
* čl. 117a st. 1: 'Izuzetno od članova 113 i 114 ovog zakona nastavu u školama mogu izvoditi i lica angažovana po drugom osnovu'; st. 2: by a
  contract 'o obavljanju privremenih i povremenih poslova';
* čl. 117b st. 1: with the Government's consent, for '… b) nedostatka, odnosno upražnjenih pozicija'; st. 2: 'može trajati do popunjavanja
  pozicije putem javnog konkursa', to be announced within three months.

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

namespace BihLaw.Findings.Bih2035

/-- On what basis the person works (Zakon o radu, 'RADNI ODNOS I RAD VAN RADNOG ODNOSA'). -/
inductive Basis where
  | employment
  | temporaryContract
  deriving Repr, DecidableEq

/-- A person taken on for a teaching post in a public institution of the District. The persons čl. 20 st. 2 exempts (mayor, deputies, …) hold
other posts. -/
structure Engagement where
  basis : Basis
  /-- The post is vacant or lacks staff (čl. 117b st. 1 tač. b). -/
  vacant : Bool
  /-- The Government has consented. -/
  consent : Bool
  /-- The post has not yet been filled by public competition (čl. 117b st. 2). -/
  beforeFilling : Bool
  /-- The general and special conditions for the post are met (čl. 117c). -/
  qualified : Bool
  /-- The person comes from an employment service's records (čl. 117d). -/
  fromRecords : Bool
  deriving Repr

/-- The meaning of 'javni zaposlenik' (Statut čl. 20 st. 4). -/
inductive Reading where
  /-- A person in an employment relationship, paid a 'plaća'. -/
  | employed
  /-- Everyone paid for work in the institution. -/
  | anyPaidWork
  deriving Repr, DecidableEq

/-- Čl. 117a st. 2: 'na radno mjesto nastavnika, stručnog saradnika i saradnika u nastavi, može se angažovati i lice, zaključivanjem ugovora o
obavljanju privremenih i povremenih poslova', with čl. 117b to 117d. Conditions encoded: such a contract, a vacant post, the Government's consent, before
the post is filled, the conditions for the person, the records. Allowed: taking the person on without an open competition and a commission's decision. -/
def stopgap : Norm Engagement Bool :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
                gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)",
                article := "čl. 117a st. 2, čl. 117b st. 1 tač. b, st. 2" }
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

end BihLaw.Findings.Bih2035
