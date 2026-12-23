import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0662: election of academic staff 'u svim slučajevima' by public competition (Okvirni zakon o visokom obrazovanju čl. 34) vs promotion and re-election by an internal competition (Tuzlanski kanton Zakon o visokom obrazovanju čl. 75 st. 6)

Formalized in MH-734.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07
with 59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61):
* čl. 34: 'Izbor akademskog osoblja se u svim slučajevima vrši javnim konkursom, u skladu s kriterijima određenim
  zakonom, statutom visokoškolske ustanove i općeprihvaćenim standardima u datoj struci.'
* čl. 32: 'Prilikom izbora u isto ili više zvanje uzimaju se u obzir …' (re-election and promotion are elections).

Zakon o visokom obrazovanju (Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje,
5/22, 11/22, 16/22, 5/25, 14/25; the amending laws applied to the consolidated text):
* čl. 75 st. 1: 'Izbor akademskog osoblja koje zasniva radni odnos na visokoškolskoj ustanovi vrši se javnim konkursom …';
  st. 2: 'Konkurs iz stava (1) ovog člana obavezno se raspisuje i objavljuje u najmanje jednom dnevnom listu i na
  internet stranici visokoškolske ustanove.'
* čl. 75 st. 6: 'Izbor u više zvanje i reizbor akademskog osoblja provodi se objavljivanjem internog konkursa na način
  utvrđen statutom.'
* čl. 85 st. 1: 'Radni odnos u javnoj visokoškolskoj ustanovi zasniva se putem javnog konkursa, odnosno javnog oglasa,
  izuzev u slučaju napredovanja ili reizbora.'
* čl. 151 st. 1 tač. a: a fine for an institution that does not run the election 'u isto ili više zvanje u skladu sa
  odredbama člana 75.'.

Modelling choices.
* Situation: the election of a person to an academic title at an institution in the canton: whether the person is already
  employed there in an academic title, and whether the election is to a higher title or a re-election to the same one.
* Conduct: the competition on which the election is decided (`Competition`): whether it is announced, and whether
  persons outside the institution may apply on it.
* Reading of 'javni' and 'interni konkurs': a public competition is an announced one open to anyone who meets the
  conditions; an internal one is an announced one confined to the institution's own staff. The TK act uses the two words
  in one article for two procedures (st. 1–2 against st. 6), and čl. 85 st. 1 exempts promotion and re-election from
  the public one, so its 'interni konkurs' is not a public one under another name. The statute fixes how the internal
  competition is announced ('na način utvrđen statutom'), not whether it is internal; a wide announcement of a
  competition only the staff may enter leaves it internal.
* 'provodi se' is a duty (čl. 151 st. 1 tač. a fines its breach), so the collision is one of two duties.
* TK čl. 75a (taking over a title held elsewhere) and čl. 76 (teaching without employment) are other procedures; the
  witness is under neither.
* Theological institutions are outside both laws (framework čl. 65 st. 1, TK čl. 160 st. 1): an `Exception` of each norm.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama
  ovog zakona'). Whether the State could bind the cantons in higher education is a constitutional question this module
  does not decide (as in the certified BIH-0278, BIH-0280, BIH-0326 and BIH-0328). Two legal orders and no clause of
  either act by which one norm yields to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0662

/-- An election to an academic title at a higher education institution in Tuzlanski kanton. -/
structure Election where
  /-- The person is already employed at the institution in an academic title. -/
  onStaff : Bool
  /-- The election is to a higher title ('izbor u više zvanje'). -/
  higherTitle : Bool
  /-- The election is to the same title again ('reizbor'). -/
  reelection : Bool
  /-- The institution is a theological faculty or school. -/
  theological : Bool
  deriving Repr

/-- The competition on which the election is decided. -/
structure Competition where
  /-- It is announced ('objavljivanjem … konkursa'). -/
  announced : Bool
  /-- Persons outside the institution may apply on it. -/
  openToOutsiders : Bool
  deriving Repr

/-- 'javni konkurs': announced and open to anyone who meets the conditions. -/
def Competition.isPublic (c : Competition) : Prop := c.announced = true ∧ c.openToOutsiders = true

/-- 'interni konkurs': announced, and confined to the institution's own staff. -/
def Competition.isInternal (c : Competition) : Prop := c.announced = true ∧ c.openToOutsiders = false

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.' -/
def frameworkTheological : Exception Election :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- TK čl. 160 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete i visoke teološke škole.' -/
def tkTheological : Exception Election :=
  { source := tkSource "čl. 160 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 34: 'Izbor akademskog osoblja se u svim slučajevima vrši javnim konkursom'.

Conditions encoded: every election of academic staff (the situation type; 'u svim slučajevima'). Exception: čl. 65.
Compliant: the election is decided on a public competition. -/
def frameworkPublic : Norm Election Competition :=
  { source := frameworkSource "čl. 34"
    scope := fun _ => True
    exceptions := [frameworkTheological]
    deontic := .duty fun _ c => c.isPublic }

/-- TK čl. 75 st. 6: 'Izbor u više zvanje i reizbor akademskog osoblja provodi se objavljivanjem internog konkursa na
način utvrđen statutom.'

Conditions encoded: a person already on the staff (one who enters employment is under st. 1), elected to a higher title or
re-elected. Exception: čl. 160 st. 1. Compliant: the election is decided on an internal competition. -/
def tkInternal : Norm Election Competition :=
  { source := tkSource "čl. 75 st. 6"
    scope := fun s => s.onStaff = true ∧ (s.higherTitle = true ∨ s.reelection = true)
    exceptions := [tkTheological]
    deontic := .duty fun _ c => c.isInternal }

/-- Witness: a docent employed at a faculty of the University of Tuzla (a hypothetical case) whose five-year period ends
and who seeks re-election as docent. -/
def witness : Election :=
  { onStaff := true, higherTitle := false, reelection := true, theological := false }

theorem framework_applies : frameworkPublic.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

theorem tk_applies : tkInternal.applies witness := by
  refine ⟨⟨rfl, Or.inr rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact Bool.noConfusion

/-- In the witness both norms govern: the re-election of a docent is an election of academic staff, which the framework
wants decided on a public competition in all cases; the TK law wants the same re-election decided on an internal one. A
competition is open to persons outside the institution or it is not. Different legal orders and no deferring clause:
genuine. -/
theorem conflict : GenuineConflict frameworkPublic tkInternal :=
  ⟨witness, ⟨framework_applies, tk_applies,
    fun _ ⟨hp, hi⟩ => Bool.noConfusion (hp.2.symm.trans hi.2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same collision for a promotion: a docent on the staff elected associate professor. -/
theorem conflict_promotion :
    Collide frameworkPublic tkInternal { witness with higherTitle := true, reelection := false } := by
  refine ⟨⟨trivial, ?_⟩, ⟨⟨rfl, Or.inl rfl⟩, ?_⟩, fun _ ⟨hp, hi⟩ => Bool.noConfusion (hp.2.symm.trans hi.2)⟩ <;>
  · intro e he
    cases List.mem_singleton.mp he
    exact Bool.noConfusion

/-- Control: a person who enters employment is outside TK čl. 75 st. 6 (st. 1 asks for a public competition, as the
framework does). -/
theorem no_collision_new_employment :
    ¬ Collide frameworkPublic tkInternal { witness with onStaff := false } := by
  intro ⟨_, ⟨⟨h, _⟩, _⟩, _⟩
  exact Bool.noConfusion h

end BihLaw.Findings.Bih0662
