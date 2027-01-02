import BihLaw.Defeasible

/-!
# BIH-4046: board of three in a health institution owned by a municipality or town (Tuzlanski kanton, Zakon o zdravstvenoj zaštiti čl. 60 st. 4) vs at least 40 % of each sex (state Zakon o ravnopravnosti spolova čl. 20 st. 1, 2)

Canton: Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26; 2/26 leaves čl. 60 as it
was; published 13 August 2025, in force on the eighth day after, čl. 223). 'ЈЛС' are the units of local self-government (čl. 10
st. 1); their councils appoint (čl. 60 st. 8: 'општинско/градско вијеће').
State: Zakon o ravnopravnosti spolova u Bosni i Hercegovini, official consolidated text, Službeni glasnik BiH 32/10; its čl. 20
is of 102/09. Formalized in MH-3545.

Is čl. 20 st. 1 a duty? Yes, on its own words: after 'osigurat će i promovirati' it goes on 'Ova obaveza postoji i za sve ovlaštene
predlagače …'. St. 3 calls every shortfall discrimination, which čl. 2 st. 3 forbids; st. 4 adds a second duty ('dužna su donositi
posebne mjere') 'u cilju ostvarivanja' of the first and does not replace it. The reading as a duty to strive is a control
(`no_collision_if_strive`).

Is there a rule that lets three members do with one third? None in the gender equality law or in the health law. The Izborni zakon
čl. 2.14 st. 1 and čl. 2.19 st. 13 have one, for election commissions and polling boards only (BIH-3812). Applied by analogy it
would end the collision (`no_collision_if_one_third`).

The cantonal law's own rule: čl. 60 st. 10 asks for 'равноправну заступљеност оба пола' in the boards of st. 2 and 3 and leaves out
the board of st. 4. It does not say that equal representation is not owed there, and a cantonal law cannot take a case out of a state
law. If it could, nothing would collide (`no_collision_if_exempt`).

Why no reconciling rule decides. The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them, and
neither yields: čl. 32 st. 2 of the state law orders the other laws to be aligned with it, which is an order to lawmakers.

Modelling choices.
* 'Jedan od spolova' (čl. 20 st. 2) means each sex, so also the less represented one (BIH-3811). On the literal reading every board
  meets it (`no_collision_if_literal`).
* The share is counted in the board itself ('u tijelima'). Counted over the board and the director together, two of four would do
  (`no_collision_if_with_director`).
* Situation: an institution whose board is appointed. Conduct: the board by whom each member represents and by sex, the director's
  sex, and whether special measures (čl. 20 st. 4) are taken; the last two are used by controls only.
-/

namespace BihLaw.Findings.Bih4046

/-- Who owns the health institution (čl. 49, čl. 50, čl. 60 st. 2 to 4). -/
inductive Owner where
  | federation
  | cantonsAndFederation
  | canton
  | localGovernment
  | privateOwner
  deriving DecidableEq, Repr

/-- A health institution whose board is appointed, with the grounds of čl. 20 st. 1 of the state law other than ownership. -/
structure Institution where
  owner : Owner
  /-- 'pravna lica s javnim ovlaštenjima' -/
  publicPowers : Bool
  /-- 'pod kontrolom države, entiteta, kantona, grada ili općine ili nad čijim radom javni organ vrši kontrolu' -/
  publicControl : Bool
  deriving Repr

/-- What is done when the board is appointed. -/
structure Board where
  /-- Members by whom they represent. -/
  founder : Nat
  staff : Nat
  ministry : Nat
  /-- The same members by sex. -/
  women : Nat
  men : Nat
  /-- The director, who is no member. -/
  directorIsWoman : Bool
  /-- Special measures under čl. 20 st. 4 and čl. 8 are adopted. -/
  specialMeasures : Bool
  deriving Repr

/-- The number of members. -/
def Board.size (b : Board) : Nat := b.women + b.men

/-- At least `num`/`den` of the members are women and at least as many are men. -/
def Board.Share (num den : Nat) (b : Board) : Prop :=
  num * b.size ≤ den * b.women ∧ num * b.size ≤ den * b.men

/-- Three members, one for each group, and nobody else. -/
def ThreeMembers (b : Board) : Prop :=
  b.size = 3 ∧ b.founder = 1 ∧ b.staff = 1 ∧ b.ministry = 1

def healthSrc (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о здравственој заштити Тузланског кантона",
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

/-- TK čl. 60 st. 4: "Управни одбор здравствене установе у власништву ЈЛС има три члана и чине га представници: а) оснивача - један члан,
б) стручних радника здравствене установе - један члан, ц) Министарства - један члан."

Condition encoded: an institution owned by a municipality or town. -/
def boardOfThree : Norm Institution Board :=
  { source := healthSrc "čl. 60 st. 4"
    enacted := 20250821
    scope := fun i => i.owner = .localGovernment
    deontic := .duty fun _ b => ThreeMembers b }

/-- Whom čl. 20 st. 1 binds among health institutions: legal persons owned or controlled by a public authority, and those with
public powers. -/
def Bound (i : Institution) : Prop :=
  i.owner ≠ .privateOwner ∨ i.publicPowers = true ∨ i.publicControl = true

/-- State čl. 20 st. 1: "Državna tijela na svim nivoima organizacije vlasti, i tijela lokalne samouprave, … pravna lica s javnim
ovlaštenjima, pravna lica koja su u vlasništvu ili pod kontrolom države, entiteta, kantona, grada ili općine ili nad čijim radom
javni organ vrši kontrolu, osigurat će i promovirati ravnopravnu zastupljenost spolova u upravljanju, procesu odlučivanja i
predstavljanju." St. 2: "Ravnopravna zastupljenost spolova postoji u slučaju kada je jedan od spolova zastupljen najmanje u
procentu 40% u tijelima iz stava (1) ovog člana."

