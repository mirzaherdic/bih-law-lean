import BihLaw.Defeasible

/-!
# BIH-4276: commission of three in place of the board of a secondary school (Zapadnohercegovački kanton, Zakon o odgoju i obrazovanju u srednjoj školi čl. 103 st. 2) vs at least 40 % of each sex (state Zakon o ravnopravnosti spolova čl. 20 st. 1–3)

Canton: Zakon o odgoju i obrazovanju u srednjoj školi (Narodne novine Županije Zapadnohercegovačke 20/17, 11/24, 13/24 (ispravka)).
The powers last until a new board is elected, at most six months (st. 3).
State: Zakon o ravnopravnosti spolova u Bosni i Hercegovini, official consolidated text, Službeni glasnik BiH 32/10.
Formalized in MH-3696. The legal question is that of BIH-4045 and BIH-4046 (health boards of three), and the answer is the same.

Is čl. 20 st. 1 a duty? Yes, on its own words: after 'osigurat će i promovirati' it goes on 'Ova obaveza postoji i za sve ovlaštene
predlagače …'. St. 3 calls every shortfall discrimination, which čl. 2 st. 3 forbids; st. 4 adds a second duty ('dužna su donositi
posebne mjere') 'u cilju ostvarivanja' of the first and does not replace it. The reading as a duty to strive is a control
(`no_collision_if_strive`).

Is the commission a body the 40 % is asked of? It has the powers of the school board, so it manages a school, a legal person owned or
controlled by the canton or a municipality, and it decides ('u upravljanju, procesu odlučivanja'); the minister who appoints it is a
body of the executive. Čl. 20 makes no exception for a temporary body.

Is there a rule that lets three members do with one third? None in the gender equality law or in the school law. The Izborni zakon
čl. 2.14 st. 1 has one, for election commissions only (BIH-3812). Applied by analogy it would end the collision
(`no_collision_if_one_third`). The cantonal law asks the board of five to respect 'načelo ravnopravnosti spolova' (čl. 102 st. 13) and is silent on the commission.
That silence is no exception from the state law; if it were one, nothing would collide (`no_collision_if_exempt`).

Why no reconciling rule decides. The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them, and
neither yields: čl. 32 st. 2 of the state law orders the other laws to be aligned with it, which is an order to lawmakers.

Modelling choices.
* 'Jedan od spolova' (čl. 20 st. 2) means each sex, so also the less represented one (BIH-3811). On the literal reading every
  commission meets it (`no_collision_if_literal`).
* The share is counted in the commission itself ('u tijelima'). Counted with the head of the school, two of four would do
  (`no_collision_if_with_head`); so would the share over all the commissions the minister appoints (`no_collision_if_over_all`).
* Situation: a school and the state of its board. Conduct: the commission by sex, and facts used by controls only (the sex of the
  head of the school, the members of other commissions, special measures under čl. 20 st. 4).
-/

namespace BihLaw.Findings.Bih4276

inductive Founder where
  | canton
  | localGovernment
  | privateFounder
  deriving DecidableEq, Repr

/-- A secondary school of the canton and the state of its board, with the grounds of čl. 20 st. 1 of the state law. -/
structure School where
  founder : Founder
  /-- 'pravna lica s javnim ovlaštenjima' -/
  publicPowers : Bool
  /-- 'pod kontrolom … kantona, grada ili općine ili nad čijim radom javni organ vrši kontrolu' -/
  publicControl : Bool
  /-- The minister has dissolved (dismissed) the whole board. -/
  boardDismissed : Bool
  /-- The term of the board has ended. -/
  termExpired : Bool
  newBoardAppointed : Bool
  deriving Repr

/-- What is done when the commission is appointed. -/
structure Commission where
  women : Nat
  men : Nat
  /-- The head of the school ('ravnatelj'), who is no member. -/
  headIsWoman : Bool
  /-- Members of the other commissions the minister appoints. -/
  otherWomen : Nat
  otherMen : Nat
  /-- Special measures under čl. 20 st. 4 and čl. 8 are adopted. -/
  specialMeasures : Bool
  deriving Repr

def Commission.size (c : Commission) : Nat := c.women + c.men

/-- At least `num`/`den` of the members are women and at least as many are men. -/
def Commission.Share (num den : Nat) (c : Commission) : Prop :=
  num * c.size ≤ den * c.women ∧ num * c.size ≤ den * c.men

