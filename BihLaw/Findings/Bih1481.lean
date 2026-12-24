import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1481: a managing civil servant of the SBK Ministry of Internal Affairs elected to a legislature or a municipal council: employment dormant (SBK Zakon o unutarnjim poslovima čl. 58 st. 2) vs resignation (FBiH Zakon o državnoj službi čl. 19 st. 1 tač. c, taken over by SBK 7/11)

Formalized in MH-1048.

SBK Zakon o unutarnjim poslovima (ZUP):
* čl. 58 st. 1: 'Ovlaštene službene osobe ne mogu biti zastupnici u saboru Bosne i Hercegovine, Federacije ili Kantona niti vijećnici
  općinskih vijeća.'
* čl. 58 st. 2: 'Ukoliko djelatnik bude izabran u jedno od tijela iz prethodne stavke, njegova prava i obveze iz radnih odnosa, dok
  obavlja tu dužnost, miruju.'
* čl. 55: 'Zakoni, drugi propisi i opći akti kojima su uređeni radni odnosi, plaće, zdravstveno i mirovinsko osiguranje za djelatnike u
  tijelima uprave Kantona, primjenjuju se i za djelatnike Ministarstva, ako zakonom nije drugačije propisano.'

FBiH Zakon o državnoj službi (ZDS), 'kao kantonalni zakon' by SBK 7/11 čl. 1, applied in the cantonal civil service bodies (čl. 2):
* čl. 19 st. 1 tač. c: 's izuzetkom rukovodećih državnih službenika, smatrat će se da je državni službenik na odsustvu iz državne službe
  od trenutka kada je potvrđena njegova kandidatura za javnu funkciju na koju se bira direktno ili indirektno, ili od trenutka kada je
  imenovan na položaj u bilo kojem zakonodavnom ili izvršnom organu na bilo kojem nivou vlasti … U tom slučaju, rukovodeći državni
  službenik podnosi ostavku na mjesto u državnoj službi;'. Tač. d: only the others may return.
* čl. 6 st. 1 tač. a: who is a managing civil servant (secretary, assistant to the head, …). Čl. 5 st. 6: not police officers.
* čl. 47: 'Na državnog službenika primjenjuje se Zakon o radu, ostali zakoni i kolektivni ugovori kojima se uređuju prava i obaveze iz
  radnih odnosa, osim ako ovim zakonom nije drugačije utvrđeno.'

Modelling choices.
* 'djelatnik' is anybody on the Ministry's staff. The law itself uses the word so: čl. 58 st. 3 'Ovlaštene službene osobe i drugi
  djelatnici Ministarstva', čl. 26 st. 1. St. 2 takes only the bodies from st. 1, not the persons. On the narrow reading (authorised
  officials alone) the conflict stays for a managing civil servant who is one (`conflict_authorised_only`; ZUP čl. 26 st. 2, 3).
* 'miruju' lets the elected person keep the employment, dormant, while in office: rights that lie dormant exist and revive. The FBiH
  Zakon o radu uses the word so (čl. 168 st. 1, 2: the rights 'miruju' and the worker may return). It is encoded as a permission, not a
  duty to stay: nobody has to keep an employment.
* The other view, that st. 2 only says what happens to an employment that lasts, and leaves a duty to resign untouched, would take the
  protection from the very persons st. 2 speaks of. It is not followed.
* The ZDS duty arises already when the candidacy is confirmed. Before the election ZUP is silent and nothing collides
  (`no_collision_candidate`); the collision is in the time in office, for one who did not resign before.
* Priority: both are laws of the canton. The ZDS is the later one. Each has a clause that puts itself first against the other's kind:
  ZUP čl. 55 lets the general staff laws in only where a law (here ZUP itself) does not provide otherwise; ZDS čl. 47 lets other laws on
  employment in only where the ZDS does not. The clauses point opposite ways, so neither prevails. ZDS čl. 76 st. 2 ('imaju se uskladiti')
  orders contrary regulations to be brought into line; it does not put them out of force. Without ZDS čl. 47 the pair is still unsettled
  (`unsettled_without_zds_clause`); without ZUP čl. 55 the later ZDS would prevail (`settled_without_zup_clause`), so the finding rests on
  that clause.
-/

namespace BihLaw.Findings.Bih1481

open BihLaw

/-- Categories of staff in a body of the canton's administration. -/
inductive Staff where
  /-- 'Rukovodeći državni službenici' (ZDS čl. 6 st. 1 tač. a). -/
  | managingCivilServant
  /-- 'Ostali državni službenici' (tač. b). -/
  | otherCivilServant
  /-- 'namještenik' -/
  | employee
  /-- 'pripadnici policije', outside the ZDS (čl. 5 st. 6). -/
  | policeOfficer
  deriving DecidableEq, Repr

/-- The public office in question. -/
inductive Office where
  /-- 'sabor Bosne i Hercegovine, Federacije ili Kantona' -/
  | legislature
  /-- 'općinsko vijeće' -/
  | municipalCouncil
  /-- Another elected office, such as the head of a municipality. -/
  | otherElected
  /-- An appointed position in an executive body. -/
  | executive
  deriving DecidableEq, Repr

/-- How far the person has come. -/
inductive Stage where
  | none
  | candidacyConfirmed
  /-- Elected or appointed, and in office. -/
  | inOffice
  deriving DecidableEq, Repr

