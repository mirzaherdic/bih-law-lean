import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2710: a person in a crisis sent for occasional placement who may endanger other residents: placed with priority and without delay (rulebook 96/23 čl. 41 st. 4) vs admission refused (law 64/22 čl. 37 st. 1 tač. c)

Formalized in MH-3078.

Pravilnik o minimalnim standardima … (Službene novine Federacije BiH 96/23):
* čl. 41 st. 4: 'Federalna ustanova socijalne zaštite dužna je prioritetno i bez odlaganja pružiti uslugu povremenog smještaja licu koje, zbog razloga
  navedenih u stavu (2) ovoga člana, uputi nadležni centar za socijalni rad, odnosno općinska služba socijalne zaštite.'
* čl. 41 st. 2, the reasons: needs that the family cannot meet 'zbog iznenadnih kriznih događaja ili zbog očuvanja kapaciteta njegove porodice i
  sprečavanja nepovoljnih okolnosti …'.

Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine (64/22):
* čl. 37 st. 1: 'Federalne ustanove socijalne zaštite dužne su uskratiti prijem na smještaj, i to: … c) ukoliko lice za koje se traži smještaj svojim
  agresivnim ponašanjem ili bolešću od koje boluje može ugroziti zdravstveno stanje i bezbjednost drugih korisnika.'
* čl. 6 st. 2 tač. c: 'povremeni smještaj' is one of the forms of the service, so its admission is an admission 'na smještaj' of čl. 37.
* čl. 38 st. 1, 2: a user sent by the guardianship authority goes before others, and onto a list when the places are full. Priority among requests;
  it lifts no ground of čl. 37.

**Modelling choices.**
* Open terms: the sudden crisis, and whether the person 'može ugroziti' the others. Both must be determined so for the conflict to arise.
* The law's other grounds (items a and b: no user of the institution; no space, equipment or staff) are facts of the situation and do not hold in the
  witness. They meet the rulebook's order in the same way (`collide_without_open_danger`).
* Čl. 41 st. 4 has no words that leave room for čl. 37. Read as silently subject to it, as a bylaw under that law, nothing collides
  (`no_conflict_if_subject_to_law`). That is the main objection: it says how the bylaw is to be applied, which *lex superior* does too
  (`law_prevails`), and not what it says.
-/

namespace BihLaw.Findings.Bih2710

open BihLaw

/-- A request to place a person in a federal institution of social protection. -/
structure Request where
  /-- The service asked for is occasional placement (law čl. 6 st. 2 tač. c; rulebook čl. 41 st. 1). -/
  occasional : Bool
  /-- Sent by the competent centre for social work or the municipal service. -/
  sentByCentre : Bool
  /-- The person belongs to the institution's categories of users (law čl. 37 st. 1 tač. a). -/
  ownCategory : Bool
  /-- The institution has the space, equipment and staff (tač. b). -/
  capacity : Bool
  deriving DecidableEq, Repr

/-- What the institution does with the request. -/
inductive Decision where
  | admitAtOnce
  | admitLater
  | refuse
  deriving DecidableEq, Repr

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o minimalnim standardima za pružanje usluga socijalnog zbrinjavanja i socijalne podrške u ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/23", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 64/22", article }

/-- The reasons of rulebook čl. 41 st. 2, of which the sudden crisis is used. -/
def crisis : OpenTerm Request :=
  { term := "zbog iznenadnih kriznih događaja"
    source := rulebookSource "čl. 41 st. 2"
    decidedBy := "the centre for social work or municipal service that sends the person"
    why := "the rulebook does not say which events are a sudden crisis" }

/-- The danger of law čl. 37 st. 1 tač. c. -/
def danger : OpenTerm Request :=
  { term := "može ugroziti zdravstveno stanje i bezbjednost drugih korisnika"
    source := lawSource "čl. 37 st. 1 tač. c"
    decidedBy := "the federal institution, on objection its director (čl. 37 st. 3, 4)"
    why := "a forecast about the person's behaviour or illness, for which the law gives no test" }

/-- Rulebook čl. 41 st. 4 with st. 2 (quoted above). Conditions encoded: occasional placement; sent by the centre or service; because of a sudden
crisis. Compliant: the person is admitted at once. -/
def placeAtOnce : Norm Request Decision :=
  { source := rulebookSource "čl. 41 st. 4"
    enacted := 20231214
    scope := fun r => r.occasional = true ∧ r.sentByCentre = true ∧ crisis.Holds r
    deontic := .duty fun _ c => c = .admitAtOnce }

/-- Law čl. 37 st. 1 (quoted above). Conditions encoded: one of the grounds of items a, b and c, for any form of placement. Compliant: admission is
refused. -/
def refuseAdmission : Norm Request Decision :=
  { source := lawSource "čl. 37 st. 1 tač. c"
    enacted := 20220820
    scope := fun r => r.ownCategory = false ∨ r.capacity = false ∨ danger.Holds r
    deontic := .duty fun _ c => c = .refuse }

/-- An adult with a mental disorder, a user of the institution's kind, sent by the centre after an attack on the family; a place is free. -/
def witness : Request := { occasional := true, sentByCentre := true, ownCategory := true, capacity := true }

theorem clash (r : Request) : Deontic.Clash placeAtOnce.deontic refuseAdmission.deontic r :=
  fun _ h => Decision.noConfusion (Eq.trans (Eq.symm h.1) h.2)

theorem collide (h : Determined [crisis, danger] witness) : Collide placeAtOnce refuseAdmission witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.Mem.head _)⟩,
    Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr (h _ (List.Mem.tail _ (List.Mem.head _))))), clash _⟩

/-- The witness in words: a centre for social work sends an adult with a mental disorder for occasional placement, because the family cannot keep them after
an attack. If that is a sudden crisis, the rulebook orders the institution to take the person in at once; if the behaviour may endanger the other
residents, the law orders it to refuse. The bylaw stands below the law, which decides what to apply but does not reconcile the two. -/
theorem conflict (h : Determined [crisis, danger] witness) : GenuineConflict placeAtOnce refuseAdmission :=
  ⟨witness, collide h, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails (h : Determined [crisis, danger] witness) : Prevails refuseAdmission placeAtOnce witness :=
  (superior_beats_posterior (a := refuseAdmission) (b := placeAtOnce) rfl (by decide) (fun h => h) (fun h => h) (collide h).2.1 (collide h).1).2

/-! ## Controls -/

/-- The same clash without the danger: the institution has no room or staff for the person (item b). -/
theorem collide_without_open_danger (h : crisis.Holds { witness with capacity := false }) :
    Collide placeAtOnce refuseAdmission { witness with capacity := false } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h⟩, Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl rfl)), clash _⟩

/-- The reading not taken: the rulebook's order is silently subject to the law's grounds of refusal. -/
def subjectToLaw : Norm Request Decision :=
  { placeAtOnce with exceptions := [{ source := lawSource "čl. 37 st. 1", holds := refuseAdmission.scope }] }

theorem no_conflict_if_subject_to_law : ¬ GenuineConflict subjectToLaw refuseAdmission :=
  fun ⟨_, hc, _⟩ => not_collide_of_defeated_left ⟨_, List.mem_cons_self .., hc.2.1.1⟩ hc

/-- Where no ground of refusal holds, only the rulebook speaks. -/
theorem no_collision_without_ground (r : Request) (h : ¬ refuseAdmission.scope r) : ¬ Collide placeAtOnce refuseAdmission r :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih2710
