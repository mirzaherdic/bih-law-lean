import BihLaw.Defeasible

/-!
# BIH-4270: commission of three in place of the board of a secondary school (Kanton 10, Zakon o srednjem školstvu čl. 61 st. 2) vs at least 40 % of each sex (state Zakon o ravnopravnosti spolova čl. 20 st. 1, 2)

Canton: Zakon o srednjem školstvu (Narodne novine Hercegbosanske županije 12/04, 12/08;
12/08 made čl. 62 into čl. 61 and shortened the time in st. 3; the law is in force since its publication on
31 December 2004, čl. 118).
State: Zakon o ravnopravnosti spolova u Bosni i Hercegovini, official consolidated text, Službeni glasnik BiH 32/10; its čl. 20
is of 102/09. Formalized in MH-3695, with the answers given for the health boards of three (BIH-4045, BIH-4046, MH-3545).

Is čl. 20 st. 1 a duty? Yes, on its own words: after 'osigurat će i promovirati' it goes on 'Ova obaveza postoji i za sve ovlaštene
predlagače …'. St. 3 calls every shortfall discrimination, which čl. 2 st. 3 forbids; st. 4 adds a second duty 'u cilju ostvarivanja'
of the first. The reading as a duty to strive is a control (`no_collision_if_strive`).

Is the commission a body of management? It has the powers of the school board (čl. 61 st. 2), except on the director, and the
board manages the school (čl. 58 st. 1 'Organ upravljanja u srednjoj školi je školski odbor'). Its powers are temporary, at most
three months (čl. 61 st. 3). Čl. 20 makes no exception for a temporary body; if it did, nothing would collide
(`no_collision_if_temporary_exempt`).

Is there a rule that lets three members do with one third? None in the gender equality law or in the school law. The Izborni zakon
čl. 2.14 st. 1 and čl. 2.19 st. 13 have one, for election commissions and polling boards only (BIH-3812). Applied by analogy it
would end the collision (`no_collision_if_one_third`).

Why no reconciling rule decides. The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them, and
neither yields: čl. 32 st. 2 of the state law orders the other laws to be aligned with it, which is an order to lawmakers.

Modelling choices.
* 'Jedan od spolova' (čl. 20 st. 2) means each sex, so also the less represented one (BIH-3811). On the literal reading every body
  meets it (`no_collision_if_literal`).
* The share is counted in the commission itself ('u tijelima'). Counted with the director, or over all the bodies the minister appoints,
  it could be met (`no_collision_if_with_director`, `no_collision_if_over_all_bodies`).
* `enacted` is the day the law entered into force.
-/

namespace BihLaw.Findings.Bih4270

/-- Who founded the school. -/
inductive Founder where
  | canton
  | localGovernment
  | privatePerson
  deriving DecidableEq, Repr

/-- A secondary school whose board fails in its work, with the grounds of čl. 20 st. 1 of the state law. -/
structure School where
  founder : Founder
  /-- 'pravna lica s javnim ovlaštenjima' -/
  publicPowers : Bool
  /-- 'pod kontrolom države, entiteta, kantona, grada ili općine ili nad čijim radom javni organ vrši kontrolu' -/
  publicControl : Bool
  /-- The minister has dissolved the board (st. 1). -/
  dissolved : Bool
  deriving Repr

/-- What is done when the commission is appointed. -/
structure Commission where
  /-- The members by sex. -/
  women : Nat
  men : Nat
  /-- The director, who is no member. -/
  directorIsWoman : Bool
  /-- Special measures under čl. 20 st. 4 and čl. 8 are adopted. -/
  specialMeasures : Bool
  /-- Members of the other bodies the minister appoints, by sex. -/
  otherWomen : Nat
  otherMen : Nat
  deriving Repr

/-- The number of members. -/
def Commission.size (c : Commission) : Nat := c.women + c.men