`content` is what the duty asks, so that the controls can read it otherwise; `es` are exceptions. -/
def equalityWith (es : List (Exception Institution)) (content : Board → Prop) : Norm Institution Board :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o ravnopravnosti spolova u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)", article := "čl. 20 st. 1 i 2" }
    scope := Bound
    exceptions := es
    deontic := .duty fun _ b => content b }

/-- The duty as read here: at least 40 % of each sex in the board. -/
def fortyPercent : Norm Institution Board := equalityWith [] (Board.Share 40 100)

/-- Three members split 3 to 0 or 2 to 1, so one sex always has less than 40 %. -/
theorem three_below_forty (b : Board) (h : b.size = 3) : ¬ b.Share 40 100 := by
  intro ⟨hw, hm⟩
  have h3 : b.women + b.men = 3 := h
  rw [h] at hw hm
  omega

/-- Every such institution collides. -/
theorem collide_of (i : Institution) (h : i.owner = .localGovernment) : Collide boardOfThree fortyPercent i :=
  ⟨Norm.applies_of_no_exceptions rfl h,
    Norm.applies_of_no_exceptions rfl (Or.inl (by rw [h]; decide)),
    fun b hb => three_below_forty b hb.1.1 hb.2⟩

/-- A dom zdravlja founded and owned by a municipality or town. -/
def witness : Institution := { owner := .localGovernment, publicPowers := false, publicControl := true }

/-- The witness in words: in 2027 the council of a municipality or town appoints the board of the dom zdravlja it founded and
owns. čl. 60 st. 4 governs it by its owner: three members, one each for the founder, the professional staff and the cantonal
ministry. Čl. 20 of the state law governs it as a legal person owned by a town or municipality ('grada ili općine'): at least 40 % of each sex in its
management. One of three is 33.3 %, so no board meets both. -/
theorem conflict : GenuineConflict boardOfThree fortyPercent :=
  ⟨witness, collide_of witness rfl, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Two women and one man, one for each group, with a man as director and special measures adopted. -/
def twoToOne : Board := ⟨1, 1, 1, 2, 1, false, true⟩

theorem twoToOne_three : ThreeMembers twoToOne := by unfold ThreeMembers; decide

/-- If the two-to-one board meets what the state law asks, nothing collides. -/
theorem no_collision_of (es : List (Exception Institution)) (content : Board → Prop) (h : content twoToOne)
    (i : Institution) : ¬ Collide boardOfThree (equalityWith es content) i :=
  fun hc => hc.2.2 twoToOne ⟨twoToOne_three, h⟩

/-- Each norm can be met alone; a board of five meets the state law with two and three. -/
theorem each_meetable : (∃ b, ThreeMembers b) ∧ ∃ b : Board, b.size = 5 ∧ b.Share 40 100 :=
  ⟨⟨twoToOne, twoToOne_three⟩, ⟨2, 2, 1, 2, 3, false, false⟩, by unfold Board.Share; decide⟩

/-- With the one third of the Izborni zakon čl. 2.14 st. 1 nothing would collide. -/
theorem no_collision_if_one_third (i : Institution) :
    ¬ Collide boardOfThree (equalityWith [] (Board.Share 1 3)) i :=
  no_collision_of _ _ (by unfold Board.Share; decide) i

/-- Nor if 'osigurat će i promovirati' asked only for special measures towards the 40 %. -/
theorem no_collision_if_strive (i : Institution) :
    ¬ Collide boardOfThree (equalityWith [] (fun b => b.Share 40 100 ∨ b.specialMeasures = true)) i :=
  no_collision_of _ _ (Or.inr rfl) i

/-- Nor if 40 % of either sex, whichever, were enough. -/
theorem no_collision_if_literal (i : Institution) :
    ¬ Collide boardOfThree (equalityWith [] (fun b => 40 * b.size ≤ 100 * b.women ∨ 40 * b.size ≤ 100 * b.men)) i :=
  no_collision_of _ _ (by decide) i

/-- Women and men at 40 % of the board and the director together. -/
def ShareWithDirector (b : Board) : Prop :=
  40 * (b.size + 1) ≤ 100 * (b.women + b.directorIsWoman.toNat) ∧
    40 * (b.size + 1) ≤ 100 * (b.men + (!b.directorIsWoman).toNat)

/-- Nor if the share were counted over the whole management, two of four. -/
theorem no_collision_if_with_director (i : Institution) :
    ¬ Collide boardOfThree (equalityWith [] ShareWithDirector) i :=
  no_collision_of _ _ (by unfold ShareWithDirector; decide) i

/-- Čl. 60 st. 10 read a contrario, as an exception from the state duty for the board of st. 4. -/
def leftOut : Exception Institution :=
  { source := healthSrc "čl. 60 st. 10", holds := fun i => i.owner = .localGovernment }

/-- Were that exception good against the state law, nothing would collide. -/
theorem no_collision_if_exempt (i : Institution) :
    ¬ Collide boardOfThree (equalityWith [leftOut] (Board.Share 40 100)) i :=
  fun hc => hc.2.1.2 leftOut (List.Mem.head _) hc.1.1

/-- An institution that no municipality or town owns is outside čl. 60 st. 4. -/
theorem no_collision_other_owner (i : Institution) (h : i.owner ≠ .localGovernment) :
    ¬ Collide boardOfThree fortyPercent i :=
  fun hc => h hc.1.1

end BihLaw.Findings.Bih4046
