import BihLaw.Collective

/-!
# BihLaw.Collective.Composition: corpus pilot of joint compliance on body-composition rules (MH-364)

MH-352 (`BihLaw.Collective`, `docs/collective.md`) found that the corpus provisions with several floors on
one whole are mostly composition rules for one body. This module asks, for each body MH-364 lists, whether
**one composition meets all of its composition rules at once**, for every situation the texts allow. The
answer is yes for every body: each theorem below gives the witness composition. Nothing here is a finding;
no finding kind uses `JointlyCompliable` (`docs/collective.md`, "Recording").

Bodies and the texts read (all in `corpus/`):

* **University senates** (RS and Brčko universities): RS Zakon o visokom obrazovanju (Službeni glasnik
  Republike Srpske 67/20, 107/24) čl. 53 st. 3 and 5, with čl. 31 st. 1 t. 3 (a university runs all three
  cycles); the state Okvirni zakon o visokom obrazovanju u BiH (Službeni glasnik BiH 59/07, 59/09) čl. 16
  st. 1, 4 and 5, which binds the RS law (čl. 63: RS laws are harmonized with it); Brčko Zakon o visokom
  obrazovanju (Službeni glasnik Brčko distrikta BiH 21/24, 4/26) čl. 52 st. 1 and 2, čl. 53 st. 3, with
  čl. 2 t. t (a university offers all three cycles). Every text leaves the senate's size to the statute
  (state čl. 16 st. 5, Brčko čl. 53 st. 3) or fixes only the members by office (RS čl. 53 st. 3) and
  bounds the students from below, so the size is part of the conduct, not of the situation.
