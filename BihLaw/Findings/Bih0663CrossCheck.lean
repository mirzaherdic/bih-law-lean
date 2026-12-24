import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0663, cross-check (MH-1104)

Second formalization, written without reading `BihLaw.Findings.Bih0663` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1104 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (59/07 with 59/09) and
`corpus/canton-tuzlanski/zakon-o-visokom-obrazovanju/` (21/21 consolidated, with 5/22, 11/22, 16/22, 5/25, 14/25
applied by the project).

**The texts.**

* Okvirni zakon čl. 33 st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno
  vrijeme, i to na period na koji je izabran. Nakon isteka tog perioda visokoškolska ustanova dužna je zaključiti novi
  ugovor o radu sa svakim članom akademskog osoblja koji je izabran u isto ili više akademsko zvanje."; st. 2: "Redovni
  profesor zaključuje ugovor o radu na neodređeno vrijeme."; st. 1 and 3: the full professor and the professor of a
  high school are elected "trajno".
* Zakon TK čl. 85 st. 2 repeats st. 4 of čl. 33; st. 3: "Ako je to za njega povoljnije, sa licem iz stava (2) ovog
  člana, na njegov zahtjev, zaključit će se ugovor o radu na neodređeno vrijeme, s tim da takav ugovor prestaje ukoliko
  lice nije steklo uslove za napredovanje u više akademsko zvanje ili nije reizabrano u isto zvanje."; st. 4: "…
  rektor/direktor javne visokoškolske ustanove dužan je isti zaključiti najkasnije u roku od tri mjeseca od dana
  podnošenja zahtjeva."

**Reading.** The contract of st. 3 can end when the person is not re-elected, but it is of indefinite duration and goes
on, without a new contract, when they are: not the contract "na određeno vrijeme … na period na koji je izabran" that
čl. 33 st. 4 prescribes, which must be followed by a new one. The state law exempts only the full professor; it has no
clause for a more favourable contract. 'Povoljnije' is an open term
(`moreFavourable`): st. 3 gives no measure for comparing the two contracts. The heading of čl. 85 and its st. 4 limit the duty to public institutions.

**Changed after the comparison.** The blind version (commit bc1da0b2b) wrote 'povoljnije' as a fact of the situation, on
the ground that an indefinite contract on otherwise the same terms is better on any measure. That is itself a
determination, so the term is now an `OpenTerm`, as in the first module; nothing else changed.

**The norms.** Both bind the institution (its rector or director) and say which contract it has with the staff member
once three months have passed from the request. The conduct is that contract's duration.

**Priority.** Different legal orders: *specialis* and *posterior* do not reach across them. Neither provision has a
clause giving way to the other. Okvirni zakon čl. 63 st. 1 binds the canton ("Zakoni Republike Srpske i kantonalni
zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona"), and st. 2 leaves to the cantons only
"pitanja … koja nisu regulirana ovim zakonom", which this one is not. Neither norm is settled: a genuine conflict.
Transitional rules (Okvirni zakon čl. 57 and 59, TK čl. 154 and 155) concern cases begun before the laws; the
witness is a present one.
-/

namespace BihLaw.Findings.Bih0663CrossCheck

open BihLaw

/-- The contract of a member of staff who asked for an indefinite one, three months after the request. -/
structure Situation where
  /-- elected to an academic title ('akademsko osoblje') -/
  academicStaff : Bool
  /-- the period of election in months; `none`: elected permanently ('trajno': redovni profesor, profesor visoke
  škole) -/
  electedMonths : Option Nat
  /-- "javne visokoškolske ustanove" -/
  publicInstitution : Bool
  /-- "na njegov zahtjev" -/
  requested : Bool
  /-- a theological faculty, school or academy -/
  theological : Bool
  deriving DecidableEq, Repr

/-- The duration of the contract concluded. -/
inductive Conduct where
  | fixedTerm (months : Nat)
  | indefinite
  deriving DecidableEq, Repr

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def tk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25"
    article }

/-- Okvirni zakon čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i
akademije." -/
def theologicalState : Exception Situation :=
  { source := okvirni "čl. 65", holds := fun s => s.theological = true }

/-- Zakon TK čl. 160 st. 1: "Odredbe ovog zakona ne odnose se na teološke fakultete i visoke teološke škole." -/
def theologicalCanton : Exception Situation :=
  { source := tk "čl. 160 st. 1", holds := fun s => s.theological = true }