/-- At least `num`/`den` of the members are women and at least as many are men. -/
def Commission.Share (num den : Nat) (c : Commission) : Prop :=
  num * c.size ≤ den * c.women ∧ num * c.size ≤ den * c.men

/-- 'Tročlano': three members. The article does not say who they are. -/
def ThreeMembers (c : Commission) : Prop :=
  c.size = 3

/-- The board has been dissolved. -/
def Due (s : School) : Prop :=
  s.dissolved = true

def schoolSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o srednjem školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article }

/-- Kanton 10, čl. 61 st. 2: "Nakon raspuštanja školskog odbora, ministar će imenovati tročlano povjerenstvo koje će imati ovlaštenja školskog odbora, osim
prava na imenovanje ili razrješenje ravnatelja."

Condition encoded: the board has been dissolved. The article does not distinguish schools by founder. -/
def commissionOfThree : Norm School Commission :=
  { source := schoolSrc "čl. 61 st. 2"
    enacted := 20041231
    scope := Due
    deontic := .duty fun _ c => ThreeMembers c }

/-- Which schools čl. 20 st. 1 binds: legal persons owned or controlled by a public authority, and those with public powers.
The minister, a 'državno tijelo' of the canton, is bound as well; the theorem does not need it. -/
def Bound (s : School) : Prop :=
  s.founder ≠ .privatePerson ∨ s.publicPowers = true ∨ s.publicControl = true

/-- State čl. 20 st. 1: "Državna tijela na svim nivoima organizacije vlasti, i tijela lokalne samouprave, … pravna lica s javnim
ovlaštenjima, pravna lica koja su u vlasništvu ili pod kontrolom države, entiteta, kantona, grada ili općine ili nad čijim radom
javni organ vrši kontrolu, osigurat će i promovirati ravnopravnu zastupljenost spolova u upravljanju, procesu odlučivanja i
predstavljanju." St. 2: "Ravnopravna zastupljenost spolova postoji u slučaju kada je jedan od spolova zastupljen najmanje u
procentu 40% u tijelima iz stava (1) ovog člana."

`content` is what the duty asks, so that the controls can read it otherwise; `es` are exceptions. -/
def equalityWith (es : List (Exception School)) (content : Commission → Prop) : Norm School Commission :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o ravnopravnosti spolova u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)", article := "čl. 20 st. 1 i 2" }
    scope := Bound
    exceptions := es
    deontic := .duty fun _ c => content c }

/-- The duty as read here: at least 40 % of each sex in the commission. -/
def fortyPercent : Norm School Commission := equalityWith [] (Commission.Share 40 100)

/-- Three members split 3 to 0 or 2 to 1, so one sex always has less than 40 %. -/
theorem three_below_forty (c : Commission) (h : c.size = 3) : ¬ c.Share 40 100 := by
  intro ⟨hw, hm⟩
  have h3 : c.women + c.men = 3 := h
  rw [h] at hw hm
  omega

/-- Every school the state law binds collides when the commission is due. -/
theorem collide_of (s : School) (hd : Due s) (hb : Bound s) : Collide commissionOfThree fortyPercent s :=
  ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hb,
    fun c hc => three_below_forty c hc.1 hc.2⟩

/-- A public school founded by the Government of the canton (čl. 9 st. 1). -/
def witness : School := ⟨.canton, false, true, true⟩

/-- The witness in words: in 2027, in a public secondary school founded by the Government of the canton (čl. 9 st. 1),
the minister dissolved the board and appoints the commission.
čl. 61 st. 2 governs it: three members. Čl. 20 of the state law governs it as a legal person owned by a
canton or municipality: at least 40 % of each sex in its management, which the commission takes over. One of three is 33.3 %, so no
commission meets both. -/
theorem conflict : GenuineConflict commissionOfThree fortyPercent :=
  ⟨witness, collide_of witness rfl (Or.inl (by decide)),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Two women and one man, with a man as director, special measures adopted, and one woman and two men in another body. -/
def twoToOne : Commission := ⟨2, 1, false, true, 1, 2⟩

