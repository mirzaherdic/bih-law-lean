import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1367, cross-check (MH-1327): unexcused absence of an employee for two days in a row

Second formalization, written without reading `BihLaw.Findings.Bih1367` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the articles in `corpus/`.

* Posavina čl. 50 st. 2 tač. b: "Teške povrede službene dužnosti su: … 8) neopravdan izostanak s posla dva dana uzastopno ili
  tri dana tokom jednog mjeseca", extended to employees by čl. 72 ("stegovnu odgovornost … primjenjuju se i na namještenike").
  Čl. 51 tač. b: "za teške povrede službene dužnosti izriču se stegovne kazne": a ban on competitions of up to two years,
  a fine of up to 30 % for up to six months, end of employment.
* FBiH čl. 53 st. 2: "Lahke povrede službene dužnosti su: … 4) neopravdan izostanak sa posla dva dana uzastopno ili tri dana
  tokom jednog mjeseca". Čl. 54 st. 1 tač. 1: "za lahke povrede službene dužnosti izriču se disciplinske mjere: - opomena, -
  javna opomena".

Two federal provisions could be thought to remove the conflict; neither does.
* Čl. 53 st. 3 makes the breaches of the Zakon o državnoj službi severe for employees too, and its čl. 55 st. 2 tač. h lists
  "neopravdan izostanak s posla" without a length. Within the one act the two-day absence of st. 2 tač. 4 is the strictly
  narrower case, so the light grade prevails (`light_grade_settled_within_fbih`).
* Čl. 52 makes an employee liable for breaches "utvrđene ovim ili drugim zakonom". That lets another law add breaches; it says
  nothing on regrading one that čl. 53 itself grades, so it is not encoded as `yields`. Read as a clause giving way to a
  cantonal law it would settle the pair (`settled_if_article_52_yields`).

Priority: the norms are of different legal orders and neither gives way to the other (Posavina čl. 72 "ako ovim
Zakonom nije drugačije propisano" speaks of its own articles only; the special laws of Posavina čl. 81 and FBiH čl. 73
concern other services), so nothing settles the collision (`unsettled_of_order_ne`). FBiH čl. 79 told the cantons to
repeal their laws on employees ("staviti van snage svoje zakone kojima su uređeni radni odnosi namještenika u
kantonalnim, općinskim i gradskim organima državne službe"); it is no clause on which of two norms to apply.
-/

namespace BihLaw.Findings.Bih1367CrossCheck

open BihLaw

/-- Where the employee works. Posavina čl. 1 st. 2: "Pod tijelima državne službe … podrazumjevaju se županijska i
općinska tijela uprave." FBiH čl. 1: "u organima državne uprave Federacije Bosne i Hercegovine …, kantona, grada i
općina". The services to which both laws apply only correspondingly (Posavina čl. 81, FBiH čl. 73) are left out of
the type, so of both norms alike. -/
inductive Body where
  | posavinaCanton
  | posavinaMunicipality
  | elsewhereInFederation
  deriving Repr, DecidableEq

/-- Posavina čl. 1 st. 1 and 3 and 4, čl. 6 st. 4 ("Ovaj Zakon se ne primjenjuje na policijske službenike
Županije."); FBiH čl. 3 ("Namještenici su osobe koje u organima državne službe obavljaju poslove utvrđene u popisu
iz člana 6. ovog Zakona."). -/
inductive Status where
  | employee
  | civilServant
  | police
  deriving Repr, DecidableEq

/-- An administrative body of the canton or of one of its municipalities. -/
def Body.inPosavina : Body → Bool
  | .elsewhereInFederation => false
  | _ => true

def posavinaSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The disciplinary measures and penalties the two laws name. Posavina's "usmena opomena" and "javna pismena opomena"
are read as the federal law's "opomena" and "javna opomena": both laws have a plain and a public warning.
`payCut percent months`: a fine of so many per cent of the monthly pay for so many months. -/
inductive Sanction where
  | warning
  | publicWarning
  | payCut (percent months : Nat)
  | competitionBan (months : Nat)
  | raiseSuspension (months : Nat)
  | dismissal
  deriving Repr, DecidableEq

/-- An absence from work for which the employee is called to account. `culpable`: it results from the person's fault
(Posavina čl. 50 st. 1, "nastalih kao rezultat njegove krivice"). -/
structure Absence where
  body : Body
  status : Status
  culpable : Bool
  daysInRow : Nat
  daysInMonth : Nat
  deriving Repr, DecidableEq

/-- "dva dana uzastopno ili tri dana tokom jednog mjeseca", the same words in both laws. -/
def Absence.long (a : Absence) : Prop := 2 ≤ a.daysInRow ∨ 3 ≤ a.daysInMonth

inductive Grade where
  | light
  | severe
  deriving Repr, DecidableEq

/-- The disciplinary decision: the grade given to the breach and the sanction, if one is imposed (both laws say sanctions
"mogu se izreći"). -/
structure Decision where
  grade : Grade
  sanction : Option Sanction
  deriving Repr, DecidableEq

def unexcusedPosavina : OpenTerm Absence :=
  { term := "neopravdan izostanak s posla", source := posavinaSrc "čl. 50 st. 2 tač. b) 8)",
    decidedBy := "Stegovno vijeće, a po prizivu Povjerenstvo za prizive",
    why := "the law does not list the reasons that excuse an absence" }

def unexcusedFbih : OpenTerm Absence :=
  { term := "neopravdan izostanak sa posla", source := fbihSrc "čl. 53 st. 2 tač. 4",
    decidedBy := "prvostepena disciplinska komisija, a po žalbi drugostepena",
    why := "the law does not list the reasons that excuse an absence" }

/-- Posavina čl. 51 tač. b. -/
def posavinaSevereSanction : Sanction → Prop
  | .competitionBan m => m ≤ 24
  | .payCut p m => p ≤ 30 ∧ m ≤ 6
  | .dismissal => True
  | _ => False

/-- FBiH čl. 54 st. 1 tač. 1. -/
def fbihLightSanction (x : Sanction) : Prop := x = .warning ∨ x = .publicWarning

/-- Posavina čl. 50 st. 2 tač. b) 8), 51 and 72 (quoted above). -/
def posavina : Norm Absence Decision :=
  { source := posavinaSrc "čl. 50 st. 2", enacted := 20131128,
    scope := fun a => a.body.inPosavina = true ∧ (a.status = .employee ∨ a.status = .civilServant) ∧
      a.culpable = true ∧ a.long ∧ unexcusedPosavina.Holds a,
    deontic := .duty fun _ d => d.grade = .severe ∧ ∀ x, d.sanction = some x → posavinaSevereSanction x }

