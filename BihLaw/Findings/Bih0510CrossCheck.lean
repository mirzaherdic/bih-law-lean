import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0510, cross-check (MH-587)

Second formalization, written without reading `BihLaw.Findings.Bih0510` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Bylaw.** Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20),
made by the Director of the UIO under Zakon o postupku prinudne naplate indirektnih poreza čl. 23 st. 3:

* čl. 23 st. 1: "Plaćanje duga tokom redovnog ili perioda prinudne naplate, po zahtjevu dužnika, može se
  odgoditi ili platiti u ratama, uz ispunjenje propisanih uvjeta."
* čl. 25 st. 1: "Zahtjev za odgođeno plaćanje podnosi se nadležnoj organizacionoj jedinici za prinudnu
  naplatu, u roku: … b) za dug u periodu prinudne naplate - najkasnije do izdavanja naloga za prodaju
  zaplijenjene imovine."
* čl. 2 tač. d: "dug" is a due unpaid obligation for indirect taxes, other revenues and fees for which enforced
  collection has started.
* čl. 28 st. 5 tač. c: a refusal of a request lodged in the enforcement procedure warns "da se postupak prinudne
  naplate nastavlja" (a refusal on the merits is one possible outcome, not the only one).
* čl. 5: the procedure is carried out "na način i pod uvjetima propisanim odredbama Zakona o postupku
  indirektnog oporezivanja …, Zakona o postupku prinudne naplate, ovim Pravilnikom …". This names the acts the
  procedure rests on; it is not a clause by which the Pravilnik gives way ('ako zakonom nije drugačije
  određeno'), so `yields` is left at its default.

*Reading.* Read together, čl. 23 st. 1 and čl. 25 st. 1 tač. b make a request lodged during the enforcement
period before the sale order is issued a timely request that the UIO decides on its merits, and that it may
grant when the prescribed conditions (security, čl. 26–27; content, čl. 25 st. 2–4) are met. The permission
encoded: in that case the UIO may grant the deferral.

**Law.** Zakon o postupku indirektnog oporezivanja (Službeni glasnik BiH 89/05, 100/13), čl. 35:

* st. 1: deferral "u redovnom ili u periodu prinudne naplate" is possible "u skladu s odredbama propisanim
  podzakonskim aktima";
* st. 2: "Izuzetno od stava (1) ovog člana, plaćanje indirektnih poreza koje se vrši sredstvom taksiranih
  dokumenata ne može se odgoditi." (an exception to deferral, encoded on the bylaw's permission);
* st. 5: "UIO će odbiti u pisanoj formi bilo koji zahtjev za odgođeno plaćanje koji podnese obveznik
  indirektnog poreza u periodu prinudne naplate kada je rješenje o oduzimanju imovine uručeno dužniku."

*Reading of 'rješenje o oduzimanju imovine'.* Neither the Zakon o postupku prinudne naplate nor the Pravilnik
names an act with these words. The property is taken from the debtor at seizure: the written statement of
seizure is delivered to the debtor (Zakon o postupku prinudne naplate čl. 14 st. 2; Pravilnik čl. 45 st. 7),
the holder is ordered to hand the property over (Pravilnik čl. 45 st. 3, čl. 56 st. 3), and the UIO keeps the
"oduzete imovine do njene prodaje" (Pravilnik čl. 65 st. 1). The sale order is issued only for property
already seized ("nalog za prodaju zaplijenjene imovine", Pravilnik čl. 69 st. 1). So the act by which the
property is taken is delivered before the sale order, and a request can be lodged in between. The model keeps
the two events as separate fields; the witness has the taking act delivered and no sale order yet. If the
words meant an act that can only follow the sale order, the window would be empty and the pair would not
collide.

**Conduct.** The UIO's decision on the request: grant the deferral, or refuse it.

Ranks differ (law and bylaw of the state), neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0510CrossCheck

open BihLaw

/-- A request for deferred payment of an indirect-tax debt. -/
structure Situation where
  /-- the request is lodged during the period of enforced collection -/
  enforcementPeriod : Bool
  /-- the act by which the debtor's property is taken ('rješenje o oduzimanju imovine') has been delivered
  to the debtor when the request is lodged -/
  takingActDelivered : Bool
  /-- the order to sell the seized property has been issued when the request is lodged -/
  saleOrderIssued : Bool
  /-- the prescribed conditions for deferral are met (Pravilnik čl. 23 st. 1 'uz ispunjenje propisanih
  uvjeta': content and documents, čl. 25 st. 2–4; security, čl. 26–27) -/
  conditionsMet : Bool
  /-- the tax is paid by stamped documents (ZPIO čl. 35 st. 2) -/
  stampedDocuments : Bool
  deriving Repr, DecidableEq

inductive Decision where
  | grant
  | refuse
  deriving Repr, DecidableEq

structure Conduct where
  decision : Decision
  deriving Repr, DecidableEq

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

def zpio (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

/-- ZPIO čl. 35 st. 2: payment by stamped documents cannot be deferred. -/
def stampedException : Exception Situation :=
  { source := zpio "čl. 35 st. 2", holds := fun s => s.stampedDocuments = true }

/-- Pravilnik čl. 25 st. 1 tač. b with čl. 23 st. 1: a request lodged in the enforcement period "najkasnije
do izdavanja naloga za prodaju zaplijenjene imovine" is timely, and deferral "može se odgoditi … uz
ispunjenje propisanih uvjeta". Conditions: enforcement period, no sale order yet, conditions met.
Permission: grant. Exception: ZPIO čl. 35 st. 2. -/
def bylawPermission : Norm Situation Conduct :=
  { source := pravilnik "čl. 25 st. 1 tač. b",
    scope := fun s => s.enforcementPeriod = true ∧ s.saleOrderIssued = false ∧ s.conditionsMet = true,
    exceptions := [stampedException],
    deontic := .permission fun _ c => c.decision = .grant }

/-- ZPIO čl. 35 st. 5: "UIO će odbiti u pisanoj formi bilo koji zahtjev za odgođeno plaćanje koji podnese
obveznik indirektnog poreza u periodu prinudne naplate kada je rješenje o oduzimanju imovine uručeno
dužniku." Conditions: enforcement period, the taking act delivered. Duty: refuse. -/
def lawDuty : Norm Situation Conduct :=
  { source := zpio "čl. 35 st. 5",
    scope := fun s => s.enforcementPeriod = true ∧ s.takingActDelivered = true,
    deontic := .duty fun _ c => c.decision = .refuse }

/-- Seized property taken and the act delivered, no sale order yet; the request meets the conditions and
the tax is not paid by stamped documents. -/
def witness : Situation :=
  { enforcementPeriod := true, takingActDelivered := true, saleOrderIssued := false,
    conditionsMet := true, stampedDocuments := false }

theorem bylaw_applies : bylawPermission.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [bylawPermission, List.mem_singleton] at he
  subst he
  simp [stampedException, witness]

theorem law_applies : lawDuty.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩

theorem clash (s : Situation) : Deontic.Clash bylawPermission.deontic lawDuty.deontic s :=
  ⟨⟨.grant⟩, rfl, fun h => nomatch h⟩

theorem unsettled : ¬ Settled bylawPermission lawDuty ∧ ¬ Settled lawDuty bylawPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: in the enforcement period the debtor's property has been seized and taken, the act is
delivered, and the sale order is not yet issued. A request for deferral lodged now is timely under the
Pravilnik (čl. 25 st. 1 tač. b), which lets the UIO grant it when the conditions are met (čl. 23 st. 1); the
law orders the UIO to refuse it (čl. 35 st. 5). A bylaw against its law, neither yielding: genuine. -/
theorem conflict : GenuineConflict bylawPermission lawDuty :=
  ⟨witness, ⟨bylaw_applies, law_applies, clash witness⟩, unsettled⟩

/-- Control: once the sale order is issued the bylaw no longer allows the request; no collision. -/
theorem no_collision_after_sale_order :
    ¬ Collide bylawPermission lawDuty { witness with saleOrderIssued := true } := by
  intro ⟨⟨⟨_, h, _⟩, _⟩, _⟩
  exact absurd h (by decide)

/-- Control: before the taking act is delivered the law does not order refusal; no collision. -/
theorem no_collision_before_taking :
    ¬ Collide bylawPermission lawDuty { witness with takingActDelivered := false } := by
  intro ⟨_, ⟨⟨_, h⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0510CrossCheck
