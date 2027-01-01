import BihLaw.Collective.Composition

/-!
# BihLaw.Collective.HealthInstitutions: joint compliance in the health acts of four cantons (MH-3118)

Text read, in `corpus/`: the health care law of the Tuzlanski kanton and its laws on the insurance institute and the
clinical centre; the laws of the Zeničko-dobojski kanton on its insurance institute and on the Institut za zdravlje i
sigurnost hrane; the rulebook on the cantonal hospital of the Unsko-sanski kanton; with the FBiH health care law čl. 64,
the FBiH health insurance law čl. 101, the decree 6/92 on institutions čl. 25 and the state gender equality law čl. 20.

Each group of provisions that puts several demands on one body, one room or one department is asked together
(the pattern of `BihLaw.Collective.Composition`, MH-364):

* **Insurance institute boards**: 3 insured + 2 employers + 4 health workers = 9. The Bosansko-podrinjski institute is not
  here: its nine members against a composition of seven are a clash of two norms (BIH-1020, BIH-1021).
* **Clinical centre Tuzla**: 4 for the founder, one of them from the ministry, + 3 employees = 7.
* **Boards of cantonal institutions** (five) and of institutions shared with the Federation.
* **Ethics committee and medicines commission** of a health institution.
* **Hospital rooms** of the Unsko-sanski kanton: beds to a room, area to a bed, light, area of two departments.

All of these can be met at once. One body cannot: the **board of a municipal institution**, three members by law, against
40 % of each sex (`municipal_board_not_compliable`). That is a clash of two norms, so it is recorded as candidates of its
own (`documentation/leads/mh-3118-health-institutions-four-cantons.md`), not as a joint conflict.

Readings:

* 'Ravnopravna zastupljenost oba pola' is taken at its strictest: at least 40 % of each sex (state law čl. 20 st. 2, as read
  in BIH-3811). A board that meets it meets any laxer reading.
* Areas are in tenths of a square metre. All the area rules of USK čl. 26 are asked of every bed, whoever lies in it.
-/

namespace BihLaw.Collective.HealthInstitutions

open BihLaw BihLaw.Collective BihLaw.Collective.Composition

def source (jurisdiction : Jurisdiction) (rank : Rank) (act gazette article : String) : Source :=
  { jurisdiction, rank, act, gazette, article }

def zrs : Source := source .state .law "Zakon o ravnopravnosti spolova u Bosni i Hercegovini"
  "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)" "čl. 20 st. 1 i 2"
def zzz : String → Source := source .fbih .law "Zakon o zdravstvenoj zaštiti" "Službene novine Federacije BiH 46/10, 75/13"
def zzo : String → Source := source .fbih .law "Zakon o zdravstvenom osiguranju"
  "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22"
def uu : String → Source := source .fbih .law "Uredba sa zakonskom snagom o ustanovama"
  "Službeni list Republike Bosne i Hercegovine 6/92, 8/93, 13/94"
def tkHealth : String → Source := source (.canton "Tuzlanski") .law "Закон о здравственој заштити Тузланског кантона"
  "Službene novine Tuzlanskog kantona 12/25, 2/26"
def tkInsurance : String → Source := source (.canton "Tuzlanski") .law
  "Zakon o Zavodu zdravstvenog osiguranja Tuzlanskog kantona" "Službene novine Tuzlanskog kantona 14/99, 15/13, 7/15, 14/16"
def tkClinical : String → Source := source (.canton "Tuzlanski") .law
  "Zakon o preuzimanju prava osnivača nad Javnom zdravstvenom ustanovom Klinički centar Tuzla"
  "Službene novine Tuzlansko-podrinjskog kantona 9/97, 1/98; Službene novine Tuzlanskog kantona 6/02"
def zdkInsurance : String → Source := source (.canton "Zeničko-dobojski") .law
  "Zakon o osnivanju javne ustanove Kantonalni zavod za zdravstveno osiguranje"
  "Službene novine Zeničko-dobojskog kantona 11/97, 2/98, 11/98"
def zdkInstitute : String → Source := source (.canton "Zeničko-dobojski") .law
  "Zakon o osnivanju javne ustanove Institut za zdravlje i sigurnost hrane Zenica"
  "Službene novine Zeničko-dobojskog kantona 5/15, 10/18"
def uskRooms : String → Source := source (.canton "Unsko-sanski") .bylaw "Pravilnik o uvjetima za rad Kantonalne bolnice"
  "Službeni glasnik Unsko-sanskog kantona 21/17, 24/20"

/-! ## Boards of the insurance institutes -/

