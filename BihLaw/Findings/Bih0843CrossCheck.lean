import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0843, cross-check (MH-1150)

Second formalization, written without reading `BihLaw.Findings.Bih0843` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1150 and the text in `corpus/` of the Okvirni zakon o visokom
obrazovanju u Bosni i Hercegovini (59/07, 59/09, "OZVO") and the Zakon o visokom obrazovanju of Kanton Sarajevo (36/22,
28/25, "ZVO KS").

**The state rule binds the canton** (OZVO čl. 63 st. 1: cantonal laws "uskladit će se s odredbama ovog zakona"). St. 2
leaves to the canton "pitanja … koja nisu regulirana ovim zakonom". The length of an assistant's election is regulated,
with a number and with its one possible prolongation excluded ('bez mogućnosti reizbora'), and čl. 33 names no ground on
which it runs longer. So a longer period is not an unregulated question.

**What ZVO KS čl. 133 st. 1 prolongs.** "Rokovi za izbor u isto ili više zvanje" are the times by which a member of the
academic staff has to be elected again or higher, that is, the end of the election period of čl. 117: after it, one who
"ne bude izabran u isto ili više zvanje" loses the contract (čl. 127 st. 1). They are not the deadlines of the election
procedure (čl. 122), which bind the institution and would not be prolonged for a staff member's own leave. An assistant
cannot be elected to the same title (čl. 117 st. 1 tač. a), so for one the time for election to the higher title runs on.

**The question** is how many months an assistant keeps title and contract on one election.
-/

namespace BihLaw.Findings.Bih0843CrossCheck

open BihLaw

/-- The titles a university awards (ZVO KS čl. 111 st. 2; OZVO čl. 33 st. 1). -/
inductive Title where
  | asistent
  | visiAsistent
  | lektor
  | docent
  | vanredniProfesor
  | redovniProfesor
  deriving DecidableEq, Repr

/-- The ground of the request (ZVO KS čl. 133 st. 1). -/
inductive Ground where
  | porodiljskoOdsustvo
  /-- sick leave, by its length in full months and whether it lasted longer than six months -/
  | bolovanje (duzeOdSestMjeseci : Bool)
  | javnaFunkcija
  | drugi
  deriving DecidableEq, Repr

/-- A person elected to a title at a university, on one election. -/
structure Situation where
  title : Title
  /-- the university works in Kanton Sarajevo, under its law -/
  inKantonSarajevo : Bool
  /-- a theological faculty, higher theological school or academy (OZVO čl. 65) -/
  theological : Bool
  /-- employed at the university (OZVO čl. 33 st. 4; ZVO KS čl. 132 st. 2). Persons a teaching base employs and holders
  of public office may be engaged without employment (ZVO KS čl. 132 st. 3) -/
  employed : Bool
  /-- the person asked for the prolongation ("na lični zahtjev") -/
  personalRequest : Bool
  ground : Ground
  /-- months spent on the ground (for other reasons: the months the statute recognises) -/
  months : Nat
  deriving DecidableEq, Repr

/-- Months for which the person holds the title and the contract on this one election. -/
abbrev Conduct := Nat

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoKs (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- ZVO KS čl. 133 st. 1: "… ili iz drugih opravdanih razloga, što se preciznije utvrđuje statutom visokoškolske
ustanove". -/
def otherReasons : OpenTerm Situation :=
  { term := "iz drugih opravdanih razloga"
    source := zvoKs "čl. 133 st. 1"
    decidedBy := "visokoškolska ustanova (statut i odluka o ličnom zahtjevu)"
    why := "the law does not say which other reasons justify the prolongation; the institution's statute does" }

/-- The grounds of ZVO KS čl. 133 st. 1: "za vrijeme provedeno na porodiljskom odsustvu, bolovanju dužem od šest mjeseci,
javnoj funkciji ili iz drugih opravdanih razloga". Alternatives; only the last is an open term. -/
def GroundMet (s : Situation) : Prop :=
  match s.ground with
  | .porodiljskoOdsustvo => True
  | .bolovanje longer => longer = true
  | .javnaFunkcija => True
  | .drugi => otherReasons.Holds s

/-- ZVO KS čl. 133 st. 1: "Rokovi za izbor u isto ili više zvanje akademskog osoblja produžit će se na lični zahtjev za
vrijeme provedeno na …". For an assistant the time is four years (čl. 117 st. 1 tač. a), 48 months; the canton lets the
person stay on for the months spent on the ground. An assistant is academic staff (čl. 3 tač. c), čl. 111 st. 2 tač. f). -/
def prolonged : Norm Situation Conduct :=
  { source := zvoKs "čl. 133 st. 1"
    enacted := 20220916
    scope := fun s =>
      s.title = .asistent ∧ s.inKantonSarajevo = true ∧ s.employed = true ∧ s.personalRequest = true ∧ GroundMet s
    deontic := .permission fun s c => c ≤ 48 + s.months }

/-- OZVO čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije." -/
def theologicalInstitutions : Exception Situation :=
  { source := ozvo "čl. 65", holds := fun s => s.theological = true }

