import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1163: does a remedy delay a decision on the rights and duties of a namještenik of the HNK Ministry of Internal Affairs: the 'prigovor' (HNK Zakon o unutrašnjim poslovima čl. 70) and the 'žalba' (FBiH Zakon o namještenicima čl. 16 st. 2)

Rejected candidate, proved here (MH-937).

HNK Zakon o unutrašnjim poslovima:
* čl. 70: 'Prigovor koji se podnosi na rješenje kojim se odlučuje o pravima i dužnostima službenika i namještenika ne odlaže
  izvršenje rješenja.'
* čl. 79 st. 4: 'Pitanja koja nisu regulisana ovim Zakonom regulisaju se odgovarajućim odredbama važećih federalnih ili kantonalnih
  zakona, …'.

FBiH Zakon o namještenicima (ZN):
* čl. 16 st. 1: against the decision the employee may within 15 days 'izjavi žalbu Odboru državne službe za žalbe'. St. 2: 'Žalba
  odlaže izvršenje rješenja ako ovim Zakonom nije drugačije predviđeno.' Other rules in ZN: čl. 68 st. 3 (suspension), čl. 71 st. 4
  (end of employment under čl. 70 st. 1 tač. 4, 9, 10).

The candidate rests on reading 'prigovor' as whatever remedy lies against the decision, the federal appeal included. The texts do not
bear it:
* the two words name different remedies: the FBiH Zakon o upravnom postupku lists 'žalbe, prigovori' side by side (čl. 63 st. 1), and
  the HNK law itself writes 'žalba' where it means an appeal (čl. 33, to the court against detention);
* čl. 70 says nothing of an appeal, of the Appeals Board or of any body above the Ministry, and ZN knows no 'prigovor';
* what an appeal does to the decision is then a question the HNK law does not regulate, and its čl. 79 st. 4 leaves it to the
  federal law.

So čl. 70 denies the objection a delaying effect, and čl. 16 st. 2 gives one to the appeal. The Ministry honours both: it does not
wait for an objection, and it waits for an appeal (`compatible`), also where both are pending. On the candidate's reading the two
collide (`literal_genuine`).

Modelling choice. The conduct is on account of which pending remedy the Ministry holds the decision back, because each article
speaks of the effect of its own remedy only: 'ne odlaže' says that the objection is no ground to wait, not that the decision is
carried out in spite of any other ground.
-/

namespace BihLaw.Findings.Bih1163

open BihLaw

/-- A decision of the HNK Ministry of Internal Affairs on the rights and duties of a namještenik, and the remedies pending. -/
structure Decision where
  /-- A 'prigovor' is pending. -/
  objectionPending : Bool
  /-- A 'žalba' to the Appeals Board, in time, is pending. -/
  appealPending : Bool
  /-- The decision suspends the employee (ZN čl. 65, 66, 68). -/
  suspension : Bool
  /-- It ends the employment under ZN čl. 70 st. 1 tač. 4, 9 or 10. -/
  endWithoutDelay : Bool
  deriving DecidableEq, Repr

/-- On account of which remedy the Ministry holds the decision back. -/
structure Handling where
  heldForObjection : Bool
  heldForAppeal : Bool
  deriving DecidableEq, Repr

/-- The decision is carried out while the remedies are pending. -/
def Handling.enforced (h : Handling) : Prop := h.heldForObjection = false ∧ h.heldForAppeal = false

def hnkSource : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25",
    article := "čl. 70" }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- HNK čl. 70 as written (quoted above).

Conditions encoded: a 'prigovor' is pending against the decision. Compliant: the decision is not held back on its account. -/
def cantonal : Norm Decision Handling :=
  { source := hnkSource
    scope := fun d => d.objectionPending = true
    deontic := .duty fun _ h => h.heldForObjection = false }

/-- HNK čl. 70 on the candidate's reading: 'prigovor' is any remedy, and the Ministry may carry the decision out meanwhile. -/
def cantonalAnyRemedy : Norm Decision Handling :=
  { source := hnkSource
    scope := fun d => d.objectionPending = true ∨ d.appealPending = true
    deontic := .permission fun _ h => h.enforced }

/-- ZN čl. 68 st. 3: 'Izjavljena žalba ne odlaže izvršenje rješenja' (suspension). -/
def suspensionException : Exception Decision :=
  { source := znSource "čl. 68 st. 3", holds := fun d => d.suspension = true }

/-- ZN čl. 71 st. 4: '… osim u slučajevima iz člana 70. stav (1) tačke 4), 9) i 10)'. -/
def endException : Exception Decision :=
  { source := znSource "čl. 71 st. 4", holds := fun d => d.endWithoutDelay = true }

/-- ZN čl. 16 st. 2 (quoted above).

Conditions encoded: an appeal in time against the decision is pending; exceptions čl. 68 st. 3, čl. 71 st. 4. Compliant: the
decision is held back on its account. -/
def federal : Norm Decision Handling :=
  { source := znSource "čl. 16 st. 2"
    enacted := 20050816
    scope := fun d => d.appealPending = true
    exceptions := [suspensionException, endException]
    deontic := .duty fun _ h => h.heldForAppeal = true }

/-- One way of handling a decision honours both articles in every situation: do not wait for an objection, wait for an appeal. The
rejection of BIH-1163, proved. -/
theorem compatible (d : Decision) : ¬ Collide cantonal federal d :=
  fun ⟨_, _, h⟩ => h ⟨false, true⟩ ⟨rfl, rfl⟩

theorem no_genuine : ¬ GenuineConflict cantonal federal :=
  fun ⟨d, h, _⟩ => compatible d h

/-- The minister transfers an administrative employee to another post; the employee appeals on the tenth day. -/
def witness : Decision := { objectionPending := false, appealPending := true, suspension := false, endWithoutDelay := false }

/-- The candidate's reading: were 'prigovor' the federal appeal, the two would conflict. -/
theorem literal_genuine : GenuineConflict cantonalAnyRemedy federal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl),
    ⟨rfl, by simp [federal, suspensionException, endException, witness]⟩,
    ⟨false, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1163
