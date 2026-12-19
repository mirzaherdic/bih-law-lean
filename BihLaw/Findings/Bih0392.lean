import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0392: severance of a USK police officer dismissed as surplus with exactly 15 years of service: nine monthly salaries (čl. 92 st. 2) vs twelve (čl. 92 st. 3), settled by the most-favourable-right clause (čl. 97 st. 2)

Zakon o policijskim službenicima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni
tekst; `corpus/canton-unsko-sanski/zakon-o-policijskim-sluzbenicima-unsko-sanskog-kantona`). Formalized in MH-622.

The provisions.
* Čl. 92 st. 1: "U slučaju otpuštanja zbog viška policijskih službenika u skladu sa odredbama ovog Zakona, otpušteni
  policijski službenik ima pravo na otpremninu koja odgovara iznosu plaće koju je primao u vrijeme kada je proglašen
  viškom, obračunate za period od šest mjeseci."
* Čl. 92 st. 2: "Policijski službenik koji ima 10-15 godina radnog staža ima pravo na otpremninu u iznosu od 9
  mjesečnih plaća."
* Čl. 92 st. 3: "Otpremnina iz stava (1) ovog člana iznosi 12 mjesečnih plaća za policijske službenike koji imaju
  najmanje 15 godina radnog staža."
* Čl. 97 st. 2: "Ukoliko je neko pravo iz radnog odnosa drugačije uređeno ovim Zakonom, kolektivnim ugovorom ili
  Zakonom o radu primjenjuje se za policijskog službenika najpovoljnije pravo."

**The collision.** Read with both ends included, '10-15 godina' and 'najmanje 15 godina' both take an officer with
exactly 15 years of service: st. 2 fixes nine monthly salaries, st. 3 twelve, and no payment is both (`collide`).
St. 2 is read with st. 1 (it is a paragraph of the article on the rights of surplus officers dismissed so; its
'otpremnina' is st. 1's), as st. 3 is ('Otpremnina iz stava (1)'). Their conditions cross at 15 years only, one act,
so neither *specialis* nor *posterior* decides (`unsettled_without_clause`, the pair with no clause on priority).

**The express clause.** Čl. 97 st. 2 applies the most favourable right where a right from employment is regulated
differently "ovim Zakonom, kolektivnim ugovorom ili Zakonom o radu". The severance is a right from employment, and at
15 years it is regulated differently by this Law (nine salaries in st. 2, twelve in st. 3). The words name this Law
as one of the sources that may regulate the right differently and do not require the difference to lie between two
of the sources; read so, the clause reaches two paragraphs of the Law itself and makes st. 2 give way to st. 3 where
both govern, since twelve salaries are the more favourable right. This is the reading taken (the finding's
`rejected_reason` says so): st. 2 `yields` to st. 3, and st. 3 is settled over st. 2 (`settled`). On the other
reading (the clause compares the three sources only), the pair stays an unsettled collision
(`unsettled_without_clause`).

Modelling choices.
* Situation: an officer dismissed as surplus under the Law, with whole years of service (the article counts service
  in years only). Conduct: the number of monthly salaries paid as severance.
* '10-15' is read with both ends included; read as from 10 to under 15, the paragraphs never meet and there is no
  collision at all. Either way the finding is no defect.
* St. 1 (six salaries) is settled against st. 2 and st. 3 by *specialis* and not modelled.
-/

namespace BihLaw.Findings.Bih0392

/-- A police officer of the Police Administration of the canton (čl. 2 st. 1). -/
structure Officer where
  /-- dismissed as surplus in accordance with the Law (čl. 68 st. 5, čl. 92 st. 1) -/
  dismissedAsSurplus : Bool
  /-- years of service ('godina radnog staža'), whole years -/
  yearsOfService : Nat
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article }

/-- Čl. 92 st. 2 (read with st. 1): "Policijski službenik koji ima 10-15 godina radnog staža ima pravo na otpremninu
u iznosu od 9 mjesečnih plaća."

Conditions encoded: dismissed as surplus (st. 1); 10 to 15 years of service, both ends included. Compliant: nine
monthly salaries. `yields`: čl. 97 st. 2, "Ukoliko je neko pravo iz radnog odnosa drugačije uređeno ovim Zakonom,
kolektivnim ugovorom ili Zakonom o radu primjenjuje se za policijskog službenika najpovoljnije pravo", gives the more
favourable twelve salaries of st. 3 priority where both govern. -/
def nineSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 2"
    scope := fun s => s.dismissedAsSurplus = true ∧ 10 ≤ s.yearsOfService ∧ s.yearsOfService ≤ 15
    yields := fun src' => src' = src "čl. 92 st. 3"
    deontic := .duty fun _ n => n = 9 }

/-- Čl. 92 st. 3: "Otpremnina iz stava (1) ovog člana iznosi 12 mjesečnih plaća za policijske službenike koji imaju
najmanje 15 godina radnog staža."

Conditions encoded: dismissed as surplus (st. 1, 'Otpremnina iz stava (1)'); at least 15 years of service. Compliant:
twelve monthly salaries. -/
def twelveSalaries : Norm Officer Nat :=
  { source := src "čl. 92 st. 3"
    scope := fun s => s.dismissedAsSurplus = true ∧ 15 ≤ s.yearsOfService
    deontic := .duty fun _ n => n = 12 }

/-- St. 2 as it reads without čl. 97 st. 2: the same norm with no clause on priority. -/
def nineSalariesAlone : Norm Officer Nat := { nineSalaries with yields := fun _ => False }

/-- Witness: an officer with exactly 15 full years of service dismissed as surplus. -/
def witness : Officer := { dismissedAsSurplus := true, yearsOfService := 15 }

/-- Both paragraphs govern the witness and no number of salaries is both nine and twelve. -/
theorem collide : Collide twelveSalaries nineSalaries witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    fun _ ⟨h1, h2⟩ => by rw [h1] at h2; exact absurd h2 (by decide)⟩

/-- Neither paragraph's conditions are narrower than the other's: 20 years is st. 3's only, 10 years st. 2's only. -/
theorem incomparable :
    ¬ MoreSpecific twelveSalaries nineSalaries ∧ ¬ MoreSpecific nineSalaries twelveSalaries :=
  ⟨not_moreSpecific_of (t := { dismissedAsSurplus := true, yearsOfService := 20 })
      ⟨rfl, by decide⟩ (fun ⟨_, _, h⟩ => absurd h (by decide)),
   not_moreSpecific_of (t := { dismissedAsSurplus := true, yearsOfService := 10 })
      ⟨rfl, by decide, by decide⟩ (fun ⟨_, h⟩ => absurd h (by decide))⟩

/-- Čl. 97 st. 2 settles the pair: st. 2 gives way to st. 3 (express), and no rule points to st. 2 (the conditions
cross, one act, and st. 3 neither yields nor is overridden). -/
theorem settled : Settled twelveSalaries nineSalaries := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact incomparable.2 hp.2.2
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨_, hc, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases hc
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- The rejection: with čl. 97 st. 2, the collision at 15 years is no genuine conflict anywhere. -/
theorem not_genuine : ¬ GenuineConflict twelveSalaries nineSalaries :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- Control: without čl. 97 st. 2 the same collision would be genuine (one act, crossing conditions, no clause). -/
theorem unsettled_without_clause : GenuineConflict twelveSalaries nineSalariesAlone :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0392
