import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1263, cross-check (MH-1264)

Second formalization, written without reading `BihLaw.Findings.Bih1263` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1264 and the texts of the three laws in
`corpus/canton-zapadnohercegovacki/`.

**The texts.**

* Zakon o unutarnjim poslovima (ZUP) čl. 30 st. 6: "U Ministarstvu bit će proporcionalno zastupljeni konstitutivni
  narodi i pripadnici ostalih prema popisu stanovništva iz 1991.godine sve do potpune provedbe Aneksa 7. Općeg okvirnog
  sporazuma za mir kao i nakon toga sukladno Ustavu Federacije Bosne i Hercegovine." St. 1: "Poslove i zadatke
  Ministarstva obavljaju policijski službenici, državni službenici i namještenici."
* Zakon o državnim službenicima (ZDS) čl. 2 st. 1: "Struktura državnih službenika u tijelima državne službe Županije,
  gradova i općina okvirno odražava nacionalnu strukturu stanovništva, prema posljednjem popisu stanovništva."
* Zakon o namještenicima (ZN) čl. 4 st. 1: "Struktura namještenika u tijelima državne službe u Županiji okvirno
  odražava nacionalnu strukturu stanovništva Županije, prema posljednjem popisu stanovništva."
* The Ministry is a 'tijelo državne službe' of both laws: they cover the 'tijela državne uprave' of the canton (čl. 1
  of each), and ZUP čl. 30 st. 3–4 sends the status of its civil servants and employees to them. The police are outside
  the ZDS (its čl. 5: "Ovaj Zakon se ne primjenjuje na pripadnike policije Županije").

**The model.** The situation is the staffing of one body: posts of police officers, civil servants and employees, and
each group's share of the population by the 1991 and by the last census. The conduct is how many members of each group
fill each kind of post.

**Readings.**

* ZDS čl. 2 and ZN čl. 4 are read body by body. Read over all bodies of the canton together, the other bodies could
  offset the Ministry and nothing would collide in the Ministry alone.
* ZUP čl. 30 st. 6 is read on the whole staff of the Ministry, police included. So a clash with one of the other laws
  needs a group whose 1991 share the remaining staff cannot make up (`no_staffing`). Where the police themselves follow
  the 1991 census (ŽZH Zakon o policijskim službenicima čl. 4), they offset nothing (`no_staffing_with_police_1991`).
* 'okvirno' leaves a tolerance the text does not fix: `t` percentage points, a parameter of both norms. The conflict is
  proved for every `t` below 15 in a hypothetical staffing; in general a group's two shares must differ by more than the
  tolerance.
* Census results are not in `corpus/`. The witness's shares are hypothetical; whether the real shares in this canton
  differ by more than an 'okvirno' tolerance is not checked here.

