import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3959: entry with a reserved priority after the owner's bankruptcy opened (Brčko Zakon o registru zemljišta čl. 73 st. 3 vs Zakon o stečaju čl. 119)

Formalized in MH-2777. Z = Zakon o registru zemljišta i prava na zemljištu (11/01, 1/03, 14/03, 19/07, 2/08; the corpus's consolidation, no amendment touches čl. 73);
S = Zakon o stečaju (official consolidated text 18/25; in force 29. 6. 2019, S čl. 299; later amendments did not write čl. 119).

* Z čl. 73 st. 3, first sentence: 'Ako vlasnik zemljišta ili hipotekarni vjerovnik padnu pod stečaj prije nego što bude podnesen prijedlog, upis za koji je bio zabilježen prvenstveni red dopustiće se samo ako je isprava o
  poslu bila već sastavljena prije dana otvaranja stečaja, a dan sastavljanja isprave dokazan javnom ovjerom.' Second: 'Ako isprava ne ispunjava te pretpostavke, prosuđivaće se prema propisima o stečaju da li je takav upis dopušten ili nije.'
* Z čl. 30 st. 2: 'Uknjižba je upis kojim se konačno stiču, prenose, ograničavaju ili prestaju knjižna prava.'
* S čl. 119 st. 1: 'Nakon otvaranja stečajnog postupka ne mogu se valjano sticati prava na dijelovima imovine koja ulazi u stečajnu masu i u slučaju da se sticanje zasniva na raspolaganju stečajnog dužnika …'; st. 2: not
  for 'slučajeve sticanja povjerenjem u javne evidencije u kojima se vode podaci o nepokretnostima …'.

**What decides.** The conditions cross: Z also covers land the law keeps out of the estate (S čl. 2 item 17 'ako drugim propisima nije predviđeno drugačije', čl. 191 st. 2 'na stvarima koje su zakonom izuzete iz stečajne mase') and a deletion of
the bankrupt creditor's mortgage (Z čl. 70 st. 2), by which nobody acquires a right. So *specialis* orders nothing and *posterior* points to S. The second sentence of Z čl. 73 st. 3 sends to the bankruptcy rules only the
deeds that fail the two conditions; for the others it keeps them out. It is read here as a clause of Z that its rule applies in place of the bankruptcy rules. That is an inference *a contrario*, and the clause is the earlier law's: clause and later date
point opposite ways, so nothing settles the pair. `settled_without_clause` is the result if it is no such clause.
-/

namespace BihLaw.Findings.Bih3959

open BihLaw

/-- When bankruptcy opened over the person entered as owner or mortgage creditor. -/
inductive Opening where
  | never
  | beforeApplication
  /-- after the application was filed and before the entry -/
  | beforeEntry
  deriving DecidableEq, Repr

/-- A requested entry against that person. -/
structure Request where
  opening : Opening
  /-- the priority was noted for it (Z čl. 70) and the application came within the time limit, with the ruling (čl. 72, 73 st. 1) -/
  reserved : Bool
  /-- the general conditions of an entry are met (Z čl. 40 to 44) -/
  formal : Bool
  /-- the deed was drawn up before the day the bankruptcy opened -/
  deedBefore : Bool
  /-- its day is proved by public certification -/
  certified : Bool
  /-- the land or the mortgage belongs to the estate (S čl. 2 item 17) -/
  inEstate : Bool
  /-- the entry gives the applicant a right; `false`: it only deletes one -/
  acquires : Bool
  /-- the applicant knew of the bankruptcy when they applied -/
  knew : Bool
  deriving DecidableEq, Repr

inductive Outcome where
  /-- the entry is made and has its effect (Z čl. 30 st. 2) -/
  | entered
  /-- no entry, no right -/
  | refused
  deriving DecidableEq, Repr

def z (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o registru zemljišta i prava na zemljištu",
    gazette := "Službeni glasnik Brčko distrikta BiH 11/01, 1/03, 14/03, 19/07, 2/08 (čl. 161–224 repealed by 2/12)", article }

def st (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o stečaju",
    gazette := "Službeni glasnik Brčko distrikta BiH 18/25 (prečišćeni tekst: 16/19, 29/20, 16/22, 13/25)", article }

/-- Z čl. 73 st. 3, first sentence, without the second. Conditions encoded: bankruptcy before the application; a reserved priority used in time; the general conditions; a deed older than the opening, its day publicly certified.
In force with the Zakon o vlasništvu of the same issue 11/01, on 14. 10. 2001 (its čl. 211; Z čl. 274 has the same eight days). -/
def entryBare : Norm Request Outcome :=
  { source := z "čl. 73 st. 3", enacted := 20011014
    scope := fun r => r.opening = .beforeApplication ∧ r.reserved = true ∧ r.formal = true ∧ r.deedBefore = true ∧ r.certified = true
    deontic := .permission fun _ c => c = .entered }

/-- The whole paragraph. The clause: 'Ako isprava ne ispunjava te pretpostavke, prosuđivaće se prema propisima o stečaju da li je takav upis dopušten ili nije' (read *a contrario*, see above). -/
def entry : Norm Request Outcome :=
  { entryBare with overrides := fun src => src.act = "Zakon o stečaju" }

/-- When an acquisition is one 'povjerenjem u javne evidencije' (S čl. 119 st. 2). -/
inductive Trust where
  /-- the applicant did not know of the bankruptcy when they applied: Z čl. 8 st. 3 protects who acted in good faith, 'ako nije znalo' -/
  | atApplication
  /-- whoever relied on the noted priority, whatever they learned afterwards -/
  | atNote
  deriving DecidableEq, Repr

def Trust.protects : Trust → Request → Prop
  | .atApplication, r => r.knew = false
  | .atNote, r => r.reserved = true

/-- S čl. 119 st. 1 (quoted above). Conditions encoded: after the opening; a right is acquired; in property of the estate. St. 2 is the exception. Proceedings begun before 29. 6. 2019 follow the older law (čl. 296 st. 1) and are not cases here. -/
def noAcquisition (t : Trust) : Norm Request Outcome :=
  { source := st "čl. 119 st. 1", enacted := 20190629
    scope := fun r => r.opening ≠ .never ∧ r.acquires = true ∧ r.inEstate = true
    exceptions := [{ source := st "čl. 119 st. 2", holds := t.protects }]
    deontic := .duty fun _ c => c ≠ .entered }

/-- A company had its intention to sell noted, sold the parcel by a certified deed, and went bankrupt; the buyer learned of it and then applied in time. -/
def witness : Request := ⟨.beforeApplication, true, true, true, true, true, true, true⟩

/-- Both provisions govern the witness: the one allows the entry that gives the buyer the ownership, the other lets nobody acquire it. -/
theorem collision : Collide entry (noAcquisition .atApplication) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩, ⟨⟨by decide, rfl, rfl⟩, ?_⟩, .entered, rfl, fun h => h rfl⟩
  intro e he
  simp only [noAcquisition, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h

/-- *Lex posterior* points to the bankruptcy law. -/
theorem posterior (t : Trust) : PrevailsBy .posterior (noAcquisition t) entry :=
  ⟨rfl, rfl, by cases t <;> decide, by decide, by cases t <;> decide⟩

/-- The clause points to the land register law. -/
theorem express (t : Trust) : PrevailsBy .express entry (noAcquisition t) :=
  Or.inr ⟨rfl, rfl, rfl⟩

/-- Witness: a company has the register note that it intends to sell its parcel, signs the sale, the day publicly certified, and then goes bankrupt. The buyer learns of the bankruptcy and applies within the 60 days. All conditions of
Z čl. 73 st. 3 are met, so the entry is to be allowed. The parcel is in the estate, the bankruptcy is open, and the buyer does not rely on the register in good faith, so by S čl. 119 no right can be validly acquired. -/
theorem conflict : GenuineConflict entry (noAcquisition .atApplication) :=
  ⟨witness, collision, fun h => h.2 .posterior (posterior _), fun h => h.2 .express (express _)⟩

/-! ## Controls: the readings not taken -/

/-- The conditions cross, so *specialis* orders nothing: Z also covers land outside the estate, S also entries without a reserved priority. -/
theorem crossing (t : Trust) : ¬ MoreSpecific entryBare (noAcquisition t) ∧ ¬ MoreSpecific (noAcquisition t) entryBare :=
  ⟨not_moreSpecific_of (t := { witness with inEstate := false }) ⟨rfl, rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2),
   not_moreSpecific_of (t := { witness with reserved := false }) ⟨by decide, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1)⟩

