import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1366, cross-check (MH-1324)

Second formalization, written without reading `BihLaw.Findings.Bih1366` or the finding's explanation
(docs/method/cross-check.md), from the claim in MH-1324 and the texts in
`corpus/canton-unsko-sanski/zakon-o-drzavnoj-sluzbi-u-unsko-sanskom-kantonu/` (USK law) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (FBiH law).

**The texts.** USK čl. 56 st. 3 h): "neopravdan izostanak sa posla dva dana uzastopno ili tri dana tokom jednog mjeseca" is a
severe breach; čl. 59 st. 1 b): for severe breaches "izriču se disciplinske kazne": a bar from competitions, a fine up to
30 %, a lower post, the end of employment. FBiH čl. 53 st. 2 tač. 4: the same words, a light breach; čl. 54 st. 1 tač. 1:
"za lahke povrede službene dužnosti izriču se disciplinske mjere: - opomena, - javna opomena".

**Who.** The USK law governs "radno-pravni status državnih službenika i namještenika u organima uprave i upravnim
organizacijama Unsko-sanskog kantona" (čl. 1); the FBiH law the status of namještenici "u organima državne uprave
Federacije Bosne i Hercegovine …, kantona, grada i općina" (čl. 1). Both mean by namještenik a person doing the
supplementary or auxiliary work of the body (USK čl. 2 st. 2, 67; FBiH čl. 3, 6). USK čl. 93 extends that law to
municipal and other bodies "ako posebnim zakonom nije drugačije propisano"; those bodies are left out of the USK norm.

**The extension.** USK čl. 84 st. 1: "Odredbe ovog Zakona o državnim službenicima koje se odnose na … disciplinsku odgovornost …
primjenjuju se i na namještenike u organima državne službe, ako ovim Zakonom nije drugačije propisano." Part III of the
law (čl. 67 to 84) has no other rule on this for namještenici.

**FBiH čl. 53 st. 3.** "Teške povrede službene dužnosti namještenika predstavljaju povrede službene dužnosti utvrđene za
državne službenike u Zakonu o državnoj službi"; čl. 55 st. 2 of that law lists, without a degree, "neopravdan izostanak s posla".
Read alone, st. 3 would make the absence severe too. But st. 2 names exactly this conduct
as light for namještenici, and in one article the express narrower item is the exception to the general reference;
otherwise st. 2 tač. 4 would never apply. That is the reading taken; `no_collision_if_severe` shows what the other
would give. FBiH čl. 52 lets another law or a cantonal regulation establish breaches; it does not say that they may regrade a
breach the federal law itself grades.

**Duty or permission.** Both laws open with 'mogu se izreći': the body need not punish. Each list then binds the body
that does ('izriču se'). So the duties speak of a case in which a sanction is being pronounced; `conflict_permission` proves the
clash also without that, between the canton's power to dismiss and the federal list.

**Priority.** The norms are of different legal orders, so *specialis* and *posterior* do not order them, and neither has a
clause giving way to the other (USK čl. 84 st. 1 speaks only of "ovim Zakonom"; FBiH čl. 2 gives way to nothing). FBiH
čl. 79 told the cantons to repeal their own laws on namještenici.
-/

namespace BihLaw.Findings.Bih1366CrossCheck

open BihLaw

/-- The level of the body that employs the namještenik. -/
inductive Level where
  | federal
  | canton
  | cityOrMunicipality
  deriving DecidableEq, Repr

/-- An absence of a person employed in a body of the civil service, for which that person is held to account. -/
structure Situation where
  level : Level
  /-- the person is a namještenik, not a civil servant -/
  namjestenik : Bool
  /-- working days missed in a row -/
  daysInRow : Nat
  /-- working days missed in one month -/
  daysInMonth : Nat
  /-- the breach is the result of the person's fault (USK čl. 55 st. 1, "kao rezultat njegove krivice") -/
  atFault : Bool
  /-- the disciplinary body pronounces a sanction -/
  sanctioned : Bool
  deriving DecidableEq, Repr

/-- What the disciplinary body pronounces. Fines: percent of the monthly pay, for so many months. -/
inductive Sanction where
  | warning
  | publicWarning
  | fine (percent months : Nat)
  /-- USK čl. 59 st. 1 b) 1): no part in public competitions, up to two years -/
  | barFromCompetitions
  /-- FBiH čl. 54 tač. 2: no pay rise, up to two years -/
  | noPayRise
  | lowerPost
  | dismissal
  deriving DecidableEq, Repr

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o državnoj službi u Unsko-sanskom kantonu"
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- "neopravdan" (izostanak), the same word in both laws. -/
def unexcused : OpenTerm Situation :=
  { term := "neopravdan izostanak sa posla", source := fbih "čl. 53 st. 2 tač. 4"
    decidedBy := "the disciplinary body, under review by the appeal body and the court"
    why := "neither law says which reasons excuse an absence" }