theorem twoToOne_three : ThreeMembers twoToOne := by unfold ThreeMembers; decide

/-- If the two-to-one commission meets what the state law asks, nothing collides. -/
theorem no_collision_of (es : List (Exception School)) (content : Commission → Prop) (h : content twoToOne)
    (s : School) : ¬ Collide commissionOfThree (equalityWith es content) s :=
  fun hc => hc.2.2 twoToOne ⟨twoToOne_three, h⟩

/-- Each norm can be met alone; a commission of five would meet the state law with two and three. -/
theorem each_meetable : (∃ c, ThreeMembers c) ∧ ∃ c : Commission, c.size = 5 ∧ c.Share 40 100 :=
  ⟨⟨twoToOne, twoToOne_three⟩, ⟨2, 3, false, false, 0, 0⟩, by unfold Commission.Share; decide⟩

/-- With the one third of the Izborni zakon čl. 2.14 st. 1 nothing would collide. -/
theorem no_collision_if_one_third (s : School) :
    ¬ Collide commissionOfThree (equalityWith [] (Commission.Share 1 3)) s :=
  no_collision_of _ _ (by unfold Commission.Share; decide) s

/-- Nor if 'osigurat će i promovirati' asked only for special measures towards the 40 %. -/
theorem no_collision_if_strive (s : School) :
    ¬ Collide commissionOfThree (equalityWith [] (fun c => c.Share 40 100 ∨ c.specialMeasures = true)) s :=
  no_collision_of _ _ (Or.inr rfl) s

/-- Nor if 40 % of either sex, whichever, were enough. -/
theorem no_collision_if_literal (s : School) :
    ¬ Collide commissionOfThree
      (equalityWith [] (fun c => 40 * c.size ≤ 100 * c.women ∨ 40 * c.size ≤ 100 * c.men)) s :=
  no_collision_of _ _ (by decide) s

/-- Women and men at 40 % of the commission and the director together. -/
def ShareWithDirector (c : Commission) : Prop :=
  40 * (c.size + 1) ≤ 100 * (c.women + c.directorIsWoman.toNat) ∧
    40 * (c.size + 1) ≤ 100 * (c.men + (!c.directorIsWoman).toNat)

/-- Nor if the share were counted over the whole management, two of four. -/
theorem no_collision_if_with_director (s : School) :
    ¬ Collide commissionOfThree (equalityWith [] ShareWithDirector) s :=
  no_collision_of _ _ (by unfold ShareWithDirector; decide) s

/-- Women and men at 40 % of the members of all the bodies the minister appoints. -/
def ShareOverAllBodies (c : Commission) : Prop :=
  40 * (c.size + c.otherWomen + c.otherMen) ≤ 100 * (c.women + c.otherWomen) ∧
    40 * (c.size + c.otherWomen + c.otherMen) ≤ 100 * (c.men + c.otherMen)

/-- Nor if the share were counted over all those bodies together. -/
theorem no_collision_if_over_all_bodies (s : School) :
    ¬ Collide commissionOfThree (equalityWith [] ShareOverAllBodies) s :=
  no_collision_of _ _ (by unfold ShareOverAllBodies; decide) s

/-- čl. 61 st. 3 ('privremena') read as taking the commission out of the state duty. -/
def temporary : Exception School := { source := schoolSrc "čl. 61 st. 3", holds := Due }

/-- Were a temporary commission exempt from the state law, nothing would collide. -/
theorem no_collision_if_temporary_exempt (s : School) :
    ¬ Collide commissionOfThree (equalityWith [temporary] (Commission.Share 40 100)) s :=
  fun hc => hc.2.1.2 temporary (List.Mem.head _) hc.1.1

/-- Before the commission is due, čl. 61 st. 2 asks nothing. -/
theorem no_collision_if_not_due (s : School) (h : ¬ Due s) : ¬ Collide commissionOfThree fortyPercent s :=
  fun hc => h hc.1.1

end BihLaw.Findings.Bih4270
