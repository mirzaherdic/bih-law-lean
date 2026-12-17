import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0232: repairs of the common parts of a building in unit ownership: only on the agreement of all unit owners (Brčko Zakon o vlasništvu čl. 100 st. 1) vs the manager must follow the majority's instructions in regular administration, which includes regular maintenance of the common parts (čl. 112 st. 4, čl. 106)

Zakon o vlasništvu i drugim stvarnim pravima (Brčko distrikt; Službeni glasnik Brčko distrikta BiH 8/24, prečišćeni
tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22), the official consolidated text. Formalized in MH-472.

čl. 100 st. 1: 'Popravke na dijelovima zgrade koji služe zgradi kao cjelini, kao i prepravke na zgradi, mogu se vršiti
samo na osnovu sporazuma svih etažnih vlasnika.' St. 3: 'Ako do sporazuma ne dođe, sud će, na prijedlog jednog od
zainteresovanih vlasnika, odlučiti u vanparničnom postupku da li će se izvršiti određene popravke odnosno prepravke …'

čl. 105 st. 1: 'Cijelom nekretninom na kojoj je na jednom ili više suvlasničkih dijelova osnovano etažno vlasništvo
upravljaju suvlasnici po opštim pravilima o upravljanju suvlasničkom stvari, ako ovim zakonom nije drugačije
određeno.' St. 4: decisions on regular management are taken in writing. čl. 58 st. 1: regular management needs the
consent of co-owners 'čiji dijelovi čine više od jedne polovine'.

čl. 106: 'Poslovi redovnog upravljanja cijelom nekretninom su naročito: - redovno održavanje zajedničkih dijelova i
uređaja nekretnine, ukljućujući i građevinske promjene neophodne za održavanje; …'

čl. 112 st. 4: 'Upravnik je obvezan čuvati interese svih suvlasnika nekretnine i u obavljanju poslova redovne uprave
slijediti uputstva većine, a vanredne poslove preduzimati samo na osnovu suglasnosti svih suvlasnika ili odluke suda
koja je zamjenjuje.'

Modelling choices.
* Situation: a job on a building on whose co-ownership shares unit ownership is established, with the facts the
  provisions test: the job is a repair; it is done on a part that serves the building as a whole (a common part,
  čl. 92 st. 5); it is a job of regular administration (čl. 106: regular maintenance of the common parts); owners of
  more than half of the shares instructed the manager in writing to have it done; all unit owners agreed; a court
  decided under čl. 100 st. 3 that it be done; danger of damage threatens (čl. 111 st. 2).
* Every share carries unit ownership, so 'etažni vlasnici' (čl. 100) and 'suvlasnici' of the whole property
  (čl. 105–112) are the same persons; that is a restriction of the situation type, the same for both norms.
* Conduct: what the manager does on the instruction: has the repair carried out, or refrains.
* čl. 100 st. 3 (a court decision replacing the agreement) and čl. 111 st. 2 (urgent measures without the others'
  consent) are written as exceptions to čl. 100 st. 1. The witness has neither.
* No priority clause. čl. 105 st. 1 sends the property to the general co-ownership rules 'ako ovim zakonom nije
  drugačije određeno', so čl. 100 st. 1 displaces čl. 58 st. 1; but čl. 112 st. 4 is the chapter's own rule on the
  manager, not a general co-ownership rule, and it yields to nothing. čl. 91 st. 4 puts the chapter's rules before the
  co-ownership rules; both provisions are of that chapter. One consolidated act, so no posterior.
