import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0318, cross-check (MH-592)

Second formalization, written without reading `BihLaw.Findings.Bih0318` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o srednjem obrazovanju i vaspitanju (Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23,
59/26):

* čl. 104 st. 1: "Poslove nastavnika može da obavlja lice koje, osim opštih uslova utvrđenih opštim propisom o
  radu, ispunjava i sljedeće posebne uslove: 1) … najmanje 240 ECTS bodova ili ekvivalent i stručno zvanje …,
  2) ima ljekarsko uvjerenje …, 3) ima položen stručni ispit za rad u nastavi, osim ako se javni konkurs raspisuje
  za prijem pripravnika."
* čl. 102 st. 4: "Rad u školi ne može obavljati lice koje je pravosnažnom presudom osuđivano ili ako je protiv
  njega pokrenut krivični postupak za krivična djela učinjena protiv službene dužnosti, protiv polnog integriteta,
  seksualnog zlostavljanja i iskorištavanja djeteta, falsifikovanje javne isprave, nedozvoljena proizvodnja i
  promet opojnih droga, omogućavanje uživanja opojnih droga, niti lice koje se vodi u Registru lica pravosnažno
  osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece."

*Reading.* Čl. 102 st. 4 is a closed list: pending proceedings bar a person only for the offences it names. It is
written as an exception to the permission of čl. 104 st. 1 (whoever meets the conditions may teach, unless barred).
The law gives the rulebook of čl. 108 st. 5 the procedure and the scoring, not further bars, and neither article
gives way to it.

**Criminal Code.** Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, …, 78/26), čl. 187
st. 2 (chapter XVI, "Krivična djela protiv braka i porodice"; heading "Zapuštanje i zlostavljanje djeteta"):
"Roditelj, usvojilac, staralac ili drugo lice koje zlostavlja dijete ili ga prinuđava na pretjeran rad … kazniće se
kaznom zatvora od šest mjeseci do pet godina." Abuse of a child by a parent is not an offence against official
duty, nor against sexual integrity (chapter XIV), nor sexual abuse or exploitation of a child (chapter XV), nor
forgery or a drug offence: it is outside the law's list.

**Bylaw.** Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем
(Službeni glasnik Republike Srpske 24/19; under Zakon čl. 108 st. 5). Čl. 1: hiring in public secondary schools;
čl. 2: teachers, professional associates, secretaries, accountants.

* čl. 5 st. 1: "Општи услови које кандидат треба да испуњава приликом пријављивања на јавни конкурс су: … 6)
  увјерење да против њега није покренут кривични поступак за дјела учињена против достојанства личности,
  морала, службене дужности, полног интегритета, злостављања дјетета, полног и другог насиља над дјететом или
  малољетним лицем."
* čl. 5 st. 1 tač. 4 (convictions) does not reach the witness, who has not been convicted.
* čl. 7 st. 3: incomplete applications are not considered and are rejected.

*Reading.* Tač. 6 makes it a general condition of applying that no criminal proceedings are pending for the listed
offences, among them "злостављања дјетета" and "другог насиља над дјететом". A candidate against whom proceedings
for abuse of a child under KZ čl. 187 st. 2 are pending cannot meet it, and is not admitted.

**Conduct.** Whether the public school admits the candidate to the selection as one who meets the conditions (and
so may hire the candidate as a teacher).
-/

namespace BihLaw.Findings.Bih0318CrossCheck

open BihLaw

/-- The offence for which criminal proceedings are pending (or a conviction stands). -/
inductive Offence where
  /-- against official duty (KZ chapter XXV) -/
  | officialDuty
  /-- against sexual integrity (KZ chapter XIV) -/
  | sexualIntegrity
  /-- sexual abuse and exploitation of a child (KZ chapter XV) -/
  | childSexualAbuse
  /-- forgery of a public document -/
  | forgery
  /-- unlawful production and trade of narcotics -/
  | drugTrade
  /-- enabling the use of narcotics -/
  | drugEnabling
  /-- abuse of a child by a parent or other person (KZ čl. 187 st. 2) -/
  | childAbuse
  /-- an offence against the dignity of the person or morality -/
  | dignityMorality
  /-- any other offence -/
  | other
  deriving Repr, DecidableEq

/-- The offences of Zakon čl. 102 st. 4. -/
def Offence.lawBars : Offence → Bool
  | .officialDuty | .sexualIntegrity | .childSexualAbuse | .forgery | .drugTrade | .drugEnabling => true
  | _ => false

/-- The offences of Pravilnik čl. 5 st. 1 tač. 6: "против достојанства личности, морала, службене дужности,
полног интегритета, злостављања дјетета, полног и другог насиља над дјететом или малољетним лицем". -/
def Offence.bylawBarsPending : Offence → Bool
  | .dignityMorality | .officialDuty | .sexualIntegrity | .childSexualAbuse | .childAbuse => true
  | _ => false

structure Situation where
  /-- a public secondary school in the RS (Pravilnik čl. 1) -/
  rsPublicSecondary : Bool
  /-- a public competition for a teacher's post (Zakon čl. 106 st. 1; Pravilnik čl. 2) -/
  teacherCompetition : Bool
  /-- the competition is for a trainee (pripravnik) -/
  traineeCompetition : Bool
  /-- meets the general conditions of the labour law (Zakon o radu čl. 26, čl. 31) -/
  labourLawConditions : Bool
  /-- citizen of Republika Srpska or BiH (Pravilnik čl. 5 st. 1 tač. 1) -/
  citizen : Bool
  /-- first cycle of four years, 240 ECTS or equivalent, professional title (čl. 104 st. 1 tač. 1) -/
  degree240 : Bool
  /-- medical certificate (čl. 104 st. 1 tač. 2) -/
  medicalCertificate : Bool
  /-- professional exam (čl. 104 st. 1 tač. 3) -/
  professionalExam : Bool
  /-- criminal proceedings pending against the candidate, for this offence -/
  pending : Option Offence
  /-- convicted by a final judgment, for this offence -/
  convicted : Option Offence
  /-- in the register of persons convicted of the sexual abuse and exploitation of children -/
  inRegister : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the school admits the candidate to the selection as meeting the conditions (and may hire) -/
  admitted : Bool
  deriving Repr, DecidableEq

