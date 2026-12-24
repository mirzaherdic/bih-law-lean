import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1485: ending the employment of a civil servant of the SBK Ministry of Internal Affairs without consent at 20 years of pension service, in the interest of the service: allowed (SBK Zakon o unutarnjim poslovima čl. 64) vs a right to permanent employment until the conditions for a pension are met (FBiH Zakon o državnoj službi čl. 18 st. 1 tač. a, 51, taken over by SBK 7/11)

Formalized in MH-1047.

SBK Zakon o unutarnjim poslovima ('ZUP'), čl. 64 (3/97): 'Kada to interes službe zahtijeva, djelatniku Ministarstva koji ima najmanje 20
godina mirovinskog staža, od čega najmanje 10 godina efektivno provedenih na poslovima i zadacima na kojima se staž osiguranja računa u
uvećanom trajanju može, i bez njegova pristanka, prestati radni odnos sa pravom na starosnu mirovinu i prije ispunjenja općih uvjeta za
sticanje starosne mirovine.'

Zakon o državnoj službi ('ZDS'):
* čl. 18 st. 1 tač. a: the right 'na stalni radni odnos do sticanja uvjeta za penziju, osim ako ovim zakonom nije drugačije utvrđeno'.
* čl. 51: the grounds; 'b) ispunjavanja zakonskih godina života, odnosno navršenjem 40 godina penzijskog staža'. None is the interest of
  the service; redundancy (tač. e, čl. 36) has its own conditions.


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

**'Uvjeti za penziju'.** Čl. 64 gives an old-age pension with the end of employment, so one could say the conditions for a pension are
then met. But it says itself that this is before the general conditions are fulfilled, and ZDS čl. 51 tač. b names those: the statutory
age or 40 years. Read as the general conditions here; on the other reading nothing collides (`no_collision_if_64_counts`).

Modelling choices.
* Situation type: civil servants of the canton's bodies who are not police officers. Čl. 64 covers every 'djelatnik Ministarstva', so
  nothing hangs on who is an authorised official. The ten years need not be in the present post ('na poslovima i zadacima').
* Čl. 64 is a permission ('može'); the ZDS a duty to keep the employment going. Open term: 'interes službe'.
-/

namespace BihLaw.Findings.Bih1485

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

/-- A civil servant of a cantonal body, not a police officer. Service in whole years. -/
structure Servant where
  inMinistry : Bool
  /-- 'mirovinski staž' -/
  pensionService : Nat
  /-- Of it, effectively spent on work whose insurance service counts with increased duration. -/
  hardService : Nat
  /-- He has reached the statutory age for a pension. -/
  statutoryAge : Bool
  /-- He leaves of his own will (ZDS čl. 51 tač. a). -/
  leavesVoluntarily : Bool
  /-- Another ground of ZDS čl. 51 exists (tač. c–k). -/
  otherGround : Bool
  deriving DecidableEq, Repr

/-- What the Ministry does with the employment. -/
inductive Outcome where
  | ends
  | continues
  deriving DecidableEq, Repr

/-- ZUP čl. 64: 'Kada to interes službe zahtijeva'. -/
def serviceInterest : OpenTerm Servant :=
  { term := "Kada to interes službe zahtijeva", source := zupSource "čl. 64"
    decidedBy := "the Ministry (the minister or the police commissioner, čl. 17 st. 3 tač. 9), under court review"
    why := "the law gives no criteria for when the interest of the service requires the end of employment" }

/-- ZUP čl. 64 (quoted above). Conditions encoded: staff of the Ministry; at least 20 years of pension service, at least 10 of them on
work with increased duration; the interest of the service requires it (open term). Allowed: ending the employment, also without
consent. Overrides the ZDS by čl. 55. -/
def interior : Norm Servant Outcome :=
  { source := zupSource "čl. 64"
    enacted := 19970314
    scope := fun s => s.inMinistry = true ∧ 20 ≤ s.pensionService ∧ 10 ≤ s.hardService ∧ serviceInterest.Holds s
    overrides := fun src => src.act = zdsAct
    deontic := .permission fun _ x => x = .ends }

/-- ZDS čl. 18 st. 1 tač. a (quoted above). Conditions encoded: a civil servant (the situation type). Exceptions: the conditions for a
pension and the other grounds of čl. 51. Compliant: the employment continues. Overrides other employment laws by čl. 47. -/
def zds : Norm Servant Outcome :=
  { source := zdsSource "čl. 18 st. 1 tač. a"
    enacted := 20110702
    scope := fun _ => True
    exceptions :=
      [{ source := zdsSource "čl. 51 tač. b", holds := fun s => s.statutoryAge = true ∨ 40 ≤ s.pensionService },
       { source := zdsSource "čl. 51 tač. a", holds := fun s => s.leavesVoluntarily = true },
       { source := zdsSource "čl. 51 tač. c–k", holds := fun s => s.otherGround = true }]
    overrides := fun src => src.act = interiorAct
    deontic := .duty fun _ x => x = .continues }

/-- A former police officer in a civil servant's post in the Ministry: 22 years of pension service, 12 of them in the police, below
the statutory age, unwilling to leave. -/
def witness : Servant :=
  { inMinistry := true, pensionService := 22, hardService := 12, statutoryAge := false, leavesVoluntarily := false,
    otherGround := false }

/-- A civil servant of another cantonal body: under the ZDS only. -/
def elsewhere : Servant := { witness with inMinistry := false }

/-- The two clauses alone (ZUP čl. 55, ZDS čl. 47) leave the pair unsettled: each law puts itself first. -/
theorem unsettled_by_clauses : ¬ Settled interior zds ∧ ¬ Settled zds interior :=
  ⟨fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- Without the clauses the pair is unsettled too: *specialis* points to the interior law, *posterior* to the ZDS. No choice of
clause changes this. -/
theorem unsettled_by_rules : ¬ Settled interior zds ∧ ¬ Settled zds interior :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ _ => True.intro, elsewhere, True.intro, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The Ministry may end the witness's employment by čl. 64 if the interest of the service requires it; the ZDS obliges it to keep him,
since he meets no condition for a pension and no ground of čl. 51. Genuine, if the Ministry determines the interest so. -/
theorem conflict (h : Determined [serviceInterest] witness) : GenuineConflict interior zds :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide, h _ (List.mem_singleton.2 rfl)⟩,
      ⟨True.intro, by simp [zds, witness]⟩,
      .ends, rfl, fun h => Outcome.noConfusion h⟩,
    unsettled_by_rules⟩

/-- The ZDS on the reading that the pension of ZUP čl. 64 is itself a case of 'sticanje uvjeta za penziju'. -/
def zdsIf64Counts : Norm Servant Outcome :=
  { zds with exceptions := { source := zupSource "čl. 64", holds := interior.scope } :: zds.exceptions }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_64_counts (s : Servant) : ¬ Collide interior zdsIf64Counts s :=
  fun hc => hc.2.1.2 _ (List.Mem.head _) hc.1.1

/-- Control: a civil servant who meets the general conditions for a pension may be retired under both laws. -/
theorem no_collision_if_pension_due (s : Servant) (h : s.statutoryAge = true ∨ 40 ≤ s.pensionService) :
    ¬ Collide interior zds s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1485