* 'Popravke' is read as the text writes it, every repair of a common part. A reading that keeps routine maintenance
  out of čl. 100 st. 1 has no word in the text, and čl. 106 counts 'građevinske promjene neophodne za održavanje' as
  regular maintenance (the finding's explanation weighs it).
-/

namespace BihLaw.Findings.Bih0232

/-- A job on a building in unit ownership. -/
structure Job where
  /-- Unit ownership (etažno vlasništvo) is established on the co-ownership shares of the property (čl. 91, čl. 105
  st. 1: 'nekretninom na kojoj je na jednom ili više suvlasničkih dijelova osnovano etažno vlasništvo'). -/
  unitOwnership : Bool
  /-- The job is a repair ('popravka'). -/
  repair : Bool
  /-- It is done on a part of the building that serves the building as a whole ('dijelovima zgrade koji služe zgradi
  kao cjelini'). -/
  servesWhole : Bool
  /-- It is a job of regular administration (čl. 106: 'redovno održavanje zajedničkih dijelova i uređaja nekretnine,
  ukljućujući i građevinske promjene neophodne za održavanje'). -/
  regularAdministration : Bool
  /-- Owners of more than half of the shares decided in writing that it be done and instructed the manager so
  (čl. 105 st. 4, čl. 58 st. 1, čl. 112 st. 4 'uputstva većine'). -/
  majorityInstruction : Bool
  /-- All unit owners agreed ('sporazuma svih etažnih vlasnika'). -/
  allAgree : Bool
  /-- A court decided in non-contentious proceedings that the repair be carried out (čl. 100 st. 3). -/
  courtDecided : Bool
  /-- Danger of damage threatens (čl. 111 st. 2: 'Kad prijeti opasnost od štete'). -/
  danger : Bool
  deriving Repr

/-- What the manager does. -/
inductive Act where
  | carryOut
  | refrain
  deriving Repr, DecidableEq

def act : String := "Zakon o vlasništvu i drugim stvarnim pravima"

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act,
    gazette := "Službeni glasnik Brčko distrikta BiH 8/24 (prečišćeni tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22)",
    article }

/-- čl. 100 st. 3: "Ako do sporazuma ne dođe, sud će … odlučiti u vanparničnom postupku da li će se izvršiti određene
popravke …": a court decision takes the place of the agreement. -/
def courtException : Exception Job := { source := src "čl. 100 st. 3", holds := fun j => j.courtDecided = true }

/-- čl. 111 st. 2: "Kad prijeti opasnost od štete, svaki je suvlasnik ovlašten da preduzme hitne mjere bez pristanka
ostalih suvlasnika." -/
def urgentException : Exception Job := { source := src "čl. 111 st. 2", holds := fun j => j.danger = true }

/-- čl. 100 st. 1: "Popravke na dijelovima zgrade koji služe zgradi kao cjelini … mogu se vršiti samo na osnovu
sporazuma svih etažnih vlasnika."

Conditions encoded: a building in unit ownership; a repair; on a part serving the building as a whole. Exceptions:
a court decision (st. 3), urgent measures (čl. 111 st. 2). Compliant: the repair is carried out only if all unit
owners agreed. -/
def unanimity : Norm Job Act :=
  { source := src "čl. 100 st. 1"
    scope := fun j => j.unitOwnership = true ∧ j.repair = true ∧ j.servesWhole = true
    exceptions := [courtException, urgentException]
    deontic := .duty fun j a => a = .carryOut → j.allAgree = true }

/-- čl. 112 st. 4: "Upravnik je obvezan … u obavljanju poslova redovne uprave slijediti uputstva većine", read with
čl. 106 (regular administration includes regular maintenance of the common parts), čl. 105 st. 1 and 4 and čl. 58
st. 1 (the majority: owners of more than half of the shares, deciding in writing).

Conditions encoded: a building in unit ownership; a job of regular administration; the majority instructed the
manager to have it done. Compliant: the manager has it carried out. -/
def majority : Norm Job Act :=
  { source := src "čl. 112 st. 4"
    scope := fun j => j.unitOwnership = true ∧ j.regularAdministration = true ∧ j.majorityInstruction = true
    deontic := .duty fun _ a => a = .carryOut }

/-- Witness: a ten-flat building, unit ownership on every share; the flat roof leaks and its membrane needs repair
(regular maintenance, no danger yet); owners of 60 % of the shares decide in writing to have it repaired and instruct
the manager; the other four owners refuse; no court has decided. -/
def witness : Job :=
  { unitOwnership := true, repair := true, servesWhole := true, regularAdministration := true,
    majorityInstruction := true, allAgree := false, courtDecided := false, danger := false }

theorem unanimity_applies : unanimity.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [unanimity, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl <;> simp [courtException, urgentException, witness]

theorem collide : Collide unanimity majority witness :=
  ⟨unanimity_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1 h2)⟩

/-- An extraordinary repair of a common part (not regular administration, no majority instruction) falls under
čl. 100 st. 1 only. -/
def extraordinaryRepair : Job :=
  { witness with regularAdministration := false, majorityInstruction := false }

/-- Insuring the building on the majority's instruction is regular administration (čl. 106) and no repair: it falls
under čl. 112 st. 4 only. -/
def insurance : Job := { witness with repair := false }

/-- The witness in words: the manager of a ten-flat building in unit ownership is instructed by owners of 60 % of the
shares, deciding in writing, to have the leaking roof membrane repaired. That is regular maintenance of a common part
(čl. 106), so čl. 112 st. 4 obliges the manager to follow the majority. It is also a repair of a part serving the
building as a whole, which čl. 100 st. 1 allows only on the agreement of all unit owners; four refuse, no court has
decided (st. 3) and no danger threatens (čl. 111 st. 2). Carrying out the repair breaks čl. 100 st. 1; refraining
breaks čl. 112 st. 4. Both provisions are of one act; their conditions cross (an extraordinary repair falls under
čl. 100 only, insurance under čl. 112 only), and neither has a priority clause, so no rule settles them. -/
theorem conflict : GenuineConflict unanimity majority :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := extraordinaryRepair) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (not_moreSpecific_of (t := insurance) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0232