/-- When čl. 103 st. 2 has a commission appointed. -/
def CommissionDue (s : School) : Prop :=
  (s.boardDismissed = true ∨ s.termExpired = true) ∧ s.newBoardAppointed = false

/-- Zapadnohercegovački kanton čl. 103 st. 2: "Nakon razrješenja školskog odbora ili u slučaju isteka mandata školskog odbora, a u slučaju da novi nije imenovan, ministar
imenuje tročlano povjerenstvo, koje ima ovlaštenja školskog odbora, osim prava na davanje prijedloga za imenovanje ili
razrješenje ravnatelja."

Conditions encoded: the whole board is dismissed, or its term has ended, and no new one is appointed ('ako novi nije imenovan', read with both cases). -/
def commissionOfThree : Norm School Commission :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o odgoju i obrazovanju u srednjoj školi",
        gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24, 13/24 (ispravka)", article := "čl. 103 st. 2" }
    scope := CommissionDue
    deontic := .duty fun _ c => c.size = 3 }

/-- Whom čl. 20 st. 1 binds among schools: those owned or controlled by a public authority, and those with public powers. -/
def Bound (s : School) : Prop :=
  s.founder ≠ .privateFounder ∨ s.publicPowers = true ∨ s.publicControl = true

/-- State čl. 20 st. 1: "Državna tijela na svim nivoima organizacije vlasti, i tijela lokalne samouprave, uključujući zakonodavnu,
izvršnu i sudsku vlast, … pravna lica s javnim ovlaštenjima, pravna lica koja su u vlasništvu ili pod kontrolom države, entiteta,
kantona, grada ili općine ili nad čijim radom javni organ vrši kontrolu, osigurat će i promovirati ravnopravnu zastupljenost spolova
u upravljanju, procesu odlučivanja i predstavljanju." St. 2: "Ravnopravna zastupljenost spolova postoji u slučaju kada je jedan od
spolova zastupljen najmanje u procentu 40% u tijelima iz stava (1) ovog člana." St. 3: "Diskriminacijom po osnovu spola smatra se
situacija kada ne postoji ravnopravna zastupljenost iz stava (2) ovog člana."

`content` is what the duty asks, so that the controls can read it otherwise; `es` are exceptions. -/
def equalityWith (content : Commission → Prop) (es : List (Exception School) := []) : Norm School Commission :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o ravnopravnosti spolova u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)", article := "čl. 20 st. 1–3" }
    scope := Bound
    exceptions := es
    deontic := .duty fun _ c => content c }

/-- The duty as read here: at least 40 % of each sex in the commission. -/
def fortyPercent : Norm School Commission := equalityWith (Commission.Share 40 100)

/-- Three members split 3 to 0 or 2 to 1, so one sex always has less than 40 %. -/
theorem three_below_forty (c : Commission) (h : c.size = 3) : ¬ c.Share 40 100 := by
  intro ⟨hw, hm⟩
  have h3 : c.women + c.men = 3 := h
  rw [h] at hw hm
  omega

/-- Every appointment of such a commission in a school the state law binds collides. -/
theorem collide_of (s : School) (hd : CommissionDue s) (hb : Bound s) : Collide commissionOfThree fortyPercent s :=
  ⟨Norm.applies_of_no_exceptions rfl hd, Norm.applies_of_no_exceptions rfl hb,
    fun c hc => three_below_forty c hc.1 hc.2⟩

/-- A public school founded by the canton whose board has been dismissed. -/
def witness : School :=
  { founder := .canton, publicPowers := true, publicControl := true,
    boardDismissed := true, termExpired := false, newBoardAppointed := false }

theorem witness_due : CommissionDue witness := by unfold CommissionDue; decide

theorem witness_bound : Bound witness := Or.inr (Or.inl rfl)

/-- The witness in words: in 2027 the minister dismisses the whole board of a public school founded by the canton, no new one is appointed, and
the minister appoints the commission.
Čl. 103 st. 2 governs it: exactly three members. Čl. 20 of the state law governs it too, since the commission manages a school owned
by the canton: at least 40 % of each sex. One of three is 33.3 %, so no commission meets both. -/
theorem conflict : GenuineConflict commissionOfThree fortyPercent :=
  ⟨witness, collide_of witness witness_due witness_bound,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- Two women and one man; a man heads the school, another commission has one woman and two men, special measures are adopted. -/
