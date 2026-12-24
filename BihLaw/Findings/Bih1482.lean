import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1482: a civil servant who is an authorised official of the SBK Ministry of Internal Affairs does not achieve the expected results: the employment ends (SBK Zakon o unutarnjim poslovima čl. 61 st. 1 tač. 5) vs it ends only after two negative ratings in a row (FBiH Zakon o državnoj službi čl. 18 st. 1 tač. a, 33 st. 7, 8, 51, taken over by SBK 7/11)

Formalized in MH-1047.

SBK Zakon o unutarnjim poslovima ('ZUP'), čl. 61 st. 1 (3/97): 'Osim u slučajevima predviđenim zakonom kojim se uređuju radni odnosi
djelatnika tijela uprave, ovlaštenoj službenoj osobi prestaje radni odnos i u slučaju ako: … 5. se utvrdi da svojim radom, stručnim i
drugim sposobnostima ne može odgovarati zahtjevima izvršavanja poslova i zadataka na koje je raspoređena ili ako ne ostvaruje predviđene
rezultate rada.' The grounds are added to those of the general law.

Zakon o državnoj službi ('ZDS'):
* čl. 18 st. 1 tač. a: a civil servant has the right 'na stalni radni odnos do sticanja uvjeta za penziju, osim ako ovim zakonom nije
  drugačije utvrđeno'. Only the ZDS's own grounds count.
* čl. 51: the grounds; for poor work 'g) nezadovoljavajući probni period; h) dvije uzastopno negativne ocjene rada'.
* čl. 33 st. 7: after a negative rating the civil servant 'prolazi poseban program'; st. 8: after two in a row the head dismisses.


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

**Can a civil servant be an 'ovlaštena službena osoba'?** The laws allow it. ZUP čl. 26 st. 2 counts besides operational staff 'drugi
djelatnici čiji poslovi i zadaci i odgovornosti su u neposrednoj svezi sa vršenjem ovih poslova'; čl. 12 tač. 9 and čl. 79 speak of
'policije i drugih ovlaštenih službenih osoba', so there are authorised officials who are not police. ZDS čl. 5 st. 6 excludes only
'pripadnike policije', and ZDS čl. 1 st. 2 makes a civil servant of whoever is appointed by a decision to a post in a civil service
body. Whom the Ministry's rulebook names (čl. 26 st. 3) is a fact about the witness (`authorisedOfficial`); the rulebook was not read.

Modelling choices.
* Situation type: civil servants of the canton's bodies who are not police officers (ZDS čl. 5 st. 6; police officers have their own law
  since 12/06). Conduct: whether the employment ends.
* That the results are not achieved is for the Ministry to establish ('se utvrdi'): an open term.
-/

namespace BihLaw.Findings.Bih1482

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

/-- A civil servant of a cantonal body, not a police officer. -/
structure Servant where
  /-- Employed in the Ministry of Internal Affairs (ZUP čl. 1, 55). -/
  inMinistry : Bool
  /-- Named an authorised official by the rulebook (ZUP čl. 26 st. 2, 3). -/
  authorisedOfficial : Bool
  /-- Negative ratings in a row, the last one included (ZDS čl. 33 st. 5, 7, 8). -/
  negativeRatings : Nat
  /-- The probation ended with an unsatisfactory rating (ZDS čl. 32 st. 3 tač. b, 51 tač. g). -/
  probationFailed : Bool
  /-- Another ground of ZDS čl. 51 exists (tač. a–f, i–k). -/
  otherGround : Bool
  deriving DecidableEq, Repr

/-- What the head does with the employment. -/
inductive Outcome where
  | ends
  | continues
  deriving DecidableEq, Repr

/-- ZUP čl. 61 st. 1 tač. 5: 'ne ostvaruje predviđene rezultate rada', once 'se utvrdi'. -/
def poorResults : OpenTerm Servant :=
  { term := "ne ostvaruje predviđene rezultate rada", source := zupSource "čl. 61 st. 1 tač. 5"
    decidedBy := "the Ministry (the minister or the police commissioner, čl. 17 st. 3 tač. 9, 19b st. 3), under court review"
    why := "the law does not say which results are expected or how the failure is established" }

/-- ZUP čl. 61 st. 1 tač. 5 (quoted above). Conditions encoded: the Ministry; an authorised official; it is established that the
expected results are not achieved (open term). Compliant: the employment ends. Overrides the ZDS by čl. 55. -/
def interior : Norm Servant Outcome :=
  { source := zupSource "čl. 61 st. 1 tač. 5"
    enacted := 19970314
    scope := fun s => s.inMinistry = true ∧ s.authorisedOfficial = true ∧ poorResults.Holds s
    overrides := fun src => src.act = zdsAct
    deontic := .duty fun _ x => x = .ends }

/-- ZDS čl. 18 st. 1 tač. a with čl. 33 st. 7, 8 (quoted above). Conditions encoded: a civil servant (the situation type).
Exceptions: the grounds of čl. 51. Compliant: the employment continues. Overrides other employment laws by čl. 47. -/
def zds : Norm Servant Outcome :=
  { source := zdsSource "čl. 18 st. 1 tač. a"
    enacted := 20110702
    scope := fun _ => True
    exceptions :=
      [{ source := zdsSource "čl. 51 tač. h", holds := fun s => 2 ≤ s.negativeRatings },
       { source := zdsSource "čl. 51 tač. g", holds := fun s => s.probationFailed = true },
       { source := zdsSource "čl. 51 tač. a–f, i–k", holds := fun s => s.otherGround = true }]
    overrides := fun src => src.act = interiorAct
    deontic := .duty fun _ x => x = .continues }

/-- An authorised official past probation, with one negative rating, the first. -/
def witness : Servant :=
  { inMinistry := true, authorisedOfficial := true, negativeRatings := 1, probationFailed := false, otherGround := false }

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

/-- The witness has his first negative rating, and the Ministry establishes that he does not achieve the expected results. The
interior law ends the employment; the ZDS keeps it and sends him to the programme of čl. 33 st. 7, since one rating is no ground of
čl. 51. Genuine, if the Ministry determines the results so. -/
theorem conflict (h : Determined [poorResults] witness) : GenuineConflict interior zds :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩,
      ⟨True.intro, by simp [zds, witness]⟩,
      fun _ ⟨h1, h2⟩ => Outcome.noConfusion (h1.symm.trans h2)⟩,
    unsettled_by_rules⟩

/-- Control: after two negative ratings in a row both laws end the employment. -/
theorem no_collision_two_ratings (s : Servant) (h : 2 ≤ s.negativeRatings) : ¬ Collide interior zds s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- Control: a civil servant who is no authorised official is outside čl. 61. -/
theorem no_collision_not_authorised (s : Servant) (h : s.authorisedOfficial = false) : ¬ Collide interior zds s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.1)

end BihLaw.Findings.Bih1482
