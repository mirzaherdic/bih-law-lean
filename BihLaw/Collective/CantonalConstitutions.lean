import BihLaw.Collective.Composition

/-!
# BihLaw.Collective.CantonalConstitutions: joint compliance inside the cantonal constitutions (MH-2878)

Text read: the constitutions of Kanton 10 and of the cantons Bosansko-podrinjski, Posavski, Sarajevo, Srednjobosanski,
Tuzlanski, Unsko-sanski and Zeničko-dobojski, in `corpus/`. Four groups of their provisions put several demands on one
composition, and each group is asked together (the pattern of `BihLaw.Collective.Composition`, MH-364):

* **The offices of the Assembly and of the premier**: one of the three offices for each people with a deputy (Posavski
  čl. 22; Bosansko-podrinjski čl. 24; Zeničko-dobojski čl. 32b; Srednjobosanski čl. 32; Tuzlanski čl. 19a;
  Unsko-sanski čl. V.A.7), four with the Others (Sarajevo čl. 18a); chair and premier not from one group
  (Srednjobosanski čl. 89b st. 1; Sarajevo čl. 30b).
* **Mayor and chair of the municipal council** of different groups (Kanton 10 čl. 65; Posavski čl. 67;
  Zeničko-dobojski čl. 82a; Srednjobosanski čl. 82; Tuzlanski čl. 81 st. 2; Unsko-sanski čl. VI.12; Sarajevo čl. 37
  st. 4).
* **The city council**: as many councillors from each municipality, between 15 and 30 or 31, in Sarajevo with
  guaranteed seats (Sarajevo čl. 4b; Srednjobosanski čl. 89a tač. 3; Tuzlanski čl. 74 st. 3, 76 st. 2).
* **The police**: its composition reflects the population of the canton and, in each municipality, that of the
  municipality (Kanton 10 čl. 41 e; Posavski čl. 41 e; Bosansko-podrinjski čl. 35 f; Sarajevo čl. 28 f;
  Srednjobosanski čl. 53 f; Tuzlanski čl. 41 h; Unsko-sanski čl. V.B.5 e; Zeničko-dobojski čl. 50 f).

The answer is yes for all, so nothing here is a finding (`docs/collective.md`, "Recording").

Readings:

* Offices and the premier: the strict reading is taken (all rules of all these constitutions at once, no exception
  used), so the result holds for each constitution alone.
* The exception for a municipality where one people is more than 80 % of the population is not used either.
* 'Odražava' (the police) is read as equal shares. Shares come out exactly only where the numbers divide; rounding, and
  whether the real figures of the census can be met, is **not** decided: the figures are not in `corpus/`.
-/

namespace BihLaw.Collective.CantonalConstitutions

open BihLaw BihLaw.Collective BihLaw.Collective.Composition

def constitution (canton act gazette article : String) : Source :=
  { jurisdiction := .canton canton, rank := .constitution, act, gazette, article }

def k10 : String → Source := constitution "10" "Ustav Hercegbosanske županije"
  "Narodne novine Hercegbosanske županije 3/96, 9/00, 9/04, 10/05"
def posavski : String → Source := constitution "Posavski" "Ustav Županije Posavske"
  "Narodne novine Županije Posavske 15/23"
def bpk : String → Source := constitution "Bosansko-podrinjski" "Ustav Bosansko-podrinjskog kantona Goražde"
  "Službene novine Bosansko-podrinjskog kantona Goražde 8/98, 10/00, 5/03, 8/04"
def zdk : String → Source := constitution "Zeničko-dobojski" "Ustav Zeničko-dobojskog kantona"
  "Službene novine Federacije BiH 7/96; Službene novine Zeničko-dobojskog kantona 1/96, 10/00, 8/04, 10/04"
def sbk : String → Source := constitution "Srednjobosanski" "Ustav Srednjobosanskog kantona"
  "Službene novine Srednjobosanskog kantona 1/97, 5/97, 6/97, 2/98, 7/98, 8/98, 10/2000, 8/03, 2/04, 14/04"
def tk : String → Source := constitution "Tuzlanski" "Ustav Tuzlanskog kantona"
  "Službene novine Tuzlansko-podrinjskog kantona 7/97, 3/99; Službene novine Tuzlanskog kantona 13/99, 10/00, 14/02, 6/04, 10/04"
def usk : String → Source := constitution "Unsko-sanski" "Ustav Unsko-sanskog kantona"
  "Službeni glasnik Unsko-sanskog kantona 1/04, 11/04"
