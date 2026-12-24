import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1487: who suspends a civil servant in the Police Administration of the SBK Ministry of Internal Affairs: the police commissioner (SBK Zakon o unutarnjim poslovima čl. 70 st. 2) vs the head of the civil service body (FBiH Zakon o državnoj službi čl. 21 st. 1, 59 st. 1, taken over by SBK 7/11)

Formalized in MH-1047.

SBK Zakon o unutarnjim poslovima ('ZUP'):
* čl. 70 st. 1: an employee is removed for a time when criminal or disciplinary proceedings are started against him, if 'može osnovano
  zaključiti da bi bilo štetno po interes službe' that he stays. St. 2 (17/02): 'Odluku o privremenoj suspenziji u skladu sa stavkom 1.
  ovoga članka donosi policijski komesar za službenike u njegovoj mjerodavnosti, a za druge zaposlenike, ministar ili osoba koju on ovlasti.'
* čl. 17 st. 1: 'Ministarstvom upravlja ministar.' St. 3 tač. 9: he decides on the staff's rights and duties 'osim onih djelatnika koji su
  odgovorni policijskom komesaru'.

Zakon o državnoj službi ('ZDS'):
* čl. 21 st. 1: 'O pravima i dužnostima državnih službenika iz radnoga odnosa … odlučuje rukovodilac organa držane službe, osim kada je
  ovim zakonom i podzakonskim propisima utvrđeno da odlučuje drugi organ (Agencija i Odbor za žalbe).'
* čl. 59 st. 1: where criminal proceedings for an offence in office are started 'rukovodilac organa državne službe dužan je državnog
  službenika odmah suspendirati'.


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

**Who is 'rukovodilac organa državne službe'?** The ZDS calls the bodies of state administration 'organ državne službe' (čl. 1 st. 1) and
does not define the head. In BIH-1262 (ŽZH) the pair fell, because there the Police Administration is an administration 'u sastavu
Ministarstva', and the canton's law on the organisation of administration makes such an administration a body whose head decides on its
staff. For SBK the texts say something else:
* ZUP čl. 3 st. 1: the canton's affairs are performed by the 'ustrojstvene jedinice u Ministarstvu, što uključuje Kabinet ministra, Upravu
  policije i Upravu za administraciju i potporu'. The law calls the Police Administration an organisational unit, beside the minister's
  cabinet, and not a body;
* FBiH Zakon o organizaciji organa uprave (35/05): cantonal administrations are bodies (čl. 47 st. 1), founded by the canton's law on the
  organisation of its administration (čl. 46); the director of one within a ministry exercises the powers of a head independently
  (čl. 60 st. 4), the minister heads the ministry and decides on its civil servants (čl. 56).
So the Police Administration is read as a unit of the Ministry, whose head is the minister (`Reading.unit`). SBK's own law on the
organisation of its administration (15/12, 11/19; read in MH-1365) does not found it as an administration within the Ministry (čl. 5, 9, 13);
had it done so, the commissioner would be the head and the pair would fall as in BIH-1262 (`compatible_if_body`). Its correction 17/12
was not found. The finding rests on this reading.

**'Službenici u njegovoj mjerodavnosti'** are not police officers only: čl. 62 st. 1 uses 'službenika Ministarstva' for all the staff and
splits them the same way ('za službenike u njegovoj mjerodavnosti, a za druge službenike, ministar'), and čl. 19b st. 3 (IV.) speaks of
'zaposlenike … u Upravi policije'.

Modelling choices.
* Situation type: a suspension of a civil servant of the Ministry who is not a police officer. Conduct: who issues the decision; each law
  names one, so a decision signed by both is not modelled as a third way.
* Čl. 19b st. 3 (III.) (ending employment 'u skladu sa Zakonom') raises the same question for dismissals (ZDS čl. 52 st. 1); the theorem is
  about suspension, where the text is express.
-/

namespace BihLaw.Findings.Bih1487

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

/-- The suspension of a civil servant of the Ministry, not a police officer. -/
structure Suspension where
  /-- The post is in the Police Administration, under the police commissioner. -/
  inPoliceAdministration : Bool
  /-- Criminal proceedings for an offence committed in office are started (ZDS čl. 59 st. 1 tač. a). -/
  criminalInOffice : Bool
  /-- Other criminal proceedings, or disciplinary proceedings, are started. -/
  otherProceedings : Bool
  /-- The ZDS or its bylaws give the decision to another body (the Agency, the Appeals Board). -/
  givenToOtherBody : Bool
  deriving DecidableEq, Repr

