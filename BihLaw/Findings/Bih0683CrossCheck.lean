import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0683, cross-check (MH-1107)

Second formalization, written without reading `BihLaw.Findings.Bih0683` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1107 and the text in `corpus/`.

**Tuzlanski kanton**, Закон о здравственој заштити (12/25, 2/26), čl. 65 st. 3: "Ако управни одбор не разријеши
директора из разлога прописаних у ставу (2) овог члана у року од 30 дана од дана сазнања за неки од разлога, рјешење о
разрјешењу директора доноси министар здравства кантона." It names no founder; the law also governs institutions the
Canton founds together with the Federation (čl. 49 st. 2, čl. 60 st. 2, 5 and 6), and where it means only the Canton's
own it says so (čl. 62 st. 3: "чији је оснивач Кантон").

**FBiH**, Zakon o zdravstvenoj zaštiti (46/10, 75/13), čl. 69 st. 3: "Ako upravni odbor ne razriješi direktora iz
razloga propisanih u stavu 2. ovoga člana u roku od 30 dana od dana saznanja za neki od razloga, rješenje o razrješenju
direktora donosi nadležni ministar zdravstva."

**Who is 'nadležni ministar zdravstva'.** Not an open term: the act distributes the competence by founder. čl. 66
st. 3: the director of an institution "čiji je osnivač odnosno suosnivač Federacija" is appointed with the consent of
the federal minister; st. 4: with the cantonal minister's where the canton is the founder. čl. 57 st. 2 gives the
federal minister the decision on institutions of čl. 53 st. 2 and 3 (founded by the Federation, or by cantons and the
Federation together), st. 3 the cantonal minister the rest. čl. 194 st. 3 divides inspection the same way. So for a
co-founded institution the competent minister is the federal one. If he were the cantonal minister there too, nothing
would collide (`compatible_if_cantonal`): the finding rests on this reading.

**Conditions.** The grounds of st. 2 are the same eight in both laws. 'доноси / donosi' gives the decision to one named
minister, so a decision by another is not lawful under either norm. Exceptions of the cantonal law:
* čl. 221 st. 3: until the founder's rights over the University Clinical Centre Tuzla are taken over and it is aligned,
  it is managed by the bodies and rules in force before the law. That institution is taken out for that time.
* čl. 222 ("До доношења мреже …, здравствене установе настављају радити по ранијим прописима"), on its broad reading.
The witness is outside both.
-/

namespace BihLaw.Findings.Bih0683CrossCheck

open BihLaw

inductive Founder where
  | federation
  /-- one or more cantons, Tuzlanski among them, and the Federation together -/
  | cantonAndFederation
  | canton
  | localUnit
  | privatePerson
  deriving DecidableEq, Repr

/-- A ground for early dismissal has arisen in one health institution. -/
structure Situation where
  founder : Founder
  /-- the institution is in Tuzlanski kanton (TK čl. 1) -/
  inTuzlaCanton : Bool
  /-- one of the grounds of st. 2 exists (the same list in TK čl. 65 and FBiH čl. 69) -/
  groundExists : Bool
  /-- days since the board learned of the ground -/
  daysSinceKnown : Nat
  boardDismissed : Bool
  /-- the Clinical Centre Tuzla before the takeover and alignment of TK čl. 221 st. 2 and 3 -/
  clinicalCentreInTransition : Bool
  /-- the network of health activity has been adopted (TK čl. 222) -/
  networkAdopted : Bool
  deriving DecidableEq, Repr

inductive Minister where
  | federal
  | cantonal
  deriving DecidableEq, Repr

/-- Who issues the decision on dismissal; `none` when nobody does. -/
abbrev Conduct := Option Minister

def tkLaw (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Закон о здравственој заштити Тузланског кантона"
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

def fbihLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- FBiH čl. 66 st. 3 and 4, čl. 57 st. 2 and 3: the federal minister where the Federation is founder or co-founder,
otherwise the cantonal minister. -/
def competent : Founder → Minister
  | .federation | .cantonAndFederation => .federal
  | _ => .cantonal

/-- The condition both paragraphs share: a ground, more than 30 days since the board learned of it, no dismissal. -/
def BoardFailed (s : Situation) : Prop :=
  s.groundExists = true ∧ 30 < s.daysSinceKnown ∧ s.boardDismissed = false

/-- TK čl. 221 st. 3. -/
def clinicalCentre : Exception Situation :=
  { source := tkLaw "čl. 221 st. 3", holds := fun s => s.clinicalCentreInTransition = true }

/-- TK čl. 222, on its broad reading. -/
def untilNetwork : Exception Situation :=
  { source := tkLaw "čl. 222", holds := fun s => s.networkAdopted = false }

/-- TK čl. 65 st. 3: in every health institution in the canton, the cantonal minister decides. -/
def cantonalMinisterDismisses : Norm Situation Conduct :=
  { source := tkLaw "čl. 65 st. 3"
    enacted := 20250821
    scope := fun s => s.inTuzlaCanton = true ∧ BoardFailed s
    exceptions := [clinicalCentre, untilNetwork]
    deontic := .duty fun _ c => c = some .cantonal }

/-- FBiH čl. 69 st. 3, for a given distribution of the competence among founders. -/
def competentMinisterDismisses (who : Founder → Minister) : Norm Situation Conduct :=
  { source := fbihLaw "čl. 69 st. 3, čl. 66 st. 3, čl. 57 st. 2"
    enacted := 20100810
    scope := BoardFailed
    deontic := .duty fun s c => c = some (who s.founder) }

/-- An institute in Tuzla founded by the Canton and the Federation together: the board has known for 31 days of a ground
for dismissal and has not dismissed the director. -/
def witness : Situation :=
  { founder := .cantonAndFederation, inTuzlaCanton := true, groundExists := true, daysSinceKnown := 31
    boardDismissed := false, clinicalCentreInTransition := false, networkAdopted := true }

theorem collide : Collide cantonalMinisterDismisses (competentMinisterDismisses competent) witness := by
  refine ⟨⟨by simp [cantonalMinisterDismisses, BoardFailed, witness], ?_⟩,
    Norm.applies_of_no_exceptions rfl (by simp [competentMinisterDismisses, BoardFailed, witness]), ?_⟩
  · intro e he
    simp [cantonalMinisterDismisses] at he
    rcases he with rfl | rfl <;> simp [clinicalCentre, untilNetwork, witness]
  · intro c ⟨h₁, h₂⟩
    rw [h₁] at h₂
    exact absurd h₂ (by decide)

/-- In the witness the cantonal law has the cantonal minister issue the decision, the federal law the federal minister.
Two legal orders, no yielding clause. -/
theorem conflict : GenuineConflict cantonalMinisterDismisses (competentMinisterDismisses competent) :=
  ⟨witness, collide,
    unsettled_of_order_ne (by simp [cantonalMinisterDismisses, competentMinisterDismisses, tkLaw, fbihLaw])
      (fun h => h) (fun h => h)⟩

/-- Control: nothing collides where the competent minister is the cantonal one, so not for an institution the Canton or
a municipality founded, nor on a reading of 'nadležni ministar' as the cantonal minister everywhere. -/
theorem compatible_if_cantonal (who : Founder → Minister) (s : Situation) (h : who s.founder = .cantonal) :
    ¬ Collide cantonalMinisterDismisses (competentMinisterDismisses who) s :=
  fun hc => hc.2.2 (some .cantonal) ⟨rfl, congrArg some h.symm⟩

end BihLaw.Findings.Bih0683CrossCheck
