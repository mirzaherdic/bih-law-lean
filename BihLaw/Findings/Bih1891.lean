import BihLaw.Findings.Bih1890

/-!
# BIH-1891: stateless person's travel document while proceedings to cancel the residence have only been started: a right (state Zakon o putnim ispravama čl. 3 st. 2) vs refused (rulebook 65/16 čl. 7 st. 1 tač. e)

Formalized in MH-1390. The right, its exceptions (every ground of refusal of the two laws) and their quotes: `Bih1890.lean`.

* Rulebook čl. 7 st. 1 tač. e: refusal 'ako je protiv podnosioca zahtjeva, od strane Službe pokrenut postupak otkaza boravka ili protjerivanja;'.
* Residence stays approved until the decision. Aliens law čl. 98 st. 1: 'Rješenje o otkazu boravka donosi Služba …'; st. 4: 'Žalba odgađa
  izvršenje rješenja.' Čl. 45 st. 2 has the document returned by the foreigner 'kojem je otkazan boravak': after the cancellation, not when
  proceedings start. Čl. 98 st. 5 takes travel documents away 'Do dana napuštanja teritorije BiH', which presupposes a decision to leave.

**May the bylaw add the ground?** (the question MH-1390 had to settle first). Aliens law čl. 46 st. 2 lets the ministry prescribe 'forma, izgled i
sadržaj putne isprave …, potrebni dokumenti koji se prilažu uz zahtjev za izdavanje, postupanje prilikom izdavanja i druga tehnička pitanja'.
Read here as no such power: the article is headed 'Podzakonski propisi o tehničkim pitanjima …', and 'i druga tehnička pitanja' puts the handling
of the issue among technical matters; when the document is not issued is the subject of an article of the law, čl. 44 ('Neizdavanje putnih isprava
za strance'), which leaves nothing to a bylaw; and travel law čl. 3 st. 2 gives the right in accordance with the two laws, not with bylaws. So
the ground is no exception of the right, and the right does not yield to the rulebook.

**Public order.** Many grounds of cancellation (čl. 96 st. 1) are also matters of public order, on which čl. 44 st. 1 tač. c refuses the document
by itself. The witness has one that need not be: tač. p, a long absence without notice.
-/

namespace BihLaw.Findings.Bih1891

open BihLaw.Findings.Bih1890

/-- Rulebook čl. 7 st. 1 tač. e (quoted above). Condition encoded: the Service has started proceedings to cancel the residence or to expel. -/
def refuseOnceStarted : Norm Application Decision :=
  refusal "čl. 7 st. 1 tač. e" (fun a => a.cancellationStarted = true)

/-- Witness: temporary residence with more than three months left; proceedings to cancel it have been started over a long absence. -/
def witness : Application :=
  { stateless := true, residenceApproved := true, timeLeft := .overThreeMonths, conventionConditions := true, complete := true,
    proceedings := false, consent := false, procedureCodeBar := false, unservedPenalty := false, courtRequest := false,
    issueBanned := false, cancellationStarted := true }

/-- The Service has started proceedings to cancel a stateless person's temporary residence because of an absence of more than 180 days, and has
not decided. The residence is still approved and no ground of refusal of the laws is present, so the person has the right to the document; the
rulebook orders a refusal because proceedings have begun. The Service has not found that public order requires a refusal, nor a well-founded
suspicion under travel law čl. 21 st. 2 (hypotheses). -/
theorem conflict (ho : ¬ publicOrder.Holds witness) (hs : ¬ smugglingSuspicion.Holds witness) :
    GenuineConflict right refuseOnceStarted :=
  ⟨witness,
    ⟨right_applies rfl rfl rfl rfl rfl rfl rfl (Or.inl rfl) rfl hs ho,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, .issue, rfl, Decision.noConfusion⟩,
    unsettled _ rfl (fun _ h => h)⟩

/-- Control: once the residence is cancelled the law gives no right, and nothing collides. -/
theorem no_collision_once_cancelled (a : Application) (h : a.residenceApproved = false) : ¬ Collide right refuseOnceStarted a := by
  intro hc
  have h' : a.residenceApproved = true := hc.1.1.2.1
  rw [h] at h'
  exact Bool.noConfusion h'

/-- Control: where public order requires a refusal, the law refuses too. -/
theorem no_collision_if_public_order (a : Application) (h : publicOrder.Holds a) : ¬ Collide right refuseOnceStarted a :=
  not_collide_of_defeated_left ⟨{ source := aliensLawSrc "čl. 44 st. 1 tač. c", holds := publicOrder.Holds }, by simp [right, grounds], h⟩

end BihLaw.Findings.Bih1891