/-- Who issues the decision. -/
inductive Signer where
  | minister
  | commissioner
  deriving DecidableEq, Repr

/-- What the Police Administration is for the ZDS. -/
inductive Reading where
  /-- An organisational unit of the Ministry (ZUP čl. 3 st. 1). -/
  | unit
  /-- A body of its own, within the Ministry (as in ŽZH, BIH-1262). -/
  | body
  deriving DecidableEq, Repr

/-- The head of the body in which the civil servant serves (ZUP čl. 17 st. 1: the minister; čl. 19a, 19b: the commissioner). -/
def headOf : Reading → Suspension → Signer
  | .unit, _ => .minister
  | .body, s => if s.inPoliceAdministration then .commissioner else .minister

/-- ZUP čl. 70 st. 1: staying would be 'štetno po interes službe'. -/
def harmful : OpenTerm Suspension :=
  { term := "može osnovano zaključiti da bi bilo štetno po interes službe", source := zupSource "čl. 70 st. 1"
    decidedBy := "the police commissioner or the minister who decides on the suspension, under court review"
    why := "the law names the circumstances to weigh, not when they make the employee's staying harmful" }

/-- ZUP čl. 70 st. 2 with st. 1 (quoted above). Conditions encoded: staff under the commissioner; criminal or disciplinary proceedings
started; staying would harm the interest of the service (open term). Compliant: the commissioner issues the decision. Overrides the
ZDS by čl. 55. -/
def interior : Norm Suspension Signer :=
  { source := zupSource "čl. 70 st. 2"
    enacted := 20021206
    scope := fun s => s.inPoliceAdministration = true ∧ (s.criminalInOffice = true ∨ s.otherProceedings = true) ∧ harmful.Holds s
    overrides := fun src => src.act = zdsAct
    deontic := .duty fun _ x => x = .commissioner }

/-- ZDS čl. 21 st. 1, applied by čl. 59 st. 1 (quoted above). Conditions encoded: a decision on a civil servant's rights and duties from
employment (the situation type). Exception: a decision the ZDS or its bylaws give to another body. Compliant: the head of the body
issues it. Overrides other employment laws by čl. 47. -/
def zdsRead (r : Reading) : Norm Suspension Signer :=
  { source := zdsSource "čl. 21 st. 1"
    enacted := 20110702
    scope := fun _ => True
    exceptions := [{ source := zdsSource "čl. 21 st. 1", holds := fun s => s.givenToOtherBody = true }]
    overrides := fun src => src.act = interiorAct
    deontic := .duty fun s x => x = headOf r s }

/-- The reading taken: the Police Administration is a unit of the Ministry. -/
def zds : Norm Suspension Signer := zdsRead .unit

/-- A civil servant in the Police Administration, against whom criminal proceedings for an offence in office are started. -/
def witness : Suspension :=
  { inPoliceAdministration := true, criminalInOffice := true, otherProceedings := false, givenToOtherBody := false }

/-- A civil servant in another unit of the Ministry: under the ZDS only. -/
def elsewhere : Suspension := { witness with inPoliceAdministration := false }

/-- The two clauses alone (ZUP čl. 55, ZDS čl. 47) leave the pair unsettled: each law puts itself first. -/
theorem unsettled_by_clauses : ¬ Settled interior zds ∧ ¬ Settled zds interior :=
  ⟨fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- Without the clauses the pair is unsettled too: *specialis* points to the interior law, *posterior* to the ZDS. No choice of
clause changes this. -/
theorem unsettled_by_rules : ¬ Settled interior zds ∧ ¬ Settled zds interior :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ _ => True.intro, elsewhere, True.intro, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The witness must be suspended at once (ZDS čl. 59 st. 1 tač. a), and his staying would harm the service. The interior law has the
commissioner decide, the ZDS the head of the Ministry, the minister. Genuine, if the harm is so determined. -/
theorem conflict (h : Determined [harmful] witness) : GenuineConflict interior zds :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, h _ (List.mem_singleton.2 rfl)⟩,
      ⟨True.intro, by simp [zds, zdsRead, witness]⟩,
      fun _ ⟨h1, h2⟩ => Signer.noConfusion (h1.symm.trans h2)⟩,
    unsettled_by_rules⟩

/-- Control: were the Police Administration a body of its own, both laws would name the commissioner. -/
theorem compatible_if_body (s : Suspension) : ¬ Collide interior (zdsRead .body) s := by
  intro ⟨h, _, hc⟩
  exact hc .commissioner ⟨rfl, by simp [headOf, h.1.1]⟩

end BihLaw.Findings.Bih1487