/-- OZVO čl. 33 st. 1: "Period na koji se bira akademsko osoblje na univerzitetu je: - asistent na period od četiri godine
bez mogućnosti reizbora"; st. 4: "Akademsko osoblje zaključuje ugovor o radu s visokoškolskom ustanovom na određeno
vrijeme, i to na period na koji je izabran." On one election an assistant holds title and contract at most 48 months
(an earlier end, by the person's notice, is not excluded). St. 3 says the same of an assistant at a 'visoka škola'. -/
def fourYears : Norm Situation Conduct :=
  { source := ozvo "čl. 33 st. 1, 4"
    enacted := 20070815
    scope := fun s => s.title = .asistent ∧ s.employed = true
    exceptions := [theologicalInstitutions]
    deontic := .duty fun _ c => c ≤ 48 }

theorem unsettled : ¬ Settled prolonged fourYears ∧ ¬ Settled fourYears prolonged :=
  unsettled_of_order_ne (by simp [prolonged, fourYears, ozvo, zvoKs]) id id

/-- Every assistant whose request the canton must grant, for at least one month, is in conflict. -/
theorem conflict_at {s : Situation} (hs : prolonged.scope s) (ht : s.theological = false) (hm : 0 < s.months) :
    GenuineConflictAt prolonged fourYears s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hs, ⟨⟨hs.1, hs.2.2.1⟩, by simp [fourYears, theologicalInstitutions, ht]⟩,
    48 + s.months, Nat.le_refl _, fun h => ?_⟩, unsettled⟩
  have h' : 48 + s.months ≤ 48 := h
  omega

/-- An employed assistant of a Sarajevo university who was on sick leave for eight months and asked for the prolongation. -/
def witness : Situation :=
  { title := .asistent, inKantonSarajevo := true, theological := false, employed := true
    personalRequest := true
    ground := .bolovanje true, months := 8 }

/-- **The conflict.** The assistant of the witness is elected for 48 months. ZVO KS čl. 133 st. 1 lets the assistant stay
for 56, OZVO čl. 33 st. 1 and 4 for no more than 48. No open term is needed: the sick leave is a ground the canton names. -/
theorem conflict : GenuineConflict prolonged fourYears :=
  ⟨witness, conflict_at ⟨rfl, rfl, rfl, rfl, rfl⟩ rfl (by decide)⟩

/-- The same assistant asking for another reason, for six months the statute recognises. -/
def witnessOther : Situation := { witness with ground := .drugi, months := 6 }

/-- The ground the claim stresses: if the institution finds the reason justified, the same conflict arises. -/
theorem conflict_other_reasons (h : Determined [otherReasons] witnessOther) : GenuineConflict prolonged fourYears :=
  ⟨witnessOther, conflict_at ⟨rfl, rfl, rfl, rfl, h _ (by simp)⟩ rfl (by decide)⟩

/-- Control: sick leave of six months or less prolongs nothing. -/
theorem short_leave_no_collision {s : Situation} (h : s.ground = .bolovanje false) : ¬ Collide prolonged fourYears s := by
  intro ⟨hp, _⟩
  have := hp.1.2.2.2.2
  simp [GroundMet, h] at this

/-! ## Added after the comparison with the first module (MH-1150)

Everything above was committed before `BihLaw.Findings.Bih0843` was opened. That module leaves the months of maternity leave,
sick leave and public office out of the state law's four years: OZVO čl. 33 is silent on interruptions, and time not served
can fairly be left out. The text leaves that open, so the finding does not rest on `conflict` above (sick leave) but on
`conflict_other_reasons`. The theorem below shows that this ground collides on the first module's reading too. -/

/-- Months not served: those of the three named grounds. -/
def absence (s : Situation) : Nat :=
  match s.ground with
  | .drugi => 0
  | _ => s.months

/-- OZVO čl. 33 st. 1 and 4 with the months not served left out of the four years. -/
def fourYearsServed : Norm Situation Conduct :=
  { fourYears with deontic := .duty fun s c => c ≤ 48 + absence s }

/-- On that reading the three named grounds collide with nothing. -/
theorem no_collision_absence {s : Situation} (h : s.ground ≠ .drugi) : ¬ Collide prolonged fourYearsServed s := by
  intro ⟨_, _, c, hp, hn⟩
  apply hn
  have hp' : c ≤ 48 + s.months := hp
  show c ≤ 48 + absence s
  cases hg : s.ground <;> simp_all [absence]

/-- An assistant who worked throughout and is given six months for another justified reason collides on both readings. -/
theorem conflict_other_reasons_served (h : Determined [otherReasons] witnessOther) :
    GenuineConflict prolonged fourYearsServed := by
  refine ⟨witnessOther, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, h _ (by simp)⟩,
    ⟨⟨rfl, rfl⟩, by simp [fourYearsServed, fourYears, theologicalInstitutions, witnessOther, witness]⟩,
    54, by decide, by decide⟩, ?_⟩
  exact unsettled_of_order_ne (by simp [prolonged, fourYearsServed, fourYears, ozvo, zvoKs]) id id

end BihLaw.Findings.Bih0843CrossCheck
