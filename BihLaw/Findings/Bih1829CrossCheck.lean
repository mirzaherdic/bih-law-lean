import BihLaw.Defeasible

/-!
# BIH-1829, cross-check (MH-1697): the census the federal police officers are measured by

Second formalization, written without reading `BihLaw.Findings.Bih1829` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1697 and the articles in `corpus/fbih/`.

* Zakon o policijskim službenicima FBiH (ZPS; 27/05, 70/08, 44/11, 13/18) čl. 4: "Struktura policijskih službenika u
  policijskom organu odražava nacionalnu strukturu stanovništva FBiH prema popisu stanovništva iz 1991. godine." The
  'policijski organ' is the Federal Police Administration (čl. 2 st. 1: "policijske službenike zaposlene u Federalnoj
  upravi policije (u daljnjem tekstu: policijski organ)").
* Zakon o unutrašnjim poslovima FBiH (ZUP; 81/14) čl. 11: "Struktura uposlenika Federalnog ministarstva i Uprave
  policije odražava nacionalnu strukturu stanovništva prema posljednjem važećem popisu stanovništva u Bosni i
  Hercegovini."

**One staffing, two measures.** The first article binds the composition of a part of the staff (the police officers of
the Police Administration), the second that of the whole (all employees of the ministry and the Administration). They can
be met together when the other employees are many enough to offset the officers. `clash_of_larger_1991_share` and
`clash_of_smaller_1991_share` say exactly when one group's share makes that impossible.

**Priority.** Čl. 4 is the narrower rule (`police_special`: only the police officers), čl. 11 the later one
(`staff_later`), so *lex specialis* and *lex posterior* point opposite ways. No clause decides: ZUP čl. 102 repeals only
the earlier ZUP (49/05, 75/13); ZUP čl. 85 st. 2 ("Policijski službenici Uprave policije ostvaruju prava, dužnosti i
odgovornosti iz radnih odnosa u skladu sa Zakonom o policijskim službenicima.") and ZPS čl. 97 (the other laws on
employment apply "ukoliko nije drugačije određeno ovim Zakonom") speak of the rights and duties of the individual
officer's employment, not of the national structure of the staff.

**Left open by the texts.**
* 'Odražava' gives no margin: `margin` is a parameter, and the lemmas hold for every margin.
* Čl. 11 does not say whose population (the Federation's or that of Bosnia and Herzegovina) it means: `lastCensus` is
  whichever is meant; the lemmas use only that its shares differ enough from those of 1991.
* The corpus holds no census results. The witness's shares are round illustrative figures, not quotations.
* If the 'posljednji važeći popis' were the 1991 census, the two measures would be one (`no_clash_if_same_census`). The
  words are not read so: ZPS names 1991, ZUP the last census.
-/

namespace BihLaw.Findings.Bih1829CrossCheck

open BihLaw

/-- The four groups' shares of a population, per thousand. -/
structure Shares where
  bosniaks : Nat
  croats : Nat
  serbs : Nat
  others : Nat
  deriving Repr, DecidableEq

/-- Head counts of the four groups in a part of the staff. -/
structure Heads where
  bosniaks : Nat
  croats : Nat
  serbs : Nat
  others : Nat
  deriving Repr, DecidableEq

def Heads.total (h : Heads) : Nat := h.bosniaks + h.croats + h.serbs + h.others

/-- The posts to be filled in the ministry and its Police Administration, and the census data in force. -/
structure Service where
  /-- police officers employed in the Federal Police Administration (ZPS čl. 2 st. 1) -/
  policeOfficers : Nat
  /-- every other employee of the ministry and the Administration (civil servants, 'namještenici', police officers in
  other units of the ministry, ZPS čl. 2 st. 2) -/
  otherEmployees : Nat
  /-- the population of the Federation by the 1991 census -/
  census1991 : Shares
  /-- the population by the last valid census in Bosnia and Herzegovina -/
  lastCensus : Shares
  /-- by how many per thousand a share may differ and the structure still 'reflect' the population -/
  margin : Nat
  deriving Repr, DecidableEq

/-- Who holds the posts, by group. -/
structure Staffing where
  officers : Heads
  rest : Heads
  deriving Repr, DecidableEq

/-- `heads` out of `total` are within `t` per thousand of the share `share`. -/
def Near (t share total heads : Nat) : Prop :=
  share * total ≤ 1000 * heads + t * total ∧ 1000 * heads ≤ (share + t) * total

/-- 'odražava nacionalnu strukturu stanovništva': every group's share of the staff is near its share of the population. -/
def Reflects (t : Nat) (pop : Shares) (total : Nat) (h : Heads) : Prop :=
  Near t pop.bosniaks total h.bosniaks ∧ Near t pop.croats total h.croats ∧
    Near t pop.serbs total h.serbs ∧ Near t pop.others total h.others

/-- The staff taken together. -/
def Staffing.all (c : Staffing) : Heads :=
  { bosniaks := c.officers.bosniaks + c.rest.bosniaks, croats := c.officers.croats + c.rest.croats
    serbs := c.officers.serbs + c.rest.serbs, others := c.officers.others + c.rest.others }

/-- The staffing fills exactly the posts of the service. -/
def Fills (s : Service) (c : Staffing) : Prop :=
  c.officers.total = s.policeOfficers ∧ c.rest.total = s.otherEmployees

/-- ZPS čl. 4 with čl. 2 st. 1 (quoted above). Condition: the Administration employs police officers. The act entered into
force on 5 May 2005 (čl. 137); no amendment touched čl. 4. -/
def policeStructure : Norm Service Staffing :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o policijskim službenicima Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 27/05, 70/08, 44/11, 13/18"
        article := "čl. 4" }
    enacted := 20050505
    scope := fun s => 0 < s.policeOfficers
    deontic := .duty fun s c => Fills s c ∧ Reflects s.margin s.census1991 s.policeOfficers c.officers }