/-- A member of staff of a cantonal civil service body, and a public office. -/
structure Case where
  /-- The body is the Ministry of Internal Affairs. -/
  inMinistry : Bool
  staff : Staff
  /-- 'ovlaštena službena osoba' (ZUP čl. 26) -/
  authorisedOfficial : Bool
  office : Office
  stage : Stage
  deriving DecidableEq, Repr

/-- What the person does. -/
structure Conduct where
  /-- Submits a resignation from the civil service. -/
  resigns : Bool
  /-- Keeps the employment, its rights and duties dormant while in office. -/
  keepsDormant : Bool
  deriving DecidableEq, Repr

def zupAct : String := "Zakon o unutarnjim poslovima Kantona Središnja Bosna"
def zdsAct : String := "Zakon o preuzimanju Zakona o državnoj službi u Federaciji Bosne i Hercegovine"

/-- ZUP čl. 58 st. 2 with st. 1 (quoted above).

Conditions encoded: staff of the Ministry; elected to a legislature or a municipal council and in that office. Allows: not resigning and
keeping the employment dormant. `overrides`: čl. 55. -/
def dormant : Norm Case Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := zupAct,
        gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article := "čl. 58 st. 2" }
    enacted := 19970314
    scope := fun c => c.inMinistry = true ∧ (c.office = .legislature ∨ c.office = .municipalCouncil) ∧ c.stage = .inOffice
    overrides := fun src => src.act = zdsAct
    deontic := .permission fun _ d => d.resigns = false ∧ d.keepsDormant = true }

/-- ZDS čl. 19 st. 1 tač. c, last sentence, with čl. 6 st. 1 tač. a and čl. 5 st. 6, as cantonal law (7/11 čl. 1, 2; quoted above).

Conditions encoded: a managing civil servant of a cantonal body, not a police officer; candidacy confirmed for an elected office, or the
person in a legislative or executive office (whoever is elected was a confirmed candidate). Compliant: resigning. `overrides`: čl. 47. -/
def resignation : Norm Case Conduct :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := zdsAct,
        gazette := "Službene novine Srednjobosanskog kantona 7/11", article := "čl. 1 (ZDS čl. 19 st. 1 tač. c)" }
    enacted := 20110702
    scope := fun c => c.staff = .managingCivilServant ∧
      ((c.office ≠ .executive ∧ c.stage = .candidacyConfirmed) ∨ c.stage = .inOffice)
    overrides := fun src => src.act = zupAct
    deontic := .duty fun _ d => d.resigns = true }

/-- Witness: an assistant minister in the Ministry, no authorised official, is elected a municipal councillor and takes the seat. -/
def witness : Case :=
  { inMinistry := true, staff := .managingCivilServant, authorisedOfficial := false, office := .municipalCouncil, stage := .inOffice }

/-- The assistant minister who is now a councillor may keep the employment dormant by ZUP čl. 58 st. 2 and must resign by ZDS čl. 19 st. 1
tač. c. Both fall on the same person: 'djelatnik' covers all staff, and an assistant to the head of the body is a managing civil servant.
Each law puts itself first (ZUP čl. 55, ZDS čl. 47), so no rule settles it. -/
theorem conflict : GenuineConflict dormant resignation :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩,
    ⟨false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- ZUP čl. 58 st. 2 on the narrow reading: 'djelatnik' means the authorised officials of st. 1 only. -/
def dormantAuthorised : Norm Case Conduct :=
  { dormant with scope := fun c => dormant.scope c ∧ c.authorisedOfficial = true }

/-- On that reading the conflict stays for a managing civil servant who is an authorised official. -/
theorem conflict_authorised_only : GenuineConflict dormantAuthorised resignation :=
  ⟨{ witness with authorisedOfficial := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inr rfl, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩,
      ⟨false, true⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- Control: other staff do not have to resign; for them the ZDS too gives leave and a return. -/
theorem no_collision_other_staff (c : Case) (h : c.staff ≠ .managingCivilServant) : ¬ Collide dormant resignation c :=
  fun ⟨_, hr, _⟩ => h hr.1.1

/-- Control: before the election ZUP says nothing, and only the duty to resign applies. -/
theorem no_collision_candidate (c : Case) (h : c.stage = .candidacyConfirmed) : ¬ Collide dormant resignation c :=
  fun ⟨hd, _, _⟩ => Stage.noConfusion (h.symm.trans hd.1.2.2)

/-- Were ZDS čl. 47 no priority clause, ZUP čl. 55 and the later date of the ZDS would still point opposite ways. -/
theorem unsettled_without_zds_clause :
    let r : Norm Case Conduct := { resignation with overrides := fun _ => False }
    ¬ Settled dormant r ∧ ¬ Settled r dormant :=
  ⟨fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩, fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)⟩

/-- A staff member the ZUP governs and the ZDS does not: the scopes cross, so ZUP čl. 58 is not the narrower norm. -/
def policeCouncillor : Case := { witness with staff := .policeOfficer }

/-- Were ZUP čl. 55 no priority clause, the ZDS would prevail as the later law: the finding rests on čl. 55. -/
theorem settled_without_zup_clause : Settled resignation { dormant with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Staff.noConfusion (hp.2.2.1 policeCouncillor ⟨rfl, Or.inr rfl, rfl⟩).1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih1481
