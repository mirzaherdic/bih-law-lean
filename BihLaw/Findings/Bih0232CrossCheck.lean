import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0232, cross-check (MH-475)

Second formalization, written without reading `BihLaw.Findings.Bih0232` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-475 and the text in
`corpus/brcko/zakon-o-vlasnistvu-i-drugim-stvarnim-pravima/` (Zakon o vlasništvu i drugim stvarnim
pravima, Službeni glasnik Brčko distrikta BiH 8/24, prečišćeni tekst; 11/01, 8/03, 40/04, 19/07,
26/21, 44/22), chapter VII (etažno vlasništvo, čl. 95–112) and chapter IV (suvlasništvo, čl. 55–64).

**The articles.**

* čl. 100 st. 1: "Popravke na dijelovima zgrade koji služe zgradi kao cjelini, kao i prepravke na
  zgradi, mogu se vršiti samo na osnovu sporazuma svih etažnih vlasnika." St. 2: repairs on parts
  serving only some units need those owners' agreement. St. 3: "Ako do sporazuma ne dođe, sud će, na
  prijedlog jednog od zainteresovanih vlasnika, odlučiti u vanparničnom postupku da li će se izvršiti
  određene popravke odnosno prepravke".
* čl. 105 st. 1: the whole property on which unit ownership is established is managed by the
  co-owners "po opštim pravilima o upravljanju suvlasničkom stvari, ako ovim zakonom nije drugačije
  određeno"; st. 2: they must appoint a common manager; st. 4: "Suvlasnici donose odluke o
  preduzimanju poslova redovnog upravljanja i vanrednih poslova u pismenom obliku."
* čl. 58 st. 1 (general rule, through čl. 105 st. 1): "Za preduzimanje poslova redovnog upravljanja
  potrebna je saglasnost suvlasnika čiji dijelovi čine više od jedne polovine."
* čl. 106: "Poslovi redovnog upravljanja cijelom nekretninom su naročito: - redovno održavanje
  zajedničkih dijelova i uređaja nekretnine, ukljućujući i građevinske promjene neophodne za
  održavanje; …"
* čl. 108 first indent: a co-owner may ask the court to set "rok u kojem se treba obaviti neki od
  poslova iz člana 106 ovog Zakona, o kojem je većinom glasova donesena odluka" (the law itself
  expects čl. 106 jobs to be decided by majority).
* čl. 111 st. 2: "Kad prijeti opasnost od štete, svaki je suvlasnik ovlašten da preduzme hitne mjere
  bez pristanka ostalih suvlasnika."
* čl. 112 st. 4: "Upravnik je obvezan čuvati interese svih suvlasnika nekretnine i u obavljanju
  poslova redovne uprave slijediti uputstva većine, a vanredne poslove preduzimati samo na osnovu
  suglasnosti svih suvlasnika ili odluke suda koja je zamjenjuje."

**The collision.** A building with unit ownership and an appointed common manager. The roof (a part
serving the building as a whole) leaks; fixing it is a repair and regular maintenance of a common
part. Co-owners holding more than half of the shares decide in writing that the manager is to have it
repaired; one unit owner does not agree. No court has decided under čl. 100 st. 3 and no danger of
damage threatens (čl. 111 st. 2). Čl. 112 st. 4 binds the manager to follow the majority's
instruction in this regular-administration job, so to have the repair done; čl. 100 st. 1 allows the
repair only on the agreement of all unit owners, so it must not be done. No conduct of the manager
honours both. Both provisions are in one act and neither names the other; their conditions cross
(`unsettled`), so the collision is genuine (`conflict`).

**Readings.**

* *Addressee of čl. 100 st. 1.* "mogu se vršiti samo" is impersonal; it binds whoever carries out the
  repair, including the manager acting for the co-owners (čl. 112 st. 1). Conduct: whether the work
  is carried out.
* *The agreement is in the compliance condition.* "samo na osnovu sporazuma svih etažnih vlasnika" is
  read as: carrying out the repair is lawful only if all unit owners agree.
* *Court decision (čl. 100 st. 3) and urgent measures (čl. 111 st. 2)* are encoded as exceptions of
  čl. 100 st. 1: a court decision takes the place of the missing agreement, and urgent measures may be
  taken "bez pristanka ostalih suvlasnika". The witness has neither.
* *Regular maintenance.* Whether a given job is "redovno održavanje" of a common part (čl. 106, first
  indent) is encoded as a fact of the work (`regularMaintenance`), not an open term: a roof leak
  repair is the plain case. Čl. 106 lists regular administration "naročito", so the list is open,
  but its first indent is enough here. "Zajednički dijelovi i uređaji" (čl. 106) and "dijelovi zgrade
  koji služe zgradi kao cjelini" (čl. 100 st. 1) are kept as two fields; the roof is both.