/-- ZUP čl. 11 (quoted above). Condition: the ministry and the Administration have employees, police officers or others
('uposlenici' without distinction; čl. 85 lists civil servants, 'namještenici' and police officers). Published on
3 October 2014, in force on the eighth day (čl. 103). -/
def staffStructure : Norm Service Staffing :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine"
        gazette := "Službene novine Federacije BiH 81/14"
        article := "čl. 11" }
    enacted := 20141011
    scope := fun s => 0 < s.policeOfficers + s.otherEmployees
    deontic := .duty fun s c =>
      Fills s c ∧ Reflects s.margin s.lastCensus (s.policeOfficers + s.otherEmployees) c.all }

/-! ## Priority: two rules, opposite ways -/

theorem police_special : PrevailsBy .specialis policeStructure staffStructure := by
  refine ⟨rfl, rfl, fun t h => Nat.lt_of_lt_of_le h (Nat.le_add_right _ _), ?_⟩
  exact ⟨⟨0, 1, ⟨0, 0, 0, 0⟩, ⟨0, 0, 0, 0⟩, 0⟩, Nat.zero_lt_one, Nat.lt_irrefl 0⟩

theorem staff_later : PrevailsBy .posterior staffStructure policeStructure :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem unsettled : ¬ Settled policeStructure staffStructure ∧ ¬ Settled staffStructure policeStructure :=
  unsettled_specialis_posterior police_special staff_later

/-! ## When no staffing meets both -/

/-- A group whose 1991 share is larger (stated for the Serbs; the arithmetic is the same for each group): the officers
alone already hold more of its members than the whole staff may, when even the least number čl. 4 asks for exceeds the
most čl. 11 allows. -/
theorem clash_of_larger_1991_share (s : Service)
    (h : (s.lastCensus.serbs + s.margin) * (s.policeOfficers + s.otherEmployees) + s.margin * s.policeOfficers
      < s.census1991.serbs * s.policeOfficers) :
    Deontic.Clash policeStructure.deontic staffStructure.deontic s := by
  intro c hc
  have h₁ := hc.1.2.2.2.1.1
  have h₂ : 1000 * (c.officers.serbs + c.rest.serbs) ≤ _ := hc.2.2.2.2.1.2
  omega