/-- FBiH čl. 53 st. 2 tač. 4 and 54 st. 1 tač. 1 with čl. 1 and 3 (quoted above). -/
def fbih : Norm Absence Decision :=
  { source := fbihSrc "čl. 53 st. 2 tač. 4", enacted := 20050816,
    scope := fun a => a.status = .employee ∧ a.long ∧ unexcusedFbih.Holds a,
    deontic := .duty fun _ d => d.grade = .light ∧ ∀ x, d.sanction = some x → fbihLightSanction x }

/-- An employee of a cantonal administrative body stays away from work, by their own fault, for two days in a row. -/
def witness : Absence :=
  { body := .posavinaCanton, status := .employee, culpable := true, daysInRow := 2, daysInMonth := 2 }

/-- If the absence of the witness is unexcused, Posavina's law makes it a severe breach and the federal law a light one; no
decision can grade it as both. -/
theorem conflict (h : Determined [unexcusedPosavina, unexcusedFbih] witness) : GenuineConflict posavina fbih :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl
        ⟨rfl, Or.inl rfl, rfl, Or.inl (by decide), h unexcusedPosavina (by simp)⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (by decide), h unexcusedFbih (by simp)⟩,
      fun _ ⟨h₁, h₂⟩ => Grade.noConfusion (h₁.1.symm.trans h₂.1)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The collision is not only one of names: no sanction is open under both laws. -/
theorem no_common_sanction (x : Sanction) : ¬ (posavinaSevereSanction x ∧ fbihLightSanction x) := by
  rintro ⟨h, rfl | rfl⟩ <;> exact h

/-- FBiH čl. 53 st. 3 with Zakon o državnoj službi čl. 55 st. 2 tač. h: any unexcused absence, as a severe breach. -/
def fbihSevere : Norm Absence Decision :=
  { source := fbihSrc "čl. 53 st. 3", enacted := 20050816,
    scope := fun a => a.status = .employee ∧ unexcusedFbih.Holds a,
    deontic := .duty fun _ d => d.grade = .severe }

/-- A single day of absence, which čl. 53 st. 2 tač. 4 does not reach. -/
def oneDay : Absence := { witness with daysInRow := 1, daysInMonth := 1 }

/-- Within the federal law the light grade of the two-day absence prevails, as the narrower rule, over the general
reference of čl. 53 st. 3 (given that a one-day absence can be unexcused too). -/
theorem light_grade_settled_within_fbih (h : Determined [unexcusedFbih] oneDay) : Settled fbih fbihSevere :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ ht => ⟨ht.1, ht.2.2⟩, oneDay, ⟨rfl, h unexcusedFbih (by simp)⟩,
      fun hl => hl.2.1.elim (by decide) (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The other reading of FBiH čl. 52, for comparison: if it gave way to a cantonal law, the pair would be settled. -/
theorem settled_if_article_52_yields :
    Settled posavina { fbih with yields := fun src => src.jurisdiction = .canton "Posavski" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion (hp.1 : Jurisdiction.fbih = .canton "Posavski")
  | posterior => exact Jurisdiction.noConfusion (hp.1 : Jurisdiction.fbih = .canton "Posavski")
  | superior =>
    rcases hp.1 with ⟨hj, _⟩ | ⟨hj, _⟩ | h
    · exact Jurisdiction.noConfusion (hj : Jurisdiction.fbih = .canton "Posavski")
    · exact Jurisdiction.noConfusion (hj : Jurisdiction.fbih = .state)
    · exact h
  | express => rcases hp with h | ⟨h, _⟩ <;> exact h

end BihLaw.Findings.Bih1367CrossCheck