* *Majority.* "uputstva većine" in čl. 112 st. 4 is read with čl. 58 st. 1 (through čl. 105 st. 1): the
  co-owners whose shares are more than one half (`2 * sharesInFavour > totalShares`), deciding in
  writing (čl. 105 st. 4). An instruction by a majority of heads, or an oral one, is outside the
  duty's conditions.
* *Not an extraordinary job.* Čl. 112 st. 4 second clause (extraordinary jobs only with all co-owners)
  would agree with čl. 100 st. 1; the collision needs the work to be regular administration, which
  the witness's work is by čl. 106.
* *Lex specialis.* Both provisions are special rules of chapter VII. Čl. 105 st. 1's "ako ovim zakonom
  nije drugačije određeno" makes chapter VII prevail over chapter IV, not one chapter VII provision
  over another, so no `yields` is set. Their conditions cross: regular maintenance that is no repair
  (cleaning the staircase) falls only under čl. 112 st. 4 (`maintenance_not_repair`); a repair no
  majority instructed falls only under čl. 100 st. 1 (`repair_without_instruction`).
* Both provisions are in the consolidated text 8/24; they are not dated in Lean.
-/

namespace BihLaw.Findings.Bih0232CrossCheck

open BihLaw

/-- A job of work on a building in unit ownership. -/
structure Work where
  /-- unit ownership is established on one or more co-ownership shares of the property
  (čl. 105 st. 1) -/
  unitOwnership : Bool
  /-- the co-owners have appointed a common manager (čl. 105 st. 2, čl. 112) -/
  managerAppointed : Bool
  /-- the work is a repair ("popravka", čl. 100 st. 1) -/
  repair : Bool
  /-- it is on a part of the building serving the building as a whole (čl. 100 st. 1) -/
  servesWholeBuilding : Bool
  /-- it is on a common part or device of the property ("zajednički dijelovi i uređaji", čl. 106) -/
  commonPart : Bool
  /-- it is regular maintenance, including building changes necessary for maintenance
  (čl. 106, first indent) -/
  regularMaintenance : Bool
  /-- shares of the co-owners who instruct the manager to carry out the work -/
  sharesInFavour : Nat
  /-- all co-ownership shares, in the same unit -/
  totalShares : Nat
  /-- the co-owners' decision is in writing (čl. 105 st. 4) -/
  writtenDecision : Bool
  /-- all unit owners agree to the work (čl. 100 st. 1) -/
  allUnitOwnersAgree : Bool
  /-- a court has decided in non-contentious proceedings that the repair be done (čl. 100 st. 3) -/
  courtDecided : Bool
  /-- a danger of damage threatens (čl. 111 st. 2) -/
  dangerThreatens : Bool
  deriving Repr, DecidableEq

/-- What the manager does. -/
structure Conduct where
  /-- the work is carried out -/
  carriedOut : Bool
  deriving Repr, DecidableEq

def zakon (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o vlasništvu i drugim stvarnim pravima",
    gazette := "Službeni glasnik Brčko distrikta BiH 8/24 (prečišćeni tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22)",
    article }

/-- The work is a job of regular administration of the whole property: regular maintenance of a
common part or device (čl. 106, first indent). -/
def RegularAdministration (w : Work) : Prop :=
  w.commonPart = true ∧ w.regularMaintenance = true

/-- The majority instruction: co-owners "čiji dijelovi čine više od jedne polovine" (čl. 58 st. 1,
through čl. 105 st. 1), deciding in writing (čl. 105 st. 4). -/
def MajorityInstructs (w : Work) : Prop :=
  2 * w.sharesInFavour > w.totalShares ∧ w.writtenDecision = true

/-- Čl. 112 st. 4: "Upravnik je obvezan … u obavljanju poslova redovne uprave slijediti uputstva
većine". Conditions: unit ownership (chapter VII, čl. 105 st. 1), an appointed manager, a job of
regular administration (čl. 106), instructed by the majority of shares in writing (čl. 58 st. 1,
čl. 105 st. 4). Duty: carry out the instructed work. -/
def followMajority : Norm Work Conduct :=
  { source := zakon "čl. 112 st. 4"
    scope := fun w => w.unitOwnership = true ∧ w.managerAppointed = true ∧
      RegularAdministration w ∧ MajorityInstructs w
    deontic := .duty fun _ c => c.carriedOut = true }

