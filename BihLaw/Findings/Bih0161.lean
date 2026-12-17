import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0161: a late report to the chosen doctor after a control examination deemed intentional prevention of recovery, so wage compensation is suspended (Pravilnik čl. 14 st. 1–2 with ZZO čl. 61 st. 1) vs compensation due while incapacity lasts unless a ground of the law's closed list holds (ZZO čl. 43 st. 1, čl. 45 st. 1)

Zakon o zdravstvenom osiguranju (FBiH; Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22;
not an official consolidated text, the corpus's consolidation; čl. 42, 43, 45, 61 are 1997 texts the amending
acts left unchanged) and the Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja
(Službene novine Federacije BiH 31/02, 20/19; čl. 14 the 31/02 text), adopted by the federal minister of health
under ZZO čl. 35 st. 4 and čl. 122 (its preamble). Formalized in MH-443.

The law. 'Naknada plaće u slučajevima iz člana 42. ovog zakona pripada osiguraniku od prvog dana privremene
spriječenosti za rad i dok ta spriječenost traje' (čl. 43 st. 1). 'Osiguranik nema pravo na naknadu plaće ako:
- svjesno prouzrokuje privremenu nesposobnost za rad, - namjerno sprječava ozdravljenje, odnosno osposobljavanje,
- prima plaću ili obavlja drugu djelatnost, - se bez opravdanog razloga ne odazove na poziv za ljekarski pregled
izabranog doktora medicine primarne zdravstvene zaštite, - izabrani doktor medicine primarne zdravstvene zaštite,
odnosno kontrolor kantonalnog zavoda osiguranja utvrde da se ne pridržava uputa za liječenje, odnosno bez dozvole
izabranog doktora medicine otputuje iz mjesta prebivališta, - se u roku od tri dana nakon početka bolesti ne javi
izabranom dokroru medicine primarne zdravstvene zaštite da je obolio' (čl. 45 st. 1). 'Kad se utvrdi da postoje
činjenice iz člana 45. stav 1. ovog zakona, kantonalni zavod osiguranja odnosno pravno ili fizičko lice koje vrši
isplatu naknade plaće na teret svojih sredstava, obustavlja isplatu te naknade' (čl. 61 st. 1).

The rulebook. 'Osigurano lice je dužno da se javlja u zakazano vrijeme radi pregleda, kontrolnih pregleda odnosno
liječenja u smislu odredaba ovog pravilnika i da se najkasnije u roku od 48 časova po obavljenom kontrolnom
pregledu odnosno liječenju ili u zakazanom terminu javi izabranom doktoru medicine' (čl. 14 st. 1).
'Nepridržavanje obaveza iz stava 1. ovog člana, bez opravdanog razloga, smatra se namjernim spriječavanjem
ozdravljenja odnosno osposobljavanja, u smislu člana 45. stav 1. alineja druga Zakona o zdravstvenom osiguranju'
(st. 2).

Modelling choices.
* Situation: an insured person entitled to wage compensation in a case of čl. 42 st. 1, for a day for which pay
  would be due (st. 2), while the incapacity lasts (čl. 43 st. 2); the facts of each ground of čl. 45 st. 1; whether
  the person breached a duty of rulebook čl. 14 st. 1; whether the payer established it (čl. 61 st. 1–2).
* Conduct: the payer pays the compensation, or suspends it.
* 'namjerno' in čl. 45 st. 1 alineja 2 is the person's intent, a fact to be proved in the procedure like the other
  grounds ('svjesno', 'prima plaću'), not a standard a body fills in: it is a `Bool`. 'bez opravdanog razloga'
  (rulebook čl. 14 st. 2, ZZO čl. 45 st. 1 alineja 4) is an evaluation the payer, under review, makes: an
  `OpenTerm`. The rulebook's deeming needs it; the law's alineja 4 needs a call of the chosen doctor first, so in a
  case with no call it never matters.
* The law norm is čl. 43 st. 1 (with čl. 42 st. 1–2 and čl. 43 st. 2); each ground of čl. 45 st. 1 is an
  `Exception`. The rulebook norm is čl. 14 st. 2 with st. 1, carried to its consequence by ZZO čl. 61 st. 1: its
  rank is the rulebook's, since only the deeming brings the case under čl. 61.
* No priority clause: the law leaves to the rulebook only the manner of exercising rights (čl. 35 st. 4), and
  neither text yields to the other.
-/

namespace BihLaw.Findings.Bih0161