/-- "neopravdan izostanak sa posla dva dana uzastopno ili tri dana tokom jednog mjeseca" -/
def Absence (s : Situation) : Prop :=
  unexcused.Holds s ∧ (2 ≤ s.daysInRow ∨ 3 ≤ s.daysInMonth)

/-- USK čl. 59 st. 1 b) -/
def UskSevere : Sanction → Prop
  | .barFromCompetitions | .lowerPost | .dismissal => True
  | .fine p m => p ≤ 30 ∧ m ≤ 6
  | _ => False

/-- FBiH čl. 54 st. 1 tač. 1 -/
def FbihLight : Sanction → Prop
  | .warning | .publicWarning => True
  | _ => False

/-- FBiH čl. 54 st. 1 tač. 2 -/
def FbihSevere : Sanction → Prop
  | .noPayRise | .dismissal => True
  | .fine p m => p ≤ 40 ∧ m ≤ 6
  | _ => False

/-- USK čl. 56 st. 3 h), 59 st. 1 b), 84 st. 1: a sanction for this absence is one for severe breaches. -/
def cantonSevere : Norm Situation Sanction :=
  { source := usk "čl. 56 st. 3 tač. h, čl. 59 st. 1, čl. 84 st. 1"
    enacted := 20170816
    scope := fun s => s.level = .canton ∧ s.namjestenik = true ∧ Absence s ∧ s.atFault = true ∧ s.sanctioned = true
    deontic := .duty fun _ c => UskSevere c }

/-- FBiH čl. 53 st. 2 tač. 4, 54 st. 1 tač. 1, 1: a sanction for this absence is a warning or a public warning. -/
def federalLight : Norm Situation Sanction :=
  { source := fbih "čl. 53 st. 2 tač. 4, čl. 54 st. 1 tač. 1"
    enacted := 20050816
    scope := fun s => s.namjestenik = true ∧ Absence s ∧ s.sanctioned = true
    deontic := .duty fun _ c => FbihLight c }

/-- A namještenik of a cantonal ministry misses two working days in a row and is punished for it. -/
def witness : Situation :=
  { level := .canton, namjestenik := true, daysInRow := 2, daysInMonth := 2, atFault := true, sanctioned := true }

theorem absence (h : Determined [unexcused] witness) : Absence witness :=
  ⟨h _ (List.mem_singleton.mpr rfl), Or.inl (by decide)⟩

theorem unsettled : ¬ Settled cantonSevere federalLight ∧ ¬ Settled federalLight cantonSevere :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: two working days missed in a row by a namještenik of a cantonal ministry, held unexcused (the open
term). The canton's law requires a sanction for severe breaches, the federal law a warning; no sanction is both. -/
theorem conflict (h : Determined [unexcused] witness) : GenuineConflict cantonSevere federalLight := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, absence h, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, absence h, rfl⟩, ?_⟩, unsettled⟩
  intro c hc
  cases c <;> first | exact hc.1 | exact hc.2

/-- The canton's rule read as a power: the body may end the employment. -/
def cantonMayDismiss : Norm Situation Sanction :=
  { cantonSevere with deontic := .permission fun _ c => UskSevere c }

/-- The same clash as a permission against the federal list: dismissal. -/
theorem conflict_permission (h : Determined [unexcused] witness) :
    GenuineConflict cantonMayDismiss federalLight :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, absence h, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, absence h, rfl⟩, .dismissal, trivial, fun h => h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not taken: čl. 53 st. 3 alone, the absence severe under the federal law too. -/
def federalIfSevere : Norm Situation Sanction :=
  { federalLight with source := fbih "čl. 53 st. 3, čl. 54 st. 1 tač. 2", deontic := .duty fun _ c => FbihSevere c }

/-- Control: on that reading dismissal honours both, and nothing collides. -/
theorem no_collision_if_severe (s : Situation) : ¬ Collide cantonSevere federalIfSevere s :=
  fun h => h.2.2 .dismissal ⟨trivial, trivial⟩

/-- Control: a single day missed falls under neither. -/
theorem no_collision_one_day : ¬ Collide cantonSevere federalLight { witness with daysInRow := 1, daysInMonth := 1 } := by
  intro h
  have := h.1.1.2.2.1.2
  simp [witness] at this

end BihLaw.Findings.Bih1366CrossCheck
