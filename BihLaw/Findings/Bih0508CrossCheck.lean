import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0508, cross-check (MH-616)

Second formalization, written without reading `BihLaw.Findings.Bih0508` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**The texts.**

* Zakon o postupku indirektnog oporezivanja (ZPIO; Službeni glasnik BiH 89/05, 100/13; čl. 97 is the text of
  89/05, 100/13 touched only čl. 10, 11 and 52), čl. 97 (Rok za vršenje radnji kontrole): st. 1 "Kontrola
  indirektnih poreza vrši se bez bilo kakvih odgađanja."; st. 2 "Rokovi iz člana 60. ne odnose se na postupak
  kontrole indirektnih poreza. Postupak kontrole indirektnih poreza može se produžiti zbog objektivnih okolnosti
  odlukom direktora UIO." Čl. 92 to 102 regulate the control of indirect taxes; čl. 60 sets the six-month
  deadline for issuing a decision. Čl. 2 st. 2 gives the ZPIO priority over other *laws*; it says nothing on
  bylaws and is not used.
* Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza (Službeni glasnik BiH 68/16, 84/24; čl. 18 is
  the text of 68/16, 84/24 did not touch it), čl. 1: the rulebook "bliže propisuje … postupak kontrole indirektnih
  poreza propisan čl. 92. do 102. Zakona o postupku indirektnog oporezivanja"; čl. 2: it is applied by the
  authorised persons of the Indirect Taxation Authority (UIO). Čl. 18 st. 2 to 5 and 9 set the time for carrying
  out a control ("vremenski standardi", in working days, set by the head of the control group when he assigns
  the control). St. 7: "Rok za vršenje kontrole u okviru šest mjeseci može se produžiti podnošenjem prijedloga od
  strane ovlaštenog lica šefu nadležne grupe za kontrolu. U prijedlogu je neophodno navesti i obrazložiti razloge
  za produženje kontrole i ukoliko ih šef cijeni opravdanim daje suglasnost na dostavljeni prijedlog." St. 8:
  "Ukoliko se traži produženje roka za vršenje kontrole duže od šest mjeseci, prijedlog … dostavlja na
  odlučivanje direktoru UIO."

**Readings.**

