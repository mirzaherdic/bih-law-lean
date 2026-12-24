import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1167: does a remedy delay a decision on the rights and duties of a namještenik of the SBK Ministry of Internal Affairs: the 'prigovor' (SBK Zakon o unutarnjim poslovima čl. 71) and the 'žalba' (FBiH Zakon o namještenicima čl. 16 st. 2)

Rejected candidate, proved here (MH-938); counterpart of BIH-1163 (HNK).

SBK Zakon o unutarnjim poslovima čl. 71: 'Prigovor koji se podnosi na rješenje kojim se odlučuje o pravima i dužnostima djelatnika
ne odlaže izvršenje rješenja.'

FBiH Zakon o namještenicima (ZN):
* čl. 16 st. 1: against the decision the employee may within 15 days 'izjavi žalbu Odboru državne službe za žalbe'. St. 2: 'Žalba
  odlaže izvršenje rješenja ako ovim Zakonom nije drugačije predviđeno.' Other rules in ZN: čl. 68 st. 3 (suspension), čl. 71 st. 4
  (end of employment under čl. 70 st. 1 tač. 4, 9, 10).

The candidate rests on reading 'prigovor' as whatever remedy lies against the decision, the federal appeal included. The texts do not
bear it:
* the two words name different things: the FBiH Zakon o upravnom postupku lists 'žalbe, prigovori' side by side (čl. 63 st. 1), and
  the SBK law itself writes 'žalbe' elsewhere (čl. 19h st. 2, complaints about the police commissioner);
* čl. 71 names no appeal, no Appeals Board and no body above the Ministry, and ZN knows no 'prigovor';
* the SBK law has no counterpart of HNK čl. 79 st. 4 (questions it does not regulate go to the federal law), but the result does not
  hang on it: what an *appeal* does to the decision čl. 71 does not say, and ZN, which gives the appeal, applies by its own čl. 1
  (and by čl. 55 of the SBK law, which applies the staff laws where no law says otherwise).

So čl. 71 denies the objection a delaying effect, and čl. 16 st. 2 gives one to the appeal. The Ministry honours both: it does not
wait for an objection, and it waits for an appeal (`compatible`), also where both are pending. On the candidate's reading the two
collide (`literal_genuine`).

Modelling choice. The conduct is on account of which pending remedy the Ministry holds the decision back, because each article
speaks of the effect of its own remedy only: 'ne odlaže' says that the objection is no ground to wait, not that the decision is
carried out in spite of any other ground.
-/

namespace BihLaw.Findings.Bih1167

open BihLaw

/-- A decision of the SBK Ministry of Internal Affairs on the rights and duties of a namještenik, and the remedies pending. -/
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

def sbkSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05",
    article := "čl. 71" }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- SBK čl. 71 as written (quoted above).

Conditions encoded: a 'prigovor' is pending against the decision. Compliant: the decision is not held back on its account. -/
def cantonal : Norm Decision Handling :=
  { source := sbkSource
    enacted := 19970314
    scope := fun d => d.objectionPending = true
    deontic := .duty fun _ h => h.heldForObjection = false }

/-- SBK čl. 71 on the candidate's reading: 'prigovor' is any remedy, and the Ministry may carry the decision out meanwhile. -/
def cantonalAnyRemedy : Norm Decision Handling :=
  { source := sbkSource
    enacted := 19970314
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
rejection of BIH-1167, proved. -/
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

end BihLaw.Findings.Bih1167
