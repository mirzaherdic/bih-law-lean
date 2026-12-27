import BihLaw.Defeasible

/-!
# BIH-3783: judge on a municipal election commission: may be a member (Izborni zakon BiH čl. 2.12 st. 4) vs no other public function (Zakon o VSTV čl. 82 st. 5)

Formalized in MH-2477.

Izborni zakon Bosne i Hercegovine (technical consolidated text of May 2024):
* čl. 2.12 st. 4: 'Član općinske izborne komisije može biti predsjednik ili sudija redovnog suda, pravobranilac, sekretar općinskog vijeća, … osobe profesionalno
  zaposlene u općinskim organima uprave i druge osobe, ako ispunjavaju uvjete određene članom 2.2 ovog zakona, a nemaju smetnji iz člana 2.3. ovog zakona.'
* čl. 2.2 st. 1, 2: 'lice sa pravom glasa', 's odgovarajućom stručnom spremom i iskustvom u provođenju izbora'.
* čl. 2.12 st. 7: no representative of a political subject, nobody sentenced to six months or more.

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (unofficial consolidated text of January 2025):
* čl. 82 st. 5: 'Sudija ili tužilac ne smije vršiti bilo kakvu drugu javnu funkciju, izuzev funkcije u pravosudnim organima, kada je to zakonom propisano.'
* čl. 85 st. 1, 4: the Council gives a binding opinion on whether an activity is compatible with the office.

**Open term.** Whether membership of the commission is a 'javna funkcija' the law does not say. For it: the commission carries out elections, its members are appointed
by the municipal council for seven years with a monthly payment (čl. 2.4, 2.12 st. 5, 9). A hypothesis of the theorem. If it is none, nothing collides
(`no_collision_if_not_public_function`).

**'kada je to zakonom propisano'** stands after, and is read with, the exception for judicial bodies. Read with the whole ban, the election law is the law that provides,
and nothing collides (`no_collision_if_any_law_may_allow`).

**Priority: the result depends on how čl. 2.12 st. 4 is read.** Čl. 82 was rewritten by 63/23, in force 23. 9. 2023 (applied from the end of the 90th day after). The
words on judges in čl. 2.12 st. 4 are older: 23/01 named only the 'predsjednik redovnog suda', 24/06 čl. 25 put in 'ili sudija' (published 3. 4. 2006, in force on the eighth day;
Central Election Commission's copy, read in MH-2561), and 24/24 čl. 18 only put 'pravobranilac,' after them (act page on sluzbenilist.ba, read in MH-2477). So the ban is the
later rule.
* The paragraph names judges by their office. As a rule for them it is strictly narrower than the ban, which covers every judge and prosecutor: the earlier special
  rule meets the later general one, and nothing settles the pair (`conflict`). Taken so here, since the ban meets only this limb.
* As one rule on everybody who may be a member, 'i druge osobe' included, its conditions cross with the ban's, and the later ban prevails
  (`settled_if_one_rule_for_all`).
* Read as saying who is eligible, with each profession's bans left in force, it allows nothing the ban forbids (`no_collision_eligibility`, as in BIH-1539).
-/

namespace BihLaw.Findings.Bih3783

open BihLaw

inductive Post where
  /-- 'predsjednik ili sudija redovnog suda' -/
  | regularJudge
  | prosecutor
  /-- 'pravobranilac', 'sekretar', municipal staff, 'druge osobe' -/
  | other
  deriving DecidableEq, Repr

/-- A person who may be appointed to a municipal election commission. -/
structure Person where
  post : Post
  /-- čl. 2.2 st. 1. -/
  rightToVote : Bool
  /-- čl. 2.2 st. 2. -/
  qualified : Bool
  /-- An obstacle of čl. 2.3. -/
  obstacle : Bool
  /-- čl. 2.12 st. 7. -/
  barred : Bool
  deriving Repr

inductive Conduct where
  | serves
  | doesNotServe
  deriving DecidableEq, Repr

def electionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article := article }

def councilSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article := "čl. 82 st. 5" }

/-- Whether membership of the commission is a public function in the sense of the ban. -/
def publicFunction : OpenTerm Person :=
  { term := "javnu funkciju"
    source := councilSource
    decidedBy := "the High Judicial and Prosecutorial Council by its binding opinion (čl. 85 st. 4)"
    why := "the law does not define a public function and does not mention election commissions" }

/-- čl. 2.12 st. 7. -/
def barredException : Exception Person :=
  { source := electionSource "čl. 2.12 st. 7", holds := fun p => p.barred = true }