1. *Same procedure.* The rulebook's "rok za vršenje kontrole" is the time of the control procedure of ZPIO
   čl. 92 to 102 (Pravilnik čl. 1), and extending it ("produženje roka za vršenje kontrole", "produženje
   kontrole") is extending the control procedure in the sense of ZPIO čl. 97 st. 2.
2. *Exclusive competence.* ZPIO čl. 97 st. 2 names one way to extend the control procedure: a decision of the
   Director of the UIO, for objective circumstances. It is read as exclusive: an extension without a decision of
   the Director is not lawful. The rulebook's st. 7 lets the head of the control group extend it, up to six
   months, by consenting to the authorised person's proposal, with no decision of the Director. Delegation by the
   Director (an act of his transferring the power) is not in the text of either provision and is not modelled:
   st. 7 gives the power to the head directly.
3. *Objective circumstances.* The law's condition "zbog objektivnih okolnosti" is part of what makes an
   extension lawful under the law (`compliant`). The clash does not depend on it: the head-consent extension
   lacks the Director's decision whatever the circumstances (`clash_any`), so it is not modelled as an
   `OpenTerm` the witness assumes; the rulebook's "ukoliko ih šef cijeni opravdanim" is the head's own
   assessment, which is part of the conduct it allows (the consent).
4. "u okviru šest mjeseci" (st. 7) is read as an extension whose length stays within six months (st. 8 takes
   the longer ones to the Director); the conduct records it as `withinSixMonths`.

**Priority.** A state law and a state bylaw of the UIO's Governing Board; neither provision says it yields or
overrides. Different ranks: specialis and posterior do not reach across ranks (`unsettled_of_rank_ne`); the law
prevails by superior, which does not settle: genuine.
-/

namespace BihLaw.Findings.Bih0508CrossCheck

open BihLaw

/-- A control of indirect taxes under way, whose time is to be extended. -/
structure Situation where
  /-- a control of indirect taxes under ZPIO čl. 92 to 102 (Pravilnik čl. 1: "postupak kontrole indirektnih
  poreza propisan čl. 92. do 102.") -/
  indirectTaxControl : Bool
  /-- carried out by the UIO's authorised persons (Pravilnik čl. 2, čl. 3 st. 4) -/
  byUio : Bool
  /-- an extension of its time is sought ("produženje roka za vršenje kontrole"; "može se produžiti") -/
  extensionSought : Bool
  deriving Repr, DecidableEq

/-- How the control is extended. -/
structure Conduct where
  /-- the control's time is extended -/
  extended : Bool
  /-- the authorised person submitted a reasoned proposal ("podnošenjem prijedloga od strane ovlaštenog lica",
  "navesti i obrazložiti razloge") -/
  reasonedProposal : Bool
  /-- the head of the competent control group consented to it ("daje suglasnost") -/
  headConsent : Bool
  /-- the extension stays within six months ("u okviru šest mjeseci") -/
  withinSixMonths : Bool
  /-- the Director of the UIO decided the extension ("odlukom direktora UIO") -/
  directorDecision : Bool
  /-- the extension is for objective circumstances ("zbog objektivnih okolnosti") -/
  objectiveCircumstances : Bool
  deriving Repr, DecidableEq

def zpio (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
    gazette := "Službeni glasnik BiH 89/05, 100/13", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza",
    gazette := "Službeni glasnik BiH 68/16, 84/24", article }

/-- ZPIO čl. 97 st. 2: "Postupak kontrole indirektnih poreza može se produžiti zbog objektivnih okolnosti odlukom
direktora UIO."

Conditions encoded: a control of indirect taxes (čl. 92 to 102) by the UIO, whose extension is sought. Duty
(reading 2): an extension only by a decision of the Director, for objective circumstances. No exception is
written; no clause on priority. -/
def lawExtension : Norm Situation Conduct :=
  { source := zpio "čl. 97 st. 2",
    scope := fun s => s.indirectTaxControl = true ∧ s.byUio = true ∧ s.extensionSought = true,
    deontic := .duty fun _ c =>
      c.extended = true → c.directorDecision = true ∧ c.objectiveCircumstances = true }

/-- Pravilnik čl. 18 st. 7: "Rok za vršenje kontrole u okviru šest mjeseci može se produžiti podnošenjem
prijedloga od strane ovlaštenog lica šefu nadležne grupe za kontrolu. U prijedlogu je neophodno navesti i
obrazložiti razloge za produženje kontrole i ukoliko ih šef cijeni opravdanim daje suglasnost na dostavljeni
prijedlog."

Conditions encoded: a control of indirect taxes under the rulebook (čl. 1) by the UIO's authorised persons
(čl. 2), whose extension is sought. Permission: extend it within six months on the authorised person's reasoned
proposal with the head's consent. It requires no decision of the Director (st. 8 does so only beyond six months).
No exception is written (st. 5 and 6 concern the time standards, not their extension); no clause on priority. -/
def bylawExtension : Norm Situation Conduct :=
  { source := pravilnik "čl. 18 st. 7",
    scope := fun s => s.indirectTaxControl = true ∧ s.byUio = true ∧ s.extensionSought = true,
    deontic := .permission fun _ c =>
      c.extended = true ∧ c.reasonedProposal = true ∧ c.headConsent = true ∧ c.withinSixMonths = true }

/-- A control of indirect taxes by the UIO whose authorised person seeks to extend it. -/
def witness : Situation :=
  { indirectTaxControl := true, byUio := true, extensionSought := true }

theorem law_applies : lawExtension.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

theorem bylaw_applies : bylawExtension.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- In any situation, an extension by three months on the head's consent, with no decision of the Director, is
allowed by the rulebook and unlawful under the law, whether or not objective circumstances exist. -/
theorem clash_any (s : Situation) (oc : Bool) :
    Deontic.Clash bylawExtension.deontic lawExtension.deontic s :=
  ⟨⟨true, true, true, true, false, oc⟩, ⟨rfl, rfl, rfl, rfl⟩, fun h => Bool.noConfusion (h rfl).1⟩

theorem clash : Deontic.Clash bylawExtension.deontic lawExtension.deontic witness :=
  clash_any witness true

/-- A law and its bylaw, neither yielding: never settled. -/
theorem unsettled : ¬ Settled bylawExtension lawExtension ∧ ¬ Settled lawExtension bylawExtension :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law prevails (superior), which does not settle the collision. -/
theorem law_prevails : PrevailsBy .superior lawExtension bylawExtension :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- The witness: an authorised person of the UIO carrying out a control of indirect taxes proposes, with reasons,
to extend it by up to six months, and the head of the control group consents. The rulebook (čl. 18 st. 7) allows
this extension; the law (čl. 97 st. 2) allows an extension of the control procedure only by a decision of the
Director of the UIO. A law and its bylaw, neither yielding: genuine (the bylaw is unlawful where it collides). -/
theorem conflict : GenuineConflict bylawExtension lawExtension :=
  ⟨witness, ⟨bylaw_applies, law_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- An extension the Director decides for objective circumstances honours the law. -/
theorem director_extension_lawful :
    (match lawExtension.deontic with
      | .duty f => f witness ⟨true, true, false, false, true, true⟩
      | .permission _ => False) :=
  fun _ => ⟨rfl, rfl⟩

/-- Not extending at all honours the law: the clash is only in the extension the rulebook allows. -/
theorem no_extension_lawful :
    (match lawExtension.deontic with
      | .duty f => f witness ⟨false, false, false, false, false, false⟩
      | .permission _ => False) :=
  fun h => Bool.noConfusion h

end BihLaw.Findings.Bih0508CrossCheck