* **FBiH Government**: FBiH Constitution čl. IV.B.4 st. 1 (transitional: Prime Minister and 16 ministers,
  8 Bosniak, 5 Croat, 3 Serb, one minister from the Others possible from the quota of the most numerous
  people; two deputies from different constituent peoples, chosen among the ministers) and st. 2 (after
  full implementation of Annex 7: shares of 15 % and 35 %, one member from the Others); čl. IV.D.1 st. 2
  as replaced by Amendment CXXIV (Službene novine FBiH 79/22): the President of the Federation and the
  Prime Minister are not from the same constituent people. IV.D.1 st. 1 (at most one of the Prime
  Minister and the two Speakers from one group) is left to the Houses by st. 3 ("svaki dom će, ukoliko je
  potrebno, osigurati poštivanje"), so it does not constrain the Government's composition.
* **RS Government**: RS Constitution čl. 92 st. 3–6 (the same transitional quota with 8 Serb, 5 Bosniak,
  3 Croat; the same post-Annex-7 shares; the President of the Government and the vice-presidents not from
  the same constituent people; two deputies from different constituent peoples chosen among the
  ministers) and čl. 69 st. 7 (of six functions, the President of the Government among them, at most two
  from one constituent people or the Others).

Readings (stated in `docs/collective.md`, "Corpus pilot"):

* Where a text has a lax and a strict reading, the rules below take the **strict** one (state čl. 16
  st. 4 and Brčko čl. 52 st. 2 are taken both as "15 % students, every cycle represented" and as "15 %
  from each cycle"; "15 % from one constituent people" as every constituent people, "35 % from two" as
  every two of them; RS čl. 92 st. 3 as the three office-holders pairwise from different peoples). A
  witness that meets the strict rules meets the lax ones too, so a compliability result under the strict
  reading holds under every reading.
* "Potpuna provedba Aneksa 7" is an `OpenTerm`: nothing decides formally whether Annex 7 is fully
  implemented. No theorem needs it: each witness meets the transitional **and** the later rules, so it is
  compliant whichever period applies (`*_honours_all` holds for every rule of the list, governing or not).
-/

namespace BihLaw.Collective.Composition

open BihLaw BihLaw.Collective

/-- A duty with the given conditions and compliance condition, no exceptions and no priority data. -/
def rule {S C : Type} (source : Source) (scope : S → Prop) (ok : S → C → Prop) : Norm S C :=
  { source, scope, deontic := .duty ok }

theorem honours_rule {S C : Type} {src : Source} {sc : S → Prop} {ok : S → C → Prop} {s : S} {c : C} :
    Honours (rule src sc ok) s c ↔ ok s c :=
  honours_duty rfl s c

/-- A conduct honouring every rule of the list, governing or not, makes the list jointly compliable. -/
theorem jointly_of_all {S C : Type} {ns : List (Norm S C)} {s : S} (c : C)
    (h : ∀ n ∈ ns, Honours n s c) : JointlyCompliable ns s :=
  ⟨c, fun n hn => h n hn.1⟩

/-! ## University senates -/

/-- The legal order of the university. -/
inductive Order where
  | rs
  | brcko
  deriving DecidableEq, Repr

/-- The situation: a university and what the texts make depend on it. -/
structure University where
  order : Order
  /-- RS čl. 53 st. 3: how many hold the offices that sit in the senate (rector, prorectors, deans of
  faculties, directors of research institutes). Fixed by the university's structure. -/
  offices : Nat
  /-- Brčko čl. 52 st. 1: the university's scientific-teaching units ("naučnonastavne jedinice"). -/
  units : Nat

/-- The conduct: a composition of the senate. Both laws give universities all three cycles (RS čl. 31
st. 1 t. 3, Brčko čl. 2 t. t), so students are counted per cycle. -/
structure Senate where
  /-- Members sitting by office (RS čl. 53 st. 3). -/
  byOffice : Nat
  /-- Elected representatives of the academic staff (Brčko čl. 52 st. 1). -/
  academic : Nat
  /-- Members of any other kind. -/
  others : Nat
  /-- Student members from the first, second and third cycle. -/
  s1 : Nat
  s2 : Nat
  s3 : Nat

def Senate.students (c : Senate) : Nat := c.s1 + c.s2 + c.s3

def Senate.size (c : Senate) : Nat := c.byOffice + c.academic + c.others + c.students

def rsZvo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def brckoZvo (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24, 4/26", article }

/-- "15 % students, from every cycle": the students are at least 15 % of the members and each cycle
has a student member. -/
def StudentsPooled (c : Senate) : Prop :=
  15 * c.size ≤ 100 * c.students ∧ 1 ≤ c.s1 ∧ 1 ≤ c.s2 ∧ 1 ≤ c.s3

/-- "15 % from each cycle": the students of each cycle are at least 15 % of the members. -/
def StudentsPerCycle (c : Senate) : Prop :=
  15 * c.size ≤ 100 * c.s1 ∧ 15 * c.size ≤ 100 * c.s2 ∧ 15 * c.size ≤ 100 * c.s3

/-- RS čl. 53 st. 3: 'Senat univerziteta čine rektor, prorektori, dekani fakulteta, direktori
naučnoistraživačkog instituta, kao i studenti u skladu sa stavom 5. ovog člana.' The list is exhaustive:
the office-holders and the students, nobody else. -/
def rs53_3 : Norm University Senate :=
  rule (rsZvo "čl. 53 st. 3") (fun u => u.order = .rs)
    (fun u c => c.byOffice = u.offices ∧ c.academic = 0 ∧ c.others = 0)

/-- RS čl. 53 st. 5: 'U sastavu senata mora biti najmanje 15% članova iz reda redovnih studenata koji
su prvi put upisali godinu studija, sa svih ciklusa studija koji se organizuju na visokoškolskoj
ustanovi.' (Who counts as such a student is not modelled; the count is.) -/
def rs53_5 : Norm University Senate :=
  rule (rsZvo "čl. 53 st. 5") (fun u => u.order = .rs) (fun _ c => StudentsPooled c)

/-- State čl. 16 st. 1: the senate 'koje čine predstavnici akademskog osoblja i studenata'. Read with
the RS members by office counted as academic staff (`byOffice`); nobody of another kind. -/
def ozvo16_1 : Norm University Senate :=
  rule (ozvo "čl. 16 st. 1") (fun _ => True) (fun _ c => c.others = 0)

/-- State čl. 16 st. 4, first reading: 'Najmanje 15 % članova senata su studenti, predstavnici
studenata iz svakog ciklusa.' -/
def ozvo16_4 : Norm University Senate :=
  rule (ozvo "čl. 16 st. 4") (fun _ => True) (fun _ c => StudentsPooled c)

/-- State čl. 16 st. 4, second (strict) reading: 15 % from each cycle. -/
def ozvo16_4strict : Norm University Senate :=
  rule (ozvo "čl. 16 st. 4") (fun _ => True) (fun _ c => StudentsPerCycle c)

/-- Brčko čl. 52 st. 1: the senate is elected 'na način kojim se osigurava zastupljenost akademskog
osoblja sa svih naučnonastavnih jedinica univerziteta i različitih područja nauke i umjetnosti i
studenata': at least one academic representative per unit. -/
def brcko52_1 : Norm University Senate :=
  rule (brckoZvo "čl. 52 st. 1") (fun u => u.order = .brcko) (fun u c => u.units ≤ c.academic)

/-- Brčko čl. 52 st. 2, first reading: 'Najmanje 15% članova senata su studenti predstavnici iz svakog
ciklusa koje bira studentski predstavnički organ.' -/
def brcko52_2 : Norm University Senate :=
  rule (brckoZvo "čl. 52 st. 2") (fun u => u.order = .brcko) (fun _ c => StudentsPooled c)

/-- Brčko čl. 52 st. 2, second (strict) reading: 15 % from each cycle. -/
def brcko52_2strict : Norm University Senate :=
  rule (brckoZvo "čl. 52 st. 2") (fun u => u.order = .brcko) (fun _ c => StudentsPerCycle c)

def senateRules : List (Norm University Senate) :=
  [rs53_3, rs53_5, ozvo16_1, ozvo16_4, ozvo16_4strict, brcko52_1, brcko52_2, brcko52_2strict]

/-- Students per cycle for `n` other members: the least `k ≥ 1` with `15 (n + 3k) ≤ 100 k`, i.e.
`15 n ≤ 55 k`, plus one. -/
def studentsFor (n : Nat) : Nat := (15 * n + 54) / 55 + 1

theorem perCycle_of (n : Nat) :
    StudentsPerCycle ⟨n, 0, 0, studentsFor n, studentsFor n, studentsFor n⟩ ∧
    StudentsPooled ⟨n, 0, 0, studentsFor n, studentsFor n, studentsFor n⟩ := by
  simp only [StudentsPerCycle, StudentsPooled, Senate.size, Senate.students, studentsFor]
  omega

theorem perCycle_of' (n : Nat) :
    StudentsPerCycle ⟨0, n, 0, studentsFor n, studentsFor n, studentsFor n⟩ ∧
    StudentsPooled ⟨0, n, 0, studentsFor n, studentsFor n, studentsFor n⟩ := by
  simp only [StudentsPerCycle, StudentsPooled, Senate.size, Senate.students, studentsFor]
  omega

/-- **Senates.** For every RS or Brčko university, whatever the number of office-holders or units, one
senate meets every composition rule that governs it, under both readings of the 15 % floor at once.
For an RS university with `k` office-holders the witness is the `k` office-holders and `studentsFor k` students from each cycle (for example
`k = 20`: 7 per cycle, 21 of 41 members); for a Brčko university with `u` units, `u`
academic representatives and `studentsFor u` students from each cycle. -/
theorem senate_compliable (u : University) : JointlyCompliable senateRules u := by
  obtain ⟨o, k, m⟩ := u
  have h1 := perCycle_of k
  have h2 := perCycle_of' m
  cases o
  · refine ⟨⟨k, 0, 0, studentsFor k, studentsFor k, studentsFor k⟩, fun n hn => ?_⟩
    obtain ⟨hmem, hsc, _⟩ := hn
    simp only [senateRules, List.mem_cons, List.mem_nil_iff, or_false] at hmem
    rcases hmem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact honours_rule.2 ⟨rfl, rfl, rfl⟩
    · exact honours_rule.2 h1.2
    · exact honours_rule.2 rfl
    · exact honours_rule.2 h1.2
    · exact honours_rule.2 h1.1
    all_goals simp [rule, rs53_3, brcko52_1, brcko52_2, brcko52_2strict] at hsc
  · refine ⟨⟨0, m, 0, studentsFor m, studentsFor m, studentsFor m⟩, fun n hn => ?_⟩
    obtain ⟨hmem, hsc, _⟩ := hn
    simp only [senateRules, List.mem_cons, List.mem_nil_iff, or_false] at hmem
    rcases hmem with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · simp [rule, rs53_3] at hsc
    · simp [rule, rs53_5] at hsc
    · exact honours_rule.2 rfl
    · exact honours_rule.2 h2.2
    · exact honours_rule.2 h2.1
    · exact honours_rule.2 (Nat.le_refl _)
    · exact honours_rule.2 h2.2
    · exact honours_rule.2 h2.1

/-- The example in the docstring: 20 office-holders, 7 students per cycle. -/
example : studentsFor 20 = 7 := by decide

/-! ## Governments -/

/-- The groups the two Constitutions count: the three constituent peoples and the Others. -/
inductive Group where
  | bosniak
  | croat
  | serb
  | others
  deriving DecidableEq, Repr

def Group.constituent : Group → Prop
  | .others => False
  | _ => True

/-- The conduct: a composition of a Government. -/
structure Government where
  /-- The Prime Minister's (President of the Government's) group. -/
  pm : Group
  /-- The ministers by group (the Prime Minister not included). -/
  mb : Nat
  mc : Nat
  ms : Nat
  mo : Nat
  /-- The groups of the Prime Minister's two deputies (vice-presidents), who are ministers. -/
  dep1 : Group
  dep2 : Group

def Government.ministers (c : Government) : Group → Nat
  | .bosniak => c.mb
  | .croat => c.mc
  | .serb => c.ms
  | .others => c.mo

/-- Members of the Government from group `g`: its ministers and, if from `g`, the Prime Minister. -/
def Government.members (c : Government) (g : Group) : Nat :=
  c.ministers g + if c.pm = g then 1 else 0

/-- All members: the ministers and the Prime Minister. -/
def Government.size (c : Government) : Nat := c.mb + c.mc + c.ms + c.mo + 1

/-- Post-Annex-7 shares, strict reading: every constituent people at least 15 % of the members, every
two together at least 35 %, exactly one member from the Others. -/
def SharesRule (c : Government) : Prop :=
  15 * c.size ≤ 100 * c.members .bosniak ∧ 15 * c.size ≤ 100 * c.members .croat ∧
  15 * c.size ≤ 100 * c.members .serb ∧
  35 * c.size ≤ 100 * (c.members .bosniak + c.members .croat) ∧
  35 * c.size ≤ 100 * (c.members .bosniak + c.members .serb) ∧
  35 * c.size ≤ 100 * (c.members .croat + c.members .serb) ∧
  c.members .others = 1

/-- Two deputies from different constituent peoples, each a minister of that people. -/
def DeputiesRule (c : Government) : Prop :=
  c.dep1 ≠ c.dep2 ∧ c.dep1.constituent ∧ c.dep2.constituent ∧
  1 ≤ c.ministers c.dep1 ∧ 1 ≤ c.ministers c.dep2

/-! ### FBiH Government -/

/-- The situation for the FBiH Government: the group of the President of the Federation, elected
before the Government is appointed (čl. IV.B.5 as amended by CXXXI). -/
structure FedSituation where
  president : Group

def ustavFbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/94 … 88/08, 79/22 (amandmani CX–CXXX)", article }

/-- 'Nakon potpune provedbe Aneksa 7.' (čl. IV.B.4 st. 2), 'u prijelaznom periodu do potpune
provedbe Aneksa 7.' (st. 1). -/
def annex7Fed : OpenTerm FedSituation :=
  { term := "potpune provedbe Aneksa 7.", source := ustavFbih "čl. IV.B.4",
    decidedBy := "not named by the Constitution",
    why := "whether Annex 7 (refugees and displaced persons) is fully implemented is a factual and political assessment" }

/-- čl. IV.B.4 st. 1, first two sentences: 'Vlada Federacije Bosne i Hercegovine (premijer/predsjednik
Vlade i šesnaest ministara) sastoji se od osam ministara iz reda bošnjačkog, pet ministara iz reda
hrvatskog i tri ministra iz reda srpskog naroda. Jednog ministra iz reda ostalih može imenovati
premijer/predsjednik Vlade iz kvote najbrojnijeg konstitutivnog naroda.' The permission is folded into
the quota: one of the eight Bosniak places may go to the Others. -/
def fedB4_quota : Norm FedSituation Government :=
  rule (ustavFbih "čl. IV.B.4 st. 1") (fun s => ¬ annex7Fed.Holds s)
    (fun _ c => c.mb + c.mo = 8 ∧ c.mo ≤ 1 ∧ c.mc = 5 ∧ c.ms = 3)