def twoToOne : Commission := ⟨2, 1, false, 1, 2, true⟩

/-- If the two-to-one commission meets what the state law asks, nothing collides. -/
theorem no_collision_of (content : Commission → Prop) (h : content twoToOne) (s : School) :
    ¬ Collide commissionOfThree (equalityWith content) s :=
  fun hc => hc.2.2 twoToOne ⟨rfl, h⟩

/-- Each norm can be met alone; five members meet the state law with two and three. -/
theorem each_meetable : (∃ c : Commission, c.size = 3) ∧ ∃ c : Commission, c.size = 5 ∧ c.Share 40 100 :=
  ⟨⟨twoToOne, rfl⟩, ⟨2, 3, false, 0, 0, false⟩, by unfold Commission.Share; decide⟩

/-- With the one third of the Izborni zakon čl. 2.14 st. 1 nothing would collide. -/
theorem no_collision_if_one_third (s : School) :
    ¬ Collide commissionOfThree (equalityWith (Commission.Share 1 3)) s :=
  no_collision_of _ (by unfold Commission.Share; decide) s

/-- Nor if 'osigurat će i promovirati' asked only for special measures towards the 40 %. -/
theorem no_collision_if_strive (s : School) :
    ¬ Collide commissionOfThree (equalityWith (fun c => c.Share 40 100 ∨ c.specialMeasures = true)) s :=
  no_collision_of _ (Or.inr rfl) s

/-- Nor if 40 % of either sex, whichever, were enough. -/
theorem no_collision_if_literal (s : School) :
    ¬ Collide commissionOfThree (equalityWith (fun c => 40 * c.size ≤ 100 * c.women ∨ 40 * c.size ≤ 100 * c.men)) s :=
  no_collision_of _ (by decide) s

/-- Women and men at 40 % of the commission and the head of the school together. -/
def ShareWithHead (c : Commission) : Prop :=
  40 * (c.size + 1) ≤ 100 * (c.women + c.headIsWoman.toNat) ∧
    40 * (c.size + 1) ≤ 100 * (c.men + (!c.headIsWoman).toNat)

/-- Nor if the share were counted with the head of the school, two of four. -/
theorem no_collision_if_with_head (s : School) :
    ¬ Collide commissionOfThree (equalityWith ShareWithHead) s :=
  no_collision_of _ (by unfold ShareWithHead; decide) s

/-- Women and men at 40 % of all the commissions the minister appoints, taken together. -/
def ShareOverAll (c : Commission) : Prop :=
  40 * (c.size + c.otherWomen + c.otherMen) ≤ 100 * (c.women + c.otherWomen) ∧
    40 * (c.size + c.otherWomen + c.otherMen) ≤ 100 * (c.men + c.otherMen)

/-- Nor if the share were counted over all those commissions, three of six. -/
theorem no_collision_if_over_all (s : School) :
    ¬ Collide commissionOfThree (equalityWith ShareOverAll) s :=
  no_collision_of _ (by unfold ShareOverAll; decide) s

/-- Čl. 102 st. 13 ('Sastav školskog odbora mora … poštivati načelo ravnopravnosti spolova') read a contrario, as an exception from the
state duty for the commission. -/
def leftOut : Exception School :=
  { source := { commissionOfThree.source with article := "čl. 102 st. 13" }, holds := CommissionDue }

/-- Were that exception good against the state law, nothing would collide. -/
theorem no_collision_if_exempt (s : School) :
    ¬ Collide commissionOfThree (equalityWith (Commission.Share 40 100) [leftOut]) s :=
  fun hc => hc.2.1.2 leftOut (List.Mem.head _) hc.1.1

/-- While the board is in office there is no commission and no collision. -/
theorem no_collision_board_in_office (s : School) (hd : s.boardDismissed = false) (ht : s.termExpired = false) :
    ¬ Collide commissionOfThree fortyPercent s := by
  intro hc
  have h : CommissionDue s := hc.1.1
  simp [CommissionDue, hd, ht] at h

/-- A private school without public powers or control is outside čl. 20 st. 1. -/
theorem no_collision_unbound (s : School) (h : ¬ Bound s) : ¬ Collide commissionOfThree fortyPercent s :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih4276