/-- Čl. 100 st. 3: where no agreement is reached, the court decides whether the repair is done. -/
def courtException : Exception Work :=
  { source := zakon "čl. 100 st. 3", holds := fun w => w.courtDecided = true }

/-- Čl. 111 st. 2: when a danger of damage threatens, urgent measures may be taken "bez pristanka
ostalih suvlasnika". -/
def urgentException : Exception Work :=
  { source := zakon "čl. 111 st. 2", holds := fun w => w.dangerThreatens = true }

/-- Čl. 100 st. 1: "Popravke na dijelovima zgrade koji služe zgradi kao cjelini … mogu se vršiti samo
na osnovu sporazuma svih etažnih vlasnika." Conditions: unit ownership, a repair, on a part serving the
building as a whole. Duty: the repair is carried out only if all unit owners agree. Exceptions:
a court decision (st. 3), urgent measures against a threatening danger (čl. 111 st. 2). -/
def unanimity : Norm Work Conduct :=
  { source := zakon "čl. 100 st. 1"
    scope := fun w => w.unitOwnership = true ∧ w.repair = true ∧ w.servesWholeBuilding = true
    exceptions := [courtException, urgentException]
    deontic := .duty fun w c => c.carriedOut = false ∨ w.allUnitOwnersAgree = true }

/-- The witness: a leaking roof of a building in unit ownership with a manager; owners of 60 of 100
shares instruct the manager in writing to have it repaired; one unit owner does not agree; no court
decision, no threatening danger. -/
def witness : Work :=
  { unitOwnership := true, managerAppointed := true, repair := true,
    servesWholeBuilding := true, commonPart := true, regularMaintenance := true,
    sharesInFavour := 60, totalShares := 100, writtenDecision := true,
    allUnitOwnersAgree := false, courtDecided := false, dangerThreatens := false }

/-- Regular maintenance that is no repair (cleaning the staircase), instructed by the majority:
only čl. 112 st. 4 applies. -/
def maintenance_not_repair : Work :=
  { witness with repair := false }

/-- A repair of the roof that no majority has instructed: only čl. 100 st. 1 applies. -/
def repair_without_instruction : Work :=
  { witness with sharesInFavour := 0, writtenDecision := false }

theorem followMajority_applies : followMajority.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, ⟨rfl, rfl⟩, ⟨by decide, rfl⟩⟩

theorem unanimity_applies : unanimity.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp [unanimity] at he
  rcases he with rfl | rfl <;> simp [courtException, urgentException, witness]

theorem collide : Collide followMajority unanimity witness := by
  refine ⟨followMajority_applies, unanimity_applies, ?_⟩
  intro c ⟨h1, h2⟩
  have h1 : c.carriedOut = true := h1
  rcases h2 with h2 | h2
  · rw [h1] at h2; cases h2
  · cases h2

theorem unsettled : ¬ Settled followMajority unanimity ∧ ¬ Settled unanimity followMajority :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := maintenance_not_repair)
      ⟨rfl, rfl, ⟨rfl, rfl⟩, ⟨by decide, rfl⟩⟩ (fun h => by cases h.2.1))
    (not_moreSpecific_of (t := repair_without_instruction)
      ⟨rfl, rfl, rfl⟩ (fun h => by have := h.2.2.2.1; simp [repair_without_instruction] at this))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- In a building in unit ownership with a common manager, owners of more than half of the shares
instruct the manager in writing to have the leaking roof repaired (regular maintenance of a common
part, čl. 106) and one unit owner does not agree; no court has decided and no danger threatens.
Čl. 112 st. 4 binds the manager to carry out the majority's instruction; čl. 100 st. 1 allows the
repair only on the agreement of all unit owners. -/
theorem conflict : GenuineConflict followMajority unanimity :=
  ⟨witness, collide, unsettled⟩

/-- Control: once all unit owners agree, both norms are honoured by carrying out the repair. -/
theorem no_collision_if_all_agree (w : Work) (h : w.allUnitOwnersAgree = true) :
    ¬ Collide followMajority unanimity w := by
  intro ⟨_, _, hc⟩
  exact hc ⟨true⟩ ⟨rfl, Or.inr h⟩

/-- Control: a court decision under čl. 100 st. 3 takes the case out of čl. 100 st. 1. -/
theorem no_collision_if_court (w : Work) (h : w.courtDecided = true) :
    ¬ Collide followMajority unanimity w :=
  not_collide_of_defeated_right ⟨courtException, by simp [unanimity], h⟩

end BihLaw.Findings.Bih0232CrossCheck