/-- A board counted by whom its members stand for, and by sex. -/
structure Insurers where
  insured : Nat
  employers : Nat
  health : Nat
  women : Nat
  men : Nat

def Insurers.size (b : Insurers) : Nat := b.women + b.men

/-- At least 40 % of each sex. -/
def Fair (women men : Nat) : Prop := 40 * (women + men) ≤ 100 * women ∧ 40 * (women + men) ≤ 100 * men

def everywhere (_ : Unit) : Prop := True

/-- Three insured, two employers and four health workers, and nobody else. -/
def threeTwoFour (src : Source) : Norm Unit Insurers :=
  rule src everywhere fun _ b =>
    b.insured = 3 ∧ b.employers = 2 ∧ b.health = 4 ∧ b.size = b.insured + b.employers + b.health

def insurerRules : List (Norm Unit Insurers) :=
  [threeTwoFour (tkInsurance "čl. 16 st. 2"), threeTwoFour (zdkInsurance "čl. 14 st. 2"), threeTwoFour (zzo "čl. 101 st. 2"),
   rule (zdkInsurance "čl. 13 st. 2") everywhere (fun _ b => b.size = 9),
   rule (tkInsurance "čl. 16 st. 2 (predsjednik i osam članova)") everywhere (fun _ b => b.size = 1 + 8),
   rule (uu "čl. 25 st. 1") everywhere (fun _ b => 3 ≤ b.size ∧ b.size ≤ 9),
   rule zrs everywhere (fun _ b => Fair b.women b.men)]

/-- **Insurance institutes of TK and ZDK.** One board of nine meets the cantonal laws, the federal law, the decree and
the 40 % of each sex. -/
theorem insurers_compliable (s : Unit) : JointlyCompliable insurerRules s := by
  refine jointly_of_all ⟨3, 2, 4, 4, 5⟩ ?_
  intro n hn
  simp only [insurerRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Insurers.size, Fair])

/-! ## Boards of health institutions -/

/-- A board: members for the founder (some of them from the ministry), for the staff (some of them health workers), for the
Federation and for the ministry where it has a seat of its own; and the members by sex. -/
structure Board where
  founder : Nat
  fromMinistry : Nat
  staff : Nat
  healthWorkers : Nat
  federation : Nat
  ministrySeat : Nat
  women : Nat
  men : Nat

def Board.size (b : Board) : Nat := b.women + b.men

/-- Every member stands for somebody, and the parts of a group are not more than the group. -/
def Board.Sound (b : Board) : Prop :=
  b.size = b.founder + b.staff + b.federation + b.ministrySeat ∧ b.fromMinistry ≤ b.founder ∧ b.healthWorkers ≤ b.staff

/-- Clinical centre Tuzla: seven members; three employees and four for the founder, one from the ministry. -/
def clinicalRules : List (Norm Unit Board) :=
  [rule (tkClinical "čl. 14 st. 1") everywhere (fun _ b => b.size = 7),
   rule (tkClinical "čl. 15 st. 1") everywhere (fun _ b => b.Sound ∧ b.staff = 3 ∧ b.founder = 4 ∧ 1 ≤ b.fromMinistry),
   rule (uu "čl. 25 st. 1") everywhere (fun _ b => 3 ≤ b.size ∧ b.size ≤ 9),
   rule zrs everywhere (fun _ b => Fair b.women b.men)]

theorem clinical_compliable (s : Unit) : JointlyCompliable clinicalRules s := by
  refine jointly_of_all ⟨4, 1, 3, 2, 0, 0, 3, 4⟩ ?_
  intro n hn
  simp only [clinicalRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Board.size, Board.Sound, Fair])

/-- Five members: three for the founder, one of them for the ministry, and two of the staff, one a health worker. -/
def fiveMembers (src : Source) : Norm Unit Board :=
  rule src everywhere fun _ b =>
    b.Sound ∧ b.size = 5 ∧ b.founder = 3 ∧ 1 ≤ b.fromMinistry ∧ b.staff = 2 ∧ 1 ≤ b.healthWorkers

def cantonalRules : List (Norm Unit Board) :=
  [fiveMembers (tkHealth "čl. 60 st. 3"), fiveMembers (zzz "čl. 64 st. 4"),
   rule (zdkInstitute "čl. 18 st. 2 i 3") everywhere (fun _ b => b.Sound ∧ b.size = 5 ∧ b.founder = 3 ∧ b.staff = 2),
   rule (tkHealth "čl. 60 st. 10") everywhere (fun _ b => Fair b.women b.men),
   rule (zzz "čl. 64 st. 10") everywhere (fun _ b => Fair b.women b.men),
   rule (uu "čl. 25 st. 1") everywhere (fun _ b => 3 ≤ b.size ∧ b.size ≤ 9),
   rule zrs everywhere (fun _ b => Fair b.women b.men)]