def ks : String → Source := constitution "Sarajevo" "Ustav Kantona Sarajevo"
  "Službene novine Kantona Sarajevo 1/96, 2/96, 3/96, 16/97, 14/00, 4/01, 28/04, 6/13, 31/17"

/-! ## The offices of the Assembly and the premier -/

/-- The conduct: which groups hold one of the offices of the Assembly (chair or deputy), whose the chair is, and the
premier's group. -/
structure Offices where
  holds : Group → Bool
  chair : Group
  premier : Group

/-- 'Svaki klub … predlaže jednog kandidata iz reda svojih članova za izbor na mjesto predsjedavajućeg ili zamjenika';
'Ako jedan konstitutivni narod nije zastupljen …, mjesto … ostaje upražnjeno'. The situation says which groups have a
deputy. `scope` is the groups that have a club: the three constituent peoples, in Sarajevo the Others too. -/
def onePerClub (src : Source) (clubs : Group → Prop) : Norm (Group → Bool) Offices :=
  rule src (fun _ => True) (fun seated c => ∀ g, clubs g → c.holds g = seated g)

/-- 'Tri [četiri] kandidata koje potvrdi Skupština odlučuju između sebe ko će biti predsjedavajući.' -/
def chairAmongThem (src : Source) : Norm (Group → Bool) Offices :=
  rule src (fun _ => True) (fun _ c => c.holds c.chair = true)

/-- 'Premijer Kantona i predsjedavajući Skupštine Kantona ne mogu biti iz reda istog konstitutivnog naroda.' -/
def premierApart (src : Source) : Norm (Group → Bool) Offices :=
  rule src (fun _ => True) (fun _ c => c.premier ≠ c.chair)

def peoples (g : Group) : Prop := g ≠ .others

def officeRules : List (Norm (Group → Bool) Offices) :=
  [onePerClub (posavski "čl. 22 st. 3–4") peoples, onePerClub (bpk "čl. 24 st. 4–5") peoples,
   onePerClub (zdk "čl. 32b st. 2–3") peoples, onePerClub (sbk "čl. 32 st. 2, 4") peoples,
   onePerClub (tk "čl. 19a st. 2–3") peoples, onePerClub (usk "čl. V.A.7 st. 2, 4") peoples,
   onePerClub (ks "čl. 18a st. 2, 4") (fun _ => True),
   chairAmongThem (bpk "čl. 24 st. 6"), chairAmongThem (zdk "čl. 32b st. 4"), chairAmongThem (sbk "čl. 32 st. 5"),
   chairAmongThem (tk "čl. 19a st. 4"), chairAmongThem (usk "čl. V.A.7 st. 5"), chairAmongThem (ks "čl. 18a st. 5"),
   premierApart (sbk "čl. 89b st. 1"), premierApart (ks "čl. 30b")]

/-- A group other than the given one. -/
def otherThan : Group → Group
  | .bosniak => .croat
  | _ => .bosniak

theorem otherThan_ne (g : Group) : otherThan g ≠ g := by cases g <;> decide