/-- If the second sentence is no clause of priority, the later bankruptcy law prevails and there is no defect. -/
theorem settled_without_clause (t : Trust) : Settled (noAcquisition t) entryBare := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by cases t <;> decide, by decide, by cases t <;> decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact (crossing t).1 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by cases t <;> decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases h with h | ⟨h, _⟩ <;> exact h

/-- If whoever relied on the noted priority acquires 'povjerenjem u javne evidencije', S čl. 119 st. 2 lets every such entry through. -/
theorem no_conflict_if_trust_at_note : ¬ GenuineConflict entry (noAcquisition .atNote) := by
  rintro ⟨s, hc, _⟩
  exact hc.2.1.2 _ (List.mem_singleton.2 rfl) hc.1.1.2.1

/-- If the first sentence only adds a condition ('samo ako') and leaves the rest to the bankruptcy law, it orders a refusal where the deed fails and allows nothing by itself. -/
def onlyNecessary : Norm Request Outcome :=
  { source := z "čl. 73 st. 3", enacted := 20011014
    scope := fun r => r.opening = .beforeApplication ∧ r.reserved = true
    deontic := .duty fun r c => c = .entered → r.deedBefore = true ∧ r.certified = true }

theorem no_conflict_if_only_necessary (t : Trust) : ¬ GenuineConflict onlyNecessary (noAcquisition t) :=
  fun ⟨_, hc, _⟩ => hc.2.2 .refused ⟨fun h => Outcome.noConfusion h, fun h => Outcome.noConfusion h⟩

end BihLaw.Findings.Bih3959