/-- **Cantonal institutions, the ZDK Institute among them.** Two of one sex and three of the other. -/
theorem cantonal_compliable (s : Unit) : JointlyCompliable cantonalRules s := by
  refine jointly_of_all ⟨3, 1, 2, 1, 0, 0, 2, 3⟩ ?_
  intro n hn
  simp only [cantonalRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Board.size, Board.Sound, Fair])

/-- The founding cantons of a shared institution: those whose general and cantonal hospital it is, and the others. -/
structure Founders where
  hospitalOf : Nat
  otherCantons : Nat

/-- Two for the Federation, two or one for each canton, three of the staff, two of them health workers. -/
def sharedBoard (src : Source) : Norm Founders Board :=
  rule src (fun _ => True) fun f b =>
    b.Sound ∧ b.federation = 2 ∧ b.founder = 2 * f.hospitalOf + f.otherCantons ∧ b.staff = 3 ∧ 2 ≤ b.healthWorkers
      ∧ b.ministrySeat = 0

def sharedRules : List (Norm Founders Board) :=
  [sharedBoard (tkHealth "čl. 60 st. 2"), sharedBoard (zzz "čl. 64 st. 3"),
   rule (tkHealth "čl. 60 st. 10") (fun _ => True) (fun _ b => Fair b.women b.men),
   rule (zzz "čl. 64 st. 10") (fun _ => True) (fun _ b => Fair b.women b.men),
   rule zrs (fun _ => True) (fun _ b => Fair b.women b.men)]

/-- **Institutions shared with the Federation**, whatever the number of founding cantons. The nine seats of the decree
(čl. 25 st. 1) are left out: with more than four cantonal seats the special law goes beyond them. -/
theorem shared_compliable (f : Founders) : JointlyCompliable sharedRules f := by
  let n := 2 * f.hospitalOf + f.otherCantons + 5
  refine jointly_of_all ⟨2 * f.hospitalOf + f.otherCantons, 0, 3, 2, 2, 0, n / 2, n - n / 2⟩ ?_
  intro r hr
  have fair : Fair (n / 2) (n - n / 2) := by
    unfold Fair
    have : 5 ≤ n := Nat.le_add_left 5 _
    omega
  have sound : n / 2 + (n - n / 2) = 2 * f.hospitalOf + f.otherCantons + 3 + 2 + 0 := by
    show _ = _
    have : n = 2 * f.hospitalOf + f.otherCantons + 5 := rfl
    omega
  simp only [sharedRules, List.mem_cons, List.mem_nil_iff, or_false] at hr
  rcases hr with rfl | rfl | rfl | rfl | rfl
  · exact honours_rule.2 ⟨⟨sound, Nat.zero_le _, show 2 ≤ 3 by decide⟩, rfl, rfl, rfl, show 2 ≤ 2 by decide, rfl⟩
  · exact honours_rule.2 ⟨⟨sound, Nat.zero_le _, show 2 ≤ 3 by decide⟩, rfl, rfl, rfl, show 2 ≤ 2 by decide, rfl⟩
  all_goals exact honours_rule.2 fair

/-- Three members: one for the founder, one of the staff, one for the cantonal ministry. -/
def threeMembers (src : Source) : Norm Unit Board :=
  rule src everywhere fun _ b => b.Sound ∧ b.size = 3 ∧ b.founder = 1 ∧ b.staff = 1 ∧ b.ministrySeat = 1

def municipalRules : List (Norm Unit Board) :=
  [threeMembers (tkHealth "čl. 60 st. 4"), threeMembers (zzz "čl. 64 st. 5")]