theorem not_theological {n : Norm Situation Conduct} {e : Exception Situation} {s : Situation}
    (hn : n.exceptions = [e]) (hs : n.scope s) (he : ¬ e.holds s) : n.applies s := by
  refine ⟨hs, ?_⟩
  rw [hn]
  intro x hx
  cases List.mem_singleton.mp hx
  exact he

/-- "Ako je to za njega povoljnije" (Zakon TK čl. 85 st. 3). -/
def moreFavourable : OpenTerm Situation :=
  { term := "Ako je to za njega povoljnije"
    source := tk "čl. 85 st. 3"
    decidedBy := "the rector or director deciding on the request, under review by the court in an employment dispute"
    why := "the law gives no measure for comparing the fixed-term and the indefinite contract" }

/-- Okvirni zakon čl. 33 st. 4: "na određeno vrijeme, i to na period na koji je izabran". Conditions: academic staff
elected for a period (st. 2 gives the full professor, elected permanently, an indefinite contract). -/
def forElectionPeriod : Norm Situation Conduct :=
  { source := okvirni "čl. 33 st. 4"
    enacted := 20070815
    scope := fun s => s.academicStaff = true ∧ s.electedMonths.isSome = true
    exceptions := [theologicalState]
    deontic := .duty fun s c => ∃ m, s.electedMonths = some m ∧ c = .fixedTerm m }

/-- Zakon TK čl. 85 st. 3 and 4: "Ako je to za njega povoljnije, sa licem iz stava (2) ovog člana, na njegov zahtjev,
zaključit će se ugovor o radu na neodređeno vrijeme"; the rector or director "dužan je isti zaključiti najkasnije u roku
od tri mjeseca". Conditions: academic staff elected for a period (st. 2), a public institution, the request, and that it
is more favourable. -/
def indefiniteOnRequest : Norm Situation Conduct :=
  { source := tk "čl. 85 st. 3 i 4"
    scope := fun s => s.academicStaff = true ∧ s.electedMonths.isSome = true ∧ s.publicInstitution = true ∧
      s.requested = true ∧ moreFavourable.Holds s
    exceptions := [theologicalCanton]
    deontic := .duty fun _ c => c = .indefinite }

/-- A docent of a public university, elected for five years, asked for an indefinite contract on otherwise the same
terms. -/
def witness : Situation :=
  { academicStaff := true, electedMonths := some 60, publicInstitution := true, requested := true
    theological := false }

theorem collide (h : Determined [moreFavourable] witness) :
    Collide forElectionPeriod indefiniteOnRequest witness := by
  refine ⟨not_theological rfl ⟨rfl, rfl⟩ ?_, not_theological rfl ⟨rfl, rfl, rfl, rfl, h _ (List.mem_singleton.mpr rfl)⟩ ?_, ?_⟩
  · simp [theologicalState, witness]
  · simp [theologicalCanton, witness]
  · intro c ⟨⟨m, _, h1⟩, h2⟩
    cases h1.symm.trans h2

theorem unsettled : ¬ Settled forElectionPeriod indefiniteOnRequest ∧ ¬ Settled indefiniteOnRequest forElectionPeriod :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a docent of a public university, elected for five years, asked for a contract of indefinite duration.
If that contract is more favourable to them (the open term): čl. 33 st. 4 requires a fixed-term contract for those five years; čl. 85 st. 3 and 4 oblige the rector
to conclude an indefinite one within three months. -/
theorem conflict (h : Determined [moreFavourable] witness) :
    GenuineConflict forElectionPeriod indefiniteOnRequest :=
  ⟨witness, collide h, unsettled⟩

/-- Control: without a request, the canton's st. 3 does not apply (its st. 2 then agrees with the state law). -/
theorem no_collide_without_request :
    ¬ Collide forElectionPeriod indefiniteOnRequest { witness with requested := false } :=
  fun h => absurd h.2.1.1.2.2.2.1 (by decide)

/-- Control: a full professor, elected permanently, is outside both. -/
theorem no_collide_permanent :
    ¬ Collide forElectionPeriod indefiniteOnRequest { witness with electedMonths := none } :=
  fun h => absurd h.1.1.2 (by decide)

end BihLaw.Findings.Bih0663CrossCheck