/-- čl. IV.B.4 st. 1, third sentence: 'Vlada ima i premijera/predsjednika Vlade koji ima dva zamjenika,
iz različitih konstitutivnih naroda, koji se biraju iz reda ministara.' -/
def fedB4_deputies : Norm FedSituation Government :=
  rule (ustavFbih "čl. IV.B.4 st. 1") (fun s => ¬ annex7Fed.Holds s) (fun _ c => DeputiesRule c)

/-- čl. IV.B.4 st. 2: 'Nakon potpune provedbe Aneksa 7., najmanje 15% članova Vlade mora biti iz jednog
konstitutivnog naroda. Najmanje 35% članova Vlade mora biti iz dva konstitutivna naroda. Jedan član
Vlade mora biti iz reda ostalih.' (Strict reading, `SharesRule`.) -/
def fedB4_shares : Norm FedSituation Government :=
  rule (ustavFbih "čl. IV.B.4 st. 2") (fun s => annex7Fed.Holds s) (fun _ c => SharesRule c)

/-- čl. IV.D.1 st. 2 as replaced by Amendment CXXIV: 'Predsjednik Federacije i premijer/predsjednik
Vlade ne mogu biti iz reda istog konstitutivnog naroda.' -/
def fedD1_2 : Norm FedSituation Government :=
  rule (ustavFbih "čl. IV.D.1 st. 2 (Amandman CXXIV)") (fun _ => True)
    (fun s c => ¬ (c.pm = s.president ∧ c.pm.constituent))