**Priority.** Three laws of one canton and rank. ZUP čl. 30 st. 6 governs one ministry until Annex 7 is implemented,
the other two every body of the civil service at any time: `specialis` points to the ZUP. Čl. 30 was written by 16/08,
published 10 November 2008 and in force the next day (its čl. 32); the ZDS and the ZN, in the same issue, entered into
force on 18 November 2008: `posterior` points to them. The rules point opposite ways. ZDS čl. 83 and ZN čl. 56 ('ako
posebnim zakonom … nije drugačije određeno') extend the laws 'shodno' to staff of other bodies and services; the
ministries are bodies of administration (ŽZH Zakon o organizaciji tijela uprave čl. 36) and are covered directly, so
`yields` is not set. If the ZUP's condition is not strictly narrower, because a ministry without civil servants is
conceivable, only `posterior` is left and the ZDS prevails (`settled_if_conditions_cross`); čl. 30 st. 1 excludes that
case.
-/

namespace BihLaw.Findings.Bih1263CrossCheck

open BihLaw

/-- The constituent peoples and the Others. -/
inductive Group where
  | bosnjaci | hrvati | srbi | ostali
  deriving DecidableEq, Repr

def total (f : Group → Nat) : Nat := f .bosnjaci + f .hrvati + f .srbi + f .ostali

/-- The body whose staff is looked at. -/
inductive Body where
  /-- the ŽZH Ministry of Internal Affairs (ZUP čl. 1) -/
  | internalAffairs
  /-- another body of the civil service of the canton, a city or a municipality -/
  | otherCivilService
  /-- not a body of the civil service -/
  | outside
  deriving DecidableEq, Repr

structure Situation where
  body : Body
  policePosts : Nat
  civilPosts : Nat
  employeePosts : Nat
  /-- shares of the population by the 1991 census, per cent -/
  share1991 : Group → Nat
  /-- shares of the population by the last census, per cent -/
  shareLast : Group → Nat

/-- Members of each group in each kind of post. -/
structure Conduct where
  police : Group → Nat
  civil : Group → Nat
  employees : Group → Nat

/-- The conduct fills the posts the situation has. -/
def Fills (s : Situation) (c : Conduct) : Prop :=
  total c.police = s.policePosts ∧ total c.civil = s.civilPosts ∧ total c.employees = s.employeePosts

/-- The whole staff is proportional to the 1991 census. -/
def Whole1991 (s : Situation) (c : Conduct) : Prop :=
  Fills s c ∧ ∀ g, (c.police g + c.civil g + c.employees g) * 100
    = s.share1991 g * (s.policePosts + s.civilPosts + s.employeePosts)

/-- `n g` members in `posts` posts reflect the last census within `t` percentage points. -/
def Broadly (t : Nat) (s : Situation) (posts : Nat) (n : Group → Nat) : Prop :=
  ∀ g, n g * 100 ≤ (s.shareLast g + t) * posts ∧ s.shareLast g * posts ≤ n g * 100 + t * posts

def zup : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o unutarnjim poslovima"
    gazette := "Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 (ispravka), 16/08, 14/16, 15/21"
    article := "čl. 30 st. 6" }

def zds : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13"
    article := "čl. 2 st. 1" }

def zn : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)"
    article := "čl. 4 st. 1" }

/-- 'sve do potpune provedbe Aneksa 7.': an open term, no body or criterion is named. The blind version had a `Bool` here;
corrected after the comparison (MH-1264). -/
def annex7Pending : OpenTerm Situation :=
  { term := "do potpune provedbe Aneksa 7.", source := zup
    decidedBy := "not named by the law; in a dispute, the court"
    why := "the law gives no criterion or body for when Annex 7 is fully implemented" }

/-- ZUP čl. 30 st. 6. Conditions: the Ministry; Annex 7 not yet fully implemented (after that the FBiH Constitution
governs, which is not encoded). No exception is written. -/
def ministry : Norm Situation Conduct :=
  { source := zup
    enacted := 20081111
    scope := fun s => s.body = .internalAffairs ∧ annex7Pending.Holds s
    deontic := .duty Whole1991 }

/-- ZDS čl. 2 st. 1. Condition: a body of the civil service of the canton, a city or a municipality (čl. 1). `t`: the
tolerance of 'okvirno'. No exception is written. -/
def civilServants (t : Nat) : Norm Situation Conduct :=
  { source := zds
    enacted := 20081118
    scope := fun s => s.body ≠ .outside
    deontic := .duty fun s c => Fills s c ∧ Broadly t s s.civilPosts c.civil }

/-- ZN čl. 4 st. 1. Condition and tolerance as in the ZDS (čl. 1). No exception is written. -/
def employees (t : Nat) : Norm Situation Conduct :=
  { source := zn
    enacted := 20081118
    scope := fun s => s.body ≠ .outside
    deontic := .duty fun s c => Fills s c ∧ Broadly t s s.employeePosts c.employees }

theorem le_total (f : Group → Nat) (g : Group) : f g ≤ total f := by
  cases g <;> simp only [total] <;> omega

/-- The general collision with the ZDS: a group whose 1991 share of all posts is more than its tolerated share of the
civil servants' posts and all other posts together. -/
theorem no_staffing (t : Nat) (s : Situation) (g : Group)
    (hx : (s.shareLast g + t) * s.civilPosts + (s.policePosts + s.employeePosts) * 100
      < s.share1991 g * (s.policePosts + s.civilPosts + s.employeePosts)) (c : Conduct) :
    ¬ (Whole1991 s c ∧ Fills s c ∧ Broadly t s s.civilPosts c.civil) := by
  intro ⟨⟨⟨hp, _, he⟩, hw⟩, _, hb⟩
  have h1 := hw g
  have h2 := (hb g).1
  have h3 := le_total c.police g
  have h4 := le_total c.employees g
  omega