/-- čl. 2.2 and 2.3. -/
def Fit (p : Person) : Prop := p.rightToVote = true ∧ p.qualified = true ∧ p.obstacle = false

/-- čl. 2.12 st. 4 for the judges it names. Allowed: to serve, or not to. `enacted`: 24/06, whose čl. 25 put in
'ili sudija' (corrected in MH-2561 from the date of 23/01, which named the president only). -/
def judgeMayServe : Norm Person Conduct :=
  { source := electionSource "čl. 2.12 st. 4"
    enacted := 20060411
    scope := fun p => p.post = .regularJudge ∧ Fit p
    exceptions := [barredException]
    deontic := .permission fun _ _ => True }

/-- čl. 82 st. 5 (quoted above). A municipal election commission is no judicial body, so the exception does not reach it. `enacted`: 63/23, which rewrote the
article (published 15. 9. 2023, in force on the eighth day). -/
def noOtherPublicFunction : Norm Person Conduct :=
  { source := councilSource
    enacted := 20230923
    scope := fun p => p.post = .regularJudge ∨ p.post = .prosecutor
    deontic := .duty fun p c => publicFunction.Holds p → c = .doesNotServe }

/-- A judge of a municipal court, a voter with the qualification and electoral experience asked for and no obstacle. -/
def witness : Person := { post := .regularJudge, rightToVote := true, qualified := true, obstacle := false, barred := false }

theorem state_applies : judgeMayServe.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.false_ne_true h
  | tail _ h => cases h

theorem unsettled : ¬ Settled judgeMayServe noOtherPublicFunction ∧ ¬ Settled noOtherPublicFunction judgeMayServe :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => Or.inl h.1, { witness with post := .prosecutor }, Or.inr rfl, fun h => Post.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- If membership of the commission is held to be a public function, the election law allows the judge to serve and the later ban forbids it. -/
theorem conflict (h : Determined [publicFunction] witness) : GenuineConflict judgeMayServe noOtherPublicFunction :=
  ⟨witness, ⟨state_applies, Norm.applies_of_no_exceptions rfl (Or.inl rfl), .serves, trivial,
    fun hd => Conduct.noConfusion (hd (h _ (List.Mem.head _)))⟩, unsettled⟩

/-- Control: if membership is no public function, nothing collides. -/
theorem no_collision_if_not_public_function (p : Person) (h : ¬ publicFunction.Holds p) : ¬ Collide judgeMayServe noOtherPublicFunction p :=
  fun ⟨_, _, _, _, hn⟩ => hn fun hh => absurd hh h

/-- 'kada je to zakonom propisano' read with the whole ban: čl. 2.12 st. 4 is such a law. -/
def allowedByLaw : Exception Person :=
  { source := councilSource, holds := fun p => judgeMayServe.applies p }

theorem no_collision_if_any_law_may_allow (p : Person) :
    ¬ Collide judgeMayServe { noOtherPublicFunction with exceptions := [allowedByLaw] } p :=
  fun ⟨ha, hb, _⟩ => hb.2 allowedByLaw (List.Mem.head _) ha

/-- čl. 2.12 st. 4 read as saying only who is eligible. -/
def eligibleOnly : Norm Person Conduct :=
  { judgeMayServe with deontic := .permission fun p c => publicFunction.Holds p → c = .doesNotServe }

theorem no_collision_eligibility (p : Person) : ¬ Collide eligibleOnly noOtherPublicFunction p :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp

/-- čl. 2.12 st. 4 as one rule for everybody who may be a member. -/
def anyoneMayServe : Norm Person Conduct := { judgeMayServe with scope := Fit }

/-- Control: on that reading the conditions cross and the later ban prevails. -/
theorem settled_if_one_rule_for_all : Settled noOtherPublicFunction anyoneMayServe := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis =>
    have := h.2.2.1 { witness with post := .other } ⟨rfl, rfl, rfl⟩
    cases this with
    | inl h => exact Post.noConfusion h
    | inr h => exact Post.noConfusion h
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior => revert h; simp [PrevailsBy, SameOrder, StateConstitutionOver, anyoneMayServe, judgeMayServe, noOtherPublicFunction, electionSource, councilSource, Rank.Above]
  | express => revert h; simp [PrevailsBy, anyoneMayServe, judgeMayServe, noOtherPublicFunction]

end BihLaw.Findings.Bih3783