/-- A day of temporary incapacity of an insured person, and the facts the two acts test. -/
structure Case where
  /-- An insured person of ZZO čl. 19 tač. 1–7, 16 or 17, temporarily incapacitated in a case of čl. 42 st. 1. -/
  entitledCase : Bool
  /-- A day for which pay or wage compensation would be due under the labour rules (čl. 42 st. 2). -/
  payDay : Bool
  /-- The incapacity still lasts (čl. 43 st. 2: no finding that work capacity is restored, no invalidity). -/
  incapacityLasts : Bool
  /-- čl. 45 st. 1 alineja 1: the person consciously caused the incapacity. -/
  causedConsciously : Bool
  /-- čl. 45 st. 1 alineja 2: the person intends to prevent recovery or rehabilitation. -/
  intendsToPreventRecovery : Bool
  /-- čl. 45 st. 1 alineja 3: the person receives pay or carries on another activity. -/
  paidOrWorking : Bool
  /-- čl. 45 st. 1 alineja 4: the chosen doctor called the person to an examination … -/
  calledByDoctor : Bool
  /-- … and the person did not respond to the call. -/
  ignoredCall : Bool
  /-- čl. 45 st. 1 alineja 5: the chosen doctor or the institute's controller found that the person does not follow
  the treatment instructions, or travelled without the doctor's permission. -/
  foundNotFollowing : Bool
  /-- čl. 45 st. 1 alineja 6: the person did not report the illness to the chosen doctor within three days. -/
  lateIllnessReport : Bool
  /-- Rulebook čl. 14 st. 1: the person did not come at the scheduled time, or did not report to the chosen doctor
  within 48 hours after a control examination or treatment. -/
  breachedReportDuty : Bool
  /-- The payer established that breach (ZZO čl. 61 st. 1–2: 'Kad se utvrdi', the controller's act on the chosen
  doctor's opinion). -/
  breachEstablished : Bool
  deriving Repr

/-- What the payer does with the wage compensation. -/
inductive Payment where
  | pay
  | suspend
  deriving Repr, DecidableEq

def zzoSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o načinu ostvarivanja prava iz obaveznog zdravstvenog osiguranja",
    gazette := "Službene novine Federacije BiH 31/02, 20/19", article }

/-- Rulebook čl. 14 st. 2: 'bez opravdanog razloga'. -/
def noJustifiedReason : OpenTerm Case :=
  { term := "bez opravdanog razloga"
    source := rulebookSource "čl. 14 st. 2"
    decidedBy := "the payer of the wage compensation (the cantonal institute's or the employer's controller, ZZO čl. 61 st. 2), under the review of čl. 61 st. 4"
    why := "the rulebook gives no criteria for a justified reason" }

/-- ZZO čl. 45 st. 1 alineja 4: 'bez opravdanog razloga'. -/
def noJustifiedReasonForCall : OpenTerm Case :=
  { term := "bez opravdanog razloga"
    source := zzoSource "čl. 45 st. 1 alineja 4"
    decidedBy := "the payer of the wage compensation, under the review of čl. 61 st. 4"
    why := "the law gives no criteria for a justified reason" }

/-- čl. 45 st. 1 alineja 1: "svjesno prouzrokuje privremenu nesposobnost za rad". -/
def ground1 : Exception Case :=
  { source := zzoSource "čl. 45 st. 1 alineja 1", holds := fun c => c.causedConsciously = true }

/-- čl. 45 st. 1 alineja 2: "namjerno sprječava ozdravljenje, odnosno osposobljavanje". -/
def ground2 : Exception Case :=
  { source := zzoSource "čl. 45 st. 1 alineja 2", holds := fun c => c.intendsToPreventRecovery = true }

/-- čl. 45 st. 1 alineja 3: "prima plaću ili obavlja drugu djelatnost". -/
def ground3 : Exception Case :=
  { source := zzoSource "čl. 45 st. 1 alineja 3", holds := fun c => c.paidOrWorking = true }

/-- čl. 45 st. 1 alineja 4: "se bez opravdanog razloga ne odazove na poziv za ljekarski pregled izabranog doktora
medicine primarne zdravstvene zaštite". -/
def ground4 : Exception Case :=
  { source := zzoSource "čl. 45 st. 1 alineja 4"
    holds := fun c => c.calledByDoctor = true ∧ c.ignoredCall = true ∧ noJustifiedReasonForCall.Holds c }

/-- čl. 45 st. 1 alineja 5: "izabrani doktor medicine primarne zdravstvene zaštite, odnosno kontrolor kantonalnog
zavoda osiguranja utvrde da se ne pridržava uputa za liječenje, odnosno bez dozvole izabranog doktora medicine
otputuje iz mjesta prebivališta". -/
def ground5 : Exception Case :=
  { source := zzoSource "čl. 45 st. 1 alineja 5", holds := fun c => c.foundNotFollowing = true }

/-- čl. 45 st. 1 alineja 6: "se u roku od tri dana nakon početka bolesti ne javi izabranom dokroru medicine primarne
zdravstvene zaštite da je obolio". -/
def ground6 : Exception Case :=
  { source := zzoSource "čl. 45 st. 1 alineja 6", holds := fun c => c.lateIllnessReport = true }