/-- With the police at the 1991 shares too, the clash with the two laws together needs only a group whose 1991 share is
above its last-census share by more than the tolerance, whatever the numbers of posts. -/
theorem no_staffing_with_police_1991 (t : Nat) (s : Situation) (g : Group)
    (hx : s.shareLast g + t < s.share1991 g) (hpos : 0 < s.civilPosts + s.employeePosts) (c : Conduct)
    (hpolice : c.police g * 100 = s.share1991 g * s.policePosts) :
    ¬ (Whole1991 s c ∧ Broadly t s s.civilPosts c.civil ∧ Broadly t s s.employeePosts c.employees) := by
  intro ⟨⟨_, hw⟩, hb, he⟩
  have h1 := hw g
  have h2 := (hb g).1
  have h3 := (he g).1
  have h4 : (s.shareLast g + t) * (s.civilPosts + s.employeePosts)
      < s.share1991 g * (s.civilPosts + s.employeePosts) := Nat.mul_lt_mul_of_pos_right hx hpos
  rw [Nat.mul_add, Nat.mul_add] at h4
  rw [Nat.mul_add, Nat.mul_add] at h1
  omega

/-- A hypothetical Ministry: 10 police officers, 80 civil servants, 10 employees; the Bosniaks 40 % by 1991 and 10 %
by the last census, the Croats 60 % and 90 %. -/
def witness : Situation :=
  { body := .internalAffairs
    policePosts := 10, civilPosts := 80, employeePosts := 10
    share1991 := fun | .bosnjaci => 40 | .hrvati => 60 | _ => 0
    shareLast := fun | .bosnjaci => 10 | .hrvati => 90 | _ => 0 }

/-- The same with 10 civil servants and 80 employees. -/
def witnessEmployees : Situation := { witness with civilPosts := 10, employeePosts := 80 }

/-- Each article alone can be met in the witness. -/
theorem ministry_satisfiable : ∃ c, Whole1991 witness c :=
  ⟨⟨fun | .bosnjaci => 4 | .hrvati => 6 | _ => 0, fun | .bosnjaci => 32 | .hrvati => 48 | _ => 0,
     fun | .bosnjaci => 4 | .hrvati => 6 | _ => 0⟩, ⟨rfl, rfl, rfl⟩, fun g => by cases g <;> rfl⟩

theorem civilServants_satisfiable : ∃ c, Fills witness c ∧ Broadly 0 witness witness.civilPosts c.civil :=
  ⟨⟨fun | .hrvati => 10 | _ => 0, fun | .bosnjaci => 8 | .hrvati => 72 | _ => 0, fun | .hrvati => 10 | _ => 0⟩,
   ⟨rfl, rfl, rfl⟩, fun g => by cases g <;> decide⟩

/-- `specialis` points to the ZUP, `posterior` to the later law, so neither is settled. -/
theorem unsettled_civil (t : Nat) :
    ¬ Settled ministry (civilServants t) ∧ ¬ Settled (civilServants t) ministry := by
  refine unsettled_specialis_posterior ⟨rfl, rfl, ?_, ?_⟩ ⟨rfl, rfl, ?_, by decide, (by show (20081111 : Nat) < 20081118; decide)⟩
  · intro s hs h
    rw [hs.1] at h
    cases h
  · exact ⟨{ witness with body := .otherCivilService }, (by intro h; cases h), fun h => by cases h.1⟩
  · simp [ministry, civilServants, zup, zds]

theorem unsettled_employees (t : Nat) :
    ¬ Settled ministry (employees t) ∧ ¬ Settled (employees t) ministry := by
  refine unsettled_specialis_posterior ⟨rfl, rfl, ?_, ?_⟩ ⟨rfl, rfl, ?_, by decide, (by show (20081111 : Nat) < 20081118; decide)⟩
  · intro s hs h
    rw [hs.1] at h
    cases h
  · exact ⟨{ witness with body := .otherCivilService }, (by intro h; cases h), fun h => by cases h.1⟩
  · simp [ministry, employees, zup, zn]

