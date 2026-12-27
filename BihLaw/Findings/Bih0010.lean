import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0010: appeal where court review is excluded (čl. 209 st. 2) vs no appeal against the Assembly, Government and Mayor (čl. 209 st. 3)

Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH
3/00, …, 48/11 prečišćeni tekst, 21/18, 23/19). Settled on the closed reading of ZUS čl. 4 (MH-268). **BIH-0010 is a candidate again**
(MH-2431): BIH-3522 reads ZUS čl. 4 by function, and on that reading the cases of st. 2 and st. 3 cross.

St. 2 allows an appeal against every first-instance decision "kada je zakonom isključena mogućnost
upravnog spora"; st. 3 forbids an appeal against first-instance acts of the Assembly, the Government
and the Mayor. Whether a dispute is excluded is said by the Zakon o upravnim sporovima Brčko
Distrikta BiH (Službeni glasnik Brčko Distrikta BiH 4/00, 1/01), which opens the administrative
dispute only against acts of the Departments ('Odjeli') and of legal persons with public powers
(ZUS čl. 1, čl. 4, čl. 6) and, for the Assembly, excludes it expressly (čl. 9 st. 1 tač. 3). So
every first-instance act of the three bodies of st. 3 is one for which a law excludes the dispute:
the cases of st. 3 are a strict subset of those of st. 2, in the same act and article, and *lex
specialis* settles the collision in favour of st. 3 (`settled`). St. 2 keeps its content for
Departments and bodies with public powers in matters where the ZUS (čl. 9 st. 1 tač. 1, 2) or
another law excludes the dispute.

The reading this rests on: that a law which opens the dispute only against other bodies' acts
'excludes' it ('isključena') for the acts it leaves out. That is how MH-254 read it; if 'isključena'
meant only an express exclusion (ZUS čl. 9), st. 3 would overlap st. 2 only for the Assembly and
st. 3 would still be the narrower rule there.
-/

namespace BihLaw.Findings.Bih0010

/-- The body that decided the administrative matter at first instance. -/
inductive Body where
  | assembly
  | government
  | mayor
  /-- A Department of the District ('Odjel'). -/
  | department
  /-- An enterprise, institution or other legal person with public powers. -/
  | publicPowers
  deriving Repr, DecidableEq

/-- A first-instance individual act in an administrative matter (čl. 17 st. 1 counts the Assembly
among the 'organi' that decide them). -/
structure Act where
  body : Body
  /-- A law excludes the administrative dispute in this matter by its own terms: ZUS čl. 9 st. 1
  tač. 1 (judicial protection outside the dispute) or tač. 2 (express provision of a law). -/
  excludedExpressly : Bool
  deriving Repr

/-- ZUS čl. 1, 4 and 6: the dispute lies only against an 'upravni akt' of an 'organ iz člana 4'
(Departments and legal persons with public powers). -/
def zusBody : Body → Bool
  | .department => true
  | .publicPowers => true
  | _ => false

/-- A law excludes the administrative dispute against the act: the ZUS does not reach its body
(čl. 1, 4, 6; for the Assembly also čl. 9 st. 1 tač. 3), or excludes the matter expressly. -/
def disputeExcluded (s : Act) : Prop :=
  zusBody s.body = false ∨ s.excludedExpressly = true

/-- One of the three bodies of st. 3. -/
def topBody : Body → Bool
  | .assembly => true
  | .government => true
  | .mayor => true
  | _ => false

def source (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 3/00, 5/00, 9/02, 8/04, 25/05, 8/07, 10/07, 19/07, 2/08, 36/09, 48/11 (prečišćeni tekst), 21/18, 23/19",
    article }

/-- čl. 209 st. 2: "Žalba je dozvoljena protiv svake prvostepene odluke kada je zakonom isključena
mogućnost upravnog spora."

Conditions encoded: a first-instance decision (every `Act` is one) for which a law excludes the
dispute (`disputeExcluded`, from ZUS čl. 1: "sudovi u upravnim sporovima odlučuju o zakonitosti
akata kojima Odjeli Brčko Distrikta … odnosno preduzeća, ustanove i druga pravna lica koja imaju
javna ovlaštenja … rješavaju", čl. 4: "Pod organom, u smislu ovog zakona, podrazumijevaju se Odjeli,
pravna i druga lica koja imaju javna ovlaštenja iz člana 1 ovog Zakona", čl. 6 st. 1: "Upravni spor
može se voditi samo protiv upravnog akta", and čl. 9 st. 1). Allowed: an appeal (`true`). -/
def appealWhereNoDispute : Norm Act Bool :=
  { source := source "čl. 209 st. 2"
    scope := disputeExcluded
    deontic := .permission fun _ appeal => appeal = true }

/-- čl. 209 st. 3: "Protiv akata Skupštine Distrikta “, Vlade Distrikta“ i gradonačelnika donesenih
u prvom stepenu ne može se izjaviti žalba."

Conditions encoded: a first-instance act of the Assembly, the Government or the Mayor. Compliant:
no appeal (`false`). -/
def noAppealTopBodies : Norm Act Bool :=
  { source := source "čl. 209 st. 3"
    scope := fun s => topBody s.body = true
    deontic := .duty fun _ appeal => appeal = false }

/-- Witness that the paragraphs collide: a first-instance act of the Mayor. The ZUS does not reach
it, so st. 2 allows an appeal; st. 3 forbids it. -/
theorem collide : Collide noAppealTopBodies appealWhereNoDispute ⟨.mayor, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (.inl rfl),
    true, rfl, by decide⟩

/-- St. 3 is strictly narrower: every act it covers is one st. 2 covers (none of the three bodies
is a body of ZUS čl. 4), and st. 2 also covers a Department's act in a matter the ZUS excludes. -/
theorem more_specific : MoreSpecific noAppealTopBodies appealWhereNoDispute := by
  refine ⟨fun t h => ?_, ⟨⟨.department, true⟩, .inr rfl, fun h => Bool.false_ne_true h⟩⟩
  show zusBody t.body = false ∨ t.excludedExpressly = true
  left
  revert h
  show topBody t.body = true → zusBody t.body = false
  cases t.body <;> decide

/-- *Lex specialis* settles the collision for st. 3: same act, rank and legal order, st. 3 strictly
narrower, and no clause saying otherwise. The closed reading of ZUS čl. 4 on which BIH-0010 was rejected until MH-2431. -/
theorem settled : Settled noAppealTopBodies appealWhereNoDispute :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ∀ s, ¬ GenuineConflictAt noAppealTopBodies appealWhereNoDispute s :=
  fun _ => not_genuine_of_settled (.inl settled)

end BihLaw.Findings.Bih0010
