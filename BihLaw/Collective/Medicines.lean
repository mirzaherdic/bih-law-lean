import BihLaw.Collective.Composition

/-!
# BihLaw.Collective.Medicines: joint compliance of the composition rules of the medicines Agency's bodies and of the FBiH examination commission (MH-647)

MH-644 deferred the joint-compliance search on these composition rules to MH-647. Each body is asked, as in the
corpus pilot (`BihLaw.Collective.Composition`, `docs/collective.md`): **can one composition meet all of its
composition rules at once?** Every body below can; each theorem gives the witness. Nothing here is a finding; no
finding kind uses `JointlyCompliable` (`docs/collective.md`, "Recording").

Texts read (all in `corpus/`):

* **Expert Council of the Agency**: state Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08)
  čl. 15 st. 1 (seven members), st. 2–3 (appointed by the Council of Ministers on a proposal holding three
  candidates from each entity and one from the Brčko District), st. 6 (it decides with at least five members
  present, by a majority of four votes, among which 'moraju biti zastupljeni glasovi po jednog predstavnika iz oba
  entiteta i iz svakog konstitutivnog naroda').
* **Commissions of the Agency** (same law): čl. 23 st. 3 (medicines: 15 members, the entity ministries of health
  propose seven each, the Brčko health department one), čl. 24 st. 2 (clinical trials: 7 = 3 + 3 + 1), čl. 25
  st. 3 (medical devices: 9 = 4 + 4 + 1), čl. 26 st. 2 (pharmacopoeia: 7 members; the entity ministries one each,
  the Brčko department one, 'Farmaceutski fakulteti entiteta predlažu po jednog člana', the Agency's control
  laboratory two).
* **FBiH examination commission**: Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva,
  elektrotehnike, mašinstva i saobraćaja (Službene novine Federacije BiH 41/18, 77/19, 1/22, 76/22) čl. 10 st. 2
  (a chairman and three members) and čl. 11 st. 1 (chairman and members appointed from masters or graduate
  engineers of the commission's field and masters or graduate lawyers).

Readings:

* čl. 15 st. 2–3: the Council of Ministers appoints the members from the proposal, and the proposal of three
  candidates from each entity and one from Brčko fills the seven seats of st. 1, so the Council has three members
  from each entity and one from Brčko (`council15_3`). Read so, st. 1 and st. 3 agree (7 = 3 + 3 + 1).
* čl. 15 st. 6, strict reading: the votes of a decision include at least one member from each entity and at least
  one member of each constituent people (`decides`); the four votes and the five present are floors. Who belongs to
  which people is a fact of the composition, which no rule of the law fixes.
* čl. 26 st. 2 'Farmaceutski fakulteti entiteta predlažu po jednog člana' is read as one member from the
  pharmacy faculties of each entity (two in all), so the proposers' members add up to seven. Read as one member
  from each faculty, the rules can be met together exactly when the entities have two pharmacy faculties in all
  (`pharmacopoeia_perFaculty_iff`): how many there are is a fact outside the corpus.
* 41/18 čl. 11 st. 1 is read strictly as requiring at least one engineer of the field and at least one lawyer on
  the commission (it may also be read as only limiting from whom members are chosen; the witness meets both).
-/

namespace BihLaw.Collective.Medicines

open BihLaw BihLaw.Collective BihLaw.Collective.Composition

def zlms (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o lijekovima i medicinskim sredstvima",
    gazette := "Službeni glasnik BiH 58/08", article }

/-! ## Expert Council (čl. 15) -/

/-- Where a member comes from (čl. 15 st. 2–3). -/
inductive Origin where
  | fbih
  | rs
  | brcko
  deriving DecidableEq, Repr

/-- One seat of the Expert Council: where its member comes from, the member's group (`Group` of the corpus
pilot: the three constituent peoples and the Others), and, for one decision, whether the member is present and
votes for it. -/
structure Seat where
  origin : Origin
  group : Group
  present : Bool
  votes : Bool
  deriving DecidableEq, Repr

/-- The conduct: the Council's seven seats and one decision taken by it. -/
structure Council where
  seats : List Seat

def Council.from (c : Council) (o : Origin) : Nat := c.seats.countP (fun m => m.origin == o)

def Council.votesFrom (c : Council) (o : Origin) : Nat := c.seats.countP (fun m => m.votes && m.origin == o)

def Council.votesOf (c : Council) (g : Group) : Nat := c.seats.countP (fun m => m.votes && m.group == g)

/-- čl. 15 st. 1: 'Stručno vijeće je stručno, regulatorno, savjetodavno i kontrolno tijelo Agencije koje ima
sedam članova.' -/
def council15_1 : Norm Unit Council :=
  rule (zlms "čl. 15 st. 1") (fun _ => True) (fun _ c => c.seats.length = 7)

/-- čl. 15 st. 2–3: members appointed 'iz oba entiteta i Brčko Distrikta …', the proposal 'sadržat će tri
kandidata iz svakog entiteta, te jednog kandidata iz Brčko Distrikta'. -/
def council15_3 : Norm Unit Council :=
  rule (zlms "čl. 15 st. 3") (fun _ => True)
    (fun _ c => c.from .fbih = 3 ∧ c.from .rs = 3 ∧ c.from .brcko = 1)

/-- čl. 15 st. 6: 'Stručno vijeće može odlučivati ukoliko sjednici prisustvuje najmanja pet članova. Odluke
donosi većinom glasova (četiri člana). U donošenju odluke moraju biti zastupljeni glasovi po jednog predstavnika
iz oba entiteta i iz svakog konstitutivnog naroda.' Only a present member votes. -/
abbrev decides (c : Council) : Prop :=
  c.seats.all (fun m => !m.votes || m.present) = true ∧
  5 ≤ c.seats.countP (·.present) ∧ 4 ≤ c.seats.countP (·.votes) ∧
  1 ≤ c.votesFrom .fbih ∧ 1 ≤ c.votesFrom .rs ∧
  1 ≤ c.votesOf .bosniak ∧ 1 ≤ c.votesOf .croat ∧ 1 ≤ c.votesOf .serb

def council15_6 : Norm Unit Council :=
  rule (zlms "čl. 15 st. 6") (fun _ => True) (fun _ c => decides c)

def councilRules : List (Norm Unit Council) := [council15_1, council15_3, council15_6]

/-- The witness: from the Federation a Bosniak, a Croat and a member of the Others; from the RS three Serbs; from
Brčko a Bosniak; all present; the decision carried by the Federation's Bosniak and Croat and two RS Serbs. -/
def councilWitness : Council :=
  { seats := [⟨.fbih, .bosniak, true, true⟩, ⟨.fbih, .croat, true, true⟩, ⟨.fbih, .others, true, false⟩,
              ⟨.rs, .serb, true, true⟩, ⟨.rs, .serb, true, true⟩, ⟨.rs, .serb, true, false⟩,
              ⟨.brcko, .bosniak, true, false⟩] }

theorem council_honours_all : ∀ n ∈ councilRules, Honours n () councilWitness := by
  intro n hn
  simp only [councilRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl <;> refine honours_rule.2 ?_ <;> decide

/-- **Expert Council.** One composition of seven members (three from each entity, one from Brčko) can take a
decision as čl. 15 st. 6 requires: the size, origin and voting rules are jointly compliable. -/
theorem council_compliable : JointlyCompliable councilRules () :=
  jointly_of_all councilWitness council_honours_all

/-- The voting rule cannot be met by a council none of whose members belongs to one constituent people (here: no
Croat): a fact of the appointments, which no rule of the law fixes, not a conflict between its rules. -/
theorem council_needs_each_people (c : Council) (h : c.seats.all (fun m => m.group != .croat) = true) :
    ¬ decides c := by
  intro ⟨_, _, _, _, _, _, hc, _⟩
  have : c.votesOf .croat = 0 := by
    simp only [Council.votesOf, List.countP_eq_zero]
    intro m hm
    have := List.all_eq_true.1 h m hm
    cases hg : m.group <;> simp_all
  omega

/-! ## Commissions of the Agency (čl. 23–26) -/

/-- The conduct: the members of a commission, by who proposed them. -/
structure Commission where
  fbih : Nat
  rs : Nat
  brcko : Nat
  /-- Members proposed by the pharmacy faculties (čl. 26 st. 2). -/
  faculties : Nat
  /-- Members proposed by the Agency's control laboratory (čl. 26 st. 2). -/
  lab : Nat
  deriving DecidableEq, Repr

def Commission.size (c : Commission) : Nat := c.fbih + c.rs + c.brcko + c.faculties + c.lab

/-- A commission of `n` members whose entity ministries propose `k` each and the Brčko department one, nobody
else (čl. 23 st. 3, 24 st. 2, 25 st. 3): the size rule and the proposal rule. -/
def sizeRule (article : String) (n : Nat) : Norm Unit Commission :=
  rule (zlms article) (fun _ => True) (fun _ c => c.size = n)

def proposalRule (article : String) (k : Nat) : Norm Unit Commission :=
  rule (zlms article) (fun _ => True)
    (fun _ c => c.fbih = k ∧ c.rs = k ∧ c.brcko = 1 ∧ c.faculties = 0 ∧ c.lab = 0)

/-- čl. 23 st. 3: 'Komisija za lijekove ima 15 članova. Entitetska ministarstva zdravstva predlažu po sedam
članova, a Odjel za zdravstvo Brčko Distrikta jednog člana.' -/
def medicinesRules : List (Norm Unit Commission) :=
  [sizeRule "čl. 23 st. 3" 15, proposalRule "čl. 23 st. 3" 7]

/-- čl. 24 st. 2: 'Komisija za klinička ispitivanja ima sedam članova. Entitetska ministarstva zdravstva
predlažu po tri člana, a Odjel za zdravstvo Brčko Distrikta jednog člana.' -/
def trialsRules : List (Norm Unit Commission) :=
  [sizeRule "čl. 24 st. 2" 7, proposalRule "čl. 24 st. 2" 3]

/-- čl. 25 st. 3: 'Komisija za medicinska sredstva ima devet članova. Entitetska ministarstva zdravstva predlažu
po četiri člana, a Odjel za zdravstvo Brčko Distrikta jednog člana.' -/
def devicesRules : List (Norm Unit Commission) :=
  [sizeRule "čl. 25 st. 3" 9, proposalRule "čl. 25 st. 3" 4]

/-- čl. 26 st. 2: 'Komisija za farmakopeju ima sedam članova. Entitetska ministarstva zdravstva predlažu po
jednog člana, Odjel za zdravstvo Brčko Distrikta jednog člana. Farmaceutski fakulteti entiteta predlažu po jednog
člana, a Kontrolna laboratorija Agencije dva člana.' The faculties' members are `fac` (two on the reading of one
from the faculties of each entity). -/
def pharmacopoeiaRules (fac : Nat) : List (Norm Unit Commission) :=
  [sizeRule "čl. 26 st. 2" 7,
   rule (zlms "čl. 26 st. 2") (fun _ => True)
     (fun _ c => c.fbih = 1 ∧ c.rs = 1 ∧ c.brcko = 1 ∧ c.faculties = fac ∧ c.lab = 2)]

theorem honours_two {a b : Norm Unit Commission} {c : Commission}
    (ha : Honours a () c) (hb : Honours b () c) : ∀ n ∈ [a, b], Honours n () c := by
  intro n hn
  rcases mem_pair hn with rfl | rfl
  · exact ha
  · exact hb

/-- **Commissions.** Each commission's size agrees with the members its proposers propose: 15 = 7 + 7 + 1,
7 = 3 + 3 + 1, 9 = 4 + 4 + 1, and 7 = 1 + 1 + 1 + 2 + 2 for the pharmacopoeia on the reading of one member from
the pharmacy faculties of each entity. -/
theorem medicines_compliable : JointlyCompliable medicinesRules () :=
  jointly_of_all ⟨7, 7, 1, 0, 0⟩ (honours_two (honours_rule.2 rfl) (honours_rule.2 ⟨rfl, rfl, rfl, rfl, rfl⟩))

theorem trials_compliable : JointlyCompliable trialsRules () :=
  jointly_of_all ⟨3, 3, 1, 0, 0⟩ (honours_two (honours_rule.2 rfl) (honours_rule.2 ⟨rfl, rfl, rfl, rfl, rfl⟩))

theorem devices_compliable : JointlyCompliable devicesRules () :=
  jointly_of_all ⟨4, 4, 1, 0, 0⟩ (honours_two (honours_rule.2 rfl) (honours_rule.2 ⟨rfl, rfl, rfl, rfl, rfl⟩))

theorem pharmacopoeia_compliable : JointlyCompliable (pharmacopoeiaRules 2) () :=
  jointly_of_all ⟨1, 1, 1, 2, 2⟩ (honours_two (honours_rule.2 rfl) (honours_rule.2 ⟨rfl, rfl, rfl, rfl, rfl⟩))

/-- On the reading of one member from **each** pharmacy faculty, with `fac` faculties in the entities, the two
rules of čl. 26 st. 2 can be met together exactly when `fac = 2`: the size is fixed at seven and the other
proposers already take five seats. -/
theorem pharmacopoeia_perFaculty_iff (fac : Nat) : JointlyCompliable (pharmacopoeiaRules fac) () ↔ fac = 2 := by
  constructor
  · rintro ⟨c, hc⟩
    have h1 := honours_rule.1 (hc _ ⟨List.mem_cons_self .., by simp [rule, sizeRule, Norm.applies]⟩)
    have h2 := honours_rule.1 (hc _ ⟨List.mem_cons_of_mem _ (List.mem_cons_self ..),
      by simp [rule, Norm.applies]⟩)
    simp only [Commission.size] at h1
    omega
  · rintro rfl
    exact pharmacopoeia_compliable

/-! ## FBiH examination commission (41/18 čl. 10 st. 2, čl. 11 st. 1) -/

def psi (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i saobraćaja",
    gazette := "Službene novine Federacije BiH 41/18, 77/19, 1/22, 76/22", article }

/-- The conduct: the commission's chairman and members, by kind. -/
structure ExamCommission where
  /-- Masters or graduate engineers of the commission's field (architecture, civil, electrical, mechanical,
  traffic engineering, regional and spatial planning). -/
  engineers : Nat
  /-- Masters or graduate lawyers. -/
  lawyers : Nat
  /-- Anyone else. -/
  others : Nat
  deriving DecidableEq, Repr

/-- čl. 10 st. 2: 'Komisija se sastoji od predsjednika i tri člana.' -/
def psi10_2 : Norm Unit ExamCommission :=
  rule (psi "čl. 10 st. 2") (fun _ => True) (fun _ c => c.engineers + c.lawyers + c.others = 1 + 3)

/-- čl. 11 st. 1: 'Predsjednik i članovi Komisije imenuju se iz reda magistara/diplomiranih inžinjera …, ovisno o
smjeru ili odsjeku za koji se imenuje Komisija i magistara/diplomiranih pravnika …' (strict reading: both kinds
sit, nobody else). -/
def psi11_1 : Norm Unit ExamCommission :=
  rule (psi "čl. 11 st. 1") (fun _ => True) (fun _ c => 1 ≤ c.engineers ∧ 1 ≤ c.lawyers ∧ c.others = 0)

def examRules : List (Norm Unit ExamCommission) := [psi10_2, psi11_1]

/-- **Examination commission.** A chairman and three members, three engineers of the field and one lawyer, meet
both rules. -/
theorem exam_compliable : JointlyCompliable examRules () := by
  refine jointly_of_all ⟨3, 1, 0⟩ ?_
  intro n hn
  rcases mem_pair hn with rfl | rfl
  · exact honours_rule.2 rfl
  · exact honours_rule.2 ⟨by decide, by decide, rfl⟩

end BihLaw.Collective.Medicines