/-- The Ministry of the witness, Annex 7 not fully implemented. ZUP čl. 30 st. 6 needs 40 Bosniaks among its 100
staff. The police and the employees can be at most 20 of them, so at least 20 of the 80 civil servants (25 %) must be
Bosniaks; ZDS čl. 2 st. 1 wants about 10 %. With any tolerance under 15 points no staffing meets both. -/
theorem conflict (t : Nat) (ht : t < 15) (h7 : Determined [annex7Pending] witness) :
    GenuineConflict ministry (civilServants t) := by
  refine ⟨witness, ⟨⟨⟨rfl, h7 _ (List.Mem.head _)⟩, by intro x hx; cases hx⟩,
    ⟨(by intro h; cases h), by intro x hx; cases hx⟩, ?_⟩, unsettled_civil t⟩
  intro c
  refine no_staffing t witness .bosnjaci ?_ c
  simp only [witness]
  omega

/-- The same against ZN čl. 4 st. 1, with 80 employees and 10 civil servants. -/
theorem conflict_employees (t : Nat) (ht : t < 15) (h7 : Determined [annex7Pending] witnessEmployees) :
    GenuineConflict ministry (employees t) := by
  refine ⟨witnessEmployees, ⟨⟨⟨rfl, h7 _ (List.Mem.head _)⟩, by intro x hx; cases hx⟩,
    ⟨(by intro h; cases h), by intro x hx; cases hx⟩, ?_⟩, unsettled_employees t⟩
  intro c ⟨⟨⟨hp, hc, _⟩, hw⟩, _, hb⟩
  have h1 := hw .bosnjaci
  have h2 := (hb .bosnjaci).1
  have h3 := le_total c.police .bosnjaci
  have h4 := le_total c.civil .bosnjaci
  simp only [witnessEmployees, witness] at h1 h2 hp hc
  omega

/-- The ZDS norm with a condition the ZUP does not share: the body has civil servants. -/
def civilServantsIfAny (t : Nat) : Norm Situation Conduct :=
  { civilServants t with scope := fun s => s.body ≠ .outside ∧ 0 < s.civilPosts }

/-- Control: if a ministry without civil servants is a case of ZUP čl. 30 st. 6, the conditions cross, only `posterior`
orders the laws, and the ZDS is settled over the ZUP. -/
theorem settled_if_conditions_cross (t : Nat)
    (h7 : Determined [annex7Pending] { witness with civilPosts := 0 }) : Settled (civilServantsIfAny t) ministry := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, ?_, by decide, (by show (20081111 : Nat) < 20081118; decide)⟩, ?_⟩
  · simp [ministry, civilServantsIfAny, civilServants, zup, zds]
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 { witness with civilPosts := 0 } ⟨rfl, h7 _ (List.Mem.head _)⟩
    exact Nat.lt_irrefl 0 h.2
  | posterior =>
    have h : (20081118 : Nat) < 20081111 := hp.2.2.2.2
    omega
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- Control added after the comparison (MH-1264): if ZDS čl. 2 st. 1 measures the civil servants of all the canton's bodies
together, the Ministry of the witness can follow the 1991 census while the 320 civil servants of the other bodies bring
the whole to the last census exactly. Nothing collides on that reading. -/
theorem met_if_measured_together : ∃ (c : Conduct) (rest : Group → Nat), Whole1991 witness c ∧ total rest = 320 ∧
    ∀ g, (c.civil g + rest g) * 100 = witness.shareLast g * (witness.civilPosts + 320) :=
  ⟨⟨fun | .bosnjaci => 4 | .hrvati => 6 | _ => 0, fun | .bosnjaci => 32 | .hrvati => 48 | _ => 0,
     fun | .bosnjaci => 4 | .hrvati => 6 | _ => 0⟩, fun | .bosnjaci => 8 | .hrvati => 312 | _ => 0,
   ⟨⟨rfl, rfl, rfl⟩, fun g => by cases g <;> rfl⟩, rfl, fun g => by cases g <;> rfl⟩

end BihLaw.Findings.Bih1263CrossCheck