def zsov (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем",
    gazette := "Službeni glasnik Republike Srpske 24/19", article }

/-- Whether an `Option Offence` is one of the offences a test lists. -/
def listed (o : Option Offence) (t : Offence → Bool) : Bool :=
  match o with
  | some x => t x
  | none => false

/-- Zakon čl. 102 st. 4: a final conviction or pending proceedings for the listed offences, or the register. -/
def criminalException : Exception Situation :=
  { source := zsov "čl. 102 st. 4",
    holds := fun s => listed s.convicted Offence.lawBars = true ∨ listed s.pending Offence.lawBars = true ∨
      s.inRegister = true }

/-- Zakon čl. 104 st. 1 (with the general labour law it refers to). Conditions: a teacher's post in an RS
secondary school; the general conditions of the labour law; the degree, the medical certificate, and the
professional exam unless the competition is for a trainee. Exception: čl. 102 st. 4. Permission: the person may do
a teacher's work, so the school may admit and hire. -/
def lawPermission : Norm Situation Conduct :=
  { source := zsov "čl. 104 st. 1",
    scope := fun s =>
      s.rsPublicSecondary = true ∧ s.teacherCompetition = true ∧ s.labourLawConditions = true ∧
      s.degree240 = true ∧ s.medicalCertificate = true ∧
      (s.professionalExam = true ∨ s.traineeCompetition = true),
    exceptions := [criminalException],
    deontic := .permission fun _ c => c.admitted = true }

/-- Pravilnik čl. 5 st. 1 tač. 6 (with čl. 1, čl. 2 and čl. 7 st. 3): "увјерење да против њега није покренут
кривични поступак за дјела учињена против достојанства личности, морала, службене дужности, полног интегритета,
злостављања дјетета, полног и другог насиља над дјететом или малољетним лицем." Conditions: a public competition
of an RS public secondary school for a teacher's post; proceedings pending against the candidate for a listed
offence. Duty: the candidate is not admitted. -/
def bylawPending : Norm Situation Conduct :=
  { source := pravilnik "čl. 5 st. 1 tač. 6",
    scope := fun s =>
      s.rsPublicSecondary = true ∧ s.teacherCompetition = true ∧
      listed s.pending Offence.bylawBarsPending = true,
    deontic := .duty fun _ c => c.admitted = false }

/-- A citizen of Republika Srpska who meets the labour law's general conditions and every special condition of
čl. 104 st. 1, never convicted and not in the register, against whom criminal proceedings for abuse of a child
under KZ RS čl. 187 st. 2 are pending, applying to an RS public secondary school's competition for an
experienced teacher. -/
def witness : Situation :=
  { rsPublicSecondary := true, teacherCompetition := true, traineeCompetition := false,
    labourLawConditions := true, citizen := true, degree240 := true, medicalCertificate := true,
    professionalExam := true, pending := some .childAbuse, convicted := none, inRegister := false }

theorem law_applies : lawPermission.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  simp only [lawPermission, List.mem_singleton] at he
  subst he
  simp [criminalException, witness, listed, Offence.lawBars]

theorem bylaw_applies : bylawPending.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩

/-- Admitting the candidate is allowed by the law and forbidden by the rulebook. -/
theorem clash : Deontic.Clash lawPermission.deontic bylawPending.deontic witness :=
  ⟨⟨true⟩, rfl, by decide⟩

/-- A law and a bylaw of the RS, neither yielding: no reconciling rule. -/
theorem unsettled : ¬ Settled lawPermission bylawPending ∧ ¬ Settled bylawPending lawPermission :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a candidate for a teacher's post against whom criminal proceedings for abuse of a child (KZ RS
čl. 187 st. 2, an offence against marriage and family) are pending, who meets every other condition. The law bars
pending proceedings only for the offences of čl. 102 st. 4, which do not include this one, so it lets the
candidate do a teacher's work (čl. 104 st. 1); the rulebook makes the absence of pending proceedings for
"злостављања дјетета" a general condition of applying (čl. 5 st. 1 tač. 6). Admitting the candidate breaks the
rulebook; refusing denies what the law allows. A law and its bylaw, neither yielding: genuine. -/
theorem conflict : GenuineConflict lawPermission bylawPending :=
  ⟨witness, ⟨law_applies, bylaw_applies, clash⟩, unsettled⟩

/-- Control: pending proceedings for an offence against sexual integrity are barred by both, so the law's
permission does not reach the candidate and there is no collision. -/
theorem no_collision_sexual_integrity :
    ¬ Collide lawPermission bylawPending { witness with pending := some .sexualIntegrity } := by
  intro ⟨ha, _, _⟩
  exact ha.2 criminalException (List.mem_singleton.mpr rfl) (Or.inr (Or.inl rfl))

/-- Control: with no proceedings pending the rulebook's condition is met. -/
theorem no_collision_no_proceedings :
    ¬ Collide lawPermission bylawPending { witness with pending := none } := by
  intro ⟨_, hb, _⟩
  exact absurd hb.1.2.2 (by decide)

end BihLaw.Findings.Bih0318CrossCheck