/-- A group whose 1991 share is smaller: even if every other employee belonged to it, the staff would hold too few. -/
theorem clash_of_smaller_1991_share (s : Service)
    (h : (s.census1991.serbs + s.margin) * s.policeOfficers + 1000 * s.otherEmployees
        + s.margin * (s.policeOfficers + s.otherEmployees)
      < s.lastCensus.serbs * (s.policeOfficers + s.otherEmployees)) :
    Deontic.Clash policeStructure.deontic staffStructure.deontic s := by
  intro c hc
  have h₁ := hc.1.2.2.2.1.2
  have h₂ : _ ≤ 1000 * (c.officers.serbs + c.rest.serbs) + _ := hc.2.2.2.2.1.1
  have h₃ : c.rest.bosniaks + c.rest.croats + c.rest.serbs + c.rest.others = s.otherEmployees := hc.2.1.2
  omega

/-- Every service with police officers in which a group's 1991 share is so much larger is a genuine conflict. -/
theorem genuineAt_of_larger_1991_share (s : Service) (hp : 0 < s.policeOfficers)
    (h : (s.lastCensus.serbs + s.margin) * (s.policeOfficers + s.otherEmployees) + s.margin * s.policeOfficers
      < s.census1991.serbs * s.policeOfficers) :
    GenuineConflictAt policeStructure staffStructure s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hp,
      Norm.applies_of_no_exceptions rfl (Nat.lt_of_lt_of_le hp (Nat.le_add_right _ _)),
      clash_of_larger_1991_share s h⟩, unsettled⟩

/-- 600 police officers and 400 other employees; one group was 18 % of the population in 1991 and is 3 % by the last
census; a share may differ by two percentage points. Illustrative figures (see the header). -/
def witness : Service :=
  { policeOfficers := 600, otherEmployees := 400
    census1991 := ⟨520, 220, 180, 80⟩, lastCensus := ⟨700, 220, 30, 50⟩, margin := 20 }

/-- **The conflict.** In the witness čl. 4 asks for at least 96 officers of the group (16 % of 600), while čl. 11 allows at
most 50 employees of it in the whole staff (5 % of 1000). Both articles govern: the officers of the Police
Administration are employees of the Administration. -/
theorem conflict : GenuineConflict policeStructure staffStructure :=
  ⟨witness, genuineAt_of_larger_1991_share witness (by decide) (by decide)⟩

/-! ## Controls -/

/-- Each article alone can be met in the witness. -/
theorem each_meetable :
    (∃ c, Fills witness c ∧ Reflects witness.margin witness.census1991 witness.policeOfficers c.officers) ∧
    (∃ c, Fills witness c ∧
      Reflects witness.margin witness.lastCensus (witness.policeOfficers + witness.otherEmployees) c.all) := by
  refine ⟨⟨⟨⟨312, 132, 108, 48⟩, ⟨400, 0, 0, 0⟩⟩, ?_⟩, ⟨⟨⟨420, 132, 18, 30⟩, ⟨280, 88, 12, 20⟩⟩, ?_⟩⟩ <;>
    simp [Fills, Heads.total, Reflects, Near, Staffing.all, witness]

/-- With enough other employees the two are met together: 600 officers by the 1991 shares among 6000 employees. -/
theorem offset_possible :
    ∃ c, let s := { witness with otherEmployees := 5400 }
      (Fills s c ∧ Reflects s.margin s.census1991 s.policeOfficers c.officers) ∧
      (Fills s c ∧ Reflects s.margin s.lastCensus (s.policeOfficers + s.otherEmployees) c.all) := by
  refine ⟨⟨⟨312, 132, 108, 48⟩, ⟨3888, 1188, 72, 252⟩⟩, ?_⟩
  simp [Fills, Heads.total, Reflects, Near, Staffing.all, witness]

/-- If the last valid census gave the shares of 1991 the witness's service could meet both. -/
theorem no_clash_if_same_census :
    ¬ Collide policeStructure staffStructure { witness with lastCensus := witness.census1991 } := by
  intro h
  refine h.2.2 ⟨⟨312, 132, 108, 48⟩, ⟨208, 88, 72, 32⟩⟩ ?_
  simp [Fills, Heads.total, Reflects, Near, Staffing.all, witness]

end BihLaw.Findings.Bih1829CrossCheck
