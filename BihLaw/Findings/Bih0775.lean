import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0775: dismissal of the governing board members the senate appoints: by the university senate (Okvirni zakon o visokom obrazovanju čl. 15 st. 1–2) vs by the founder (HNK Zakon o visokom obrazovanju čl. 45 st. 2, čl. 44 st. 2)

Formalized in MH-783.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61):
* čl. 14 st. 1: 'Odgovornost za poslovanje licencirane javne visokoškolske ustanove nosi upravni odbor univerziteta ili
  visoke škole (u daljnjem tekstu: upravni odbor).'
* čl. 15 st. 1: 'Upravni odbor ima između sedam i jedanaest članova od kojih najmanje jednu trećinu imenuje osnivač, a
  ostale imenuje senat te visokoškolske ustanove u skladu sa statutom.'
* čl. 15 st. 2: 'Senat univerziteta imenuje i razrješava članove upravnog odbora na mandat od četiri godine, u javnoj i
  transparentnoj proceduri javnog konkursa.'

Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu (Službene novine Hercegovačko-neretvanskog kantona 4/12,
never amended):
* čl. 44 st. 2: 'Najmanje jednu trećinu članova upravnog odbora visokoškolske ustanove imenuje/u osnivač/i, a ostale
  članove imenuje senat …'
* čl. 45 st. 2: 'Osnivač/i može razriješiti člana upravnog odbora i prije isteka vremena na koje je imenovan: a) ako se
  utvrdi da je odgovoran za neuspješan ili nezakonit rad visokoškolske ustanove; b) ako se utvrdi da ima lične ili druge
  interese koji su u suprotnosti s interesima visokoškolske ustanove; c) ako svojim radom povrijedi ugled visokoškolske
  ustanove; d) ako ne ispunjava dužnost člana upravnog odbora; e) na zahtjev senata; f) na njegov lični zahtjev i g) u
  drugim slučajevima utvrđenim zakonom i statutom.'

Modelling choices.
* Situation: a board member who is to be dismissed before the end of the term: who appointed the member, on which ground
  of čl. 45 st. 2, and at what institution. Conduct: the body whose act dismisses the member.
* Framework čl. 15 st. 2 is read, as the rejected BIH-0365 settled within the framework, as governing the members the
  senate appoints under st. 1; it speaks of the university senate, and čl. 14 st. 1 defines 'upravni odbor' as the board
  of a public institution. All three conditions are in its scope.
* 'imenuje i razrješava' allocates the power: it names the body that dismisses, though without 'samo' (as the certified
  who-appoints findings across legal orders read such clauses, BIH-0344).
* The HNK power reaches 'člana upravnog odbora', any member, and only the senate's request (tač. e) ties it to the senate.
  Čl. 45 st. 1 ('Konačno imenovanje … vrši osnivač/i') is no part of the clash: it is the confirming act after the
  senate's appointment (BIH-0269).
* Grounds a to d need an assessment (whether interests are contrary, whether the reputation is harmed). The witness rests
  on tač. f, the member's own request, a plain fact, so the theorem depends on no open term; `collide_every_ground` shows
  that the collision is the same on whichever ground the founder's power is open.
* Theological institutions are outside both laws (framework čl. 65 st. 1, HNK čl. 136 st. 1).
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide. Two legal orders and no clause by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0775

/-- The two bodies: they appoint the members (both acts) and are the ones named for dismissal. -/
inductive Body where
  | founder
  | senate
  deriving Repr, DecidableEq

/-- The grounds of HNK čl. 45 st. 2, by point. -/
inductive Ground where
  /-- a) responsible for the institution's unsuccessful or unlawful work -/
  | a
  /-- b) interests contrary to the institution's -/
  | b
  /-- c) harm to the institution's reputation -/
  | c
  /-- d) does not perform the duty of a member -/
  | d
  /-- e) at the senate's request -/
  | e
  /-- f) at the member's own request -/
  | f
  /-- g) other cases laid down by law and the statute -/
  | g
  deriving Repr, DecidableEq

/-- A member of a governing board in the canton who is to be dismissed before the end of the term. -/
structure Member where
  appointedBy : Body
  /-- The ground of HNK čl. 45 st. 2 that is met, if any. -/
  ground : Option Ground
  /-- The institution is a university, not a college ('visoka škola'). -/
  university : Bool
  /-- The institution is public. -/
  isPublic : Bool
  /-- The institution is a theological faculty, school or academy. -/
  theological : Bool
  deriving Repr

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def hnkSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o visokom obrazovanju u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/12",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i
akademije.' -/
def frameworkTheological : Exception Member :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- HNK čl. 136 st. 1: 'Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def hnkTheological : Exception Member :=
  { source := hnkSource "čl. 136 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 15 st. 2 with st. 1 and čl. 14 st. 1: 'Senat univerziteta imenuje i razrješava članove upravnog odbora'.

Conditions encoded: a member of the board of a public university whom the senate appointed. Exception: čl. 65 st. 1.
Compliant: the senate dismisses the member. -/
def frameworkSenate : Norm Member Body :=
  { source := frameworkSource "čl. 15 st. 2"
    scope := fun s => s.appointedBy = .senate ∧ s.university = true ∧ s.isPublic = true
    exceptions := [frameworkTheological]
    deontic := .duty fun _ b => b = .senate }

/-- HNK čl. 45 st. 2: 'Osnivač/i može razriješiti člana upravnog odbora i prije isteka vremena na koje je imenovan: …'.

Conditions encoded: a board member, whoever appointed the member, with one of the grounds a to g met. Exception: čl. 136
st. 1. Allowed: the founder dismisses the member. -/
def hnkFounder : Norm Member Body :=
  { source := hnkSource "čl. 45 st. 2"
    scope := fun s => s.ground ≠ none
    exceptions := [hnkTheological]
    deontic := .permission fun _ b => b = .founder }

/-- A senate-appointed member at a public university, with the ground `x` met. -/
def memberWith (x : Ground) : Member :=
  { appointedBy := .senate, ground := some x, university := true, isPublic := true, theological := false }

/-- Whichever ground opens the founder's power, both norms govern: the HNK law allows the founder's dismissal, and the
framework gives the dismissal to the senate. -/
theorem collide_every_ground (x : Ground) : Collide frameworkSenate hnkFounder (memberWith x) := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨fun h => Option.noConfusion h, ?_⟩,
    ⟨.founder, rfl, fun h => Body.noConfusion h⟩⟩
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion

/-- Witness (hypothetical): a professor whom the senate of a public university in the canton appointed to the board asks
to be dismissed before the four years end (HNK čl. 45 st. 2 tač. f). -/
def witness : Member := memberWith .f

/-- In the witness the HNK law lets the founder dismiss the member; under the framework the members the senate appoints
are dismissed by the senate. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict frameworkSenate hnkFounder :=
  ⟨witness, collide_every_ground .f, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: the founder's own appointees are outside the framework norm, so nothing collides. -/
theorem no_collision_founder_appointee (s : Member) (h : s.appointedBy = .founder) :
    ¬ Collide frameworkSenate hnkFounder s :=
  fun hc => Body.noConfusion (h.symm.trans hc.1.1.1)

/-- Control: framework čl. 15 st. 2 speaks of the university senate, so a college's board is outside it. -/
theorem no_collision_college (s : Member) (h : s.university = false) :
    ¬ Collide frameworkSenate hnkFounder s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2.1)

end BihLaw.Findings.Bih0775