/-- **Municipal institutions**, without the rule on the sexes: the cantonal and the federal law agree. -/
theorem municipal_compliable (s : Unit) : JointlyCompliable municipalRules s := by
  refine jointly_of_all ⟨1, 0, 1, 1, 0, 1, 1, 2⟩ ?_
  intro n hn
  simp only [municipalRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl
  all_goals exact honours_rule.2 (by simp [Board.size, Board.Sound])

/-- With the 40 % of the state law it cannot be met: three members split 3 to 0 or 2 to 1. Either board rule alone is
enough, so this is a clash of two norms. -/
theorem municipal_board_not_compliable (src : Source) (s : Unit) :
    ¬ JointlyCompliable [threeMembers src, rule zrs everywhere (fun _ b => Fair b.women b.men)] s := by
  rintro ⟨b, h⟩
  have h1 := honours_rule.1 (h (threeMembers src)
    ⟨List.Mem.head _, Norm.applies_of_no_exceptions rfl trivial⟩)
  have h2 := honours_rule.1 (h (rule zrs everywhere (fun _ b => Fair b.women b.men))
    ⟨List.Mem.tail _ (List.Mem.head _), Norm.applies_of_no_exceptions rfl trivial⟩)
  have h3 : b.women + b.men = 3 := h1.2.1
  have h4 : 40 * (b.women + b.men) ≤ 100 * b.women := h2.1
  have h5 : 40 * (b.women + b.men) ≤ 100 * b.men := h2.2
  omega

/-! ## Ethics committee and medicines commission (TK law čl. 69, 73) -/

structure Committee where
  nonMedical : Nat
  notEmployed : Nat
  women : Nat
  men : Nat

def Committee.size (c : Committee) : Nat := c.women + c.men

def ethicsRules : List (Norm Unit Committee) :=
  [rule (tkHealth "čl. 69 st. 2 (najmanje devet članova)") everywhere (fun _ c => 9 ≤ c.size),
   rule (tkHealth "čl. 69 st. 2 (nemedicinske struke)") everywhere (fun _ c => 1 ≤ c.nonMedical ∧ c.nonMedical ≤ c.size),
   rule (tkHealth "čl. 69 st. 2 (nisu radnici ustanove)") everywhere
     (fun _ c => 2 ≤ c.notEmployed ∧ c.notEmployed ≤ c.size),
   rule (tkHealth "čl. 69 st. 2 (oba pola)") everywhere (fun _ c => Fair c.women c.men)]

theorem ethics_compliable (s : Unit) : JointlyCompliable ethicsRules s := by
  refine jointly_of_all ⟨1, 2, 4, 5⟩ ?_
  intro n hn
  simp only [ethicsRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Committee.size, Fair])

def medicinesRules : List (Norm Unit Committee) :=
  [rule (tkHealth "čl. 73 st. 2 (najmanje pet članova)") everywhere (fun _ c => 5 ≤ c.size),
   rule (tkHealth "čl. 73 st. 2 (specijalisti)") everywhere (fun _ c => c.nonMedical = 0),
   rule (tkHealth "čl. 73 st. 2 (oba pola)") everywhere (fun _ c => Fair c.women c.men)]

theorem medicines_compliable (s : Unit) : JointlyCompliable medicinesRules s := by
  refine jointly_of_all ⟨0, 0, 2, 3⟩ ?_
  intro n hn
  simp only [medicinesRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp [Committee.size, Fair])

/-! ## Rooms of the hospital of the Unsko-sanski kanton (Pravilnik čl. 6, 25, 26, 41, 46) -/

/-- A patient in a bed: age in completed years, and what čl. 26 distinguishes. -/
structure Patient where
  age : Nat
  adult : Bool
  infectious : Bool
  reducedAbility : Bool
  intensiveCare : Bool
  isolationRoom : Bool

/-- The room as equipped for that patient: beds, area for the bed, distances in centimetres. -/
structure Room where
  beds : Nat
  areaTenths : Nat
  betweenBeds : Nat
  fromWall : Nat

/-- One line of čl. 26: a minimum area where the condition holds. -/
def areaFloor (item : String) (when_ : Patient → Prop) (tenths : Nat) : Norm Patient Room :=
  rule (uskRooms ("čl. 26 tač. " ++ item)) when_ (fun _ r => tenths ≤ r.areaTenths)

def newbornOrChild (p : Patient) : Prop := p.adult = false
def twoToSix (p : Patient) : Prop := p.adult = false ∧ 2 ≤ p.age ∧ p.age ≤ 6
def olderThanSix (p : Patient) : Prop := p.adult = true ∨ 6 < p.age

def areaRules : List (Norm Patient Room) :=
  [areaFloor "a" newbornOrChild 15, areaFloor "b" twoToSix 35, areaFloor "c" olderThanSix 35,
   areaFloor "d" (fun p => p.adult = true ∧ p.infectious = true) 80,
   areaFloor "e" (fun p => p.reducedAbility = true) 35,
   areaFloor "f" (fun p => p.intensiveCare = true) 65]

def roomRules : List (Norm Patient Room) :=
  areaRules ++
  [rule (uskRooms "čl. 26 tač. f (razmaci)") (fun p => p.intensiveCare = true)
     (fun _ r => r.betweenBeds = 60 ∧ r.fromWall = 60),
   rule (uskRooms "čl. 25 st. 1") (fun _ => True) (fun _ r => 1 ≤ r.beds ∧ r.beds ≤ 8),
   rule (uskRooms "čl. 25 st. 2") (fun p => p.isolationRoom = true) (fun _ r => 1 ≤ r.beds ∧ r.beds ≤ 2)]

