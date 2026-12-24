import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1484: does a remedy delay the dismissal of a civil servant of the SBK Ministry of Internal Affairs: the 'prigovor' (SBK Zakon o unutarnjim poslovima čl. 71) and the 'žalba' (FBiH Zakon o državnoj službi čl. 52 st. 2, taken over by SBK 7/11)

Rejected candidate, proved here (MH-1047); the counterpart for employees is BIH-1167, for HNK BIH-1163.

SBK Zakon o unutarnjim poslovima ('ZUP'), čl. 71: 'Prigovor koji se podnosi na rješenje kojim se odlučuje o pravima i dužnostima
djelatnika ne odlaže izvršenje rješenja.'

Zakon o državnoj službi ('ZDS'), čl. 52 st. 2: against the dismissal the civil servant may within 15 days 'podnijeti žalbu Odboru za
žalbe. Žalba odlaže izvršenje odluke o razrješenju.'

The candidate rests on reading 'prigovor' as whatever remedy lies against the decision. The texts do not bear it, for the reasons of
BIH-1167: the FBiH Zakon o upravnom postupku lists 'žalbe, prigovori' side by side (čl. 63 st. 1); ZUP itself writes 'žalbe' elsewhere
(čl. 19h st. 2); čl. 71 names no appeal and no Appeals Board, and the ZDS knows no 'prigovor'. What an *appeal* does to the dismissal
čl. 71 does not say; the ZDS, which gives the appeal, does, and ZUP čl. 55 applies it where no law says otherwise. That here both laws
are the canton's own changes only the priority question, which does not arise.

So the Ministry honours both: it does not wait for an objection, and it waits for an appeal (`compatible`). On the candidate's reading
the two collide and nothing settles them (`literal_genuine`).


**Priority (settled in MH-1047 for all the candidates of MH-1007).** The canton took the ZDS over 'kao kantonalni zakon' (Zakon o
preuzimanju, 7/11, čl. 1, in force 2. 7. 2011; čl. 2: in the cantonal and municipal civil service bodies), so both are laws of one
legal order and rank. The interior law is the earlier and special one (one Ministry), the ZDS the later and general one. Each has a
clause that puts itself first:
* ZUP čl. 55: the laws on employment of the staff of the canton's administration 'primjenjuju se i za djelatnike Ministarstva, ako
  zakonom nije drugačije propisano';
* ZDS čl. 47: 'Na državnog službenika primjenjuje se Zakon o radu, ostali zakoni … kojima se uređuju prava i obaveze iz radnih odnosa,
  osim ako ovim zakonom nije drugačije utvrđeno.'
Both are encoded as `overrides`; they point in opposite directions. ZDS čl. 76 st. 2 ('propisi koji su u suprotnosti s odredbama ovog
zakona imaju se uskladiti') orders contrary rules to be changed; it neither repeals them nor says which applies until then, so it is no
`overrides` clause.

Modelling choice, as in BIH-1167: the conduct is on account of which pending remedy the Ministry holds the dismissal back, because each
article speaks of the effect of its own remedy only.
-/

namespace BihLaw.Findings.Bih1484

open BihLaw

def interiorAct : String := "Zakon o unutarnjim poslovima Kantona Središnja Bosna"

def zdsAct : String := "Zakon o državnoj službi u Federaciji Bosne i Hercegovine"

def zupSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := interiorAct,
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article }

/-- The ZDS as the canton's own law (7/11 čl. 1). -/
def zdsSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := zdsAct,
    gazette := "Službene novine Srednjobosanskog kantona 7/11 (Službene novine Federacije BiH 29/03, 23/04, 39/04, 54/04, 67/05, 8/06)",
    article }

/-- The dismissal of a civil servant of the Ministry, and the remedies pending against it. -/
structure Dismissal where
  /-- A 'prigovor' is pending. -/
  objectionPending : Bool
  /-- A 'žalba' to the Appeals Board, filed within 15 days, is pending. -/
  appealPending : Bool
  /-- For two negative ratings, which ZDS čl. 52 st. 1 excepts. -/
  twoNegativeRatings : Bool
  deriving DecidableEq, Repr

/-- On account of which remedy the Ministry holds the dismissal back. -/
structure Handling where
  heldForObjection : Bool
  heldForAppeal : Bool
  deriving DecidableEq, Repr

/-- The dismissal is carried out while the remedies are pending. -/
def Handling.enforced (h : Handling) : Prop := h.heldForObjection = false ∧ h.heldForAppeal = false

/-- ZUP čl. 71 as written. Conditions encoded: a 'prigovor' is pending against a decision on rights and duties of staff (a dismissal,
the situation type). Compliant: the decision is not held back on its account. -/
def interior : Norm Dismissal Handling :=
  { source := zupSource "čl. 71"
    enacted := 19970314
    scope := fun d => d.objectionPending = true
    overrides := fun src => src.act = zdsAct
    deontic := .duty fun _ h => h.heldForObjection = false }

/-- ZUP čl. 71 on the candidate's reading: 'prigovor' is any remedy, and the Ministry may carry the dismissal out meanwhile. -/
def interiorAnyRemedy : Norm Dismissal Handling :=
  { interior with
    scope := fun d => d.objectionPending = true ∨ d.appealPending = true
    deontic := .permission fun _ h => h.enforced }

/-- ZDS čl. 52 st. 2 with st. 1. Conditions encoded: an appeal in time is pending against a dismissal under st. 1 (not čl. 51 tač. h).
Compliant: the dismissal is held back on its account. -/
def zds : Norm Dismissal Handling :=
  { source := zdsSource "čl. 52 st. 2"
    enacted := 20110702
    scope := fun d => d.appealPending = true ∧ d.twoNegativeRatings = false
    overrides := fun src => src.act = interiorAct
    deontic := .duty fun _ h => h.heldForAppeal = true }

/-- One way of handling the dismissal honours both articles in every situation: do not wait for an objection, wait for an appeal. The
rejection of BIH-1484, proved. -/
theorem compatible (d : Dismissal) : ¬ Collide interior zds d :=
  fun ⟨_, _, h⟩ => h ⟨false, true⟩ ⟨rfl, rfl⟩

theorem no_genuine : ¬ GenuineConflict interior zds :=
  fun ⟨d, h, _⟩ => compatible d h

/-- A civil servant dismissed on another ground than two negative ratings appeals on the tenth day. -/
def witness : Dismissal := { objectionPending := false, appealPending := true, twoNegativeRatings := false }

/-- The candidate's reading: were 'prigovor' the appeal of the ZDS, the two would conflict. -/
theorem literal_genuine : GenuineConflict interiorAnyRemedy zds :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inr rfl), Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨false, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

end BihLaw.Findings.Bih1484
