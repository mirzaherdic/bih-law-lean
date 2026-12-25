import BihLaw.Defeasible

/-!
# BIH-1481, cross-check (MH-1363)

Second formalization, written from the claim and the corpus text only.

A managing civil servant of the Ministry of Internal Affairs of Srednjobosanski kanton is elected to a
legislature or a municipal council. The canton's interior law keeps the employment, dormant while the
office lasts; the civil service law, taken over as cantonal law, has the managing civil servant resign.
-/

namespace BihLaw.Findings.Bih1481CrossCheck

/-- The posts the two laws tell apart (Zakon o državnoj službi čl. 6 st. 1 tač. a and b, čl. 66). -/
inductive Post where
  /-- čl. 6 st. 1 tač. a: 'Rukovodeći državni službenici' (secretary, assistant head, chief inspector, …). -/
  | managingCivilServant
  /-- čl. 6 st. 1 tač. b: 'Ostali državni službenici'. -/
  | otherCivilServant
  /-- Not a civil servant (a 'namještenik', čl. 66). -/
  | notCivilServant
  deriving DecidableEq

/-- The office the person won or was appointed to. -/
inductive Office where
  | parliamentBiH
  | parliamentFederation
  | assemblyCanton
  | municipalCouncil
  /-- Any other elected public office, or a position in an executive body. -/
  | other
  deriving DecidableEq

/-- The bodies of čl. 58 st. 1 of the interior law: 'saboru Bosne i Hercegovine, Federacije ili Kantona',
'općinskih vijeća'. -/
def Office.inArt58 : Office → Prop
  | .other => False
  | _ => True

/-- How the person stands to the office. -/
inductive Stage where
  /-- 'potvrđena njegova kandidatura za javnu funkciju na koju se bira': confirmed, not (yet) elected. -/
  | candidacyConfirmed
  /-- Elected after a confirmed candidacy, and performing the office. -/
  | electedAndServing
  /-- 'imenovan na položaj u bilo kojem zakonodavnom ili izvršnom organu'. -/
  | appointed
  deriving DecidableEq

structure Situation where
  /-- 'djelatnik' of the canton's Ministry of Internal Affairs, whose employment has not ended. -/
  ministryEmployee : Bool
  /-- In a cantonal or municipal civil service body of the canton (SBK 7/11 čl. 2); the Ministry is one. -/
  cantonalOrMunicipalBody : Bool
  post : Post
  /-- 'pripadnici policije' (Zakon o državnoj službi čl. 5 st. 6). -/
  policeMember : Bool
  office : Office
  stage : Stage

/-- What becomes of the post when the person takes the office. -/
inductive Conduct where
  /-- The person keeps the employment; its rights and obligations rest until the office ends. -/
  | keepsDormantEmployment
  /-- The person resigns the post in the civil service. -/
  | resigns
  /-- The person goes on working in the post beside the office. -/
  | keepsWorking
  deriving DecidableEq

def interiorLaw : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna"
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05"
    article := "čl. 58 st. 2" }

/-- The federal law as law of the canton: SBK 7/11 čl. 1 'Preuzima se u Srednjobosanskom kantonu, kao
kantonalni zakon, Zakon o državnoj službi u Federaciji Bosne i Hercegovine'. The issues it names end before
4/12, which changed none of čl. 5, 19 and 47. -/
def civilServiceLaw : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o državnoj službi u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 29/03, 23/04, 39/04, 54/04, 67/05, 8/06 (preuzet: Službene novine Srednjobosanskog kantona 7/11)"
    article := "čl. 19 st. 1 tač. c" }

/-- Interior law čl. 58 st. 2: 'Ukoliko djelatnik bude izabran u jedno od tijela iz prethodne stavke, njegova
prava i obveze iz radnih odnosa, dok obavlja tu dužnost, miruju.'

'Djelatnik' is every employee: st. 3 speaks of 'Ovlaštene službene osobe i drugi djelatnici Ministarstva'.
Rights that rest are not lost, so the employee may keep the employment through the office. It is a
permission: nothing in it forbids resigning.

Exception: for police officials the later Zakon o policijskim službenicima 12/06 čl. 137 st. (1) ended the
provisions on questions it regulates.

Priority: čl. 55 of the same law, 'Zakoni, drugi propisi i opći akti kojima su uređeni radni odnosi … za
djelatnike u tijelima uprave Kantona, primjenjuju se i za djelatnike Ministarstva, ako zakonom nije
drugačije propisano.' The general employment rules of the administration, of which the civil service law is
one, reach the Ministry's employees only where no law provides otherwise; čl. 58 st. 2 does. In force from
14. 3. 1997 (čl. 81). -/
def dormancy : Norm Situation Conduct :=
  { source := interiorLaw
    enacted := 19970314
    scope := fun s => s.ministryEmployee = true ∧ s.office.inArt58 ∧ s.stage = .electedAndServing
    exceptions :=
      [{ source :=
          { jurisdiction := .canton "Srednjobosanski", rank := .law
            act := "Zakon o policijskim službenicima Kantona Središnja Bosna"
            gazette := "Službene novine Kantona Središnja Bosna 12/06"
            article := "čl. 137 st. 1" }
         holds := fun s => s.policeMember = true }]
    overrides := fun src => src.act = civilServiceLaw.act
    deontic := .permission fun _ c => c = .keepsDormantEmployment }