def fedGovRules : List (Norm FedSituation Government) :=
  [fedB4_quota, fedB4_deputies, fedB4_shares, fedD1_2]

/-- The witness: Prime Minister a Croat (a Serb if the President is a Croat); 7 Bosniak ministers and
one from the Others on the Bosniak quota, 5 Croat, 3 Serb; deputies a Bosniak and a Croat minister. -/
def fedWitness (s : FedSituation) : Government :=
  { pm := if s.president = .croat then .serb else .croat, mb := 7, mc := 5, ms := 3, mo := 1,
    dep1 := .bosniak, dep2 := .croat }

/-- The witness meets every rule of the list in every situation, transitional and later alike. -/
theorem fed_honours_all (s : FedSituation) : ∀ n ∈ fedGovRules, Honours n s (fedWitness s) := by
  intro n hn
  simp only [fedGovRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  obtain ⟨p⟩ := s
  rcases hn with rfl | rfl | rfl | rfl <;> refine honours_rule.2 ?_ <;>
    cases p <;> simp [fedWitness, DeputiesRule, SharesRule, Government.members, Government.ministers,
      Government.size, Group.constituent]

/-- **FBiH Government.** One composition meets the Government's composition rules in every situation,
whether or not Annex 7 is fully implemented: the open term is never needed. -/
theorem fed_compliable (s : FedSituation) : JointlyCompliable fedGovRules s :=
  jointly_of_all (fedWitness s) (fed_honours_all s)

/-! ### RS Government -/

/-- The situation for the RS Government: how many of the other five functions of čl. 69 st. 7
(Speakers of the National Assembly and of the Council of Peoples, Presidents of the Supreme and the
Constitutional Court, Public Prosecutor) are filled from each group. -/
structure RsSituation where
  fb : Nat
  fc : Nat
  fs : Nat
  fo : Nat

/-- The other five functions do not already break čl. 69 st. 7 among themselves. -/
def RsSituation.Valid (s : RsSituation) : Prop :=
  s.fb + s.fc + s.fs + s.fo = 5 ∧ s.fb ≤ 2 ∧ s.fc ≤ 2 ∧ s.fs ≤ 2 ∧ s.fo ≤ 2

def RsSituation.filled (s : RsSituation) : Group → Nat
  | .bosniak => s.fb
  | .croat => s.fc
  | .serb => s.fs
  | .others => s.fo

def ustavRs (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst … 117/05", article }

/-- 'Nakon potpunog sprovođenja Aneksa 7.' (čl. 92 st. 4), 'u prelaznom periodu do potpunog
sprovođenja Aneksa 7.' (st. 5). -/
def annex7Rs : OpenTerm RsSituation :=
  { term := "potpunog sprovođenja Aneksa 7.", source := ustavRs "čl. 92",
    decidedBy := "not named by the Constitution",
    why := "whether Annex 7 (refugees and displaced persons) is fully implemented is a factual and political assessment" }

/-- čl. 92 st. 5: 'U prelaznom periodu do potpunog sprovođenja Aneksa 7., Vlada Republike Srpske
(predsjednik Vlade i 16 ministara) sastoji se od osam ministara iz reda srpskog, pet iz reda bošnjačkog i
tri iz reda hrvatskog naroda. Jednog ministra iz reda Ostalih može imenovati predsjednik Vlade iz kvote
najbrojnijeg konstitutivnog naroda.' -/
def rs92_5 : Norm RsSituation Government :=
  rule (ustavRs "čl. 92 st. 5") (fun s => ¬ annex7Rs.Holds s)
    (fun _ c => c.ms + c.mo = 8 ∧ c.mo ≤ 1 ∧ c.mb = 5 ∧ c.mc = 3)

/-- čl. 92 st. 6: 'Vlada ima predsjednika Vlade, koji ima dva zamjenika iz različitih konstitutivnih
naroda, koji se biraju iz reda ministara.' -/
def rs92_6 : Norm RsSituation Government :=
  rule (ustavRs "čl. 92 st. 6") (fun _ => True) (fun _ c => DeputiesRule c)

/-- čl. 92 st. 3: 'Predsjednik i potpredsjednici Vlade ne mogu biti iz reda istog konstitutivnog
naroda.' Strict reading: the President of the Government is from neither deputy's people (the deputies
differ from each other by st. 6). -/
def rs92_3 : Norm RsSituation Government :=
  rule (ustavRs "čl. 92 st. 3") (fun _ => True) (fun _ c => c.pm ≠ c.dep1 ∧ c.pm ≠ c.dep2)

/-- čl. 92 st. 4: 'Nakon potpunog sprovođenja Aneksa 7. najmanje 15% članova Vlade mora biti iz reda
jednog konstitutivnog naroda. Najmanje 35% članova Vlade mora biti iz dva konstitutivna naroda. Jedan
član Vlade mora biti iz reda Ostalih.' (Strict reading, `SharesRule`.) -/
def rs92_4 : Norm RsSituation Government :=
  rule (ustavRs "čl. 92 st. 4") (fun s => annex7Rs.Holds s) (fun _ c => SharesRule c)

/-- čl. 69 st. 7: 'Od niže navedenih funkcija, najviše dvije se mogu popuniti iz reda jednog
konstitutivnog naroda ili iz reda Ostalih: 1) predsjednik Vlade, …' -/
def rs69_7 : Norm RsSituation Government :=
  rule (ustavRs "čl. 69 st. 7") (fun _ => True)
    (fun s c => ∀ g, s.filled g + (if c.pm = g then 1 else 0) ≤ 2)

def rsGovRules : List (Norm RsSituation Government) := [rs92_5, rs92_6, rs92_3, rs92_4, rs69_7]

/-- A constituent people with at most one of the other five functions: Serb, else Bosniak, else Croat. -/
def rsPmGroup (s : RsSituation) : Group :=
  if s.fs ≤ 1 then .serb else if s.fb ≤ 1 then .bosniak else .croat

/-- The two constituent peoples other than `g` (for the deputies). -/
def otherTwo : Group → Group × Group
  | .serb => (.bosniak, .croat)
  | .bosniak => (.serb, .croat)
  | _ => (.serb, .bosniak)

/-- The witness: President of the Government from `rsPmGroup`; 7 Serb ministers and one from the
Others on the Serb quota, 5 Bosniak, 3 Croat; deputies from the other two constituent peoples. -/
def rsWitness (s : RsSituation) : Government :=
  { pm := rsPmGroup s, mb := 5, mc := 3, ms := 7, mo := 1,
    dep1 := (otherTwo (rsPmGroup s)).1, dep2 := (otherTwo (rsPmGroup s)).2 }

/-- The witness meets every rule of the list in every situation whose other five functions respect
čl. 69 st. 7, transitional and later alike. -/
theorem rs_honours_all (s : RsSituation) (hv : s.Valid) :
    ∀ n ∈ rsGovRules, Honours n s (rsWitness s) := by
  intro n hn
  simp only [rsGovRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  obtain ⟨fb, fc, fs, fo⟩ := s
  simp only [RsSituation.Valid] at hv
  have hg : rsPmGroup ⟨fb, fc, fs, fo⟩ = .serb ∧ fs ≤ 1 ∨
      rsPmGroup ⟨fb, fc, fs, fo⟩ = .bosniak ∧ fb ≤ 1 ∨
      rsPmGroup ⟨fb, fc, fs, fo⟩ = .croat ∧ fc ≤ 1 := by
    simp only [rsPmGroup]
    split
    · exact Or.inl ⟨rfl, by omega⟩
    · split
      · exact Or.inr (Or.inl ⟨rfl, by omega⟩)
      · exact Or.inr (Or.inr ⟨rfl, by omega⟩)
  rcases hn with rfl | rfl | rfl | rfl | rfl <;> refine honours_rule.2 ?_ <;>
    rcases hg with ⟨hp, h⟩ | ⟨hp, h⟩ | ⟨hp, h⟩ <;>
    simp only [rsWitness, hp, otherTwo] <;>
    first
    | (simp [DeputiesRule, Group.constituent, Government.ministers])
    | (simp [SharesRule, Government.members, Government.ministers, Government.size])
    | (intro g; cases g <;> simp [RsSituation.filled] <;> omega)

/-- **RS Government.** In every situation where the other five functions of čl. 69 st. 7 do not already
break it, one composition meets every composition rule of the Government, whether or not Annex 7 is fully
implemented. -/
theorem rs_compliable (s : RsSituation) (hv : s.Valid) : JointlyCompliable rsGovRules s :=
  jointly_of_all (rsWitness s) (rs_honours_all s hv)

/-! ### Post-Annex-7 shares for every size -/

/-- A government of `n` members meeting the post-Annex-7 shares (strict reading): `b`, `c`, `s` from
the constituent peoples and one from the Others. -/
def SharesAt (n b c s : Nat) : Prop :=
  b + c + s + 1 = n ∧ 15 * n ≤ 100 * b ∧ 15 * n ≤ 100 * c ∧ 15 * n ≤ 100 * s ∧
  35 * n ≤ 100 * (b + c) ∧ 35 * n ≤ 100 * (b + s) ∧ 35 * n ≤ 100 * (c + s)

/-- Neither Constitution fixes the size of the Government after Annex 7 (the 17 of čl. IV.B.4 st. 1 and
čl. 92 st. 5 are transitional). The shares can be met **exactly when the Government has at least four
members**; every larger size works. -/
theorem shares_iff (n : Nat) : (∃ b c s, SharesAt n b c s) ↔ 4 ≤ n := by
  constructor
  · rintro ⟨b, c, s, h⟩
    simp only [SharesAt] at h
    omega
  · intro h
    by_cases h5 : n ≤ 5
    · have : n = 4 ∨ n = 5 := by omega
      rcases this with rfl | rfl
      · exact ⟨1, 1, 1, by unfold SharesAt; decide⟩
      · exact ⟨2, 1, 1, by unfold SharesAt; decide⟩
    have hd := Nat.div_add_mod (35 * n + 199) 200
    have hm := Nat.mod_lt (35 * n + 199) (show 200 > 0 by decide)
    generalize (35 * n + 199) / 200 = q at hd ⊢
    generalize (35 * n + 199) % 200 = r at hd hm
    refine ⟨n - 1 - 2 * q, q, q, ?_⟩
    simp only [SharesAt]
    omega

/-- With three members the three 15 % floors and "one from the Others" cannot all be met, although any
three of the four can (one member each from three of the four groups). Not a defect: no text fixes the
size at three. -/
theorem three_members_impossible :
    ¬ ∃ b c s o : Nat, b + c + s + o = 3 ∧ 15 * 3 ≤ 100 * b ∧ 15 * 3 ≤ 100 * c ∧
      15 * 3 ≤ 100 * s ∧ o = 1 := by
  rintro ⟨b, c, s, o, h⟩
  omega

/-- The transitional size, 17, meets the later shares too (e.g. 7, 6, 3 and one from the Others). -/
example : SharesAt 17 7 6 3 := by unfold SharesAt; decide

end BihLaw.Collective.Composition