/-- **The offices.** Whichever groups have deputies, and whichever of them gives the chair, all rules can be met. -/
theorem offices_compliable (seated : Group → Bool) (g : Group) (h : seated g = true) :
    JointlyCompliable officeRules seated := by
  refine jointly_of_all ⟨seated, g, otherThan g⟩ ?_
  intro n hn
  simp only [officeRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first
    | exact honours_rule.2 (fun _ _ => rfl)
    | exact honours_rule.2 h
    | exact honours_rule.2 (otherThan_ne g)

/-! ## The mayor and the chair of the municipal council -/

/-- The situation: councillors of each group, and the group of the mayor, whom the voters elect. -/
structure Municipality where
  councillors : Group → Nat
  mayor : Group

/-- The council is 'višenacionalnog sastava'. -/
def Mixed (m : Municipality) : Prop :=
  ∃ a b, a ≠ b ∧ 1 ≤ m.councillors a ∧ 1 ≤ m.councillors b

/-- 'Općinski načelnik i predsjedavajući općinskog vijeća … ne mogu biti iz reda istog konstitutivnog naroda odnosno
iz reda ostalih'. The conduct is the group of the councillor chosen to chair. -/
def apart (src : Source) : Norm Municipality Group := rule src Mixed (fun m c => c ≠ m.mayor)

/-- The chair is one of the councillors. -/
def fromCouncil (src : Source) : Norm Municipality Group :=
  rule src (fun _ => True) (fun m c => 1 ≤ m.councillors c)

def chairRules : List (Norm Municipality Group) :=
  [apart (k10 "čl. 65"), apart (posavski "čl. 67"), apart (zdk "čl. 82a st. 1"), apart (sbk "čl. 82"),
   apart (tk "čl. 81 st. 2"), apart (usk "čl. VI.12 st. 3"), apart (ks "čl. 37 st. 4"), fromCouncil (ks "čl. 37 st. 4")]

/-- **Mayor and chair.** In a council of mixed composition some councillor can chair beside any mayor. -/
theorem chair_compliable (m : Municipality) (h : Mixed m) : JointlyCompliable chairRules m := by
  obtain ⟨a, b, hab, ha, hb⟩ := h
  have key : ∃ g, g ≠ m.mayor ∧ 1 ≤ m.councillors g := by
    by_cases e : a = m.mayor
    · exact ⟨b, fun hb' => hab (e.trans hb'.symm), hb⟩
    · exact ⟨a, e, ha⟩
  obtain ⟨g, hg, hc⟩ := key
  refine jointly_of_all g ?_
  intro n hn
  simp only [chairRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first
    | exact honours_rule.2 hg
    | exact honours_rule.2 hc

/-! ## The city council -/

/-- The conduct: councillors from each municipality, and councillors of each group. -/
structure CityCouncil where
  perMunicipality : Nat
  bosniaks : Nat
  croats : Nat
  serbs : Nat
  others : Nat

def CityCouncil.size (c : CityCouncil) : Nat := c.bosniaks + c.croats + c.serbs + c.others

/-- 'jednak broj vijećnika iz svake općine'; the situation is the number of municipalities in the city. -/
def equalSeats (src : Source) : Norm Nat CityCouncil :=
  rule src (fun _ => True) (fun m c => c.size = m * c.perMunicipality)

/-- 'ne može imati manje od 15 niti više od …'. -/
def bounds (src : Source) (most : Nat) : Norm Nat CityCouncil :=
  rule src (fun _ => True) (fun _ c => 15 ≤ c.size ∧ c.size ≤ most)

/-- Sarajevo čl. 4b st. 3: 'pojedinačno se garantuje minimum od 20% mjesta … a pripadnicima Ostalih najmanje dva
mjesta'. -/
def guaranteed : Norm Nat CityCouncil :=
  rule (ks "čl. 4b st. 3") (fun _ => True)
    (fun _ c => c.size ≤ 5 * c.bosniaks ∧ c.size ≤ 5 * c.croats ∧ c.size ≤ 5 * c.serbs ∧ 2 ≤ c.others)

def sarajevoCity : List (Norm Nat CityCouncil) := [equalSeats (ks "čl. 4b st. 1"), bounds (ks "čl. 4b st. 1") 31, guaranteed]

/-- **The City of Sarajevo**, of four municipalities (čl. 4a): 16 councillors, four from each municipality, four of each
people and four of the Others. -/
theorem sarajevo_city_compliable : JointlyCompliable sarajevoCity 4 := by
  refine jointly_of_all ⟨4, 4, 4, 4, 4⟩ ?_
  intro n hn
  simp only [sarajevoCity, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl
  · exact honours_rule.2 (by decide)
  · exact honours_rule.2 (by decide)
  · exact honours_rule.2 (by decide)

def otherCities : List (Norm Nat CityCouncil) :=
  [equalSeats (sbk "čl. 89a tač. 3"), bounds (sbk "čl. 89a tač. 3") 30, equalSeats (tk "čl. 76 st. 2"),
   bounds (tk "čl. 74 st. 3") 31]

/-- **A city of any number of municipalities up to 30** (a city takes two or more, Srednjobosanski čl. 89a tač. 1). -/
theorem cities_compliable (m : Nat) (h1 : 2 ≤ m) (h2 : m ≤ 30) : JointlyCompliable otherCities m := by
  have grid : ∀ m, m < 31 → 2 ≤ m → 15 ≤ m * (30 / m) ∧ m * (30 / m) ≤ 30 := by decide
  obtain ⟨lo, hi⟩ := grid m (by omega) h1
  have size : (⟨30 / m, m * (30 / m), 0, 0, 0⟩ : CityCouncil).size = m * (30 / m) := by simp [CityCouncil.size]
  refine jointly_of_all ⟨30 / m, m * (30 / m), 0, 0, 0⟩ ?_
  intro n hn
  simp only [otherCities, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl
  · exact honours_rule.2 size
  · exact honours_rule.2 (by rw [size]; exact ⟨lo, hi⟩)
  · exact honours_rule.2 size
  · exact honours_rule.2 (by rw [size]; exact ⟨lo, Nat.le_succ_of_le hi⟩)

/-! ## The police -/

/-- People counted by group. -/
abbrev Count := Group → Nat

def size (p : Count) : Nat := p .bosniak + p .croat + p .serb + p .others

/-- `p` reflects `q`: every group has the same share of both. -/
def Reflects (p q : Count) : Prop := ∀ g, p g * size q = q g * size p

/-- The sum over the first `n` municipalities. -/
def total : Nat → (Nat → Count) → Count
  | 0, _ => fun _ => 0
  | n + 1, f => fun g => total n f g + f n g

/-- The situation: the number of municipalities and the population of each. -/
structure Canton where
  municipalities : Nat
  population : Nat → Count

/-- '… odražava nacionalnu strukturu stanovništva Kantona'. The conduct: the police of each municipality. -/
def reflectsCanton (src : Source) : Norm Canton (Nat → Count) :=
  rule src (fun _ => True) (fun s c => Reflects (total s.municipalities c) (total s.municipalities s.population))

/-- 'nacionalna struktura policije svake općine mora odražavati nacionalnu strukturu stanovništva te općine'. -/
def reflectsMunicipality (src : Source) : Norm Canton (Nat → Count) :=
  rule src (fun _ => True) (fun s c => ∀ i, i < s.municipalities → Reflects (c i) (s.population i))

def policeSources : List Source :=
  [k10 "čl. 41 tač. e", posavski "čl. 41 tač. e", bpk "čl. 35 tač. f", ks "čl. 28 tač. f", sbk "čl. 53 tač. f",
   tk "čl. 41 tač. h", usk "čl. V.B.5 tač. e", zdk "čl. 50 tač. f"]

def policeRules (src : Source) : List (Norm Canton (Nat → Count)) := [reflectsCanton src, reflectsMunicipality src]

theorem size_scale (d : Nat) (p : Count) : size (fun g => d * p g) = d * size p := by
  simp [size, Nat.mul_add]

theorem reflects_scale (d : Nat) (p : Count) : Reflects p (fun g => d * p g) := by
  intro g
  rw [size_scale, Nat.mul_left_comm, Nat.mul_assoc]

theorem total_scale (d n : Nat) (f : Nat → Count) : total n (fun i g => d * f i g) = fun g => d * total n f g := by
  induction n with
  | zero => rfl
  | succ n ih => funext g; simp [total, ih, Nat.mul_add]

/-- **The police.** Where each municipality has one officer for every `d` inhabitants of each group, the police of every
municipality and that of the whole canton both reflect their population, whatever the populations are. -/
theorem police_compliable (src : Source) (n d : Nat) (officers : Nat → Count) :
    JointlyCompliable (policeRules src) ⟨n, fun i g => d * officers i g⟩ := by
  refine jointly_of_all officers ?_
  intro r hr
  simp only [policeRules, List.mem_cons, List.mem_nil_iff, or_false] at hr
  rcases hr with rfl | rfl
  · refine honours_rule.2 ?_
    show Reflects (total n officers) (total n (fun i g => d * officers i g))
    rw [total_scale]; exact reflects_scale d _
  · exact honours_rule.2 (fun i _ => reflects_scale d _)

/-- A municipality of one group only. -/
def only (g : Group) (k : Nat) : Count := fun x => if x = g then k else 0

/-- The two demands are not one: with 10 officers in each of two municipalities of 100 and 300 inhabitants, each of one
people, every municipality is reflected and the canton is not. The staffing has to follow the population. -/
theorem municipality_alone_not_enough :
    let pop : Nat → Count := fun i => if i = 0 then only .bosniak 100 else only .croat 300
    let police : Nat → Count := fun i => if i = 0 then only .bosniak 10 else only .croat 10
    (∀ i, i < 2 → Reflects (police i) (pop i)) ∧ ¬ Reflects (total 2 police) (total 2 pop) := by
  refine ⟨?_, fun h => absurd (h .bosniak) (by decide)⟩
  intro i hi g
  match i, hi with
  | 0, _ => cases g <;> decide
  | 1, _ => cases g <;> decide

end BihLaw.Collective.CantonalConstitutions