/-- **Beds.** For every patient one room meets all lines of čl. 25 and 26. -/
theorem rooms_compliable (p : Patient) : JointlyCompliable roomRules p := by
  refine jointly_of_all ⟨2, 80, 60, 60⟩ ?_
  intro n hn
  simp only [roomRules, areaRules, List.cons_append, List.nil_append, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals exact honours_rule.2 (by simp)

/-- **No patient without a minimum area**: a child falls under tač. a, anybody else under tač. c. In the federal
rulebook the same two lines leave out the child of seven (BIH-0536). -/
theorem every_patient_has_floor (p : Patient) : ∃ n ∈ areaRules, n.scope p := by
  cases h : p.adult
  · exact ⟨_, List.Mem.head _, h⟩
  · exact ⟨areaFloor "c" olderThanSix 35, by simp [areaRules], Or.inl h⟩

/-- The lines that name ages leave no age out either, from two years on. -/
theorem ages_covered (p : Patient) (h : 2 ≤ p.age) : twoToSix p ∨ olderThanSix p := by
  unfold twoToSix olderThanSix
  cases p.adult
  · rcases Nat.lt_or_ge 6 p.age with h6 | h6
    · exact Or.inr (Or.inr h6)
    · exact Or.inl ⟨rfl, h, h6⟩
  · exact Or.inr (Or.inl rfl)

/-- A room lit artificially: what it is used for. -/
structure RoomUse where
  emergency : Bool
  ordination : Bool

def luxRules : List (Norm RoomUse Nat) :=
  [rule (uskRooms "čl. 6 st. 2 (hitna pomoć)") (fun u => u.emergency = true) (fun _ lux => 500 ≤ lux ∧ lux ≤ 1000),
   rule (uskRooms "čl. 6 st. 2 (ordinacije)") (fun u => u.ordination = true) (fun _ lux => 250 ≤ lux ∧ lux ≤ 500)]

/-- **Light.** An ordination for emergencies falls under both bands; they meet at 500 lux, and only there. -/
theorem lux_compliable (u : RoomUse) : JointlyCompliable luxRules u := by
  refine jointly_of_all 500 ?_
  intro n hn
  simp only [luxRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl
  all_goals exact honours_rule.2 (by simp)

theorem lux_only_500 (lux : Nat) (h1 : 500 ≤ lux ∧ lux ≤ 1000) (h2 : 250 ≤ lux ∧ lux ≤ 500) : lux = 500 :=
  Nat.le_antisymm h2.2 h1.1

/-- A department in square metres, with the two parts that have minimums of their own. -/
structure Department where
  whole : Nat
  first : Nat
  second : Nat

def departmentRules (article : String) (whole first second : Nat) : List (Norm Unit Department) :=
  [rule (uskRooms (article ++ " (odjel)")) everywhere (fun _ d => whole ≤ d.whole ∧ d.first + d.second ≤ d.whole),
   rule (uskRooms (article ++ " (prvi dio)")) everywhere (fun _ d => first ≤ d.first),
   rule (uskRooms (article ++ " (drugi dio)")) everywhere (fun _ d => second ≤ d.second)]

/-- **Departments**: a department of exactly the smallest area holds its parts. -/
theorem departments_compliable (article : String) (whole first second : Nat) (h : first + second ≤ whole) (s : Unit) :
    JointlyCompliable (departmentRules article whole first second) s := by
  refine jointly_of_all ⟨whole, first, second⟩ ?_
  intro n hn
  simp only [departmentRules, List.mem_cons, List.mem_nil_iff, or_false] at hn
  rcases hn with rfl | rfl | rfl
  · exact honours_rule.2 ⟨Nat.le_refl _, h⟩
  · exact honours_rule.2 (Nat.le_refl _)
  · exact honours_rule.2 (Nat.le_refl _)

/-- Gynaecology (čl. 41): 1400 m², with an operating tract of 610 and neonatology of 250. -/
theorem gynaecology_compliable (s : Unit) : JointlyCompliable (departmentRules "čl. 41" 1400 610 250) s :=
  departments_compliable _ _ _ _ (by decide) s

/-- Neuropsychiatry (čl. 46): 1360 m², with neurology of 515 and a detoxification centre of 100. -/
theorem neuropsychiatry_compliable (s : Unit) : JointlyCompliable (departmentRules "čl. 46" 1360 515 100) s :=
  departments_compliable _ _ _ _ (by decide) s

end BihLaw.Collective.HealthInstitutions