/-- Civil service law čl. 19 st. 1 tač. c: 's izuzetkom rukovodećih državnih službenika, smatrat će se da je
državni službenik na odsustvu iz državne službe od trenutka kada je potvrđena njegova kandidatura za javnu
funkciju na koju se bira direktno ili indirektno, ili od trenutka kada je imenovan na položaj u bilo kojem
zakonodavnom ili izvršnom organu na bilo kojem nivou vlasti u Federaciji i u Bosni i Hercegovini. U tom
slučaju, rukovodeći državni službenik podnosi ostavku na mjesto u državnoj službi'.

The duty arises when the candidacy is confirmed and stands while the person, still in the post, is elected
and serves. SBK 7/11 čl. 2: 'primjenjivat će se u kantonalnim i općinskim organima državne službe'.
Čl. 5 st. 1 to 3 (members of parliaments, assemblies and councils 'nisu državni službenici') speaks of the
office of member, not of the post held before: read otherwise, tač. c and d would have no case for a person
in a legislative body.

Exception: čl. 5 st. 6, 'Ovaj zakon se ne primjenjuje na … pripadnike policije'.

Priority: čl. 47, 'Na državnog službenika primjenjuje se Zakon o radu, ostali zakoni i kolektivni ugovori
kojima se uređuju prava i obaveze iz radnih odnosa, osim ako ovim zakonom nije drugačije utvrđeno.' In
force in the canton from 2. 7. 2011 (SBK 7/11 čl. 3). -/
def resignation : Norm Situation Conduct :=
  { source := civilServiceLaw
    enacted := 20110702
    scope := fun s => s.cantonalOrMunicipalBody = true ∧ s.post = .managingCivilServant ∧
      (s.stage = .candidacyConfirmed ∨ s.stage = .electedAndServing ∨ s.stage = .appointed)
    exceptions :=
      [{ source := { civilServiceLaw with article := "čl. 5 st. 6" }
         holds := fun s => s.policeMember = true }]
    overrides := fun src => src.act = interiorLaw.act
    deontic := .duty fun _ c => c = .resigns }

/-- The secretary of the Ministry, no police official, elected to the canton's assembly and serving. -/
def witness : Situation :=
  { ministryEmployee := true, cantonalOrMunicipalBody := true, post := .managingCivilServant
    policeMember := false, office := .assemblyCanton, stage := .electedAndServing }

theorem collide : Collide dormancy resignation witness := by
  refine ⟨⟨⟨rfl, trivial, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, Or.inr (Or.inl rfl)⟩, ?_⟩, .keepsDormantEmployment, rfl, ?_⟩
  · intro e he
    simp [dormancy] at he
    subst he
    simp [witness]
  · intro e he
    simp [resignation] at he
    subst he
    simp [witness]
  · intro h
    cases h

/-- The interior law's own clause (čl. 55) points to the dormancy rule. -/
theorem express_dormancy : PrevailsBy .express dormancy resignation :=
  Or.inr ⟨rfl, rfl, rfl⟩

/-- The civil service law is the later cantonal law. -/
theorem posterior_resignation : PrevailsBy .posterior resignation dormancy := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [resignation, dormancy, civilServiceLaw, interiorLaw]

/-- The witness: the secretary of the canton's Ministry of Internal Affairs, a managing civil servant and no
police official, is elected to the cantonal assembly and serves. As an employee of the Ministry elected to a
body of čl. 58 st. 1 the secretary may keep the employment, dormant during the office; as a managing civil
servant the secretary must resign it. The later law and čl. 55 of the earlier one point opposite ways, so
neither norm is settled over the other. -/
theorem conflict : GenuineConflict dormancy resignation :=
  ⟨witness, collide, fun h => h.2 .posterior posterior_resignation,
    fun h => h.2 .express express_dormancy⟩

/-- Neither norm's conditions contain the other's, so *lex specialis* decides nothing: a managing civil
servant of another ministry falls only under the resignation rule, a 'namještenik' of this Ministry only
under the dormancy rule. -/
theorem specialis_silent :
    ¬ MoreSpecific dormancy resignation ∧ ¬ MoreSpecific resignation dormancy := by
  constructor
  · refine not_moreSpecific_of (t := { witness with post := .notCivilServant }) ⟨rfl, trivial, rfl⟩ ?_
    intro h
    cases h.2.1
  · refine not_moreSpecific_of (t := { witness with ministryEmployee := false })
      ⟨rfl, rfl, Or.inr (Or.inl rfl)⟩ ?_
    intro h
    cases h.1

/-- What the result rests on: without čl. 55 of the interior law the later civil service law would settle
the pair (*lex posterior*). -/
theorem settled_without_art55 :
    Settled resignation { dormancy with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, posterior_resignation⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact specialis_silent.1 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · cases h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1481CrossCheck