/-- ZZO čl. 43 st. 1: "Naknada plaće u slučajevima iz člana 42. ovog zakona pripada osiguraniku od prvog dana
privremene spriječenosti za rad i dok ta spriječenost traje.", with čl. 42 st. 1 (the insured persons and cases),
st. 2 ("Naknada plaće pripada osiguraniku samo za dane za koje bi mu pripadala plata ili naknada plaće u smislu
propisa o radnim odnosima.") and čl. 43 st. 2 (how long the incapacity lasts).

Conditions encoded: a case of čl. 42 st. 1, a day of st. 2, the incapacity lasting. Exceptions: the six grounds of
čl. 45 st. 1 ("Osiguranik nema pravo na naknadu plaće ako: …"). Compliant: the payer pays. -/
def lawPays : Norm Case Payment :=
  { source := zzoSource "čl. 43 st. 1, čl. 42"
    scope := fun c => c.entitledCase = true ∧ c.payDay = true ∧ c.incapacityLasts = true
    exceptions := [ground1, ground2, ground3, ground4, ground5, ground6]
    deontic := .duty fun _ p => p = .pay }

/-- Rulebook čl. 14 st. 2: "Nepridržavanje obaveza iz stava 1. ovog člana, bez opravdanog razloga, smatra se
namjernim spriječavanjem ozdravljenja odnosno osposobljavanja, u smislu člana 45. stav 1. alineja druga Zakona o
zdravstvenom osiguranju.", with st. 1 (the duty to come at the scheduled time and to report to the chosen doctor
within 48 hours after a control examination) and ZZO čl. 61 st. 1 ("Kad se utvrdi da postoje činjenice iz člana 45.
stav 1. ovog zakona, … obustavlja isplatu te naknade.").

Conditions encoded: a person receiving wage compensation (a case of čl. 42 st. 1 while the incapacity lasts) breached
a duty of čl. 14 st. 1 without a justified reason, and the payer established it. Compliant: the payer suspends. -/
def rulebookSuspends : Norm Case Payment :=
  { source := rulebookSource "čl. 14 st. 2, st. 1"
    scope := fun c => c.entitledCase = true ∧ c.incapacityLasts = true ∧ c.breachedReportDuty = true ∧
      noJustifiedReason.Holds c ∧ c.breachEstablished = true
    deontic := .duty fun _ p => p = .suspend }

/-- Witness: an employee on sick leave with wage compensation attends a specialist control examination and, through
forgetfulness, with no reason the payer accepts but with no intent to delay recovery, reports to the chosen doctor
on the fourth day instead of within 48 hours. The chosen doctor did not call the employee, and neither the doctor nor
the controller has found a breach of the treatment instructions. The employer's controller establishes the late
report. -/
def witness : Case :=
  { entitledCase := true, payDay := true, incapacityLasts := true, causedConsciously := false,
    intendsToPreventRecovery := false, paidOrWorking := false, calledByDoctor := false, ignoredCall := false,
    foundNotFollowing := false, lateIllnessReport := false, breachedReportDuty := true, breachEstablished := true }

/-- None of the law's grounds holds in the witness, so the law's duty to pay governs it. -/
theorem lawPays_applies : lawPays.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [lawPays, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [ground1, ground2, ground3, ground4, ground5, ground6, witness]

theorem collide (h : noJustifiedReason.Holds witness) : Collide rulebookSuspends lawPays witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h, rfl⟩, lawPays_applies,
    fun _ ⟨h1, h2⟩ => Payment.noConfusion (h1.symm.trans h2)⟩

/-- Where the person in fact intends to prevent recovery, the law's own alineja 2 removes the compensation and
nothing collides: the conflict lies only in the cases the deeming adds. -/
theorem no_collision_if_intent (c : Case) (h : c.intendsToPreventRecovery = true) :
    ¬ Collide rulebookSuspends lawPays c :=
  not_collide_of_defeated_right ⟨ground2, by simp [lawPays], h⟩

/-- The witness in words: an employee receiving wage compensation reports to the chosen doctor late after a control
examination, without a reason the payer accepts and without intent to delay recovery; no ground of ZZO čl. 45 st. 1
holds, so under čl. 43 st. 1 the compensation is due while the incapacity lasts. Rulebook čl. 14 st. 2 deems the late
report intentional prevention of recovery under čl. 45 st. 1 alineja 2, so under čl. 61 st. 1 the payer must suspend
the payment. The payer cannot both pay and suspend. The rulebook is a bylaw of the law, neither yields to the other,
and specialis and posterior do not reach across ranks: the collision is genuine (if the payer determines that the
person had no justified reason). -/
theorem conflict (h : noJustifiedReason.Holds witness) : GenuineConflict rulebookSuspends lawPays :=
  ⟨witness, collide h, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (c : Case) (ha : lawPays.applies c) (hb : rulebookSuspends.applies c) :
    Prevails lawPays rulebookSuspends c :=
  (superior_beats_posterior (a := lawPays) (b := rulebookSuspends) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0161
